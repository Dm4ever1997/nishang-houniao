class_name MinigameArcadeHub
extends Control

## 候鸟号船员休闲舱 / 前哨娱乐终端（v2.0.0 商业豪华版统一入口）。
## 适配 1920×1080 与 1280×720 视口；支持动态加载 `minigame_lounge_bg.png`（Wave 2 合入后自动生效），
## 独立运行时渲染多层视差星空与全息扫描线太空舱背景。
## 信号契约：
##   - `reward_claimed(reward_payload: Dictionary)`：发放星际信用点、行星特产与 S 级纪念卡解锁 ID。
##   - `hub_closed()`：关闭娱乐终端，交还控制权给探索/星图。

signal reward_claimed(reward_payload: Dictionary)
signal hub_closed

const LOUNGE_BG_PATH: String = "res://assets/art/v2_commercial/ui/minigame_lounge_bg.png"

const GAME_CARDS_META: Array[Dictionary] = [
	{
		"id": MinigameRewards.GAME_STARDRIFT,
		"title": "星轨跃迁勘探",
		"en": "Star-Drift Pulse Scanner",
		"accent": Color("#E879F9"),
		"accent_alt": Color("#67E8F9"),
		"rules": "驾驶微型穿梭艇穿行小行星与粉紫晶簇星云带，施放「相位冲刺」无敌跃过离子雷与耀斑光束，开启「磁力牵引脉冲」成片回收逆熵晶簇！",
		"reward_hint": "特产：粉紫逆熵晶 / 赤铁晶簇 / 高压凝芯",
		"icon_kind": "stardrift",
	},
	{
		"id": MinigameRewards.GAME_MATRIX_DUEL,
		"title": "逆熵矩阵博弈",
		"en": "Negentropy Matrix Duel",
		"accent": Color("#F0C975"),
		"accent_alt": Color("#55C7B8"),
		"rules": "与 K-7 船员（七、托马、伊内斯、老陈、苗岚、林砚、312 留声模拟）展开 3×3 全息量子芯片对弈！高通量边压制翻转，三格同元素触发纯元链翻！",
		"reward_hint": "特产：旧电池组 · 船员牌桌趣味对白",
		"icon_kind": "matrix",
	},
	{
		"id": MinigameRewards.GAME_HARMONIC,
		"title": "炉心谐振调律",
		"en": "Core Harmonic Calibration",
		"accent": Color("#A78BFA"),
		"accent_alt": Color("#34D399"),
		"rules": "双环/三环同心星盘节拍调律！在脉冲收缩至锁区 ±45ms 精准击发，实时合成科幻五声和弦，并跟踪相位示波器叠满逆熵超频倍率！",
		"reward_hint": "特产：逆熵电容 · 高精度音律反馈",
		"icon_kind": "harmonic",
	},
]

var rewards: MinigameRewards = MinigameRewards.new()
var difficulty: String = MinigameRewards.DIFF_STANDARD
var sfx: MinigameSfx = null

var _bg_tex_rect: TextureRect = null
var _holo_backdrop: _ArcadeBackdropCanvas = null
var _hub_panel: Control = null
var _game_container: Control = null
var _stardrift_view: StarDriftView = null
var _matrix_view: MatrixDuelView = null
var _harmonic_view: HarmonicCoreView = null
var _active_game_id: String = ""

var _diff_std_btn: Button = null
var _diff_mst_btn: Button = null
var _best_labels: Dictionary = {}
var _bonus_badges: Dictionary = {}
var _rules_labels: Dictionary = {}
var _story_chapter: int = 14
var _linyan_joined: bool = true
var _toast_lbl: Label = null
var _toast_timer: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP
	sfx = MinigameSfx.new()
	sfx.name = "MinigameSfx"
	add_child(sfx)
	_build_ui()
	_refresh_hub_cards()


func open_hub(planet_tag: String = "pink_nebula", bonus_game_id: String = "", chapter_num: int = 14, linyan_joined: bool = true) -> void:
	var chosen_bonus: String = bonus_game_id if MinigameRewards.ALL_GAMES.has(bonus_game_id) else rewards.bonus_game_id
	rewards.set_daily_bonus(chosen_bonus, planet_tag)
	_story_chapter = chapter_num
	_linyan_joined = (chapter_num >= 3) and linyan_joined
	if _matrix_view != null:
		_matrix_view.set_linyan_unlocked(_linyan_joined)
	_return_to_hub_menu()
	_refresh_hub_cards()
	visible = true


