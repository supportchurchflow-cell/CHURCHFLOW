@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0BUILD-CHURCHFLOW.ps1"
if errorlevel 1 pause
