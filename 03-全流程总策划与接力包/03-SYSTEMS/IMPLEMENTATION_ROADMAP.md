# 系统 · 实现路线图 / 接手者开工清单（v1.0）

> 本文件是“先做什么、怎么做不踩雷”的工程指南。只讲工程，不重复剧情（剧情见 `01-MASTER-ARC.md`/`02-CHAPTERS/`）。
> 起点：`feature/prologue-map` 的当前 HEAD（2026-12-26：21 套测试 3,364 passed，序章 + 火星 S1–S5 已完成）。

## 1. 当前可运行的基线

- 主场景 `res://src/prologue/scenes/prologue_main.tscn`；逻辑 1280×720；探索 1920×1080 3/4 俯视；战斗 2D 6×3（tile=y*6+x，玩家初始 tile 7）。
- 三层：`src/core/`（纯确定性战斗核）、`src/prologue/`（运行时）、`src/ui/`（战斗界面）；`data/` JSON 驱动；`tests/` SceneTree Runner。
- 已实现 4 元素/58 卡/8 天气/8 超频/17 模块/13 敌人；`data/prologue/` 目录：config/areas/dialogues/events/clues/synth/battles/skills/crafting/voice_manifest/star_worlds…
- `PrologueData.REQUIRED_FILES` 是强校验：**新增文件必须加进 REQUIRED_FILES 与 `build_prologue_data`，否则测试会失败**。若新章节数据放 `data/prologue/` 下新文件，先查看 `src/prologue/state/prologue_data.gd` 的加载/校验；不要绕过。
- 现有测试：21 套/3,364 断言；`test_prologue_data`（642）、`test_prologue_scenes_and_ui`（222）、`test_prologue_worldmap_and_portals`（231）等。设置 `$env:APPDATA`/`$env:LOCALAPPDATA` 到 `build\.test-appdata-*` 隔离存档。
- 命令：`$godot = D:\DSH\逆熵\工具\godot\Godot_v4.8-stable_win64_console.exe`；测试 `& $godot --headless --path <工程> --script res://tests/<test>.gd`；导入 `--import`。

## 2. 第一步：新元素系统（第 2 章之前）

1. `data/elements.json` 加 `pressure`/`radiation`/`biochemical`；填 `trait`/`phase_shift`/`power_coef_pct`/`color`/`identity`；显示名用中文；给 `data/elements.json` 的颜色（气压建议黄铜 `#E0B04A`，辐射建议毒绿 `#B7E34A`，生化建议暗红/紫 `#C05A8B`——可与 UI 调）。
2. 元素栏 UI：`src/ui/element_shift_console.gd` 现有 4 个键位；扩到 7（两行或紧凑），键 1–7；保持“未解锁不可切”。战斗核心的 `element_order` 应来自 `gd.element_order`（GameData 读 elements.json）；检查测试对元素顺序/键位的断言。
3. 新状态：`pollution`（辐射）、吸血（生化 `lifesteal_pct`）、窒息（复用 `weaken`）。`battle_engine.gd` 的 damage/status 结算要加：污染回合末伤害（无视护盾；机械减半）、裂变引爆、吸血、`pressure` 的击退/拉近加成；**不要改变现有 4 元素的默认行为**。
4. 新卡按 `ELEMENTS_AND_CARDS.md` 加；`cards.json` 的字段必须与现有卡片一致（`ops`/`scope`/`element`/`cost`/`needs_target`/`desc`...）；如果是元素专属牌，需在 `targeting` 时能选合法目标；形态牌/元素牌的 `by_element` 逻辑别忘。
5. 新天气按 `ELEMENTS_AND_CARDS.md` 加 `weathers.json` + `overclocks` + `zone_pools`；`overload_per_play`/`shift_ep_cost_override` 等字段与现有天气结构一致。加 `weather_astrolabe` 图标；`run_config` 的天气池如何引用要看 `data/encounters.json`/`weathers.json` 的 `zone_pools`。
6. 模块 `ep_max_bonus`：`BattleEngine.create_battle` 加 `for mid in module_ids: if module.ep_max_bonus: st.ep_max += ...`；`modules.json` 给字段；迁移 `entropy_expander`。**不要**新加硬编码 id 分支；奖励模块通过 `claim_reward...`/flags 触发。
7. 第 3/6/9/12 章结束分别发 `phase_battery`/`resonance_capacitor`/`bio_reactor`/`phase_sink`；如果现在是“章节结束对话给模块”的机制，复用 `battles.json` reward_modules 或 `claim_reward_once`，**不要直接改存档字段**。奖励 flag 必须有断言。

## 3. 第二步：章节数据/场景模板（以金星为垂直切片）

