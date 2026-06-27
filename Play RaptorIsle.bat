@echo off
powershell -ExecutionPolicy Bypass -NoProfile -File "%~dp0RaptorIsle-Launcher.ps1"
if errorlevel 1 pause
