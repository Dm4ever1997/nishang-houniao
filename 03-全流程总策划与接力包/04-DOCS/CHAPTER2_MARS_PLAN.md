# 第一章 · 火星《赤沙》开工计划（Kickoff）

> 2026-12-25 起。基线：`01-完整可运行Godot工程`，v0.8.1，14 套测试 2,554 通过，Git `1af76a9`。  
> 设计来源：作者 2026-12-21 三份文档《逆熵-第二章-赤沙-设定集 / 故事稿 / 全流程》（提取文本在 `D:\DSH\逆熵\归档\第二章-赤沙\`；本文引用其条节）。  
> 这份文件是给下一轮（或新会话）直接开工用的交接，读完它 + `HANDOFF.md` 即可继续。

## 0. 作者 2026-12-25 已答复 / 当前口径

- **游戏内章名**：**第一章 · 赤沙**（已定）。
- **第一里程碑**：**S1 乌托邦平原垂直切片**（已落地，见 §0.2；电磁/阿瑞斯-1 后置到 S2）。
- **电磁元素 & 稳定度（已确认 2026-12-25）**：**保留第 4 元素「电磁」，做成火星的“静电 / 磁砂”**；**不新增稳定度条**，沿用现有过载。分析见 [`CHAPTER2_ELEMENT_PROPOSAL.md`](CHAPTER2_ELEMENT_PROPOSAL.md)。电磁已在 S2 落地。
- **七元素（2026-12-25 晚 作者确认）**：按旧案七系 = 动能/热能/重力/电磁（已实现）+ **气压（金星）/ 辐射（比邻星 b）/ 生化（K2-18b）**（未实现）；顺序随新 12 颗星球提前。详见 [`SEVEN_ELEMENTS_PLAN_V1_0.md`](SEVEN_ELEMENTS_PLAN_V1_0.md)。
- **长线真相 / 前史（2026-12-25 晚 作者完整口径）**：**凡恩第一批第一站火星**，之后靠虫洞跃迁走完“潜在宜居星球名单”的 12 颗；在**第 12 颗**撞到外方的相位井，**献祭其余十一人**换取权力、地位、永生；终止探索、回地球谎称失败。外方用穹顶罩地球，凡恩建夜城、加冕为王（新历元年），靠相位迁移不断换体（此后各任“王”都是他）。他按约**定期派出“星球探索队”（实为祭品）**；上一批探索队唯一逃回的 **312** 知道了交易、想公之于众，被凡恩抢先杀死（全游戏暗线，结局凡恩承认）；**417 一行不是“第二批”**，而且比正常的探索队间隔提前到达（园丁「……这一次，还没到时间啊。」）；**阿瑞斯-1 的十二人是后来某次探索队/祭品**（不是凡恩第一批）。主角走完 12 颗后发现凡恩秘密 → 回地球打凡恩与外方 → 得到被外方抹掉的**第 13 颗星球**。详见 [`OUTSIDER_TRUTH_V1_0.md`](OUTSIDER_TRUTH_V1_0.md)、[`MARS_PREHISTORY_V1_0.md`](MARS_PREHISTORY_V1_0.md)（v2.0）。原 368 年管理局先遣队线删除。
- **418 年龄**：沿用工程锁定 17 岁（不用旧稿 26 岁），台本不写年龄。
- **美术**：UI 继续已确认的青绿/深蓝/黄铜；火星场景以火星红/锈 + 冷蓝 + 琥珀为主，保留线稿+厚涂。

## 0.7 电磁元素树（6 节点）+ 火星资源采集与前哨工作台（已落地，2026-12-25）

- **数据**：`data/prologue/skills.json`（6 节点：静电感度 2 / 绝缘 3 / 磁偏转 3 / 场感知 3 / 静电链 5 / 脉冲炮 8，合计 24 点；`requires` 前置）；`data/prologue/crafting.json`（5 种资源：氧化铁粉尘/线圈/旧电池/水冰/干冰；3 个配方：磁选护目镜（粉尘×2+线圈×1，一次性，给模块 `magnet_goggles`）/ 磁砂护盾（粉尘×2+旧电池×1，给卡 `magnet_sand_shield`，可重复）/ 水氧燃料包（水冰×2+干冰×1，给氧+1、燃料+1））。`PrologueData` 的 `REQUIRED_FILES` 加 `skills`/`crafting`，并做校验。
- **状态**：`PrologueStateManager` 新字段 `skill_points` / `skills` / `resources` / `crafted_once`，方法 `add_skill_points` / `has_skill` / `can_learn_skill` / `learn_skill` / `add_resource` / `get_resource` / `can_craft` / `craft`；存档 `to_save_dict`/`apply_save_dict`/`new_game` 同步；信号 `skills_changed`。
- **科技点来源**：`battles.json` `M1-01` +5 / `M2-01` +8 / `M3-01` +12（`record_battle_result` → `claim_reward_once` 支持 `skill_points`）；合计 25，够点完 24 点全部 6 个节点。
- **引擎**：`BattleState.skills`；`battle_opts.skills` 由 `PrologueBattleBridge` 传入；特效：静电感度（每层电荷 +30%→+130%）、绝缘（开局+500盾）、磁偏转（开局+1闪避）、场感知（每回合多抽1张）、静电链（相邻敌人也叠1层电荷）、脉冲炮（电磁牌 +20% 伤害）。
- **UI**：`src/prologue/ui/prologue_skill_tree_modal.gd`（T 键打开；6 节点、花费、前置、已学/可学/科技点不足）；`src/prologue/ui/prologue_crafting_modal.gd`（前哨工作台：材料栏 + 3 配方）；`prologue_main` 注册模态、`_is_any_modal_open`/`_hide_all_modals`、`mars_gather`/`mars_workbench` 两个新热点类型；`apply_stage_preset` 加 `mars_skills` / `mars_crafting`。
- **采集点**：S1 `M1-09..11`（粉尘×2、旧电池×1）；S2 `M2-13..16`（粉尘×2、线圈×1、旧电池×1）+ `M2-12` 前哨工作台（电磁解锁后出现）；S3 `M3-06..10`（水冰×3、干冰×2）。采过的点记 `gathered_<hotspot>`，不可重复。区域热点数：m1 10 / m2 16 / m3 10。
- **测试**：新增 `test_prologue_mars_skills.gd`（51）、`test_prologue_mars_crafting.gd`（56）；全 **21 套**（3,364 断言）通过。

## 0.6 S4 决定 / S5 启程（已落地，2026-12-25）

- **位置**：`m2_valles` 新增两个热点——`M2-10` 前哨结算台（`m3_s3_complete` 后出现）与 `M2-11` 登舰 · K-7 驾驶舱（`m4_s4_complete` 后出现）。
- **S4 流程**：`d_m4_decide`（园丁主控屏「人类在此长期生存：23%」；老陈「当矿场行。当家，不行。」；417「你种了那么久，长出来什么？」园丁「……菌。」）→ 选择「留下」(stay) 或「启程」(leave)：
  - 留下：`d_m4_stay`（定居点日志：第 30 天骨密度下降、第 47 天沙暴埋了温室、第 63 天最后一株苔藓死了；逆熵核心启动返航；「这里可以当矿场」）→ 接 `d_m4_after`
  - 启程：`d_m4_leave`（园丁「你们走了，我就把播种机改成信标」「我的线缆埋在这座前哨下面。我走不了。」「但我会记得你们。」）→ 接 `d_m4_after`
  - `d_m4_after`：417 的 312 号盒子 →「312 号工程 —— K-7 改装许可。备注：不是唯一一艘」/「每隔一阵，就会有一支探索队从这里出发。他们没有停。他们往那边去了。」→ 航线图指向木星轨道（导航站、补图）→ 418「从太阳系外缘节点跳」/「比邻星 b。然后 TRAPPIST-1e、K2-18b……十二颗。」→ `m4_s4_complete`。
  - 旗标：`m4_found_left` / `m4_found_depart`、`m4_s4_complete`。
- **S5 流程**：`M2-11` → `d_m5_k7`（K-7 驾驶舱：苗岚「核心比在地球的时候安静了」「它在吃东西」「……沙。」；老陈「燃料够到金星。金星有硫，有高温。我们得换个打法。」；418「先把火星的数据传回去」；417「……推杆。」；系统「宿主存活。导航数据：金星。建议：继续前进。」）→ 新 UI `PrologueChapterEndOverlay`（`src/prologue/ui/chapter_end_overlay.gd`；黑屏字幕「新历 398 年，冬。/ 离开火星。/ 船上七个人。/ 下一站：金星。」+「返回标题」）→ `m5_complete` + `chapter1_done`。
- **星图**：`star_worlds.json` 加 `venus`（`unlocked_by: m5_complete`，`assets/prologue/star/venus.png`）；`PrologueStarMapOverlay.set_unlocked_flags()` 由主场景注入 `chapter1_done`（恒真）/`m5_complete`；火星内关闭星图不再弹夜城 6 区图。
- **数据**：`dialogues.json` `d_m4_decide/stay/leave/after` + `d_m5_k7`（42 个节点，全部配音）；`areas.json` m2_valles 加 `M2-10` / `M2-11`（hotspots 9→11）。
- **测试**：`tests/test_prologue_mars_s4_s5.gd`（36 断言：两分支、两旗标互斥、S4 收尾、S5 字幕、星图金星解锁、返回标题）；全 **18 套 3,201 passed**。

## 0.5 S3 北极冰盖 + 播种机 A-7（已落地，2026-12-25）

- **入口**：S2 完成后 `M2-09` 出口 → `m3_polar`；S3 有 `M3-00` 返回阿瑞斯-1。
- **区域**：`m3_polar`（name `火星 · 北极冰盖`，`assets/prologue/map/m3_polar/background.png`，5 个热点）；场景 `src/prologue/scenes/areas/m3_polar.tscn` + `area_m3_polar.gd`。
- **S3 流程**：进区域 `d_m3_start`（托马/7/418 说播种机在漏气）→ 冰桥 `M3-01`（`mars_repair`，三选一，重力压实；`m3_bridge_fixed`）→ 钻井平台电梯 `M3-02`（`d_m3_elevator`：7 接线 / 托马旧电池 / 老陈修好；`m3_elevator_fixed`）→ 冰下湖 `M3-03`（苗岚取样；`m3_subglacial_seen`）→ 播种机 A-7 `M3-04`（`d_m3_seeder` → BOSS `M3-01`）→ 平台喇叭 `M3-05`（`d_m3_s3_end`；`m3_s3_complete`）。
- **BOSS 播种机 A-7**（`boss_mars_seeder`，HP 18000 / 盾 3000 / size 2，弱电磁 + 弱热能（`weak_extra`）、抗动能；`boss_mars_seeder.png` 战斗立绘）：
  - 一阶段：钻头冲击 1800（`global_player`）、释放维护机 1000（`player_and_adj`）、装甲回充（盾 +1200）；沙暴每 3 回合。
  - 阶段二（HP ≤ 60%）：`phase2` 数据驱动——行动表换成「钻头全速 2400 + 无视盾 / 电磁脉冲 900 + 瘫痪电磁 2 回合 / 沙暴泵（改写尘暴 + 盾 +600）」；`sandstorm_period` 改为 2；阶段切换时立即瘫痪电磁 2 回合；`self_destruct_turn: 10` / `self_destruct_dmg: 800`（第 10 回合起每回合末 800，无视护盾）。
  - 引擎扩展：`BattleState.get_enemy_actions(e)`（阶段二行动表）、`enemy_is_weak`（多弱点）、`element_locked_ids / element_locked_turns`（指定元素瘫痪）、`_check_enemy_phase_transition`、`battle_opts.locked_elements`（S2 线圈前锁电磁）、敌人攻击 `ignore_shield`；`battle_screen`/`unit_token` 的意图显示按阶段取行动表。
- **新数据**：`battles.json` `M3-01`（encounter `m3_seeder`，backdrop `bg_mars_polar`，seed 39861，`mars_pool` + `sandstorm: true`）；`config.json` seed；`battle_intro.json`（boss: true）；`dialogues.json` `d_m3_*` 8 段 30 节点（全部配音）；`enemies.json` `boss_mars_seeder`；`encounters.json` `mars_encounters` 加 `m3_seeder`；S2 `m2_valles` 加 `M2-09` 出口与 `m2_s2_complete` 解锁。
- **美术**：`assets/prologue/map/m3_polar/background.png`、`assets/prologue/battle_bg/bg_mars_polar.png`（`BG_GRID` 已加 `bg_mars_polar`）、道具 `mars_icebridge/mars_elevator/mars_subglacial/mars_seeder`、`assets/art/units/boss_mars_seeder.png`。
- **测试**：新增 `tests/test_prologue_mars_s3.gd`（67 断言，含 BOSS 阶段切换/自爆/瘫痪/无视盾）；全 **17 套**通过。

## 0.3 S2 水手谷 · 阿瑞斯-1（已落地，2026-12-25）

- **入口**：S1 完成后 `M1-08` 出口 → `m2_valles`；S2 有 `M2-00` 返回乌托邦平原。
- **区域**：`m2_valles`（name `火星 · 水手谷 · 阿瑞斯-1`，`assets/prologue/map/m2_valles/background.png`，8 个热点）；场景 `src/prologue/scenes/areas/m2_valles.tscn` + `area_m2_valles.gd`。
- **S2 流程**：进区域 `d_m2_start` → 气闸门 `M2-01`（`m2_airlock_open`）→ 园丁 `M2-02`（`d_m2_gardener`；新立绘 `portraits/gardener.png`，新音色 Edge 云扬超慢超低）→ 日志 `M2-03`、温室 `M2-04`、主控室简报 `M2-07` → 维护机战斗 `M2-01`（`mars_maintenance`：HP 4000 / 盾 1000，弱电磁、抗热能；沙暴变体 + `mars_pool`）→ 磁选机房电磁线圈 `M2-05`（解锁电磁，`m2_em_unlocked`）→ 前哨出口 `M2-08`（`m2_s2_complete`）。
- **电磁系统**（2026-12-25 已落地，详见 §0.4）：`electromagnetic` 元素 + 5 张电磁卡 + 12 张形态牌电磁分支 + 4 元素切换栏（键 1–4）+ 电荷状态/UI + 相变「放电」。
- **火星天气**：`mars_pool`（静稳/热涌/尘暴/寒潮）、`duststorm` 天气（动能 ×50%，攻击牌伤害 −20%）、超频 `dust_apocalypse`；沙暴战斗变体（每 3 回合视距归零，远程攻击牌失效；`magnet_goggles` 免疫）。电磁未解锁前 `locked_elements` 禁止切换。
- **新数据**：`battles.json` `M2-01`（encounter `m2_maintenance`，backdrop `bg_mars_valles`，seed 39851，sandstorm + mars_pool）；`config.json` seed；`battle_intro.json`；`dialogues.json` `d_m2_*` 9 段 45 节点（全部配音，见 manifest dialogues 191 条）；`enemies.json` `mars_maintenance`；`encounters.json` `mars_encounters` 加 `m2_maintenance`。
- **美术**：`assets/prologue/map/m2_valles/background.png`、`assets/prologue/battle_bg/bg_mars_valles.png`（`BG_GRID` 已加 `bg_mars_valles`）、道具 `mars_airlock/mars_coil/mars_greenhouse/mars_gardener_terminal`、`portraits/gardener.png`、`assets/art/units/mars_maintenance.png`。
- **测试**：新增 `tests/test_prologue_mars_s2.gd`（44 断言）；全 **16 套 2,895 passed / 0 failed**。

## 0.4 电磁 / 火星天气系统（已落地，2026-12-25）

- 元素：`electromagnetic`（青绿 `#3FE0C8`，`power_coef_pct: 100`）；特质「强起电」`charge_on_hit: 1 / charge_max: 4 / charge_turns: 4 / charge_dmg_pct: 30`（电磁牌命中叠 1 层电荷，最多 4 层、4 回合；每层电荷让目标受到的电磁伤害 +30%）；相变红利「放电」`discharge_dmg_per_stack: 150`（下 1 张电磁牌命中后，对所有带电荷敌人造成 150×层数 伤害并清空电荷）。
- 卡牌（5 张）：`static_needle` 静电针（1 费 250 伤 + 叠电荷）、`magnet_shield` 磁盾（1 费 600 盾 + 全体叠 1 电荷）、`arc_lance` 电弧穿刺（2 费 700 伤 + 穿透 50%）、`emp_cannon` 电磁脉冲炮（3 费 全体 500 伤 + 眩晕 1 回合）、`magnet_sand_shield` 磁砂护盾（1 费 900 盾）。12 张形态牌补电磁分支（命中给目标叠电荷）。卡池 53→58。
- UI：元素切换栏 4 项（键 1–4，自适应 4 项）；敌人电荷状态（`荷N` 徽标、悬停说明）、`UiTheme.status_cn/icon_id`、`ArtRegistry` 图标。
- 天气：`weathers.json` 加 `duststorm`（`attack_damage_pct: 80`，动能 ×50%）、`dust_apocalypse` 超频、`mars_pool` 池；引擎 `attack_damage_pct` 对攻击牌生效。
- 沙暴：`battle_state.sandstorm_enabled/active/period`；`start_turn` 每 3 回合触发；`can_play_card` 在沙暴中对远程攻击牌返回 `sandstorm_blind`；`magnet_goggles` 模块免疫。`locked_elements` 在 S2 线圈前锁定电磁（`PrologueBattleBridge` 自动加）。
- 测试：`test_battle_core` 新增 `test_electromagnetic_charge_discharge_and_duststorm`（270 断言）；`test_data_loader` 计数更新（元素 4、天气 8、卡 58、模块 17）。

