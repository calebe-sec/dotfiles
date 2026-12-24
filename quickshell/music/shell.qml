//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris

ShellRoot {
    id: shell
    property var palette: ({})
    property var levels: []
    // prefere o player que está tocando
    readonly property var player: {
        const list = Mpris.players.values
        return list.find(p => p.isPlaying) || list[0] || null
    }

    FileView {
        path: Quickshell.env("HOME") + "/.cache/neon.json"
        blockLoading: true; printErrors: false
        onLoaded: { try { shell.palette = JSON.parse(text()) } catch (e) {} }
    }

    // visualizador: cava em modo texto (sem cava, as barras ficam paradas)
    Process {
        running: true
        command: ["sh", "-c", "printf '[general]\\nbars=36\\nframerate=30\\n[output]\\nmethod=raw\\nraw_target=/dev/stdout\\ndata_format=ascii\\nascii_max_range=100\\n' > /tmp/music-cava.conf && exec cava -p /tmp/music-cava.conf"]
        stdout: SplitParser { onRead: (line) => shell.levels = line.split(";").map(Number) }
    }

    Timer {
        interval: 500; repeat: true
        running: shell.player !== null && shell.player.isPlaying
        onTriggered: shell.player.positionChanged()
    }

    PanelWindow {
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "music"

        Item {
            anchors.fill: parent
            focus: true
            Keys.onPressed: (e) => {
                const p = shell.player
                if (e.key === Qt.Key_Escape || e.key === Qt.Key_Q) Qt.quit()
                else if (e.key === Qt.Key_Space && p) p.togglePlaying()
                else if (e.key === Qt.Key_Right && p) p.next()
                else if (e.key === Qt.Key_Left && p) p.previous()
                else return
                e.accepted = true
            }
            MouseArea { anchors.fill: parent; onClicked: Qt.quit() }

            MusicCard {
                id: music
                anchors.horizontalCenter: parent.horizontalCenter
                y: 56
                Component.onCompleted: enter.start()
                NumberAnimation { id: enter; target: music; property: "scale"; from: 0.7; to: 1; duration: 350; easing.type: Easing.OutBack }

                hasPlayer: shell.player !== null
                title: shell.player ? shell.player.trackTitle : ""
                artist: shell.player ? shell.player.trackArtist : ""
                source: shell.player ? shell.player.identity : ""
                art: shell.player ? shell.player.trackArtUrl : ""
                playing: shell.player !== null && shell.player.isPlaying
                position: shell.player ? shell.player.position : 0
                length: shell.player && shell.player.lengthSupported ? shell.player.length : 0
                canSeek: shell.player !== null && shell.player.canSeek && shell.player.positionSupported
                levels: shell.levels
                accent: shell.palette.primary || "#00f0ff"
                second: shell.palette.second || "#ff2a6d"

                onToggle: if (shell.player) shell.player.togglePlaying()
                onNext: if (shell.player) shell.player.next()
                onPrevious: if (shell.player) shell.player.previous()
                onSeek: (s) => { if (shell.player) shell.player.position = s }
            }
        }
    }
}
