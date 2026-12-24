//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: shell
    property var palette: ({})
    readonly property string home: Quickshell.env("HOME")

    FileView {
        path: shell.home + "/.cache/wallpicker-colors.json"
        blockLoading: true
        onLoaded: { try { shell.palette = JSON.parse(text()) } catch (e) {} }
    }
    FileView { id: last; path: shell.home + "/.cache/current_wallpaper"; blockLoading: true; printErrors: false }

    PanelWindow {
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "wallpicker"

        Picker {
            anchors.fill: parent
            folder: "file://" + (Quickshell.env("WALL_DIR") || shell.home + "/Pictures/Wallpapers")
            currentPath: last.text().trim()
            accent: shell.palette.primary || "#cba6f7"
            surface: shell.palette.surface || "#11111b"
            textColor: shell.palette.on_surface || "#cdd6f4"
            onChosen: (path) => Quickshell.execDetached(["bash", shell.home + "/.config/scripts/set-wallpaper.sh", path])
            onFinished: Qt.quit()
        }
    }
}
