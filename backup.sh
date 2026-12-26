#!/usr/bin/env bash
set -e
cd ~/dotfiles-novo
for d in hypr quickshell matugen kitty rofi scripts waybar nvim; do
  mkdir -p "$d" && cp -r ~/.config/"$d"/. "$d"/
done
mkdir -p nixos/sddm-nixhud
cp /etc/nixos/configuration.nix nixos/
cp -r /etc/nixos/sddm-nixhud/. nixos/sddm-nixhud/
git add -A
git status --short
git commit -m "${1:-backup $(date +%F-%H%M)}" || echo "nada mudou"
