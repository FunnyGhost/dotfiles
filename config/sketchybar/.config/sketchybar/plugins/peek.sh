#!/bin/bash

# Long-running: the top-edge peek (helper/peek.swift), so the macOS menu bar
# is reachable while the bar stays on top. Builds the helper into ~/.cache on
# first use and whenever it changes, then runs it. Started (and restarted on
# reload) like the other loops; the watchdog in recover.sh restarts it.

BIN="$HOME/.cache/sketchybar/peek"
SRC="$CONFIG_DIR/helper/peek.swift"

if [ ! -x "$BIN" ] || [ "$SRC" -nt "$BIN" ]; then
  mkdir -p "${BIN%/*}"
  swiftc -O "$SRC" -o "$BIN.$$" 2>/dev/null && mv -f "$BIN.$$" "$BIN" || {
    /bin/rm -f "$BIN.$$"
    exit 1
  }
fi

# Run it as a child, not exec: the watchdog finds loops by this script's name,
# and stopping this script must stop the helper too
"$BIN" "$(pgrep -x sketchybar | head -1)" &
child=$!
trap 'kill "$child" 2>/dev/null' EXIT TERM INT
wait "$child"
