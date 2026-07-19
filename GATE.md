# GATE — passphrase protection

Every function in `safari_hands.sh` is gated. Nothing drives Safari until the
passphrase is entered.

## Enroll (once per machine)

```bash
./setup_gate.sh
```

Prompts twice, silently. Writes a random 256-bit salt and a salted SHA-256 to
`~/.safari_hands/gate.sha256` (mode 0600, directory 0700).

## Use

```bash
source ./safari_hands.sh
sf_url            # first call prompts: passphrase:
sf_title          # within the session window: no prompt
sf_status         # unlocked (expires 14:32:10)  |  locked
sf_lock           # end the session now
```

Session length defaults to 30 minutes. Override:

```bash
export SAFARI_HANDS_SESSION_MINUTES=5
```

## What is and is not protected

**Protected:** running the tool. Without the passphrase, no navigation, no
clicking, no filling, no page reads.

**Not protected:** the source code itself. Anyone with the files can read them —
they are ordinary shell scripts. This gate stops *use of your machine*, not
disclosure of the method. That is the correct split: the method is public
knowledge (AppleScript), the machine is not.

## Design rules held

1. The passphrase is never written to disk — only `salt:sha256(salt:pass)`.
2. The hash lives **outside the repo** at `~/.safari_hands/`, so the repo can
   be cloned, forked, or published without carrying your secret.
3. `.gitignore` blocks `gate.sha256`, `session`, and `env_state_*` regardless.
4. Input is silent (`read -rs`) and never echoed or logged.
5. Three wrong attempts, then lockout for that invocation.
6. The variable holding the attempt is `unset` immediately after comparison.

## Verified behavior (2026-07-19, throwaway HOME)

| Test | Result |
|---|---|
| Enrollment stores no plaintext | PASS — grep for the passphrase found nothing |
| File permissions | PASS — `-rw-------` |
| Wrong passphrase | PASS — 3 attempts, then lockout, no action taken |
| Correct passphrase | PASS — unlocked, returned live URL |
| Session reuse | PASS — second call ran with no prompt |
| `sf_lock` | PASS — status returned to `locked` |

## Terminal note

Prompts read from `/dev/tty` when a terminal exists, and fall back to stdin
when one does not (so the gate still works under automation). Readability is
tested by actually opening the device — `[ -r /dev/tty ]` reports true in
contexts where the read then fails.

## Rotating

```bash
./setup_gate.sh     # answer "yes" to overwrite
rm -f ~/.safari_hands/session
```

## Lost passphrase

There is no recovery — that is the point of a one-way hash.

```bash
rm -rf ~/.safari_hands && ./setup_gate.sh
```
