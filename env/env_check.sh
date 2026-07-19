#!/bin/bash
# env_check.sh — verify a machine can actually run safari_hands.sh.
# Read-only. Changes nothing. Exit 0 = ready, 1 = blocked.
# Run this FIRST on any new machine.

PASS=0; FAIL=0; WARN=0
ok()   { printf '  \033[32mOK\033[0m    %s\n' "$1"; PASS=$((PASS+1)); }
bad()  { printf '  \033[31mFAIL\033[0m  %s\n     -> %s\n' "$1" "$2"; FAIL=$((FAIL+1)); }
warn() { printf '  \033[33mWARN\033[0m  %s\n     -> %s\n' "$1" "$2"; WARN=$((WARN+1)); }

echo "safari_hands env check — $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
echo "host: $(hostname -s)   user: $(whoami)   os: $(uname -sm)"
echo

# 1. platform
if [ "$(uname -s)" = "Darwin" ]; then
  ok "macOS ($(sw_vers -productVersion))"
else
  bad "not macOS" "safari_hands is macOS-only; Apple Events do not exist elsewhere"
  echo; echo "BLOCKED"; exit 1
fi

# 2. osascript
if command -v osascript >/dev/null 2>&1; then
  ok "osascript present"
else
  bad "osascript missing" "reinstall macOS command line tools"
fi

# 3. Safari installed
if [ -d /Applications/Safari.app ]; then
  ok "Safari installed"
else
  bad "Safari not at /Applications/Safari.app" "install Safari"
fi

# 4. Safari running
if pgrep -xq Safari; then
  ok "Safari running"
else
  warn "Safari not running" "open -a Safari  (a front document must exist)"
fi

# 5. Apple Events / Automation permission
AE=$(osascript -e 'tell application "System Events" to return "reachable"' 2>&1)
if [ "$AE" = "reachable" ]; then
  ok "Apple Events permission granted"
else
  bad "Apple Events blocked ($AE)" "System Settings -> Privacy & Security -> Automation -> enable your terminal/app for System Events AND Safari"
fi

# 6. front document addressable
URL=$(osascript -e 'tell application "Safari" to return URL of front document' 2>&1)
case "$URL" in
  http*) ok "front document readable: $URL" ;;
  *)     bad "cannot read front document ($URL)" "open a Safari window with a real page loaded" ;;
esac

# 7. JavaScript from Apple Events — the one that silently breaks everything
# use a string return, not a number: Safari coerces JS numbers to AppleScript
# reals ("2.0"), which makes a naive numeric equality test fail spuriously.
JS=$(osascript -e 'tell application "Safari" to do JavaScript "String(1+1)+\"-ok\"" in front document' 2>&1)
if [ "$JS" = "2-ok" ]; then
  ok "JavaScript from Apple Events enabled"
else
  bad "JavaScript from Apple Events disabled ($JS)" "Safari -> Settings -> Advanced -> 'Show features for web developers', then Develop menu -> 'Allow JavaScript from Apple Events'"
fi

# 8. pref keys (informational — the live test above is authoritative)
DEV=$(defaults read com.apple.Safari IncludeDevelopMenu 2>/dev/null || echo unset)
AJS=$(defaults read com.apple.Safari AllowJavaScriptFromAppleEvents 2>/dev/null || echo unset)
[ "$DEV" = "1" ] && ok "pref IncludeDevelopMenu=1" || warn "pref IncludeDevelopMenu=$DEV" "informational only; live test above is what counts"
[ "$AJS" = "1" ] && ok "pref AllowJavaScriptFromAppleEvents=1" || warn "pref AllowJavaScriptFromAppleEvents=$AJS" "informational only; may read 'unset' while still working"

echo
echo "pass=$PASS fail=$FAIL warn=$WARN"
if [ "$FAIL" -gt 0 ]; then echo "STATE: BLOCKED — fix FAIL lines above"; exit 1; fi
echo "STATE: READY"; exit 0
