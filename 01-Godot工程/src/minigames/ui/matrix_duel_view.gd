class_name MatrixDuelView
extends Control

## 迷你游戏 2 视图：《逆熵矩阵博弈 · Negentropy Matrix Duel》
## 3×3 全息量子芯片战术棋盘 + 7 位船员对手（含立绘与性格对白）+ 元素谐振光束与四向通量数值卡片。

signal game_completed(summary: Dictionary)
signal back_requested

var core: MatrixDuelCore = MatrixDuelCore.new()
var sfx: MinigameSfx = null

var _opponent_id: String = "seven"
var _difficulty: String = MinigameRewards.DIFF_STANDARD
var _linyan_unlocked: bool = true
var _selected_hand_idx: int = 0
var _ai_think_timer: float = -1.0
var _emitted_completion: bool = false
var _match_elapsed: float = 0.0

var _board_canvas: _MatrixBoardCanvas = null
var _hand_box: HBoxContainer = null
var _crew_btns: Dictionary = {}
var _opp_name_lbl: Label = null
var _opp_title_lbl: Label = null
var _opp_portrait: TextureRect = null
var _bark_lbl: Label = null
var _score_lbl: Label = null
var _turn_lbl: Label = null
var _result_bar: PanelContainer = null
var _result_lbl: Label = null

var _flash_cells: Dictionary = {} # cell_idx -> float life
var _resonance_beams: Array[Dictionary] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	_build_ui()


func set_linyan_unlocked(unlocked: bool) -> void:
	_linyan_unlocked = unlocked
	if not _linyan_unlocked and _opponent_id == "linyan":
		_opponent_id = "seven"
	_refresh_crew_buttons()


func get_available_opponent_ids() -> Array[String]:
	var out: Array[String] = []
	for cid: String in MatrixDuelCore.CREW_ORDER:
		if cid == "linyan" and not _linyan_unlocked:
			continue
		out.append(cid)
	return out


func start_session(p_opponent_id: String, p_difficulty: String, p_sfx: MinigameSfx) -> void:
	sfx = p_sfx
	var chosen: String = p_opponent_id if MatrixDuelCore.CREW_PROFILES.has(p_opponent_id) else "seven"
	if chosen == "linyan" and not _linyan_unlocked:
		chosen = "seven"
	_opponent_id = chosen
	_difficulty = p_difficulty
	_start_match()


func _start_match() -> void:
	_selected_hand_idx = 0
	_ai_think_timer = -1.0
	_emitted_completion = false
	_match_elapsed = 0.0
	_flash_cells.clear()
	_resonance_beams.clear()
	if _result_bar != null:
		_result_bar.visible = false
	core.start_match(_opponent_id, _difficulty, int(Time.get_ticks_msec() & 0x7FFFFFFF) + 31)
	_refresh_crew_buttons()
	_refresh_all()


