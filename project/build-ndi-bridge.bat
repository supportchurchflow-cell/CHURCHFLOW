@echo off
setlocal EnableExtensions
if "%~1"=="" (
  echo Usage: build-ndi-bridge.bat "C:\path\to\NDI 6 SDK"
  exit /b 2
)
set "NDI_SDK=%~1"
if not exist "%NDI_SDK%\Include\Processing.NDI.Lib.h" (
  echo ERROR: Processing.NDI.Lib.h not found under %NDI_SDK%\Include
  exit /b 3
)
set "NDI_LIB=%NDI_SDK%\Lib\x64\Processing.NDI.Lib.x64.lib"
if not exist "%NDI_LIB%" (
  echo ERROR: NDI x64 import library not found: %NDI_LIB%
  exit /b 4
)
cl /nologo /std:c++17 /EHsc /O2 /I"%NDI_SDK%\Include" native\bridge.cpp /Fe:ChurchFlowBridge.exe /link /LIBPATH:"%NDI_SDK%\Lib\x64" Processing.NDI.Lib.x64.lib gdiplus.lib ws2_32.lib ole32.lib
if errorlevel 1 exit /b 5

rem Locate and copy the redistributable runtime using PowerShell directly.
rem Do not pass a path discovered by cmd FOR /R: SDK packages may contain nested layouts.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $sdk='%NDI_SDK%'; $hits=@(Get-ChildItem -LiteralPath $sdk -Filter 'Processing.NDI.Lib.x64.dll' -File -Recurse -ErrorAction Stop); if ($hits.Count -eq 0) { throw ('NDI runtime DLL not found under ' + $sdk) }; $runtime=$hits[0]; Write-Host ('Runtime file found: ' + $runtime.FullName); $dest=Join-Path '%~dp0' 'Processing.NDI.Lib.x64.dll'; Copy-Item -LiteralPath $runtime.FullName -Destination $dest -Force; Get-ChildItem -LiteralPath $runtime.Directory.FullName -File | Where-Object { $_.Extension -in '.dll','.dat' } | ForEach-Object { if ($_.FullName -ne $runtime.FullName) { Copy-Item -LiteralPath $_.FullName -Destination '%~dp0' -Force } }; if (-not (Test-Path -LiteralPath $dest -PathType Leaf)) { throw ('Runtime copy verification failed: ' + $dest) }"
if errorlevel 1 (
  echo ERROR: Could not locate or copy the NDI runtime DLL from the SDK.
  exit /b 7
)
if exist "%NDI_SDK%\NDI SDK License Agreement.pdf" copy /Y "%NDI_SDK%\NDI SDK License Agreement.pdf" "%~dp0" >nul
if exist "%NDI_SDK%\NDI License Agreement.pdf" copy /Y "%NDI_SDK%\NDI License Agreement.pdf" "%~dp0" >nul
if not exist "%~dp0Processing.NDI.Lib.x64.dll" (
  echo ERROR: Runtime copy verification failed.
  exit /b 8
)
echo.
echo Build complete. NDI runtime binaries from "%NDI_RUNTIME_DIR%" were copied beside ChurchFlowBridge.exe.
echo Review the NDI SDK EULA and software-distribution requirements before sharing this package.
endlocal
