#pragma once

#include "TerminalBackend.h"

#include <QObject>
#include <QQmlParserStatus>
#include <QString>
#include <QtQml/qqmlregistration.h>

#include <cstdint>
#include <memory>

namespace konsoll
{

// A terminal session for an application that embeds Konsoll's terminal
// (Konsoll's own windows keep theirs in TerminalManager): it owns its
// TerminalBackend — the PTY, its worker thread and the screen — and starts it
// once the component is complete, in `workingDirectory` (empty: the home
// folder), running the user's login shell or, with `command`, `$SHELL -i -c
// command` (the session then ends with the command). Destroying it closes the
// session (SIGHUP, bounded; see "Session lifecycle" in AGENTS.md).
class TerminalSession
    : public QObject
    , public QQmlParserStatus
{
    Q_OBJECT
    QML_ELEMENT
    Q_INTERFACES(QQmlParserStatus)
    Q_PROPERTY(konsoll::TerminalBackend *backend READ backend CONSTANT)
    Q_PROPERTY(QString workingDirectory READ workingDirectory WRITE setWorkingDirectory NOTIFY workingDirectoryChanged)
    Q_PROPERTY(QString command READ command WRITE setCommand NOTIFY commandChanged)
    // True from the start until the program exits or fails to start.
    Q_PROPERTY(bool running READ running NOTIFY runningChanged)

public:
    explicit TerminalSession(QObject *parent = nullptr);
    ~TerminalSession() override;
    Q_DISABLE_COPY_MOVE(TerminalSession)

    [[nodiscard]] TerminalBackend *backend() const { return m_backend.get(); }
    [[nodiscard]] QString workingDirectory() const { return m_workingDirectory; }
    void setWorkingDirectory(const QString &directory);
    [[nodiscard]] QString command() const { return m_command; }
    void setCommand(const QString &command);
    [[nodiscard]] bool running() const { return (m_flags & Running) != 0U; }

    void classBegin() override {}
    void componentComplete() override;

signals:
    void workingDirectoryChanged();
    void commandChanged();
    void runningChanged();
    // The program exited with `exitCode` (the shell's, or the command's).
    void finished(int exitCode);
    void failed(const QString &error);

private:
    void setRunning(bool running);

    std::unique_ptr<TerminalBackend> m_backend;
    QString m_workingDirectory;
    QString m_command;
    static constexpr std::uint64_t Running{1U << 0U};
    static constexpr std::uint64_t Started{1U << 1U};
    std::uint64_t m_flags{0U};
};

} // namespace konsoll
