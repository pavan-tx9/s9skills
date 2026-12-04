#!/bin/bash
# Links /do and /queue into Claude skills folders, and s9 and s9-loop into ~/.local/bin.
# With no arguments it finds every Claude account on this machine and asks which to use.
# Re-running is safe; nothing is copied, so a git pull updates all of them.
here="$(cd "$(dirname "$0")" && pwd)"

dirs=("$@")
if [ ${#dirs[@]} = 0 ]; then
  found=()
  for d in "${CLAUDE_CONFIG_DIR:-}" "$HOME"/.claude "$HOME"/.claude-*; do
    d="${d%/}"
    [ -d "$d" ] && { [ -d "$d/projects" ] || [ -f "$d/settings.json" ]; } || continue
    [[ " ${found[*]} " == *" $d "* ]] || found+=("$d")
  done
  [ ${#found[@]} = 0 ] && { echo "No Claude account found; run: ./install.sh <skills folder>"; exit 1; }
  echo "Claude accounts on this machine:"
  for i in "${!found[@]}"; do
    note=""; [ "${found[$i]}" = "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" ] && note="  (this shell's account)"
    echo "  $((i + 1))) ${found[$i]}$note"
  done
  if [ -t 0 ]; then
    read -r -p "Install into which? Numbers separated by spaces, or Enter for all: " pick
  else
    pick=""; echo "(not a terminal: installing into all)"
  fi
  for n in ${pick:-$(seq ${#found[@]})}; do
    [ "$n" -ge 1 ] 2>/dev/null && [ "$n" -le ${#found[@]} ] || { echo "skipping '$n'"; continue; }
    dirs+=("${found[$((n - 1))]}/skills")
  done
fi

mkdir -p ~/.local/bin
ln -sf "$here/bin/s9" "$here/bin/s9-loop" ~/.local/bin/
for dir in "${dirs[@]}"; do
  mkdir -p "$dir"
  for s in "$here"/skills/*/; do ln -sfn "${s%/}" "$dir/$(basename "$s")"; done
  echo "linked $(ls "$here/skills" | tr '\n' ' ')into $dir"
done
command -v s9 >/dev/null || echo 'add ~/.local/bin to PATH: echo '\''export PATH="$HOME/.local/bin:$PATH"'\'' >> ~/.zshrc'
