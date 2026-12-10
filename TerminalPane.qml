import QtQuick
import QtQuick.Controls

import Konsoll.Terminal

import "controls" as Controls

// A pane of a Konsoll window: the terminal view, activated through the
// window's TerminalManager, with Konsoll's context menu (Send to Agent,
// splits, Save Buffer), the agent banners and its terminal editor in a new tab.
TerminalView {
    id: view

    required property TerminalManager sessionManager
    // The view is its window's only session (the editor): no splits, and a
    // terminal editor for a Cmd+clicked file opens in a window of its own.
    property bool singleSession: false

    // A Cmd+clicked file's terminal editor, when the view is a single session.
    signal editorWindowRequested(string directory, string command)

    onActivateRequested: {
        if (view.session)
            view.sessionManager.activateSession(view.session);
    }
    // popup(x, y) positions the menu relative to its parent item, the view.
    onContextMenuRequested: (x, y) => contextMenu.popup(x, y)
    onEditorTabRequested: (title, directory, command) => {
        if (view.singleSession)
            view.editorWindowRequested(directory, command);
        else
            view.sessionManager.addWorkspaceRunning(title, directory, command);
    }

    // Measures the agent labels and the Send items, so the menus fit them (a
    // menu is otherwise 200 px wide and elides them).
    TextMetrics {
        id: agentLabelMetrics
        font: contextMenu.font
    }

    Controls.Menu {
        id: contextMenu

        width: Math.max(implicitWidth, sendItemWidth)

        // Read as the menu opens: the agent panes text can go to (same tab
        // first), and what there is to send. With several agents, the items
        // become submenus listing them.
        property var agentTargets: []
        property string selectedText: ""
        property string lastCommand: ""
        readonly property bool oneAgent: agentTargets.length === 1
        property real agentMenuWidth: 0
        property real sendItemWidth: 0
        property Controls.Menu selectionMenu: Controls.Menu {
            title: qsTr("Send Selection To")
            width: Math.max(implicitWidth, contextMenu.agentMenuWidth)

            Instantiator {
                model: contextMenu.agentTargets
                delegate: Controls.MenuItem {
                    required property var modelData
                    text: modelData.label
                    onTriggered: view.sessionManager.sendToAgent(modelData.session, contextMenu.selectedText)
                }
                onObjectAdded: (index, object) => contextMenu.selectionMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => contextMenu.selectionMenu.removeItem(object)
            }
        }
        property Controls.Menu commandMenu: Controls.Menu {
            title: qsTr("Send Last Command To")
            width: Math.max(implicitWidth, contextMenu.agentMenuWidth)

            Instantiator {
                model: contextMenu.agentTargets
                delegate: Controls.MenuItem {
                    required property var modelData
                    text: modelData.label
                    onTriggered: view.sessionManager.sendToAgent(modelData.session, contextMenu.lastCommand)
                }
                onObjectAdded: (index, object) => contextMenu.commandMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => contextMenu.commandMenu.removeItem(object)
            }
        }

        // Takes `menu` out of the context menu (kept, not destroyed).
        function takeSubmenu(menu) {
            for (let i = 0; i < count; ++i) {
                if (menuAt(i) === menu) {
                    takeMenu(i);
                    return;
                }
            }
        }

        onAboutToShow: {
            agentTargets = view.session ? view.sessionManager.agentSessionsFor(view.session) : [];
            const any = agentTargets.length > 0;
            selectedText = any ? view.session.selectionText() : "";
            lastCommand = any ? view.session.lastCommandText() : "";
            agentMenuWidth = agentTargets.reduce((widest, target) => {
                agentLabelMetrics.text = target.label;
                return Math.max(widest, agentLabelMetrics.advanceWidth + 64);
            }, 0);
            const sendItems = oneAgent ? [selectedText !== "" ? sendSelectionItem.text : "", lastCommand !== "" ? sendCommandItem.text : ""] : [];
            sendItemWidth = sendItems.reduce((widest, text) => {
                agentLabelMetrics.text = text;
                return text === "" ? widest : Math.max(widest, agentLabelMetrics.advanceWidth + 64);
            }, 0);
            takeSubmenu(selectionMenu);
            takeSubmenu(commandMenu);
            if (agentTargets.length > 1) {
                if (lastCommand !== "")
                    insertMenu(0, commandMenu);
                if (selectedText !== "")
                    insertMenu(0, selectionMenu);
            }
        }

        Controls.MenuItem {
            id: sendSelectionItem

            visible: contextMenu.oneAgent && contextMenu.selectedText !== ""
            height: visible ? implicitHeight : 0
            text: qsTr("Send Selection to Agent")
            onTriggered: view.sessionManager.sendToAgent(contextMenu.agentTargets[0].session, contextMenu.selectedText)
        }

        Controls.MenuItem {
            id: sendCommandItem

            visible: contextMenu.oneAgent && contextMenu.lastCommand !== ""
            height: visible ? implicitHeight : 0
            text: qsTr("Send Last Command to Agent")
            onTriggered: view.sessionManager.sendToAgent(contextMenu.agentTargets[0].session, contextMenu.lastCommand)
        }

        MenuSeparator {
            visible: contextMenu.agentTargets.length > 0 && (contextMenu.selectedText !== "" || contextMenu.lastCommand !== "")
            height: visible ? implicitHeight : 0
        }

        Controls.MenuItem {
            visible: !view.singleSession
            height: visible ? implicitHeight : 0
            text: qsTr("Split Side by Side")
            onTriggered: {
                view.sessionManager.activateSession(view.session);
                view.sessionManager.splitActive(Qt.Horizontal);
            }
        }

        Controls.MenuItem {
            visible: !view.singleSession
            height: visible ? implicitHeight : 0
            text: qsTr("Split Top and Bottom")
            onTriggered: {
                view.sessionManager.activateSession(view.session);
                view.sessionManager.splitActive(Qt.Vertical);
            }
        }

        MenuSeparator {
            visible: !view.singleSession
            height: visible ? implicitHeight : 0
        }

        Controls.MenuItem {
            text: qsTr("Save Buffer or Selection…")
            onTriggered: saveTextDialog.openFor(view.session, view.inputItem)
        }

        MenuSeparator {}

        Controls.MenuItem {
            text: qsTr("Copy")
            onTriggered: view.session.copySelection()
        }

        Controls.MenuItem {
            text: qsTr("Paste")
            onTriggered: view.session.paste()
        }

        Controls.MenuItem {
            text: qsTr("Select All")
            onTriggered: view.session.selectAll()
        }

        Controls.MenuItem {
            text: qsTr("Clear Buffer")
            onTriggered: view.session.clearBuffer()
        }
    }

    Controls.SaveTextDialog {
        id: saveTextDialog
    }

    Controls.AgentConnectBanner {
        session: view.session
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 12
        z: 10
    }

    Controls.AgentReadRequestBanner {
        session: view.session
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 12
        z: 11
    }
}
