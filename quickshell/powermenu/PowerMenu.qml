import QtQuick

Item {
    id: root
    property color accent: "#00f0ff"
    property color second: "#ff2a6d"
    readonly property color yellow: "#fcee0a"
    readonly property color bad: "#ff003c"
    readonly property string mono: "FiraCode Nerd Font"
    readonly property real s: Math.min(width / 1366, height / 768)
    property int current: 0
    property int armed: -1
    property string wallpaper: ""
    property string leaving: ""     // "shutdown" ou "reboot" durante a animação
    property bool open: false
    signal run(string id)
    signal finished()

    readonly property var actions: [
        { id: "lock",     name: "LOCK",     key: "L", icon: "\uf023",     confirm: false },
        { id: "suspend",  name: "SUSPEND",  key: "S", icon: "\uf186",     confirm: false },
        { id: "logout",   name: "LOGOUT",   key: "E", icon: "\uf08b",      confirm: true },
        { id: "reboot",   name: "REBOOT",   key: "R", icon: "\uf01e",     confirm: true },
        { id: "shutdown", name: "SHUTDOWN", key: "P", icon: "\uf011",    confirm: true }
    ]

    function select(i) {
        var n = actions.length
        i = (i + n) % n
        if (i !== current) { current = i; armed = -1 }
    }
    function activate(i) {
        select(i)
        if (actions[i].confirm && armed !== i) { armed = i; return }
        if (actions[i].id === "shutdown" || actions[i].id === "reboot") { leaving = actions[i].id; return }
        run(actions[i].id)
        close()
    }
    function close() { open = false; closing.start() }

    focus: true
    Keys.onPressed: (e) => {
        // durante a animação só o ESC vale, e cancela
        if (leaving !== "") {
            if (e.key === Qt.Key_Escape) finished()
            e.accepted = true
            return
        }
        if (e.key === Qt.Key_Left) select(current - 1)
        else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) select(current + 1)
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) activate(current)
        else if (e.key === Qt.Key_Escape || e.key === Qt.Key_Q) close()
        else {
            for (var i = 0; i < actions.length; i++)
                if (e.text.toUpperCase() === actions[i].key) { activate(i); e.accepted = true; return }
            return
        }
        e.accepted = true
    }
    Timer { id: closing; interval: 250; onTriggered: root.finished() }
    Component.onCompleted: { open = true; forceActiveFocus() }

    Rectangle {
        anchors.fill: parent; color: "#05060a"
        opacity: root.open ? 0.6 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }
    MouseArea { anchors.fill: parent; onClicked: root.close() }

    Column {
        anchors.centerIn: parent
        spacing: 24
        scale: root.s
        opacity: root.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 14
            Repeater {
                model: root.actions
                Rectangle {
                    id: card
                    required property int index
                    required property var modelData
                    readonly property bool sel: root.current === index
                    width: 112; height: 112; radius: 24
                    color: sel ? "#e6161926" : "#b30d0f16"
                    border.width: 1; border.color: sel ? root.accent : "#24ffffff"
                    Behavior on color { ColorAnimation { duration: 150 } }
                    Column {
                        anchors.centerIn: parent
                        spacing: 10
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: card.modelData.icon
                            color: card.sel ? root.accent : "#eef0f8"
                            font.family: root.mono; font.pixelSize: 32
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: card.modelData.name.toLowerCase() + "  " + card.modelData.key.toLowerCase()
                            color: "#99eef0f8"
                            font.family: root.mono; font.pixelSize: 11
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: root.select(card.index)
                        onClicked: root.activate(card.index)
                    }
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.armed >= 0 ? "pressione de novo para confirmar: " + root.actions[root.armed].name.toLowerCase()
                                  : "← →  escolher   ·   enter  confirmar   ·   esc  fechar"
            color: root.armed >= 0 ? root.accent : "#99eef0f8"
            font.family: root.mono; font.pixelSize: 13
        }
    }

    Loader {
        anchors.fill: parent
        active: root.leaving !== ""
        sourceComponent: Component {
            Farewell {
                wallpaper: root.wallpaper
                accent: root.accent
                phrase: root.leaving === "reboot" ? "reabrindo em instantes" : "fim da exposição"
                onDone: { root.run(root.leaving); giveUp.start() }
            }
        }
    }
    // se o sistema não desligar, fecha a tela preta sozinho
    Timer { id: giveUp; interval: 8000; onTriggered: root.finished() }
}
