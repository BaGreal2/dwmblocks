#!/bin/bash

SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"

connected_devices=$(bluetoothctl devices Connected | grep -Eo '([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}')

if [ -z "$connected_devices" ]; then
  exit 0
fi

device_mac=$(echo "$connected_devices" | head -n1)

device_info=$(bluetoothctl info "$device_mac")

device_name=$(echo "$device_info" | grep 'Name:' | head -n1 | cut -d' ' -f2-)

battery_line=$(echo "$device_info" | grep -i 'Battery Percentage')

if [ -n "$battery_line" ]; then
  battery_percent=$(echo "$battery_line" | grep -o '[0-9]\+' | tail -n1)
else
  battery_percent=-1
fi

if [ "$battery_percent" -ge 90 ]; then
  icon="󰁹"
elif [ "$battery_percent" -ge 80 ]; then
  icon="󰂁"
elif [ "$battery_percent" -ge 70 ]; then
  icon="󰂀"
elif [ "$battery_percent" -ge 60 ]; then
  icon="󰁿"
elif [ "$battery_percent" -ge 50 ]; then
  icon="󰁾"
elif [ "$battery_percent" -ge 40 ]; then
  icon="󰁽"
elif [ "$battery_percent" -ge 30 ]; then
  icon="󰁼"
elif [ "$battery_percent" -ge 20 ]; then
  icon="󰁻"
elif [ "$battery_percent" -ge 10 ]; then
  icon="󰁺"
elif [ "$battery_percent" -ge 0 ]; then
  icon="󰂎"
else
  icon=""
fi

if [ -n "$BUTTON" ]; then
  case "$BUTTON" in
    1)
      alias=$(echo "$device_info" | grep "Alias:" | cut -d' ' -f2-)
      alias=${alias:-$device_name}
      paired=$(echo "$device_info" | grep "Paired:" | awk '{print $2}')
      trusted=$(echo "$device_info" | grep "Trusted:" | awk '{print $2}')
      connected=$(echo "$device_info" | grep "Connected:" | awk '{print $2}')
      mtu=$(echo "$device_info" | grep "MTU:" | awk '{print $2}')
      class=$(echo "$device_info" | grep "Class:" | awk '{print $2}')
      notify-send -t 5000 "󰂯 $alias" "$(
cat <<EOF
MAC:         $device_mac
Battery:     ${battery_percent}%
Connected:   $connected
Paired:      $paired
Trusted:     $trusted
MTU:         ${mtu:-N/A}
Class:       ${class:-N/A}
EOF
)" >/dev/null 2>&1
      ;;
    2)
      st -e nvim $SCRIPT_PATH
      ;;
    3)
      st -e bluetui
      ;;
  esac
  exit 0
fi

echo " 󰂯 $device_name $icon "
