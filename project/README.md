# ChurchFlow Countdown — NDI integration project

This project contains the browser countdown UI and native Windows NDI bridge source. The browser page is served by the native bridge at `http://127.0.0.1:47831/`. The NDI source name is `CHURCHFLOW COUNTDOWN`.

## Important status

The browser UI is included. The native C++ bridge source is included for building against the NDI 6 SDK. This archive does **not** contain an NDI runtime DLL or a compiled Windows executable. The NDI licence supplied with the user's runtime says redistribution is restricted without separate written authorisation. Therefore do not copy NDI DLLs into this archive or distribute them to another PC unless Vizrt/NDI has authorised that distribution. A target PC must have an authorised NDI 6 runtime available.

## Build prerequisites

- Windows 10/11 x64
- Visual Studio 2022 Build Tools with the Desktop development with C++ workload (MSVC and Windows SDK)
- NDI 6 SDK extracted to a local folder with `Include\Processing.NDI.Lib.h` and `Lib\x64\Processing.NDI.Lib.x64.lib`
- NDI 6 runtime installed or otherwise made available under the applicable NDI licence

## Build

1. Extract the NDI SDK ZIP on the build PC.
2. Open **x64 Native Tools Command Prompt for VS 2022** in this project folder.
3. Run `build-ndi-bridge.bat "C:\path\to\NDI 6 SDK"`.
4. If successful, the script creates `ChurchFlowBridge.exe` in this folder.
5. Run `START-CHURCHFLOW.bat`.
6. Open `http://127.0.0.1:47831/` in Chrome or Edge.
7. Open the output window and press **Start NDI sender**. In vMix, add an NDI input named `CHURCHFLOW COUNTDOWN`.

## Notes

- HDMI: use the separate output window and move it to the secondary display, then press F11.
- The NDI frame path currently sends JPEG frames at approximately 15 fps to the local bridge, which decodes them to BGRA and submits them to NDI.
- This source is a development integration, not a signed production installer. Test on the actual vMix network before live use.

## One-click build on the PC that has the SDK ZIP

1. Put `NDI 6 SDK.zip` beside `BUILD-CHURCHFLOW.bat` (or provide its full path when prompted).
2. Run `BUILD-CHURCHFLOW.bat`.
3. The script extracts the SDK, locates the NDI header/import library/runtime DLL, finds Visual Studio 2022 C++ Build Tools, compiles the bridge, and copies the SDK `BIN` runtime files beside the executable.
4. Copy the completed ChurchFlow project folder to the target PC. The target PC does not need the SDK or Visual Studio if the copied NDI runtime binaries are permitted by the SDK EULA and all dependent runtime files are present.
5. Run `START-CHURCHFLOW.bat` on the target PC.

The supplied NDI Tools licence PDF and the NDI SDK licence are not interchangeable. Check the licence inside `NDI 6 SDK.zip`. NDI's current SDK distribution guide describes the rules for headers, binaries, and redistributables: https://docs.ndi.video/all/developing-with-ndi/sdk/software-distribution
