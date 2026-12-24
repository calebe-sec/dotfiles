#!/usr/bin/env bash
pkill rofi || exec rofi -show drun -p "RUN" -theme "$HOME/.config/rofi/cyber.rasi"
