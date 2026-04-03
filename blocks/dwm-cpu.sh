#!/bin/bash

SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"

get_cpu_usage() {
    read _ u n s i io irq sirq st g < /proc/stat
    prev_idle=$((i + io))
    prev_non_idle=$((u + n + s + irq + sirq + st))
    prev_total=$((prev_idle + prev_non_idle))
    sleep 0.5
    read _ u n s i io irq sirq st g < /proc/stat
    idle=$((i + io))
    non_idle=$((u + n + s + irq + sirq + st))
    total=$((idle + non_idle))
    echo $(( (100 * (total - prev_total - (idle - prev_idle))) / (total - prev_total) ))
}

cpu_usage=$(get_cpu_usage)

if [ -n "$BUTTON" ]; then
    case "$BUTTON" in
        1)
            loadavg=$(awk '{printf "%s (1m)  %s (5m)  %s (15m)", $1, $2, $3}' /proc/loadavg)
            tasks=$(ps --no-headers -e | wc -l)
            top_procs=$(ps -eo pid,%cpu,comm --sort=-%cpu | head -n 4 | tail -n 3 | awk '{$1=$1; printf "• %s (PID %s): %s%%\n", $3, $1, $2}')

            notify-send -u normal -t 4000 "CPU Info" "$(
cat <<EOF
Current Usage: $cpu_usage%
Load Average:  $loadavg
Running Tasks: $tasks

Top Processes:
$top_procs
EOF
)"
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

# slots=4
# filled=$(( cpu_usage * slots / 100 ))
# empty=$(( slots - filled ))

# printf -v filled_bar '%*s' "$filled" ''
# filled_bar=${filled_bar// /█}
# printf -v empty_bar '%*s' "$empty" ''
# empty_bar=${empty_bar// /░}

# out="CPU: [${filled_bar}${empty_bar}] ${cpu_usage}%"
echo "CPU: ${cpu_usage}%"
