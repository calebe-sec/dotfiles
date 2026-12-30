import QtQuick

// "Fechando a galeria": o wallpaper vira um quadro, fecha numa linha e apaga
Item {
    id: end
    property string wallpaper: ""
    property string phrase: ""
    property color accent: "#e8c8f0"
    signal done()

    property string time: Qt.formatTime(new Date(), "HH:mm")

    Rectangle { anchors.fill: parent; color: "#050608" }

    Rectangle {
        id: frame
        anchors.horizontalCenter: parent.horizontalCenter
        width: end.width; height: end.height
        y: (end.height - height) / 2 - lift
        property real lift: 0
        property real edge: 0
        color: "#f4f5fa"
        Item {
            anchors.fill: parent; anchors.margins: frame.edge
            clip: true
            // a imagem mantém o tamanho proporcional ao quadro
            Image {
                anchors.fill: parent
                source: end.wallpaper ? "file://" + encodeURI(end.wallpaper).replace(/#/g, "%23") : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 1920
                asynchronous: false
            }
        }
    }

    Column {
        id: caption
        anchors.horizontalCenter: parent.horizontalCenter
        y: end.height * 0.72
        spacing: 6
        opacity: 0
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: end.time; color: end.accent; font.family: "FiraCode Nerd Font"; font.pixelSize: 26 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: end.phrase; color: end.accent; font.family: "FiraCode Nerd Font"; font.pixelSize: 15 }
    }

    Rectangle {
        id: beam
        anchors.centerIn: parent
        width: 0; height: 2; color: end.accent; opacity: 0
    }

    opacity: 0
    SequentialAnimation {
        running: true
        NumberAnimation { target: end; property: "opacity"; to: 1; duration: 300 }
        // vira um quadro
        ParallelAnimation {
            NumberAnimation { target: frame; property: "width"; to: end.width * 0.44; duration: 900; easing.type: Easing.InOutCubic }
            NumberAnimation { target: frame; property: "height"; to: end.height * 0.44; duration: 900; easing.type: Easing.InOutCubic }
            NumberAnimation { target: frame; property: "lift"; to: end.height * 0.06; duration: 900; easing.type: Easing.InOutCubic }
            NumberAnimation { target: frame; property: "edge"; to: 6; duration: 900 }
            SequentialAnimation {
                PauseAnimation { duration: 600 }
                NumberAnimation { target: caption; property: "opacity"; to: 1; duration: 400 }
            }
        }
        PauseAnimation { duration: 900 }
        // fecha numa linha de luz
        ParallelAnimation {
            NumberAnimation { target: frame; property: "height"; to: 0; duration: 450; easing.type: Easing.InCubic }
            NumberAnimation { target: frame; property: "lift"; to: 0; duration: 450; easing.type: Easing.InCubic }
            NumberAnimation { target: frame; property: "edge"; to: 0; duration: 250 }
            NumberAnimation { target: caption; property: "opacity"; to: 0; duration: 250 }
        }
        PropertyAction { target: beam; property: "width"; value: end.width * 0.44 }
        PropertyAction { target: beam; property: "opacity"; value: 1 }
        PropertyAction { target: frame; property: "visible"; value: false }
        NumberAnimation { target: beam; property: "width"; to: 0; duration: 500; easing.type: Easing.InOutCubic }
        ScriptAction { script: end.done() }
    }
}
