pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Cores do wallpaper (matugen). Atualizam sozinhas ao trocar no carrossel.
Singleton {
    id: theme
    property var palette: ({})
    readonly property color accent: palette.primary || "#b8c7ff"
    readonly property color glass: "#c70d0f16"
    readonly property color line: "#24ffffff"
    readonly property color text: "#eef0f8"
    readonly property color dim: "#99eef0f8"
    readonly property color hover: "#1fffffff"
    readonly property string font: "FiraCode Nerd Font"

    FileView {
        path: Quickshell.env("HOME") + "/.cache/wallpicker-colors.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { try { theme.palette = JSON.parse(text()) } catch (e) {} }
    }
}