func is_linyan_unlocked_in_hub() -> bool:
	return _linyan_joined


func close_hub() -> void:
	_return_to_hub_menu()
	visible = false
	hub_closed.emit()


func set_difficulty(diff: String) -> void:
	difficulty = MinigameRewards.DIFF_MASTER if diff == MinigameRewards.DIFF_MASTER else MinigameRewards.DIFF_STANDARD
	_refresh_difficulty_buttons()


func launch_game(game_id: String) -> void:
	if not MinigameRewards.ALL_GAMES.has(game_id):
		return
	_active_game_id = game_id
	if sfx != null:
		sfx.play("ui_launch")
	_hub_panel.visible = false
	_game_container.visible = true
	_stardrift_view.visible = (game_id == MinigameRewards.GAME_STARDRIFT)
	_matrix_view.visible = (game_id == MinigameRewards.GAME_MATRIX_DUEL)
	_harmonic_view.visible = (game_id == MinigameRewards.GAME_HARMONIC)

	match game_id:
		MinigameRewards.GAME_STARDRIFT:
			_stardrift_view.start_session(rewards.current_planet_tag, difficulty, sfx)
		MinigameRewards.GAME_MATRIX_DUEL:
			_matrix_view.start_session("seven", difficulty, sfx)
		MinigameRewards.GAME_HARMONIC:
			_harmonic_view.start_session(difficulty, sfx)


func _return_to_hub_menu() -> void:
	_active_game_id = ""
	if _stardrift_view != null:
		_stardrift_view.visible = false
		_stardrift_view.core.running = false
	if _matrix_view != null:
		_matrix_view.visible = false
	if _harmonic_view != null:
		_harmonic_view.visible = false
		_harmonic_view.core.running = false
	if _game_container != null:
		_game_container.visible = false
	if _hub_panel != null:
		_hub_panel.visible = true
	_refresh_hub_cards()


