# 《逆熵：候鸟》强制引导（Tutorial Overlay）· 设计 / 实现 v1.0

> 2026-12-26 · 作者新口径（取代 PROLOGUE_SPEC §4.6 的“不做强制教学”旧口径）：
> “常见的教学关卡的设定……第一个、需要点击的位置要是高亮显示；第二个、其余部分要黑下来，但不是屏幕变全黑，只是其他位置统一暗下来凸显高亮位置；第三个、每一步操作都要有指引，可以是高亮位置闪烁，也可以是箭头指引；第四个、每一步操作都有 418 的语音提醒。”
> 配套：命名后说话人显示玩家起的名字，不再显示编号（`PrologueStateManager.display_speaker_name`）。

## 1. 玩家看到什么

- 全屏**压暗**（黑 76%，不是全屏黑）；目标区域保持原亮度。
- 目标区域**闪烁描边** + 指向箭头。
- 顶部/右下角 418（命名后为玩家起的名字）的提示面板：头像 + 文本 + 步骤号 `引导 n/m` + 跳过教学。
- **除了高亮区域外，点击与按键都被拦截**：点击高亮区域才会推进/生效。
- 每一步播放 418 语音（`assets/prologue/voice/lines/tut_*.mp3`，Breeze 合成，台词可单独于屏幕文字）。
- 移动/互动步骤不点鼠标也能推进，但只放行该步需要的键（WASD/方向键，或 E）；其余键被吞掉。

## 2. 已落地的强制引导（序章）

| 序号 | 序列 id | 触发 | 阻塞/推进 | 覆盖内容 |
|---|---|---|---|---|
| 1 | `tut_p1_move` | P1 开场 `d_p1_start` 结束 | 移动 110px（同时高亮第一处漏点）→ 任意热点交互（E） | 移动方式（WASD/方向键）；按 E 互动 |
| 2 | `tut_p1_clue` | P1 312 箱 `d_p1_box_312` 结束 | Tab / 点击〔线索板〕→ 点 C01 → 点关闭 | 线索卡怎么收、线索板入口、槽位/拼合概念 |
| 3 | `tut_clue_synth` | P3 线索板 S01 教学打开（`_open_clue_board(true)`） | 点 C01 → C03 → C04 → 拼合验证（`clue_tutorial_done`） | 怎么分析/拼合 |
| 4 | `tut_battle_first` | 第一次进入战斗（`_start_prologue_battle`） | 点敌人信息 → 悬停敌人 → 切元素 → 出牌（含血/盾/EP 讲解）→ 点结束回合 | 看对手信息、弱点和抗性、切换元素、出牌、EP/护盾、结束回合 |

- 每个序列只在**第一次**触发；用 `p_state.seen_hints` 记 `tut_p1_move` / `tut_p1_clue` / `tut_clue_synth` / `tut_battle_first`（存进存档）。
- 跳过教学后也视为已看过；线索板 S01 的跳过同步调用 `clue_board.skip_tutorial()`。
- 战斗的第一条 `teaching_hints` 顶部提示在首次战斗时被强制引导取代；其他战斗继续用非阻塞顶部提示。
- P1 的强制引导语音由 418 提供（作者 2026-12-26 明确），与“P1 没有剧情通讯”不冲突。

## 3. 实现

- `src/prologue/ui/prologue_tutorial_overlay.gd`（`class_name PrologueTutorialOverlay extends CanvasLayer`，layer 26）
  - 通用步骤字典：`text` / `voice` / `holes`（Callable 返回 Rect2 或 Array）/ `pad` / `wait`（`click`/`key`/`both`/`event`/`custom`/`hover`）/ `keys` / `allow_keys` / `event` / `custom` / `panel` / `on_enter`。
  - 多块高亮：暗区由“屏幕减去高亮矩形并集”的扫描线分解成若干 `ColorRect`（`MOUSE_FILTER_STOP`）负责挡点击；高亮区域点击可透传给游戏。
  - `_input`：只放行高亮内的左键与步骤允许的键；滚轮放行（线索板可滚动）；跳过按钮的点击必须放行。
  - 高亮描边、箭头、脉动：自绘在 `_frame_layer`。
  - 语音：`AudioStreamPlayer`，`tut_*.mp3`；缺失时回退到 `banks/418_0.mp3`。
- `src/prologue/scenes/prologue_main.gd`：
  - `_build_tutorial_p1_move_steps` / `_build_tutorial_p1_clue_steps` / `_build_tutorial_s01_steps` / `_build_tutorial_battle_steps`；
  - 触发点：`_on_dialogue_finished`（d_p1_start、d_p1_box_312）、`_open_clue_board`（S01）、`_start_prologue_battle`（首次战斗）；
  - 清理：`_on_battle_finished`、`_hide_all_modals`、`_on_clue_board_closed_tutorial`、`_on_clue_tutorial_skipped`、`_on_tutorial_sequence_skipped`；
  - 事件：`_handle_hotspot` 开头 `notify_event("hotspot")`。
- `src/ui/battle_screen.gd`：`tutorial_rect(key)`（enemy_info/hand/shift/end_turn/player_info/ep/enemy_unit）、`tutorial_target_rects()`（当前选中牌的合法目标格）、`tutorial_extra_rects()`（卡牌预览/提示浮层）。
- `src/prologue/ui/clue_board_ui.gd`：`get_tutorial_card_rect(cid)`、`get_tutorial_synth_rect()`、`get_tutorial_close_rect()`；教学横幅的引导者名字改为玩家命名的 418 名。
- `src/prologue/ui/prologue_hud.gd`：`get_tutorial_clue_button_rect()`、`set_comm_speaker_name()` 等；通讯/命名后名字同步。
- 命名显示：`PrologueStateManager.display_speaker_name(raw)`；`dialogue_box_ui` 用它显示说话人；`418（通讯器）` 变体也会加名字。
- 语音：`voice_manifest.json` 新增 14 条 `tut_*`（speaker=418）；`generate_voice_breeze.py` 的 TONES 新增 14 条。

## 4. 测试

- `tests/test_prologue_tutorials.gd`（48 断言）：命名显示、14 条语音存在、P1 移动/互动、线索板入口、S01 合成、首次战斗步骤推进、遮罩/高亮/清理等。
- 相关回归：`test_prologue_scenes_and_ui.gd`、`test_prologue_e2e_flow.gd`、`test_prologue_worldmap_and_portals.gd`（扫描 `src` 新增一个文件，断言数 +1）。

## 5. 继续加引导的方法

1. 在 `PrologueMain` 里写一个 `_build_tutorial_xxx_steps()`，步骤字段按 §3。
2. 写一个 `_start_tutorial_sequence("tut_xxx", steps)` 的触发点（最好先 `has_seen_hint` 判断）。
3. 需要新语音：在 `voice_manifest.json` 的 `dialogues` 加条目（speaker=418，provider 留空，`dialogue_id` 就用 `tut_xxx`），在 `generate_voice_breeze.py` 的 TONES 加语气，运行 `--ids` 生成，然后 `--import`。
4. 如果要跨系统高亮，给对应 UI 加一个 `get_tutorial_*_rect()`（返回屏幕坐标）。

## 6. 注意

- 本 overlay 会吞掉 Esc/M 等键，跳过教学用面板自带的「跳过教学」；不要改成普通对话式提示。
- 不要恢复旧口径“不做强制教学/不在战斗里弹全屏教程”。
- P1 旧 spec 的“这条区域没有 418 通讯”仍适用于剧情通讯；教学语音例外。
