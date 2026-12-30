#!/usr/bin/env bash
# Uso: set-wallpaper.sh <imagem> | --restore
cache="$HOME/.cache/current_wallpaper"
img="$1"
[[ "$img" == "--restore" ]] && img=$(cat "$cache" 2>/dev/null)
[[ -f "$img" ]] || exit 0

for _ in {1..20}; do swww query >/dev/null 2>&1 && break; sleep 0.2; done
swww img "$img" --transition-type grow --transition-pos center \
    --transition-duration 1.2 --transition-fps 60
printf '%s' "$img" > "$cache"

# gera as cores e recarrega o kitty
install -m 644 "$img" /var/lib/nixhud/wallpaper
matugen image "$img" -m dark && { pkill -SIGUSR1 -x '.?kitty.*' || true; }
python3 "$HOME/.config/scripts/neon.py"

python3 "$HOME/.config/scripts/leds.py" &
