import QtQuick

Item {
    id: card
    property string app: ""
    property string title: ""
    property string body: ""
    property string icon: ""
    property int urgency: 1          // 0 baixa, 1 normal, 2 crítica
    property int timeout: 6000       // 0 = só sai no clique
    property color accent: "#00f0ff"
    property color second: "#ff2a6d"
    readonly property color tone: urgency === 2 ? "#ff003c" : accent
    readonly property string mono: "FiraCode Nerd Font"
    property real remaining: 1           // tempo restante, de 1 a 0
    property real glitch: 0
    property bool byTimeout: false
    signal closed(bool expired)
    signal activated()

    width: 400
    height: Math.max(92, content.implicitHeight + 34)

    function close(expired) {
        if (leave.running) return
        byTimeout = expired
        leave.start()
    }
    function restart() { remaining = 1; if (timeout > 0) countdown.restart(); burst.restart() }

    Item {
        id: slide
        width: parent.width; height: parent.height
        x: card.width + 40

        Canvas {
            anchors.fill: parent
            property color line: card.tone
            onLineChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                var c = getContext("2d"), k = 18, w = width, h = height; c.reset()
                c.beginPath()
                c.moveTo(k, 1); c.lineTo(w - 1, 1); c.lineTo(w - 1, h - k)
                c.lineTo(w - k, h - 1); c.lineTo(1, h - 1); c.lineTo(1, k); c.closePath()
                c.fillStyle = "#f207060f"; c.fill()
                c.strokeStyle = line; c.lineWidth = 2; c.stroke()
            }
        }
        Rectangle { x: 18; y: -3; width: 70; height: 6; color: "#fcee0a" }

        Image {
            id: pic
            x: 16; y: 20; width: 44; height: 44
            source: card.icon
            sourceSize: Qt.size(88, 88)
            fillMode: Image.PreserveAspectFit
            visible: status === Image.Ready
        }
        Text {
            x: 16; y: 20; width: 44; horizontalAlignment: Text.AlignHCenter
            visible: !pic.visible
            text: card.urgency === 2 ? "!" : ">_"
            color: card.tone; font.family: card.mono; font.bold: true; font.pixelSize: 26
        }

        Column {
            id: content
            x: 74; y: 14; width: card.width - 92
            spacing: 4
            Text {
                width: parent.width
                text: "// " + (card.app || "system").toUpperCase()
                textFormat: Text.PlainText; elide: Text.ElideRight
                color: card.second; font.family: card.mono; font.pixelSize: 11
            }
            Item {
                width: parent.width; height: head.implicitHeight
                Text { x: -card.glitch; width: parent.width; visible: card.glitch !== 0; text: head.text; textFormat: Text.PlainText; elide: Text.ElideRight; color: card.second; font: head.font }
                Text { x: card.glitch; width: parent.width; visible: card.glitch !== 0; text: head.text; textFormat: Text.PlainText; elide: Text.ElideRight; color: card.tone; font: head.font }
                Text { id: head; width: parent.width; text: card.title; textFormat: Text.PlainText; elide: Text.ElideRight; color: "#eafcff"; font.family: card.mono; font.bold: true; font.pixelSize: 15 }
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: card.body
                textFormat: Text.PlainText
                wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight
                color: "#ccd6e0"; font.family: card.mono; font.pixelSize: 13
            }
        }
        // barra do tempo restante
        Rectangle {
            x: 14; y: parent.height - 7; height: 3
            width: (parent.width - 42) * card.remaining
            visible: card.timeout > 0
            color: card.tone
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: (m) => {
                if (m.button === Qt.LeftButton) card.activated()
                card.close(false)
            }
        }
    }

    // para o tempo enquanto o mouse está em cima
    NumberAnimation {
        id: countdown
        target: card; property: "remaining"; from: 1; to: 0
        duration: Math.max(1, card.timeout)
        paused: running && area.containsMouse
        onFinished: card.close(true)
    }
    NumberAnimation { id: enter; target: slide; property: "x"; to: 0; duration: 450; easing.type: Easing.OutBack }
    SequentialAnimation {
        id: leave
        NumberAnimation { target: slide; property: "x"; to: card.width + 40; duration: 260; easing.type: Easing.InBack }
        ScriptAction { script: card.closed(card.byTimeout) }
    }
    SequentialAnimation {
        id: burst
        PauseAnimation { duration: 250 }
        PropertyAction { target: card; property: "glitch"; value: 6 }
        PauseAnimation { duration: 70 }
        PropertyAction { target: card; property: "glitch"; value: -4 }
        PauseAnimation { duration: 60 }
        PropertyAction { target: card; property: "glitch"; value: 0 }
    }
    Component.onCompleted: { enter.start(); restart() }
}
