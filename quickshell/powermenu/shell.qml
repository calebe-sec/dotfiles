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
        path: shell.home + "/.cache/neon.json"
        blockLoading: true; printErrors: false
        onLoaded: { try { shell.palette = JSON.parse(text()) } catch (e) {} }
    }

    PanelWindow {
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "powermenu"

        PowerMenu {
            anchors.fill: parent
            accent: shell.palette.primary || "#00f0ff"
            second: shell.palette.second || "#ff2a6d"
            onRun: (id) => {
                const lock = "hyprlock -c '" + shell.home + "/.config/hypr/hyprlock/hyprlock.conf'"
                const cmd = {
                    lock: lock,
                    suspend: lock + " & sleep 1; systemctl suspend",
                    logout: "hyprctl dispatch exit",
                    reboot: "systemctl reboot",
                    shutdown: "systemctl poweroff"
                }[id]
                Quickshell.execDetached(["sh", "-c", cmd])
            }
            onFinished: Qt.quit()
        }
    }
}
