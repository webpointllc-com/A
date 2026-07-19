#!/bin/bash
# capture_state.sh — record THIS machine's verified env into state/hosts/.
# Run on any new host, then commit. State travels by git, not by paste.
set -euo pipefail
cd "$(dirname "$0")/.."

HOST=$(hostname -s)
OUT="state/hosts/${HOST}.txt"
mkdir -p state/hosts

{
  echo "host:      $HOST"
  echo "user:      $(whoami)"
  echo "os:        $(uname -sm)"
  [ "$(uname -s)" = "Darwin" ] && echo "macos:     $(sw_vers -productVersion)"
  echo "captured:  $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  echo "commit:    $(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
  echo
  echo "--- env_check ---"
  TERM=dumb bash env/env_check.sh 2>&1 | sed 's/\x1b\[[0-9;]*m//g'
  echo "exit: $?"
} > "$OUT"

echo "wrote $OUT"
echo "commit it so the next machine/session sees this host's real state:"
echo "  git add $OUT && git commit -m \"state: $HOST env capture\" && git push"
