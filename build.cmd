@echo off
setlocal
cd /d "%~dp0"
where ml.exe >nul 2>nul
if errorlevel 1 (
    echo Open the x86 Native Tools Command Prompt for Visual Studio first.
    exit /b 1
)
if not defined IRVINE_DIR set "IRVINE_DIR=C:\Irvine"
if not exist "%IRVINE_DIR%\Irvine32.inc" (
    echo Set IRVINE_DIR to the folder containing Irvine32.inc and Irvine32.lib.
    exit /b 1
)
if not exist build mkdir build
for %%S in (main board computer gui) do (
    ml /nologo /c /coff /I "%IRVINE_DIR%" /Fo "build\%%S.obj" "%%S.asm"
    if errorlevel 1 exit /b 1
)
rc /nologo /fo "build\game.res" game.rc
if errorlevel 1 exit /b 1
link /nologo /incremental:no /subsystem:console /machine:x86 /safeseh:no /out:"build\FourInARow.exe" "build\main.obj" "build\board.obj" "build\computer.obj" "build\gui.obj" "build\game.res" "%IRVINE_DIR%\Irvine32.lib" kernel32.lib user32.lib
if errorlevel 1 exit /b 1
echo Built build\FourInARow.exe