## 0.2 S1 乌托邦平原（已落地，2026-12-25）

- **入口**：序章结局「启程 · 下一站」→ `departure` → `mars_prelude` → 直接进入 `m1_utopia`（不再回标题）。标题「继续」：序章完成且 `mars_chapter_started` / 当前区域 `m1_*` → 直接回火星；否则回结局页。
- **区域**：`data/prologue/areas.json` 新增 `m1_utopia`（name `火星 · 乌托邦平原`，background `assets/prologue/map/m1_utopia/background.png`，6 个热点）；场景 `src/prologue/scenes/areas/m1_utopia.tscn` + `src/prologue/world/area_m1_utopia.gd`（AreaM1Utopia）。
- **S1 流程**：进区域自动 `d_m1_start`（出舱 + 低重力 + 三处目标）→ 三处元素修复（`mars_repair` 热点 + 选择对话框：起落架=重力 / 进气口=动能 / 冰层=热能；选错会提示并重开对话）→ 7 的旧天线（`d_m1_antenna`，『播种继续』；文本按新前史用「很久以前的老频段」，已重录 `mars_07` 配音）→ 两台清扫机（`M1-01` 战斗：`mars_sweeper` ×2，HP 2500 / 盾 500，弱热能、抗动能；遭遇 `m1_sweeper_pair`）→ 战后 `d_m1_after_battle`（老陈：去水手谷）→ 回 K-7 舱门 `d_m1_s1_end`（`m1_s1_complete`）。
- **新数据**：`data/prologue/battles.json` 新增 `M1-01`（encounter `m1_sweeper_pair`，backdrop `bg_mars_utopia`，seed 39841）；`data/prologue/config.json` `battle_seeds` 加 `M1-01`；`data/prologue/battle_intro.json` 加 `M1-01`；`data/prologue/dialogues.json` 加 `d_m1_*` 11 段 28 节点（均带配音，见 `voice_manifest.json` dialogues 146 条）；`data/enemies.json` 加 `mars_sweeper`；`data/encounters.json` 新增 `mars_encounters` 数组（`m1_sweeper_pair`）；`GameData` 加 `mars_encounters` + `has_encounter` 覆盖它。
- **低重力**：`ProloguePlayerController.low_gravity_jump()`（S1 内按空格：朝朝向跳 96px，`move_and_collide` 安全不穿墙，带 sprite 上抛动画，0.5s 冷却）；`_unhandled_input` 仅在 `m1_utopia` 且 E/Space 无交互时触发。
- **M 地图**：火星内按 M 暂不打开夜城 6 区图（toast 提示“火星地图尚未绘制（S1 切片）”）；小地图用 `m1_utopia` 底图 + 碰撞阴影 + 6 个热点。
- **测试**：新增 `tests/test_prologue_mars_s1.gd`（67 断言）；`test_prologue_data.gd` / `test_data_loader.gd` 计数更新（区域 7、战斗 7、敌人 11）。全 15 套 2,688 passed / 0 failed。
- **美术**：S1 底图（1920×1080）`assets/prologue/map/m1_utopia/background.png`；战斗底图 `assets/prologue/battle_bg/bg_mars_utopia.png`（`BG_GRID` 已加 `bg_mars_utopia`）；道具 `assets/prologue/props/mars_{gear,intake,ice,antenna,sweeper}.png`（洋红底抠透明）。
- **未做（S3 起）**：北极冰盖场景、播种机 A-7 BOSS（两阶段）、宜居度 23%、留下/启程结局、K-7 起飞窗口、星图金星解锁；**电磁树 6 节点 UI/加点**（元素已落地，树未做）；资源采集/制作（氧化铁粉尘/水冰/旧电池/线圈 → 磁选护目镜/磁砂护盾/水氧燃料）尚未做成可拾取物品；火星专属全图/小地图分块；S1 低重力跳跃仅表现、未接岩架高低差；磁选护目镜目前是模块（`magnet_goggles`），尚未做成可制作物品；电磁卡的 5 张卡图已生成、S2 维护机战斗立绘已生成。

