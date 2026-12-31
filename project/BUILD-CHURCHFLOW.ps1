$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $MyInvocation.MyCommand.Path
$sdkZip = Join-Path $project 'NDI 6 SDK.zip'
if (-not (Test-Path $sdkZip)) {
  $sdkZip = Read-Host 'Enter the full path to your downloaded NDI 6 SDK.zip'
}
if (-not (Test-Path $sdkZip)) { throw "SDK ZIP not found: $sdkZip" }
$sdkRoot = Join-Path $project '_ndi_sdk'
if (Test-Path $sdkRoot) { Remove-Item $sdkRoot -Recurse -Force }
New-Item -ItemType Directory -Path $sdkRoot | Out-Null
Write-Host 'Extracting NDI SDK...'
Expand-Archive -LiteralPath $sdkZip -DestinationPath $sdkRoot -Force
$header = Get-ChildItem $sdkRoot -Recurse -File -Filter 'Processing.NDI.Lib.h' | Select-Object -First 1
if (-not $header) { throw 'Could not find Processing.NDI.Lib.h inside the SDK archive.' }
$include = $header.Directory.FullName
$ndiRoot = $include | Split-Path -Parent
$lib = Get-ChildItem $ndiRoot -Recurse -File -Filter 'Processing.NDI.Lib.x64.lib' | Select-Object -First 1
if (-not $lib) { throw 'Could not find Processing.NDI.Lib.x64.lib in the SDK.' }
$bin = Join-Path $ndiRoot 'Bin'
if (-not (Test-Path (Join-Path $bin 'Processing.NDI.Lib.x64.dll'))) {
  $dll = Get-ChildItem $ndiRoot -Recurse -File -Filter 'Processing.NDI.Lib.x64.dll' | Select-Object -First 1
  if (-not $dll) { throw 'Could not find Processing.NDI.Lib.x64.dll in the SDK.' }
  $bin = $dll.Directory.FullName
}
$libDir = $lib.Directory.FullName
$vcvars = $null
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (Test-Path $vswhere) {
  $vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
  if ($vs) { $candidate = Join-Path $vs 'VC\Auxiliary\Build\vcvars64.bat'; if (Test-Path $candidate) { $vcvars = $candidate } }
}
if (-not $vcvars) {
  throw 'Visual Studio 2022 C++ Build Tools (Desktop development with C++) were not found. Install them on this build PC, then rerun this script.'
}
$includeArg = $include
$libArg = $libDir
$cmd = 'call "' + $vcvars + '" >nul && cl /nologo /std:c++17 /EHsc /O2 /I"' + $includeArg + '" "' + (Join-Path $project 'native\bridge.cpp') + '" /Fe:"' + (Join-Path $project 'ChurchFlowBridge.exe') + '" /link /LIBPATH:"' + $libArg + '" Processing.NDI.Lib.x64.lib gdiplus.lib ws2_32.lib ole32.lib'
Write-Host 'Compiling the native NDI bridge...'
cmd.exe /d /c $cmd
if ($LASTEXITCODE -ne 0) { throw "Native build failed with exit code $LASTEXITCODE" }
$mainDll = Join-Path $bin 'Processing.NDI.Lib.x64.dll'
if (-not (Test-Path $mainDll)) { throw 'The NDI runtime DLL was not found; build output cannot be made portable.' }
Get-ChildItem $bin -File | Where-Object { $_.Extension -in '.dll','.dat' } | Copy-Item -Destination $project -Force
Write-Host 'ChurchFlowBridge.exe and the SDK BIN runtime files are now in the project folder.' -ForegroundColor Green
Write-Host 'Review the NDI SDK EULA and distribution rules before sharing the resulting folder.'
