import QtQuick

Item {
    id: bar
    property real volume: 0          // 0 a 1 (ou mais)
    property bool muted: false
    property bool shown: false
    property color accent: "#00f0ff"
    property color second: "#ff2a6d"
    readonly property color tone: muted ? "#ff003c" : (volume > 1 ? "#fcee0a" : accent)
    readonly property string mono: "FiraCode Nerd Font"
    readonly property int percent: Math.round(volume * 100)
    property real smooth: volume     // valor animado
    property real glitch: 0
    Behavior on smooth { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    width: 440; height: 96

    function show() { shown = true; hide.restart(); burst.restart() }
    onToneChanged: frame.requestPaint()

    Timer { id: hide; interval: 1600; onTriggered: bar.shown = false }
    SequentialAnimation {
        id: burst
        PropertyAction { target: bar; property: "glitch"; value: 4 }
        PauseAnimation { duration: 60 }
        PropertyAction { target: bar; property: "glitch"; value: 0 }
    }

    Item {
        width: parent.width; height: parent.height
        y: bar.shown ? 0 : 40
        opacity: bar.shown ? 1 : 0
        scale: bar.shown ? 1 : 0.9
        Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Canvas {
            id: frame
            anchors.fill: parent
            onPaint: {
                var c = getContext("2d"), k = 20, w = width, h = height; c.reset()
                c.beginPath()
                c.moveTo(k, 1); c.lineTo(w - 1, 1); c.lineTo(w - 1, h - k)
                c.lineTo(w - k, h - 1); c.lineTo(1, h - 1); c.lineTo(1, k); c.closePath()
                c.fillStyle = "#f207060f"; c.fill()
                c.strokeStyle = bar.tone; c.lineWidth = 2; c.stroke()
            }
        }
        Rectangle { x: 20; y: -3; width: 90; height: 6; color: "#fcee0a" }

        Text {
            x: 22; y: 16
            text: bar.muted ? "// AUDIO MUTED" : "// AUDIO_OUT"
            color: bar.second; font.family: bar.mono; font.bold: true; font.pixelSize: 13
        }
        Item {
            anchors.right: parent.right; anchors.rightMargin: 22; y: 8
            width: num.implicitWidth; height: num.implicitHeight
            Text { x: -bar.glitch; visible: bar.glitch !== 0; text: num.text; font: num.font; color: bar.second }
            Text { x: bar.glitch; visible: bar.glitch !== 0; text: num.text; font: num.font; color: bar.tone }
            Text { id: num; text: bar.percent + "%"; color: "#eafcff"; font.family: bar.mono; font.bold: true; font.pixelSize: 26 }
        }
        // 25 segmentos inclinados
        Row {
            x: 26; y: 52; spacing: 5
            Repeater {
                model: 25
                Rectangle {
                    readonly property bool on: index < Math.round(Math.min(1, bar.smooth) * 25)
                    width: 11; height: 26
                    color: on ? bar.tone : "#2a2740"
                    opacity: on && bar.muted ? 0.35 : 1
                    transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.25, 0, 6, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                }
            }
        }
    }
}
