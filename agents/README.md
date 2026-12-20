# Agents

What runs on the main machine (nobara), and how to get the same on a new one.
`../install.sh` does the local part; the steps below fetch third-party code, so they are manual.

## Rules

- `AGENTS.md`: the shared rules. Public, so nothing machine-specific in it.
- `~/.claude/CLAUDE.md` (untracked): first line `@<checkout>/agents/AGENTS.md`, then
  this machine's own sections (orchestrator session, host names, linger).
  Template: `CLAUDE.local.example.md`.
- Codex gets `~/.codex/AGENTS.md` linked to the shared file (no local section).

## Claude Code settings and hooks

`claude/settings.json` is merged into `~/.claude/settings.json`; keys already set on the
machine win. Hooks:

- `hooks/redact`: PostToolUse on Bash/Grep, masks tokens, keys and passwords in tool
  output before the model reads it, caps Bash output at 15000 chars.
  Self-check: `~/.claude/hooks/redact/test.sh`.
- `hooks/sonar-secrets`: secret scan on Read and on prompt submit through the SonarQube
  CLI. Does nothing if `sonar` is not installed.

## Plugins

The settings enable these; Claude Code may offer to install them on start. If not,
inside Claude Code:

```text
/plugin marketplace add DietrichGebert/ponytail
/plugin install ponytail@ponytail
/plugin marketplace add JuliusBrussee/caveman
/plugin install caveman@caveman
/plugin install context7@claude-plugins-official
```

Versions on nobara (2026-12-21): ponytail 4.8.4, caveman 3.1.0,
context7 from claude-plugins-official c9308d8. `playwright@claude-plugins-official` is installed but off.

## Skills

Not vendored here: third-party, no license in the copies. Read each before installing.

| Skill | Install | State on nobara |
|---|---|---|
| graphify | `uv tool install graphifyy==0.9.61` then `graphify install --platform claude` | on |
| modern-web-guidance | `npx modern-web-guidance@latest install` (interactive, auto-updates) | on |
| review-loop | `npx skills add 2dmurali/review-loop-skill` | on |
| to-questionnaire | `npx skills add https://github.com/mattpocock/skills --skill to-questionnaire` | on |
| domain-modeling | `npx skills add https://github.com/mattpocock/skills --skill domain-modeling` | off (skillOverrides) |
| emil-design-eng | `npx skills add https://github.com/emilkowalski/skills --skill emil-design-eng` | off (skillOverrides) |

caveman-commit and caveman-help come with the caveman plugin; no separate install needed.

## MCP servers (user scope)

```sh
claude mcp add -s user markitdown -- uvx markitdown-mcp   # documents to Markdown
claude mcp add -s user sonarqube -- sonar run mcp          # needs the sonar CLI, then `sonar auth`
```

The Context7 MCP comes with its plugin. A Context7 API key is optional; keep it out of this repo.

## Commit signing

`bin/` has the helpers `AGENTS.md` refers to. Git config they expect:

```sh
git config --global gpg.format ssh
git config --global commit.gpgsign true
git config --global user.signingkey ~/.ssh/github-signing.pub
git config --global gpg.ssh.program ~/.local/bin/git-ssh-sign
```

The key never goes through this repo: make a new one per machine
(`ssh-keygen -t ed25519 -f ~/.ssh/github-signing -C "antonzlo signing"`) and add the `.pub`
on GitHub as a signing key. `git-ssh-sign` looks for the comment `antonzlo signing`.
`sign-askpass` uses `kdialog` (KDE).

## Other notes

- `shared-instructions.md`, `toolkit.md`: earlier notes (Docker/CI build rules, tool choices).
  Not loaded by any agent; merge what you want into `AGENTS.md`.
- `claude-notifications.json`: notify-send hook template, not in use. Claude Code's own
  `inputNeededNotifEnabled` / `agentPushNotifEnabled` are on in the settings instead.
- RTK is not installed on nobara. The orchestrator VM uses it as a PreToolUse hook
  (`rtk init -g`, release binary checked against `checksums.txt`).
