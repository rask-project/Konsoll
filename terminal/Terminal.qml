pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

// A terminal to embed in an application: its own session (TerminalSession)
// shown in a TerminalView, with a native context menu (Copy, Paste, Select
// All, Find, Clear Buffer). The session starts once the item is complete, in
// `workingDirectory`, running the login shell or `command`; changing them
// later has no effect (make a new Terminal). It takes the keyboard while it
// has the active focus, and a click gives it the focus.
//
//     Terminal {
//         workingDirectory: "/Users/me/project"
//         handlesFileLinks: true
//         onFileLinkActivated: (path, line, column) => editor.open(path, line, column)
//     }
FocusScope {
    id: terminal

    property string workingDirectory
    // Empty: the user's login shell; else `$SHELL -i -c command`, and the
    // session ends with the command.
    property string command
    property font font: Qt.font({
        family: "Menlo",
        pointSize: 13
    })
    // Until a program picks one: 0 block, 1 underline, 2 bar, 3 hollow block.
    property int cursorShape: 0
    property bool cursorBlink: false
    // A Cmd+clicked local file emits fileLinkActivated instead of opening in
    // its default application.
    property bool handlesFileLinks: false

    readonly property TerminalBackend backend: session.backend
    // What the program set as the title (OSC 0/2), and the folder the shell
    // reported (OSC 7, with Konsoll's shell integration).
    readonly property string title: backend.title
    readonly property string currentDirectory: backend.currentDirectory
    readonly property bool running: session.running

    // The program exited (the shell's status, or the command's).
    signal finished(int exitCode)
    signal failed(string error)
    signal fileLinkActivated(string path, int line, int column)
    // A program asked for a desktop notification (OSC 9 / OSC 777).
    signal notificationRequested(string title, string body)

    // `text` as if typed.
    function sendText(text: string) {
        backend.writeText(text);
    }

    // `text` as a paste (bracketed when the program asked for it).
    function paste(text: string) {
        backend.pasteText(text);
    }

    function copy() {
        backend.copySelection();
    }

    function selectAll() {
        backend.selectAll();
    }

    function clear() {
        backend.clearBuffer();
    }

    function find() {
        terminal.forceActiveFocus();
        view.openSearch();
    }

    TerminalSession {
        id: session

        workingDirectory: terminal.workingDirectory
        command: terminal.command
        onFinished: exitCode => terminal.finished(exitCode)
        onFailed: error => terminal.failed(error)
    }

    Binding {
        target: terminal.backend
        property: "fileLinksHandled"
        value: terminal.handlesFileLinks
    }

    Connections {
        target: terminal.backend

        function onFileLinkActivated(path: string, line: int, column: int) {
            terminal.fileLinkActivated(path, line, column);
        }

        function onNotificationRequested(title: string, body: string) {
            terminal.notificationRequested(title, body);
        }
    }

    TerminalView {
        id: view

        anchors.fill: parent
        session: terminal.backend
        active: terminal.activeFocus
        terminalFont: terminal.font
        cursorShape: terminal.cursorShape
        cursorBlink: terminal.cursorBlink

        onActivateRequested: terminal.forceActiveFocus()
        onContextMenuRequested: (x, y) => contextMenu.popup(x, y)
    }

    Menu {
        id: contextMenu

        popupType: Popup.Native

        MenuItem {
            text: qsTr("Copy")
            enabled: terminal.backend.selectionActive
            onTriggered: terminal.copy()
        }
        MenuItem {
            text: qsTr("Paste")
            onTriggered: terminal.backend.paste()
        }
        MenuItem {
            text: qsTr("Select All")
            onTriggered: terminal.selectAll()
        }
        MenuSeparator {}
        MenuItem {
            text: qsTr("Find…")
            onTriggered: terminal.find()
        }
        MenuItem {
            text: qsTr("Clear Buffer")
            onTriggered: terminal.clear()
        }
    }
}