func _build_ui() -> void:
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 16)
	add_child(m)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 10)
	m.add_child(root_vb)

	# Header
	var hdr_panel: PanelContainer = PanelContainer.new()
	hdr_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.035, 0.078, 0.098, 0.94), Color("#D4A853"), 1, 10, 18, 10)
	)
	root_vb.add_child(hdr_panel)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	hdr_panel.add_child(hdr)

	var tvb: VBoxContainer = VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.add_theme_constant_override("separation", 2)
	hdr.add_child(tvb)

	var title: Label = Label.new()
	title.text = "逆熵矩阵博弈 · Negentropy Matrix Duel"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#F8F1E1"))
	tvb.add_child(title)

	var rule_sub: Label = Label.new()
	rule_sub.text = "选定手牌芯片点击空位落子：高通量边压制翻转邻格；3 格同元素触发「纯元谐振链翻」，3 格异元素触发「三元全边 +1」"
	rule_sub.add_theme_font_size_override("font_size", 12)
	rule_sub.add_theme_color_override("font_color", Color("#B7D3D0"))
	tvb.add_child(rule_sub)

	var restart_btn: Button = Button.new()
	restart_btn.text = "重开本局"
	restart_btn.custom_minimum_size = Vector2(96.0, 34.0)
	restart_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		_start_match()
	)
	hdr.add_child(restart_btn)

	var back_btn: Button = Button.new()
	back_btn.text = "返回大厅 [Esc]"
	back_btn.custom_minimum_size = Vector2(128.0, 34.0)
	back_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		back_requested.emit()
	)
	hdr.add_child(back_btn)

	# Crew Selector Strip
	var crew_bar: HBoxContainer = HBoxContainer.new()
	crew_bar.add_theme_constant_override("separation", 8)
	root_vb.add_child(crew_bar)

	var opp_lbl: Label = Label.new()
	opp_lbl.text = "选择船员对手："
	opp_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	opp_lbl.add_theme_font_size_override("font_size", 13)
	opp_lbl.add_theme_color_override("font_color", Color("#D4A853"))
	crew_bar.add_child(opp_lbl)

	for cid: String in MatrixDuelCore.CREW_ORDER:
		var prof: Dictionary = MatrixDuelCore.CREW_PROFILES[cid] as Dictionary
		var cb: Button = Button.new()
		cb.text = str(prof["name"])
		cb.custom_minimum_size = Vector2(88.0, 32.0)
		var cid_cap: String = cid
		cb.pressed.connect(func() -> void:
			_opponent_id = cid_cap
			if sfx != null:
				sfx.play("ui_click")
			_start_match()
		)
		crew_bar.add_child(cb)
		_crew_btns[cid] = cb

	# Main Body: Left Board + Right Opponent Info & Telemetry
	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 18)
	root_vb.add_child(body_hb)

	# Board Container
	var board_panel: PanelContainer = PanelContainer.new()
	board_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_panel.size_flags_stretch_ratio = 1.35
	board_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.018, 0.044, 0.058, 0.96), Color("#55C7B8"), 2, 12, 10, 10)
	)
	body_hb.add_child(board_panel)

	_board_canvas = _MatrixBoardCanvas.new()
	_board_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_board_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_board_canvas.owner_view = self
	_board_canvas.cell_clicked.connect(_on_board_cell_clicked)
	board_panel.add_child(_board_canvas)

	# Right Column: Opponent Portrait + Bark + Telemetry + Result Banner
	var right_vb: VBoxContainer = VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.size_flags_stretch_ratio = 0.85
	right_vb.add_theme_constant_override("separation", 10)
	body_hb.add_child(right_vb)

	var opp_card: PanelContainer = PanelContainer.new()
	opp_card.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.032, 0.072, 0.090, 0.94), Color("#D4A853"), 1, 10, 14, 12)
	)
	right_vb.add_child(opp_card)

	var opp_hb: HBoxContainer = HBoxContainer.new()
	opp_hb.add_theme_constant_override("separation", 12)
	opp_card.add_child(opp_hb)

	_opp_portrait = TextureRect.new()
	_opp_portrait.custom_minimum_size = Vector2(82.0, 82.0)
	_opp_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_opp_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	opp_hb.add_child(_opp_portrait)

	var opp_info: VBoxContainer = VBoxContainer.new()
	opp_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opp_info.add_theme_constant_override("separation", 4)
	opp_hb.add_child(opp_info)

	_opp_name_lbl = Label.new()
	_opp_name_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_opp_name_lbl.add_theme_font_size_override("font_size", 20)
	_opp_name_lbl.add_theme_color_override("font_color", Color("#F0C975"))
	opp_info.add_child(_opp_name_lbl)

	_opp_title_lbl = Label.new()
	_opp_title_lbl.add_theme_font_size_override("font_size", 13)
	_opp_title_lbl.add_theme_color_override("font_color", Color("#9FD8E6"))
	opp_info.add_child(_opp_title_lbl)

	# Dialogue Bark Box
	var bark_panel: PanelContainer = PanelContainer.new()
	bark_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.025, 0.058, 0.074, 0.94), Color("#3E8F86"), 1, 10, 14, 12)
	)
	right_vb.add_child(bark_panel)

	_bark_lbl = Label.new()
	_bark_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bark_lbl.custom_minimum_size = Vector2(0.0, 68.0)
	_bark_lbl.add_theme_font_size_override("font_size", 14)
	_bark_lbl.add_theme_color_override("font_color", Color("#F5EFE2"))
	bark_panel.add_child(_bark_lbl)

	# Telemetry Panel
	var stat_panel: PanelContainer = PanelContainer.new()
	stat_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.028, 0.062, 0.080, 0.92), Color("#6E5A36"), 1, 10, 14, 12)
	)
	right_vb.add_child(stat_panel)

	var stat_vb: VBoxContainer = VBoxContainer.new()
	stat_vb.add_theme_constant_override("separation", 6)
	stat_panel.add_child(stat_vb)

	_turn_lbl = Label.new()
	_turn_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_turn_lbl.add_theme_font_size_override("font_size", 16)
	_turn_lbl.add_theme_color_override("font_color", Color("#55C7B8"))
	stat_vb.add_child(_turn_lbl)

	_score_lbl = Label.new()
	_score_lbl.add_theme_font_size_override("font_size", 14)
	_score_lbl.add_theme_color_override("font_color", Color("#EDF2F7"))
	stat_vb.add_child(_score_lbl)

	# Result Banner (shown at match end)
	_result_bar = PanelContainer.new()
	_result_bar.visible = false
	_result_bar.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.055, 0.115, 0.125, 0.96), Color("#F0C975"), 2, 10, 14, 12)
	)
	right_vb.add_child(_result_bar)

	var res_vb: VBoxContainer = VBoxContainer.new()
	res_vb.add_theme_constant_override("separation", 8)
	_result_bar.add_child(res_vb)

	_result_lbl = Label.new()
	_result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_result_lbl.add_theme_font_size_override("font_size", 15)
	_result_lbl.add_theme_color_override("font_color", Color("#F0C975"))
	res_vb.add_child(_result_lbl)

	var rematch_btn: Button = Button.new()
	rematch_btn.text = "再来一局"
	rematch_btn.custom_minimum_size = Vector2(120.0, 36.0)
	PrologueTheme.style_primary_button(rematch_btn)
	rematch_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_launch")
		_start_match()
	)
	res_vb.add_child(rematch_btn)

	# Bottom Player Hand Rack
	var hand_panel: PanelContainer = PanelContainer.new()
	hand_panel.custom_minimum_size = Vector2(0.0, 136.0)
	hand_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.022, 0.052, 0.068, 0.94), Color("#D4A853"), 1, 10, 14, 10)
	)
	root_vb.add_child(hand_panel)

	_hand_box = HBoxContainer.new()
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand_box.add_theme_constant_override("separation", 12)
	hand_panel.add_child(_hand_box)


