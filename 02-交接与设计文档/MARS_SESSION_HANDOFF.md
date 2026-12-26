# 交接给会话「逆熵-火星（赤沙）」· 2026-12-25 最新

> 这是给新会话 **「逆熵-火星（赤沙）」** 的开工交接（已更新到 S3 完成）。  
> 唯一工作工程：`D:\DSH\逆熵\逆熵-候鸟-全套可编辑工程与资料包-v0.4.0\01-完整可运行Godot工程`（下称 01 / PROJ）。  
> 先读：本文件 → `docs/CHAPTER2_MARS_PLAN.md`（§0.2–§0.5 已落地清单）→ `docs/MARS_PREHISTORY_V1_0.md` → `docs/CHAPTER2_ELEMENT_PROPOSAL.md` → `HANDOFF.md` 的 §1.5 与 §4。

## 1. 已经做完的（2026-12-25，本会话 / 已本地提交）

- **第一章显示名**：`第一章 · 赤沙`。
- **S1 乌托邦平原**（提交 `9a2c5dd`）：`m1_utopia` 区域/场景；三处元素修复（起落架=重力 / 进气口=动能 / 冰层=热能）；7 的旧天线『播种继续』；`M1-01` 两台清扫机；低重力空格跳跃；28 句配音。
- **电磁系统 + 火星天气**（提交 `d652b70`）：第 4 元素 `electromagnetic`（强起电：电荷最多 4 层、每层 +30% 电磁伤害；相变「放电」150×层数）；5 张电磁卡（静电针/磁盾/电弧穿刺/电磁脉冲炮/磁砂护盾）；12 张形态牌电磁分支；4 元素切换栏（键 1–4）；`mars_pool`、`duststorm`、`dust_apocalypse`；沙暴战斗变体（每 3 回合视距归零，远程攻击牌失效，`magnet_goggles` 免疫）；`locked_elements`。
- **S2 水手谷 · 阿瑞斯-1**（提交 `11285ca`）：`m2_valles` —— 气闸、园丁（旧环境控制主机，新立绘 + 慢音色）、前哨日志、温室、深空勘探简报、维护机 `M2-01`（`mars_maintenance`，4000/1000，弱电磁抗热能，沙暴 + mars_pool）、电磁线圈解锁电磁（`m2_em_unlocked`，未解锁前禁切）、`M2-08` 收尾与 `M2-09` 去冰盖出口；45 句配音。
- **S3 北极冰盖 + 播种机 A-7**：`m3_polar` —— 冰桥（重力）、钻井平台电梯（7/托马/老陈）、冰下湖（苗岚）、BOSS `boss_mars_seeder`（18000/3000，弱电磁+热能，抗动能；一阶段钻头冲击 1800 / 释放维护机 1000 / 装甲回充；HP≤60% 阶段二：钻头全速 2400 无视盾 / 电磁脉冲 900 + 瘫痪电磁 2 回合 / 沙暴泵，沙暴周期 3→2，第 10 回合起每回合自爆 800 无视盾）、平台喇叭收尾；30 句配音。
- **S4 决定 / S5 启程**（最新提交）：`m2_valles` 的 `M2-10` 前哨结算台（「人类在此长期生存：23%」→ 留下/启程 二选一 → 312 号工程 / 不是唯一一艘 / 木星轨道 / 十二颗）与 `M2-11` 登舰（`d_m5_k7` → 章末黑屏字幕 `PrologueChapterEndOverlay`「新历 398 年，冬。离开火星。船上七个人。下一站：金星。」）→ `m5_complete` + `chapter1_done`；星图加金星（`m5_complete` 解锁）；42 句配音。
- **电磁元素树（6 节点）+ 资源采集与工作台**（最新提交）：`data/prologue/skills.json`（静电感度 2 → 绝缘 / 磁偏转 / 场感知 3 → 静电链 5 → 脉冲炮 8，前置约束，合计 24 点）；`data/prologue/crafting.json`（5 资源 + 3 配方）；`T` 键技能树 UI `PrologueSkillTreeModal`（`src/prologue/ui/prologue_skill_tree_modal.gd`）；`M2-12` 前哨工作台 `PrologueCraftingModal`（`src/prologue/ui/prologue_crafting_modal.gd`）；采集点 S1 `M1-09..11`、S2 `M2-13..16`、S3 `M3-06..10`；科技点来自 `M1-01`+5 / `M2-01`+8 / `M3-01`+12。
- **测试**：**21 套 3,364 passed / 0 failed**（含 2026-12-26 新增 `test_prologue_tutorials.gd` 48；新增 `test_prologue_mars_s1.gd` 67、`test_prologue_mars_s2.gd` 47、`test_prologue_mars_s3.gd` 67、`test_prologue_mars_s4_s5.gd` 36、`test_prologue_mars_skills.gd` 51、`test_prologue_mars_crafting.gd` 56）。
- **作者已确认**：保留第 4 元素「电磁」，做成火星的“静电 / 磁砂”；**不新增稳定度条**，沿用现有过载。
- **长线真相 / 前史口径（2026-12-25 晚 作者完整口径，S2/S4 台词已改并重录）**：不写 368/372/392 年、不写“管理局先遣队”；**凡恩第一批第一站火星** → 虫洞跃迁走完 12 颗 → **第 12 颗遇到外方（相位井）、献祭其余十一人** → 终止探索回地球谎称失败 → 外方穹顶罩地球、凡恩建夜城加冕（新历元年）、靠相位迁移换体（各任“王”都是他）→ 按约定**定期派出“星球探索队”（祭品）** → 上一批探索队唯一逃回的 **312** 知道交易、想公开，被凡恩抢先杀死（全游戏暗线，结局凡恩承认）→ **417 一行不是“第二批”**，比正常间隔提前到达（园丁「……这一次，还没到时间啊。」）→ 主角走完 12 颗发现秘密、回地球打凡恩与外方、得到**第 13 颗**。**阿瑞斯-1 的十二人是后来某次探索队/祭品，不是凡恩第一批。** 详见 `OUTSIDER_TRUTH_V1_0.md`、`MARS_PREHISTORY_V1_0.md` v2.0。

