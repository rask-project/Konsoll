import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Konsoll.Terminal

ApplicationWindow {
    id: window

    width: 900
    height: 560
    visible: true
    title: terminal.title !== "" ? terminal.title : qsTr("Embedded terminal")

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Label {
            id: status

            Layout.fillWidth: true
            padding: 8
            text: qsTr("Folder: %1").arg(terminal.currentDirectory)
        }

        Terminal {
            id: terminal

            Layout.fillWidth: true
            Layout.fillHeight: true
            focus: true
            handlesFileLinks: true

            onFileLinkActivated: (path, line, column) => status.text = qsTr("Open %1 at %2:%3").arg(path).arg(line).arg(column)
            onFinished: exitCode => window.close()
        }
    }
}
