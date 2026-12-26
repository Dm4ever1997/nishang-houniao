# Windows 打包与运行指南

> 适用分支：`feature/prologue-map`  
> 引擎：**Godot 4.8-stable（Windows 64-bit，Forward+）**  
> 目标平台：Windows 10 / 11 64-bit  
> 本方案只增加 Windows 导出与启动链路，不改动任何叙事、设定、数值或游戏逻辑。

---

## 1. 三种使用方式

| 需求 | 做法 |
|---|---|
| 直接试玩 | 双击项目根目录的 [`打包Windows版.bat`](打包Windows版.bat)，完成后双击 `build\启动游戏.bat`（或根目录 [`启动游戏.bat`](启动游戏.bat)） |
| 修改工程 | 双击 [`打开工程.bat`](打开工程.bat)，用 Godot 4.8 编辑器打开 |
| 只拿成品给朋友 | 复制整个 `build\` 目录（`NiShang-HouNiao.exe` + `启动游戏.bat` + `使用说明.txt` 即可，其他自动生成文件可忽略） |

打包产物为**单文件 exe**（PCK 已内嵌），不依赖 Godot 编辑器；运行机器只需要支持 Vulkan 的显卡驱动。

---

## 2. 前置条件

1. **Godot 4.8-stable（Windows 64-bit）**
   - 官网下载：<https://godotengine.org/download/>
   - 引擎可放在任意位置；[`打包Windows版.bat`](打包Windows版.bat) 会自动在以下位置寻找：
     - 环境变量 `GODOT_EXE`
     - 项目上两级 `..\..\工具\godot\Godot_v4.8-stable_win64_console.exe`（可编辑包 `...v0.4.0\01-完整可运行Godot工程` 的当前布局）
     - 项目同级 `..\工具\godot\Godot_v4.8-stable_win64_console.exe`（旧的 `D:\DSH\逆熵\card-rogue` 克隆布局）
     - `tools\godot\`
     - `C:\Program Files\Godot\`、`%LOCALAPPDATA%\Programs\Godot\`
     - `PATH` 中的 `godot` / `godot4` / `godot_console`
   - 找不到时可显式指定：`打包Windows版.bat -GodotPath "D:\Godot\Godot_v4.8-stable_win64_console.exe"`

2. **Godot 4.8-stable 导出模板**
   - 编辑器内：`Editor → Manage Export Templates → Download and Install`（需联网）。
   - 或下载官方 `Godot_v4.8-stable_export_templates.tpz`（约 1.3 GB），解压后把其中的**文件**放进：
     ```text
     %APPDATA%\Godot\export_templates\4.8.stable\
     ```
     本项目的 Windows release 导出至少需要：
     - `version.txt`（内容为 `4.8.stable`）
     - `windows_release_x86_64.exe`
     - `windows_release_x86_64_console.exe`
   - 完整模板还含 debug 模板；只需要打 release 版时可以不带 debug 文件。

---

## 3. 一键打包

```bat
打包Windows版.bat
```

脚本会依次执行：

1. 定位并校验 Godot 4.8；
2. 校验导出模板；
3. `--headless --import` 重建资源导入缓存；
4. 用 `Windows Desktop` 预设导出到 `build\NiShang-HouNiao.exe`；
5. 在 `build\` 生成便携启动脚本 `启动游戏.bat` 与 `使用说明.txt`。

可选参数：

```bat
打包Windows版.bat -RunTests            :: 打包前先跑全部 tests/test_*.gd（测试存档隔离在 build\.test-appdata）
打包Windows版.bat -SkipImport          :: 跳过 --import（.godot 缓存已是最新时）
打包Windows版.bat -GodotPath "D:\...\Godot_v4.8-stable_win64_console.exe"
打包Windows版.bat -ExportPath "D:\输出\NiShang-HouNiao.exe"
```

> 批处理会把参数原样转给 `tools\windows\export_windows.ps1`。

### 等价的手动命令

```powershell
$godot = "D:\DSH\逆熵\工具\godot\Godot_v4.8-stable_win64_console.exe"
Set-Location "D:\DSH\逆熵\逆熵-候鸟-全套可编辑工程与资料包-v0.4.0\01-完整可运行Godot工程"

