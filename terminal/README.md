# Konsoll.Terminal — the embeddable terminal

Konsoll's terminal (the VT parser, scrollback, PTY sessions, renderer, key
encoding, links, images, shell integration) is a static library with the QML
module `Konsoll.Terminal`. Konsoll itself is built on it, the way Konsole
is built on its KPart, and any Qt Quick application on macOS can embed it:
an editor's terminal panel, a file manager's "terminal here", a plugin.

## Using it

```cmake
# Konsoll as a submodule (or FetchContent); only the terminal/ folder.
add_subdirectory(external/konsoll/terminal konsoll-terminal)

target_link_libraries(myapp PRIVATE
    Konsoll::Terminal        # the library
    Konsoll::TerminalPlugin  # its QML plugin (the library is static)
)
```

The library is built position-independent, so it can also be linked into a
shared library, such as a QML plugin loaded by a host application.

In C++, import the plugin once (in the executable or in the plugin that
links it):

```cpp
#include <QtQml/qqmlextensionplugin.h>

Q_IMPORT_QML_PLUGIN(Konsoll_TerminalPlugin)
```

In QML:

```qml
import Konsoll.Terminal

Terminal {
    anchors.fill: parent
    focus: true
    workingDirectory: "/Users/me/project"
    handlesFileLinks: true
    onFileLinkActivated: (path, line, column) => editor.open(path, line, column)
    onFinished: exitCode => panel.close()
}
```

`examples/embed` (built with `-DKONSOLL_BUILD_EXAMPLES=ON`) is a complete
application doing this.

### Requirements

- Qt 6.12 (Core, Gui, Network, Qml, Quick, QuickControls2), C++23, macOS.
- At run time the find bar imports `Rask.Controls`
  ([rask](https://github.com/rask-project/rask)): the host provides it (Rask
  apps already do; otherwise link `Rask::Controls` and embed it, as the
  example does). For qmllint, `KONSOLL_TERMINAL_QML_DIR` is the module's
  import path; `KONSOLL_RASK_QML_DIR` tells the library where Rask's modules
  are built.

## The `Terminal` item

| Property | | |
|---|---|---|
| `workingDirectory` | string | where the shell starts (empty: home) |
| `command` | string | empty: the login shell; else run with `$SHELL -i -c`, and the session ends with it |
| `font` | font | Menlo 13 by default |
| `cursorShape` | int | 0 block, 1 underline, 2 bar, 3 hollow block (until a program picks one) |
| `cursorBlink` | bool | |
| `handlesFileLinks` | bool | Cmd+click on a file path emits `fileLinkActivated` instead of opening it |
| `title` | string, read-only | the program's title (OSC 0/2) |
| `currentDirectory` | string, read-only | the shell's directory (OSC 7) |
| `running` | bool, read-only | |
| `backend` | TerminalBackend, read-only | the session itself, for everything else |

Signals: `finished(exitCode)`, `failed(error)`,
`fileLinkActivated(path, line, column)` (line and column 0 when absent) and
`notificationRequested(title, body)` (OSC 9 and OSC 777: the host decides
whether to show them).

Functions: `sendText(text)` (typed, as keys), `paste(text)` (bracketed
paste), `copy()`, `selectAll()`, `clear()` (the scrollback, then Ctrl+L to the shell), `find()`.

The session starts once the item is complete; changing `workingDirectory`
or `command` later has no effect, so make a new `Terminal`. Destroying the
item closes the session: the shell gets SIGHUP and the PTY is released on
its own thread, without blocking the GUI.

## Lower level

`Terminal` is `TerminalSession` (owns a `TerminalBackend`, starts it, closes
it) plus `TerminalView` (renderer, keyboard, mouse, selection, search). An
application with its own session management uses those two directly, as
Konsoll does (`TerminalPane.qml`): `TerminalView`'s `activateRequested`,
`contextMenuRequested(x, y)` and `editorTabRequested(title, directory,
command)` leave focus, menus and new tabs to it.

## What it shares with Konsoll

- The settings Konsoll's Settings window writes (scrollback limit, link
  editor command, shell functions) are read from the application's
  QSettings, so a host has its own.
- Shell integration (OSC 7/133, `KONSOLL_*` variables) is written into the
  host's `AppConfigLocation/shell-integration` and set up for each shell.
- AI agent status needs Konsoll's agent socket, which the library does not
  start: in a host, agent hooks find no socket and do nothing.
