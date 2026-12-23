#!/usr/bin/env bash
# Link repo contents into ~/.claude. Existing agents and skills are moved to ~/.claude/config-backups.
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"
dest="$HOME/.claude"
mkdir -p "$dest/skills"
# Outside skills/ and agents/, where Claude Code would load the backups as duplicates.
backup="$dest/config-backups/$(date +%Y%m%d-%H%M%S)-$$"

link() { # link <src> <dst>
  local old
  for old in "$2" "$2.bak"; do # .bak: left by earlier versions of this script
    if [ -e "$old" ] && [ ! -L "$old" ]; then mkdir -p "$backup"; mv "$old" "$backup/"; echo "backed up $old to $backup"; fi
  done
  ln -sfn "$1" "$2"
  echo "linked $2"
}

# CLAUDE.md via import: Git Bash on Windows turns `ln -s` into a copy, which would stop syncing.
# Home-relative (@~/...) so the path resolves on Windows too; assumes the repo lives under $HOME.
import="@~/${repo#"$HOME"/}/CLAUDE.md"
if [ -e "$dest/CLAUDE.md" ] && ! grep -qxF "$import" "$dest/CLAUDE.md"; then mv "$dest/CLAUDE.md" "$dest/CLAUDE.md.bak"; fi
echo "$import" > "$dest/CLAUDE.md"
echo "imported $dest/CLAUDE.md"

link "$repo/agents" "$dest/agents"
for s in "$repo"/skills/*; do link "$s" "$dest/skills/$(basename "$s")"; done

# graphify needs a PowerShell SKILL.md on Windows; its other files are the same on every platform.
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if [ -L "$dest/skills/graphify" ]; then
      echo "error: $dest/skills/graphify is a symlink, so the Windows version would overwrite the repo copy" >&2
      exit 1
    fi
    cp "$repo/windows/graphify/SKILL.md" "$dest/skills/graphify/SKILL.md"
    echo "installed Windows graphify skill"
    ;;
esac

# Plugins (safe to re-run: already-added/installed is a no-op).
claude plugin marketplace add DietrichGebert/ponytail
claude plugin install ponytail@ponytail
claude plugin install task-observer-learn-your-preferences@anthropic-plugin-directory
