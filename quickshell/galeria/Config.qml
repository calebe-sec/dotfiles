pragma Singleton
import QtQuick
import Quickshell

// Edite aqui os apps (esquerda) e as buscas (direita).
// icon = código de um glifo Nerd Font.
Singleton {
    readonly property var apps: [
        { name: "Terminal",  icon: 0xf120, cmd: ["kitty"] },
        { name: "Neovim",    icon: 0xf121, cmd: ["kitty", "-e", "nvim"] },
        { name: "Wireshark", icon: 0xf21e, cmd: ["wireshark"] },
        { name: "Brave",     icon: 0xf0ac, cmd: ["brave"] },
        { name: "Obsidian",  icon: 0xf249, cmd: ["obsidian"] },
        { name: "Arquivos",  icon: 0xf07b, cmd: ["dolphin"] },
        { name: "Discord",   icon: 0xf086, cmd: ["discord"] }
    ]
    // %s vira o termo pesquisado; "home" abre quando não há termo
    readonly property var searches: [
        { key: "yt",   name: "YouTube",    icon: 0xf16a, url: "https://www.youtube.com/results?search_query=%s", home: "https://www.youtube.com" },
        { key: "g",    name: "Google",     icon: 0xf1a0, url: "https://www.google.com/search?q=%s", home: "https://www.google.com" },
        { key: "gh",   name: "GitHub",     icon: 0xf09b, url: "https://github.com/search?q=%s", home: "https://github.com" },
        { key: "nix",  name: "Nix pkgs",   icon: 0xf1b2, url: "https://search.nixos.org/packages?channel=unstable&query=%s", home: "https://search.nixos.org/packages" },
        { key: "cve",  name: "CVE (NVD)",  icon: 0xf188, url: "https://nvd.nist.gov/vuln/search/results?query=%s", home: "https://nvd.nist.gov/vuln/search" },
        { key: "edb",  name: "Exploit-DB", icon: 0xf132, url: "https://www.exploit-db.com/search?q=%s", home: "https://www.exploit-db.com" },
        { key: "thm",  name: "TryHackMe",  icon: 0xf024, url: "https://tryhackme.com/hacktivities?search=%s", home: "https://tryhackme.com" }
    ]
}
