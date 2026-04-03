#!/bin/sh

SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"

if [ -n "$BUTTON" ]; then
  case "$BUTTON" in
    1)
      TODAY=$(date +%-d)
      CAL=$(cal | sed -E "s/(^| )($TODAY)( |$)/[\2]/")
      notify-send -t 4000 "Calendar" "$CAL"
        ;;
    2)
      st -e nvim $SCRIPT_PATH
      ;;
  esac
  exit 0
fi

if [ "$BUTTON" = "1" ]; then
    exit 0
fi

date '+%b %d %H:%M '
