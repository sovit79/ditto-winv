# ditto-winv uninstaller — removes the Win+V hook and its autostart entry.
# Ditto itself is left installed (Ctrl+` still works). Remove Ditto separately
# via winget uninstall Ditto.Ditto if you want it gone too.
$ErrorActionPreference = 'Continue'
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'ditto-winv' -ErrorAction SilentlyContinue
Stop-Process -Name AutoHotkey64 -ErrorAction SilentlyContinue
Remove-Item (Join-Path $env:APPDATA 'ditto-winv') -Recurse -Force -ErrorAction SilentlyContinue
Write-Host 'winv-ditto 제거됨. Win+V는 이제 윈도우 기본 클립보드 패널로 돌아간다.'
Write-Host 'Ditto도 지우려면: winget uninstall Ditto.Ditto'