## 0.1 现状（开工前已具备）

- 序章《断光》可玩、14 套测试全绿、Windows 包可导出。
- **火星开场动态漫已做完**：`data/prologue/comics/mars_prelude.json`，18 场 / 26 句，已接在序章结局「启程 · 下一站」后面（`departure` → `mars_prelude`），内容覆盖《赤沙》「序 · 四十一天」到迫降出舱。之后在 S1 直接用同一文件作为章节开头。
- 已有星图 `prologue_star_map.gd`、终结页、闯关存档、“按 M 夜城地图 / 小地图”等；这些要按火星章节复用/扩展。
- 工程内目前**没有**火星章节代码、场景或数据（只有开场动态漫与 `mars_prelude` 数据）。

## 1. 必须先拍板的三处冲突（与当前工程/新前史）

### 1.1 电磁元素 & 稳定度/过载（**已确认：加电磁、不加稳定度**，见 §0）
- 12-21 火星设定：**新增第 4 元素「电磁」**（4 张电磁卡、电磁树 6 节点、磁砂护盾、磁选护目镜）；战斗教学「稳定度 / 过载」：打牌掉稳定度，归零过载（跳过下一回合 + 受伤），老陈每场能回满一次。
- 12-22 `docs/GDD.md`（Card Rogue 纯战斗分支）决策 D-003：**首期只做 3 系（动能/热能/重力）**，不加上电磁；D-007：**重做过载为 0–100% 临界增伤 + 狂野失控**，明确放弃旧「稳定度罚站」。
- 当前工程（v0.8.1）实现的是 3 系元素 + 0–100% 过载/过驱动，没有稳定度条。
- **推荐默认（B）**：加「电磁」（火星的辨识度核心），但**不再新增第二条稳定度条**；沿用现有过载系统。火星的新战斗机制用 **星象 / 沙暴 / 低重力 / 电磁**。理由：一个画面里两条方向相反的条（过载累积 vs 稳定度扣减）会让玩家困惑；GDD 12-22 已专门淘汰过“稳定度罚站”。
  - 备选 A：完全按 12-21 → 加电磁 + 独立稳定度条（与过载并存）。
  - 备选 C：按 12-22 → 不加电磁、不加稳定度。

