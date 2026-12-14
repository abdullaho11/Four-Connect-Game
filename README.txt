FOUR IN A ROW - 32-bit MASM with Irvine32

Build and run
1. Extract the ZIP.
2. Open the x86 Native Tools Command Prompt for Visual Studio.
3. Go to the extracted folder and run build.cmd.
4. Run build\FourInARow.exe. Choose 1 for console or 2 for GUI.
5. If Irvine32 is installed elsewhere, run set "IRVINE_DIR=C:\Your\Irvine" before building.

Source files
main.asm      Irvine32 console menu, board display and input
board.asm     Board array, drop, reset, draw and four-direction win checks
computer.asm  Shared turn procedure and two-ply minimax
gui.asm       MASM dialog callback, click handling and display updates
game.inc      Shared constants and procedure prototypes
game.rc       Win32 dialog layout compiled by rc.exe
build.cmd     Assembles four modules, compiles the resource and links the EXE

Viva walkthrough
A column button sends WM_COMMAND to DemoProc in gui.asm. It converts the
control ID to a zero-based column, then calls PlayTurn, the same procedure
used by the console. DropPiece scans from the bottom row upward. CheckWin
tries horizontal, vertical and both diagonal directions. ChooseColumn
tests a CPU move, calls Minimax to test human replies, and undoes each trial.
The dialog copies the resulting board into 42 text controls.

This is the playable game and demo source package. Add your group's actual
repository URL in main.asm. The course brief also lists additional topics
such as FPU, rotations and file I/O, which this version does not implement.
