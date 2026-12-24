#!/usr/bin/env bash
# Abre/fecha o seletor de wallpapers
export WALL_DIR="/home/catombo/custom/wallpaper"
pkill -f -- '(qs|quickshell).* -c wallpicker' || exec qs -c wallpicker
