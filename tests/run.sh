#!/bin/bash
# Proves bin/s9 on throwaway repos. Each check prints ok or FAIL; exit 1 on any FAIL.
S9="$(cd "$(dirname "$0")/.." && pwd)/bin/s9"
fails=0
check() { if eval "$2" >/dev/null 2>&1; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails + 1)); fi; }
out() { "$S9" "$@" 2>&1; }
export S9
export S9_ROLES=$(mktemp -d)/roles.json
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

repo() {  # a repo whose code is add.sh and whose test checks it
  cd "$(mktemp -d)" && git init -q -b main
  printf 'add() { echo $(( $1 + $2 )); }\n' > add.sh
  printf '. ./add.sh\n[ "$(add 2 2)" = 4 ] || exit 1\n' > test_add.sh
  printf '#!/bin/sh\ngrep -q add add.sh\n' > check.sh
  printf '{"test": "sh test_add.sh", "protect": ["check.sh"]}\n' > s9.json
  git add -A && git commit -qm init
}

# roles
check "roles: missing roles exit 1" '! "$S9" roles'
"$S9" roles set lead=opus designer=fable designer2=opus attacker=neon,sol checker=sol >/dev/null
check "roles: lead takes one model" '! "$S9" roles set lead=a,b && [ "$("$S9" role lead)" = opus ]'
check "roles: all set exits 0" '"$S9" roles'
check "roles: a review role falls back in order" '[ "$("$S9" role attacker | tr "\n" " ")" = "neon sol " ]'

# one task, start to commit
repo
echo junk > stray
check "start: refuses changes no task owns" '! "$S9" start "x"'
rm stray
"$S9" start "subtract" >/dev/null
printf '. ./add.sh\n[ "$(add 2 2)" = 4 ] || exit 1\n[ "$(sub 5 3)" = 2 ] || exit 1\n' > test_add.sh
check "proof: refused when it passes before the change" '! "$S9" proof "true"'
check "proof: taken when it fails now" '"$S9" proof "sh test_add.sh"'
printf 'add() { echo $(( $1 + $2 )); }\nsub() { echo $(( $1 - $2 )); }\n' > add.sh
check "gate: ok when the proof passes" 'out gate | grep -q "^gate: ok"'
echo "# a note" >> add.sh
check "commit: refused when the tree moved after the gate" '! "$S9" commit'
check "gate: a comment-only hunk needs no proof" 'out gate | grep -q "^gate: ok"'
check "commit: lands with its task id" '"$S9" commit "Add sub" && git log -1 --format=%B | grep -q "^s9: "'
check "ledger: one committed row" 'out digest | grep -q committed'

# refusals: a second open task, a failing test, an empty commit
"$S9" start "one" >/dev/null
check "start: refuses while another task is open" '! "$S9" start "two"'
printf 'add() { echo 0; }\n' > add.sh
check "gate: refused when the test command fails" 'out gate | grep -q "test fails"'
git checkout -q HEAD -- add.sh
"$S9" gate >/dev/null
check "commit: refused with nothing to commit" '! "$S9" commit'
"$S9" drop >/dev/null

# remove-each-branch
"$S9" start "mul" >/dev/null
printf '. ./add.sh\n[ "$(mul 2 3)" = 6 ] || exit 1\n' >> test_add.sh
"$S9" proof "sh test_add.sh" >/dev/null
printf 'mul() { echo $(( $1 * $2 )); }\n' >> add.sh
printf 'unused() { echo nothing; }\n' > extra.sh
check "gate: refuses a hunk the proof passes without" 'out gate | grep -q "extra.sh.*passes without it"'
rm extra.sh
check "gate: ok once the unearned hunk is gone" 'out gate | grep -q "^gate: ok"'
"$S9" commit >/dev/null

# gate edits: adding a check is free, weakening one is not
"$S9" start "checks" >/dev/null
printf 'grep -q sub add.sh\n' >> check.sh
check "gate: an added check line is free" 'out gate | grep -q "^gate: unproven"'
printf '#!/bin/sh\n' > check.sh
check "gate: a protected check losing lines is refused" 'out gate | grep -q "protected check"'
git checkout -q HEAD -- check.sh
printf '{"test": "true", "protect": ["check.sh"]}\n' > s9.json
check "gate: a changed test command is refused" 'out gate | grep -q "test changed"'
printf '{"test": "sh test_add.sh", "protect": ["check.sh", "*.sh"]}\n' > s9.json
check "gate: an added protect glob is free" 'out gate | grep -q "^gate: unproven"'
git checkout -q HEAD -- s9.json
rm test_add.sh
check "gate: a deleted test file is refused" 'out gate | grep -q "test file was deleted"'
git checkout -q HEAD -- test_add.sh

# park, owners, drop
printf '{"test": "sh test_add.sh", "protect": ["check.sh"], "owners": {"add.sh": "math"}}\n' > s9.json
git commit -qam "owners" && "$S9" drop >/dev/null
"$S9" start "owner touch" >/dev/null
printf 'div() { echo $(( $1 / $2 )); }\n' >> add.sh
check "gate: a touched owner path is flagged" 'out gate | grep -q "owner:math"'
check "park: stashes and records" '"$S9" park "needs a decision" && git stash list | grep -q "s9 parked" && [ -z "$(git status --porcelain)" ]'
check "ledger: one parked row" 'out digest | grep -q parked'

# queue: next, crash reconcile, revert
"$S9" queue add "first" "second" >/dev/null
check "queue: next gives the first" 'out queue next | grep -q "^q1"'
"$S9" start --id q1 "first" >/dev/null
echo "x" > notes.txt
"$S9" gate >/dev/null
git add -A && git commit -qm "first" -m "s9: q1"   # a crash right after the commit
check "queue: a committed task is reconciled, next is q2" 'out queue next | grep -q "^q2"'
check "revert: by task id" '"$S9" revert q1 "not wanted" && [ ! -f notes.txt ]'

# spike
"$S9" drop >/dev/null
"$S9" start --spike "try a thing" >/dev/null
check "spike: on its own branch" 'git branch --show-current | grep -q "^s9/spike-"'
echo hack > hack.c
check "spike: commits with no gate" '"$S9" commit && git log -1 --format=%s | grep -q "try a thing"'

# s9-loop: a fake agent lands one item; an agent that does nothing gets its item marked stuck
repo
printf 'set -- $1\nid=$3; shift 3\n"$S9" start --id $id "$*" >/dev/null\necho "$*" >> done.txt\n"$S9" gate >/dev/null && "$S9" commit >/dev/null\n' > /tmp/s9-fake-agent.sh
"$S9" roles set agent="sh /tmp/s9-fake-agent.sh" >/dev/null
"$S9" queue add "one" "two" >/dev/null
S9="$S9" "$(dirname "$S9")/s9-loop" >/dev/null 2>&1
check "loop: lands every item in order" '[ "$(cat done.txt | tr "\n" " ")" = "one two " ] && ! "$S9" queue next'
"$S9" roles set agent="true" >/dev/null
"$S9" queue add "three" >/dev/null
check "loop: an agent that never lands marks its item stuck and ends" '"$(dirname "$S9")/s9-loop" && "$S9" queue list | grep -q "stuck"'

echo; [ $fails = 0 ] && echo "all ok" || { echo "$fails failed"; exit 1; }
