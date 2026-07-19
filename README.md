# macbook-control

Drive Safari from the shell with `osascript`. No browser extension, no CDP, no
Selenium, no Playwright, no daemon. Two dependencies: macOS and Safari.

Built and verified 2026-07-19 on macOS 15.6.1, Darwin arm64. Every function in
this repo was executed against a live Safari window before commit.

```bash
./tile.sh                  # see the browser while it works
source ./safari_hands.sh
sf_go https://github.com
sf_say "hello"
```

**No silent running.** Every action this tool takes should be visible on screen
as it happens. `tile.sh` puts the browser beside your terminal; `sf_say` prints
what is happening onto the page itself.

## Why this exists

Browser automation for an assistant is usually assumed to require a browser
extension. When that extension is unreachable — wrong account, not installed,
not signed in — the usual conclusion is "no browser control available."

That conclusion is wrong on macOS. Safari has been scriptable through Apple
Events for two decades, and it will execute arbitrary JavaScript in the front
document on request. Any shell with Automation permission has hands.

## Setup

```bash
./env/env_check.sh
```

Read-only. Exit 0 means ready. See [ENV.md](ENV.md) for what it checks and how
to fix each failure. Short version: enable **Develop → Allow JavaScript from
Apple Events** in Safari, and approve the Automation prompt the first time it
appears.

## API

| call | does |
|---|---|
| `sf_url` | URL of the front document |
| `sf_title` | title of the front document |
| `sf_show` | bring Safari to the front |
| `sf_go URL` | navigate the front document, returns the new URL |
| `sf_tab URL` | open a new tab, returns its URL |
| `sf_buttons` | list every clickable label on the page |
| `sf_click "Label"` | click by exact label text |
| `sf_fill "#sel" "value"` | fill an input; dispatches `input` and `change` |
| `sf_text` | visible page text, first 4000 chars |
| `sf_scroll N` | scroll down N pixels (default 500) |
| `sf_say "msg"` | paint a banner across the top of the page |
| `sf_clear` | remove the banner |
| `sf_js '<javascript>'` | escape hatch — run anything |

No prompts, no gate. Source it and go.

## The pattern — three steps, never two

```bash
sf_buttons                    # 1. ENUMERATE — what actually exists
sf_click "Create repository"  # 2. ACT — against a label you just confirmed
sf_url                        # 3. CONFIRM — prove the state changed
```

Step 3 is the one people drop. `sf_click` returning `CLICKED` proves only that
an element was found and a click was dispatched. It does not prove the page did
anything. Modern sites swallow synthetic events constantly. Read the state back.

`sf_say` exists for the same reason: when a human is watching the window, a
banner is proof the automation is where it claims to be.

## Gotchas

Each of these cost real debugging time. They are in the code as comments too.

**Numbers come back as reals.** Safari coerces a JS number into an AppleScript
real, so `1+1` returns `2.0`, not `2`. A check comparing against `"2"`
false-negatives. Probe with a string: `String(1+1)+"-ok"`.

**The preferences lie.** `defaults read com.apple.Safari
AllowJavaScriptFromAppleEvents` can report `unset` on a machine where the
feature works perfectly. Never gate on the pref. `env_check.sh` uses a live
round-trip as the authoritative test and treats pref reads as informational.

**`[ -r /dev/tty ]` lies too.** It reports true in contexts where the read then
fails. Test by actually opening the device: `(: < /dev/tty) 2>/dev/null`.

**Front document means frontmost.** With several Safari windows open, commands
land on whichever is frontmost — not necessarily the one you were looking at.
`sf_show` first if there is any doubt.

## Continuous integration

`.github/workflows/ci.yml` runs on every push:

- `bash -n` syntax check on every script
- `shellcheck -S warning`
- secret scan (fails the build on token-shaped or passphrase-shaped strings)
- parity check — every function documented in the table above must exist in
  `safari_hands.sh`, and every function in the file must appear in the table
- `env_check.sh` must exit **1** on Linux, proving it refuses a non-macOS host
  instead of failing obscurely

CI cannot test Safari itself — GitHub runners have no Safari and no Apple
Events. The live behaviour is verified by `demo.sh` on a real Mac. CI guards
the things that can rot silently: syntax, lint, secrets, and docs drifting out
of sync with code.

## Scope and limits

Safari only. Cannot see or touch Chrome, Firefox, or Edge tabs. Acts only on
the front document of the frontmost Safari window. macOS only — Apple Events do
not exist on Linux or Windows.

This is deliberately a small tool. It does not manage sessions, retry, wait for
selectors, or model page state. It gives you a shell prompt inside a browser
window and gets out of the way.

## Files

| file | purpose |
|---|---|
| `safari_hands.sh` | the tool — source it |
| `env_check.sh` | preflight; exit 0 = ready |
| `demo.sh` | visible 20-second proof it works |
| `tile.sh` | Claude left, Safari right — run first so nothing runs unseen |
| `ENV.md` | required machine state, per-check fixes |
| `STEPS.md` | the original session log, real commands and output |

## License

MIT. See [LICENSE](LICENSE).
