import QtQuick

// Só o visual da ilha; os dados vêm do Island.qml
Glass {
    id: view
    property string mode: ""          // "notif", "volume", "music" ou "shot"
    property string title: ""
    property string body: ""
    property string image: ""
    property real value: 0            // volume de 0 a 1
    property bool muted: false
    property bool playing: false
    property bool urgent: false
    property int extra: 0             // notificações esperando atrás
    signal activated()
    signal dismissed()
    signal previous()
    signal toggle()
    signal next()
    signal openShot()
    signal copyShot()

    width: mode === "volume" ? 280 : mode === "music" || mode === "shot" ? 420 : 400
    height: mode === "notif" ? Math.max(56, texts.implicitHeight + 22) : mode === "music" ? 60 : mode === "shot" ? 74 : 40
    radius: Math.min(height / 2, 24)
    clip: true
    border.color: urgent && mode === "notif" ? "#ff8a95" : Theme.line
    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
    Behavior on height { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (m) => {
            if (view.mode === "shot") { view.openShot(); return }
            if (view.mode !== "notif") return
            if (m.button === Qt.LeftButton) view.activated()
            else view.dismissed()
        }
    }

    // capa ou ícone do app
    Rectangle {
        visible: view.mode !== "volume"
        x: 10; anchors.verticalCenter: parent.verticalCenter
        width: view.mode === "shot" ? 96 : 38; height: view.mode === "shot" ? 54 : 38; radius: 12; color: "#1affffff"; clip: true
        Text {
            anchors.centerIn: parent; visible: pic.status !== Image.Ready
            text: String.fromCodePoint(view.mode === "music" ? 0xf001 : 0xf0f3)
            color: Theme.accent; font.family: Theme.font; font.pixelSize: 16
        }
        Image { id: pic; anchors.fill: parent; source: view.image; sourceSize.width: 192; cache: false; fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }

    Column {
        id: texts
        visible: view.mode !== "volume"
        x: view.mode === "shot" ? 118 : 60; anchors.verticalCenter: parent.verticalCenter
        width: view.width - x - (view.mode === "music" ? 116 : view.mode === "shot" ? 82 : view.extra > 0 ? 48 : 18)
        spacing: 2
        Text {
            width: parent.width; text: view.title; textFormat: Text.PlainText; elide: Text.ElideRight
            color: Theme.text; font.family: Theme.font; font.pixelSize: 13; font.bold: true
        }
        Text {
            width: parent.width; visible: text !== ""; text: view.body; textFormat: Text.PlainText
            wrapMode: Text.Wrap; elide: Text.ElideRight; maximumLineCount: view.mode === "notif" ? 2 : 1
            color: Theme.dim; font.family: Theme.font; font.pixelSize: 11
        }
    }

    Text {
        visible: view.mode === "notif" && view.extra > 0
        anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
        text: "+" + view.extra; color: Theme.accent; font.family: Theme.font; font.pixelSize: 12
    }

    Row {
        visible: view.mode === "music"
        anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
        IconButton { width: 34; height: 34; icon: 0xf048; onClicked: view.previous() }
        IconButton { width: 34; height: 34; icon: view.playing ? 0xf04c : 0xf04b; onClicked: view.toggle() }
        IconButton { width: 34; height: 34; icon: 0xf051; onClicked: view.next() }
    }

    Row {
        visible: view.mode === "shot"
        anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
        IconButton { width: 34; height: 34; icon: 0xf06e; onClicked: view.openShot() }
        IconButton { width: 34; height: 34; icon: 0xf0c5; onClicked: view.copyShot() }
    }

    Item {
        visible: view.mode === "volume"
        anchors.fill: parent
        Text {
            x: 18; anchors.verticalCenter: parent.verticalCenter
            text: String.fromCodePoint(view.muted ? 0xf026 : 0xf028)
            color: Theme.accent; font.family: Theme.font; font.pixelSize: 15
        }
        Rectangle {
            x: 48; anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 110; height: 6; radius: 3; color: "#2affffff"
            Rectangle {
                height: 6; radius: 3; color: Theme.accent; opacity: view.muted ? 0.35 : 1
                width: parent.width * Math.max(0, Math.min(1, view.value))
                Behavior on width { NumberAnimation { duration: 120 } }
            }
        }
        Text {
            anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
            text: view.muted ? "mudo" : Math.round(view.value * 100) + "%"
            color: Theme.text; font.family: Theme.font; font.pixelSize: 12
        }
    }
}