### 1.2 “第一批 / 第二批” 与夜城前史（**2026-12-25 晚已被新口径取代，见下**）

> **2026-12-25 晚 作者完整口径（最终，取代 §1.2 全部讨论）**：见 [`OUTSIDER_TRUTH_V1_0.md`](OUTSIDER_TRUTH_V1_0.md) 与 `MARS_PREHISTORY_V1_0.md` v2.0。要点：凡恩第一批**第一站火星** → 走完 12 颗 → 第 12 颗遇到外方（相位井）→ 献祭 11 人 → 终止探索回地球谎称失败 → 穹顶/夜城/新历元年/加冕 → 定期探索队（祭品）→ 312 逃回被杀 → 417 一行不是第二批、提前到达（园丁「还没到时间啊」）→ 主角走完 12 颗回地球、得到 13 颗。以下 §1.2 的旧讨论仅作历史记录。

- 火星文档：新历 368 年管理局在火星水手谷建阿瑞斯-1，**先遣队 12 人**，372 年撤离，园丁称 417 一行「第二批」，说「你们不是第一批。第一批有十二个人」。
- `docs/NIGHT_CITY_ORIGIN_V1_0.md` §7.2（2026-12-24 定稿）：“旧稿的……‘第二章 368 年阿瑞斯-1 的第一批’都与本定稿冲突，已作废。后续如果还要保留阿瑞斯-1，必须改成几百年后的另一条线，不再叫‘第一批’。” 夜城前史的「第一批」是约四百年前那 12 人（11 人被带走，只有凡恩回来）。
- **推荐默认**：保留阿瑞斯-1 与园丁，但改写称呼与台词：
  - 368 年那 12 人改称「三十年前的播种队 / 先遣队」，日志里也不写“第一批”；
  - 园丁仍可用“批次”想人类，但只说「播种计划的第二批」（明确是本地播种计划，不是夜城第一批）；台本 “你们不是第一批。第一批有十二个人” 改为 “三十年前来过十二个人。他们在这里住了四年。” 等；
  - 不把阿瑞斯-1 与夜城前史做直接因果关联（除非作者另有设计）。
  - 备选：阿瑞斯-1 无人类前史（纯自动化前哨），园丁没有“批次”台词。
  - 418 年龄：火星 12-21 稿写 26 岁，但工程锁定 417/418 同 17 岁（12-24 作者修正），本章文案按 17 岁、不写具体年龄。

