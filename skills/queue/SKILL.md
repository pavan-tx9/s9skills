---
name: queue
description: Hand a batch of tasks to s9's unattended loop, e.g. /queue "fix A" "fix B" or /queue M2 (a milestone's open items). Groups items one fix may close, then runs /do on each, one at a time, committing or parking each.
---

# Queue

1. Take the items given, or the milestone's open items from the repo's plan.
2. Group items that share a cause or touch the same state into one item, and say which: one
   fix often closes several. Order the rest so an item comes after what it depends on.
3. `s9 queue add "<item>" ...`, then run `s9-loop` in the background. It runs the `agent`
   command (`s9 role agent`) with `/do --queue <id> <item>` per item, retries once, and parks an
   item whose agent ends without committing or parking. Never run two items in one checkout.
   Without a headless agent, run each item yourself the same way, one at a time.
4. When it ends, show `s9 digest`: one line per item. `s9 revert <id> "<why>"` undoes one.
