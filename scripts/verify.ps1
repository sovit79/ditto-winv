# ditto-winv round-trip verifier.
# 판정: Win+V 주입 전후로 Ditto 프로세스의 가시 창이 0 -> >=1 -> 0 으로 토글되면 PASS.
# "설치했다"가 아니라 "Win+V가 Ditto를 연다"를 측정한다.
$ErrorActionPreference = 'Stop'
Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
using System.Collections.Generic;
public class WinV {
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  public static void WinVPress() {
    keybd_event(0x5B,0,0,UIntPtr.Zero); keybd_event(0x56,0,0,UIntPtr.Zero);
    keybd_event(0x56,0,2,UIntPtr.Zero); keybd_event(0x5B,0,2,UIntPtr.Zero);
  }
  public static int DittoWindows(int pid) {
    int n = 0;
    EnumWindows((h,l) => {
      uint p; GetWindowThreadProcessId(h, out p);
      if (p == pid && IsWindowVisible(h)) {
        var sb = new StringBuilder(8); GetWindowTextW(h, sb, 8);
        if (sb.Length > 0) n++;
      }
      return true;
    }, IntPtr.Zero);
    return n;
  }
}
"@
$ditto = Get-Process Ditto -ErrorAction SilentlyContinue
if (-not $ditto) { Write-Host 'FAIL: Ditto가 실행 중이 아닙니다'; exit 1 }
$ahk = Get-Process AutoHotkey64 -ErrorAction SilentlyContinue
if (-not $ahk) { Write-Host 'FAIL: AutoHotkey 훅이 실행 중이 아닙니다 (winv-ditto.ahk 로드 확인)'; exit 1 }
$pid1 = $ditto[0].Id

function WaitState([int]$pid1, [bool]$wantOpen, [int]$timeoutMs) {
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  while ($sw.ElapsedMilliseconds -lt $timeoutMs) {
    $n = [WinV]::DittoWindows($pid1)
    if ($wantOpen -and $n -ge 1) { return $n }
    if (-not $wantOpen -and $n -eq 0) { return $n }
    Start-Sleep -Milliseconds 250
  }
  return [WinV]::DittoWindows($pid1)
}

$before = [WinV]::DittoWindows($pid1)
if ($before -gt 0) { [WinV]::WinVPress(); Start-Sleep -Milliseconds 900; $before = WaitState $pid1 $false 3000 }
[WinV]::WinVPress()
$open = WaitState $pid1 $true 5000
[WinV]::WinVPress()
$closed = WaitState $pid1 $false 5000
Write-Host ("Ditto 가시 창 개수 — before={0} afterWinV={1} afterToggle={2}" -f $before, $open, $closed)
if ($before -eq 0 -and $open -ge 1 -and $closed -eq 0) { Write-Host 'PASS: Win+V -> Ditto 토글 확인'; exit 0 }
else { Write-Host 'FAIL: 토글이 관찰되지 않음'; exit 1 }
