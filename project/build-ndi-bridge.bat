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

rem Locate the redistributable runtime DLL recursively; SDK layout varies by release.
set "NDI_RUNTIME_DIR="
set "NDI_RUNTIME_DLL="
for /r "%NDI_SDK%" %%F in (Processing.NDI.Lib.x64.dll) do if not defined NDI_RUNTIME_DLL (
  set "NDI_RUNTIME_DLL=%%~fF"
  set "NDI_RUNTIME_DIR=%%~dpF"
)
if not defined NDI_RUNTIME_DLL (
  echo ERROR: Processing.NDI.Lib.x64.dll not found anywhere inside the supplied NDI SDK.
  echo Check that the SDK archive includes the Windows x64 runtime redistributable.
  exit /b 6
)
echo Found NDI runtime DLL: "%NDI_RUNTIME_DLL%"
set "NDI_DEST=%~dp0Processing.NDI.Lib.x64.dll"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $src=$env:NDI_RUNTIME_DLL; $dst=$env:NDI_DEST; Write-Host ('Copying runtime from ' + $src + ' to ' + $dst); if (!(Test-Path -LiteralPath $src -PathType Leaf)) { throw 'Runtime source is not a file.' }; Copy-Item -LiteralPath $src -Destination $dst -Force; if (!(Test-Path -LiteralPath $dst -PathType Leaf)) { throw 'Runtime destination was not created.' }; $a=Get-Item -LiteralPath $src; $b=Get-Item -LiteralPath $dst; if ($a.Length -ne $b.Length) { throw 'Copied runtime size does not match source.' }; Write-Host ('Copied ' + $b.Length + ' bytes.')"
if errorlevel 1 (
  echo ERROR: PowerShell could not copy the NDI runtime DLL.
  exit /b 7
)
rem Copy sibling runtime dependencies and data files from the same SDK directory.
for /f "delims=" %%F in ('dir /b /a-d "%NDI_RUNTIME_DIR%*.dll" 2^>nul') do powershell -NoProfile -Command "Copy-Item -LiteralPath '%NDI_RUNTIME_DIR%%%F' -Destination '%~dp0' -Force"
for /f "delims=" %%F in ('dir /b /a-d "%NDI_RUNTIME_DIR%*.dat" 2^>nul') do powershell -NoProfile -Command "Copy-Item -LiteralPath '%NDI_RUNTIME_DIR%%%F' -Destination '%~dp0' -Force"
if exist "%NDI_SDK%\NDI SDK License Agreement.pdf" copy /Y "%NDI_SDK%\NDI SDK License Agreement.pdf" "%~dp0" >nul
if exist "%NDI_SDK%\NDI License Agreement.pdf" copy /Y "%NDI_SDK%\NDI License Agreement.pdf" "%~dp0" >nul
if not exist "%NDI_DEST%" (
  echo ERROR: Runtime copy verification failed.
  exit /b 8
)
echo.
echo Build complete. NDI runtime binaries from "%NDI_RUNTIME_DIR%" were copied beside ChurchFlowBridge.exe.
echo Review the NDI SDK EULA and software-distribution requirements before sharing this package.
endlocal
