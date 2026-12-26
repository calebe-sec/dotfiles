#!/usr/bin/env bash
qs -c galeria ipc call launcher toggle 2>/dev/null ||
    { pkill rofi || exec rofi -show drun -p "Apps" -theme "$HOME/.config/rofi/cyber.rasi"; }
