# ditto-winv installer — Windows 11, user scope, no admin beyond winget defaults.
# Win+V opens Ditto instead of the Windows clipboard panel.
# Run from a clone, or:  irm https://raw.githubusercontent.com/sovit79/ditto-winv/main/install.ps1 | iex
$ErrorActionPreference = 'Stop'
$repoRaw = 'https://raw.githubusercontent.com/sovit79/ditto-winv/main'
$root = Join-Path $env:APPDATA 'ditto-winv'

function Have([string]$id) { (winget list -e --id $id 2>$null | Select-String -SimpleMatch $id) -ne $null }

# 1. Ditto
$ditto = 'C:\Program Files\Ditto\Ditto.exe'
if (-not (Test-Path $ditto)) {
    Write-Host '[1/4] Ditto 설치' -ForegroundColor Cyan
    winget install -e --id Ditto.Ditto --accept-source-agreements --accept-package-agreements | Out-Null
    if (-not (Test-Path $ditto)) { throw "Ditto.exe not found after install (custom path? edit scripts\winv-ditto.ahk Run line)" }
} else { Write-Host '[1/4] Ditto 이미 설치됨' -ForegroundColor Green }

# 2. AutoHotkey v2
$ahkExe = @(
    (Join-Path $env:LOCALAPPDATA 'Programs\AutoHotkey\v2\AutoHotkey64.exe'),
    'C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe'
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $ahkExe) {
    Write-Host '[2/4] AutoHotkey v2 설치' -ForegroundColor Cyan
    winget install -e --id AutoHotkey.AutoHotkey --accept-source-agreements --accept-package-agreements | Out-Null
    $ahkExe = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\AutoHotkey\v2\AutoHotkey64.exe'),
        'C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe'
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $ahkExe) { throw 'AutoHotkey64.exe not found after install' }
} else { Write-Host '[2/4] AutoHotkey 이미 설치됨' -ForegroundColor Green }

# 3. script + autostart
Write-Host '[3/4] 훅 스크립트 배치 + 자동시작 등록' -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $root | Out-Null
$src = if (Test-Path (Join-Path $PSScriptRoot 'scripts\winv-ditto.ahk')) {
    Join-Path $PSScriptRoot 'scripts\winv-ditto.ahk'
} else {
    $tmp = Join-Path $env:TEMP 'winv-ditto.ahk'
    Invoke-WebRequest -Uri "$repoRaw/scripts/winv-ditto.ahk" -OutFile $tmp -UseBasicParsing
    $tmp
}
Copy-Item $src (Join-Path $root 'winv-ditto.ahk') -Force
$script = Join-Path $root 'winv-ditto.ahk'
New-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' `
    -Name 'ditto-winv' -Value ('"{0}" "{1}"' -f $ahkExe, $script) -PropertyType String -Force | Out-Null

# 4. start both now
Write-Host '[4/4] 실행 + 왕복 검증' -ForegroundColor Cyan
Start-Process $ditto -ErrorAction SilentlyContinue
Start-Process $ahkExe -ArgumentList "`"$script`""
Start-Sleep -Seconds 3
$verify = if (Test-Path (Join-Path $PSScriptRoot 'scripts\verify.ps1')) {
    Join-Path $PSScriptRoot 'scripts\verify.ps1'
} else {
    $tmp = Join-Path $env:TEMP 'winv-verify.ps1'
    Invoke-WebRequest -Uri "$repoRaw/scripts/verify.ps1" -OutFile $tmp -UseBasicParsing
    $tmp
}
& $verify
