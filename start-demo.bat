@echo off
PowerShell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-demo.ps1"
if errorlevel 1 (
  echo.
  echo Co loi khi chay script.
)
pause
