#!/bin/bash

CHARS=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)
SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"

read pct used_g total_g < <(
  awk '
    /^MemTotal:/     {T=$2}
    /^MemAvailable:/ {A=$2}
    END {
      U=T-A
      printf "%d %.1f %.1f\n", U*100/T, U/1024/1024, T/1024/1024
    }' /proc/meminfo
)

read swap_used swap_total < <(
  awk '
    /^SwapTotal:/ {T=$2}
    /^SwapFree:/  {F=$2}
    END {
      U=T-F
      printf "%.1f %.1f\n", U/1024/1024, T/1024/1024
    }' /proc/meminfo
)

if [ -n "$BUTTON" ]; then
    case "$BUTTON" in
        1)
            top_procs=$(ps -eo pid,rss,comm --sort=-rss | head -n 4 | tail -n 3 | awk '{
              rss_mb = $2 / 1024
              printf "• %s (PID %s): %.1fG\n", substr($3,0,30), $1, rss_mb / 1024
            }')

            notify-send -u normal -t 4000 "  RAM & Swap Usage" \
"RAM:  ${used_g}G / ${total_g}G
Swap: ${swap_used}G / ${swap_total}G

Top Processes:
$top_procs"
            ;;
        2)
            st -e nvim $SCRIPT_PATH
            ;;
        3)
            st -e btop
            ;;
    esac
    exit 0
fi

idx=$(( pct * (${#CHARS[@]} - 1) / 100 ))
printf "  %s %.1fG/%.1fG\n" "${CHARS[$idx]}" "$used_g" "$total_g"
