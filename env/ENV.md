# ENV — required machine state

Run `./env_check.sh` before anything else on a new machine. Exit 0 = ready.
It changes nothing; it only reports.

## What must be true

| # | Requirement | Why | Fix if missing |
|---|---|---|---|
| 1 | macOS | Apple Events are macOS-only | no workaround — this tool is macOS-bound |
| 2 | `osascript` on PATH | the whole transport | install Command Line Tools |
| 3 | Safari installed | target app | — |
| 4 | Safari running with a real page | commands act on *front document*; none exists otherwise | `open -a Safari` |
| 5 | Automation permission for the calling process | Apple Events are gated per-app | System Settings -> Privacy & Security -> Automation -> enable your terminal/app for **System Events** and **Safari** |
| 6 | Allow JavaScript from Apple Events | without it every `do JavaScript` returns empty | Safari -> Settings -> Advanced -> "Show features for web developers", then **Develop -> Allow JavaScript from Apple Events** |

## Two traps worth knowing

**The prefs lie.** `defaults read com.apple.Safari AllowJavaScriptFromAppleEvents`
can report `unset` on a machine where the feature is working fine — Safari does
not always persist the toggle to that key in a readable way. Never gate on the
pref. `env_check.sh` treats pref reads as informational and relies on a live
`do JavaScript` round-trip as the authoritative test.

**Numbers come back as reals.** Safari coerces a JS number into an AppleScript
real, so `1+1` returns `2.0`, not `2`. Any check comparing against `"2"` will
false-negative. Probe with a string (`String(1+1)+"-ok"`). This bug was in the
first version of `env_check.sh` and was caught by running it.

## Permission prompts

The first Apple Events call from a new process triggers a macOS dialog. It must
be approved interactively — it cannot be scripted away, by design. If a machine
is headless or the prompt was previously denied, clear it with:

```bash
tccutil reset AppleEvents
```

then re-run `env_check.sh` and approve when asked.

## Per-machine state

Record each machine's result rather than assuming parity:

```bash
./env_check.sh > "env_state_$(hostname -s)_$(date -u +%Y%m%d).txt" 2>&1
```

Verified READY: `Bills-MacBook-Pro`, macOS 15.6.1, Darwin arm64, 2026-07-19 —
7 pass, 0 fail, 2 informational warnings (both pref reads, see trap above).
