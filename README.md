# safari_hands

Drive Safari from the shell with `osascript`. No browser extension, no CDP,
no automation framework. Works because macOS already exposes Safari to Apple
Events, and Safari can execute JavaScript in the front document.

Built and verified 2026-07-19 on Darwin arm64 (Safari front document =
github.com). Every function below was run live before commit.

## Why this exists

Browser-extension "hands" are tied to a specific browser and a specific
signed-in account. When that extension is unreachable, the assumption is
usually "no browser control available." That assumption is wrong on macOS.
Safari is controllable from any shell that has Apple Events permission.

## One-time setup

1. Safari -> Settings -> Advanced -> check **Show features for web developers**
2. Safari -> Develop menu -> check **Allow JavaScript from Apple Events**
3. First `osascript` call will raise a macOS permission prompt for the calling
   app (Terminal, or whatever process runs the shell). Approve it.

Verify setup:

```bash
osascript -e 'tell application "Safari" to return URL of front document'
```

If that prints a URL, you have hands.

## Usage

```bash
source ./safari_hands.sh

sf_url                          # where am I
sf_title                        # page title
sf_go https://github.com/new    # navigate
sf_buttons                      # list every clickable label on the page
sf_click "Create repository"    # click by exact label text
sf_fill "#repo-name" "myrepo"   # fill an input by CSS selector
sf_text                         # dump visible page text
sf_show                         # bring Safari to the front
sf_tab https://example.com      # open a new tab
sf_scroll 500                   # scroll down
sf_say "message"                # blue banner across the top (visual proof)
sf_clear                        # remove the banner
sf_js '<any javascript>'        # escape hatch

No passphrase, no prompts. Source it and go.
```

## The working pattern

Never click blind. Three steps, always:

1. **Enumerate** — `sf_buttons` to see what actually exists on the page.
2. **Act** — `sf_click` / `sf_fill` against a label you just confirmed.
3. **Confirm** — `sf_url` or `sf_text` to prove the state changed.

Step 3 is the part people skip. A click that returns `CLICKED` only proves the
element was found, not that the page did anything. Read the URL back.

## Failure modes

| Symptom | Cause | Fix |
|---|---|---|
| `NOT FOUND` from `sf_click` | Label text differs (whitespace, nested spans) | Run `sf_buttons` first, copy exact string |
| Empty return from `sf_js` | JavaScript-from-Apple-Events disabled | Develop menu, enable it |
| `-1743` error | Apple Events permission not granted | System Settings -> Privacy -> Automation |
| Click works, page unchanged | React/SPA ignored a synthetic event | Use `sf_fill` (it dispatches input+change) or dispatch a real MouseEvent |
| Wrong page acted on | Multiple windows; "front document" is whichever is frontmost | Bring the intended window forward first |

## Scope

This is a Safari tool. It cannot see or touch Chrome tabs, and it acts only on
the front document of the frontmost Safari window.
