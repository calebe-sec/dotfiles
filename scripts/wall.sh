#!/usr/bin/env bash

DIR="/home/catombo/custom/wallpaper"
CACHE="/tmp/current_wall"

# pega wallpaper aleatório
IMG=$(find "$DIR" -type f | shuf -n 1)

# se cache existir, evita repetir
if [ -f "$CACHE" ]; then
    LAST=$(cat "$CACHE")
    if [ "$IMG" = "$LAST" ]; then
        exit 0
    fi
fi

# salva novo wallpaper no cache
echo "$IMG" > "$CACHE"

# aplica wallpaper
swww img "$IMG" \
  --transition-type wipe \
  --transition-duration 1.5 \
  --transition-fps 60 \
  --resize crop
