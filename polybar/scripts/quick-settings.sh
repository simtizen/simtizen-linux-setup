#!/usr/bin/env bash

rofi_menu() {
    rofi -dmenu -i -p "$1" -theme-str 'listview { lines: 6; }'
}

power_menu() {
    local choice
    choice=$(printf "󰌾  Lock Screen\n󰤄  Sleep / Suspend\n󰍃  Logout\n󰀄  Switch User\n󰜉  Restart\n󰐥  Shutdown" | rofi_menu "Power")

    case "$choice" in
        *"Lock Screen")     cinnamon-screensaver-command -l ;;
        *"Sleep / Suspend") systemctl suspend ;;
        *"Logout")          cinnamon-session-quit --logout --no-prompt ;;
        *"Switch User")     dm-tool switch-to-greeter ;;
        *"Restart")         systemctl reboot ;;
        *"Shutdown")        systemctl poweroff ;;
    esac
}

if [[ "$1" == "--power" ]]; then
    power_menu
    exit 0
fi

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"

render_menu() {
    wifi_state=$(nmcli radio wifi 2>/dev/null)
    wifi_ssid=$(/usr/sbin/iwgetid -r 2>/dev/null)
    if [[ -n "$wifi_ssid" ]]; then
        wifi_label="󰖩  Wi-Fi: ${wifi_ssid}"
    elif [[ "$wifi_state" == "enabled" ]]; then
        wifi_label="󰖩  Wi-Fi: On (Disconnected)"
    else
        wifi_label="󰖭  Wi-Fi: Off"
    fi

    bt_powered=$(gdbus call --system --dest org.bluez --object-path /org/bluez/hci0 \
        --method org.freedesktop.DBus.Properties.Get org.bluez.Adapter1 Powered 2>/dev/null | grep -q "true" && echo "on" || echo "off")
    bt_device=""
    if [[ "$bt_powered" == "on" ]]; then
        bt_device=$(gdbus call --system --dest org.bluez --object-path / \
            --method org.freedesktop.DBus.ObjectManager.GetManagedObjects 2>/dev/null | \
            grep -oE "'Connected': <true>[^}]*'Name': <'[^']*'>|'Name': <'[^']*'>[^}]*'Connected': <true>" | \
            sed -n "s/.*'Name': <'\([^']*\)'>.*/\1/p" | head -n 1)
    fi

    if [[ -n "$bt_device" ]]; then
        bt_label="󰂯  Bluetooth: ${bt_device}"
    elif [[ "$bt_powered" == "on" ]]; then
        bt_label="󰂯  Bluetooth: On"
    else
        bt_label="󰂲  Bluetooth: Off"
    fi

    printf '\0use-hot-keys\x1ftrue\n'
    printf '\0no-custom\x1ftrue\n'
    printf '%s\0info\x1fwifi\n' "$wifi_label"
    printf '%s\0info\x1fbluetooth\n' "$bt_label"
    printf '󰄀  Screenshot\0info\x1fscreenshot\n'
    printf '󰒓  System Settings\0info\x1fsystem-settings\n'
    printf '󰐥  Power Menu\0info\x1fpower-menu\n'
}

if [[ -n "${ROFI_RETV+x}" ]]; then
    case "${ROFI_RETV:-0}" in
        0)
            render_menu
            ;;
        1|10)
            case "${ROFI_INFO:-}" in
                wifi)
                    if [[ "${ROFI_RETV:-0}" -eq 10 ]]; then
                        setsid -f cinnamon-settings network </dev/null >/dev/null 2>&1
                    else
                        if [[ "$(nmcli radio wifi 2>/dev/null)" == "enabled" ]]; then
                            nmcli radio wifi off
                        else
                            nmcli radio wifi on
                        fi
                        sleep 0.2
                        printf '\0keep-selection\x1ftrue\n'
                        render_menu
                    fi
                    ;;
                bluetooth)
                    if [[ "${ROFI_RETV:-0}" -eq 10 ]]; then
                        setsid -f blueman-manager </dev/null >/dev/null 2>&1
                    else
                        bt_powered=$(gdbus call --system --dest org.bluez --object-path /org/bluez/hci0 \
                            --method org.freedesktop.DBus.Properties.Get org.bluez.Adapter1 Powered 2>/dev/null | grep -q "true" && echo "on" || echo "off")
                        if [[ "$bt_powered" == "on" ]]; then
                            gdbus call --system --dest org.bluez --object-path /org/bluez/hci0 \
                                --method org.freedesktop.DBus.Properties.Set org.bluez.Adapter1 Powered "<false>" >/dev/null 2>&1
                        else
                            gdbus call --system --dest org.bluez --object-path /org/bluez/hci0 \
                                --method org.freedesktop.DBus.Properties.Set org.bluez.Adapter1 Powered "<true>" >/dev/null 2>&1
                        fi
                        sleep 0.2
                        printf '\0keep-selection\x1ftrue\n'
                        render_menu
                    fi
                    ;;
                screenshot)
                    setsid -f "$HOME/.config/polybar/scripts/screenshot.sh" </dev/null >/dev/null 2>&1
                    ;;
                system-settings)
                    setsid -f cinnamon-settings </dev/null >/dev/null 2>&1
                    ;;
                power-menu)
                    setsid -f "$SCRIPT_PATH" --power </dev/null >/dev/null 2>&1
                    ;;
            esac
            ;;
    esac
    exit 0
fi

rofi -show quick-settings -modi "quick-settings:$SCRIPT_PATH" \
    -kb-custom-1 "Alt+Return" \
    -theme-str 'mainbox { children: [ listview ]; } listview { lines: 5; }'
