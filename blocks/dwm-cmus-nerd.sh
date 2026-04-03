#!/bin/bash

SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}")"

if [ -n "$BUTTON" ]; then
    case "$BUTTON" in
        1)
            cmus-remote -u
            ;;
        2)
          st -e nvim $SCRIPT_PATH
          ;;
        3)
            cmus-remote -n
            ;;
    esac
    exit 0
fi

TITLE=$(cmus-remote -C "format_print '%a - %t'")
FILENAME=$(cmus-remote -C "format_print '%f'" | sed 's|.*/||; s|\..*||')
STATUS=$(cmus-remote -C "status" | grep "status")

if [ "$STATUS" = "status paused" ]; then
  ICON=" "
elif [ "$STATUS" = "status playing" ]; then
  ICON=" "
else
  ICON="󰎇 "
fi

if [ -z "$TITLE" ]; then
  DISPLAY="$FILENAME"
else
  DISPLAY="$TITLE"
fi

if [ -z "$DISPLAY" ]; then
  exit 0
else
  echo "  $ICON $DISPLAY "
fi
