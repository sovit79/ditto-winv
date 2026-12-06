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
    ; 주입된 Win 키 상태가 잔존하면 RegisterHotKey가 오버모디파어로 무시한다
    Send "{LWin up}{RWin up}"
    Sleep 100
    Send "{Ctrl down}{vkC0 down}{vkC0 up}{Ctrl up}"
}
