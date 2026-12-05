#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QSettings>
#include <QSysInfo>
#include <QSaveFile>
#include <QStandardPaths>
#include <QStringList>
#include <QTextStream>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <QObject>

class VesperBridge final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString dataDirectory READ dataDirectory CONSTANT)
    Q_PROPERTY(QString accentColor READ accentColor WRITE setAccentColor NOTIFY settingsChanged)
    Q_PROPERTY(QString hostProduct READ hostProduct CONSTANT)
    Q_PROPERTY(QString hostKernel READ hostKernel CONSTANT)
    Q_PROPERTY(QString hostArchitecture READ hostArchitecture CONSTANT)
    Q_PROPERTY(QString hostName READ hostName CONSTANT)

public:
    explicit VesperBridge(QObject *parent = nullptr) : QObject(parent) {
        m_dataDirectory = QDir::cleanPath(
            QStandardPaths::writableLocation(QStandardPaths::AppDataLocation));
        QDir().mkpath(m_dataDirectory + QStringLiteral("/Documents"));
        QDir().mkpath(m_dataDirectory + QStringLiteral("/Downloads"));
        QDir().mkpath(m_dataDirectory + QStringLiteral("/Pictures"));

        const QString configDir =
            QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation);
        QDir().mkpath(configDir);
        m_settings = new QSettings(
            configDir + QStringLiteral("/settings.ini"), QSettings::IniFormat, this);
        m_accentColor = m_settings->value(
            QStringLiteral("appearance/accentColor"), QStringLiteral("#8eb5d8")).toString();
        if (!isAllowedAccent(m_accentColor))
            m_accentColor = QStringLiteral("#8eb5d8");
    }

    QString dataDirectory() const { return m_dataDirectory; }
    QString accentColor() const { return m_accentColor; }
    QString hostProduct() const { return QSysInfo::prettyProductName(); }
    QString hostKernel() const { return QSysInfo::kernelVersion(); }
    QString hostArchitecture() const { return QSysInfo::currentCpuArchitecture(); }
    QString hostName() const { return QSysInfo::machineHostName(); }

    void setAccentColor(const QString &color) {
        if (!isAllowedAccent(color) || color == m_accentColor)
            return;
        m_accentColor = color;
        m_settings->setValue(QStringLiteral("appearance/accentColor"), color);
        m_settings->sync();
        emit settingsChanged();
    }

    Q_INVOKABLE QString parentDirectory(const QString &path) const {
        const QString safe = safePath(path);
        if (safe.isEmpty() || safe == m_dataDirectory)
            return m_dataDirectory;
        const QString parent = QFileInfo(safe).dir().absolutePath();
        return isWithinData(parent) ? parent : m_dataDirectory;
    }

    Q_INVOKABLE QVariantList listDirectory(const QString &path) const {
        QVariantList entries;
        const QString safe = safePath(path);
        if (safe.isEmpty() || !QFileInfo(safe).isDir())
            return entries;

        QDir dir(safe);
        const QFileInfoList items = dir.entryInfoList(
            QDir::AllEntries | QDir::NoDotAndDotDot | QDir::NoSymLinks,
            QDir::DirsFirst | QDir::Name | QDir::IgnoreCase);
        for (const QFileInfo &item : items) {
            QVariantMap entry;
            entry.insert(QStringLiteral("name"), item.fileName());
            entry.insert(QStringLiteral("path"), item.absoluteFilePath());
            entry.insert(QStringLiteral("isDir"), item.isDir());
            entry.insert(QStringLiteral("size"), item.isFile() ? item.size() : 0);
            entry.insert(QStringLiteral("modified"),
                         item.lastModified().toString(QStringLiteral("yyyy-MM-dd hh:mm")));
            entries.append(entry);
        }
        return entries;
    }

    Q_INVOKABLE bool createFolder(const QString &parentPath, const QString &name) const {
        if (!validName(name))
            return false;
        const QString parent = safePath(parentPath);
        if (parent.isEmpty() || !QFileInfo(parent).isDir())
            return false;
        return QDir(parent).mkdir(name);
    }

    Q_INVOKABLE bool renamePath(const QString &path, const QString &newName) const {
        if (!validName(newName))
            return false;
        const QString source = safePath(path);
        if (source.isEmpty() || source == m_dataDirectory)
            return false;
        const QFileInfo info(source);
        if (!info.exists())
            return false;
        const QString destination = info.dir().filePath(newName);
        if (!isWithinData(destination) || QFileInfo::exists(destination))
            return false;
        return QDir().rename(source, destination);
    }

    Q_INVOKABLE bool removePath(const QString &path) const {
        const QString target = safePath(path);
        if (target.isEmpty() || target == m_dataDirectory)
            return false;
        const QFileInfo info(target);
        if (!info.exists())
            return false;
        if (info.isDir())
            return QDir().rmdir(target);
        return QFile::remove(target);
    }

    Q_INVOKABLE QString loadNotes() const {
        QFile file(m_dataDirectory + QStringLiteral("/notes.txt"));
        if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
            return {};
        return QString::fromUtf8(file.readAll());
    }

    Q_INVOKABLE bool saveNotes(const QString &text) const {
        QSaveFile file(m_dataDirectory + QStringLiteral("/notes.txt"));
        if (!file.open(QIODevice::WriteOnly | QIODevice::Text))
            return false;
        QTextStream stream(&file);
        stream << text;
        stream.flush();
        if (stream.status() != QTextStream::Ok) {
            file.cancelWriting();
            return false;
        }
        return file.commit();
    }