& $godot --headless --path . --import
& $godot --headless --path . --export-release "Windows Desktop" "build\NiShang-HouNiao.exe"
```

---

## 4. 导出预设说明

[`export_presets.cfg`](export_presets.cfg) 已随仓库入库（原 `.gitignore` 忽略了它，现已取消忽略），预设名固定为 `Windows Desktop`：

| 项目 | 值 |
|---|---|
| 输出 | `build/NiShang-HouNiao.exe` |
| 架构 / 格式 | x86_64；PCK 内嵌 |
| 纹理 | S3TC/BPTC（Windows 桌面） |
| 排除内容 | `tests/*`、`tools/*`、`docs/*`、`build/*`、`HANDOFF.md`、`README.md`、`WINDOWS.md` |
| 图标 | [`assets/branding/app_icon.ico`](assets/branding/app_icon.ico)（由 `app_icon.png` 生成的多尺寸 ico） |
| 产品名 / 版本 | `逆熵-候鸟` / `0.1.0` |

> 图标与版本信息写入 exe 需要 Godot 的 rcedit 支持；若本机网络/设置无法取得 rcedit，导出仍会成功，只是 exe 使用默认图标和模板版本信息。

---

## 5. 启动与存档

- **便携启动（推荐）**：`启动游戏.bat` 会把 `APPDATA` / `LOCALAPPDATA` 重定向到 `build\.appdata\`，存档与设置随文件夹走。  
  存档：`build\.appdata\Godot\app_userdata\逆熵-候鸟\prologue_save.json`
- **直接双击 `NiShang-HouNiao.exe`**：同样可运行，但存档走系统目录 `%APPDATA%\Godot\app_userdata\逆熵-候鸟\prologue_save.json`。
- 两种方式写的是同一份存档格式；切换方式时如需保留进度，把 `prologue_save.json` 拷过去即可。

### 零侵入阶段跳转

在启动前设置环境变量即可直达指定画面（详见 [`HANDOFF.md`](HANDOFF.md) §3.2）：

```bat
set CARD_ROGUE_PROLOGUE_STAGE=title
build\启动游戏.bat
```

可用值见 HANDOFF · §3.2（如 `title`、`battle_vfx_showcase`、`p1`、`p4_shop`、`p5_terminal`、`p6_boss`、`world_map`、`ending`）。

---

## 6. 验证清单

```powershell
# 15 套无头自动化测试（逐套执行，任一失败退出码非 0）
$godot = "D:\DSH\逆熵\工具\godot\Godot_v4.8-stable_win64_console.exe"
Get-ChildItem tests\test_*.gd | Sort-Object Name | ForEach-Object {
  Write-Host "=== $($_.Name) ==="
  & $godot --headless --path . --script ("res://tests/" + $_.Name)
  if ($LASTEXITCODE -ne 0) { exit 1 }
}
```

导出后至少确认：

1. `build\NiShang-HouNiao.exe` 存在且体积正常（含全量语音/新地图与新卡图后约 406 MB）；
2. 双击 `build\启动游戏.bat` 能进入标题页；
3. 新游戏 → P1 可移动、可交互；`Esc` 设置可开；窗口缩放/全屏正常；
4. 退出后 `build\.appdata\Godot\app_userdata\逆熵-候鸟\prologue_save.json` 在自动存档点出现。

### 本次落地验证（2026-12-24）

| 检查 | 结果 |
|---|---|
| 引擎 | `4.8.stable.official.6b1d9928d` |
| 资源导入 | `--headless --import` 退出码 0（语音、动态漫、线索图标、纸纹已导入） |
| 21 套无头测试 | **3,364 passed / 0 failed**（存档类测试使用 `build\.test-appdata` 隔离；含强制引导与命名显示、第一章 S1–S5、BOSS 播种机两阶段、电磁系统与元素树、资源采集/工作台、星图金星解锁、第二章开场 18 分镜 / 26 句、卡牌位移/AOE/控制新测试） |
| release 导出 | `Windows Desktop` 预设成功，`NiShang-HouNiao.exe` ≈ 406 MB，PCK 内嵌 |
| exe 版本信息 | 产品名 `逆熵-候鸟`、描述 `《逆熵-候鸟》Windows 版`、版本 `0.1.0`，图标为 `app_icon.ico` |
| 启动冒烟 | 通过根目录 `启动游戏.bat --headless --quit-after 180` 启动，退出码 0；`build\.appdata\Godot\app_userdata\逆熵-候鸟\logs\godot.log` 正常生成 |

> 说明：本次验证环境对 Godot 写入系统 `%APPDATA%` 有限制，因此打包脚本把导出临时目录固定到 `build\.godot-temp`、测试存档固定到 `build\.test-appdata`、运行存档通过启动脚本固定到 `build\.appdata`。这些都是项目内路径，不影响普通 Windows 机器直接运行 exe。

---

## 7. 常见问题

| 现象 | 处理 |
|---|---|
| 脚本提示「导出模板不完整」 | 按 §2 安装 4.8.stable 模板；确认 `version.txt` 内容是 `4.8.stable` |
| 启动时黑屏/闪退 | 确认显卡驱动支持 Vulkan；可尝试在 Godot 4.8 中用 Forward+ 渲染器导出，或更新显卡驱动 |
| 杀毒软件误报 | Godot 导出的未签名 exe 偶有误报；这是未做代码签名的已知限制，可将 `build\` 加入信任区，正式发行需做签名 |
| 中文路径/中文名 | 本机中文路径（旧克隆与当前嵌套工程包）已验证可导入、导出、启动；仍建议成品目录避免过长的中文路径 |
| exe 图标还是 Godot 默认图标 | 导出时 rcedit 未生效，安装/配置 rcedit 后重新导出（见 §4 说明） |

---

## 8. 与 macOS 的差异

- 本方案**没有**改动 `project.godot` 的主场景、渲染器、分辨率、字体或任何 `.gd`/`.tres` 资源；
- `WindowFit` 的窗口自适应在 Windows 下同样生效，不需要平台分支；
- macOS 的 `.app` / `.icns` / 公证流程未受影响，原 `HANDOFF.md` 的 macOS 命令仍然有效；
- Windows 导出时排除 `docs/` 与测试脚本；`tests/test_prologue_vfx_bgm_brand.gd` 对 `.icns` 的断言只在工程测试时执行，不影响成品。

---

## 9. 移交备注

- 预设、ico、Windows 脚本、本指南已纳入版本控制；`build/` 仍是 `.gitignore` 忽略目录，exe 产物不随仓库提交（单文件约 200 MB）。
- 若朋友要在 macOS 上使用：`export_presets.cfg` 中只新增了 Windows 预设，不影响他原有的 macOS 本地构建；他 pull 后无需重新生成预设。
- 需同步给朋友的改动清单：`export_presets.cfg`、`.gitignore`、`.gitattributes`、`assets/branding/app_icon.ico`、`启动游戏.bat`、`打包Windows版.bat`、`打开工程.bat`、`tools/windows/export_windows.ps1`、`WINDOWS.md`、`README.md`、`HANDOFF.md`。
