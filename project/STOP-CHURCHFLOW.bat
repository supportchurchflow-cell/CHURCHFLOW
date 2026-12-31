@echo off
powershell -NoProfile -Command "Get-Process ChurchFlowBridge -ErrorAction SilentlyContinue | Stop-Process -Force"
