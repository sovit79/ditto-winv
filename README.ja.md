![ditto-winv](docs/images/banner.png)

# ditto-winv

[한국어](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [日本語](README.ja.md) · [Español](README.es.md)

![license](https://img.shields.io/badge/license-MIT-22d3ee) ![platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011-0ea5e9) ![tools](https://img.shields.io/badge/tools-Ditto%203.25%20%2B%20AHK%20v2-f59e0b)

**Win+V を押すと、Windows のクリップボードパネルではなく Ditto が開く。**

標準の Win+V は最大 25 件、ピン留め以外は再起動で消える。Ditto はテキスト・画像・ファイルを
無制限に SQLite へ永続保存し検索もできる — しかし既定キーは Ctrl+`。本リポジトリは
AutoHotkey v2 の低レベルキーボードフック 1 本で両者を接続する：フックが shell より先に
Win+V を呑み込み、VK コードで Ditto のショートカットを再注入する。

実機 1 台で検証した手順だけを収録。トークンは存在しない。

![flow](docs/images/flow.png)

## 30 秒インストール

```powershell
irm https://raw.githubusercontent.com/sovit79/ditto-winv/main/install.ps1 | iex
```

① winget で Ditto / AutoHotkey を確認・導入 → ② フックを `%APPDATA%\ditto-winv\` に配置 →
③ HKCU Run に自動起動登録（ユーザー単位、管理者不要）→ ④ その場で起動 → ⑤ `verify.ps1` で往復判定。

## 検証 — 成果物のみが物を言う

| 主張 | 合格条件 | 観察 (2026-12-07, Windows 11 build 26100) |
| --- | --- | --- |
| Win+V で Ditto が開く | Ditto の可視ウィンドウ数 0 → ≥1 | `before=0 afterWinV=1`（`WIN: D \| 810,366 300x300`） |
| 再入力で閉じる | ≥1 → 0 | `afterToggle=0` |
| OS パネルは出ない | Win+V 後に shell のフライアウト非表示 | スクリーンショット読解：Ditto のみ |
| 画像も履歴に入る | リストに画像サムネイル | 200×120 のオレンジ画像 + テキスト項目が併記 |
| インストーラの往復判定 | `verify.ps1` exit 0 | `PASS`、EXIT=0 |

## 罠（すべてこの PC で踏んだ）

1. **Ditto 単体では Win+V を奪えない** — shell 占有キー。勝てるのは `WH_KEYBOARD_LL` フックのみ。
2. **`Send "^``"` は Ditto に届かない** — A/B 実証。VK コード `{Ctrl down}{vkC0 ...}` だけが効いた。
3. **物理キーは注入と違う** — Win を押し込んだまま転送すると Ctrl+` は過剰修飾キー扱いで Ditto に無視される。注入テストは修飾キーが先に離れるためこれを検出できない。転送前に `KeyWait "LWin","T2"` で待ち、`Send "{LWin up}{RWin up}"` + 100ms で締める（この罠は実戦で踏んだ）。
4. **v1 構文を v2 に混ぜるとスクリプトごと読まれない** — `#UseHook on` が "Parameter #1 is invalid" を実発生。v2 は既定でフック方式、その行を消せ。
5. **PowerShell 5.1 + BOM なし UTF-8 の .ps1 で日本語/ハングルの出力が文字化け** — 本リポジトリの .ps1 は全数 BOM 付き。
6. **固定 sleep の往復判定は競合で偽 FAIL** — 初版は `0→0→1`。ポーリング化（250ms/上限5s）で `0→1→0` が安定。
7. **Ditto のショートカットを変えたらスクリプトも変える** — vkC0 をそのキーの VK コードに置換、または既定の Ctrl+` に戻す。

## 削除

```powershell
.\uninstall.ps1   # Run エントリ削除 + フック停止。Ditto は残る
```

検証環境：Ditto 3.25.113 / AutoHotkey v2.0.33。Windows クリップボード履歴は ON のままでよい — フックが勝つ。

## 関連

- [sovit79/gridtile](https://github.com/sovit79/gridtile)
- [sabrogden/Ditto](https://github.com/sabrogden/Ditto)

## ライセンス

MIT
