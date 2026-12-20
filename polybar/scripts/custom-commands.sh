#!/usr/bin/env bash

CMD_FILE="$HOME/.config/rofi/commands.txt"
[[ -f "$CMD_FILE" ]] || exit 0

list_commands() {
    grep -vE '^\s*(#|$)' "$CMD_FILE" | cut -d'|' -f1 | sed 's/[[:space:]]*$//'
}

if [[ "${ROFI_RETV:-0}" -eq 1 ]]; then
    cmd=$(grep -vE '^\s*(#|$)' "$CMD_FILE" | awk -F'|' -v sel="$1" '{
        name=$1; gsub(/^[ \t]+|[ \t]+$/, "", name);
        if (name == sel) {
            sub(/^[^|]*\|[ \t]*/, "", $0);
            print $0;
            exit;
        }
    }')
    if [[ -n "$cmd" ]]; then
        setsid -f bash -c "$cmd" </dev/null >/dev/null 2>&1
    fi
fi

list_commands
