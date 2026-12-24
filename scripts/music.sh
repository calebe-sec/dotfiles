#!/usr/bin/env bash
# abre ou fecha o widget de música
pkill -f -- '(qs|quickshell).* -c music$' || exec qs -c music
