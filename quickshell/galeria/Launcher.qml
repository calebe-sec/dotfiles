import QtQuick
import Quickshell
import Quickshell.Wayland

// Busca central (SUPER + M): apps, ou "yt termo", "gh termo"...
PanelWindow {
    id: win
    property int current: 0
    visible: false
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "galeria"

    function show(prefill) {
        visible = true
        input.text = prefill || ""
        current = 0
        input.forceActiveFocus()
    }
    function toggle() { if (visible) visible = false; else show("") }
    function web(url) { Quickshell.execDetached(["brave", url]) }

    readonly property var results: {
        const q = input.text.trim()
        const sp = input.text.indexOf(" ")
        const head = sp > 0 ? input.text.slice(0, sp).toLowerCase() : ""
        const s = Config.searches.find(x => x.key === head)
        if (s) {
            const term = input.text.slice(sp + 1).trim()
            return [{ name: term ? s.name + ": " + term : "Abrir " + s.name, icon: s.icon,
                      url: term ? s.url.replace("%s", () => encodeURIComponent(term)) : s.home }]
        }
        const low = q.toLowerCase()
        const apps = DesktopEntries.applications.values
            .filter(a => !a.noDisplay && a.name.toLowerCase().includes(low))
            .sort((a, b) => (b.name.toLowerCase().startsWith(low) - a.name.toLowerCase().startsWith(low)) || a.name.localeCompare(b.name))
            .slice(0, 7)
            .map(a => ({ name: a.name, icon: 0xf105, app: a }))
        if (q) apps.push({ name: "Pesquisar no Google: " + q, icon: 0xf002,
                           url: "https://www.google.com/search?q=" + encodeURIComponent(q) })
        return apps
    }

    function run(i) {
        const r = results[i]
        if (!r) return
        if (r.url) web(r.url)
        else if (r.app.runInTerminal) Quickshell.execDetached(["kitty", "-e"].concat(Array.from(r.app.command)))
        else r.app.execute()
        visible = false
    }

    MouseArea { anchors.fill: parent; onClicked: win.visible = false }

    Glass {
        width: 520
        height: col.implicitHeight + 24
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.24
        MouseArea { anchors.fill: parent }

        Column {
            id: col
            x: 12; y: 12; width: parent.width - 24
            spacing: 4
            Item {
                width: parent.width; height: 40
                TextInput {
                    id: input
                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text; selectionColor: Theme.accent
                    font.family: Theme.font; font.pixelSize: 15
                    clip: true
                    onTextChanged: win.current = 0
                    onAccepted: win.run(win.current)
                    Keys.onEscapePressed: win.visible = false
                    Keys.onUpPressed: win.current = Math.max(0, win.current - 1)
                    Keys.onDownPressed: win.current = Math.min(win.results.length - 1, win.current + 1)
                }
                Text {
                    anchors.fill: input
                    verticalAlignment: Text.AlignVCenter
                    visible: input.text === ""
                    text: "app, ou yt · g · gh · nix · cve · edb · thm + termo"
                    color: Theme.dim; font.family: Theme.font; font.pixelSize: 13
                }
            }
            Rectangle { width: parent.width; height: 1; color: Theme.line }
            Repeater {
                model: win.results
                Rectangle {
                    id: line
                    required property var modelData
                    required property int index
                    width: col.width; height: 34; radius: 10
                    color: win.current === index ? Theme.hover : "transparent"
                    Text {
                        x: 12; width: 22; anchors.verticalCenter: parent.verticalCenter
                        text: String.fromCodePoint(line.modelData.icon)
                        color: win.current === line.index ? Theme.accent : Theme.dim
                        font.family: Theme.font; font.pixelSize: 14
                    }
                    Text {
                        x: 40; width: parent.width - 52; anchors.verticalCenter: parent.verticalCenter
                        text: line.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight
                        color: Theme.text; font.family: Theme.font; font.pixelSize: 13
                    }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onPositionChanged: win.current = line.index
                        onClicked: win.run(line.index)
                    }
                }
            }
        }
    }
}
