@echo off
chcp 65001>nul
setlocal
set "ROOT=%~dp0"
if not exist "%ROOT%build\NiShang-HouNiao.exe" (
  echo 未找到 build\NiShang-HouNiao.exe。
  echo 请先双击根目录的「打包Windows版.bat」完成打包。
  pause
  exit /b 1
)
set "APPDATA=%ROOT%build\.appdata"
set "LOCALAPPDATA=%ROOT%build\.appdata\Local"
if not exist "%ROOT%build\.appdata\Local" mkdir "%ROOT%build\.appdata\Local"
start "" "%ROOT%build\NiShang-HouNiao.exe" %*
