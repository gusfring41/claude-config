#!/usr/bin/env bash
# Link repo contents into ~/.claude. Existing real files are moved to *.bak.
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"
dest="$HOME/.claude"
mkdir -p "$dest/skills"

link() { # link <src> <dst>
  if [ -e "$2" ] && [ ! -L "$2" ]; then mv "$2" "$2.bak"; fi
  ln -sfn "$1" "$2"
  echo "linked $2"
}

link "$repo/CLAUDE.md" "$dest/CLAUDE.md"
link "$repo/agents" "$dest/agents"
for s in "$repo"/skills/*; do link "$s" "$dest/skills/$(basename "$s")"; done
