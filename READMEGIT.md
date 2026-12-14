# Four in a Row (32-bit MASM + Irvine32)

A 32-bit x86 assembly implementation of **Four in a Row** (6 rows × 7 columns) built with **MASM** (`.386`, flat `stdcall` memory model), **Irvine32** for console I/O, and **Win32 APIs** + a resource script (`game.rc`) for a dialog-based GUI[cite: 1, 2, 3, 5, 6, 7, 8].

## Features

* **Dual Interface Sharing Core Logic:** Play in the console or launch a Win32 dialog window (`X` vs. `O`), with both modes driving the same `PlayTurn` procedure and shared `board` / `outcome` state[cite: 1, 2, 4, 6, 7, 8].
* **Board & Four-Direction Win Detection:** Supports column drops from the bottom row upward, full-board checks, board resets, and horizontal, vertical, and diagonal (`\`, `/`) four-in-a-row checks[cite: 1, 2].
* **Minimax Search AI:** Evaluates candidate moves in center-first column order (`3, 2, 4, 1, 5, 0, 6`), scores terminal wins/losses/draws plus center-column control at depth limit, and undoes trial moves cleanly[cite: 4].
* **Win32 GUI Demo:** Uses a modal dialog template (`ID 100`) with 7 column buttons (`200–206`), 42 board cell labels (`300–341`), status updates (`220`), `Restart` (`210`), and `Back to menu` / `Escape` (`211` / `IDCANCEL`)[cite: 6, 7].

## Project Structure

* `main.asm` — Entry point (`main`), console menu, input validation (`ReadChoice`), board printing (`PrintBoard`), and launchers for console play and the GUI demo[cite: 8].
* `board.asm` — `board` (`BYTE[42]`) and `outcome` (`DWORD`) definitions, plus `ResetBoard`, `DropPiece`, `IsFull`, `FourAlong`, and `CheckWin`[cite: 2, 5].
* `computer.asm` — `PlayTurn`, `UpdateOutcome`, `ChooseColumn`, `Minimax`, and `CenterScore`[cite: 4].
* `gui.asm` — `ShowDemo`, `DemoProc`, and `RefreshDialog` handling dialog messages and `SetDlgItemTextA` updates[cite: 7].
* `game.inc` — Shared grid/state/player constants, conditional `EXTERN` declarations for `board` and `outcome`, and procedure prototypes[cite: 2, 5].
* `game.rc` — Win32 dialog layout compiled into `build\game.res` by `rc.exe`[cite: 3, 6].
* `build.cmd` — Assembles the four `.asm` modules with `ml`, compiles `game.rc` with `rc`, and links `build\FourInARow.exe` with `link`[cite: 1, 3].

## Prerequisites

* **Visual Studio** (with x86 C++ build tools so `ml.exe`, `rc.exe`, and `link.exe` are available in the **x86 Native Tools Command Prompt for Visual Studio**)[cite: 1, 3].
* **Irvine32** library files (`Irvine32.inc` and `Irvine32.lib`), expected by default at `C:\Irvine`[cite: 1, 3].

## Build and Run

1. Clone or extract the repository into a project folder[cite: 1].
2. Open **x86 Native Tools Command Prompt for Visual Studio**[cite: 1, 3].
3. Navigate to the project folder:
   ```cmd
   cd /d "C:\path\to\FourInARow-MASM"
   ```
4. *(Optional)* If Irvine32 is not in `C:\Irvine`, set `IRVINE_DIR` first[cite: 1, 3]:
   ```cmd
   set "IRVINE_DIR=C:\Your\Irvine"
   ```
5. Run the build script:
   ```cmd
   build.cmd
   ```
6. Run the compiled executable:
   ```cmd
   build\FourInARow.exe
   ```
   Choose `1` to play in the console, `2` to open the GUI demo, `3` for instructions, or `0` to exit[cite: 1, 8].

## Scope & Notes

* This package provides the playable console and GUI demo implementation[cite: 1].
* Additional topics mentioned in the course brief—such as FPU instructions, rotations, and file I/O—are not implemented in this version[cite: 1].
* Remember to replace the placeholder comment in `main.asm` with your group's repository URL[cite: 1, 8].
