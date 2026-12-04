#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QProcess>
#include <QStandardPaths>
#include <QStringList>
#include <QObject>
#include <QDebug>

class VesperBridge final : public QObject {
    Q_OBJECT

public:
    using QObject::QObject;

    Q_INVOKABLE bool launchApp(const QString &id) const {
        QString program;
        QStringList args;

        if (id == QStringLiteral("files")) {
            program = QStringLiteral("dolphin");
        } else if (id == QStringLiteral("terminal")) {
            program = QStringLiteral("konsole");
        } else if (id == QStringLiteral("browser")) {
            program = QStringLiteral("xdg-open");
            args << QStringLiteral("https://www.google.com");
        } else if (id == QStringLiteral("settings")) {
            program = QStringLiteral("systemsettings");
        } else if (id == QStringLiteral("editor")) {
            program = QStringLiteral("codium");
        } else {
            qWarning() << "Unknown Vesper app id:" << id;
            return false;
        }

        const QString executable = QStandardPaths::findExecutable(program);
        if (executable.isEmpty()) {
            qWarning() << "Application is not installed:" << program;
            return false;
        }

        const bool started = QProcess::startDetached(executable, args);
        if (!started)
            qWarning() << "Could not start:" << executable;
        return started;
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
