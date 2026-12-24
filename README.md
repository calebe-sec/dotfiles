# My NixOS + Hyprland Setup

My setup runs on NixOS, a great Linux distribution, with Hyprland, which I
customized with transitions between windows and workspaces. This repository
has my most recent configurations.



## Waybar

![Desktop](screenshots/desktop.png)

My Waybar shows sound, CPU, GPU and RAM usage, the top apps with their PIDs,
and storage usage. It also shows the local temperature (not very useful, but
I added it because... yes). There is a drawer with links to sites I use, like
Discord and GitHub, a calendar, and a Rofi icon (just for style, since I use
the keyboard).

## SDDM: standby screen

![SDDM standby](screenshots/sddm-relogio.png)

A clock screen with a random wallpaper from my collection (up to 40).

## SDDM: login screen

![SDDM login](screenshots/sddm-login.png)

Press any key to go to the login screen. Options: F2 (session),
F10 (suspend), F11 (reboot) and F12 (shutdown).

## Hyprlock

![Hyprlock](screenshots/hyprlock.png)

My lock screen shows CPU, GPU and RAM usage, hostname, kernel version and
uptime.

## Wallpaper carousel (SUPER + W)

![Wallpaper carousel](screenshots/carrosel-wallpapers.png)

You can easily change wallpapers with a carousel, and the setup colors adapt
to the one you choose, as you can see in the video.

## Rofi (SUPER + M)

![Rofi](screenshots/rofi.png)

I use Rofi to search and open apps, like most people do.

## Music widget (SUPER + N)

![Music widget](screenshots/sound-bar.png)

A music player with a Cava visualizer. It works with Spotify in the browser.

## Volume control 

![Volume](screenshots/volume-controller.png)

A cyberpunk-style volume bar. I also use Pavucontrol. 
- `super + =`   (+5) 
- `super + -`   (-5)
- `super + m`   (m)
## Notifications

![Notifications](screenshots/notifications.png)

Animated notifications for apps like Discord and others, including a
notification when the song changes.

## Power menu (SUPER + P)

![Power menu](screenshots/power-menu.png)

Use the keyboard or mouse to lock, suspend, log out, reboot or shut down.

## Installation

> This is my personal setup, made for NixOS 25.11 with an AMD GPU.
> Read the files before using them.

1. Clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/dotfiles.git
   cd dotfiles
   ```
2. Replace my username with yours:
   ```bash
   grep -rl catombo . --exclude-dir=.git | xargs sed -i "s/catombo/$USER/g"
   ```
3. Back up your files:
   ```bash
   cp -r ~/.config ~/config-backup
   sudo cp /etc/nixos/configuration.nix /etc/nixos/configuration.nix.bak
   ```
4. Copy the configurations:
   ```bash
   cp -r hypr waybar quickshell matugen rofi scripts ~/.config/
   sudo cp nixos/configuration.nix /etc/nixos/
   sudo cp -r nixos/sddm-nixhud /etc/nixos/
   ```
   Keep your own `hardware-configuration.nix`.
5. Rebuild:
   ```bash
   sudo nixos-rebuild switch
   ```
6. Put your images in `~/Pictures/Wallpapers`, reboot,
   and press **SUPER + W** to choose one.
