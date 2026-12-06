# AI-INSTALL.md — 이 저장소를 AI 에이전트가 설치할 때의 계약

판정은 오직 왕복 결과로 한다. `PASS` 문자열이 아니라 `verify.ps1`의 종료코드 0과
Ditto 가시 창 개수의 `0 → ≥1 → 0` 토글 관찰이 곧 완료 증거다.

## 규칙

1. **설치**: `install.ps1`을 그대로 실행한다. 인자 불필요, 대화형 프롬프트 없음
   (winget에 `--accept-source-agreements --accept-package-agreements` 이미 포함).
   관리자 승권 요구 없음 — winget user scope, HKCU Run 키만 쓴다.
2. **판정**: 설치 후 반드시 `powershell -NoProfile -File scripts\verify.ps1` 을 실행하고
   종료코드를 읽는다. exit 0 = 성공, 그 외 = 실패. 스크린샷 없이 창 열거로만 판정 가능(스크립트 내장).
3. **스크린샷 증거가 필요할 때**: verify 실행 전후 각각 화면을 캡처해 Ditto 창 유무를 눈으로 확인.
   가상 데스크톱/다중 모니터면 전체 가상 화면을 캡처할 것.
4. **키/비밀번호는 이 저장소 어디에도 없다.** argv로 전달할 자격의 비밀 자체가 존재하지 않는다.
5. **실패 시 순서**:
   - AutoHotkey64 프로세스가 살아 있는지 확인 → 없으면 `%APPDATA%\ditto-winv\winv-ditto.ahk` 로드 재시도
   - Ditto 프로세스 확인 → 없으면 Ditto.exe 실행
   - Ditto 단축키가 Ctrl+`(VK ` = vkC0)인지 Ditto 옵션에서 확인 — README 함정 #7
   - AHK가 스크립트 로드 오류 대화상자를 띄우지 않았는지 확인 — v1 문법 혼입(함정 #4)
   - 그래도 실패하면 fix를 시도하지 말고 사용자에게 보고. Win+V 셸 선점이 OS 빌드에 따라
     달라질 수 있다(이 저장소는 build 26100에서만 검증).
6. **되돌리기**: `uninstall.ps1` = Run 키 삭제 + 훅 종료. Ditto 제거는 별도
   (`winget uninstall Ditto.Ditto`). Ditto.db(히스토리 DB)는 uninstall.ps1이 지우지 않는다 —
   사용자가 명시할 때만 `%APPDATA%\Ditto\`를 삭제할 것.
7. **금칙**: Windows 클립보드 설정(EnableClipboardHistory)을 임의로 끄지 말 것.
   이 방식은 그것을 켠 채로 동작한다. 변경했다면 원래 값을 복원하지 못하면 안 된다.

## 검증된 판정 출력 예 (2026-12-07, Windows 11 26100)

```
Ditto 가시 창 개수 — before=0 afterWinV=1 afterToggle=0
PASS: Win+V -> Ditto 토글 확인
EXIT=0
```