## 2. 下一步（剩余内容）

> S4 决定与 S5 启程已落地（见 §1 与 `CHAPTER2_MARS_PLAN.md` §0.6）。以下只列**还没做**的。

### 其它未做（目标要求项已全部落地；以下是可选加强）
- **电磁树剩余 4 节点**（线圈场 / 电磁牵引 / 过载 / 磁暴；设计稿说明“随后续星球补”）；现有 6 节点已落地。
- **火星专属全图 / 小地图分块**（当前 M 键在火星是 toast 提示，星图可用）；S1 低重力跳跃只做表现、未接岩架高低差；流沙/冰面（移动 ±1 格）未做。
- **第二章金星** 尚未开始；`m5_complete` / `chapter1_done` 旗标与金星已就绪。
- 采集动画、采集点专用美术（当前是 POI 标记 + 现有道具图）。
- 前哨工作台 UI 无「制作完成」音效/toast（只刷新面板）；可后续加。
- 稳定度条：按作者 2026-12-25 确认**不做**（沿用现有 0–100% 过载/过驱动）。

### S4/S5 的 UI/流程注意点（后续改这里）
- `m2_valles`：`M2-10`（`mars_decide`，S3 完成后显示）→ `_play_dialogue_id("d_m4_decide")`；选择 `stay`/`leave` → `_on_dialogue_finished` 分支 → `d_m4_stay` / `d_m4_leave` → `d_m4_after` → `m4_s4_complete`。
- `m2_valles`：`M2-11`（`mars_launch`，S4 完成后显示）→ `d_m5_k7` → `m5_complete` + `chapter1_done` → `_open_chapter_end_overlay()`（`PrologueChapterEndOverlay`，`src/prologue/ui/chapter_end_overlay.gd`）。
- 星图解锁：`star_map.set_unlocked_flags({"chapter1_done": true, "m5_complete": p_state.is_flag_true("m5_complete")})` 在 `_on_star_map_requested()` 注入；`_world_unlocked` 支持任意 flag；`star_worlds.json` 有 `venus`（`unlocked_by: m5_complete`）。
- 火星里关闭星图不会再弹夜城 6 区图（`_on_star_map_closed` 有火星分支）。
- 章末 overlay 的「返回标题」信号连到 `_on_chapter_end_return_title`；`show_title()` 也会隐藏它。
- 待作者确认：`MARS_PREHISTORY_V1_0.md` v2.0 的剩余待定项（第 13 颗名称/坐标、外方战斗形态、阿瑞斯-1 十二人下落、417 为何提前、312 线索节奏）；`mars_prelude` 里 7 的“三十年前”已在 S1 改为“很久以前”并重录。

## 3. 关键文件 / 接入点

