.386
.model flat, stdcall
include game.inc
PUBLIC ChooseColumn, PlayTurn
Minimax PROTO, side:DWORD, depth:DWORD

.data
; Earlier columns win ties. Prefer positions nearer the center.
columnOrder BYTE 3, 2, 4, 1, 5, 0, 6

.code
; A small score for center control, used only at the search limit.
CenterScore PROC USES esi
    xor eax, eax
    mov esi, COLS / 2
    mov ecx, ROWS
scoreCell:
    cmp board[esi], CPU
    jne checkHuman
    inc eax
    jmp nextRow
checkHuman:
    cmp board[esi], HUMAN
    jne nextRow
    dec eax
nextRow:
    add esi, COLS
    loop scoreCell
    ret
CenterScore ENDP

; CPU maximizes the score. Human minimizes it.
; Each recursive call owns its own lastIndex and bestScore.
Minimax PROC USES ebx esi edi, side:DWORD, depth:DWORD
    LOCAL lastIndex:DWORD, bestScore:SDWORD
    invoke CheckWin, CPU
    test eax, eax
    jnz cpuWon
    invoke CheckWin, HUMAN
    test eax, eax
    jnz humanWon
    call IsFull
    test eax, eax
    jnz tied
    mov ebx, depth
    test ebx, ebx
    jz estimate
    dec ebx
    mov edi, CPU
    mov bestScore, 1000
    cmp side, HUMAN
    je startSearch
    mov edi, HUMAN
    mov bestScore, -1000
startSearch:
    xor esi, esi
tryColumn:
    movzx eax, columnOrder[esi]
    invoke DropPiece, eax, side
    cmp eax, -1
    je advance
    mov lastIndex, eax
    invoke Minimax, edi, ebx
    mov edx, lastIndex
    mov board[edx], 0
    cmp side, CPU
    je maximize
    cmp eax, bestScore
    jge advance
    jmp saveScore
maximize:
    cmp eax, bestScore
    jle advance
saveScore:
    mov bestScore, eax
advance:
    inc esi
    cmp esi, COLS
    jl tryColumn
    mov eax, bestScore
    ret
cpuWon:
    mov eax, 100
    add eax, depth
    ret
humanWon:
    mov eax, -100
    sub eax, depth
    ret
tied:
    xor eax, eax
    ret
estimate:
    call CenterScore
    ret
Minimax ENDP

ChooseColumn PROC USES ebx esi edi
    LOCAL lastIndex:DWORD
    mov ebx, -1000
    mov edi, -1
    xor esi, esi
chooseNext:
    movzx eax, columnOrder[esi]
    invoke DropPiece, eax, CPU
    cmp eax, -1
    je advanceChoice
    mov lastIndex, eax
    ; The CPU trial is already on the board. Look one human reply ahead.
    invoke Minimax, HUMAN, 1
    mov edx, lastIndex
    mov board[edx], 0
    cmp eax, ebx
    jle advanceChoice
    mov ebx, eax
    movzx edi, columnOrder[esi]
advanceChoice:
    inc esi
    cmp esi, COLS
    jl chooseNext
    mov eax, edi
    ret
ChooseColumn ENDP

; Examine the board immediately after the side has played.
UpdateOutcome PROC piece:DWORD
    invoke CheckWin, piece
    test eax, eax
    jz checkDraw
    mov eax, piece
    mov outcome, eax
    ret
checkDraw:
    call IsFull
    test eax, eax
    jz stillPlaying
    mov outcome, DRAW_GAME
stillPlaying:
    ret
UpdateOutcome ENDP

; EAX = 1 if the human move was accepted, 0 otherwise.
PlayTurn PROC column:DWORD
    cmp outcome, ONGOING
    jne rejected
    invoke DropPiece, column, HUMAN
    cmp eax, -1
    je rejected
    invoke UpdateOutcome, HUMAN
    cmp outcome, ONGOING
    jne accepted
    call ChooseColumn
    invoke DropPiece, eax, CPU
    invoke UpdateOutcome, CPU
accepted:
    mov eax, 1
    ret
rejected:
    xor eax, eax
    ret
PlayTurn ENDP
END

