#!/usr/bin/env bash
# avisa quando a música muda
last=""
playerctl --follow metadata --format '{{title}}|||{{artist}}' 2>/dev/null |
while IFS= read -r line; do
    title=${line%%|||*}
    artist=${line#*|||}
    [[ -z "$title" || "$line" == "$last" ]] && continue
    last=$line
    dunstify -a "Music" -t 4000 -- "$title" "$artist"
done