func _refresh_crew_buttons() -> void:
	for cid_var: Variant in _crew_btns.keys():
		var cid: String = str(cid_var)
		var b: Button = _crew_btns[cid_var] as Button
		if cid == "linyan":
			b.visible = _linyan_unlocked
			b.disabled = not _linyan_unlocked
		var prof: Dictionary = MatrixDuelCore.CREW_PROFILES[cid] as Dictionary
		var acc: Color = prof["accent"] as Color
		if cid == _opponent_id:
			b.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color(acc.r * 0.35, acc.g * 0.35, acc.b * 0.35, 0.95), acc, 6, 10, 4))
			b.add_theme_color_override("font_color", Color("#FFFFFF"))
		else:
			b.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#0D2429"), Color("#3E5E63"), 6, 10, 4))
			b.add_theme_color_override("font_color", Color("#BFD3D4"))


func _process(delta: float) -> void:
	if not visible:
		return
	if not core.finished:
		_match_elapsed += delta
	if _ai_think_timer >= 0.0:
		_ai_think_timer -= delta
		if _ai_think_timer <= 0.0:
			_ai_think_timer = -1.0
			_run_ai_move()

	var next_fl: Dictionary = {}
	for k_var: Variant in _flash_cells.keys():
		var nl: float = float(_flash_cells[k_var]) - delta
		if nl > 0.0:
			next_fl[k_var] = nl
	_flash_cells = next_fl

	var next_beams: Array[Dictionary] = []
	for bm: Dictionary in _resonance_beams:
		var bl: float = float(bm["life"]) - delta
		if bl > 0.0:
			bm["life"] = bl
			next_beams.append(bm)
	_resonance_beams = next_beams

	if _board_canvas != null and DisplayServer.get_name() != "headless":
		_board_canvas.anim_t += delta
		_board_canvas.queue_redraw()


