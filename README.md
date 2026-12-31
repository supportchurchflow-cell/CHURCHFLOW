# CHURCHFLOW

ChurchFlow presenter countdown and live-output application.

## Repository contents

The initial upload is the development scaffold archive:
- `ChurchFlow_NDI_Integration_Project.zip`

The archive contains:
- `web/index.html` — browser-based presenter/countdown interface
- `native/bridge.cpp` — Windows native NDI bridge source
- `BUILD-CHURCHFLOW.ps1`, `build-ndi-bridge.bat` — Windows build scripts
- `START-CHURCHFLOW.bat`, `STOP-CHURCHFLOW.bat` — local launch/stop scripts
- `README.md` and `LICENSE-NOTICE.txt`

## Current status

**This is not yet a finished Windows application or installer.** The uploaded ZIP is source/scaffolding only. It does not contain a compiled Windows executable or the NDI runtime DLLs. No clean-Windows installation or vMix NDI discovery test has been completed.

## Intended operation

- Presenter countdown and editable overlay
- Full-screen HDMI output on a second display
- Native NDI output for vMix (no OBS/DistroAV dependency)

## Required next steps

1. Build and test the native bridge on Windows x64 with a compatible C++ toolchain and the NDI SDK.
2. Resolve NDI runtime redistribution rights before bundling NDI DLLs in an installer. Do not redistribute SDK/runtime files unless the applicable NDI agreement expressly permits it.
3. Produce a Windows installer and test it on a clean Windows machine without the development SDK installed.
4. Verify that vMix discovers the ChurchFlow NDI source and receives stable video.

## Important

Do not describe or distribute this repository as a ready-to-install release until those build, licensing, and clean-machine tests pass.
