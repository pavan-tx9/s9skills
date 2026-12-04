# s9skills

Agent skills for coding in any repo, the same way every time: prove the change, keep it small,
fix the cause instead of the symptom, and don't ask the owner about routine work.

You type two commands:

- `/do <task>`: one task, start to finish.
- `/queue <tasks>`: a batch, run unattended, one after another.

## Install

```sh
git clone https://github.com/pavan-tx9/s9skills ~/Developer/personal/s9skills
cd ~/Developer/personal/s9skills
./install.sh
```

It finds every Claude account on the machine (`~/.claude`, `~/.claude-*`, `$CLAUDE_CONFIG_DIR`),
lists them, and asks which to install into; Enter means all. To skip the question, name the
skills folders yourself: `./install.sh ~/.claude-work/skills`.

It links `/do` and `/queue` into each account's skills folder, and `s9` and `s9-loop` into
`~/.local/bin`. Nothing is copied, so `git pull` updates everything.

## First run

The first `/do` in any repo asks which model takes each role, choosing from the models it can
actually reach:

| Role | Does |
|---|---|
| lead | builds the change |
| designer | proposes a design when one is needed |
| designer2 | a second proposal, only for a split a probe can't settle (or `none`) |
| attacker | tries to break the result (may fall back to another model, flagged) |
| checker | tests and checks only (may fall back, flagged) |

It saves them to `~/.config/s9skills/roles.json`. Run `/do setup` to change them.

## What `/do` does

1. Writes a proof (a test or probe) that fails before the change.
2. Makes the smallest change that passes it.
3. Runs `s9 gate`, which refuses the change if:
   - the build or tests fail;
   - the proof still fails, or still passes with any added piece of code removed;
   - a test file was deleted, or a protected check lost lines.

   Adding a check is always allowed.
4. Brings in a designer and an attacker only when the change touches declared state, a public
   contract or a schema, or keeps failing in the same place.
5. Commits and pushes to main. Anything only you can decide (weakening a gate, an irreversible
   change, a split no probe settles) is parked instead.

## What you see

`s9 digest` prints one line per task: its id, outcome, minutes and flags (new state, a fallback
model used, unproven). To undo one: `s9 revert <id> "<why>"`.

## A repo's settings

An optional `s9.json` at the repo root. It starts small and grows only when a rule earns a check:

```json
{"build": "make", "test": "make test", "protect": ["tools/check.sh"], "owners": {"src/core/*": "core"}}
```

With no tests at all, work still lands, marked `unproven`.

## Files

- `PRINCIPLES.md`: the philosophy every task reads (40 lines at most).
- `skills/do`, `skills/queue`: the two skills.
- `bin/s9`: the runner (gate, ledger, queue, roles). `s9 help` lists its commands.
- `bin/s9-loop`: runs the queue.
- `tests/run.sh`: proves the runner on throwaway repos.
