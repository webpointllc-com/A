#!/bin/bash
# gate.sh — passphrase gate for safari_hands.
#
# SECURITY MODEL
#   The passphrase is NEVER stored, NEVER committed, NEVER echoed.
#   Only a salted SHA-256 lives on disk, and it lives OUTSIDE this repo at
#   ~/.safari_hands/  (chmod 600). This repo is safe to publish.
#
#   Run ./setup_gate.sh once per machine to enroll.

GATE_DIR="$HOME/.safari_hands"
GATE_FILE="$GATE_DIR/gate.sha256"
SESSION_FILE="$GATE_DIR/session"
SESSION_MINUTES="${SAFARI_HANDS_SESSION_MINUTES:-30}"

_gate_read_secret() {  # $1 = prompt. Uses the terminal when there is one,
                       # falls back to stdin so the gate works under automation.
  local __v
  printf '%s' "$1" >&2
  if (: < /dev/tty) 2>/dev/null; then IFS= read -rs __v < /dev/tty; else IFS= read -rs __v; fi
  echo >&2
  printf '%s' "$__v"
}

_gate_hash() {  # _gate_hash <salt> <passphrase>
  printf '%s:%s' "$1" "$2" | shasum -a 256 | awk '{print $1}'
}

_gate_session_valid() {
  [ -f "$SESSION_FILE" ] || return 1
  local exp; exp=$(cat "$SESSION_FILE" 2>/dev/null)
  case "$exp" in ''|*[!0-9]*) return 1 ;; esac
  [ "$(date +%s)" -lt "$exp" ]
}

gate_lock() {   # drop the unlocked session immediately
  rm -f "$SESSION_FILE"
  echo "locked."
}

gate_status() {
  if _gate_session_valid; then
    local exp; exp=$(cat "$SESSION_FILE")
    echo "unlocked (expires $(date -r "$exp" '+%H:%M:%S'))"
  else
    echo "locked"
  fi
}

gate_unlock() {
  if [ ! -f "$GATE_FILE" ]; then
    echo "gate: not enrolled on this machine. run ./setup_gate.sh first." >&2
    return 1
  fi
  if _gate_session_valid; then return 0; fi

  local salt stored tries=0 attempt
  salt=$(awk -F: '{print $1}' "$GATE_FILE")
  stored=$(awk -F: '{print $2}' "$GATE_FILE")

  while [ "$tries" -lt 3 ]; do
    attempt=$(_gate_read_secret 'passphrase: ')
    if [ "$(_gate_hash "$salt" "$attempt")" = "$stored" ]; then
      unset attempt
      mkdir -p "$GATE_DIR"; chmod 700 "$GATE_DIR"
      echo $(( $(date +%s) + SESSION_MINUTES * 60 )) > "$SESSION_FILE"
      chmod 600 "$SESSION_FILE"
      echo "unlocked for ${SESSION_MINUTES}m." >&2
      return 0
    fi
    unset attempt
    tries=$((tries+1))
    echo "gate: wrong passphrase ($tries/3)" >&2
  done
  echo "gate: locked out." >&2
  return 1
}

# require_gate — call at the top of any action that touches the machine
require_gate() { gate_unlock || exit 1; }
