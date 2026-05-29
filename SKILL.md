---
name: claude-p
description: Explain, troubleshoot, or run the claude-p CLI wrapper for Claude Code. Use when the user asks about claude-p usage, wants Codex to call claude-p for a prompt, compare claude-p with claude -p, validate hooks/PTY behavior, debug Windows or WSL claude-p issues, or automate claude-p from scripts.
---

# Claude P

## Purpose

Use `claude-p` as a local command-line bridge to run a prompt through the interactive Claude Code CLI and capture the final response. It behaves like `claude -p`, but drives the interactive UI through a PTY and reads the final answer from Claude Code hooks.

Prefer this skill when the user explicitly asks to use `claude-p`, wants help with the wrapper itself, or wants an independent Claude Code run from inside Codex.

## Quick Use

On Windows, refresh PATH before running commands from long-lived shells:

```powershell
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
```

Run a prompt:

```powershell
claude-p --timeout 120 "respond with exactly ok"
```

Use the bundled helper for safer invocation from Codex:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\piotr\.codex\skills\claude-p\scripts\run-claude-p.ps1 -Prompt "summarize this repo" -TimeoutSeconds 120
```

Set Claude Code effort/thinking level through the helper:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\piotr\.codex\skills\claude-p\scripts\run-claude-p.ps1 -Prompt "think carefully" -Effort high -TimeoutSeconds 180
```

Use `--debug` when diagnosing hangs; a missing `SessionStart` hook means hook execution is broken.

## Workflow

1. Verify dependencies when diagnosing setup:
   - `where.exe claude-p`
   - `where.exe claude`
   - `where.exe sh` on Windows
   - `claude --version`
2. Run short prompts first with `--timeout` to avoid indefinite waits.
3. If Windows hooks hang, check that `sh.exe` is on PATH and that hook settings invoke `sh hook.sh <event>` rather than trying to execute `hook.sh` directly.
4. For real tasks, pass enough context in the prompt. `claude-p` runs a separate Claude Code process; it does not automatically inherit Codex's conversation context.
5. Use `-Effort low|medium|high|xhigh|max` with the helper, or pass `--effort <level>` directly to `claude-p`.
6. Report that `claude-p` consumes the user's Claude Code account/session and can spend model usage.

## Output Modes

Text output:

```powershell
claude-p "hi"
```

JSON output:

```powershell
claude-p --output-format json "summarize this diff"
```

Stream JSON replay:

```powershell
claude-p --output-format stream-json --verbose "explain this file"
```

The wrapper is not true token streaming; it waits for Claude Code to finish, then emits the transcript-derived result.

## Windows Notes

Native Windows requires:

- `claude.exe` on PATH.
- `claude-p.exe` on PATH.
- Git Bash `sh.exe` on PATH, usually from:
  - `C:\Program Files\Git\bin`
  - `C:\Program Files\Git\usr\bin`

If `sh` is missing in a current terminal, refresh PATH or open a new shell. If hooks still fail, run:

```powershell
claude-p --debug --timeout 20 "hi"
```

Look for `hook: SessionStart` and `hook: Stop`. If they never appear, inspect Claude Code hook errors with `claude --debug hooks --debug-file <path>`.

## References

Read `references/usage.md` for command examples, common failure modes, and WSL guidance when the task is about documentation or troubleshooting.