### 1.3 章节编号/显示名
- 12-21 文档叫「第二章《赤沙》」（把断光算第一章）；游戏标题页叫「序章 · 断光」。本章在游戏里显示为「第一章 · 赤沙」「第二章 · 赤沙」还是不写章号（如「火星 · 赤沙」/「第一站 · 赤沙」），需要定一次（推荐沿用游戏内序章之后接「第一章 · 赤沙」或直接「《赤沙》」；文档继续叫第二章）。

## 2. 推荐路线（先做出一条能玩的 S1，再逐段往后）

### M0 · 章节框架
- 建立第二章的数据/状态/入口：序章结局 → `departure` → `mars_prelude` 之后不再回标题，进入第二章节；存档保留序章完成状态；标题页可选择继续第二章（或以存档进度进入）。
- 工程目前以 `Prologue*` 命名。建议**先扩展同一套数据驱动的 State/Area/Battle/Dialogue 运行时**（在 `data/prologue/` 下追加第二章区域/对白/战斗/事件；新增区域 ID `m1_utopia`、`m2_valles`、`m3_ice`，在 `prologue_main.gd` 的 `AREA_SCENES` 注册；`PrologueStateManager` 增加第二章旗标/存档字段；`world_map_overlay` 在火星章切到新的火星地图）。不要另起一套 UI/存档。
- 新测试：章节入口、存档/读档、区域切换、第二章数据校验。必须保持现有 14 套全绿。