signals:
    void settingsChanged();

private:
    bool isAllowedAccent(const QString &color) const {
        return color == QStringLiteral("#8eb5d8")
            || color == QStringLiteral("#91c2a5")
            || color == QStringLiteral("#b2a4dc");
    }

    bool validName(const QString &name) const {
        return !name.trimmed().isEmpty()
            && name == name.trimmed()
            && name != QStringLiteral(".")
            && name != QStringLiteral("..")
            && !name.contains(QLatin1Char('/'))
            && !name.contains(QLatin1Char('\\'))
            && !name.contains(QChar::Null);
    }

    bool isWithinData(const QString &path) const {
        const QString clean = QDir::cleanPath(QFileInfo(path).absoluteFilePath());
        return clean == m_dataDirectory
            || clean.startsWith(m_dataDirectory + QDir::separator());
    }

    QString safePath(const QString &path) const {
        if (path.isEmpty())
            return {};
        const QString clean = QDir::cleanPath(QFileInfo(path).absoluteFilePath());
        if (!isWithinData(clean))
            return {};

        const QString relative = QDir(m_dataDirectory).relativeFilePath(clean);
        QString cursor = m_dataDirectory;
        if (relative == QStringLiteral("."))
            return clean;
        const QStringList parts = relative.split(QDir::separator(), Qt::SkipEmptyParts);
        for (const QString &part : parts) {
            cursor = QDir(cursor).filePath(part);
            const QFileInfo component(cursor);
            if (component.isSymLink())
                return {};
        }
        return clean;
    }

    QString m_dataDirectory;
    QString m_accentColor;
    QSettings *m_settings = nullptr;
};

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("Vesper"));
    QGuiApplication::setApplicationVersion(QStringLiteral("0.7.0"));
    QGuiApplication::setOrganizationName(QStringLiteral("Vesper"));

    VesperBridge bridge;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("vesper"), &bridge);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        [] { QCoreApplication::exit(EXIT_FAILURE); },
        Qt::QueuedConnection
    );

    // CMake pins the QML module resource prefix to "/" for Qt 6.4 compatibility.
    engine.load(QUrl(QStringLiteral("qrc:/Vesper/qml/Main.qml")));
    return app.exec();
}

#include "main.moc"
