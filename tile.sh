#!/bin/bash
# tile.sh — put Claude on the left and Safari on the right so the operator
# can SEE every action. No silent running.
set -euo pipefail

read -r _ _ W H < <(osascript -e 'tell application "Finder" to get bounds of window of desktop' | tr ',' ' ')
HALF=$(( W / 2 ))
TOP=25

osascript -e "tell application \"Safari\" to set bounds of front window to {$((HALF+5)), $TOP, $W, $H}" >/dev/null
osascript -e "tell application \"System Events\" to tell process \"Claude\" to set position of front window to {0, $TOP}" >/dev/null 2>&1 || true
osascript -e "tell application \"System Events\" to tell process \"Claude\" to set size of front window to {$((HALF-5)), $((H-TOP))}" >/dev/null 2>&1 || true

echo "tiled on ${W}x${H}: Claude left, Safari right"
osascript -e 'tell application "Safari" to get bounds of front window'