- 新区域：`src/prologue/world/area_venus_*.gd` 继承 `PrologueAreaBase`；`build_area`/`_build_area_entities`/`_build_area_collisions`/`refresh_visual_state`；`data/prologue/areas.json` 加 `venue`/`area`/hotspot 表；场景 `.tscn` 在 `src/prologue/scenes/areas/`；`PrologueMain.AREA_SCENES` 加新 id；`_enter_gameplay_area` 的新章节入口逻辑（从 `m5_complete` / `venus` 等 flag 引导）。
- 热点类型：`clue_object`/`event_anchor`/`npc`/`story_battle`/`optional_battle`/`supply_shelf`/`shop`/`puzzle_*`/`mars_*` 之外，新章建议复用通用类型，特殊类型在 `_handle_hotspot` 加分支。**不要用 `mars_*` 前缀装别的星球**；命名用 `venus_*`/`k218b_*`。
- 套路：`venue` 数据 + 对白 JSON + 任务目标（`_compute_objective_text`）+ 事件/线索（`clues.json`/`events.json`/`synth.json` 是序章 12 线索/4 结论的结构；全作可以把新章线索放 `data/prologue/` 的新文件或扩充，但必须检查 `PrologueData` 的生命周期与测试）。312 记忆碎片建议**放进 `dialogues.json` 的 nodes（`give_clues`/flags 或用 `clue_object` 类型）**，别用独立系统。
- 谜题：优先复用 `PrologueTerminalPuzzle`/`PrologueWiringPuzzle` 的“点击/接线/三档”交互体裁，或新写一个轻量 modal；**不要把谜题做成必须用某种卡才会过的战斗**（会卡死无卡池玩家）。每个谜题都要有“重试/不锁死”。
- S4 留下来/启程：沿用火星 `d_m4_decide`/`leave`/`stay` 的写法；留下只给短结局卡，不阻塞；启程设置章节完成 flag + 解锁下一站（`star_worlds`/星图）。第 2 章起每章必须有“S4 结束并解锁下一站”的 flag，存档验证。
- 章节结束的章节标题/星图/字幕：`PrologueChapterEndOverlay` 复用；若每章都用“章末黑屏字幕”，文案见各章文件。
- 3 张图：不要直接塞进游戏内场景当 1920×1080 俯视底图（视角不同）；先作为加载/档案卡/图集。真正做场景底图要按 3/4 俯视另画。

## 4. 第三步：测试与禁词

- 新章节：新建 `tests/test_prologue_<chapter>.gd`（要求：加载数据、区域/热点、元素/卡牌、谜题、Boss、S4、存档/读档），并加进 HANDOFF 的 21→N 套列表；全量回归。
- 现有 `test_prologue_data.gd` 的禁词表：`先遣队/第一批/哈尔登/沃斯/名单受害者/外星人/外星文明/圈养`；mainline 对白禁 `牧者/外方/保留地`。**在 `data/prologue/` 里加新章节内容时，1–11 章仍应遵守；第 12 章要首次出现“井主/外方”等真相，必须同时修改测试的“按章节豁免”或把第 12 章文本移出 `data/prologue/`**。别悄悄改测试以期通过；要在 HANDOFF 写明放宽了哪个词/哪章。
- 剧透边界：`PROLOGUE_SPEC_V1_1` 的 P1–P6 不揭示；新章节可以揭示，但要按 MASTER §7 的揭示时点（第 8 章提“13 颗被删”，第 11 章提“井”，第 12 章全揭，第 13 章凡恩亲口承认/坐标）。测试里可以加“第 8 章文本不含坐标/井主说明”这样的断言。
- 不要改已有 417/418 命名、ages、默认名、语音编号规则；不要让新数据覆盖旧键。
- 双档 100 场模拟（`src/sim/sim_runner.gd`）每章新卡/新敌人/新 Boss 都需要跑；Boss 不能“只能靠某一张卡过”；新手卡池（只带基础 4 系）要有次优或环境解。

## 5. 第四步：语音 / 美术 / 音乐 / 漫画

- 语音：按 `VOICE_API.md`；新章节 35–60 条；`voice_manifest` 同步；导入后测试。
- 美术：按 `ART_PIPELINE.md`；每章 3 张+星球设定；每章新敌/Boss/卡图/元素 icon；不要把概念图当游戏底图，除非已按 3/4 俯视重画。
- 音乐：按 `MUSIC.md`；每章 ambient 落 `PrologueAudio` 区域映射。
- 动态漫：按 `MASTER-ARC §9.1` 的 6 章做；复用 `PrologueComicPlayer`；每格一个 image+一句旁白；不新做播放器。`comic` 数据里 `comic_id`/节点/voice 的现有 schema 要遵守（查 `data/prologue/comics*.json`/`PrologueData`）。

## 6. “先别看第 13 颗”的红线（写作者/程序员都适用）

- 第 2–7 章：不出现“第 13 颗”“井主/外方/交易/换体”等词或等价物（可以写“牧场”“名单是交货单”，但不要出现会破案的词）。
- 第 8–11 章：首次出现“第 13 颗被抹掉”；第 11 章首次出现“井”，但不解释“井主=外星/交易/换体”。
- 第 12 章：首次完整揭示井主、交易、永生/换体、初航队、312（顾长明）身份；第 13 颗只给“静区/被删”线索，不给坐标。
- 第 13 章：凡恩当面承认、312 真名、接收层关闭，第 13 颗坐标/名字「归巢」。
- 终章：迁徙/守巢者/结局；不新增坏结局分支。
- 写进玩家可读文本前先对照此表；写进开发者文档（本包）可全写。

## 7. 接手前需要作者提供/确认

1. 第 2 章及后续的 Art key / Breeze key / Ark key 的额度和授权（不要写进仓库）。
2. 第 13 颗名「归巢」是否保留；`Kepler-452b` 的第 3 阶段/井主是否只做投影（本方案：是）。
3. 第 13 章凡恩的下场（本方案：活着看到太阳/退位，不洗白不鞭尸；由作者最终定）。
4. 第 13 颗/终章是否要额外 1 张“归巢星球设定图”（本包已用现有概念图占位）。
5. 每章是否要保留“留下=短结局卡”（本方案：保留，主线必须启程）。

## 8. 验收标准（整个后续）

- 能把序章→火星→金星→…→回地球→归巢完整跑完；每章 S0→S4 有数据/场景/战斗/谜题/对话/配音；每章至少 3 张设定照片 + 1 张星球设定；14 个主要人物/实体设定图齐全；6 段动态漫与 12+ 新音乐有清单与接入；全量测试（含新章）通过；文档/图集/语音/音乐授权/密钥管理完整。
