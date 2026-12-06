#Requires AutoHotkey v2.0
; winv-ditto.ahk — Win+V를 Ditto Quick Access로 교체한다.
;
; 원리: WH_KEYBOARD_LL 훅이 셸보다 먼저 Win+V를 잡아 삼키고,
;       Ditto의 Quick Access 단축키(Ctrl+`)를 VK 코드로 재주입한다.
; 전제: Ditto 설치(기본 단축키 Ctrl+` 그대로), AutoHotkey v2.
; 주의: Send "^``" 같은 백틱 리터럴은 Ditto에 도달하지 못한다.
;       반드시 {vkC0} VK 코드 형태를 쓸 것 (이 저장소의 검증 기록 참조).

; Ditto가 꺼져 있으면 먼저 띄운다
#v:: {
    if !ProcessExist("Ditto.exe") {
        Run "C:\Program Files\Ditto\Ditto.exe"
        Sleep 800
    }
    ; 물리 입력: Win이 여전히 눌린 채면 Ctrl+`가 과잉 모디파이어로 Ditto에 무시된다.
    ; 릴리스를 기다렸다가 (최대 2초) 훅 스레드에서 전달한다.
    KeyWait "LWin", "T2"
    KeyWait "RWin", "T2"
    ; 주입 경로에서도 Win 잔존 상태가 남을 수 있어 명시 해제한다
    Send "{LWin up}{RWin up}"
    Sleep 100
    Send "{Ctrl down}{vkC0 down}{vkC0 up}{Ctrl up}"
}