### M1 · S1 乌托邦平原（第一段可玩）
- 场景：迫降的 K-7、红色沙丘、旧太阳能板残骸、废弃钻井塔、远处暗红沙幕（新 1920×1080 3/4 俯视底图，Seedream 生成；风格：线稿+厚涂、高对比、火星红/锈 + 冷蓝 + 琥珀，UI 仍用青绿/黄铜）。
- 玩法：低重力（探索跳跃/移动手感；至少表现为可跳上岩架）、沙暴倒计时、三处修复交互：起落架（重力）、进气口（动能）、冰层（热能）——按火星文档用“主元素对应的牌/元素”驱动，具体交互与消耗方案在 M1 细化；7 从旧太阳能板翻出旧天线（水手谷信号、『播种继续』）；沙暴逼近，**清扫机**（1–2 台）战斗；战后与 S2 衔接。
- 剧情：从《故事稿》「序 · 四十一天」余下部分 + 「一、迫降」选取、压缩成可玩流程（不要照抄 1.3 万字）；对白 417/418 按现有声线（BreezeBlue 417/418，旁白 narrator；NPC 用现有预设），凡恩不出现。
- 奖励/资源：采集氧化铁粉尘、水冰、旧电池等（M1 先做最小集合），为 S2 电磁/制作留接口。
- 必须补：区域碰撞/出生点/交互点、事件、对白、战斗数据（清扫机敌人 & 遭遇）、测试、截图验收。