func _on_board_cell_clicked(cell_idx: int) -> void:
	if core.finished or core.turn_owner != MatrixDuelCore.OWNER_PLAYER:
		return
	if _selected_hand_idx < 0 or _selected_hand_idx >= core.player_hand.size():
		_selected_hand_idx = 0
	if not core.can_place(MatrixDuelCore.OWNER_PLAYER, _selected_hand_idx, cell_idx):
		return
	var res: Dictionary = core.place_chip(MatrixDuelCore.OWNER_PLAYER, _selected_hand_idx, cell_idx)
	_handle_move_result(res)
	if _selected_hand_idx >= core.player_hand.size():
		_selected_hand_idx = maxi(0, core.player_hand.size() - 1)
	if not core.finished and core.turn_owner == MatrixDuelCore.OWNER_AI:
		_ai_think_timer = 0.42
	_refresh_all()


func _run_ai_move() -> void:
	if core.finished or core.turn_owner != MatrixDuelCore.OWNER_AI:
		return
	var res: Dictionary = core.execute_ai_turn()
	_handle_move_result(res)
	_refresh_all()


func _handle_move_result(res: Dictionary) -> void:
	if not bool(res.get("ok", false)):
		return
	if sfx != null:
		sfx.play("chip_place")
	_flash_cells[int(res["cell"])] = 0.55
	var flips: Array = res.get("flipped", []) as Array
	var cflips: Array = res.get("chain_flips", []) as Array
	if not flips.is_empty() or not cflips.is_empty():
		if sfx != null:
			sfx.play("chip_flip")
		for fi: Variant in flips:
			_flash_cells[int(fi)] = 0.72
		for cfi: Variant in cflips:
			_flash_cells[int(cfi)] = 0.90
	var resos: Array = res.get("resonances", []) as Array
	if not resos.is_empty():
		if sfx != null:
			sfx.play("resonance")
		for r: Variant in resos:
			var rd: Dictionary = r as Dictionary
			_resonance_beams.append({
				"cells": rd.get("cells", []),
				"owner": int(res["owner"]),
				"label": str(rd.get("label", "谐振线")),
				"life": 1.35,
			})
	if core.finished and not _emitted_completion:
		_emitted_completion = true
		if sfx != null:
			sfx.play("victory")
		var summary: Dictionary = core.get_summary()
		summary["elapsed"] = maxf(5.0, _match_elapsed)
		var win_txt: String = "胜利！" if core.winner == MatrixDuelCore.OWNER_PLAYER else ("平局！" if core.winner == MatrixDuelCore.OWNER_NONE else "惜败")
		_result_lbl.text = "%s　评级 %s　总积分 %d（占格 %d:%d · 翻转 %d · 谐振 %d）" % [
			win_txt,
			str(summary["rank"]),
			int(summary["score"]),
			int(summary["player_cells"]),
			int(summary["ai_cells"]),
			int(summary["flips"]),
			int(summary["resonances"]),
		]
		_result_bar.visible = true
		game_completed.emit(summary)


func _refresh_all() -> void:
	var prof: Dictionary = MatrixDuelCore.CREW_PROFILES[_opponent_id] as Dictionary
	_opp_name_lbl.text = str(prof["name"])
	_opp_title_lbl.text = str(prof["title"])
	var ptex: Texture2D = PrologueTheme.load_portrait(str(prof.get("portrait_id", "")))
	_opp_portrait.texture = ptex
	_opp_portrait.visible = (ptex != null)
	_bark_lbl.text = UiTheme.wrap_cjk_kinsoku("「%s」" % core.last_bark, UiTheme.get_ui_font(), 14, 340.0)

	var counts: Dictionary = core.get_control_counts()
	if core.finished:
		_turn_lbl.text = "对局已结束"
	elif core.turn_owner == MatrixDuelCore.OWNER_PLAYER:
		_turn_lbl.text = "你的回合 · 请在下方选一枚芯片落子"
	else:
		_turn_lbl.text = "%s 正在计算矩阵通量……" % str(prof["name"])
	_score_lbl.text = "占格：我方 %d  vs  %s %d\n当前战绩积分：%d（翻转 %d · 谐振 %d）" % [
		int(counts["player"]),
		str(prof["name"]),
		int(counts["ai"]),
		core.compute_final_score(),
		core.player_flips_total,
		core.player_resonances,
	]
	_rebuild_hand_buttons()
	if _board_canvas != null:
		_board_canvas.queue_redraw()


