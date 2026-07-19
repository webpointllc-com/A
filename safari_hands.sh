#!/bin/bash
# safari_hands.sh — drive Safari from the shell via osascript.
# Gated: every function requires the passphrase (see gate.sh).
# Verified 2026-07-19 on Darwin arm64.

_SH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=gate.sh
. "$_SH_DIR/gate.sh"

_sf_guard() { gate_unlock || return 1; }

_sf_raw() { osascript -e "$1"; }

sf_url()   { _sf_guard || return 1; _sf_raw 'tell application "Safari" to return URL of front document'; }
sf_title() { _sf_guard || return 1; _sf_raw 'tell application "Safari" to return name of front document'; }
sf_go()    { _sf_guard || return 1; _sf_raw "tell application \"Safari\" to set URL of front document to \"$1\""; }

sf_js() {  # sf_js '<javascript>'
  _sf_guard || return 1
  _sf_raw "tell application \"Safari\" to do JavaScript \"$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')\" in front document"
}

sf_buttons() {
  _sf_guard || return 1
  sf_js 'Array.from(document.querySelectorAll("button,input[type=submit],a[role=button]")).map(b=>(b.textContent||b.value||"").trim()).filter(t=>t).join(" | ")'
}

sf_click() {  # sf_click "Exact Label"
  _sf_guard || return 1
  sf_js "var t=Array.from(document.querySelectorAll('button,input[type=submit],a[role=button]')).find(x=>((x.textContent||x.value||'').trim())==='$1'); if(t){t.click();'CLICKED'}else{'NOT FOUND'}"
}

sf_fill() {  # sf_fill "#selector" "value"
  _sf_guard || return 1
  sf_js "var e=document.querySelector('$1'); if(e){e.focus();e.value='$2';e.dispatchEvent(new Event('input',{bubbles:true}));e.dispatchEvent(new Event('change',{bubbles:true}));'FILLED'}else{'NOT FOUND'}"
}

sf_text() { _sf_guard || return 1; sf_js 'document.body.innerText.slice(0,4000)'; }

# session control
sf_lock()   { gate_lock; }
sf_status() { gate_status; }
