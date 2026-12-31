@echo off
cd /d "%~dp0"
if not exist ChurchFlowBridge.exe (
 echo ChurchFlowBridge.exe has not been built yet.
 echo Read README.md and run build-ndi-bridge.bat from the VS 2022 x64 Native Tools Command Prompt.
 pause
 exit /b 1
)
start "ChurchFlow local bridge" ChurchFlowBridge.exe
 timeout /t 2 /nobreak >nul
 start "ChurchFlow Countdown" http://127.0.0.1:47831/
