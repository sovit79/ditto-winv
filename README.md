![ditto-winv](docs/images/banner.png)

# ditto-winv

[한국어](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [日本語](README.ja.md) · [Español](README.es.md)

![license](https://img.shields.io/badge/license-MIT-22d3ee) ![platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011-0ea5e9) ![tools](https://img.shields.io/badge/tools-Ditto%203.25%20%2B%20AHK%20v2-f59e0b)

**Win+V를 누르면 윈도우 클립보드 패널 대신 Ditto가 열린다.**

윈도우 내장 Win+V는 두 개 못 넘는다: 항목 **최대 25개**, 고정하지 않으면 **재시작 시 증발**.
Ditto는 텍스트·이미지·파일을 개수 제한 없이 SQLite에 영구 저장하고 검색까지 되지만,
단축키는 Ctrl+`다. 이 저장소는 그 둘을 AutoHotkey v2 저수준 키보드 훅 하나로 잇는다 —
훅이 셸보다 먼저 Win+V를 삼키고, Ditto에 VK 코드로 재주입한다.

이 저장소는 한 대의 PC에서 검증한 절차만 담는다. 토큰은 저장소에 없다. 약관 준수는 사용자 책임.

![flow](docs/images/flow.png)

## 30초 설치

**Windows PowerShell**:

```powershell
irm https://raw.githubusercontent.com/sovit79/ditto-winv/main/install.ps1 | iex
```

`install.ps1` 순서: ① winget으로 Ditto·AutoHotkey 확인/설치 → ② 훅 스크립트를 `%APPDATA%\ditto-winv\`에 배치 →
③ HKCU Run에 자동시작 등록(user-scope, 관리자 불필요) → ④ 즉시 기동 → ⑤ `verify.ps1` 왕복 판정까지 한다.

클론 설치:

```powershell
git clone https://github.com/sovit79/ditto-winv.git
cd ditto-winv
.\install.ps1
```

## 사용

| 동작 | 키 |
| --- | --- |
| Ditto 열기 | **Win+V** (이 저장소가 이식한 경로) |
| 닫기(토글) | Win+V 재입력 · Esc |
| 원조 경로 | Ctrl+` (Ditto 기본값, 그대로 유효) |

그 외 Ditto 사용법(검색, 핀, 드래그)은 [Ditto 문서](https://github.com/sabrogden/Ditto)를 따른다.

## 검증 — 성공 판정은 결과물로만

| 주장 | 통과 조건 | 관찰 (2026-12-07, Windows 11 build 26100) |
| --- | --- | --- |
| Win+V → Ditto 창 열림 | Ditto 프로세스 가시 창 개수 0 → ≥1 | `before=0 afterWinV=1`, 열거 결과 `WIN: D \| 810,366 300x300` |
| 재입력 → 닫힘 | ≥1 → 0 | `afterToggle=0` |
| 윈도우 셸 패널은 안 뜸 | Win+V 이후 OS 클립보드 패널 미노출 | 스크린샷 판독: Ditto 창만 존재, 셸 패널 없음 |
| 이미지 히스토리 | Ditto 목록에 이미지 항목 썸네일 | 클립보드에 넣은 200×120 주황 이미지(DITTO-IMG) 썸네일 + 텍스트 항목(WINV-TEST-123) 동시 노출 |
| 설치 왕복 판정 | `verify.ps1` exit 0 | `PASS: Win+V -> Ditto 토글 확인`, EXIT=0 |

![verify](docs/images/verify.png)

`scripts/verify.ps1`은 키를 실제로 주입하고 Ditto의 가시 창 토글을 창 열거로 판정한다.
"설치했다"가 아니라 "Win+V가 Ditto를 연다"를 측정한다.

## 함정 7개 (전부 이 PC에서 실제로 밟은 것)

1. **Ditto 자체에 Win+V를 줄 수 없다.** Win+V는 셸이 선점한 키라 `RegisterHotKey` 계열 앱은
   못 뺏는다. `WH_KEYBOARD_LL` 훅(설치가 셸보다 늦어 훅 체인 앞에서 봄)만 이길 수 있다.
   그래서 AutoHotkey가 중간에 있다.
2. **`Send "^``"` 가 Ditto에 안 닿는다.** A/B 테스트로 확정: 백틱 리터럴 재전송은 무응답,
   `Send "{Ctrl down}{vkC0 down}{vkC0 up}{Ctrl up}"` VK 코드 재전송만 Ditto를 열었다.
3. **물리 입력은 주입과 다르다.** Win을 손으로 누른 채 전달하면 Ctrl+`가 "과잉 모디파이어"로
   Ditto에 무시된다 — 주입 테스트는 이 상태를 재현 못 해 통과한다. 그래서 릴리스를 기다리는
   `KeyWait "LWin","T2"`를 넣고, 마무리로 `Send "{LWin up}{RWin up}"` + Sleep 100을 남긴다.
   (주입 검증만 믿고 물리 키를 안 확인하면 이걸 모른 채 배포하게 된다 — 실제로 겪은 일.)
4. **AHK v1 문법을 v2에 쓰면 스크립트가 통째로 안 뜬다.** `#UseHook on` 한 줄 때문에
   `Error: Parameter #1 is invalid` 대화상자 + 스크립트 미로드가 실제로 발생했다.
   v2는 기본이 훅 모드 — 그 줄을 지워라.
5. **PowerShell 5.1 + UTF-8 BOM 없는 .ps1 = 한글 출력 깨짐.** 이 저장소의 .ps1은 전부 BOM 포함으로
   다시 저장해서 검증했다. 깨진 한글을 보니 판정 자체가 불능이었다 — 인코딩도 결과물이다.
6. **고정 sleep 왕복 판정은 레이스로 거짓 FAIL한다.** 첫 verify는 `0→0→1`(판정 순서 밀림)로 FAIL 재현.
   창 상태 polling(250ms, 최대 5s)으로 바꾼 뒤에야 위 표의 0→1→0이 안정 재현됐다.
7. **Ditto 단축키를 바꿨으면 이 스크립트도 바꿔야 한다.** 포워딩 목표는 Ctrl+`(VK = vkC0).
   Ditto 옵션에서 단축키를 옮겼으면 vkC0을 그 키의 VK 코드로 교체하거나 되돌려라.

## 제거

```powershell
.\uninstall.ps1   # Run 키 삭제 + 훅 종료. Ditto는 남는다 (winget uninstall Ditto.Ditto 로 완전 제거)
```

## 요구 사항

- Windows 10/11. Ditto 3.25.113, AutoHotkey v2.0.33에서 검증.
- winget 설치도 user scope라 관리자 승권 불필요(설치 관리자 기본 동작 따름).
- 윈도우 클립보드 설정은 **끄지 않아도 된다** — 훅이 이긴다. 껐다 켜도 동작에 영향 없음.

## 관련 프로젝트

- [sovit79/gridtile](https://github.com/sovit79/gridtile) — Win+Ctrl+G 창 그리드 튜일러 (같은 환경의 단축키 유틸)
- [sabrogden/Ditto](https://github.com/sabrogden/Ditto) — 이 모든 것의 진짜 주인공

## License

MIT — 저장소의 모든 스크립트는 읽어서 고쳐 쓸 수 있다.


---

## ☕ 후원 (Solana)

```
7ezFFRe8fvEPPFySXcgUZoh9sHWN7De7gDCEVceVgDGm
```

SOL·USDC·USDT 모두 이 주소 하나로 받는다 (SPL 네트워크). **SPL 외 네트워크로 보내면 회수 불가**이며, 이 주소와 다른 주소를 요구하는 사람은 전부 사기다. 유료 애는 스토어 구매가 가장 좋은 후원, 코인은 그 다음이다.
