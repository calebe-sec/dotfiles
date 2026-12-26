//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    TopBar { id: bar; onPower: Quickshell.execDetached(["bash", Quickshell.env("HOME") + "/.config/scripts/cyber-power.sh"]) }
    SidePanel {
        entries: Config.apps
        onPicked: (e) => Quickshell.execDetached(e.cmd)
    }
    SidePanel {
        rightSide: true
        entries: Config.searches
        // abre a busca já com o prefixo do site
        onPicked: (e) => launcher.show(e.key + " ")
    }
    Launcher { id: launcher }
    Clock {}
    Island { barOpen: bar.open }

    // usado pelo atalho: qs -c galeria ipc call launcher toggle
    IpcHandler {
        target: "launcher"
        function toggle(): void { launcher.toggle() }
    }
}
