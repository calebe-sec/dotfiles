import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire

// Ilha dinâmica: notificações, volume e troca de música num lugar só
PanelWindow {
    id: win
    property bool barOpen: false      // desce um pouco quando a barra do topo abre
    property bool volumeOn: false
    property bool musicOn: false
    property bool ready: false
    property string shot: ""          // caminho da imagem mostrada
    property string shotTitle: ""
    property bool shotOn: false
    readonly property string pictures: Quickshell.env("HOME") + "/Pictures"
    readonly property string clip: Quickshell.env("XDG_RUNTIME_DIR") + "/galeria-clip.png"
    property real since: Date.now()

    function showShot(path, title) {
        shot = ""; shot = path; shotTitle = title
        shotOn = true; shotTimer.restart()
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property var player: {
        const list = Mpris.players.values
        return list.find(p => p.isPlaying) || list[0] || null
    }
    readonly property string track: player ? player.trackTitle : ""
    readonly property var note: {
        const list = server.trackedNotifications.values
        return list.length ? list[list.length - 1] : null
    }
    // volume passa na frente, depois notificação, depois música
    readonly property string mode: volumeOn ? "volume" : shotOn ? "shot" : note ? "notif" : musicOn && player ? "music" : ""

    anchors { top: true }
    margins { top: barOpen ? 58 : 10 }
    implicitWidth: 440
    implicitHeight: 110
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "galeria"
    visible: mode !== "" || pill.opacity > 0
    mask: Region { item: win.mode === "" ? null : pill }

    // Print e CTRL+Print: arquivo novo em ~/Pictures
    FolderListModel {
        id: shots
        folder: "file://" + win.pictures
        nameFilters: ["screenshot-*.png"]
        showDirs: false
        sortField: FolderListModel.Time     // o mais recente vem primeiro
        onCountChanged: newest.restart()
    }
    Timer {
        id: newest
        interval: 500     // espera o grim terminar de gravar
        onTriggered: {
            if (!shots.count) return
            const t = shots.get(0, "fileModified").getTime()
            if (t <= win.since) return
            win.since = t
            win.showShot(shots.get(0, "filePath"), "Print salvo")
        }
    }
    // SHIFT+Print (e qualquer imagem copiada)
    Process {
        running: true
        command: ["wl-paste", "--type", "image/png", "--watch", "sh", "-c", 'cat > "$1"; [ -s "$1" ] && echo ok', "sh", win.clip]
        stdout: SplitParser { onRead: if (win.ready) win.showShot(win.clip, "Imagem copiada") }
    }
    Timer { id: shotTimer; interval: 5000; onTriggered: hover.hovered ? restart() : win.shotOn = false }

    PwObjectTracker { objects: [win.sink] }
    // não aparecer ao iniciar nem ao trocar de saída de áudio
    Timer { id: settle; interval: 1500; running: true; onTriggered: win.ready = true }
    onSinkChanged: { ready = false; settle.restart() }
    onVolumeChanged: showVolume()
    onMutedChanged: showVolume()
    onTrackChanged: if (ready && track !== "" && player.isPlaying) { musicOn = true; musicTimer.restart() }
    function showVolume() { if (ready) { volumeOn = true; volumeTimer.restart() } }

    Timer { id: volumeTimer; interval: 1400; onTriggered: win.volumeOn = false }
    Timer { id: musicTimer; interval: 4000; onTriggered: hover.hovered ? restart() : win.musicOn = false }

    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        keepOnReload: false
        onNotification: (n) => { n.tracked = true; if (life.running) life.restart() }
    }
    // críticas (ou sem prazo) ficam até o clique
    Timer {
        id: life
        interval: {
            const t = win.note ? win.note.expireTimeout : -1
            return t > 0 ? (t < 100 ? t * 1000 : t) : 5000
        }
        running: win.mode === "notif" && !hover.hovered && win.note.urgency !== NotificationUrgency.Critical && win.note.expireTimeout !== 0
        onTriggered: if (win.note) win.note.expire()
    }

    IslandView {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        y: win.mode === "" ? -12 : 0
        opacity: win.mode === "" ? 0 : 1
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        HoverHandler { id: hover }

        // ao sumir, mantém o último conteúdo durante o esmaecimento
        Binding on mode { when: win.mode !== ""; value: win.mode; restoreMode: Binding.RestoreNone }
        title: mode === "shot" ? win.shotTitle : mode === "notif" ? (win.note ? win.note.summary || win.note.appName : "") : win.track
        body: mode === "shot" ? (win.shot === win.clip ? "na área de transferência" : win.shot.split("/").pop()) : mode === "notif" ? (win.note ? win.note.body.replace(/<[^>]*>/g, "") : "") : (win.player ? win.player.trackArtist : "")
        image: {
            if (mode === "shot") return win.shot ? "file://" + win.shot : ""
            if (mode === "music") return win.player ? win.player.trackArtUrl : ""
            const n = win.note
            if (!n) return ""
            if (n.image) return n.image
            const i = n.appIcon
            if (!i) return ""
            if (i.startsWith("file:")) return i
            return i.startsWith("/") ? "file://" + i : Quickshell.iconPath(i, true)
        }
        value: win.volume
        muted: win.muted
        playing: win.player !== null && win.player.isPlaying
        urgent: win.note !== null && win.note.urgency === NotificationUrgency.Critical
        extra: Math.max(0, server.trackedNotifications.values.length - 1)

        onOpenShot: { Quickshell.execDetached(["xdg-open", win.shot]); win.shotOn = false }
        onCopyShot: Quickshell.execDetached(["sh", "-c", 'wl-copy -t image/png < "$1"', "sh", win.shot])
        onActivated: {
            const n = win.note
            if (!n) return
            const a = n.actions.find(x => x.identifier === "default")
            if (a) a.invoke()
            n.dismiss()
        }
        onDismissed: if (win.note) win.note.dismiss()
        onPrevious: if (win.player) win.player.previous()
        onToggle: if (win.player) win.player.togglePlaying()
        onNext: if (win.player) win.player.next()
    }
}
