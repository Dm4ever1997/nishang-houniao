param(
    [string]$GodotPath = "",
    [string]$ExportPath = "",
    [switch]$SkipImport,
    [switch]$RunTests
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location -LiteralPath $root

# 导出时 Godot 会把 project.binary 临时写到系统 %TEMP%。某些受限环境下
# 系统 AppData 不可写会导致 PCK 缺少项目数据（启动报 ALERT），因此统一改到
# 工作区的 build\.godot-temp，正常 Windows 机器上同样安全。
$tempDir = Join-Path $root "build\.godot-temp"
New-Item -ItemType Directory -Force -Path $tempDir | Out-Null
$env:TEMP = $tempDir
$env:TMP = $tempDir

function Write-Step([string]$text) {
    Write-Host ""
    Write-Host "=== $text ===" -ForegroundColor Cyan
}

function Find-Godot([string]$explicitPath) {
    $candidates = New-Object System.Collections.Generic.List[string]
    if ($explicitPath) { $candidates.Add($explicitPath) }
    if ($env:GODOT_EXE) { $candidates.Add($env:GODOT_EXE) }
    $candidates.Add((Join-Path $root "..\..\工具\godot\Godot_v4.8-stable_win64_console.exe"))
    $candidates.Add((Join-Path $root "..\工具\godot\Godot_v4.8-stable_win64_console.exe"))
    $candidates.Add((Join-Path $root "tools\godot\Godot_v4.8-stable_win64_console.exe"))
    $candidates.Add((Join-Path $root "..\..\工具\godot\Godot_v4.8-stable_win64.exe"))
    $candidates.Add((Join-Path $root "..\工具\godot\Godot_v4.8-stable_win64.exe"))
    $candidates.Add((Join-Path $root "tools\godot\Godot_v4.8-stable_win64.exe"))
    $candidates.Add("C:\Program Files\Godot\Godot_v4.8-stable_win64_console.exe")
    $candidates.Add("C:\Program Files\Godot\Godot_v4.8-stable_win64.exe")
    $candidates.Add((Join-Path $env:LOCALAPPDATA "Programs\Godot\Godot_v4.8-stable_win64_console.exe"))
    $candidates.Add((Join-Path $env:LOCALAPPDATA "Programs\Godot\Godot_v4.8-stable_win64.exe"))
    foreach ($name in @("godot", "godot4", "godot_console")) {
        $cmd = Get-Command $name -ErrorAction SilentlyContinue
        if ($cmd -and $cmd.Source) { $candidates.Add($cmd.Source) }
    }
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }
    return $null
}

$godot = Find-Godot $GodotPath
if (-not $godot) {
    Write-Host "[错误] 没找到 Godot 4.8。请安装 Godot 4.8-stable（Windows 64-bit），" -ForegroundColor Red
    Write-Host "       或设置环境变量 GODOT_EXE 指向 Godot 可执行文件，或运行：" -ForegroundColor Red
    Write-Host "       打包Windows版.bat -GodotPath 'D:\路径\Godot_v4.8-stable_win64_console.exe'" -ForegroundColor Red
    exit 2
}
$version = (& $godot --version 2>&1 | Select-Object -Last 1).ToString().Trim()
Write-Host "Godot: $godot"
Write-Host "Version: $version"
if ($version -notmatch '^4\.8\.') {
    Write-Host "[错误] 需要 Godot 4.8.x，当前为 $version。" -ForegroundColor Red
    exit 3
}

$templateDir = Join-Path $env:APPDATA "Godot\export_templates\4.8.stable"
$requiredTemplates = @("version.txt", "windows_release_x86_64.exe", "windows_release_x86_64_console.exe")
$missing = @()
foreach ($file in $requiredTemplates) {
    if (-not (Test-Path -LiteralPath (Join-Path $templateDir $file))) { $missing += $file }
}
if ($missing.Count -gt 0) {
    Write-Host "[错误] 导出模板不完整，缺少：$($missing -join ', ')" -ForegroundColor Red
    Write-Host "       模板目录应为：$templateDir" -ForegroundColor Red
    Write-Host "       请按 WINDOWS.md 的「安装导出模板」一节安装 Godot 4.8-stable Export Templates。" -ForegroundColor Red
    exit 4
}

