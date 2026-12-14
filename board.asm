.386
.model flat, stdcall
DEFINE_BOARD EQU 1
include game.inc
PUBLIC board, outcome, ResetBoard, DropPiece, CheckWin, IsFull

.data
board BYTE CELLS DUP(0)
outcome DWORD ONGOING

.code
ResetBoard PROC USES edi
    cld
    lea edi, board
    mov ecx, LENGTHOF board
    xor eax, eax
    rep stosb
    mov outcome, ONGOING
    ret
ResetBoard ENDP

; Zero-based column. EAX returns the written index or -1.
DropPiece PROC column:DWORD, piece:DWORD
    mov ecx, column
    cmp ecx, COLS
    jae noSpace
    add ecx, (ROWS - 1) * COLS
scanColumn:
    cmp board[ecx], 0
    je writePiece
    sub ecx, COLS
    jns scanColumn
noSpace:
    mov eax, -1
    ret
writePiece:
    mov eax, piece
    mov board[ecx], al
    mov eax, ecx
    ret
DropPiece ENDP

; A column has space exactly when its top cell is empty.
IsFull PROC USES esi
    xor esi, esi
    mov ecx, COLS
checkTop:
    cmp board[esi], 0
    je hasSpace
    inc esi
    loop checkTop
    mov eax, 1
    ret
hasSpace:
    xor eax, eax
    ret
IsFull ENDP

; Follow four cells from (row, col), checking bounds on every step.
FourAlong PROC USES ebx esi edi, startRow:DWORD, startCol:DWORD, rowStep:SDWORD, colStep:SDWORD, piece:DWORD
    mov esi, startRow
    mov edi, startCol
    mov ebx, piece
    mov ecx, 4
nextCell:
    ; Unsigned bounds checks also reject negative positions.
    cmp esi, ROWS
    jae noLine
    cmp edi, COLS
    jae noLine
    imul eax, esi, COLS
    add eax, edi
    cmp board[eax], bl
    jne noLine
    add esi, rowStep
    add edi, colStep
    loop nextCell
    mov eax, 1
    ret
noLine:
    xor eax, eax
    ret
FourAlong ENDP

CheckWin PROC USES ebx esi edi, piece:DWORD
    mov ebx, piece
    xor esi, esi
nextRow:
    xor edi, edi
nextCol:
    imul eax, esi, COLS
    add eax, edi
    cmp board[eax], bl
    jne advance
    invoke FourAlong, esi, edi, 0, 1, ebx
    test eax, eax
    jnz found
    invoke FourAlong, esi, edi, 1, 0, ebx
    test eax, eax
    jnz found
    invoke FourAlong, esi, edi, 1, 1, ebx
    test eax, eax
    jnz found
    invoke FourAlong, esi, edi, 1, -1, ebx
    test eax, eax
    jnz found
advance:
    inc edi
    cmp edi, COLS
    jl nextCol
    inc esi
    cmp esi, ROWS
    jl nextRow
    xor eax, eax
found:
    ret
CheckWin ENDP
END

