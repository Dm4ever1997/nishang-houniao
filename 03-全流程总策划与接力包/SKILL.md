---
name: nishang-houniao-future-chapters
description: 接手《逆熵：候鸟》第 2 章金星到终章归巢的全流程开发。用于需要继续做后续章节、加 3 个新元素/卡牌/天气、制做章节数据/场景/谜题/Boss，或按本包设定生成图/配音/音乐的会话。
---

# 《逆熵：候鸟》后续章节全流程 · 工作技能

你是接手开发者/美术/写作。本技能从**序章 + 第一章火星 S1–S5 已完成**的基线开始，做到终章。**先读本文件全部，再读路标文件，再动手**；不要凭记忆/旧稿做事。

## 0. 路线图（必须遵守）

- 星球表（锁死）：1 火星(完成) → **2 金星(气压) → 3 比邻星 b(辐射) → 4 Tau Ceti e → 5 蒂加登星 b → 6 TRAPPIST-1e → 7 LHS 1140 b → 8 TOI-700 d → 9 K2-18b(生化) → 10 Kepler-186f → 11 Kepler-442b → 12 Kepler-452b → 13 地球(回航) → 终章 第 13 颗虚构「归巢」**。
- 元素：现有 4 系（动能/热能/重力/电磁）+ 新增 3 系（气压/辐射/生化）；第 9 章后七系齐全；不新增第 8 元素；不加稳定度条。
- **不使用卫星**：木卫二/海卫一/土卫六/土卫一/土卫二不候选、不章节、不出图。太阳系内只有人工“木星轨道导航站”“太阳系外缘节点”。
- 旧线作废：不要“先遣队/第一批/凡恩是受害者/管理局先遣队/哈尔登·沃斯”。凡恩不是纯恶人；417 不是天选之子；不新增常驻人类同伴。
- 命名/现有角色：不新增常驻人类；不改 417/418 关系、默认名、年龄；不重命名老陈/托马/伊内斯/苗岚/7/312/凡恩。
- 真相：外方(井主)跨星系、不在太阳系、在第 12 颗相遇；交易=凡恩用其余 11 人换权力/地位/永生；穹顶/夜城/新历元年/换体/定期探索队/312（顾长明）逃回被杀/第 13 颗「归巢」。**第 12 章前不得在玩家文本中出现外方/井主/交易/换体/第 13 颗坐标**（第 8 章首次提“13 颗被删”，第 11 章首次提“井”，第 12 章全揭，第 13 章凡恩当面承认+坐标）。隐藏剧透检查：`tests/test_prologue_data.gd` 的禁词表；第 12 章实现时要做“按章节豁免”。不要偷偷改测试。

## 1. 动工前读这些（相对本包）

1. `01-MASTER-ARC.md`（全文）
2. `02-CHAPTERS/CH02-VENUS.md`（当前开工章；之后 CH03..CH14）
3. `03-SYSTEMS/IMPLEMENTATION_ROADMAP.md`（工程规则/测试/命令）
4. `03-SYSTEMS/ELEMENTS_AND_CARDS.md`（7 元素/50 卡/天气/模块/EP）
5. `06-设定集/00-图集索引.md` + `06-设定集/gallery.html` + `06-设定集/05-美术规范.md`
6. `03-SYSTEMS/VOICE_API.md` + `03-SYSTEMS/MUSIC.md`
7. 现有工程：`01-完整可运行Godot工程/` 的 `HANDOFF.md`、`docs/TWELVE_PLANETS_V1_0.md`、`docs/SEVEN_ELEMENTS_PLAN_V1_0.md`、`docs/OUTSIDER_TRUTH_V1_0.md`、`docs/NIGHT_CITY_ORIGIN_V1_0.md`、`docs/TUTORIAL_OVERLAY_V1_0.md`、`docs/PROLOGUE_SPEC_V1_1.md`

## 2. 现状事实（别假设）

- 已完成：序章《断光》P1–P6 + 火星《赤沙》S1–S5（电磁、元素树、采集/工作台、S4 留下/启程、S5 启程+章末）。21 套测试 3,364 断言全过（2026-12-26）。
- 数据/代码：`01-完整可运行Godot工程`，Godot 4.8；三层 `src/core`/`src/prologue`/`src/ui`；`data/*.json`；主场景 `res://src/prologue/scenes/prologue_main.tscn`；`PrologueData.REQUIRED_FILES`。
- 现有元素/卡：4 元素、58 卡、8 天气、8 超频、17 模块、13 敌人；都已是数据驱动，别硬编码 id 分支。
- 本包的图/音乐/配音：设定图已生成（59+14+13+6 等）；新音乐/新配音**未生成**（只有计划）；图集是概念参考，不是最终游戏底图。

## 3. 开工顺序（必须按）

1. **基础系统**：`elements.json` 加 pressure/radiation/biochemical（trait/phase_shift/颜色/id）；元素栏扩到 7（键 1–7）；`pollution` 状态（回合末无视护盾/机械减半/裂变引爆）、吸血 `lifesteal_pct`、窒息复用 `weaken`、气压击退/拉近加成；`weathers.json` 加新天气；`modules.json` 加 `ep_max_bonus` 并在 `BattleEngine.create_battle` 累加；新增卡表。
2. **第 2 章金星做垂直切片**：`CH02-VENUS.md` 两个区域 + 气压 8 卡 + 三阀谜题 + 旧锚 A-1 两阶段 + 3 张图 + 6 格漫画 + 35–50 条配音 + `venus_ambient`。作者验收。
3. CH03→CH14 顺序复制模板；每章先最小可玩（区域/战斗/谜题/Boss/S4），再补图/配音/漫画/音乐/测试。**不要跳过测试。**

