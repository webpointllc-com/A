#!/bin/bash
# demo.sh — 20 seconds of visible proof. Watch the Safari window.
set -euo pipefail
cd "$(dirname "$0")"

bash env/env_check.sh >/dev/null 2>&1 || { echo "env not ready — run ./env/env_check.sh"; exit 1; }
# shellcheck source=safari_hands.sh
. ./safari_hands.sh

step() { sf_say "$1" >/dev/null; echo "  $1"; sleep 2; }

echo "watch Safari:"
sf_show >/dev/null; sleep 1
step "1/5  safari_hands is driving this window"
step "2/5  reading: $(sf_title)"
sf_scroll 400 >/dev/null; step "3/5  scrolled the page"
step "4/5  found $(sf_buttons | tr '|' '\n' | grep -c .) clickable elements"
step "5/5  done — clearing"
sf_clear >/dev/null
echo "final URL: $(sf_url)"