func _build_ui() -> void:
	# 1. Procedural dark-space holographic backdrop
	_holo_backdrop = _ArcadeBackdropCanvas.new()
	_holo_backdrop.name = "HoloBackdrop"
	_holo_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_holo_backdrop)

	# 2. Optional Wave 2 high-craft lounge illustration (loaded dynamically if present)
	_bg_tex_rect = TextureRect.new()
	_bg_tex_rect.name = "LoungeBgOptional"
	_bg_tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_tex_rect.modulate = Color(1.0, 1.0, 1.0, 0.72)
	_bg_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(LOUNGE_BG_PATH):
		_bg_tex_rect.texture = ResourceLoader.load(LOUNGE_BG_PATH) as Texture2D
		_bg_tex_rect.visible = (_bg_tex_rect.texture != null)
	else:
		_bg_tex_rect.visible = false
	add_child(_bg_tex_rect)

	# 3. Hub Menu Layer
	_hub_panel = MarginContainer.new()
	_hub_panel.name = "HubMenu"
	_hub_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hub_panel.add_theme_constant_override("margin_left", 40)
	_hub_panel.add_theme_constant_override("margin_right", 40)
	_hub_panel.add_theme_constant_override("margin_top", 28)
	_hub_panel.add_theme_constant_override("margin_bottom", 26)
	add_child(_hub_panel)

	var hub_vb: VBoxContainer = VBoxContainer.new()
	hub_vb.add_theme_constant_override("separation", 18)
	_hub_panel.add_child(hub_vb)

	# Top Title Bar
	var top_bar: PanelContainer = PanelContainer.new()
	top_bar.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.030, 0.066, 0.088, 0.84), Color("#D4A853"), 2, 12, 22, 14)
	)
	hub_vb.add_child(top_bar)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 16)
	top_bar.add_child(top_hb)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 4)
	top_hb.add_child(title_vb)

	var main_title: Label = Label.new()
	main_title.text = "K-7 候鸟号 · 船员休闲舱全息娱乐终端"
	main_title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	main_title.add_theme_font_size_override("font_size", 26)
	main_title.add_theme_color_override("font_color", Color("#F8F1E1"))
	title_vb.add_child(main_title)

	var sub_title: Label = Label.new()
	sub_title.text = "星际航行间歇的精工战术与音律演练 · 赢取星际信用点、行星特产与 S 级里程碑纪念卡"
	sub_title.add_theme_font_size_override("font_size", 14)
	sub_title.add_theme_color_override("font_color", Color("#9FD8E6"))
	title_vb.add_child(sub_title)

	# Difficulty Switcher
	var diff_hb: HBoxContainer = HBoxContainer.new()
	diff_hb.add_theme_constant_override("separation", 8)
	top_hb.add_child(diff_hb)

	_diff_std_btn = Button.new()
	_diff_std_btn.text = "标准勘探"
	_diff_std_btn.custom_minimum_size = Vector2(114.0, 40.0)
	_diff_std_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		set_difficulty(MinigameRewards.DIFF_STANDARD)
	)
	diff_hb.add_child(_diff_std_btn)

	_diff_mst_btn = Button.new()
	_diff_mst_btn.text = "深空大师 (+35%)"
	_diff_mst_btn.custom_minimum_size = Vector2(146.0, 40.0)
	_diff_mst_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		set_difficulty(MinigameRewards.DIFF_MASTER)
	)
	diff_hb.add_child(_diff_mst_btn)

	var close_btn: Button = Button.new()
	close_btn.text = "离开终端 [Esc]"
	close_btn.custom_minimum_size = Vector2(138.0, 40.0)
	PrologueTheme.style_danger_button(close_btn)
	close_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		close_hub()
	)
	top_hb.add_child(close_btn)

	# 3 Illustrated Holographic Game Cards
	var cards_hb: HBoxContainer = HBoxContainer.new()
	cards_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_hb.add_theme_constant_override("separation", 20)
	hub_vb.add_child(cards_hb)

	for meta: Dictionary in GAME_CARDS_META:
		cards_hb.add_child(_build_game_card(meta))

	# Footer Reward Toast Bar
	var foot_panel: PanelContainer = PanelContainer.new()
	foot_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.025, 0.056, 0.075, 0.82), Color("#3E8F86"), 1, 10, 18, 10)
	)
	hub_vb.add_child(foot_panel)

	_toast_lbl = Label.new()
	_toast_lbl.text = "提示：每款终端每日享行星加成轮换；首次达成 S 级评级可解锁专属纪念卡牌并获额外 100 星际信用点！"
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_lbl.add_theme_font_size_override("font_size", 14)
	_toast_lbl.add_theme_color_override("font_color", Color("#E6F2F0"))
	foot_panel.add_child(_toast_lbl)

	# 4. Active Mini-Game Views Container
	_game_container = Control.new()
	_game_container.name = "ActiveGameContainer"
	_game_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_game_container.visible = false
	add_child(_game_container)

	_stardrift_view = StarDriftView.new()
	_stardrift_view.name = "StarDriftView"
	_stardrift_view.visible = false
	_stardrift_view.game_completed.connect(_on_minigame_completed)
	_stardrift_view.back_requested.connect(_return_to_hub_menu)
	_game_container.add_child(_stardrift_view)

	_matrix_view = MatrixDuelView.new()
	_matrix_view.name = "MatrixDuelView"
	_matrix_view.visible = false
	_matrix_view.game_completed.connect(_on_minigame_completed)
	_matrix_view.back_requested.connect(_return_to_hub_menu)
	_game_container.add_child(_matrix_view)
	_matrix_view.set_linyan_unlocked(_linyan_joined)

	_harmonic_view = HarmonicCoreView.new()
	_harmonic_view.name = "HarmonicCoreView"
	_harmonic_view.visible = false
	_harmonic_view.game_completed.connect(_on_minigame_completed)
	_harmonic_view.back_requested.connect(_return_to_hub_menu)
	_game_container.add_child(_harmonic_view)

	_refresh_difficulty_buttons()


