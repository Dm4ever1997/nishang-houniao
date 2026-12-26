@echo off
chcp 65001>nul
setlocal
set "ROOT=%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%tools\windows\export_windows.ps1" %*
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
  echo.
  echo [失败] Windows 打包未完成，错误码 %RC%。请查看上方输出和 WINDOWS.md。
  pause
  exit /b %RC%
)
echo.
echo [完成] 产物在 build 目录，可双击 build\启动游戏.bat 试玩。
pause
