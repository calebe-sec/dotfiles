import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire

ShellRoot {
    id: shell
    property var palette: ({})
    property bool ready: false
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

    // sem o tracker, volume e mute não são atualizados
    PwObjectTracker { objects: [shell.sink] }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/neon.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { try { shell.palette = JSON.parse(text()) } catch (e) {} }
    }

    // não mostrar a barra ao iniciar nem ao trocar de saída de áudio
    Timer { id: settle; interval: 1200; running: true; onTriggered: shell.ready = true }
    onSinkChanged: { ready = false; settle.restart() }
    onVolumeChanged: if (ready) osd.show()
    onMutedChanged: if (ready) osd.show()

    PanelWindow {
        anchors { bottom: true }
        margins { bottom: 70 }
        implicitWidth: 460
        implicitHeight: 150
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}              // o mouse passa direto
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "osd"

        OsdBar {
            id: osd
            x: 10; y: 20
            volume: shell.volume
            muted: shell.muted
            accent: shell.palette.primary || "#00f0ff"
            second: shell.palette.second || "#ff2a6d"
        }
    }
}