if (-not $SkipImport) {
    Write-Step "导入资源缓存（--headless --import）"
    & $godot --headless --path $root --import
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[错误] 资源导入失败（退出码 $LASTEXITCODE）。" -ForegroundColor Red
        exit $LASTEXITCODE
    }
}

if ($RunTests) {
    Write-Step "运行无头自动化测试"
    # 测试使用隔离的 APPDATA，存档读写不碰玩家真实存档，也避免受限环境写系统目录失败。
    $savedAppData = $env:APPDATA
    $savedLocalAppData = $env:LOCALAPPDATA
    $testAppData = Join-Path $root "build\.test-appdata"
    $env:APPDATA = $testAppData
    $env:LOCALAPPDATA = Join-Path $testAppData "Local"
    New-Item -ItemType Directory -Force -Path $env:LOCALAPPDATA | Out-Null
    $tests = Get-ChildItem -LiteralPath (Join-Path $root "tests") -Filter "test_*.gd" | Sort-Object Name
    foreach ($test in $tests) {
        Write-Host "--- $($test.Name) ---"
        & $godot --headless --path $root --script ("res://tests/" + $test.Name)
        if ($LASTEXITCODE -ne 0) {
            $env:APPDATA = $savedAppData
            $env:LOCALAPPDATA = $savedLocalAppData
            Write-Host "[错误] 测试失败：$($test.Name)" -ForegroundColor Red
            exit $LASTEXITCODE
        }
    }
    $env:APPDATA = $savedAppData
    $env:LOCALAPPDATA = $savedLocalAppData
}

if (-not $ExportPath) {
    $ExportPath = Join-Path $root "build\NiShang-HouNiao.exe"
}

$buildDir = Split-Path -Parent $ExportPath
New-Item -ItemType Directory -Force -Path $buildDir | Out-Null
if (Test-Path -LiteralPath $ExportPath) {
    Remove-Item -LiteralPath $ExportPath -Force
}

Write-Step "导出 Windows release：$ExportPath"
& $godot --headless --path $root --export-release "Windows Desktop" $ExportPath
$exportExit = $LASTEXITCODE
if ($exportExit -ne 0 -or -not (Test-Path -LiteralPath $ExportPath)) {
    Write-Host "[错误] Windows 导出失败（退出码 $exportExit）。" -ForegroundColor Red
    exit 5
}
$exeInfo = Get-Item -LiteralPath $ExportPath
if ($exeInfo.Length -lt 50MB) {
    Write-Host "[错误] 导出文件异常偏小（$([math]::Round($exeInfo.Length / 1MB, 1)) MB），请检查上面的日志。" -ForegroundColor Red
    exit 6
}

# 生成可分发的便携启动脚本；APPDATA 重定向到 .appdata，存档随目录走。
$launcher = @"
@echo off
chcp 65001>nul
set "ROOT=%~dp0"
set "APPDATA=%ROOT%.appdata"
set "LOCALAPPDATA=%ROOT%.appdata\Local"
if not exist "%ROOT%.appdata\Local" mkdir "%ROOT%.appdata\Local"
start "" "%ROOT%NiShang-HouNiao.exe" %*
"@
$launcherPath = Join-Path $buildDir "启动游戏.bat"
$launcher = $launcher -replace "`r?`n", "`r`n"
Set-Content -LiteralPath $launcherPath -Value $launcher -Encoding ASCII

$readme = @"
《逆熵-候鸟》Windows 序章试玩版
================================

启动：双击「启动游戏.bat」。
存档与设置：保存在本目录的 .appdata 文件夹内（随目录一起拷贝即可带走）。
直接双击 NiShang-HouNiao.exe 也能启动，但存档会写到系统 AppData。

操作：WASD / 方向键移动，E 交互，M 全地图，Tab 线索板（部分界面内可用），Esc 设置/暂停。

更多说明见仓库中的 WINDOWS.md（启动脚本随目录分发时无需该文档）。
"@
$readme = $readme -replace "`r?`n", "`r`n"
Set-Content -LiteralPath (Join-Path $buildDir "使用说明.txt") -Value $readme -Encoding UTF8

Write-Step "完成"
Write-Host "产物：$ExportPath ($([math]::Round($exeInfo.Length / 1MB, 1)) MB)"
Write-Host "启动：$launcherPath"
Write-Host "存档：$buildDir\.appdata\Godot\app_userdata\逆熵-候鸟\prologue_save.json（使用启动脚本时）"
exit 0
