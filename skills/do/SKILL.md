---
name: do
description: Do one coding task the s9 way — a proof that fails first, the smallest change, then `s9 gate` — escalating to design and attack only when the gate or the task calls for it. Use for any task in any repo, e.g. /do fix the caret jump, /do next, /do --spike try X, /do --design rework Y, /do setup.
---

# Do

Read `$(s9 home)/PRINCIPLES.md` first. `s9` is the runner: it decides what passes, you don't.

1. **Roles.** Run `s9 roles`. If it exits 1, or the task is `setup`: list the models you can
   actually reach (in T3 Code, `orchestrator_capabilities`; in Claude Code, your own model and
   your subagents' models; CLIs on PATH: `command -v claude codex gemini`). Ask the owner which
   model takes each role (AskUserQuestion: one question per role, one option per reachable
   model, your suggestion first): lead (builds), designer, designer2 (proposes when a split needs
   it, or `none`), attacker, checker (tests and checks only). Attacker and checker may take an
   ordered fallback chain. Also ask the `agent` command `s9-loop` runs (e.g. `claude -p`).
   Save with `s9 roles set lead=... attacker=a,b ...`. If a configured model is no longer
   reachable, ask again for that role only. Never pick for the owner.
2. **Repo.** No `s9.json`: write one with only the build and test commands the repo already has.
   None exist: the task lands `unproven`, and propose a test command as the next task.
3. **Start.** `s9 start "<task>"` (`--id <qid>` from `/queue`, `--spike` for exploration: own
   branch, no gate, never merges). `/do next` takes the first open item of the repo's plan.
4. **Prove first.** In three lines: what changes, the proof, what must not change. Write the proof
   (a test or probe command that builds what it needs) and run `s9 proof "<cmd>"`: it must fail
   now. Name one sibling input the fix was not written for and put it in the proof too.
5. **Build.** The smallest change, then `s9 gate`. Refused: fix the cause. Never edit a protected
   check, the test command or a test file to make it pass.
6. **Escalate to design** when `s9 gate` flags `owner:`, the change adds long-lived state, a
   public contract or a schema, the ledger (`s9 digest 50`) shows this proof or area failing
   before, or the task says `--design`. Then:
   - the designer proposes a contract that answers, with evidence: what class this removes (its
     sibling inputs, in the proof), the smallest version, whether it adds a second way to do
     something, what state it adds and who owns it;
   - designer2 only for a split you cannot settle with a probe;
   - the attacker tries to break the result. A finding counts with a failing test, a failing
     check, or a smaller diff that passes the gate; fix those, list the rest in the report.
   - A role served by a fallback: `s9 flag "fallback: <model> for <role>"`.
7. **Declare.** New state: `s9 flag "+state <what>, owner <who>"`. A new rule gets its check
   added to a protected check script (adding is free), or one `unchecked:` line in the
   project's constitution if no check can see it.
8. **Land.** `s9 commit "<message>"` (pushes main when there is a remote). Only the owner can
   decide: weakening a gate, editing an oracle, an irreversible effect (a migration, a
   deletion of data), a split no probe settles. For those, `s9 park "<why>"`.
9. **Report** in five lines or fewer: outcome and id, flags, what to check by hand. A veto is
   `s9 revert <id> "<why>"`; record it on the item, and add it to PRINCIPLES.md only if it
   generalizes.

Unattended (`--queue`): never ask; park instead. Don't end your turn while a command or a
delegate you started is still running.
