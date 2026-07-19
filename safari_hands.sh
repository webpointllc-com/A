#!/bin/bash
# safari_hands.sh — drive Safari from the shell via osascript.
# No browser extension required. Verified 2026-07-19 on Darwin arm64.

sf_url() {            # current page URL
  osascript -e 'tell application "Safari" to return URL of front document'
}

sf_title() {          # current page title
  osascript -e 'tell application "Safari" to return name of front document'
}

sf_go() {             # sf_go https://example.com
  osascript -e "tell application \"Safari\" to set URL of front document to \"$1\""
}

sf_js() {             # sf_js '<javascript>'  -> returns last expression
  osascript -e "tell application \"Safari\" to do JavaScript \"$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')\" in front document"
}

sf_buttons() {        # list every clickable button label on the page
  sf_js 'Array.from(document.querySelectorAll("button,input[type=submit],a[role=button]")).map(b=>(b.textContent||b.value||"").trim()).filter(t=>t).join(" | ")'
}

sf_click() {          # sf_click "Create repository"  — exact text match
  sf_js "var t=Array.from(document.querySelectorAll('button,input[type=submit],a[role=button]')).find(x=>((x.textContent||x.value||'').trim())==='$1'); if(t){t.click();'CLICKED'}else{'NOT FOUND'}"
}

sf_fill() {           # sf_fill "#selector" "value"
  sf_js "var e=document.querySelector('$1'); if(e){e.focus();e.value='$2';e.dispatchEvent(new Event('input',{bubbles:true}));e.dispatchEvent(new Event('change',{bubbles:true}));'FILLED'}else{'NOT FOUND'}"
}

sf_text() {           # dump visible page text
  sf_js 'document.body.innerText.slice(0,4000)'
}
