<#
COMEX-Gold-Tracker PC uploader.

CME has refused GitHub's cloud network (HTTP 403) since late November 2026.
This script runs on the owner's Windows PC, downloads the official CME Gold
Stocks report over the PC's normal internet connection, and uploads it to
data/inbox/ in the GitHub repository. The repository workflow then imports,
reconciles, archives and publishes it (method official_browser_download).

- Ordinary HTTPS download only. If CME refuses (403/429 or any error) the
  script logs the failure and stops: no access-control bypass (OPERATING_POLICY).
- Uploads only when the report bytes differ from the last upload.
- The GitHub token is saved by setup_cme_inbox_task.ps1, encrypted with Windows
  DPAPI so only this Windows user on this PC can read it.
- Log: %LOCALAPPDATA%\COMEX-Gold-Tracker\upload.log
#>
[CmdletBinding()]
param(
    [string]$Owner = 'yydsdefi-cmyk',
    [string]$Repo = 'COMEX-Gold-Tracker',
    [string]$StateDir = (Join-Path $env:LOCALAPPDATA 'COMEX-Gold-Tracker')
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$SourceUrl = 'https://www.cmegroup.com/delivery_reports/Gold_Stocks.xls'
$MaxBytes = 10MB
New-Item -ItemType Directory -Force -Path $StateDir | Out-Null
$LogFile = Join-Path $StateDir 'upload.log'
$TokenFile = Join-Path $StateDir 'github-token.dpapi'
$LastFile = Join-Path $StateDir 'last-uploaded-sha256.txt'
$TempFile = Join-Path $StateDir 'Gold_Stocks.download'

function Write-Log([string]$Message) {
    $line = '{0} {1}' -f (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'), $Message
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
    Write-Output $line
}

function Get-HttpStatus($ErrorRecord) {
    try { return [int]$ErrorRecord.Exception.Response.StatusCode } catch { return $null }
}

if (-not (Test-Path $TokenFile)) {
    Write-Log 'FAILED: no saved GitHub token. Run setup_cme_inbox_task.ps1 first.'
    exit 1
}

# 1. Download the official report.
try {
    $response = Invoke-WebRequest -Uri $SourceUrl -OutFile $TempFile -PassThru -UseBasicParsing -TimeoutSec 60
} catch {
    $status = Get-HttpStatus $_
    if ($status) {
        Write-Log "FAILED: CME HTTP $status; stop, no access-control bypass."
    } else {
        Write-Log "FAILED: CME download error: $($_.Exception.Message)"
    }
    exit 1
}

$bytes = [IO.File]::ReadAllBytes($TempFile)
if ($bytes.Length -eq 0 -or $bytes.Length -gt $MaxBytes) {
    Write-Log "FAILED: unexpected report size $($bytes.Length) bytes."
    exit 1
}
# Legacy .xls files are OLE compound documents: D0 CF 11 E0.
if ($bytes[0] -ne 0xD0 -or $bytes[1] -ne 0xCF -or $bytes[2] -ne 0x11 -or $bytes[3] -ne 0xE0) {
    Write-Log 'FAILED: downloaded file is not an Excel .xls report (CME may have returned a web page).'
    exit 1
}

$sha = (Get-FileHash -Path $TempFile -Algorithm SHA256).Hash.ToLowerInvariant()
$lastModified = ($response.Headers['Last-Modified'] | Select-Object -First 1)
if ((Test-Path $LastFile) -and ((Get-Content -Path $LastFile -Raw).Trim() -eq $sha)) {
    Write-Log "Unchanged CME report (sha256 $sha, Last-Modified $lastModified); nothing to upload."
    Remove-Item -Path $TempFile -Force
    exit 0
}

# 2. Upload to data/inbox/ through the GitHub contents API.
$secure = Get-Content -Path $TokenFile | ConvertTo-SecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
    $token = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

$name = 'Gold_Stocks_{0}.xls' -f $sha.Substring(0, 12)
$body = @{
    message = "Add official CME Gold_Stocks.xls from scheduled PC download (sha256 $sha, CME Last-Modified $lastModified)"
    content = [Convert]::ToBase64String($bytes)
    branch  = 'main'
} | ConvertTo-Json
$headers = @{
    Authorization          = "Bearer $token"
    Accept                 = 'application/vnd.github+json'
    'X-GitHub-Api-Version' = '2022-11-28'
    'User-Agent'           = 'COMEX-Gold-Tracker-PC-uploader'
}
$uri = "https://api.github.com/repos/$Owner/$Repo/contents/data/inbox/$name"

try {
    Invoke-RestMethod -Method Put -Uri $uri -Headers $headers -Body $body -ContentType 'application/json' -TimeoutSec 60 | Out-Null
} catch {
    $status = Get-HttpStatus $_
    if ($status -eq 401 -or $status -eq 403) {
        Write-Log "FAILED: GitHub refused the upload (HTTP $status). The token may be expired or lack Contents read/write on $Repo; run setup again with a new token."
    } elseif ($status -eq 422) {
        Write-Log "FAILED: GitHub HTTP 422; data/inbox/$name already exists (an earlier import may have failed). Check the repository Actions page."
    } else {
        Write-Log "FAILED: GitHub upload error: $($_.Exception.Message)"
    }
    exit 1
} finally {
    $token = $null
}

Set-Content -Path $LastFile -Value $sha -Encoding ASCII
Remove-Item -Path $TempFile -Force
Write-Log "Uploaded data/inbox/$name ($($bytes.Length) bytes, sha256 $sha, CME Last-Modified $lastModified)."
exit 0
