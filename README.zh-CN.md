![ditto-winv](docs/images/banner.png)

# ditto-winv

[한국어](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [日本語](README.ja.md) · [Español](README.es.md)

![license](https://img.shields.io/badge/license-MIT-22d3ee) ![platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011-0ea5e9) ![tools](https://img.shields.io/badge/tools-Ditto%203.25%20%2B%20AHK%20v2-f59e0b)

**按下 Win+V，弹出的不再是 Windows 剪贴板面板，而是 Ditto。**

系统自带 Win+V 最多存 25 条，未置顶的内容重启即失。Ditto 把文本、图片、文件无限量写进 SQLite，
还能搜索——但它的默认快捷键是 Ctrl+`。本仓库用一条 AutoHotkey v2 底层键盘钩子把两者接上：
钩子在 shell 之前吞掉 Win+V，再以 VK 码向 Ditto 注入其快捷键。

仓库只收录在一台真实 PC 上验证过的步骤。不含任何密钥。

![flow](docs/images/flow.png)

## 30 秒安装

```powershell
irm https://raw.githubusercontent.com/sovit79/ditto-winv/main/install.ps1 | iex
```

流程：① winget 确保 Ditto / AutoHotkey → ② 钩子脚本放入 `%APPDATA%\ditto-winv\` →
③ 写 HKCU Run 自启（用户级，无需管理员）→ ④ 立即启动 → ⑤ 跑 `verify.ps1` 做往返判定。

## 验证 — 只认结果

| 主张 | 通过条件 | 观察 (2026-12-07, Windows 11 build 26100) |
| --- | --- | --- |
| Win+V 打开 Ditto | Ditto 可见窗口数 0 → ≥1 | `before=0 afterWinV=1`（`WIN: D \| 810,366 300x300`） |
| 再按关闭 | ≥1 → 0 | `afterToggle=0` |
| 系统面板不再出现 | Win+V 后无 OS 剪贴板浮窗 | 截图复核：仅 Ditto 窗口 |
| 含图片历史 | 列表出现图片缩略图 | 200×120 橙色测试图 + 文本条目同时在列 |
| 安装器往返判定 | `verify.ps1` exit 0 | `PASS`，EXIT=0 |

## 坑（本 PC 全踩过）

1. **Ditto 自己接不了 Win+V** — 该键被 shell 占用，只有 `WH_KEYBOARD_LL` 钩子能赢，所以才需要 AutoHotkey。
2. **`Send "^``"` 到不了 Ditto** — A/B 实测；只有 VK 码形式 `{Ctrl down}{vkC0 ...}` 有效。
3. **物理按压与注入不同** — Win 仍按住时转发，Ctrl+` 会被当作多余修饰键而被 Ditto 忽略；注入测试在 handler 运行前已释放修饰键，所以永远测不出这个问题。转发前先 `KeyWait "LWin","T2"` 等释放，再 `Send "{LWin up}{RWin up}"` + 100ms 兜底。只靠注入验证就上线，就会漏掉这个 bug（本仓库实际踩过）。
4. **v1 语法会让 v2 直接不加载** — `#UseHook on` 触发了 "Parameter #1 is invalid" 弹窗；v2 默认即钩子模式，删掉即可。
5. **PowerShell 5.1 读无 BOM 的 UTF-8 .ps1 会乱码** — 本仓库所有 .ps1 均带 BOM。
6. **固定 sleep 的往返判定有竞态** — 初版判出 `0→0→1` 假 FAIL；改轮询（250ms/上限5s）后 `0→1→0` 稳定。
7. **改过 Ditto 快捷键就要同步改脚本** — 把 vkC0 换成你的键的 VK 码，或恢复默认 Ctrl+`。

## 卸载

```powershell
.\uninstall.ps1   # 删 Run 项并停止钩子；Ditto 保留
```

验证环境：Ditto 3.25.113，AutoHotkey v2.0.33。系统剪贴板历史可以保持开启——钩子照赢。

## 相关

- [sovit79/gridtile](https://github.com/sovit79/gridtile)
- [sabrogden/Ditto](https://github.com/sabrogden/Ditto)

## 许可

MIT
