import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    width: 1366
    height: 768
    color: "#0d0f16"

    property color accent: config.accent || "#d8dbe6"   // muda conforme o wallpaper
    readonly property color soft: "#f4f5fa"
    readonly property color warn: "#ffc46b"
    readonly property color bad: "#ff8a95"
    readonly property color glass: "#8c0d0f16"
    readonly property color line: "#30ffffff"
    readonly property string mono: "FiraCode Nerd Font"
    readonly property real s: Math.min(width / 1366, height / 768)
    property bool unlocked: false      // false = tela do relógio, true = login
    property string wallPath: ""

    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property date now: new Date()
    property string status: ""
    property color statusColor: accent
    property string armed: ""          // ação de energia aguardando confirmação
    property bool busy: false

    function tint(a) { return Qt.rgba(accent.r, accent.g, accent.b, a) }
    function userName() { var u = users.count ? users.itemAt(userIndex) : null; return u ? u.value : userModel.lastUser }
    function sessionName() { var e = sessions.count ? sessions.itemAt(sessionIndex) : null; return e ? e.value : "?" }
    function pickUser(i) { userIndex = i; password.text = ""; password.forceActiveFocus() }
    function nextUser() { if (users.count) pickUser((userIndex + 1) % users.count) }
    function nextSession() { if (sessions.count) sessionIndex = (sessionIndex + 1) % sessions.count }
    function login() {
        if (busy || password.text === "") return
        busy = true
        status = "verificando..."; statusColor = accent
        sddm.login(userName(), password.text, sessionIndex)
    }
    function power(action) {
        if (armed !== action) {
            armed = action
            status = "pressione de novo para confirmar: " + action; statusColor = warn
            disarm.restart()
            return
        }
        armed = ""
        if (action === "suspend") sddm.suspend()
        else if (action === "reboot") sddm.reboot()
        else sddm.powerOff()
    }

    Repeater { id: users; model: userModel; delegate: Item { property string value: model.name } }
    Repeater { id: sessions; model: sessionModel; delegate: Item { property string value: model.name } }

    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    Timer { id: disarm; interval: 3000; onTriggered: { root.armed = ""; root.status = ""; root.statusColor = root.accent } }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            password.text = ""
            root.status = "senha incorreta"; root.statusColor = root.bad
            shake.restart()
            password.forceActiveFocus()
        }
        function onLoginSucceeded() { leave.start(); root.status = "bem-vindo"; root.statusColor = root.accent }
    }

    function unlock() { unlocked = true; idle.restart() }
    function lockBack() { unlocked = false; password.text = ""; armed = "" }
    // wallpaper: o atual, ou um aleatório da sua coleção (mode=random no theme.conf)
    function chooseWallpaper() {
        var list = String(config.walls || "").split("|").filter(function (p) { return p !== "" })
        if (config.mode === "random" && list.length) {
            var i = Math.floor(Math.random() * list.length)
            var tones = String(config.accents || "").split("|")
            if (tones[i]) accent = tones[i]
            return list[i]
        }
        return config.background || ""
    }
    Timer { id: idle; interval: 45000; onTriggered: if (password.text === "" && !root.busy) root.lockBack() }


    Image {
        id: wall
        anchors.fill: parent
        source: root.wallPath ? Qt.resolvedUrl(root.wallPath) : ""
        fillMode: Image.PreserveAspectCrop
        cache: false
        clip: true
    }
    // na tela do relógio, escurece de leve; no login o centro fica livre
    Rectangle {
        anchors.fill: parent; color: "black"
        opacity: root.unlocked ? 0 : 0.22
        Behavior on opacity { NumberAnimation { duration: 500 } }
    }
    Rectangle {
        width: parent.width; height: parent.height * 0.3
        opacity: root.unlocked ? 1 : 0
        gradient: Gradient {
            GradientStop { position: 0; color: "#99000000" }
            GradientStop { position: 1; color: "#00000000" }
        }
        Behavior on opacity { NumberAnimation { duration: 400 } }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width; height: parent.height * 0.38
        opacity: root.unlocked ? 1 : 0
        gradient: Gradient {
            GradientStop { position: 0; color: "#00000000" }
            GradientStop { position: 1; color: "#b3000000" }
        }
        Behavior on opacity { NumberAnimation { duration: 400 } }
    }
    MouseArea { anchors.fill: parent; onClicked: if (!root.unlocked) root.unlock(); else password.forceActiveFocus() }

    component Pill: Rectangle {
        id: pill
        property string label
        property bool active: false
        signal clicked()
        width: cap.implicitWidth + 28 * root.s; height: 34 * root.s; radius: height / 2
        color: area.containsMouse || active ? "#cc232736" : root.glass
        border.width: 1; border.color: active ? root.accent : root.line
        Text { id: cap; anchors.centerIn: parent; text: pill.label; color: root.soft; font.family: root.mono; font.pixelSize: 12 * root.s }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pill.clicked() }
    }
    component Shade: Text {
        color: root.soft; font.family: root.mono
        style: Text.Raised; styleColor: "#80000000"
    }

    // relógio: grande no centro; no login encolhe para o canto
    Column {
        id: clock
        spacing: 6
        transformOrigin: Item.TopLeft
        scale: root.s * (root.unlocked ? 0.4 : 1)
        x: root.unlocked ? 40 * root.s : (root.width - width * root.s) / 2
        y: root.unlocked ? 28 * root.s : (root.height - height * root.s) / 2
        Behavior on scale { NumberAnimation { duration: 500; easing.type: Easing.InOutCubic } }
        Behavior on x { NumberAnimation { duration: 500; easing.type: Easing.InOutCubic } }
        Behavior on y { NumberAnimation { duration: 500; easing.type: Easing.InOutCubic } }

        Shade { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(root.now, "HH:mm"); font.pixelSize: 180; font.weight: Font.Light }
        Row {   // segundos
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 5
            Repeater {
                model: 60
                Rectangle {
                    width: 3; height: index % 5 === 0 ? 14 : 8
                    anchors.verticalCenter: parent.verticalCenter
                    color: index <= root.now.getSeconds() ? root.accent : "#59ffffff"
                }
            }
        }
        Shade {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
            text: root.now.toLocaleDateString(Qt.locale("pt_BR"), "dddd, d 'de' MMMM")
            color: root.accent; font.pixelSize: 26
        }
    }

    Shade {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - 64 * root.s
        text: "pressione qualquer tecla"
        font.pixelSize: 14 * root.s
        opacity: root.unlocked ? 0 : 0.85
        Behavior on opacity { NumberAnimation { duration: 250 } }
    }

    // sessão e energia
    Row {
        anchors.right: parent.right; anchors.rightMargin: 32 * root.s
        y: 32 * root.s; spacing: 8 * root.s
        visible: root.unlocked
        Pill { label: "F2 " + root.sessionName(); onClicked: root.nextSession() }
        Pill { label: "F10 suspender"; active: root.armed === "suspend"; onClicked: root.power("suspend") }
        Pill { label: "F11 reiniciar"; active: root.armed === "reboot"; onClicked: root.power("reboot") }
        Pill { label: "F12 desligar"; active: root.armed === "shutdown"; onClicked: root.power("shutdown") }
    }

    // login, embaixo: o centro fica para o wallpaper
    Item {
        id: panel
        width: 360; height: 210
        property real offset: 0
        x: (root.width - width) / 2 + offset
        y: root.height - height - 24 * root.s
        transformOrigin: Item.Bottom
        scale: root.s
        opacity: root.unlocked ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 300 } }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: panel; property: "offset"; to: -12; duration: 40 }
            NumberAnimation { target: panel; property: "offset"; to: 12; duration: 70 }
            NumberAnimation { target: panel; property: "offset"; to: 0; duration: 40 }
        }
        NumberAnimation { id: leave; target: root; property: "opacity"; to: 0; duration: 450 }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12
            Repeater {
                model: userModel
                Rectangle {
                    id: chip
                    readonly property bool sel: index === root.userIndex
                    width: 56; height: 56; radius: 28
                    color: root.glass
                    border.width: sel ? 2 : 1; border.color: sel ? root.accent : root.line
                    Text {
                        anchors.centerIn: parent
                        text: String(model.name).charAt(0).toUpperCase()
                        color: chip.sel ? root.accent : root.soft
                        font.family: root.mono; font.pixelSize: 22
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.pickUser(index) }
                }
            }
        }
        Shade { y: 66; anchors.horizontalCenter: parent.horizontalCenter; text: String(root.userName()); font.pixelSize: 15 }
        Rectangle {
            x: 40; y: 96; width: 280; height: 46; radius: 23
            color: root.glass; border.width: 1
            border.color: root.statusColor === root.bad ? root.bad : root.line
            TextInput {
                id: password
                anchors.fill: parent
                echoMode: TextInput.Password
                opacity: 0
                focus: true
                onAccepted: if (root.unlocked) root.login()
                onTextEdited: {
                    idle.restart()
                    if (root.statusColor === root.bad) { root.status = ""; root.statusColor = root.accent }
                }
                Keys.onPressed: (event) => {
                    // a primeira tecla só abre o login
                    if (!root.unlocked) { root.unlock(); event.accepted = true; return }
                    idle.restart()
                    if (event.key === Qt.Key_Escape) { if (password.text === "") root.lockBack(); else password.text = "" }
                    else if (event.key === Qt.Key_F2) root.nextSession()
                    else if (event.key === Qt.Key_F3 || event.key === Qt.Key_Tab) root.nextUser()
                    else if (event.key === Qt.Key_F10) root.power("suspend")
                    else if (event.key === Qt.Key_F11) root.power("reboot")
                    else if (event.key === Qt.Key_F12) root.power("shutdown")
                    else return
                    event.accepted = true
                }
            }
            Text {
                anchors.centerIn: parent
                text: password.text === "" ? "senha" : "●".repeat(Math.min(password.text.length, 24))
                color: password.text === "" ? "#99f4f5fa" : root.accent
                font.family: root.mono; font.pixelSize: 13
            }
        }
        Shade {
            y: 154; width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
            text: keyboard.capsLock ? "caps lock ligado" : root.status
            color: keyboard.capsLock ? root.warn : root.statusColor
            font.pixelSize: 12
        }
        Shade {
            y: 182; anchors.horizontalCenter: parent.horizontalCenter
            opacity: 0.65; font.pixelSize: 11
            text: {
                var l = keyboard.layouts && keyboard.layouts[keyboard.currentLayout]
                return "esc voltar  ·  tab usuário" + (l ? "  ·  teclado " + l.shortName : "")
            }
        }
    }

    Component.onCompleted: { wallPath = chooseWallpaper(); password.forceActiveFocus() }
}
