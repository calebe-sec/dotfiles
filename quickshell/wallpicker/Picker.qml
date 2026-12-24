import QtQuick
import QtQuick.Effects
import Qt.labs.folderlistmodel

Item {
    id: root
    property string folder
    property string currentPath
    property color accent: "#cba6f7"
    property color surface: "#11111b"
    property color textColor: "#cdd6f4"
    property bool open: false
    signal chosen(string path)
    signal finished()

    readonly property real cardW: width * 0.38
    readonly property real cardH: cardW * 9 / 16

    function close() { if (!closing.running) { open = false; closing.start() } }
    function apply() {
        if (!files.count) return
        chosen(files.get(view.currentIndex, "filePath"))
        close()
    }

    focus: true
    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Left || e.key === Qt.Key_H || e.key === Qt.Key_A) view.decrementCurrentIndex()
        else if (e.key === Qt.Key_Right || e.key === Qt.Key_L || e.key === Qt.Key_D) view.incrementCurrentIndex()
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) apply()
        else if (e.key === Qt.Key_Escape || e.key === Qt.Key_Q) close()
        else return
        e.accepted = true
    }

    Timer { id: closing; interval: 260; onTriggered: root.finished() }
    Component.onCompleted: { open = true; forceActiveFocus() }

    FolderListModel {
        id: files
        folder: root.folder
        showDirs: false
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.gif"]
        caseSensitive: false
        onStatusChanged: if (status === FolderListModel.Ready) restore.restart()
    }
    // começa no wallpaper atual, sem animar até lá
    Timer {
        id: restore
        interval: 30
        onTriggered: {
            view.highlightMoveDuration = 0
            for (var i = 0; i < files.count; i++)
                if (files.get(i, "filePath") === root.currentPath) view.currentIndex = i
            enable.restart()
        }
    }
    Timer { id: enable; interval: 60; onTriggered: view.highlightMoveDuration = 420 }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: root.open ? 0.62 : 0
        Behavior on opacity { NumberAnimation { duration: 250 } }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: root.close()
        onWheel: (w) => (w.angleDelta.y > 0 || w.angleDelta.x > 0) ? view.decrementCurrentIndex() : view.incrementCurrentIndex()
    }

    PathView {
        id: view
        anchors.fill: parent
        model: files
        pathItemCount: Math.min(7, files.count)
        preferredHighlightBegin: 0.5
        preferredHighlightEnd: 0.5
        highlightRangeMode: PathView.StrictlyEnforceRange
        snapMode: PathView.SnapToItem
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.86
        Behavior on opacity { NumberAnimation { duration: 250 } }
        Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.OutBack } }

        path: Path {
            startX: view.width * 0.06; startY: view.height / 2
            PathAttribute { name: "size"; value: 0.42 }
            PathAttribute { name: "depth"; value: 1 }
            PathAttribute { name: "shade"; value: 0.65 }
            PathAttribute { name: "tilt"; value: 48 }
            PathLine { x: view.width * 0.26; y: view.height / 2 }
            PathAttribute { name: "size"; value: 0.68 }
            PathAttribute { name: "depth"; value: 50 }
            PathAttribute { name: "shade"; value: 0.38 }
            PathAttribute { name: "tilt"; value: 36 }
            PathLine { x: view.width * 0.5; y: view.height / 2 }
            PathAttribute { name: "size"; value: 1.12 }
            PathAttribute { name: "depth"; value: 100 }
            PathAttribute { name: "shade"; value: 0 }
            PathAttribute { name: "tilt"; value: 0 }
            PathLine { x: view.width * 0.74; y: view.height / 2 }
            PathAttribute { name: "size"; value: 0.68 }
            PathAttribute { name: "depth"; value: 50 }
            PathAttribute { name: "shade"; value: 0.38 }
            PathAttribute { name: "tilt"; value: -36 }
            PathLine { x: view.width * 0.94; y: view.height / 2 }
            PathAttribute { name: "size"; value: 0.42 }
            PathAttribute { name: "depth"; value: 1 }
            PathAttribute { name: "shade"; value: 0.65 }
            PathAttribute { name: "tilt"; value: -48 }
        }

        delegate: Item {
            id: card
            required property int index
            required property url fileUrl
            width: root.cardW; height: root.cardH
            z: PathView.depth ?? 0
            scale: PathView.size ?? 0.4
            visible: PathView.onPath
            transform: Rotation {
                origin.x: card.width / 2; origin.y: card.height / 2
                axis { x: 0; y: 1; z: 0 }
                angle: card.PathView.tilt ?? 0
            }

            Image {
                id: pic
                anchors.fill: parent
                source: card.fileUrl
                sourceSize.width: 960
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: false
            }
            Rectangle { id: mask; anchors.fill: parent; radius: 22; visible: false; layer.enabled: true }
            Rectangle { anchors.fill: parent; radius: 22; color: root.surface }
            MultiEffect { anchors.fill: parent; source: pic; maskEnabled: true; maskSource: mask }
            Rectangle { anchors.fill: parent; radius: 22; color: "black"; opacity: card.PathView.shade ?? 0 }
            Rectangle {
                anchors.fill: parent; radius: 22; color: "transparent"
                border.width: card.PathView.isCurrentItem ? 3 : 1
                border.color: card.PathView.isCurrentItem ? root.accent : "#40ffffff"
                Behavior on border.color { ColorAnimation { duration: 200 } }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: card.PathView.isCurrentItem ? root.apply() : view.currentIndex = card.index
            }
        }
    }

    // nome do arquivo e ajuda
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height / 2 + root.cardH * 0.56 + 34
        width: caption.implicitWidth + 48; height: 42; radius: 21
        color: root.surface
        border.color: root.accent; border.width: 1
        opacity: root.open ? 1 : 0
        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Text {
            id: caption
            anchors.centerIn: parent
            color: root.textColor
            font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 15
            text: files.count ? (view.currentIndex + 1) + "/" + files.count + "  " + files.get(view.currentIndex, "fileName")
                              : "No images in " + root.folder.replace("file://", "")
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 36
        color: root.textColor; opacity: 0.6
        font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13
        text: "← →  browse    ENTER  apply    ESC  close"
    }
}
