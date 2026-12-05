@echo off
REM ============================================================
REM  Pi coding agent launcher for profile: xuanqiong
REM  Workdir: D:\Program Files\obsidian\db\obsidian\xuanqiong
REM  Reads ANTHROPIC_API_KEY / ANTHROPIC_BASE_URL from HKCU\Environment
REM  so the current shell (where setx hasn't refreshed) still works.
REM ============================================================
chcp 65001 >nul

REM --- refresh user env from registry via PowerShell (handles stale shell after setx) ---
for /f "usebackq tokens=*" %%V in (`powershell -NoProfile -Command "(Get-ItemProperty -Path 'HKCU:\Environment' -Name ANTHROPIC_API_KEY -ErrorAction SilentlyContinue).ANTHROPIC_API_KEY"`) do set "ANTHROPIC_API_KEY=%%V"
for /f "usebackq tokens=*" %%V in (`powershell -NoProfile -Command "(Get-ItemProperty -Path 'HKCU:\Environment' -Name ANTHROPIC_BASE_URL -ErrorAction SilentlyContinue).ANTHROPIC_BASE_URL"`) do set "ANTHROPIC_BASE_URL=%%V"

if "%ANTHROPIC_API_KEY%"=="" (
  echo [pi.cmd] ANTHROPIC_API_KEY missing from HKCU\Environment.
  echo          Run:  setx ANTHROPIC_API_KEY "your-key"
  exit /b 1
)

set "KEY_PREFIX=%ANTHROPIC_API_KEY:~0,7%"
cd /d "D:\Program Files\obsidian\db\obsidian\xuanqiong"
echo [pi.cmd] profile=xuanqiong  key=%KEY_PREFIX%...  base=%ANTHROPIC_BASE_URL%
pi %*
