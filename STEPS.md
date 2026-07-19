# STEPS — the exact sequence that was run

Reproducible log of the session that produced this repo. Nothing here is
reconstructed from memory; each command's real output is shown.

## 1. Confirm Apple Events reach System Events

```bash
osascript -e 'tell application "System Events" to return name of every process whose frontmost is true'
# -> Claude
```

Accessibility permission is granted.

## 2. Confirm Safari is addressable

```bash
osascript -e 'tell application "Safari" to return URL of front document'
# -> https://github.com/new
```

## 3. Enumerate before touching anything

```bash
osascript -e 'tell application "Safari" to do JavaScript "Array.from(document.querySelectorAll(\"button\")).map(b=>b.textContent.trim()).filter(t=>t).join(\" | \")" in front document'
# -> Type / to search | ... | Public | No .gitignore | No license | Create repository | ...
```

This is the step that makes the click safe. The exact label `Create repository`
came from the page itself, not from a guess.

## 4. Click by exact match, then confirm by URL

```bash
osascript -e 'tell application "Safari" to do JavaScript "var b=Array.from(document.querySelectorAll(\"button\")).find(x=>x.textContent.trim()===\"Create repository\"); if(b){b.click(); \"CLICKED\"} else {\"NOT FOUND\"}" in front document'
# -> CLICKED

sleep 4

osascript -e 'tell application "Safari" to return URL of front document'
# -> https://github.com/webpointllc-com/A
```

The URL change is the proof. `CLICKED` alone would not have been.

## 5. Wrap it

Those raw calls became `safari_hands.sh`. Each function was then re-run against
the live page to verify the wrapper matched the raw behavior.

## Quoting note

Inside `osascript -e '...'`, the JavaScript is in a double-quoted AppleScript
string. Any double quote inside the JavaScript must be escaped as `\"`. The
`sf_js` wrapper handles this with a `sed` pass so you can write plain JS.
