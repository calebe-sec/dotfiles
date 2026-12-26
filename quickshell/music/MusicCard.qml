import QtQuick
import QtQuick.Effects

Item {
    id: card
    property bool hasPlayer: false
    property string title: ""
    property string artist: ""
    property string source: ""
    property string art: ""
    property bool playing: false
    property real position: 0
    property real length: 0
    property bool canSeek: false
    property var levels: []          // barras do cava, 0 a 100
    property color accent: "#00f0ff"
    property color second: "#ff2a6d"
    readonly property color yellow: "#fcee0a"
    readonly property string mono: "FiraCode Nerd Font"
    signal toggle()
    signal next()
    signal previous()
    signal seek(real seconds)

    width: 560; height: 250

    function clock(s) {
        s = Math.max(0, Math.floor(s))
        return Math.floor(s / 60) + ":" + ("0" + s % 60).slice(-2)
    }

    Rectangle { anchors.fill: parent; radius: 22; color: "#d90d0f16"; border.width: 1; border.color: "#24ffffff" }
    MouseArea { anchors.fill: parent }   // clique no cartão não fecha

    // capa
    Item {
        x: 20; y: 24; width: 160; height: 160
        Rectangle {
            anchors.fill: parent; color: "#1affffff"; radius: 12; border.width: 1; border.color: "#24ffffff"
            Text { anchors.centerIn: parent; text: "♪"; color: card.accent; font.pixelSize: 64 }
        }
        Image {
            anchors.fill: parent; anchors.margins: 1
            source: card.art
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    Text {
        x: 200; y: 22; width: 336; elide: Text.ElideRight
        text: "tocando" + (card.source ? "  ·  " + card.source : "")
        textFormat: Text.PlainText
        color: card.second; font.family: card.mono; font.bold: true; font.pixelSize: 11
    }
    Text {
        x: 200; y: 46; width: 336; elide: Text.ElideRight
        text: card.hasPlayer ? card.title : "Nada tocando"
        textFormat: Text.PlainText
        color: "#eef0f8"; font.family: card.mono; font.bold: true; font.pixelSize: 19
    }
    Text {
        x: 200; y: 76; width: 336; elide: Text.ElideRight
        text: card.artist
        textFormat: Text.PlainText
        color: card.accent; font.family: card.mono; font.pixelSize: 14
    }

    // controles
    Row {
        x: 200; y: 112; spacing: 12
        Repeater {
            model: [ "prev", "play", "next" ]
            Rectangle {
                id: btn
                required property string modelData
                readonly property bool main: modelData === "play"
                width: main ? 82 : 60; height: 46; radius: 23
                color: area.containsMouse ? card.accent : "transparent"
                border.width: 1; border.color: "#24ffffff"
                scale: area.pressed ? 0.9 : 1
                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 90 } }
                Text {
                    anchors.centerIn: parent
                    text: btn.modelData === "prev" ? "\uf048" : btn.modelData === "next" ? "\uf051" : (card.playing ? "\uf04c" : "\uf04b")
                    color: area.containsMouse ? "#0d0f16" : card.accent
                    font.family: card.mono; font.pixelSize: 18
                }
                MouseArea {
                    id: area
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: btn.main ? card.toggle() : btn.modelData === "next" ? card.next() : card.previous()
                }
            }
        }
    }

    // visualizador
    Row {
        x: 200; y: 164; height: 24; spacing: 3
        Repeater {
            model: 36
            Rectangle {
                required property int index
                width: 6
                height: 2 + 22 * Math.min(100, card.levels[index] || 0) / 100
                anchors.bottom: parent.bottom
                color: card.accent
                Behavior on height { NumberAnimation { duration: 60 } }
            }
        }
    }

    // progresso (clique para pular)
    Text { x: 20; y: 204; text: card.clock(card.position); color: "#eef0f8"; font.family: card.mono; font.pixelSize: 12 }
    Text { anchors.right: parent.right; anchors.rightMargin: 24; y: 204; text: card.clock(card.length); color: "#eef0f8"; font.family: card.mono; font.pixelSize: 12 }
    Item {
        x: 72; y: 200; width: 416; height: 22
        Rectangle { y: 9; width: parent.width; height: 5; color: "#2affffff" }
        Rectangle { y: 9; height: 5; color: card.accent; width: card.length > 0 ? parent.width * Math.min(1, card.position / card.length) : 0 }
        MouseArea {
            anchors.fill: parent
            enabled: card.canSeek && card.length > 0
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: (m) => card.seek(card.length * m.x / width)
        }
    }
}