func _build_game_card(meta: Dictionary) -> PanelContainer:
	var gid: String = str(meta["id"])
	var acc: Color = meta["accent"] as Color
	var acc2: Color = meta["accent_alt"] as Color

	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.028, 0.062, 0.086, 0.85), acc, 2, 14, 18, 16)
	)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	# Bonus badge + Title row
	var top_hb: HBoxContainer = HBoxContainer.new()
	vb.add_child(top_hb)

	var t_lbl: Label = Label.new()
	t_lbl.text = str(meta["title"])
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	t_lbl.add_theme_font_size_override("font_size", 21)
	t_lbl.add_theme_color_override("font_color", Color("#FFF8EB"))
	top_hb.add_child(t_lbl)

	var bonus_lbl: Label = Label.new()
	bonus_lbl.text = "今日行星加成 +25%"
	bonus_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	bonus_lbl.add_theme_font_size_override("font_size", 11)
	bonus_lbl.add_theme_color_override("font_color", Color("#111827"))
	bonus_lbl.add_theme_stylebox_override("normal", PrologueTheme.make_pill(Color("#F0C975"), Color("#FFF3C4"), 8, 3))
	top_hb.add_child(bonus_lbl)
	_bonus_badges[gid] = bonus_lbl

	var en_lbl: Label = Label.new()
	en_lbl.text = str(meta["en"])
	en_lbl.add_theme_font_size_override("font_size", 12)
	en_lbl.add_theme_color_override("font_color", acc)
	vb.add_child(en_lbl)

	# Procedural Holographic Preview Illustration Canvas
	var preview: _GameCardArtCanvas = _GameCardArtCanvas.new()
	preview.icon_kind = str(meta["icon_kind"])
	preview.col_primary = acc
	preview.col_secondary = acc2
	preview.custom_minimum_size = Vector2(0.0, 152.0)
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(preview)

	# Rules summary (CJK Kinsoku wrapped cleanly)
	var rules_lbl: Label = Label.new()
	rules_lbl.text = UiTheme.wrap_cjk_kinsoku(str(meta["rules"]), UiTheme.get_ui_font(), 13, 330.0)
	rules_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules_lbl.custom_minimum_size = Vector2(0.0, 66.0)
	rules_lbl.add_theme_font_size_override("font_size", 13)
	rules_lbl.add_theme_color_override("font_color", Color("#DCE8EC"))
	vb.add_child(rules_lbl)
	_rules_labels[gid] = rules_lbl

	var rew_lbl: Label = Label.new()
	rew_lbl.text = str(meta["reward_hint"])
	rew_lbl.add_theme_font_size_override("font_size", 12)
	rew_lbl.add_theme_color_override("font_color", acc2)
	vb.add_child(rew_lbl)

	var best_lbl: Label = Label.new()
	best_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	best_lbl.add_theme_font_size_override("font_size", 13)
	best_lbl.add_theme_color_override("font_color", Color("#F0C975"))
	vb.add_child(best_lbl)
	_best_labels[gid] = best_lbl

	var launch_btn: Button = Button.new()
	launch_btn.text = "启动终端"
	launch_btn.custom_minimum_size = Vector2(0.0, 44.0)
	PrologueTheme.style_primary_button(launch_btn)
	launch_btn.pressed.connect(func() -> void:
		launch_game(gid)
	)
	vb.add_child(launch_btn)
	return card


func _refresh_difficulty_buttons() -> void:
	if _diff_std_btn == null or _diff_mst_btn == null:
		return
	var is_std: bool = (difficulty == MinigameRewards.DIFF_STANDARD)
	if is_std:
		PrologueTheme.style_primary_button(_diff_std_btn)
		_diff_mst_btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#0E2228"), Color("#4B636B"), 6, 14, 8))
		_diff_mst_btn.add_theme_color_override("font_color", Color("#B9CBD2"))
	else:
		_diff_std_btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#0E2228"), Color("#4B636B"), 6, 14, 8))
		_diff_std_btn.add_theme_color_override("font_color", Color("#B9CBD2"))
		_diff_mst_btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#3B1B4A"), Color("#E879F9"), 6, 14, 8))
		_diff_mst_btn.add_theme_color_override("font_color", Color("#FCE7F3"))


