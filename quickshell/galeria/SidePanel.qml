import QtQuick
import Quickshell
import Quickshell.Wayland

// Coluna de ícones que surge quando o mouse toca a borda
PanelWindow {
    id: win
    property bool rightSide: false
    property var entries: []
    property bool open: false
    property string hint: ""
    signal picked(var entry)

    anchors { left: !rightSide; right: rightSide }
    implicitWidth: 210
    implicitHeight: column.implicitHeight + 20
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "galeria"

    // fechado: só uma faixa de 3 px na borda recebe o mouse
    mask: Region { item: hit }
    Item {
        id: hit
        x: win.rightSide ? win.width - width : 0
        width: win.open ? win.width : 3
        height: win.height
    }

    Item {
        anchors.fill: parent
        HoverHandler {
            onHoveredChanged: {
                if (hovered) { closing.stop(); win.open = true }
                else closing.restart()
            }
        }
        Timer { id: closing; interval: 250; onTriggered: { win.open = false; win.hint = "" } }

        Glass {
            id: panel
            width: 60; height: parent.height
            x: win.rightSide ? (win.open ? win.width - width - 10 : win.width + 4)
                         : (win.open ? 10 : -width - 4)
            opacity: win.open ? 1 : 0
            Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 180 } }

            Column {
                id: column
                anchors.centerIn: parent
                spacing: 4
                Repeater {
                    model: win.entries
                    IconButton {
                        required property var modelData
                        icon: modelData.icon
                        onHoveredChanged: if (hovered) win.hint = modelData.name
                        onClicked: { win.open = false; win.picked(modelData) }
                    }
                }
            }
        }
        // nome do item sob o mouse
        Glass {
            visible: win.open && win.hint !== ""
            anchors.verticalCenter: parent.verticalCenter
            x: win.rightSide ? win.width - 78 - width : 78
            width: tip.implicitWidth + 24; height: 30; radius: 15
            Text { id: tip; anchors.centerIn: parent; text: win.hint; color: Theme.text; font.family: Theme.font; font.pixelSize: 12 }
        }
    }
}
