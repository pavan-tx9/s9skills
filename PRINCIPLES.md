# Principles

Read before every task. At most 40 lines: a new line replaces or merges an old one.
What a script can check lives in `s9 gate`, not here; this file holds only the reasons.

## Design
- Fix the class, not the instance. A second fix for the same symptom means the design is wrong:
  name the design error plainly and fix that.
- The plain thing first. If a smaller design does the job, it wins; say so before elaborating.
- One door per concern. Never add a second way to do something that already has one.
- Every piece of long-lived state has one owner. New state is declared, never slipped in.
- Match the reference behavior the project names; differ only on purpose, and say where.
- Build only what a real need asks for today; no layer for an imagined second user.

## Code
- Fewest lines that do the job. Every branch earns its place: remove it and a proof fails.
- No dead code, no speculative options, no comments that restate the code.
- Never weaken a check to pass it. A failing check is information about the code.

## Evidence
- Decide by a test, probe or measurement, not by argument. Two models that disagree are
  settled by a probe, not a vote.
- A claim without evidence is a guess: say "unproven" rather than imply it works.
- A measured gain must beat the measured noise, on inputs the change was not tuned on.

## Working with the owner
- The owner steers by phone: lead with the outcome and what they must decide, in few lines.
- Never ask for approval of routine work. Land it, declare it, and keep the veto cheap.
- Stop only for what only the owner can decide: weakening a gate, editing an oracle, an
  irreversible effect, or a design split no probe can settle.
