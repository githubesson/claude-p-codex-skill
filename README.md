# claude-p Codex Skill

A Codex skill for explaining, troubleshooting, and using [`claude-p`](https://github.com/jmadore-payfacto/claude-p-go), a Go wrapper that drives Claude Code interactive mode through a PTY and captures the final response like `claude -p`.

## Requirements

- Codex with skills support
- Node.js/npm for `npx skills`
- `claude-p` installed and available on `PATH`
- Claude Code installed, authenticated, and available as `claude`
- On Windows: Git Bash `sh.exe` available on `PATH`

## Install

After this repo is pushed to GitHub:

```bash
npx skills add githubesson/claude-p-codex-skill -g -a codex -y
```

List available skills before installing:

```bash
npx skills add githubesson/claude-p-codex-skill --list
```

Install from a local checkout:

```bash
npx skills add ./claude-p-codex-skill -g -a codex -y
```

## Use

Invoke the skill in Codex with:

```text
$claude-p run "respond with exactly ok"
```

The skill includes a PowerShell helper for safer local invocation:

```powershell
powershell -ExecutionPolicy Bypass -File ~/.codex/skills/claude-p/scripts/run-claude-p.ps1 -Prompt "hi" -Effort high -TimeoutSeconds 120
```

It can also help debug common `claude-p` issues, especially Windows hook hangs caused by missing Git Bash or hook scripts not being launched through `sh`.
