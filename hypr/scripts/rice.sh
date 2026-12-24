#!/usr/bin/env bash

# abre tudo com delay pra não buggar
kitty --class cava -e cava &

sleep 1
kitty --class matrix -e unimatrix &

sleep 1
kitty --class clock -e tty-clock -c &
