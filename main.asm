; GitHub repository: add your group's repository URL here.
INCLUDE Irvine32.inc
INCLUDE game.inc
GetConsoleWindow PROTO

.data
menuText BYTE 13,10,"FOUR IN A ROW",13,10
         BYTE "1. Play in console",13,10,"2. Play GUI demo",13,10
         BYTE "3. Instructions",13,10,"0. Exit",13,10,"Choice: ",0
instructions BYTE "You are X. The computer is O. Pick a column to drop a piece.",13,10
             BYTE "Connect four horizontally, vertically, or diagonally.",0
columnPrompt BYTE "Column (1-7), or 0 for menu: ",0
invalidMove BYTE "Invalid or full column. Try again.",0
invalidMenu BYTE "Choose 0, 1, 2, or 3.",0
guiError BYTE "The demo dialog could not open.",0
headerText BYTE "1 2 3 4 5 6 7",0
humanWin BYTE "You win!",0
cpuWin BYTE "Computer wins.",0
drawText BYTE "Draw.",0
symbols BYTE '.', 'X', 'O'
inputBuffer BYTE 32 DUP(0)

.code
; Accept one decimal digit on its own. Reject blank, text and extra digits.
ReadChoice PROC
    mov edx, OFFSET inputBuffer
    mov ecx, SIZEOF inputBuffer - 1
    call ReadString
    cmp eax, 1
    jne malformed
    movzx eax, inputBuffer
    sub eax, '0'
    cmp eax, 9
    ja malformed
    ret
malformed:
    mov eax, -1
    ret
ReadChoice ENDP

PrintBoard PROC USES ebx esi edi
    call Crlf
    mov edx, OFFSET headerText
    call WriteString
    call Crlf
    xor esi, esi
    mov edi, ROWS
printRow:
    mov ebx, COLS
printCell:
    movzx eax, board[esi]
    mov al, symbols[eax]
    call WriteChar
    mov al, ' '
    call WriteChar
    inc esi
    dec ebx
    jnz printCell
    call Crlf
    dec edi
    jnz printRow
    ret
PrintBoard ENDP

ConsoleGame PROC
    call ResetBoard
turnPrompt:
    call PrintBoard
    mov edx, OFFSET columnPrompt
    call WriteString
    call ReadChoice
    test eax, eax
    jz endConsoleGame
    dec eax
    invoke PlayTurn, eax
    test eax, eax
    jz badMove
    cmp outcome, ONGOING
    je turnPrompt
    call PrintBoard
    mov edx, OFFSET humanWin
    cmp outcome, HUMAN
    je printResult
    mov edx, OFFSET cpuWin
    cmp outcome, CPU
    je printResult
    mov edx, OFFSET drawText
printResult:
    call WriteString
    call Crlf
endConsoleGame:
    ret
badMove:
    mov edx, OFFSET invalidMove
    call WriteString
    call Crlf
    jmp turnPrompt
ConsoleGame ENDP

main PROC
showMenu:
    mov edx, OFFSET menuText
    call WriteString
    call ReadChoice
    cmp eax, 1
    je runConsole
    cmp eax, 2
    je runGui
    cmp eax, 3
    je showInstructions
    test eax, eax
    jz quit
    mov edx, OFFSET invalidMenu
    call WriteString
    call Crlf
    jmp showMenu
runConsole:
    call ConsoleGame
    jmp showMenu
runGui:
    call GetConsoleWindow
    invoke ShowDemo, eax
    cmp eax, -1
    jne showMenu
    mov edx, OFFSET guiError
    call WriteString
    call Crlf
    jmp showMenu
showInstructions:
    mov edx, OFFSET instructions
    call WriteString
    call Crlf
    jmp showMenu
quit:
    exit
main ENDP
END main

