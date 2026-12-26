import QtQuick

Rectangle {
    id: btn
    property int icon
    property string label: ""
    signal clicked()
    width: 44; height: 44; radius: 12
    color: area.containsMouse ? Theme.hover : "transparent"
    Text {
        anchors.centerIn: parent
        text: String.fromCodePoint(btn.icon)
        textFormat: Text.PlainText
        color: area.containsMouse ? Theme.accent : Theme.text
        font.family: Theme.font; font.pixelSize: 19
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
    readonly property bool hovered: area.containsMouse
}
