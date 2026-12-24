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
        run(actions[i].id)
        close()
    }
    function close() { open = false; closing.start() }

    focus: true
    Keys.onPressed: (e) => {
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
        anchors.fill: parent; color: "#05040b"
        opacity: root.open ? 0.82 : 0
        Behavior on opacity { NumberAnimation { duration: 220 } }
    }
    MouseArea { anchors.fill: parent; onClicked: root.close() }

    Column {
        anchors.centerIn: parent
        spacing: 34
        scale: root.s * (root.open ? 1 : 0.85)
        opacity: root.open ? 1 : 0
        Behavior on scale { NumberAnimation { duration: 400; easing.type: Easing.OutBack } }
        Behavior on opacity { NumberAnimation { duration: 220 } }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "// SYSTEM_POWER //"
            color: root.yellow; font.family: root.mono; font.bold: true; font.pixelSize: 26
        }

        Row {
            spacing: 18
            height: 250
            Repeater {
                model: root.actions
                Item {
                    id: card
                    required property int index
                    required property var modelData
                    readonly property bool sel: root.current === index
                    readonly property color tone: modelData.id === "shutdown" ? root.bad : root.accent
                    width: sel ? 220 : 150
                    height: sel ? 250 : 210
                    anchors.verticalCenter: parent.verticalCenter
                    Behavior on width { NumberAnimation { duration: 280; easing.type: Easing.OutBack } }
                    Behavior on height { NumberAnimation { duration: 280; easing.type: Easing.OutBack } }

                    Canvas {
                        anchors.fill: parent
                        property color line: card.tone
                        property bool filled: card.sel
                        onLineChanged: requestPaint()
                        onFilledChanged: requestPaint()
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()
                        onPaint: {
                            var c = getContext("2d"), k = 30, w = width, h = height; c.reset()
                            c.beginPath()
                            c.moveTo(k, 1); c.lineTo(w - 1, 1); c.lineTo(w - 1, h - k)
                            c.lineTo(w - k, h - 1); c.lineTo(1, h - 1); c.lineTo(1, k); c.closePath()
                            c.fillStyle = filled ? line : "#e607060f"; c.fill()
                            c.strokeStyle = line; c.lineWidth = 2; c.stroke()
                        }
                    }
                    Rectangle { visible: card.sel; x: 30; y: -10; width: 90; height: 7; color: root.yellow }
                    Column {
                        anchors.centerIn: parent
                        spacing: 16
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: card.modelData.icon
                            color: card.sel ? "#07060f" : card.tone
                            font.family: root.mono; font.pixelSize: card.sel ? 76 : 48
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: card.modelData.name
                            color: card.sel ? "#07060f" : "#eafcff"
                            font.family: root.mono; font.bold: true; font.pixelSize: card.sel ? 24 : 16
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "[" + card.modelData.key + "]"
                            color: card.sel ? "#07060f" : root.second
                            font.family: root.mono; font.pixelSize: 13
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
            text: root.armed >= 0 ? "> PRESS AGAIN TO CONFIRM: " + root.actions[root.armed].name
                                  : "← → SELECT  //  ENTER CONFIRM  //  ESC CANCEL"
            color: root.armed >= 0 ? root.yellow : "#99eafcff"
            font.family: root.mono; font.pixelSize: 15
        }
    }
}
