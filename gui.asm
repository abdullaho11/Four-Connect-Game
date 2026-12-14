.386
.model flat, stdcall
include game.inc
PUBLIC ShowDemo

GetModuleHandleA PROTO, moduleName:DWORD
DialogBoxParamA PROTO, instance:DWORD, templateId:DWORD, owner:DWORD, callback:DWORD, initValue:DWORD
SetDlgItemTextA PROTO, dialog:DWORD, control:DWORD, textAddress:DWORD
EndDialog PROTO, dialog:DWORD, result:DWORD
DemoProc PROTO, dialog:DWORD, message:DWORD, wParam:DWORD, lParam:DWORD

WM_CLOSE EQU 0010h
WM_INITDIALOG EQU 0110h
WM_COMMAND EQU 0111h
DIALOG_ID EQU 100
FIRST_COLUMN EQU 200
RESTART_ID EQU 210
CLOSE_ID EQU 211
STATUS_ID EQU 220
FIRST_CELL EQU 300

.data
emptyText BYTE ".",0
playerText BYTE "X",0
computerText BYTE "O",0
turnText BYTE "Your turn (X). The computer plays O.",0
fullText BYTE "That column is full. Choose another.",0
winText BYTE "You win! Click Restart to play again.",0
loseText BYTE "Computer wins. Click Restart to play again.",0
drawText BYTE "Draw. Click Restart to play again.",0
cellText DWORD OFFSET emptyText, OFFSET playerText, OFFSET computerText
statusText DWORD OFFSET turnText, OFFSET winText, OFFSET loseText, OFFSET drawText

.code
RefreshDialog PROC USES esi, dialog:DWORD
    xor esi, esi
refreshCell:
    movzx eax, board[esi]
    mov edx, cellText[eax * 4]
    lea eax, [esi + FIRST_CELL]
    invoke SetDlgItemTextA, dialog, eax, edx
    inc esi
    cmp esi, CELLS
    jl refreshCell
    mov eax, outcome
    mov edx, statusText[eax * 4]
    invoke SetDlgItemTextA, dialog, STATUS_ID, edx
    ret
RefreshDialog ENDP

DemoProc PROC dialog:DWORD, message:DWORD, wParam:DWORD, lParam:DWORD
    cmp message, WM_INITDIALOG
    je restart
    cmp message, WM_CLOSE
    je closeDemo
    cmp message, WM_COMMAND
    jne unhandled
    mov eax, wParam
    shr eax, 16
    test eax, eax
    jnz unhandled
    mov eax, wParam
    and eax, 0FFFFh
    cmp eax, RESTART_ID
    je restart
    cmp eax, CLOSE_ID
    je closeDemo
    cmp eax, 2                   ; IDCANCEL, sent by Escape
    je closeDemo
    sub eax, FIRST_COLUMN
    cmp eax, COLS
    jae unhandled
    cmp outcome, ONGOING
    jne handled
    invoke PlayTurn, eax
    test eax, eax
    jz showFull
    invoke RefreshDialog, dialog
    jmp handled
showFull:
    invoke SetDlgItemTextA, dialog, STATUS_ID, ADDR fullText
    jmp handled
restart:
    call ResetBoard
    invoke RefreshDialog, dialog
    jmp handled
closeDemo:
    invoke EndDialog, dialog, 1
handled:
    mov eax, 1
    ret
unhandled:
    xor eax, eax
    ret
DemoProc ENDP

ShowDemo PROC owner:DWORD
    invoke GetModuleHandleA, 0
    invoke DialogBoxParamA, eax, DIALOG_ID, owner, OFFSET DemoProc, 0
    ret
ShowDemo ENDP
END

