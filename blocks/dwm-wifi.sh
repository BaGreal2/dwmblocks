#!/bin/bash

SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"

if [ -n "$BUTTON" ]; then
    case "$BUTTON" in
        1)
            iface=$(iw dev | awk '$1=="Interface"{print $2; exit}')
            ssid=$(iw dev "$iface" info | awk -F'ssid ' '/ssid/ {print $2}')
            signal=$(grep "$iface" /proc/net/wireless | awk '{print int($3 * 100 / 70)}')
            ip=$(ip -4 addr show "$iface" | awk '/inet / {print $2}' | cut -d/ -f1)
            mac=$(cat "/sys/class/net/$iface/address" 2>/dev/null)

            notify-send -t 4000 "WiFi Info" "$(
cat <<EOF
Interface:  $iface
SSID:       ${ssid:-N/A}
Signal:     ${signal}% 
IP:         ${ip:-N/A}
MAC:        ${mac:-N/A}
EOF
)" >/dev/null 2>&1
            ;;
        2)
          st -e nvim $SCRIPT_PATH
          ;;
        3)
          st -e nmtui
          ;;
    esac
    exit 0
fi

line=$(grep -m 1 ': ' /proc/net/wireless)

if [ -n "$line" ]; then
    echo "[WiFi]"
    exit 0
fi

if ip -4 addr show | grep -q "state UP" && ip route get 1.1.1.1 &>/dev/null; then
    echo "[Eth]"
else
    echo "[Off]"
fi