func _rebuild_hand_buttons() -> void:
	if _hand_box == null:
		return
	for ch: Node in _hand_box.get_children():
		ch.queue_free()
	for i: int in range(core.player_hand.size()):
		var chip: Dictionary = core.player_hand[i] as Dictionary
		var elem: String = str(chip["element"])
		var ecol: Color = UiTheme.element_color(elem)
		var is_sel: bool = (i == _selected_hand_idx)
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(182.0, 108.0)
		btn.text = "%s [%s]\n↑%d  ←%d  →%d  ↓%d\n%s" % [
			str(chip["name"]),
			UiTheme.element_cn(elem),
			int(chip["n"]),
			int(chip["w"]),
			int(chip["e"]),
			int(chip["s"]),
			str(chip["tag"]),
		]
		var bg: Color = Color(ecol.r * 0.28, ecol.g * 0.28, ecol.b * 0.28, 0.96) if is_sel else Color(0.04, 0.09, 0.11, 0.92)
		var bd: Color = Color("#F0C975") if is_sel else ecol
		btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(bg, bd, 8, 10, 8))
		btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color(ecol.r * 0.34, ecol.g * 0.34, ecol.b * 0.34, 0.96), Color("#FCE29B"), 8, 10, 8))
		btn.add_theme_color_override("font_color", Color("#FFFFFF") if is_sel else Color("#E6EFF2"))
		btn.add_theme_font_size_override("font_size", 13)
		var idx_cap: int = i
		btn.pressed.connect(func() -> void:
			_selected_hand_idx = idx_cap
			if sfx != null:
				sfx.play("ui_click")
			_rebuild_hand_buttons()
		)
		_hand_box.add_child(btn)


