#!/bin/bash

CACHE_FILE="/tmp/wttr_poznan_cache"
CACHE_TTL=3600
OPEN_METEO_CACHE="/tmp/open_meteo_cache"
OPEN_METEO_TTL=3600
SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"

# Poznan
LAT=52.4064
LON=16.9252

fetch_weather_data() {
  {
    echo "$(date +%s)"
    curl -s "wttr.in/Poznan?format=%t+%w+%h+%p+%P+%m"
  } > "$CACHE_FILE"
}

fetch_open_meteo() {
  {
    echo "$(date +%s)"
    curl -s "https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON&current=temperature_2m,weather_code&timezone=auto"
  } > "$OPEN_METEO_CACHE"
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

      notify-send -t 4000 "Poznań Weather" "$(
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
      fetch_open_meteo
      read -r last_updated_epoch < "$CACHE_FILE"
      read -r temp wind humidity precip pressure moon < <(tail -n +2 "$CACHE_FILE")
      last_updated_human=$(date -d "@$last_updated_epoch" "+%Y-%m-%d %H:%M")

      notify-send -t 4000 "Poznań Weather" "$(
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

if [ ! -f "$OPEN_METEO_CACHE" ] || [ $(( $(date +%s) - $(head -n1 "$OPEN_METEO_CACHE") )) -gt $OPEN_METEO_TTL ]; then
  fetch_open_meteo
fi

WEATHER_JSON=$(tail -n +2 "$OPEN_METEO_CACHE")

if [ -z "$WEATHER_JSON" ]; then
  echo "Poznan"
  exit 1
fi

TEMPERATURE=$(echo "$WEATHER_JSON" | jq '.current.temperature_2m')
TEMPERATURE_ROUNDED=$(printf "%.0f" "$TEMPERATURE")
WEATHER_CODE=$(echo "$WEATHER_JSON" | jq '.current.weather_code')

case "$WEATHER_CODE" in
  0) DESC="CLR" ;;
  1|2) DESC="PCL" ;;
  3) DESC="OVC" ;;
  45|48) DESC="FOG" ;;
  51|53|55) DESC="DRZ" ;;
  61|63|65|80|81|82) DESC="RAN" ;;
  71|73|75|77|85|86) DESC="SNW" ;;
  95|96|99) DESC="TST" ;;
  *) DESC="UNK" ;;
esac

echo "${DESC} ${TEMPERATURE_ROUNDED}°C"