- 主场景：`src/prologue/scenes/prologue_main.gd`：
  - `AREA_SCENES`（含 `m1_utopia` / `m2_valles` / `m3_polar`）
  - `_enter_gameplay_area` 首次进入对白（`m1_intro_shown` / `m2_intro_shown` / `m3_intro_shown`）
  - `_handle_hotspot`：`mars_repair` / `mars_battle` / `mars_finish` / `mars_airlock` / `mars_gardener` / `mars_log` / `mars_unlock_em` / `mars_s2_finish` / `mars_elevator` / `mars_s3_finish`
  - `_on_dialogue_finished`：`_pending_mars_repair`（按 `area_prefix` 写 `{m1,m3}_<kind>_fixed`）、`d_m2_airlock` / `d_m2_s2_end` / `d_m3_elevator` / `d_m3_s3_end` 的旗标
  - `_post_dialogue_action`：`m2_after_gardener` / `m2_unlock_em`
  - `_compute_objective_text`：`m1_utopia` / `m2_valles` / `m3_polar` 目标链
  - `apply_stage_preset`：`mars_s1` / `mars_s1_battle` / `mars_s2` / `mars_s2_battle` / `mars_s3` / `mars_s3_boss`
  - `_on_hud_world_map_requested`（火星内暂不打开夜城图）；`_on_title_continue`（`mars_chapter_started` / `m*_` → 回火星）
- 区域：`src/prologue/world/area_m1_utopia.gd` / `area_m2_valles.gd` / `area_m3_polar.gd` + `src/prologue/scenes/areas/{m1_utopia,m2_valles,m3_polar}.tscn`；基类 `area_base.gd`（`add_interactable` / `add_portal` / `set_portal_state` / `get_minimap_snapshot`）。
- 数据：`data/prologue/areas.json`（含 m1/m2/m3 与 S1→S2→S3 出口 `M1-08` / `M2-09`）、`dialogues.json`（`d_m1_*` / `d_m2_*` / `d_m3_*`）、`battles.json`（`M1-01` / `M2-01` / `M3-01`）、`battle_intro.json`、`config.json`（`battle_seeds`）；`data/enemies.json`（`mars_sweeper` / `mars_maintenance` / `boss_mars_seeder`）；`data/encounters.json`（`mars_encounters`）；`data/elements.json`（4 系）、`data/cards.json`（58 张）、`data/weathers.json`（`mars_pool` / `duststorm` / `dust_apocalypse`）、`data/modules.json`（`magnet_goggles`）。
- 战斗核心：`src/core/battle_engine.gd`（`_check_enemy_phase_transition`、`get_enemy_actions`（在 `battle_state.gd`）、`enemy_is_weak`、`element_locked_ids`、`sandstorm_*` 检查、`ignore_shield` 敌人攻击、自爆）、`src/core/battle_state.gd`。UI：`src/ui/battle_screen.gd`、`unit_token.gd`、`element_shift_console.gd`（4 元素）、`battle_stage.gd` 的 `BG_GRID`（`bg_mars_utopia` / `bg_mars_valles` / `bg_mars_polar`；改图必须重标定）。
- 击败 BOSS 后的对话在 `_on_battle_finished` 的 `post_dlg`（M1-01→d_m1_after_battle、M2-01→d_m2_after_battle、M3-01→d_m3_after_battle）。
- 语音：`tools/voice/generate_voice_breeze.py`（`SPEAKER_ROUTE` / `TONES` / `TTS_OVERRIDES`；园丁＝云扬 −22%/−22Hz/0.80），清单 `data/prologue/voice_manifest.json`（dialogues 221 / comics 42 / battle 5 / banks 36）。新对白要加进 manifest（参考 `D:\DSH\逆熵\工具\_add_mars_s3_voice_entries.py`），再 `--only dialogues --workers 2`。独占音色：417 / 418 / 旁白 / 凡恩；NPC 用预设（7=云希、老陈=云健、托马/船工=云扬、伊内斯=晓晓、孩子=云夏、园丁=慢版云扬、苗岚=香农小姐）。
- 美术：`D:\DSH\逆熵\工具\style.py` 的 `gen(prompt, name, size='2K', ref=..., out_dir=...)`；S3 的 `_gen_mars_s3_art.py` / `_prep_mars_s3_assets.py`。**Seedream 的火星道具底色这次不是纯 #FF00FF（约 #C13765）**，用 `_prep_mars_s3_assets.py` 的四角采样 + 边缘连通填充 + 暗洋红特征掩码抠图（S1/S2 的 `_prep_*` 是纯色键）。UI 色调：青绿/深蓝/黄铜 + 旧档案纸；火星场景火星红/锈 + 冷蓝 + 琥珀。
- 小地图：`assets/prologue/map/<area>/background.png` 自动作为小地图底图 + 碰撞阴影。
- 测试基线命令（必须隔离 APPDATA）：
```
$proj="D:\DSH\逆熵\逆熵-候鸟-全套可编辑工程与资料包-v0.4.0\01-完整可运行Godot工程"
$godot="D:\DSH\逆熵\工具\godot\Godot_v4.8-stable_win64_console.exe"
$env:APPDATA="$proj\build\.test-appdata-xxx"; $env:LOCALAPPDATA="$env:APPDATA\Local"; New-Item -ItemType Directory -Force "$env:LOCALAPPDATA"
& $godot --headless --path $proj --script res://tests/test_prologue_mars_s3.gd
```
- 导出：`$env:APPDATA="C:\Users\Sembo\AppData\Roaming"; $env:LOCALAPPDATA="C:\Users\Sembo\AppData\Local"; powershell -File "$proj\tools\windows\export_windows.ps1" -SkipImport`（导出前先关掉占用 exe 的游戏进程）。

