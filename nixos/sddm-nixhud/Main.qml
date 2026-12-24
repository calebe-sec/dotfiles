import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    width: 1366
    height: 768
    color: "#07060f"

    readonly property color accent: config.accent || "#00f0ff"
    readonly property color second: config.second || "#ff2a6d"
    readonly property color yellow: "#fcee0a"
    readonly property color soft: "#eafcff"
    readonly property color warn: yellow
    readonly property color bad: "#ff003c"
    readonly property string mono: "FiraCode Nerd Font"
    readonly property real s: Math.min(width / 1366, height / 768)
    property bool unlocked: false      // false = tela do relógio, true = login
    property string wallPath: ""
    property real glitch: 0

    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property date now: new Date()
    property string status: "> awaiting credentials"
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
        status = "> verifying..."; statusColor = accent
        sddm.login(userName(), password.text, sessionIndex)
    }
    function power(action) {
        if (armed !== action) {
            armed = action
            status = "> press again to confirm: " + action; statusColor = warn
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
    Timer { id: disarm; interval: 3000; onTriggered: { root.armed = ""; root.status = "> awaiting credentials"; root.statusColor = root.accent } }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            password.text = ""
            root.status = "> ACCESS DENIED"; root.statusColor = root.bad
            shake.restart()
            password.forceActiveFocus()
        }
        function onLoginSucceeded() { leave.start(); root.status = "> ACCESS GRANTED"; root.statusColor = root.accent }
    }

    function unlock() { unlocked = true; burst.restart(); sweep.restart(); idle.restart() }
    function lockBack() { unlocked = false; password.text = ""; armed = ""; burst.restart(); sweep.restart() }
    // wallpaper: o atual, ou um aleatório da sua coleção (mode=random no theme.conf)
    function chooseWallpaper() {
        var list = String(config.walls || "").split("|").filter(function (p) { return p !== "" })
        if (config.mode === "random" && list.length) return list[Math.floor(Math.random() * list.length)]
        return config.background || ""
    }
    Timer { id: idle; interval: 45000; onTriggered: if (password.text === "" && !root.busy) root.lockBack() }

    // pulsos de glitch em intervalos aleatórios
    Timer {
        interval: 2200; running: true; repeat: true
        onTriggered: { interval = 900 + Math.random() * 3000; burst.restart() }
    }
    SequentialAnimation {
        id: burst
        PropertyAction { target: root; property: "glitch"; value: 9 }
        PauseAnimation { duration: 60 }
        PropertyAction { target: root; property: "glitch"; value: -6 }
        PauseAnimation { duration: 50 }
        PropertyAction { target: root; property: "glitch"; value: 0 }
    }

    // ---------- fundo: nítido na tela do relógio, desfocado no login ----------
    Image {
        id: wall
        anchors.fill: parent
        source: root.wallPath ? Qt.resolvedUrl(root.wallPath) : ""
        fillMode: Image.PreserveAspectCrop
        cache: false
        clip: true
    }
    // o desfoque só aparece por cima no login; sem zoom
    MultiEffect {
        anchors.fill: parent; source: wall
        visible: wall.status === Image.Ready && opacity > 0
        opacity: root.unlocked ? 1 : 0
        autoPaddingEnabled: false
        blurEnabled: true; blurMax: 40; blur: 0.75
        brightness: -0.28
        Behavior on opacity { NumberAnimation { duration: 600 } }
    }
    // grade, só quando não há wallpaper
    Repeater {
        model: wall.status === Image.Ready ? 0 : Math.ceil(root.width / 56)
        Rectangle { x: index * 56; width: 1; height: root.height; color: root.accent; opacity: 0.08 }
    }
    // chuva de dados no login
    Item {
        anchors.fill: parent
        opacity: root.unlocked ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 700 } }
        Repeater {
            model: Math.floor(root.width / 90)
            Text {
                x: index * 90 + 30
                font.family: root.mono; font.pixelSize: 13
                color: index % 3 === 0 ? root.second : root.accent
                opacity: 0.08 + Math.random() * 0.14
                text: {
                    var t = ""
                    for (var i = 0; i < 16; i++) t += "01アイウエオカキ<>/"[Math.floor(Math.random() * 12)] + "\n"
                    return t
                }
                NumberAnimation on y { from: -300; to: root.height; duration: 7000 + Math.random() * 9000; loops: Animation.Infinite }
            }
        }
    }
    MouseArea { anchors.fill: parent; onClicked: if (!root.unlocked) root.unlock(); else password.forceActiveFocus() }

    // forma com cantos cortados
    component Cut: Canvas {
        property color fill: "#e607060f"
        property color line: root.accent
        property real cut: 18
        onFillChanged: requestPaint()
        onLineChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var c = getContext("2d"); c.reset()
            c.beginPath()
            c.moveTo(cut, 1); c.lineTo(width - 1, 1); c.lineTo(width - 1, height - cut)
            c.lineTo(width - cut, height - 1); c.lineTo(1, height - 1); c.lineTo(1, cut)
            c.closePath()
            c.fillStyle = fill; c.fill()
            c.strokeStyle = line; c.lineWidth = 2; c.stroke()
        }
    }

    // texto com aberração cromática
    component Glitch: Item {
        id: g
        property string value
        property int size: 20
        property color tone: root.soft
        readonly property real shift: size > 40 ? 3 + root.glitch : (size > 30 ? 2 : 1) * Math.abs(root.glitch) / 6
        width: main.implicitWidth; height: main.implicitHeight
        Text { x: -g.shift; visible: g.shift !== 0; text: g.value; color: root.second; opacity: 0.75; font: main.font }
        Text { x: g.shift; visible: g.shift !== 0; text: g.value; color: root.accent; opacity: 0.75; font: main.font }
        Text { id: main; text: g.value; color: g.tone; font.family: root.mono; font.bold: true; font.pixelSize: g.size }
    }

    component Button: Item {
        id: btn
        property string label
        property color tone: root.accent
        property bool active: false
        signal clicked()
        readonly property bool hot: area.containsMouse || active
        height: 40 * root.s
        width: cap.implicitWidth + (hot ? 56 : 38) * root.s
        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
        Cut { anchors.fill: parent; cut: 12 * root.s; line: btn.tone; fill: btn.hot ? btn.tone : "#e607060f" }
        Text {
            id: cap
            anchors.centerIn: parent
            text: btn.label.toUpperCase()
            color: btn.hot ? "#07060f" : btn.tone
            font.family: root.mono; font.bold: true; font.pixelSize: 14 * root.s
        }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: btn.clicked() }
    }

    // ---------- relógio (canto superior esquerdo) ----------
    Item {
        id: clock
        x: 48 * root.s; y: 40 * root.s
        width: 420; height: 440
        transformOrigin: Item.TopLeft
        scale: root.s * (root.unlocked ? 0.52 : 1)
        Behavior on scale { NumberAnimation { duration: 700; easing.type: Easing.OutBack } }

        Rectangle { width: 6; height: 400; color: root.yellow }
        Rectangle { x: 20; width: 150; height: 26; color: root.yellow
            Text { anchors.centerIn: parent; text: "SYS_TIME //"; color: "#07060f"; font.family: root.mono; font.bold: true; font.pixelSize: 14 } }
        Glitch { x: 24; y: 24; size: 170; value: Qt.formatTime(root.now, "HH") }
        Glitch { x: 24; y: 196; size: 170; tone: root.yellow; value: Qt.formatTime(root.now, "mm") }
        Row {   // segundos em segmentos
            x: 24; y: 400; spacing: 2
            Repeater {
                model: 60
                Rectangle { width: 4; height: index % 5 === 0 ? 18 : 11; color: index <= root.now.getSeconds() ? root.accent : "#55ffffff" }
            }
        }
        Glitch { x: 24; y: 424; size: 20; value: root.now.toLocaleDateString(Qt.locale("en_US"), "dddd // MMM dd yyyy").toUpperCase() }
    }

    // ---------- menu (canto superior direito) ----------
    Column {
        y: 40 * root.s
        x: root.unlocked ? root.width - width - 40 * root.s : root.width + 20
        Behavior on x { NumberAnimation { duration: 600; easing.type: Easing.OutBack } }
        spacing: 12 * root.s
        Button { anchors.right: parent.right; label: "F2  " + root.sessionName(); tone: root.yellow; onClicked: root.nextSession() }
        Repeater {
            model: [ { key: "F10", action: "suspend" }, { key: "F11", action: "reboot" }, { key: "F12", action: "shutdown" } ]
            Button {
                anchors.right: parent.right
                label: modelData.key + "  " + modelData.action
                tone: modelData.action === "shutdown" ? root.bad : root.accent
                active: root.armed === modelData.action
                onClicked: root.power(modelData.action)
            }
        }
    }

    // ---------- aviso da tela do relógio ----------
    Glitch {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - 70 * root.s
        size: 18 * root.s
        value: "[ PRESS ANY KEY ]"
        opacity: root.unlocked ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: 250 } }
    }

    // ---------- login (parte inferior central) ----------
    Item {
        id: panel
        width: 480; height: 300
        anchors.horizontalCenter: parent.horizontalCenter
        transformOrigin: Item.Bottom
        scale: root.s
        y: root.unlocked ? root.height - height - 36 * root.s : root.height + 80
        opacity: root.unlocked ? 1 : 0
        Behavior on y { NumberAnimation { duration: 650; easing.type: Easing.OutBack } }
        Behavior on opacity { NumberAnimation { duration: 300 } }
        property real offset: 0
        transform: Translate { x: panel.offset + root.glitch * 0.4 }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: panel; property: "offset"; to: -20; duration: 40 }
            NumberAnimation { target: panel; property: "offset"; to: 20; duration: 70 }
            NumberAnimation { target: panel; property: "offset"; to: -10; duration: 60 }
            NumberAnimation { target: panel; property: "offset"; to: 0; duration: 40 }
        }
        NumberAnimation { id: leave; target: root; property: "opacity"; to: 0; duration: 450 }

        // seletor de usuário
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 14
            Repeater {
                model: userModel
                Item {
                    id: chip
                    property bool sel: index === root.userIndex
                    width: 84; height: 84
                    scale: sel ? 1 : 0.76
                    opacity: sel ? 1 : 0.6
                    Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutBack } }
                    Cut { anchors.fill: parent; cut: 20; line: chip.sel ? root.yellow : root.accent; fill: chip.sel ? root.accent : "#e607060f" }
                    Text {
                        anchors.centerIn: parent
                        text: String(model.name).charAt(0).toUpperCase()
                        color: chip.sel ? "#07060f" : root.accent
                        font.family: root.mono; font.bold: true; font.pixelSize: 40
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.pickUser(index) }
                }
            }
        }
        Glitch { y: 102; anchors.horizontalCenter: parent.horizontalCenter; size: 24; value: "ID > " + String(root.userName()).toUpperCase() }

        Item {
            id: field
            y: 148; width: 480; height: 66
            Cut { x: 8; y: 8; width: parent.width; height: parent.height; cut: 20; line: root.second; fill: "transparent" }
            Cut {
                anchors.fill: parent; cut: 20; fill: "#f20d0b1c"
                line: root.statusColor === root.bad ? root.bad : (keyboard.capsLock ? root.yellow : root.accent)
            }
            Rectangle { width: 62; height: parent.height - 2; y: 1; x: 20; color: "transparent"
                Text { anchors.centerIn: parent; text: ">_"; color: root.yellow; font.family: root.mono; font.bold: true; font.pixelSize: 22 } }
            TextInput {
                id: password
                anchors.fill: parent
                echoMode: TextInput.Password
                opacity: 0
                focus: true
                onAccepted: if (root.unlocked) root.login()
                onTextEdited: {
                    idle.restart()
                    if (root.statusColor === root.bad) { root.status = "> awaiting credentials"; root.statusColor = root.accent }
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
            Row {
                x: 88; anchors.verticalCenter: parent.verticalCenter; spacing: 6
                Repeater {
                    model: Math.min(password.text.length, 20)
                    Rectangle {
                        width: 12; height: 28; color: index % 2 ? root.accent : root.second
                        NumberAnimation on scale { from: 1.8; to: 1; duration: 180 }
                    }
                }
                Rectangle {
                    width: 12; height: 28; color: root.soft
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        PauseAnimation { duration: 450 }
                        PropertyAction { value: 0 }
                        PauseAnimation { duration: 450 }
                        PropertyAction { value: 1 }
                    }
                }
            }
            Text {
                anchors.right: parent.right; anchors.rightMargin: 24; anchors.verticalCenter: parent.verticalCenter
                visible: password.text === ""
                text: "ENTER PASSKEY"; color: root.soft; opacity: 0.55
                font.family: root.mono; font.pixelSize: 14
            }
        }
        Glitch {
            y: 236; anchors.horizontalCenter: parent.horizontalCenter; size: 16
            tone: keyboard.capsLock ? root.yellow : root.statusColor
            value: keyboard.capsLock ? "> CAPS LOCK ON" : root.status
        }
        Text {
            y: 270; anchors.horizontalCenter: parent.horizontalCenter
            color: root.soft; opacity: 0.7; font.family: root.mono; font.pixelSize: 12
            text: {
                var l = keyboard.layouts && keyboard.layouts[keyboard.currentLayout]
                return "ESC BACK  //  TAB USER" + (l ? "  //  KEYBOARD: " + l.shortName.toUpperCase() : "")
            }
        }
    }

    // varredura da transição e scanlines
    Rectangle {
        id: bar
        width: parent.width; height: 6; y: -10; color: root.accent; opacity: 0.8
        NumberAnimation { id: sweep; target: bar; property: "y"; from: -10; to: root.height + 10; duration: 500 }
    }
    Repeater {
        model: Math.ceil(root.height / 4)
        Rectangle { y: index * 4; width: root.width; height: 1; color: "black"; opacity: 0.14 }
    }

    Component.onCompleted: { wallPath = chooseWallpaper(); password.forceActiveFocus() }
}
