#!/bin/bash

CACHE_FILE="/tmp/wttr_poznan_cache"
CACHE_TTL=10800
SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"

fetch_weather_data() {
  {
    echo "$(date +%s)"  # First line: UNIX timestamp
    curl -s "wttr.in/Poznan?format=%t+%w+%h+%p+%P+%m"
  } > "$CACHE_FILE"
}

if [ ! -f "$CACHE_FILE" ] || [ $(( $(date +%s) - $(stat -c %Y "$CACHE_FILE") )) -gt $CACHE_TTL ]; then
  fetch_weather_data
fi

if [ -n "$BUTTON" ]; then
  case "$BUTTON" in
    1)
      read -r last_updated_epoch < "$CACHE_FILE"
      read -r temp wind humidity precip pressure moon < <(tail -n +2 "$CACHE_FILE")
      last_updated_human=$(date -d "@$last_updated_epoch" "+%Y-%m-%d %H:%M")

      notify-send -t 4000 "󰖨  Poznań Weather" "$(
cat <<EOF
Temperature:   $temp
Wind:          $wind
Humidity:      $humidity
Precipitation: $precip
Pressure:      $pressure
Moon:          $moon

Last updated:  $last_updated_human
EOF
)" >/dev/null 2>&1
      ;;
    2)
      st -e nvim $SCRIPT_PATH
      ;;
    3)
      fetch_weather_data
      read -r last_updated_epoch < "$CACHE_FILE"
      read -r temp wind humidity precip pressure moon < <(tail -n +2 "$CACHE_FILE")
      last_updated_human=$(date -d "@$last_updated_epoch" "+%Y-%m-%d %H:%M")

      notify-send -t 4000 "󰖨  Poznań Weather" "$(
cat <<EOF
Temperature:   $temp
Wind:          $wind
Humidity:      $humidity
Precipitation: $precip
Pressure:      $pressure
Moon:          $moon

Last updated:  $last_updated_human
EOF
)" >/dev/null 2>&1
      ;;
  esac
  exit 0
fi

declare -A WEATHER_ICONS=(
  ["clear"]="󰖨 "
  ["partly cloudy"]=" "
  ["cloudy"]="󰅟 "
  ["overcast"]=" "
  ["fog"]="󰖑 "
  ["rain"]=" "
  ["drizzle"]=" "
  ["snow"]=" "
  ["thunderstorm"]=" "
  ["freezing rain"]=" "
)

# Poznan
LAT=52.4064
LON=16.9252

WEATHER_JSON=$(curl -s "https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON&current=temperature_2m,weather_code&timezone=auto")

if [ -z "$WEATHER_JSON" ]; then
  echo "Poznan"
  exit 1
fi

TEMPERATURE=$(echo "$WEATHER_JSON" | jq '.current.temperature_2m')
TEMPERATURE_ROUNDED=$(printf "%.0f" "$TEMPERATURE")
WEATHER_CODE=$(echo "$WEATHER_JSON" | jq '.current.weather_code')

case "$WEATHER_CODE" in
  0) DESC="clear";;
  1|2) DESC="partly cloudy";;
  3) DESC="overcast";;
  45|48) DESC="fog";;
  51|53|55) DESC="drizzle";;
  61|63|65|80|81|82) DESC="rain";;
  71|73|75|77|85|86) DESC="snow";;
  95|96|99) DESC="thunderstorm";;
  *) DESC="unknown";;
esac

ICON="${WEATHER_ICONS[$DESC]}"
[ -z "$ICON" ] && ICON=""

echo "$ICON $TEMPERATURE_ROUNDED°C"
