@echo off
chcp 65001>nul
setlocal
set "ROOT=%~dp0"
if defined GODOT_EXE goto launch
for %%P in (
  "%ROOT%..\..\工具\godot\Godot_v4.8-stable_win64.exe"
  "%ROOT%..\工具\godot\Godot_v4.8-stable_win64.exe"
  "%ROOT%tools\godot\Godot_v4.8-stable_win64.exe"
  "C:\Program Files\Godot\Godot_v4.8-stable_win64.exe"
  "%LOCALAPPDATA%\Programs\Godot\Godot_v4.8-stable_win64.exe"
) do (
  if not defined GODOT_EXE if exist "%%~P" set "GODOT_EXE=%%~P"
)
if not defined GODOT_EXE (
  for %%X in (godot.exe godot4.exe) do (
    for /f "delims=" %%F in ('where %%X 2^>nul') do if not defined GODOT_EXE set "GODOT_EXE=%%F"
  )
)
if not defined GODOT_EXE (
  echo 没找到 Godot 4.8。请安装 Godot 4.8-stable，或设置环境变量 GODOT_EXE 指向引擎后再试。
  pause
  exit /b 1
)
:launch
set "PROJ=%ROOT:~0,-1%"
start "" "%GODOT_EXE%" --path "%PROJ%" --editor
