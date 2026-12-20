#!/bin/sh
# Wire this checkout into $HOME. Safe to re-run.
# Existing real files are moved to <name>.bak; settings.json is merged, not replaced.
# Fetches nothing from the network: plugins, skills and MCP servers are manual (agents/README.md).
set -e
cd "$(dirname "$0")"
D=$PWD

link() { # link <repo path> <target>
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ]; then mv "$2" "$2.bak"; fi
  ln -sfn "$D/$1" "$2"
}

link .zshrc ~/.zshrc
for f in bin/*; do link "$f" ~/.local/bin/"${f#bin/}"; done

# Claude Code
link agents/claude/hooks/redact ~/.claude/hooks/redact
link agents/claude/hooks/sonar-secrets ~/.claude/hooks/sonar-secrets

s=~/.claude/settings.json
if [ -e "$s" ]; then
  [ -e "$s.orig" ] || cp "$s" "$s.orig"
  # keys already set on this machine win; arrays (hooks) are replaced, not merged: check them
  jq -s '.[0] * .[1]' agents/claude/settings.json "$s" > "$s.new" && mv "$s.new" "$s"
else
  cp agents/claude/settings.json "$s"
fi

c=~/.claude/CLAUDE.md
if [ ! -e "$c" ]; then
  printf '@%s/agents/AGENTS.md\n' "$D" > "$c"
elif ! grep -q 'agents/AGENTS.md' "$c"; then
  echo "note: add '@$D/agents/AGENTS.md' as the first line of $c (see agents/CLAUDE.local.example.md)"
fi

# Codex reads the same shared rules
link agents/AGENTS.md ~/.codex/AGENTS.md
