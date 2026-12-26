# Register the weekly Tablen SSOT -> chatbot update as a Windows Scheduled Task.
#   powershell -ExecutionPolicy Bypass -File deploy\windows\ssot-weekly-install.ps1
# Default: every Monday 08:00, as the current user, only while that user is logged on
# (Claude CLI sign-in and git credentials live in the user profile).
# Remove:  Unregister-ScheduledTask NhaDatChatbot-SsotWeekly -Confirm:$false

param(
  [string]$Day = 'Monday',
  [string]$At = '08:00'
)

$ErrorActionPreference = 'Stop'
$TaskName = 'NhaDatChatbot-SsotWeekly'
$Script = (Resolve-Path (Join-Path $PSScriptRoot 'ssot-weekly.ps1')).Path
$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path

$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$Script`"" -WorkingDirectory $Root
$trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek $Day -At $At
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Hours 1)
Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -Description 'Weekly: Claude CLI reads the Ny''ah Phu Dinh SSOT on Tablen and updates the chatbot data (public info only).' -Force | Out-Null
Write-Host "Registered task '$TaskName': every $Day at $At. Log: $Root\logs\ssot-weekly.log"
