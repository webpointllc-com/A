# HANDOFF — how this gets shared

Code and state move through this repo. Not through pasted blocks, not through
chat scrollback, not through a zip on a Desktop.

## Receiving (new machine, new session, new person)

```bash
git clone https://github.com/webpointllc-com/macbook-control.git
cd macbook-control
./tile.sh                   # see the browser while it works
cat state/STATE.md          # where things are
./env/env_check.sh          # can this machine run it? exit 0 = yes
./demo.sh                   # 20s of visible proof
source ./safari_hands.sh    # you now have hands
```

Four commands. No questions to ask anybody.

## Handing off

1. Make the change.
2. Update `state/STATE.md` in the **same commit** — status, decisions, limits.
3. If it is a new machine: `./env/capture_state.sh` and commit
   `state/hosts/<host>.txt`.
4. Push. CI runs on every push.
5. Tag if it is a real milestone: `git tag -f freeze-YYYYMMDD && git push -f origin freeze-YYYYMMDD`

## Rules

- **State lives in the repo, not in a conversation.** If the only record of a
  decision is chat scrollback, it is already lost.
- **Captures, not claims.** `state/hosts/` holds real command output. Never
  hand-write a host file.
- **Decisions get a why.** `STATE.md` records what was decided *and* the reason,
  so it is not rebuilt by the next person out of ignorance.
- **Never commit secrets.** No passphrases, no tokens. CI fails the build on
  token-shaped and passphrase-shaped strings.
- **No silent running.** The operator must be able to see actions as they
  happen. Anything that works correctly but invisibly is a defect.
- **A tag is a promise.** Tag only what has been thawed from a clean clone and
  verified, not what merely committed cleanly.
