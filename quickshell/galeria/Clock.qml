import QtQuick
import Quickshell
import Quickshell.Wayland

// Relógio no canto, atrás das janelas: só aparece com a área de trabalho livre
PanelWindow {
    id: win
    property date now: new Date()
    anchors { bottom: true; right: true }
    margins { bottom: 16; right: 16 }
    implicitWidth: 96; implicitHeight: 34
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "galeria"

    Timer { interval: 1000; running: true; repeat: true; onTriggered: win.now = new Date() }
    Glass {
        anchors.fill: parent; radius: 17
        Text {
            anchors.centerIn: parent
            text: Qt.formatTime(win.now, "HH:mm")
            color: Theme.text; font.family: Theme.font; font.pixelSize: 14
        }
    }
}
