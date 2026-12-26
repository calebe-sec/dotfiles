import QtQuick

Item {
    id: bar
    property real volume: 0          // 0 a 1 (ou mais)
    property bool muted: false
    property bool shown: false
    property color accent: "#00f0ff"
    property color second: "#ff2a6d"
    readonly property color tone: muted ? "#ff003c" : (volume > 1 ? "#ffc46b" : accent)
    readonly property string mono: "FiraCode Nerd Font"
    readonly property int percent: Math.round(volume * 100)
    property real smooth: volume     // valor animado
    property real glitch: 0
    Behavior on smooth { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    width: 440; height: 96

    function show() { shown = true; hide.restart(); burst.restart() }

    Timer { id: hide; interval: 1600; onTriggered: bar.shown = false }
    SequentialAnimation {
        id: burst
        PropertyAction { target: bar; property: "glitch"; value: 0 }
        PauseAnimation { duration: 60 }
        PropertyAction { target: bar; property: "glitch"; value: 0 }
    }

    Item {
        width: parent.width; height: parent.height
        y: bar.shown ? 0 : 40
        opacity: bar.shown ? 1 : 0
        scale: bar.shown ? 1 : 0.9
        Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Rectangle { anchors.fill: parent; radius: 22; color: "#d90d0f16"; border.width: 1; border.color: "#24ffffff" }

        Text {
            x: 22; y: 16
            text: bar.muted ? "mudo" : "volume"
            color: bar.second; font.family: bar.mono; font.bold: true; font.pixelSize: 13
        }
        Item {
            anchors.right: parent.right; anchors.rightMargin: 22; y: 8
            width: num.implicitWidth; height: num.implicitHeight
            Text { x: -bar.glitch; visible: bar.glitch !== 0; text: num.text; font: num.font; color: bar.second }
            Text { x: bar.glitch; visible: bar.glitch !== 0; text: num.text; font: num.font; color: bar.tone }
            Text { id: num; text: bar.percent + "%"; color: "#eef0f8"; font.family: bar.mono; font.bold: true; font.pixelSize: 26 }
        }
        Rectangle {
            x: 22; y: 62; width: parent.width - 44; height: 8; radius: 4; color: "#2affffff"
            Rectangle { height: 8; radius: 4; color: bar.tone; width: parent.width * Math.max(0, Math.min(1, bar.smooth)); opacity: bar.muted ? 0.35 : 1 }
        }
    }
}