### M2 · S2 水手谷 · 阿瑞斯-1
- 前哨场景、走廊/主控室、园丁（对话/日志）、播种计划日志（改写后的口径）、旧线圈→解锁电磁、元素树 6 节点教学、维护机战斗、星象/沙暴机制。
- 若拍板加电磁：`elements.json` 新增 electromagnetic；4 张电磁卡（静电针/磁盾/电弧穿刺/电磁脉冲炮）+ 磁砂护盾；电磁树 6 节点 UI/状态（静电感度→绝缘/磁偏转/场感知/静电链→脉冲炮）；`battle_engine.gd` 支持新元素（现有元素系统若已数据驱动，主要是数据 + 图形/UI + 特效）。
- 星象：复用现有 weather/星象池机制，做火星 4 种星象（静稳/热涌/尘暴/寒潮）与显示“本回合+后3回合”；沙暴“视距归零”作为战斗变体（每 3 回合一次，远程牌失效 1 回合；磁选护目镜免疫）。
- 资源/制作：只做 3 个配方（磁选护目镜、磁砂护盾、水/氧/燃料）；材料：氧化铁粉尘、线圈、旧电池、干冰等。

### M3 · S3 北极冰盖 + BOSS 播种机 A-7
- 冰盖场景（蓝白冰原/裂缝/旧钻井平台/探针）；BOSS 两阶段（HP<60% 过载）；沙暴源头；通关后沙暴减弱、K-7 起飞窗口；磁选护目镜/电磁/星象/沙暴综合。

