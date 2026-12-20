#!/usr/bin/env bash

info=$(upower -i /org/freedesktop/UPower/devices/battery_BAT0 2>/dev/null)
state=$(awk -F': *' '/state:/ {print $2; exit}' <<< "$info")
pct_raw=$(awk -F': *' '/percentage:/ {print $2; exit}' <<< "$info" | tr -d '%')
pct=$(printf "%.0f" "${pct_raw:-0}" 2>/dev/null)

if [[ "$state" == "charging" ]]; then
    echo "%{F#E07A38}󰂄 ${pct}%%{F-}"
elif [[ "$state" == "fully-charged" ]]; then
    echo "󰁹 ${pct}%"
else
    if (( pct < 20 )); then
        echo "%{F#E05A47}󰁺 ${pct}%%{F-}"
    elif (( pct < 40 )); then
        echo "󰁼 ${pct}%"
    elif (( pct < 60 )); then
        echo "󰁾 ${pct}%"
    elif (( pct < 80 )); then
        echo "󰂀 ${pct}%"
    else
        echo "󰁹 ${pct}%"
    fi
fi
