@echo off
rem Start the screen reader accessible game. The first time, this also sets it up (needs Python 3.11 or later).
setlocal
cd /d "%~dp0"
if not exist app\.venv\ready (
    echo Setting up Python packages. This happens once.
    python -m venv app\.venv || goto failed
    app\.venv\Scripts\python -m pip install --disable-pip-version-check -q -r app\requirements.txt || goto failed
    echo ok> app\.venv\ready
)
if not exist app\bin\mbrobot.exe (
    echo Building the bridge engine. This happens once and takes a minute or two.
    app\.venv\Scripts\python build\build-windows.py || goto failed
)
start "" app\.venv\Scripts\pythonw app\main.py
exit /b 0
:failed
echo.
echo Setup failed. The message above says why.
pause
exit /b 1