### M4 · 结算与去向
- 宜居度 23%、留下/启程选择：留下→定居点日志→核心把 417 拉回；启程→带走资源/电磁模块，K-7 起飞，星图金星解锁；结算界面。

### M5 · 收尾
- 数值/平衡（B04 等现有基线不许回退）、新卡/新敌人/新场景美术、可选语音、全部测试（含新增）、Windows 导出、文档同步。

## 3. 已识别的工程接入点

- 固定清单：`src/prologue/scenes/prologue_main.gd` 顶部 `AREA_SCENES`、`_enter_gameplay_area`、`_on_ending_next_stage_pressed`、`start_new_game`、`apply_stage_preset`。
- 数据：`data/prologue/areas.json`（`hotspots`/`exits`/`spawns`/`scene`）、`dialogues.json`、`events.json`、`battles.json`；全局 `data/cards.json`、`elements.json`、`enemies.json`、`encounters.json`、`weathers.json`、`tiles.json`。
- 运行时：`PrologueStateManager`（存档/旗标/区域切换/战斗记录）、`PrologueData`、`PrologueAreaBase`（碰撞、热点、传送门、小地图快照）、`PrologueBattleBridge`、`BattleEngine`/`BattleState`/`GridSystem`、现有对话/线索板/商店/终端/接线 UI。
- 需要扩展/新做的：火星地图（M 地图/小地图/星图对应火星；现有 `world_map_overlay.gd` 是夜城 6 区）、探索跳跃（低重力）、卡牌/元素驱动的探索交互、资源/制作/电磁树 UI（M2 起）、播种机 BOSS 两阶段与“视距归零”。
- 注意 `PROLOGUE_SPEC_V1_1.md` §15.4：不要把地图/战斗绑定为“只能序章”；新增 data 用数组/ID 驱动，不要把线索板 UI 写死为只有序章 12 条。

## 4. 待作者回答（默认值见 §1）

1. 电磁元素 & 稳定度：加电磁、不加稳定度/沿用现有过载（推荐）；还是全按 12-21（电磁+稳定度）；还是 12-22 GDD（都不加）。
2. ~~阿瑞斯-1 称呼~~ → 已定（2026-12-25 晚）：十二人是凡恩后来某一次派来的祭品；园丁不说“第二批”，只说“还没到时间啊”。
3. 本章游戏内显示名：第一章 / 第二章 / 不带章号（《赤沙》/ 火星 · 赤沙）。
4. 第一里程碑是否先做 S1 乌托邦平原垂直切片（推荐）。

## 5. 下一步（默认口径）

- 若作者选择推荐默认：先做 M0（章节入口/存档/数据框架）+ M1（S1 乌托邦平原可玩切片）。  
- S1 完成标准：从序章结局可一路进入火星 S1；可走出舱、读 7 的天线对话、完成三处修复（起落架/进气口/冰层）、打一场清扫机、进入 S2 衔接；测试全绿；有实机截图。
