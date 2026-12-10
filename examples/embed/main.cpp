#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QtQml/qqmlextensionplugin.h>

// Konsoll.Terminal is a static library: its QML plugin is imported once.
Q_IMPORT_QML_PLUGIN(Konsoll_TerminalPlugin)

int main(int argc, char *argv[])
{
    const QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection
    );
    engine.loadFromModule("EmbedExample", "Main");
    return QGuiApplication::exec();
}
