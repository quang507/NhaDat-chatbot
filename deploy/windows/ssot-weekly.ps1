# Weekly job: read the Ny'ah Phu Dinh SSOT table on Tablen with Claude CLI, refresh the
# public-info data file, commit + push to main, then rebuild the RAG index.
#
# Run by hand:   powershell -ExecutionPolicy Bypass -File deploy\windows\ssot-weekly.ps1
# Register:      powershell -ExecutionPolicy Bypass -File deploy\windows\ssot-weekly-install.ps1
#
# Needs on this machine: `claude` CLI signed in, with the Tablen MCP server connected
# (check: claude mcp list), git able to push to origin, and for the reindex step a
# GEMINI_API_KEY (in .env.local or the environment).
# Messages are ASCII on purpose: Windows PowerShell 5.1 misreads UTF-8 without BOM.

param([switch]$NoPush)

$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$LogDir = Join-Path $Root 'logs'
New-Item -ItemType Directory -Force $LogDir | Out-Null
$Log = Join-Path $LogDir 'ssot-weekly.log'
function Say($m) { $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m; Write-Host $line; Add-Content -Path $Log -Value $line -Encoding UTF8 }
function Git { & git @args; if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed (exit $LASTEXITCODE)" } }

Push-Location $Root
try {
  Say '==> start'
  if (& git status --porcelain) { throw 'Working tree is not clean. Commit or discard local changes first.' }
  Git checkout main
  Git pull --ff-only origin main

  # Claude may only read Tablen and write files; no shell, no git, no network tools.
  $tools = 'Read,Write,Edit,Glob,Grep,mcp__tablen__list_tables,mcp__tablen__find_table,mcp__tablen__find_thread,mcp__tablen__find_threads,mcp__tablen__get_thread,mcp__tablen__list_thread_files,mcp__tablen__read_file,mcp__tablen__search_messages'
  Say '==> claude: read Tablen SSOT, write the public data file'
  $out = & claude -p 'Read the file deploy/windows/ssot-weekly-prompt.md and carry out exactly the task it describes.' --allowedTools $tools --permission-mode acceptEdits 2>&1
  $out | ForEach-Object { Add-Content -Path $Log -Value "    $_" -Encoding UTF8 }
  if ($LASTEXITCODE -ne 0) { throw "claude exited with $LASTEXITCODE" }

  # Guard: the only thing allowed to change is a "Tablen SSOT - *.md" file under data/.
  # core.quotepath=false so non-ASCII paths are printed as-is, not octal-escaped.
  $changed = @(& git -c core.quotepath=false status --porcelain --untracked-files=all | ForEach-Object { $_.Substring(3).Trim('"') })
  if ($changed.Count -eq 0) { Say '==> no change in public content. Done.'; return }
  $bad = @($changed | Where-Object { $_ -notmatch '^data/.*Tablen SSOT - [^/]*\.md$' })
  if ($bad.Count -gt 0) {
    & git checkout -- .
    throw "Unexpected files changed, tracked edits reverted, nothing committed: $($bad -join '; ')"
  }

  Git add -- data
  Git commit -m 'data: weekly update of Ny''ah Phu Dinh public info from Tablen SSOT'
  if ($NoPush) { Say '==> committed locally (-NoPush).'; return }
  Git push origin main
  Say '==> pushed to main'

  $hasKey = $env:GEMINI_API_KEY -or ((Test-Path '.env.local') -and (Select-String -Path '.env.local' -Pattern '^GEMINI_API_KEY\s*=' -Quiet)) -or (Test-Path 'api_key.txt')
  if ($hasKey) {
    Say '==> reindex (node sync_and_reindex.js --no-mirror)'
    & node sync_and_reindex.js --no-mirror 2>&1 | ForEach-Object { Add-Content -Path $Log -Value "    $_" -Encoding UTF8 }
    if ($LASTEXITCODE -ne 0) { throw "reindex failed (exit $LASTEXITCODE)" }
    Say '==> reindex done'
  } else {
    Say 'WARNING: no GEMINI_API_KEY here, index NOT rebuilt. The bot will not use the new text until sync_and_reindex.js runs on a machine that has the key.'
  }
}
catch { Say "ERROR: $($_.Exception.Message)"; exit 1 }
finally { Pop-Location }
