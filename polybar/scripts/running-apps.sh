#!/usr/bin/env bash

active_raw=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | awk '{print $NF}')
active_id=""
if [[ "$active_raw" =~ ^0x[0-9a-fA-F]+$ ]]; then
    active_id=$(printf "0x%08x" "$active_raw")
fi

icon_for_class() {
    case "${1,,}" in
        *firefox*)          echo "󰈹" ;;
        *chromium*|*chrome*) echo "󰊯" ;;
        *code*)             echo "󰨞" ;;
        *kitty*|*alacritty*|*terminal*|*wezterm*) echo "󰆍" ;;
        *nemo*|*thunar*|*files*|*nautilus*) echo "󰉋" ;;
        *spotify*)          echo "󰓇" ;;
        *discord*)          echo "󰙯" ;;
        *vlc*|*mpv*)        echo "󰕼" ;;
        *gimp*|*inkscape*)  echo "󰏘" ;;
        *)                  echo "󰣆" ;;
    esac
}

out=""
while IFS= read -r line; do
    win_id_raw=$(awk '{print $1}' <<< "$line")
    desk=$(awk '{print $2}' <<< "$line")
    wm_class=$(awk '{print $3}' <<< "$line")

    # Skip sticky/desktop/panel windows (desktop -1) and Polybar/Plank itself
    [[ "$desk" == "-1" ]] && continue
    [[ "${wm_class,,}" == *"polybar"* || "${wm_class,,}" == *"plank"* || "${wm_class,,}" == *"desktop"* ]] && continue

    win_id=$(printf "0x%08x" "$win_id_raw" 2>/dev/null)
    app_name="${wm_class##*.}"
    icon=$(icon_for_class "$app_name")

    if [[ "$win_id" == "$active_id" ]]; then
        entry="%{F#E07A38}${icon} ${app_name}%{F-}"
    else
        entry="%{F#DCE2E0}${icon} ${app_name}%{F-}"
    fi

    out+="%{A1:wmctrl -ia ${win_id_raw}:}${entry}%{A}   "
done < <(wmctrl -lx 2>/dev/null)

if [[ -z "$out" ]]; then
    echo "%{F#5E6D70}No apps open%{F-}"
else
    echo "${out%   }"
fi
