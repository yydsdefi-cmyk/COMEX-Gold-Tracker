<#
One-time setup for the COMEX-Gold-Tracker PC uploader.

1. Saves your fine-grained GitHub token, encrypted with Windows DPAPI
   (only this Windows user on this PC can read it). The token is typed into
   a hidden prompt and never written in plain text.
2. Creates a Windows Task Scheduler task "COMEX Gold CME upload" that runs
   cme_inbox_upload.ps1 daily at the times below (this PC's local time).
   If the PC is asleep or off at a scheduled time, the task runs as soon as
   it is available again.
3. Runs the uploader once so you can see whether everything works.

Run again at any time to replace the token or change the times, e.g.
  powershell -ExecutionPolicy Bypass -File .\setup_cme_inbox_task.ps1 -Times 06:40,07:50,12:10
#>
[CmdletBinding()]
param(
    [string[]]$Times = @('06:40', '07:50', '12:10'),
    [string]$TaskName = 'COMEX Gold CME upload'
)

$ErrorActionPreference = 'Stop'
$StateDir = Join-Path $env:LOCALAPPDATA 'COMEX-Gold-Tracker'
New-Item -ItemType Directory -Force -Path $StateDir | Out-Null

$uploader = Join-Path $PSScriptRoot 'cme_inbox_upload.ps1'
if (-not (Test-Path $uploader)) {
    throw 'cme_inbox_upload.ps1 must be in the same folder as this setup script.'
}

Write-Host ''
Write-Host 'Paste your fine-grained GitHub token (repository: COMEX-Gold-Tracker only,'
Write-Host 'permission: Contents = Read and write), then press Enter.'
Write-Host 'Nothing will appear on screen while you paste; that is normal.'
$secure = Read-Host -AsSecureString 'GitHub token'
if ($secure.Length -lt 20) { throw 'The token looks too short; nothing was saved.' }
$secure | ConvertFrom-SecureString | Set-Content -Path (Join-Path $StateDir 'github-token.dpapi')
Write-Host 'Token saved (encrypted for this Windows user).'

$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}"' -f $uploader)
$triggers = @($Times | ForEach-Object { New-ScheduledTaskTrigger -Daily -At $_ })
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -RunOnlyIfNetworkAvailable `
    -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 10)
Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $triggers -Settings $settings `
    -Description 'Downloads the official CME Gold Stocks report and uploads it to COMEX-Gold-Tracker data/inbox.' `
    -Force | Out-Null
Write-Host ("Scheduled task '{0}' created: daily at {1} (this PC's time)." -f $TaskName, ($Times -join ', '))

Write-Host ''
Write-Host 'Running the uploader once now as a test...'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $uploader
if ($LASTEXITCODE -eq 0) {
    Write-Host 'Test OK. Check the Actions page on GitHub in about 2 minutes.'
} else {
    Write-Host ('Test FAILED. See the log: {0}' -f (Join-Path $StateDir 'upload.log'))
}
Write-Host ''
Read-Host 'Press Enter to close this window' | Out-Null
