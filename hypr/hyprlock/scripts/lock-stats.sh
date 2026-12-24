#!/run/current-system/sw/bin/bash

# ==========================================
# HYPRLOCK - SYSTEM MONITOR (painel único)
# NIXOS / AMD / HYPRLAND
# Saída em Pango markup
# ==========================================

GREEN="#64ff82"
DIM="#3f8f55"
AMBER="#ffbe32"
RED="#ff5555"
# cores geradas pelo matugen (sobrescrevem as de cima)
[[ -r "$HOME/.cache/lock-colors.sh" ]] && source "$HOME/.cache/lock-colors.sh"
LINE="────────────────────────────────────────"   # 40 colunas: fixa a largura do painel

paint() { printf '<span foreground="%s">%s</span>' "$1" "$2"; }

# cor conforme o valor: valor, limite_alerta, limite_critico
level() {
    if   (( $1 >= $3 )); then echo "$RED"
    elif (( $1 >= $2 )); then echo "$AMBER"
    else echo "$GREEN"
    fi
}

# linha com barra: rótulo (4 letras), porcentagem, cor
meter() {
    local i filled=$(( ($2 * 20 + 50) / 100 )) on="" off=""
    for ((i = 0; i < 20; i++)); do
        if ((i < filled)); then on+="█"; else off+="░"; fi
    done
    printf '%-6s%s%s %4s\n' "$1" "$(paint "$3" "$on")" "$(paint "$DIM" "$off")" "$2%"
}

row()     { printf '%-10s%s\n' "$1" "$2"; }
section() { printf '\n%s\n' "$(paint "$GREEN" "▸ $1")"; }

cpu() {
    local u n s i w q sq st t1 i1 t2 i2 pct=0
    read -r _ u n s i w q sq st _ < /proc/stat
    t1=$((u+n+s+i+w+q+sq+st)); i1=$((i+w))
    sleep 0.2
    read -r _ u n s i w q sq st _ < /proc/stat
    t2=$((u+n+s+i+w+q+sq+st)); i2=$((i+w))
    (( t2 > t1 )) && pct=$(( 100 * ((t2-t1) - (i2-i1)) / (t2-t1) ))
    meter CPU "$pct" "$(level "$pct" 60 85)"
}

cpu_temp() {
    local hw sensor label value="" c
    for hw in /sys/class/hwmon/hwmon*; do
        case "$(cat "$hw/name" 2>/dev/null)" in
            k10temp|zenpower|cpu_thermal) ;;
            *) continue ;;
        esac
        for sensor in "$hw"/temp*_input; do
            [ -r "$sensor" ] || continue
            label=$(cat "${sensor%_input}_label" 2>/dev/null)
            [[ -z "$label" || "$label" == "Tctl" || "$label" == "Tdie" ]] || continue
            value=$(cat "$sensor")
            break 2
        done
    done
    [[ -n "$value" ]] || value=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)

    if [[ -n "$value" ]]; then
        c=$((value / 1000))
        row TEMP "$(paint "$(level "$c" 70 85)" "${c}°C")"
    else
        row TEMP "N/A"
    fi
}

ram() {
    local total avail pct used
    read -r total avail < <(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{print t, a}' /proc/meminfo)
    pct=$(( 100 * (total - avail) / total ))
    used=$(awk -v u=$((total - avail)) -v t="$total" 'BEGIN{printf "%.1f / %.1f GB", u/1048576, t/1048576}')
    meter RAM "$pct" "$(level "$pct" 70 90)"
    row "" "$(paint "$DIM" "$used")"
}

gpu() {
    local card busy used total pct
    for card in /sys/class/drm/card[0-9]*; do
        [[ "$(cat "$card/device/vendor" 2>/dev/null)" == "0x1002" ]] || continue

        busy=$(cat "$card/device/gpu_busy_percent" 2>/dev/null)
        if [[ -n "$busy" ]]; then
            meter GPU "$busy" "$(level "$busy" 60 85)"
        else
            row GPU "N/A"
        fi

        used=$(cat "$card/device/mem_info_vram_used" 2>/dev/null)
        total=$(cat "$card/device/mem_info_vram_total" 2>/dev/null)
        if [[ -n "$used" && -n "$total" ]] && (( total > 0 )); then
            pct=$(( 100 * used / total ))
            meter VRAM "$pct" "$(level "$pct" 70 90)"
        fi
        return
    done
    row GPU "N/A"
}

battery() {
    local bat cap status color
    for bat in /sys/class/power_supply/BAT*; do
        [ -r "$bat/capacity" ] || continue
        cap=$(cat "$bat/capacity")
        status=$(cat "$bat/status" 2>/dev/null)
        # bateria: quanto MENOR, pior
        if   (( cap <= 15 )); then color=$RED
        elif (( cap <= 30 )); then color=$AMBER
        else color=$GREEN
        fi
        meter BAT "$cap" "$color"
        row "" "$(paint "$DIM" "$status")"
        return
    done
    row BAT "N/A"
}

uptime_info() {
    local s
    read -r s _ < /proc/uptime
    s=${s%.*}
    row UPTIME "$(printf '%dd %02dh %02dm' $((s/86400)) $((s%86400/3600)) $((s%3600/60)))"
}

paint "$GREEN" "SYSTEM MONITOR // LIVE"; echo
paint "$DIM" "$LINE"; echo
section "PROCESSOR"; cpu; cpu_temp
section "MEMORY";     ram
section "GRAPHICS";    gpu
section "SYSTEM"
row HOST   "$(uname -n)"
row KERNEL "$(uname -r)"
uptime_info
paint "$DIM" "$LINE"