func _refresh_hub_cards() -> void:
	for gid: String in MinigameRewards.ALL_GAMES:
		if _best_labels.has(gid):
			var bl: Label = _best_labels[gid] as Label
			var bscore: int = int(rewards.best_scores.get(gid, 0))
			var brank: String = str(rewards.best_ranks.get(gid, ""))
			var dim_pct: int = int(roundf(rewards.get_diminishing_factor(gid) * 100.0))
			if bscore > 0:
				bl.text = "最佳纪录：%d（评级 %s）｜当前收益倍率 %d%%" % [bscore, brank, dim_pct]
			else:
				bl.text = "尚未挑战 · 首次 S 级解锁里程碑纪念卡"
		if _bonus_badges.has(gid):
			var bb: Label = _bonus_badges[gid] as Label
			bb.visible = (gid == rewards.bonus_game_id)
	if _rules_labels.has(MinigameRewards.GAME_MATRIX_DUEL):
		var mlbl: Label = _rules_labels[MinigameRewards.GAME_MATRIX_DUEL] as Label
		var m_rules: String = "与 K-7 船员（7、托马、伊内斯、老陈、苗岚、林砚、312 留声模拟）展开 3×3 全息量子芯片对弈！高通量边压制翻转，三格同元素触发纯元链翻！" if _linyan_joined else "与 K-7 船员（7、托马、伊内斯、老陈、苗岚、312 留声模拟）展开 3×3 全息量子芯片对弈！高通量边压制翻转，三格同元素触发纯元链翻！"
		mlbl.text = UiTheme.wrap_cjk_kinsoku(m_rules, UiTheme.get_ui_font(), 13, 330.0)


func _on_minigame_completed(summary: Dictionary) -> void:
	var gid: String = str(summary.get("game_id", _active_game_id))
	var score_v: int = int(summary.get("score", 0))
	var rank_v: String = str(summary.get("rank", "C"))
	var diff_v: String = str(summary.get("difficulty", difficulty))
	var elapsed_v: float = float(summary.get("elapsed", 10.0))
	var tag_v: String = str(summary.get("sector_id", rewards.current_planet_tag))
	var payload: Dictionary = rewards.settle_run(gid, score_v, rank_v, diff_v, elapsed_v, tag_v, false)
	_refresh_hub_cards()

	var credits: int = int(payload.get("star_credits", 0))
	var cards: Array = payload.get("unlock_card_ids", []) as Array
	var unlock_note: String = (" · 解锁纪念卡：%s！" % ", ".join(PackedStringArray(cards))) if not cards.is_empty() else ""
	if _toast_lbl != null:
		_toast_lbl.text = "奖励已发放：+%d 星际信用点（评级 %s · 得分 %d）%s" % [credits, rank_v, score_v, unlock_note]
		_toast_timer = 8.0
	reward_claimed.emit(payload)


func _process(delta: float) -> void:
	if not visible:
		return
	if _toast_timer > 0.0:
		_toast_timer = maxf(0.0, _toast_timer - delta)
	if _holo_backdrop != null and DisplayServer.get_name() != "headless":
		_holo_backdrop.t += delta
		_holo_backdrop.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey):
		return
	var ke: InputEventKey = event as InputEventKey
	if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if _active_game_id != "":
			_return_to_hub_menu()
		else:
			close_hub()


class _ArcadeBackdropCanvas extends Control:
	var t: float = 0.0
	var _stars: Array[Dictionary] = []

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var r: RandomNumberGenerator = RandomNumberGenerator.new()
		r.seed = 20260417
		for _i: int in range(85):
			_stars.append({
				"x": r.randf(),
				"y": r.randf(),
				"sz": r.randf_range(0.8, 2.4),
				"sp": r.randf_range(0.004, 0.014),
				"ph": r.randf_range(0.0, TAU),
			})

	func _draw() -> void:
		if size.x < 10.0 or size.y < 10.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color("#050E16"), true)
		# Holographic space nebula accents
		draw_circle(Vector2(size.x * 0.18, size.y * 0.28), size.y * 0.38, Color(0.58, 0.25, 0.85, 0.09))
		draw_circle(Vector2(size.x * 0.82, size.y * 0.72), size.y * 0.42, Color(0.18, 0.72, 0.74, 0.09))
		for s: Dictionary in _stars:
			var px: float = fposmod(float(s["x"]) - t * float(s["sp"]), 1.0) * size.x
			var py: float = float(s["y"]) * size.y
			var al: float = 0.35 + 0.45 * (0.5 + 0.5 * sin(t * 2.2 + float(s["ph"])))
			draw_circle(Vector2(px, py), float(s["sz"]), Color(0.88, 0.96, 1.0, al))
		# Subtle horizontal scanlines
		var step_y: float = 28.0
		var y: float = fposmod(t * 18.0, step_y)
		while y < size.y:
			draw_line(Vector2(0.0, y), Vector2(size.x, y), Color(0.40, 0.88, 0.94, 0.032), 1.0)
			y += step_y


