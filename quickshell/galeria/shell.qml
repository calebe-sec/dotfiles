//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    TopBar { id: bar; onPower: Quickshell.execDetached(["bash", Quickshell.env("HOME") + "/.config/scripts/cyber-power.sh"]) }
    SidePanel {
        id: appsPanel
        entries: Config.apps
        onPicked: (e) => Quickshell.execDetached(e.cmd)
    }
    SidePanel {
        id: sitesPanel
        rightSide: true
        entries: Config.searches
        // abre a busca já com o prefixo do site
        onPicked: (e) => launcher.show(e.key + " ")
    }
    Launcher { id: launcher }
    Clock {}
    Island { barOpen: bar.open }

    // abre ou fecha tudo de uma vez (usado para os prints)
    IpcHandler {
        target: "paineis"
        function toggle(): void {
            const abrir = !bar.open
            bar.open = abrir
            appsPanel.open = abrir
            sitesPanel.open = abrir
        }
    }

    // usado pelo atalho: qs -c galeria ipc call launcher toggle
    IpcHandler {
        target: "launcher"
        function toggle(): void { launcher.toggle() }
    }
}
