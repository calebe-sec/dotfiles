import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

// Barra que desce quando o mouse toca o topo, no centro da tela
PanelWindow {
    id: win
    property bool open: false
    property string vpn: ""
    property string net: ""
    property string cpu: "0"
    property string mem: "0"
    property date now: new Date()
    signal power()
    readonly property var sink: Pipewire.defaultAudioSink

    anchors { top: true }
    implicitWidth: 900
    implicitHeight: 60
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "galeria"

    mask: Region { item: hit }
    Item { id: hit; width: win.width; height: win.open ? win.height : 3 }

    PwObjectTracker { objects: [win.sink] }
    Timer { interval: 1000; running: win.open; repeat: true; triggeredOnStart: true; onTriggered: win.now = new Date() }

    // coleta os dados só enquanto a barra está aberta
    Process {
        id: stats
        command: ["sh", "-c", "v=$(ip -4 -o addr show tun0 2>/dev/null | awk '{sub(/\\/.*/,\"\",$4); print $4; exit}')\nn=$(nmcli -t -f NAME connection show --active 2>/dev/null | grep -vE '^(lo$|tun|docker|br-)' | head -n1)\nread -r _ a b c d e _ < /proc/stat; sleep 0.3; read -r _ f g h i j _ < /proc/stat\nt=$((f+g+h+i+j-a-b-c-d-e))\nm=$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{printf \"%d\", 100*(t-a)/t}' /proc/meminfo)\nprintf '%s\\n%s\\n%s\\n%s\\n' \"$v\" \"$n\" \"$((t>0 ? 100*(t-(i+j-d-e))/t : 0))\" \"$m\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.split("\n")
                win.vpn = p[0] || ""; win.net = p[1] || ""; win.cpu = p[2] || "0"; win.mem = p[3] || "0"
            }
        }
    }
    Timer { interval: 3000; running: win.open; repeat: true; triggeredOnStart: true; onTriggered: stats.running = true }

    component Label: Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        color: Theme.text; font.family: Theme.font; font.pixelSize: 12
    }

    Item {
        anchors.fill: parent
        HoverHandler {
            onHoveredChanged: {
                if (hovered) { closing.stop(); win.open = true }
                else closing.restart()
            }
        }
        Timer { id: closing; interval: 350; onTriggered: win.open = false }

        Glass {
            anchors.horizontalCenter: parent.horizontalCenter
            width: row.implicitWidth + 36; height: 40; radius: 20
            y: win.open ? 10 : -height - 4
            opacity: win.open ? 1 : 0
            Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 180 } }

            Row {
                id: row
                anchors.centerIn: parent
                height: parent.height
                spacing: 16
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    Repeater {
                        model: Math.max(5, Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 0)
                        Rectangle {
                            required property int index
                            readonly property int ws: index + 1
                            readonly property bool active: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === ws
                            anchors.verticalCenter: parent.verticalCenter
                            width: active ? 22 : 8; height: 8; radius: 4
                            color: active ? Theme.accent : Theme.dim
                            Behavior on width { NumberAnimation { duration: 180 } }
                            MouseArea { anchors.fill: parent; anchors.margins: -5; cursorShape: Qt.PointingHandCursor; onClicked: Hyprland.dispatch("workspace " + parent.ws) }
                        }
                    }
                }
                Label { text: Qt.formatDateTime(win.now, "HH:mm  ·  dd/MM") }
                Label {
                    text: !win.sink || !win.sink.audio ? "vol --" : win.sink.audio.muted ? "mudo" : "vol " + Math.round(win.sink.audio.volume * 100) + "%"
                    MouseArea {
                        anchors.fill: parent; anchors.margins: -8
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached(["pavucontrol"])
                        onWheel: (w) => {
                            if (win.sink && win.sink.audio)
                                win.sink.audio.volume = Math.max(0, Math.min(1, win.sink.audio.volume + (w.angleDelta.y > 0 ? 0.05 : -0.05)))
                        }
                    }
                }
                Label {
                    text: win.net || "sem rede"
                    elide: Text.ElideRight; width: Math.min(implicitWidth, 130)
                    MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["nm-connection-editor"]) }
                }
                Label {
                    visible: win.vpn !== ""
                    color: Theme.accent
                    text: "vpn " + win.vpn
                    // clique copia o IP
                    MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: Quickshell.execDetached(["wl-copy", win.vpn]) }
                }
                Label { color: Theme.dim; text: "cpu " + win.cpu + "%  ram " + win.mem + "%" }
                IconButton { anchors.verticalCenter: parent.verticalCenter; width: 28; height: 28; icon: 0xf011; onClicked: win.power() }
            }
        }
    }
}
