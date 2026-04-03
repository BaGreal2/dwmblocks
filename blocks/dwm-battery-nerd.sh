#!/bin/bash

SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"

if [ -n "$BUTTON" ]; then
    case "$BUTTON" in
        1)
            BAT="/sys/class/power_supply/BAT0"
            CAP=$(cat "$BAT/capacity")
            STATUS=$(cat "$BAT/status")
            VOLTAGE=$(awk '{printf "%.2fV", $1/1000000 }' "$BAT/voltage_now" 2>/dev/null)
            POWER=$(awk '{printf "%.2fW", $1/1000000 }' "$BAT/power_now" 2>/dev/null)
            [ -f "$BAT/energy_full_design" ] && \
              DESIGN=$(cat "$BAT/energy_full_design") && \
              FULL=$(cat "$BAT/energy_full") && \
              HEALTH=$(awk -v f="$FULL" -v d="$DESIGN" 'BEGIN { printf "%.0f%%", (f/d)*100 }')

            notify-send -t 4000 "  Battery Info" "$(
cat <<EOF
Status:     $STATUS
Capacity:   $CAP%
Voltage:    ${VOLTAGE:-n/a}
Power Draw: ${POWER:-n/a}
Health:     ${HEALTH:-n/a}
EOF
)" >/dev/null 2>&1
            ;;
        2)
          st -e nvim $SCRIPT_PATH
          ;;
    esac
    exit 0
fi

CAP=$(cat /sys/class/power_supply/BAT0/capacity)
STATUS=$(cat /sys/class/power_supply/BAT0/status)

if [ "$STATUS" = "Charging" ]; then
  ICON="󰂄"
elif [ "$STATUS" = "Discharging" ] || [ "$STATUS" = "Not charging" ]; then
    if [ "$CAP" -le 10 ]; then
      ICON="󰂎"
    elif [ "$CAP" -le 20 ]; then
      ICON="󰁺"
    elif [ "$CAP" -le 30 ]; then
      ICON="󰁻"
    elif [ "$CAP" -le 40 ]; then
      ICON="󰁼"
    elif [ "$CAP" -le 50 ]; then
      ICON="󰁽"
    elif [ "$CAP" -le 60 ]; then
      ICON="󰁾"
    elif [ "$CAP" -le 70 ]; then
      ICON="󰁿"
    elif [ "$CAP" -le 80 ]; then
      ICON="󰂀"
    elif [ "$CAP" -le 90 ]; then
      ICON="󰂁"
    else
      ICON="󰁹"
    fi
elif [ "$STATUS" = "Full" ]; then
  ICON="󰁹"
else
  ICON="󰂃"
fi

echo "$ICON $CAP% "
