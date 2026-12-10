#include "TerminalSession.h"

#include "TerminalEnvironment.h"

#include <QQmlEngine>

namespace konsoll
{

TerminalSession::TerminalSession(QObject *parent) : QObject(parent), m_backend(std::make_unique<TerminalBackend>())
{
    connect(m_backend.get(), &TerminalBackend::processExited, this, [this](int code) {
        setRunning(false);
        emit finished(code);
    });
    connect(m_backend.get(), &TerminalBackend::startFailed, this, [this](const QString &error) {
        setRunning(false);
        emit failed(error);
    });
}

TerminalSession::~TerminalSession()
{
    disconnect(m_backend.get(), nullptr, this, nullptr);
    // Queued signals and the view may still reference the backend: it goes
    // with the event loop, once its worker thread has stopped.
    TerminalBackend *const backend = m_backend.release();
    if (backend->close()) {
        backend->deleteLater();
        return;
    }
    connect(backend, &TerminalBackend::workerThreadStopped, backend, [backend]() {
        backend->close();
        backend->deleteLater();
    });
}

void TerminalSession::setWorkingDirectory(const QString &directory)
{
    if (m_workingDirectory == directory) {
        return;
    }
    m_workingDirectory = directory;
    emit workingDirectoryChanged();
}

void TerminalSession::setCommand(const QString &command)
{
    if (m_command == command) {
        return;
    }
    m_command = command;
    emit commandChanged();
}

void TerminalSession::componentComplete()
{
    if ((m_flags & Started) != 0U) {
        return;
    }
    m_flags |= Started;
    prepareTerminalEnvironment(qmlEngine(this));
    setRunning(true);
    if (m_command.trimmed().isEmpty()) {
        m_backend->start(m_workingDirectory);
    } else {
        m_backend->startCommand(m_command, m_workingDirectory);
    }
}

void TerminalSession::setRunning(bool running)
{
    if (this->running() == running) {
        return;
    }
    m_flags = running ? (m_flags | Running) : (m_flags & ~Running);
    emit runningChanged();
}

} // namespace konsoll
