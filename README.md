# dotfiles

zsh config, the shared rules for coding agents (Claude Code, Codex), their hooks,
and the commit-signing helpers. No framework.

```sh
sudo dnf install zsh zsh-autosuggestions zsh-syntax-highlighting fzf zoxide jq
git clone https://github.com/Antonzlo/dotfiles.git ~/dotfiles && ~/dotfiles/install.sh
chsh -s /usr/bin/zsh
```

`install.sh` only links and merges local files; it downloads nothing. Re-run it after a pull.
Then follow [agents/README.md](agents/README.md) for plugins, skills and MCP servers.

| Path | Goes to |
|---|---|
| `.zshrc` | `~/.zshrc` (machine-specific stuff in `~/.zshrc.local`) |
| `bin/*` | `~/.local/bin/` (`sign-unlock`, `git-ssh-sign`, `sign-askpass`) |
| `agents/AGENTS.md` | imported by `~/.claude/CLAUDE.md`, linked as `~/.codex/AGENTS.md` |
| `agents/claude/settings.json` | merged into `~/.claude/settings.json` |
| `agents/claude/hooks/*` | `~/.claude/hooks/` |
