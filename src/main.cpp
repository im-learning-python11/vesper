#include <QDesktopServices>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QProcess>
#include <QStandardPaths>
#include <QStringList>
#include <QUrl>
#include <QObject>
#include <QDebug>

class VesperBridge final : public QObject {
    Q_OBJECT

public:
    using QObject::QObject;

    Q_INVOKABLE bool launchApp(const QString &id) const {
        if (id == QStringLiteral("browser")) {
            return QDesktopServices::openUrl(QUrl(QStringLiteral("https://duckduckgo.com")));
        }

        QStringList candidates;
        if (id == QStringLiteral("files")) {
            candidates = {QStringLiteral("dolphin"), QStringLiteral("thunar"),
                          QStringLiteral("nautilus"), QStringLiteral("pcmanfm")};
        } else if (id == QStringLiteral("terminal")) {
            candidates = {QStringLiteral("konsole"), QStringLiteral("kitty"),
                          QStringLiteral("foot"), QStringLiteral("xfce4-terminal"),
                          QStringLiteral("xterm")};
        } else if (id == QStringLiteral("settings")) {
            candidates = {QStringLiteral("systemsettings"),
                          QStringLiteral("gnome-control-center"),
                          QStringLiteral("xfce4-settings-manager")};
        } else if (id == QStringLiteral("editor")) {
            candidates = {QStringLiteral("codium"), QStringLiteral("code"),
                          QStringLiteral("kate"), QStringLiteral("kwrite"),
                          QStringLiteral("mousepad")};
        } else {
            qWarning() << "Unknown Vesper app id:" << id;
            return false;
        }

        for (const QString &candidate : candidates) {
            const QString executable = QStandardPaths::findExecutable(candidate);
            if (executable.isEmpty())
                continue;

            if (QProcess::startDetached(executable, {}))
                return true;

            qWarning() << "Found but could not start:" << executable;
        }

        qWarning() << "No supported application found for:" << id
                   << "Tried:" << candidates;
        return false;
    }
};

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("Vesper"));
    QGuiApplication::setApplicationVersion(QStringLiteral("0.1.0"));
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

    engine.loadFromModule("Vesper", "Main");
    return app.exec();
}

#include "main.moc"
