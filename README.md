# My NixOS + Hyprland Setup: Galeria

A minimal desktop where the wallpaper comes first. Widgets stay hidden until
you need them, and their accent colors follow the current wallpaper.

Built with NixOS, Hyprland and Quickshell.

![Desktop](screenshots/desktop.png)

## Hidden panels

Move the mouse to an edge of the screen:

- **Left:** apps
- **Right:** quick searches
- **Top centre:** workspaces, clock, volume, network, VPN, CPU/RAM and power

![Panels](screenshots/paineis.png)

## Search (SUPER + M)

Open apps, or search a site with a prefix: `yt`, `g`, `gh`, `nix`, `cve`,
`edb` or `thm`, followed by your search.

![Search](screenshots/rofi.png)

Apps and sites are listed in `quickshell/galeria/Config.qml`.

## Dynamic island

One small pill for notifications, volume, track changes and screenshot
previews.

![Island](screenshots/ilha.png)

## Wallpaper carousel (SUPER + W)

![Wallpaper carousel](screenshots/carrosel-wallpapers.png)

## Music widget (SUPER + N)

![Music widget](screenshots/sound-bar.png)

## Power menu (SUPER + P)

![Power menu](screenshots/power-menu.png)

## Clipboard history (CTRL + SHIFT + V)

![Clipboard](screenshots/busca.png)

## Lock screen (SUPER + S)

![Hyprlock](screenshots/hyprlock.png)

## Login screen (SDDM)

![SDDM standby](screenshots/sddm-relogio.png)

![SDDM login](screenshots/sddm-login.png)

## Screenshots

- `Print`: select an area and save it to `~/Pictures`
- `SHIFT + Print`: select an area and copy it
- `CTRL + Print`: save the whole screen

## Structure

| Folder | Contents |
| --- | --- |
| `hypr/` | Hyprland, hyprlock and hypridle |
| `quickshell/` | Widgets (`galeria`, `wallpicker`, `music`, `powermenu`) |
| `scripts/` | Wallpaper, colors, music and power scripts |
| `matugen/` | Color templates |
| `kitty/`, `rofi/`, `nvim/` | Terminal, clipboard menu and editor |
| `nixos/` | System configuration and SDDM theme |

## Installation

> This is my personal setup, made for NixOS 25.11 with an AMD GPU.
> Read the files before using them.

```bash
git clone https://github.com/calebe-sec/dotfiles.git
cd dotfiles

# replace my username with yours
grep -rl catombo . --exclude-dir=.git | xargs sed -i "s/catombo/$USER/g"

# back up your files
cp -a ~/.config ~/config-backup
sudo cp /etc/nixos/configuration.nix /etc/nixos/configuration.nix.bak

# install (keep your own hardware-configuration.nix)
cp -r hypr quickshell matugen kitty rofi scripts ~/.config/
sudo cp nixos/configuration.nix /etc/nixos/
sudo cp -r nixos/sddm-nixhud /etc/nixos/
sudo nixos-rebuild switch
```

Put your images in `~/Pictures/Wallpapers`, reboot and press **SUPER + W**.