## 4. 约束（不要踩）

- 序章 P1–P6 的玩法/数据/信息释放不改；`test_prologue_data.gd` 会全文扫描 `data/prologue/` 禁词：`先遣队`、`第一批`、`哈尔登`、`沃斯`、`名单受害者`、`外星人`、`外星文明`、`圈养`；mainline 对白不能出现 `牧者`、`外方`、`保留地`。
- 时间线：不写“新历 368 / 372 / 392 年 / 三十年前 / 管理局先遣队”；按 `MARS_PREHISTORY_V1_0.md` 的相对说法（十二个人 / 很久以前 / 还没到时间 / 名单）。**不要写「第二批」**（417 一行不是第二批）。
- 417/418 17 岁；不硬编码默认名（用 `{hero}`/`{guide}`，speaker 用 “417”/“418”）。
- `src/core/` 不依赖 Node/UI/音频；数值 ×100 整数（伤害/HP/护盾/自伤等必须是 50 的倍数）；改数值先改数据再改代码。
- 引擎新增行为的校验：`weak_extra`、`phase2` 在 `src/data_loader/data_loader.gd` 有校验；新增字段请同步。
- 保留现有公开接口与测试，只更新必要期望（区域/战斗/敌人/遭遇/卡牌等计数断言在 `test_data_loader` / `test_prologue_data` / `test_prologue_mars_s1/s2/s3`）；不删除旧版本/旧稿。
- 不要 git push（本地提交可以）。
- B04 等序章平衡基线不要回退（B04 约 81.4% 胜 / 8T）；新增电磁对序章区（`prologue_calm`）无影响（S2 线圈前已锁电磁）。
- 主界面/标题/星图/UI 配色已定稿，不要回退到旧蓝。
- 截图/验收：`tools\_capture_*.gd` 用完删除，不要留在工程里。

## 5. 作者待确认

- `MARS_PREHISTORY_V1_0.md` v2.0（2026-12-25 晚 作者完整口径）+ `OUTSIDER_TRUTH_V1_0.md`：凡恩第一批第一站火星→走完 12 颗→第 12 颗遇外方（相位井）献祭 11 人；定期探索队/祭品；417 不是第二批且提前到达；**312＝顾长明**（高级工程师，本来有名字没编号；随上一批探索队被派出，逃回后篡改系统取得 312 身份，潜伏几年遇到爱人、结婚、生子；被凡恩提前找到杀死；死前把线索和自己研制的“逆熵”给了孩子 417）；第 13 颗。**S2/S4 台词已按此改并重录**。
- 待作者确认：第 13 颗星球的名称/坐标；外方在后续章节的战斗形态；阿瑞斯-1 十二人怎么不见的；417 为什么提前到达（暗线）；312 暗线的线索投放节奏。
- `NIGHT_CITY_ORIGIN_V1_0.md` 已按 2026-12-25 晚口径**逐段改写**（312 的真实身份、第一批目的地、探索队/祭品、第 13 颗）。
- `OUTSIDER_TRUTH_V1_0.md` 是长线真相总表（外方为何在地球/要逆熵/为何帮凡恩/主角为何能赢/第13颗）。
- 电磁已确认（静电/磁砂 + 现有过载；不加稳定度）；元素树 6 节点与 3 个配方已落地。
