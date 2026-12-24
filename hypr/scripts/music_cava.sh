#!/usr/bin/env bash

# inicia mpv em background
mpv --no-video "https://open.spotify.com/" &
MPV_PID=$!

# inicia cava
cava &
CAVA_PID=$!

# espera o cava fechar
wait "$CAVA_PID"

# só mata o mpv iniciado por esse script
kill "$MPV_PID" 2>/dev/null
