#!/bin/bash
# setup_gate.sh — one-time enrollment. Run once per machine.
# Writes a random salt + salted SHA-256 to ~/.safari_hands/gate.sha256 (0600).
# The passphrase itself is never written anywhere.
set -euo pipefail

GATE_DIR="$HOME/.safari_hands"
GATE_FILE="$GATE_DIR/gate.sha256"

_read_secret() {
  local __v
  printf '%s' "$1" >&2
  if (: < /dev/tty) 2>/dev/null; then IFS= read -rs __v < /dev/tty; else IFS= read -rs __v; fi
  echo >&2
  printf '%s' "$__v"
}

if [ -f "$GATE_FILE" ]; then
  printf 'already enrolled. overwrite? (yes/no): ' >&2
  if (: < /dev/tty) 2>/dev/null; then IFS= read -r a < /dev/tty; else IFS= read -r a; fi
  [ "$a" = "yes" ] || { echo "kept existing."; exit 0; }
fi

p1=$(_read_secret 'new passphrase: ')
p2=$(_read_secret 'confirm:        ')
[ -n "$p1" ] || { echo "empty passphrase rejected." >&2; exit 1; }
[ "$p1" = "$p2" ] || { echo "did not match." >&2; exit 1; }

SALT=$(head -c 32 /dev/urandom | shasum -a 256 | awk '{print $1}')
HASH=$(printf '%s:%s' "$SALT" "$p1" | shasum -a 256 | awk '{print $1}')
unset p1 p2

mkdir -p "$GATE_DIR"; chmod 700 "$GATE_DIR"
printf '%s:%s\n' "$SALT" "$HASH" > "$GATE_FILE"
chmod 600 "$GATE_FILE"

echo "enrolled. hash stored at $GATE_FILE (outside the repo)."
echo "the passphrase itself was not written to disk."
