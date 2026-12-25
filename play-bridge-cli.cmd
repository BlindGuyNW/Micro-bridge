@echo off
rem Play at a command prompt. Needs Python 3.11 or later and nothing else.
setlocal
if not exist "%~dp0app\bin\mbrobot.exe" (
    echo Building the bridge engine. This happens once and takes a minute or two.
    python "%~dp0build\build-windows.py" || exit /b 1
)
python "%~dp0app\cli.py"
