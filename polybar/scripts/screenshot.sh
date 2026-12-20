#!/usr/bin/env bash

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/Screenshot_$(date +%Y-%m-%d_%H-%M-%S).png"

opt_full="󰹑"
opt_win="󰖯"
opt_5s="󰔛"
opt_10s="󰅐"

choice=$(printf "%s\n%s\n%s\n%s" "$opt_full" "$opt_win" "$opt_5s" "$opt_10s" | rofi -dmenu -p "Screenshot" \
    -mesg "Full Screen  |  Active Window  |  5s Delay  |  10s Delay" \
    -theme-str '
        window { width: 420px; }
        mainbox { children: [ inputbar, message, listview ]; }
        inputbar { enabled: false; }
        textbox { text-color: #7A8A8D; horizontal-align: 0.5; }
        listview { columns: 4; lines: 1; spacing: 10px; }
        element { padding: 18px 0px; }
        element-text { font: "JetBrainsMono Nerd Font 24"; horizontal-align: 0.5; vertical-align: 0.5; }
        element-icon { enabled: false; }
    ')

take_full() {
    sleep "${1:-0}"
    gdbus call --session --dest org.Cinnamon --object-path /org/Cinnamon \
        --method org.Cinnamon.Screenshot false true "$FILE" >/dev/null 2>&1
}

take_win() {
    sleep 0.2
    gdbus call --session --dest org.Cinnamon --object-path /org/Cinnamon \
        --method org.Cinnamon.ScreenshotWindow true true true "$FILE" >/dev/null 2>&1
}

case "$choice" in
    "$opt_full") take_full 0 ;;
    "$opt_win")  take_win ;;
    "$opt_5s")   take_full 5 ;;
    "$opt_10s")  take_full 10 ;;
    *)           exit 0 ;;
esac

if [[ -f "$FILE" ]] && command -v notify-send >/dev/null 2>&1; then
    notify-send "Screenshot saved" "$FILE"
fi