class _MatrixBoardCanvas extends Control:
	signal cell_clicked(cell_idx: int)

	var owner_view: MatrixDuelView = null
	var anim_t: float = 0.0
	var _hover_cell: int = -1

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			var nc: int = _cell_at(mm.position)
			if nc != _hover_cell:
				_hover_cell = nc
				queue_redraw()
		elif event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				var ci: int = _cell_at(mb.position)
				if ci >= 0:
					cell_clicked.emit(ci)

	func _board_rect() -> Rect2:
		var side: float = minf(size.x, size.y) - 24.0
		var ox: float = (size.x - side) * 0.5
		var oy: float = (size.y - side) * 0.5
		return Rect2(ox, oy, side, side)

	func _cell_at(p: Vector2) -> int:
		var br: Rect2 = _board_rect()
		if not br.has_point(p) or br.size.x <= 10.0:
			return -1
		var cw: float = br.size.x / 3.0
		var col: int = clampi(int((p.x - br.position.x) / cw), 0, 2)
		var row: int = clampi(int((p.y - br.position.y) / cw), 0, 2)
		return row * 3 + col

	func _draw() -> void:
		if owner_view == null or size.x < 40.0 or size.y < 40.0:
			return
		var core: MatrixDuelCore = owner_view.core
		var br: Rect2 = _board_rect()
		var cw: float = br.size.x / 3.0
		var f_bold: Font = UiTheme.get_ui_font_bold()
		var f_reg: Font = UiTheme.get_ui_font()

		# Subtle holographic circuit background
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.014, 0.032, 0.044, 0.96), true)
		var cx: float = br.position.x + br.size.x * 0.5
		var cy: float = br.position.y + br.size.y * 0.5
		draw_arc(Vector2(cx, cy), br.size.x * 0.58, 0.0, TAU, 48, Color(0.33, 0.78, 0.72, 0.14), 1.6, true)

		for idx: int in range(MatrixDuelCore.BOARD_SIZE):
			var r: int = idx / 3
			var c: int = idx % 3
			var cell_rect: Rect2 = Rect2(br.position.x + float(c) * cw + 6.0, br.position.y + float(r) * cw + 6.0, cw - 12.0, cw - 12.0)
			var chip: Dictionary = core.board[idx] as Dictionary
			var is_hover: bool = (idx == _hover_cell and chip.is_empty() and not core.finished and core.turn_owner == MatrixDuelCore.OWNER_PLAYER)
			var fl: float = float(owner_view._flash_cells.get(idx, 0.0))

			if chip.is_empty():
				var bg_e: Color = Color(0.06, 0.16, 0.19, 0.86) if is_hover else Color(0.025, 0.065, 0.082, 0.85)
				var bd_e: Color = Color("#F0C975") if is_hover else Color("#2B6A6E")
				draw_rect(cell_rect, bg_e, true)
				draw_rect(cell_rect, bd_e, false, 2.0 if is_hover else 1.2)
				# Subtle center reticle
				var cc: Vector2 = cell_rect.get_center()
				draw_arc(cc, 14.0, 0.0, TAU, 20, Color(bd_e.r, bd_e.g, bd_e.b, 0.35), 1.2, true)
			else:
				var owner: int = int(chip["owner"])
				var elem: String = str(chip["element"])
				var ecol: Color = UiTheme.element_color(elem)
				var base_col: Color = Color(0.06, 0.24, 0.28, 0.96) if owner == MatrixDuelCore.OWNER_PLAYER else Color(0.28, 0.09, 0.16, 0.96)
				var rim_col: Color = Color("#55E6C8") if owner == MatrixDuelCore.OWNER_PLAYER else Color("#F472B6")
				if fl > 0.0:
					base_col = base_col.lerp(Color("#FFF5D1"), clampf(fl * 0.55, 0.0, 0.55))
				draw_rect(cell_rect, base_col, true)
				draw_rect(cell_rect, rim_col, false, 2.6)
				# Inner elemental bevel frame
				var inner: Rect2 = cell_rect.grow(-5.0)
				draw_rect(inner, Color(ecol.r, ecol.g, ecol.b, 0.55), false, 1.4)

				var cc2: Vector2 = cell_rect.get_center()
				draw_circle(cc2, minf(cell_rect.size.x, cell_rect.size.y) * 0.24, Color(ecol.r, ecol.g, ecol.b, 0.24))
				draw_string(f_bold, Vector2(cell_rect.position.x + 8.0, cc2.y - 2.0), str(chip["name"]), HORIZONTAL_ALIGNMENT_CENTER, cell_rect.size.x - 16.0, 14, Color("#FFF8EB"))
				draw_string(f_reg, Vector2(cell_rect.position.x + 8.0, cc2.y + 15.0), UiTheme.element_cn(elem), HORIZONTAL_ALIGNMENT_CENTER, cell_rect.size.x - 16.0, 12, ecol)

				# Directional N/E/S/W flux numbers
				var pad_n: float = 18.0
				_draw_flux_badge(Vector2(cc2.x, cell_rect.position.y + pad_n), int(chip["n"]), rim_col, f_bold)
				_draw_flux_badge(Vector2(cc2.x, cell_rect.end.y - pad_n + 4.0), int(chip["s"]), rim_col, f_bold)
				_draw_flux_badge(Vector2(cell_rect.position.x + pad_n, cc2.y + 5.0), int(chip["w"]), rim_col, f_bold)
				_draw_flux_badge(Vector2(cell_rect.end.x - pad_n, cc2.y + 5.0), int(chip["e"]), rim_col, f_bold)

		# Resonance Line Beams
		for bm: Dictionary in owner_view._resonance_beams:
			var cells: Array = bm.get("cells", []) as Array
			if cells.size() < 3:
				continue
			var c0: int = int(cells[0])
			var c2: int = int(cells[2])
			var p0: Vector2 = Vector2(br.position.x + (float(c0 % 3) + 0.5) * cw, br.position.y + (float(c0 / 3) + 0.5) * cw)
			var p2: Vector2 = Vector2(br.position.x + (float(c2 % 3) + 0.5) * cw, br.position.y + (float(c2 / 3) + 0.5) * cw)
			var al: float = clampf(float(bm["life"]) / 1.35, 0.0, 1.0)
			var bcol: Color = Color(0.35, 0.96, 0.80, al) if int(bm["owner"]) == MatrixDuelCore.OWNER_PLAYER else Color(1.0, 0.45, 0.65, al)
			draw_line(p0, p2, Color(bcol.r, bcol.g, bcol.b, al * 0.45), 14.0, true)
			draw_line(p0, p2, Color(1.0, 0.98, 0.90, al), 4.0, true)

	func _draw_flux_badge(pos: Vector2, val: int, col: Color, fnt: Font) -> void:
		draw_circle(pos - Vector2(0.0, 4.0), 11.0, Color(0.02, 0.05, 0.07, 0.88))
		draw_arc(pos - Vector2(0.0, 4.0), 11.0, 0.0, TAU, 16, col, 1.4, true)
		draw_string(fnt, pos - Vector2(12.0, 0.0), str(val), HORIZONTAL_ALIGNMENT_CENTER, 24.0, 13, Color("#FFF7E4"))
