# claude-p Usage Reference

## What claude-p does

`claude-p` is a Go wrapper that approximates `claude -p` by starting interactive `claude` inside a PTY. It registers Claude Code `SessionStart` and `Stop` hooks, types the prompt into the UI after startup, then reads the transcript to print the final assistant message.

## Common commands

Install from source:

```powershell
go install ./cmd/claude-p
```

Install from GitHub:

```powershell
go install github.com/jmadore-payfacto/claude-p-go/cmd/claude-p@latest
```

Run:

```powershell
claude-p --timeout 120 "hi"
```

Run with debug logs:

```powershell
claude-p --debug --timeout 20 "hi"
```

Run with a thinking/effort level:

```powershell
claude-p --effort high --timeout 180 "write a careful implementation plan"
```

Run with JSON output:

```powershell
claude-p --output-format json "summarize this commit"
```

Run with a prompt file:

```powershell
claude-p --input-file prompt.txt
```

## Windows requirements

`claude-p` on native Windows needs Git Bash because hook relay scripts are POSIX shell scripts.

Required PATH entries:

```text
C:\Program Files\Git\bin
C:\Program Files\Git\usr\bin
```

Verify:

```powershell
where.exe sh
where.exe claude
where.exe claude-p
```

If a shell was already open before PATH changed:

```powershell
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
```

## Windows hook failure signature

If `claude-p --debug --timeout 20 "hi"` prints PTY reads but never prints `hook: SessionStart`, Claude Code did not execute the hook. For Claude Code 2.1.156 on Windows, executing `hook.sh` directly can fail with:

```text
EFTYPE: inappropriate file type or format, uv_spawn
```

The generated hook settings must call:

```text
command: sh
args: [C:/path/to/hook.sh, SessionStart]
```

not:

```text
command: C:/path/to/hook.sh
args: [SessionStart]
```

## WSL guidance

WSL is Linux from Go's point of view. A Windows `claude.exe` install is not enough for a Linux `claude-p` binary inside WSL. Either:

- install and authenticate Claude Code inside WSL, then build/run Linux `claude-p`; or
- run native Windows `claude-p.exe` from Windows PowerShell.

Avoid mixing Windows `claude.exe` with Linux PTY assumptions unless you are deliberately testing interop.

## Exit codes

- `0`: success
- `1`: assistant returned an error or transcript missing
- `2`: wrapper internal error
- `124`: timeout or max turns exceeded
- `130`: interrupted
