param(
  [Parameter(Position = 0)]
  [string]$Prompt,

  [ValidateSet('text', 'json', 'stream-json')]
  [string]$OutputFormat = 'text',

  [int]$TimeoutSeconds = 120,

  [string]$Model,

  [ValidateSet('low', 'medium', 'high', 'xhigh', 'max')]
  [string]$Effort,

  [string]$Cwd,

  [string]$InputFile,

  [switch]$SkipPermissions,

  [switch]$VerboseOutput,

  [switch]$DebugOutput
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$gitPaths = @('C:\Program Files\Git\bin', 'C:\Program Files\Git\usr\bin') | Where-Object { Test-Path -LiteralPath $_ }
$env:Path = (@($machinePath, $userPath) + $gitPaths + @($env:Path)) -join ';'

if (-not (Get-Command claude-p -ErrorAction SilentlyContinue)) {
  throw 'claude-p was not found on PATH.'
}
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
  throw 'claude was not found on PATH.'
}
$isWindowsHost = [System.IO.Path]::DirectorySeparatorChar -eq '\'
if ($isWindowsHost -and -not (Get-Command sh -ErrorAction SilentlyContinue)) {
  throw 'sh.exe was not found on PATH. Install Git Bash or add Git\bin and Git\usr\bin to PATH.'
}
if (-not $Prompt -and -not $InputFile -and [Console]::IsInputRedirected -eq $false) {
  throw 'Provide -Prompt, -InputFile, or redirected stdin.'
}

$argsList = @('--timeout', [string]$TimeoutSeconds)

if ($OutputFormat -ne 'text') {
  $argsList += @('--output-format', $OutputFormat)
}
if ($OutputFormat -eq 'stream-json' -and -not $VerboseOutput) {
  $argsList += '--verbose'
}
if ($VerboseOutput) {
  $argsList += '--verbose'
}
if ($DebugOutput) {
  $argsList += '--debug'
}
if ($Model) {
  $argsList += @('--model', $Model)
}
if ($Effort) {
  $argsList += @('--effort', $Effort)
}
if ($InputFile) {
  $argsList += @('--input-file', $InputFile)
}
if ($SkipPermissions) {
  $argsList += '--dangerously-skip-permissions'
}
if ($Prompt) {
  $argsList += $Prompt
}

if ($Cwd) {
  Push-Location -LiteralPath $Cwd
}
try {
  & claude-p @argsList
  exit $LASTEXITCODE
} finally {
  if ($Cwd) {
    Pop-Location
  }
}
