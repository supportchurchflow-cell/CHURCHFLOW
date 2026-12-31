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

rem NDI SDK releases may place runtime binaries in Bin or a nested architecture folder.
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
copy /Y "%NDI_RUNTIME_DLL%" "%~dp0Processing.NDI.Lib.x64.dll" >nul
if errorlevel 1 (
  echo ERROR: Could not copy the NDI runtime DLL to the application folder.
  exit /b 7
)
rem Copy any sibling runtime dependencies without relying on quoted wildcard FOR expansion.
for /f "delims=" %%F in ('dir /b /a-d "%NDI_RUNTIME_DIR%*.dll" 2^>nul') do copy /Y "%NDI_RUNTIME_DIR%%%F" "%~dp0" >nul
for /f "delims=" %%F in ('dir /b /a-d "%NDI_RUNTIME_DIR%*.dat" 2^>nul') do copy /Y "%NDI_RUNTIME_DIR%%%F" "%~dp0" >nul
if exist "%NDI_SDK%\NDI SDK License Agreement.pdf" copy /Y "%NDI_SDK%\NDI SDK License Agreement.pdf" "%~dp0" >nul
if exist "%NDI_SDK%\NDI License Agreement.pdf" copy /Y "%NDI_SDK%\NDI License Agreement.pdf" "%~dp0" >nul
if not exist "%~dp0Processing.NDI.Lib.x64.dll" (
  echo ERROR: Runtime copy failed.
  exit /b 8
)
echo.
echo Build complete. NDI runtime binaries from "%NDI_RUNTIME_DIR%" were copied beside ChurchFlowBridge.exe.
echo Review the NDI SDK EULA and software-distribution requirements before sharing this package.
endlocal
