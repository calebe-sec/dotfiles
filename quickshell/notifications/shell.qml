import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications

ShellRoot {
    id: shell
    property var palette: ({})

    // cores do wallpaper; atualizam sozinhas quando você troca
    FileView {
        path: Quickshell.env("HOME") + "/.cache/neon.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { try { shell.palette = JSON.parse(text()) } catch (e) {} }
    }

    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        keepOnReload: false
        onNotification: (n) => n.tracked = true
    }

    PanelWindow {
        visible: server.trackedNotifications.values.length > 0
        anchors { top: true; right: true }
        margins { top: 56; right: 12 }
        implicitWidth: 410
        implicitHeight: Math.max(1, list.implicitHeight + 8)
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "notifications"

        Column {
            id: list
            y: 4
            spacing: 10
            Repeater {
                model: server.trackedNotifications
                NotifCard {
                    id: item
                    required property var modelData

                    app: modelData.appName
                    title: modelData.summary
                    body: modelData.body
                    urgency: modelData.urgency
                    icon: {
                        if (modelData.image) return modelData.image
                        const i = modelData.appIcon
                        if (!i) return ""
                        if (i.startsWith("file:")) return i
                        if (i.startsWith("/")) return "file://" + i
                        return Quickshell.iconPath(i, true)
                    }
                    timeout: {
                        const t = modelData.expireTimeout
                        if (urgency === 2 || t === 0) return 0
                        if (t < 0) return 6000
                        return t < 100 ? t * 1000 : t
                    }
                    accent: shell.palette.primary || "#00f0ff"
                    second: shell.palette.second || "#ff2a6d"

                    onActivated: {
                        const a = modelData.actions.find(x => x.identifier === "default")
                        if (a) a.invoke()
                    }
                    onClosed: (expired) => expired ? modelData.expire() : modelData.dismiss()
                    onBodyChanged: restart()
                    onTitleChanged: restart()
                }
            }
        }
    }
}
