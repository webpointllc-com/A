# STATE — machine-readable current status

This file is the handoff. Read it first; it is the answer to "where are we."
Update it in the same commit as the change it describes.

## What this repo is

MacBook control from the shell. Drive Safari with `osascript` — no browser
extension, no CDP, no daemon, no dependencies beyond macOS and Safari.

## Status: WORKING

| thing | state |
|---|---|
| Safari read (url, title, text, buttons) | working, verified live |
| Safari act (go, tab, click, fill, scroll) | working, verified live |
| Visual proof (`sf_say` banner) | working |
| Preflight (`env/env_check.sh`) | working, exit 0 on the Mac, exit 1 off-macOS |
| Demo (`demo.sh`) | working, ~20s visible run |
| Tiling (`tile.sh`) | working — Claude left, Safari right, no hidden actions |
| CI | green |
| Passphrase gate | REMOVED by design — see Decisions |

## Verified hosts

See `state/hosts/`. Each file is a real `env_check` capture, not a claim.
Run `./env/capture_state.sh` on a new machine and commit the result.

| host | os | result |
|---|---|---|
| Bills-MacBook-Pro | macOS 15.6.1, Darwin arm64 | READY — 7 pass, 0 fail |

## Decisions that should not be re-litigated

1. **No passphrase gate.** One was built, tested green, and removed the same
   day. The operator uses eye tracking and a toe mouse; a repeated typing
   prompt is a regression no matter how correct the crypto is. Visibility of
   the front Safari window is the control surface.
2. **Safari, not Chrome.** The Chrome extension path is unreachable from this
   environment (different account). Safari via Apple Events needs nothing
   installed and is always available on macOS.
3. **No Docker.** Apple Events cannot exist inside a container. This tool is
   host-bound by nature — that is a documented limit, not an unfinished task.
4. **No silent running.** Standing operator rule, 2026-07-19. Every action
   must be visible on screen as it happens. Run `./tile.sh` at session start so
   Claude and Safari sit side by side. Use `sf_say` to narrate on the page. If
   the operator says he sees nothing, stop and produce physical evidence — move
   the window, paint a banner, write a timestamped file — before continuing.
5. **Three-step pattern is mandatory.** ENUMERATE, ACT, CONFIRM. A click
   returning `CLICKED` proves an element was found, not that anything changed.

## Known limits

- Front document of the frontmost Safari window only.
- Cannot see Chrome/Firefox/Edge.
- macOS only.
- **The window hides behind other apps.** Actions run correctly but look like
  nothing happened. This caused a real trust failure on 2026-07-19. Mitigation
  is `./tile.sh` — run it first, every session.

## Next candidates (none started)

- `sf_wait_for "text"` — poll until a string appears, for slow pages.
- `sf_screenshot` — capture the window to a file for visual confirmation.
- Multi-window addressing instead of front-document-only.

## Freeze points

| tag | commit | what |
|---|---|---|
| `freeze-20260719` | `55cda8d` | first repo-ready state: 7-gate audit passed, CI green |
