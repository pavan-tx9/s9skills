#!/bin/bash
# Links the skills into each Claude skills folder given (default ~/.claude/skills) and the
# runner into ~/.local/bin. Re-running is safe; nothing is copied, so a pull updates all.
here="$(cd "$(dirname "$0")" && pwd)"
mkdir -p ~/.local/bin
ln -sf "$here/bin/s9" "$here/bin/s9-loop" ~/.local/bin/
for dir in "${@:-$HOME/.claude/skills}"; do
  mkdir -p "$dir"
  for s in "$here"/skills/*/; do ln -sfn "${s%/}" "$dir/$(basename "$s")"; done
  echo "linked $(ls "$here/skills" | tr '\n' ' ')into $dir"
done
command -v s9 >/dev/null || echo "add ~/.local/bin to PATH"