## 4. 每章必须交的东西（DoD）

- 数据：2 个探索区域（降落+旧站/深处）；1 个主谜题；2 场强制战（1 普通 1 Boss，Boss ≥2 阶段）；1 场可选；新卡 3 张（新元素章 8 张）；312 记忆段；S4 宜居度 + 留下/启程；解锁下一站。
- 代码：区域/场景、hotspot、谜题 modal、Boss action/phase、奖励/flag、星图/入口、存档。
- 测试：新增 `tests/test_prologue_<chapter>.gd`，跑到旧 21 套全过 + 新章；`HANDOFF` 的测试列表更新；不要改旧章节断言来绕过 bug。
- 美术：该章 3 张概念照 + 星球设定图；新的敌人/Boss/卡图/icon；`06-设定集` 索引登记。**不要用概念照当 3/4 俯视底图**。
- 音频：环境曲（按 `MUSIC.md`）；35–60 条新配音（`VOICE_API.md`）；必要时新 sfx。
- 动态漫：仅 MASTER §9.1 指定的章节必做；其他章用静态档案卡+418 语音。
- 每章 S4 不能把玩家的“留下”写成永久死路；主线必须能“启程”。

## 5. 指挥与写作用的硬规则

- 玩家可见文本保留 `{hero}`/`{guide}` 占位，不要硬编码默认名“江渡/苏未晞”。
- `data/prologue/` 中 `先遣队/第一批/哈尔登/沃斯/名单受害者/外星人/外星文明/圈养` 是禁词；mainline 对白禁 `牧者/外方/保留地`。第 12 章首次揭示时，必须同时修改测试的“按章节豁免”，并在文档写明；其他章节不得偷跑。
- 不写死年份 368/372/392/“三十年前/六年前”旧稿；使用新历 398（序章/火星）→ 404（终章）；417/418 17→23 岁；7 19→25；老陈 60→66。
- 数值 ×100 整数、50 的倍数；伤害/HP/盾都为 50 倍数；不要 1 点伤害这种。
- 章节奖励 flag 用 p_state.set_flag/record_battle_result；存档/读档必须保持；`new_game` 别把新章 flag 带进旧档。
- 不要 push 到原作者仓库（Dm4ever1997/card-rogue）——无权限；用你自己的分支/仓库或让作者合并。

## 6. 怎么跑

```powershell
$PROJ = "01-完整可运行Godot工程"         # 相对本包
$GODOT = "D:\DSH\逆熵\工具\godot\Godot_v4.8-stable_win64_console.exe"
$env:APPDATA="$PROJ\build\.test-appdata-xxx"; $env:LOCALAPPDATA="$env:APPDATA\Local"
New-Item -ItemType Directory -Force "$env:LOCALAPPDATA"
& $GODOT --headless --path $PROJ --import
& $GODOT --headless --path $PROJ --script res://tests/test_prologue_data.gd
```
- 现有测试清单/命令见 `01-完整可运行Godot工程/HANDOFF.md`（21 套）；新增后把测试名加进去。
- 导出/打包见 `01-完整可运行Godot工程/tools/windows/export_windows.ps1`、`WINDOWS.md`；不要把 build 目录/API key 提交。

## 7. 图/音频/音乐/API

- 生图：Ark（`doubao-seedream-5-5-261028`，2K）；用 `06-设定集/tools/ART_JOBS.json` 的 prompt；已有角色必须带参考图（`ref`）；规范见 `06-设定集/05-美术规范.md`。key 向作者要，不写进仓库。
- 配音：BreezeBlue TTS（`https://api.breeze.blue/v1/text-to-speech/{voice_id}/stream?output_format=mp3`，`xi-api-key`）+ edge-tts + ffmpeg；生成器 `tools/voice/generate_voice_breeze.py`；清单 `data/prologue/voice_manifest.json`。417/418/旁白/凡恩四个独占音色，7=云希；新章 35–60 条。key 不要入库。
- 音乐：`03-SYSTEMS/MUSIC.md` 的 12 环境+2主题；现有 3 曲保留；无新曲时 `planet_ambient` 占位，但第 2/3/9/12 章必须有专属循环。
- 动态漫：复用 `PrologueComicPlayer`；MASTER §9.1 的 6 段必做，每段 6–12 格；照片不等于漫画格。

## 8. 每步自检

- 数据校验：`PrologueData`/GameData 能加载；`REQUIRED_FILES` 同步；`--import` 成功。
- 战斗：Boss 两阶段；没有“必须某张卡才能过”的死锁；新元素/卡/天气/状态不破坏旧 4 系。
- 文本：禁词/剧透边界/占位符/年份/年龄正确。
- 图：无卫星/无金星太阳/无文字/无热气球；人设脸不跑。
- 音频：417/418 音色不混；缺音有 fallback；新曲不压语音。
- Git：只提交自己的章节文件，不要提交 `build/`、`.godot/`、API key、`.env`。

## 9. 若遇到不确定

参照顺序：`01-MASTER-ARC.md` → `02-CHAPTERS/` → `03-SYSTEMS/` → `04-DOCS/`（现有设定/doc 副本）→ 问作者。**不要**用旧“木卫二/海卫一/先遣队/凡恩受害者”线补齐；不要擅自改星球表、元素表、结局；不要把“第 13 颗”当真实星表星球。
