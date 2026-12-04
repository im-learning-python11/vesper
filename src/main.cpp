#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QStandardPaths>
#include <QStringList>
#include <QTextStream>
#include <QUrl>
#include <QObject>

class VesperBridge final : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString dataDirectory READ dataDirectory CONSTANT)

public:
    explicit VesperBridge(QObject *parent = nullptr) : QObject(parent) {
        m_dataDirectory = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
        QDir().mkpath(m_dataDirectory + QStringLiteral("/Documents"));
        QDir().mkpath(m_dataDirectory + QStringLiteral("/Downloads"));
        QDir().mkpath(m_dataDirectory + QStringLiteral("/Pictures"));
    }

    QString dataDirectory() const { return m_dataDirectory; }

    Q_INVOKABLE QStringList folders() const {
        return QDir(m_dataDirectory).entryList(
            QDir::Dirs | QDir::NoDotAndDotDot, QDir::Name);
    }

    Q_INVOKABLE QString loadNotes() const {
        QFile file(m_dataDirectory + QStringLiteral("/notes.txt"));
        if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
            return {};
        return QString::fromUtf8(file.readAll());
    }

    Q_INVOKABLE bool saveNotes(const QString &text) const {
        QFile file(m_dataDirectory + QStringLiteral("/notes.txt"));
        if (!file.open(QIODevice::WriteOnly | QIODevice::Text | QIODevice::Truncate))
            return false;
        QTextStream stream(&file);
        stream << text;
        return stream.status() == QTextStream::Ok;
    }

private:
    QString m_dataDirectory;
};

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("Vesper"));
    QGuiApplication::setApplicationVersion(QStringLiteral("0.2.0"));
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

    // loadFromModule() was added after Qt 6.4; this resource URL keeps the
    // application compatible with the Qt 6.4 toolchain used by Ubuntu CI.
    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/Vesper/Main.qml")));
    return app.exec();
}

#include "main.moc"
