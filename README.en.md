![ditto-winv](docs/images/banner.png)

# ditto-winv

[한국어](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [日本語](README.ja.md) · [Español](README.es.md)

![license](https://img.shields.io/badge/license-MIT-22d3ee) ![platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011-0ea5e9) ![tools](https://img.shields.io/badge/tools-Ditto%203.25%20%2B%20AHK%20v2-f59e0b)

**Press Win+V and Ditto opens instead of the Windows clipboard panel.**

The built-in Win+V holds at most 25 items and loses everything unpinned on reboot.
Ditto stores unlimited text, images and files in SQLite, with search — but its key is Ctrl+`.
This repo bridges the two with one AutoHotkey v2 low-level keyboard hook: the hook swallows
Win+V before the shell sees it and re-injects Ditto's hotkey as VK codes.

Only steps verified on one actual PC are recorded here. No tokens in the repo.

![flow](docs/images/flow.png)

## 30-second install

```powershell
irm https://raw.githubusercontent.com/sovit79/ditto-winv/main/install.ps1 | iex
```

`install.ps1`: ① winget-ensure Ditto & AutoHotkey → ② drop the hook script into
`%APPDATA%\ditto-winv\` → ③ register an HKCU Run autostart (user scope, no admin) →
④ start both now → ⑤ run `verify.ps1` and judge the round-trip.

## Verification — artifacts only, no claims

| Claim | Pass condition | Observed (2026-12-07, Windows 11 build 26100) |
| --- | --- | --- |
| Win+V opens Ditto | Ditto visible-window count 0 → ≥1 | `before=0 afterWinV=1`, enumerated `WIN: D \| 810,366 300x300` |
| Press again closes it | ≥1 → 0 | `afterToggle=0` |
| Shell panel never appears | no OS clipboard flyout after Win+V | screenshot review: only the Ditto window |
| Images included | image thumbnail visible in Ditto list | 200×120 orange test image + text item both listed |
| Installer round-trip | `verify.ps1` exit 0 | `PASS`, EXIT=0 |

## Traps (all hit on this PC)

1. **Ditto cannot take Win+V itself** — the shell owns it; only a `WH_KEYBOARD_LL` hook wins. Hence AutoHotkey.
2. **`Send "^``"` never reaches Ditto** — A/B tested. Only `{Ctrl down}{vkC0 down}{vkC0 up}{Ctrl up}` (VK codes) works.
3. **Physical presses differ from injected ones.** While Win is still held, Ctrl+` looks over-modified and Ditto ignores it — injected tests release the modifier before the handler runs, so they pass regardless. Wait with `KeyWait "LWin","T2"` before forwarding, then clear with `Send "{LWin up}{RWin up}"` + 100 ms. Trusting only injected verification means shipping this bug unseen.
4. **v1 syntax kills v2 silently** — `#UseHook on` caused an "Parameter #1 is invalid" dialog and an unloaded script. v2 hooks by default; delete the line.
5. **PowerShell 5.1 misreads BOM-less UTF-8 .ps1** — Korean output turned to mojibake; every .ps1 here carries a BOM.
6. **Fixed-sleep round-trip judging has a race** — first verifier FAILed as `0→0→1`; polling (250 ms / 5 s cap) made `0→1→0` stable.
7. **If you changed Ditto's hotkey from Ctrl+`**, edit the vkC0 line to your key's VK code or restore the default.

## Removal

```powershell
.\uninstall.ps1   # drops the Run entry, stops the hook; Ditto remains
```

Verified with Ditto 3.25.113 and AutoHotkey v2.0.33. Windows clipboard history may stay ON — the hook wins anyway.

## Related

- [sovit79/gridtile](https://github.com/sovit79/gridtile) — window-grid tiler for Win11
- [sabrogden/Ditto](https://github.com/sabrogden/Ditto) — the actual workhorse

## License

MIT
