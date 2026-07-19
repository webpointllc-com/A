#!/bin/bash
# safari_hands.sh — drive Safari from the shell. No gate. No prompts.
# source ./safari_hands.sh   then just call the functions.

_r() { osascript -e "$1"; }
_esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

sf_js()      { _r "tell application \"Safari\" to do JavaScript \"$(_esc "$1")\" in front document"; }
sf_url()     { _r 'tell application "Safari" to return URL of front document'; }
sf_title()   { _r 'tell application "Safari" to return name of front document'; }
sf_show()    { _r 'tell application "Safari" to activate'; }
sf_go()      { sf_show >/dev/null; _r "tell application \"Safari\" to set URL of front document to \"$1\""; sleep 2; sf_url; }
sf_tab()     { _r "tell application \"Safari\" to make new document with properties {URL:\"$1\"}" >/dev/null; sleep 2; sf_url; }
sf_buttons() { sf_js 'Array.from(document.querySelectorAll("button,input[type=submit],a[role=button]")).map(b=>(b.textContent||b.value||"").trim()).filter(t=>t).join(" | ")'; }
sf_click()   { sf_js "var t=Array.from(document.querySelectorAll('button,input[type=submit],a[role=button]')).find(x=>((x.textContent||x.value||'').trim())==='$1'); if(t){t.click();'CLICKED'}else{'NOT FOUND'}"; }
sf_fill()    { sf_js "var e=document.querySelector('$1'); if(e){e.focus();e.value='$2';e.dispatchEvent(new Event('input',{bubbles:true}));e.dispatchEvent(new Event('change',{bubbles:true}));'FILLED'}else{'NOT FOUND'}"; }
sf_text()    { sf_js 'document.body.innerText.slice(0,4000)'; }
sf_scroll()  { sf_js "window.scrollBy(0,${1:-500});'ok'"; }
sf_say()     { sf_js "var d=document.getElementById('sfsay')||document.body.appendChild(Object.assign(document.createElement('div'),{id:'sfsay'})); d.style.cssText='position:fixed;top:0;left:0;right:0;z-index:999999;background:#4A9EFF;color:#000;font:700 24px -apple-system;padding:20px;text-align:center'; d.textContent='$1'; 'ok'"; }
sf_clear()   { sf_js "var d=document.getElementById('sfsay'); if(d)d.remove(); var p=document.getElementById('claudeproof'); if(p)p.remove(); 'cleared'"; }