class _GameCardArtCanvas extends Control:
	var icon_kind: String = "stardrift"
	var col_primary: Color = Color("#E879F9")
	var col_secondary: Color = Color("#67E8F9")

	func _draw() -> void:
		if size.x < 20.0 or size.y < 20.0:
			return
		var rect: Rect2 = Rect2(Vector2.ZERO, size)
		draw_rect(rect, Color(0.015, 0.030, 0.052, 0.96), true)
		draw_rect(rect, Color(col_primary.r, col_primary.g, col_primary.b, 0.40), false, 1.4)
		var c: Vector2 = rect.get_center()
		var rad: float = minf(size.x, size.y) * 0.36

		# Ambient radial glow
		draw_circle(c, rad * 1.45, Color(col_primary.r, col_primary.g, col_primary.b, 0.12))
		draw_circle(c, rad * 0.95, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.12))

		if icon_kind == "stardrift":
			# Orbit arc + faceted crystal + sleek shuttle
			draw_arc(c, rad * 1.1, -0.8, 2.2, 32, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.55), 2.0, true)
			var shut: PackedVector2Array = PackedVector2Array([
				c + Vector2(rad * 0.72, -rad * 0.18),
				c + Vector2(-rad * 0.42, -rad * 0.48),
				c + Vector2(-rad * 0.18, 0.0),
				c + Vector2(-rad * 0.42, rad * 0.48),
			])
			draw_colored_polygon(shut, Color("#E2F1F8"))
			draw_polyline(shut + PackedVector2Array([shut[0]]), col_secondary, 2.2, true)
			var crys_c: Vector2 = c + Vector2(rad * 0.82, rad * 0.42)
			var crys: PackedVector2Array = PackedVector2Array([
				crys_c + Vector2(0.0, -16.0),
				crys_c + Vector2(12.0, 0.0),
				crys_c + Vector2(0.0, 16.0),
				crys_c + Vector2(-12.0, 0.0),
			])
			draw_colored_polygon(crys, col_primary)
		elif icon_kind == "matrix":
			# 3x3 holographic mini-grid with glowing diagonal resonance line
			var cell: float = rad * 0.62
			var ox: float = c.x - cell * 1.5
			var oy: float = c.y - cell * 1.5
			for r: int in range(3):
				for col_i: int in range(3):
					var cr: Rect2 = Rect2(ox + float(col_i) * cell + 3.0, oy + float(r) * cell + 3.0, cell - 6.0, cell - 6.0)
					var diag: bool = (r == col_i)
					draw_rect(cr, Color(col_primary.r, col_primary.g, col_primary.b, 0.34 if diag else 0.10), true)
					draw_rect(cr, col_primary if diag else col_secondary, false, 1.8 if diag else 1.1)
			draw_line(Vector2(ox + cell * 0.5, oy + cell * 0.5), Vector2(ox + cell * 2.5, oy + cell * 2.5), Color("#FFF6D6"), 3.0, true)
		else:
			# Concentric astrolabe harmonic rings + sine wave
			draw_arc(c, rad * 1.05, 0.0, TAU, 40, Color(col_primary.r, col_primary.g, col_primary.b, 0.85), 2.4, true)
			draw_arc(c, rad * 0.68, 0.0, TAU, 36, Color(col_secondary.r, col_secondary.g, col_secondary.b, 0.85), 2.2, true)
			draw_arc(c, rad * 0.34, 0.0, TAU, 24, Color("#F0C975"), 2.0, true)
			var wpts: PackedVector2Array = PackedVector2Array()
			for i: int in range(25):
				var u: float = float(i) / 24.0
				var x: float = lerpf(16.0, size.x - 16.0, u)
				var y: float = c.y + sin(u * TAU * 3.0) * (rad * 0.38)
				wpts.append(Vector2(x, y))
			draw_polyline(wpts, Color("#FFF4D2"), 2.0, true)
