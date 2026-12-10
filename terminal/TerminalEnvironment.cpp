#include "TerminalEnvironment.h"

#include "FileDrag.h"
#include "ImagePreview.h"
#include "NativeKeyTracker.h"
#include "ShellFunctions.h"

#include <QCoreApplication>
#include <QQmlEngine>
#include <QtLogging>

#include <memory>

namespace konsoll
{

void prepareTerminalEnvironment(QQmlEngine *engine)
{
    static const bool prepared = [] {
        static NativeKeyTracker keyTracker;
        QCoreApplication::instance()->installEventFilter(&keyTracker);
        trackMouseForFileDrags();
        if (const auto installed = ShellFunctions::installScripts(); !installed) {
            qWarning("Konsoll: %s", qUtf8Printable(installed.error()));
        }
        return true;
    }();
    Q_UNUSED(prepared);

    const QString provider = QString::fromLatin1(kImagePreviewProvider);
    if (engine != nullptr && engine->imageProvider(provider) == nullptr) {
        // The engine owns its image providers.
        engine->addImageProvider(provider, std::make_unique<ImagePreviewProvider>().release());
    }
}

} // namespace konsoll
