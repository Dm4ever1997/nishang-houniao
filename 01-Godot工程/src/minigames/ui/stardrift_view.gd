class_name StarDriftView
extends Control

## 迷你游戏 1 视图：《星轨跃迁勘探 · Star-Drift Pulse Scanner》
## 60fps 全矢量程序化渲染：多层视差星场、粉紫/赤沙/熔金星云辉光、金属倒角微型穿梭艇、
## 相位冲刺残影、全息牵引光束、晶簇旋转高光、预警离子雷与太阳耀斑等离子光束。

signal game_completed(summary: Dictionary)
signal back_requested

var core: StarDriftCore = StarDriftCore.new()
var sfx: MinigameSfx = null

var _sector_id: String = "pink_nebula"
var _difficulty: String = MinigameRewards.DIFF_STANDARD
var _canvas: _StarDriftCanvas = null
var _score_lbl: Label = null
var _timer_lbl: Label = null
var _combo_lbl: Label = null
var _hull_lbl: Label = null
var _dash_lbl: Label = null
var _tractor_lbl: Label = null
var _sector_btns: Dictionary = {}
var _result_overlay: PanelContainer = null
var _result_title: Label = null
var _result_body: Label = null
var _mouse_steer_active: bool = false
var _pending_dash: bool = false
var _pending_tractor: bool = false
var _popups: Array[Dictionary] = []
var _blasts: Array[Dictionary] = []
var _shake_time: float = 0.0
var _emitted_completion: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	_build_ui()


func start_session(p_sector_id: String, p_difficulty: String, p_sfx: MinigameSfx) -> void:
	sfx = p_sfx
	_sector_id = p_sector_id if StarDriftCore.SECTOR_THEMES.has(p_sector_id) else "pink_nebula"
	_difficulty = p_difficulty
	_start_round()


func _start_round() -> void:
	_popups.clear()
	_blasts.clear()
	_shake_time = 0.0
	_emitted_completion = false
	_pending_dash = false
	_pending_tractor = false
	if _result_overlay != null:
		_result_overlay.visible = false
	core.start_round(_sector_id, _difficulty, int(Time.get_ticks_msec() & 0x7FFFFFFF) + 17)
	_refresh_sector_buttons()
	_refresh_hud()
	if _canvas != null:
		_canvas.queue_redraw()


func _build_ui() -> void:
	var root_margin: MarginContainer = MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 24)
	root_margin.add_theme_constant_override("margin_right", 24)
	root_margin.add_theme_constant_override("margin_top", 16)
	root_margin.add_theme_constant_override("margin_bottom", 16)
	add_child(root_margin)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	root_margin.add_child(vb)

	# Top Glassmorphism Header Bar
	var hdr_panel: PanelContainer = PanelContainer.new()
	hdr_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.035, 0.075, 0.110, 0.92), Color("#67E8F9"), 1, 10, 18, 10)
	)
	vb.add_child(hdr_panel)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 14)
	hdr_panel.add_child(hdr)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", 2)
	hdr.add_child(title_vb)

	var title: Label = Label.new()
	title.text = "星轨跃迁勘探 · Star-Drift Pulse Scanner"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#F8F1E1"))
	title_vb.add_child(title)

	var ctrl_hint: Label = Label.new()
	ctrl_hint.text = "WASD/鼠标牵引航向 · [Space/Shift/右键] 相位冲刺(无敌穿障) · [E/左键] 磁力牵引脉冲"
	ctrl_hint.add_theme_font_size_override("font_size", 12)
	ctrl_hint.add_theme_color_override("font_color", Color("#9FD8E6"))
	title_vb.add_child(ctrl_hint)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	# Sector Selector Pills
	for sid: String in ["mars_belt", "venus_storm", "pink_nebula"]:
		var td: Dictionary = StarDriftCore.SECTOR_THEMES[sid] as Dictionary
		var b: Button = Button.new()
		b.text = str(td["name"]).left(4)
		b.custom_minimum_size = Vector2(90.0, 34.0)
		var sid_cap: String = sid
		b.pressed.connect(func() -> void:
			_sector_id = sid_cap
			if sfx != null:
				sfx.play("ui_click")
			_start_round()
		)
		hdr.add_child(b)
		_sector_btns[sid] = b

	var retry_btn: Button = Button.new()
	retry_btn.text = "重开"
	retry_btn.custom_minimum_size = Vector2(76.0, 34.0)
	retry_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		_start_round()
	)
	hdr.add_child(retry_btn)

	var back_btn: Button = Button.new()
	back_btn.text = "返回大厅 [Esc]"
	back_btn.custom_minimum_size = Vector2(126.0, 34.0)
	back_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		back_requested.emit()
	)
	hdr.add_child(back_btn)

	# Telemetry HUD Strip
	var hud_hb: HBoxContainer = HBoxContainer.new()
	hud_hb.add_theme_constant_override("separation", 12)
	vb.add_child(hud_hb)

	_score_lbl = _make_hud_pill(hud_hb, "积分：0", Color("#F0C975"))
	_timer_lbl = _make_hud_pill(hud_hb, "剩余：45.0s", Color("#67E8F9"))
	_combo_lbl = _make_hud_pill(hud_hb, "连击：×1.00", Color("#E879F9"))
	_hull_lbl = _make_hud_pill(hud_hb, "护盾：●●●●", Color("#34D399"))
	_dash_lbl = _make_hud_pill(hud_hb, "相位冲刺：就绪", Color("#7DD3FC"))
	_tractor_lbl = _make_hud_pill(hud_hb, "牵引脉冲：就绪", Color("#FDE68A"))

	# Arena Frame
	var arena_panel: PanelContainer = PanelContainer.new()
	arena_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.015, 0.025, 0.045, 0.96), Color("#4ECDC4"), 2, 12, 4, 4)
	)
	vb.add_child(arena_panel)

	var arena_host: Control = Control.new()
	arena_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arena_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena_host.clip_contents = true
	arena_panel.add_child(arena_host)

	_canvas = _StarDriftCanvas.new()
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.owner_view = self
	arena_host.add_child(_canvas)

	# End-of-Round Evaluation Overlay
	var res_center: CenterContainer = CenterContainer.new()
	res_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	res_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena_host.add_child(res_center)

	_result_overlay = PanelContainer.new()
	_result_overlay.visible = false
	_result_overlay.custom_minimum_size = Vector2(540.0, 290.0)
	_result_overlay.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.028, 0.068, 0.095, 0.96), Color("#F0C975"), 2, 14, 28, 22)
	)
	res_center.add_child(_result_overlay)

	var rvb: VBoxContainer = VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 12)
	_result_overlay.add_child(rvb)

	_result_title = Label.new()
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_result_title.add_theme_font_size_override("font_size", 28)
	_result_title.add_theme_color_override("font_color", Color("#F0C975"))
	rvb.add_child(_result_title)

	_result_body = Label.new()
	_result_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_body.add_theme_font_size_override("font_size", 15)
	_result_body.add_theme_color_override("font_color", Color("#EDF2F7"))
	rvb.add_child(_result_body)

	var rbtns: HBoxContainer = HBoxContainer.new()
	rbtns.alignment = BoxContainer.ALIGNMENT_CENTER
	rbtns.add_theme_constant_override("separation", 16)
	rvb.add_child(rbtns)

	var again_btn: Button = Button.new()
	again_btn.text = "再次出航"
	again_btn.custom_minimum_size = Vector2(150.0, 42.0)
	PrologueTheme.style_primary_button(again_btn)
	again_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_launch")
		_start_round()
	)
	rbtns.add_child(again_btn)

	var done_btn: Button = Button.new()
	done_btn.text = "返回娱乐终端"
	done_btn.custom_minimum_size = Vector2(150.0, 42.0)
	done_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		back_requested.emit()
	)
	rbtns.add_child(done_btn)


func _make_hud_pill(parent: HBoxContainer, initial_text: String, col: Color) -> Label:
	var pc: PanelContainer = PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.032, 0.068, 0.095, 0.88), Color(col.r, col.g, col.b, 0.52), 1, 8, 12, 6)
	)
	parent.add_child(pc)
	var lbl: Label = Label.new()
	lbl.text = initial_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", col)
	pc.add_child(lbl)
	return lbl


func _refresh_sector_buttons() -> void:
	for sid_var: Variant in _sector_btns.keys():
		var sid: String = str(sid_var)
		var btn: Button = _sector_btns[sid_var] as Button
		var td: Dictionary = StarDriftCore.SECTOR_THEMES[sid] as Dictionary
		var col: Color = td["primary_color"] as Color
		if sid == _sector_id:
			btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color(col.r * 0.35, col.g * 0.35, col.b * 0.35, 0.95), col, 6, 10, 4))
			btn.add_theme_color_override("font_color", Color("#FFFFFF"))
		else:
			btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#0D2129"), Color("#3E5B66"), 6, 10, 4))
			btn.add_theme_color_override("font_color", Color("#B9CBD2"))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_SPACE or ke.keycode == KEY_SHIFT:
				_pending_dash = true
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_E or ke.keycode == KEY_F:
				_pending_tractor = true
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and _canvas != null and _canvas.get_global_rect().has_point(mb.global_position):
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_mouse_steer_active = true
				_pending_tractor = true
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				_pending_dash = true
		elif not mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_mouse_steer_active = false


func _process(delta: float) -> void:
	if not visible:
		return
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
	_update_vfx(delta)
	if core.running and not core.finished:
		var mv: Vector2 = _read_move_input()
		core.step(delta, mv, _pending_dash, _pending_tractor)
		_pending_dash = false
		_pending_tractor = false
		_process_core_events()
		_refresh_hud()
	if _canvas != null and DisplayServer.get_name() != "headless":
		_canvas.star_time += delta
		_canvas.queue_redraw()


func _read_move_input() -> Vector2:
	var mv: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		mv.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		mv.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		mv.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		mv.x += 1.0
	if mv.length_squared() > 0.01:
		return mv.normalized()
	if _mouse_steer_active and _canvas != null and _canvas.size.x > 10.0 and _canvas.size.y > 10.0:
		var mlocal: Vector2 = _canvas.get_local_mouse_position()
		var logical_m: Vector2 = Vector2(
			mlocal.x / _canvas.size.x * StarDriftCore.ARENA_W,
			mlocal.y / _canvas.size.y * StarDriftCore.ARENA_H
		)
		var diff: Vector2 = logical_m - core.ship_pos
		if diff.length() > 14.0:
			return diff.normalized()
	return Vector2.ZERO


func _process_core_events() -> void:
	var evs: Array[Dictionary] = core.consume_events()
	for ev: Dictionary in evs:
		var t: String = str(ev.get("type", ""))
		match t:
			"dash":
				if sfx != null:
					sfx.play("dash")
			"tractor":
				if sfx != null:
					sfx.play("tractor")
			"collect":
				var kind: String = str(ev.get("kind", "crystal"))
				var pts: int = int(ev.get("points", 100))
				if sfx != null:
					sfx.play("entropy" if kind == "entropy_shard" else "crystal", -7.0, 1.0 + minf(0.28, float(core.combo) * 0.02))
				_popups.append({
					"pos": ev["pos"],
					"text": "+%d" % pts,
					"color": Color("#E879F9") if kind == "entropy_shard" else Color("#67E8F9"),
					"life": 0.85,
				})
			"near_miss":
				if sfx != null:
					sfx.play("near_miss")
				_popups.append({
					"pos": ev["pos"],
					"text": "擦身跃迁 +%d" % int(ev.get("points", 120)),
					"color": Color("#FDE68A"),
					"life": 1.0,
				})
			"mine_blast":
				_blasts.append({ "pos": ev["pos"], "radius": float(ev.get("radius", 78.0)), "life": 0.42 })
				if sfx != null:
					sfx.play("hit", -9.0, 1.2)
			"hit":
				_shake_time = 0.35
				if sfx != null:
					sfx.play("hit")
				_popups.append({
					"pos": core.ship_pos,
					"text": str(ev.get("reason", "护盾受损")),
					"color": Color("#FF6B6B"),
					"life": 1.1,
				})
			"round_end":
				_show_result()


func _update_vfx(delta: float) -> void:
	var kp: Array[Dictionary] = []
	for p: Dictionary in _popups:
		var nl: float = float(p["life"]) - delta
		if nl > 0.0:
			p["life"] = nl
			var pos: Vector2 = p["pos"] as Vector2
			p["pos"] = pos + Vector2(0.0, -36.0 * delta)
			kp.append(p)
	_popups = kp

	var kb: Array[Dictionary] = []
	for b: Dictionary in _blasts:
		var nl2: float = float(b["life"]) - delta
		if nl2 > 0.0:
			b["life"] = nl2
			kb.append(b)
	_blasts = kb


func _refresh_hud() -> void:
	if _score_lbl == null:
		return
	_score_lbl.text = "积分：%d" % core.score
	_timer_lbl.text = "剩余：%.1fs" % core.time_left
	_combo_lbl.text = "连击：%d（×%.2f）" % [core.combo, core.multiplier]
	var dots: String = ""
	for i: int in range(core.max_hull):
		dots += "●" if i < core.hull else "○"
	_hull_lbl.text = "护盾：%s" % dots
	_dash_lbl.text = "相位冲刺：就绪" if core.dash_cd <= 0.01 else ("冲刺冷却：%.1fs" % core.dash_cd)
	_tractor_lbl.text = "牵引脉冲：就绪" if core.tractor_cd <= 0.01 else ("牵引冷却：%.1fs" % core.tractor_cd)


func _show_result() -> void:
	if _emitted_completion:
		return
	_emitted_completion = true
	if sfx != null:
		sfx.play("victory")
	var summary: Dictionary = core.get_summary()
	var rank: String = str(summary["rank"])
	_result_title.text = "勘探结算 · 评级 %s" % rank
	var body_raw: String = "总积分：%d　｜　最高连击：%d　｜　晶簇：%d　｜　逆熵碎片：%d　｜　擦身跃迁：%d" % [
		int(summary["score"]),
		int(summary["max_combo"]),
		int(summary["crystals"]),
		int(summary["entropy_shards"]),
		int(summary["near_misses"]),
	]
	_result_body.text = UiTheme.wrap_cjk_kinsoku(body_raw, UiTheme.get_ui_font(), 15, 480.0)
	_result_overlay.visible = true
	game_completed.emit(summary)


class _StarDriftCanvas extends Control:
	var owner_view: StarDriftView = null
	var star_time: float = 0.0
	var _stars: Array[Dictionary] = []

	func _init() -> void:
		var srng: RandomNumberGenerator = RandomNumberGenerator.new()
		srng.seed = 417418
		for _i: int in range(90):
			_stars.append({
				"x": srng.randf(),
				"y": srng.randf(),
				"size": srng.randf_range(0.9, 2.6),
				"layer": srng.randi_range(1, 3),
				"phase": srng.randf_range(0.0, TAU),
			})

	func _draw() -> void:
		if owner_view == null or size.x < 20.0 or size.y < 20.0:
			return
		var core: StarDriftCore = owner_view.core
		var td: Dictionary = StarDriftCore.SECTOR_THEMES.get(core.sector_id, StarDriftCore.SECTOR_THEMES["pink_nebula"]) as Dictionary
		var bg_tint: Color = td["bg_tint"] as Color
		var p_col: Color = td["primary_color"] as Color
		var a_col: Color = td["accent_color"] as Color

		var sx: float = size.x / StarDriftCore.ARENA_W
		var sy: float = size.y / StarDriftCore.ARENA_H
		var shake_off: Vector2 = Vector2.ZERO
		if owner_view._shake_time > 0.0:
			shake_off = Vector2(sin(star_time * 95.0), cos(star_time * 83.0)) * 7.5 * (owner_view._shake_time / 0.35)

		# Deep space gradient backdrop + nebula bloom discs
		draw_rect(Rect2(Vector2.ZERO, size), bg_tint, true)
		var neb_centers: Array[Vector2] = [
			Vector2(size.x * 0.24, size.y * 0.30),
			Vector2(size.x * 0.72, size.y * 0.65),
			Vector2(size.x * 0.52, size.y * 0.22),
		]
		for ni: int in range(neb_centers.size()):
			var nc: Vector2 = neb_centers[ni] + Vector2(sin(star_time * 0.3 + float(ni)) * 18.0, cos(star_time * 0.25 + float(ni)) * 12.0)
			var ncol: Color = p_col if ni % 2 == 0 else a_col
			for ring: int in range(4):
				var rad: float = (180.0 - float(ring) * 34.0) * minf(sx, sy)
				draw_circle(nc, rad, Color(ncol.r, ncol.g, ncol.b, 0.035 + float(ring) * 0.012))

		# Parallax starfield
		for st: Dictionary in _stars:
			var layer: int = int(st["layer"])
			var px: float = fposmod(float(st["x"]) - star_time * 0.008 * float(layer), 1.0) * size.x
			var py: float = float(st["y"]) * size.y
			var tw: float = 0.55 + 0.45 * sin(star_time * 2.4 + float(st["phase"]))
			draw_circle(Vector2(px, py), float(st["size"]), Color(0.92, 0.96, 1.0, tw * (0.28 + 0.18 * float(layer))))

		# Subtle holographic tactical grid
		var grid_col: Color = Color(a_col.r, a_col.g, a_col.b, 0.06)
		for gx: int in range(1, 12):
			var xline: float = float(gx) * size.x / 12.0
			draw_line(Vector2(xline, 0.0), Vector2(xline, size.y), grid_col, 1.0)
		for gy: int in range(1, 7):
			var yline: float = float(gy) * size.y / 7.0
			draw_line(Vector2(0.0, yline), Vector2(size.x, yline), grid_col, 1.0)

		# Solar Flares
		for fl: Dictionary in core.flares:
			var horiz: bool = bool(fl["horizontal"])
			var coord: float = float(fl["coord"])
			var hw: float = float(fl["half_width"])
			var warn: float = float(fl["warn_timer"])
			if warn > 0.0:
				var pulse: float = 0.22 + 0.18 * sin(star_time * 22.0)
				if horiz:
					var y0: float = (coord - hw) * sy + shake_off.y
					draw_rect(Rect2(0.0, y0, size.x, hw * 2.0 * sy), Color(1.0, 0.42, 0.26, pulse), true)
					draw_line(Vector2(0.0, coord * sy), Vector2(size.x, coord * sy), Color(1.0, 0.78, 0.40, 0.85), 2.0)
				else:
					var x0: float = (coord - hw) * sx + shake_off.x
					draw_rect(Rect2(x0, 0.0, hw * 2.0 * sx, size.y), Color(1.0, 0.42, 0.26, pulse), true)
					draw_line(Vector2(coord * sx, 0.0), Vector2(coord * sx, size.y), Color(1.0, 0.78, 0.40, 0.85), 2.0)
			else:
				if horiz:
					var y1: float = (coord - hw) * sy + shake_off.y
					draw_rect(Rect2(0.0, y1, size.x, hw * 2.0 * sy), Color(1.0, 0.52, 0.18, 0.42), true)
					draw_rect(Rect2(0.0, (coord - hw * 0.45) * sy + shake_off.y, size.x, hw * 0.9 * sy), Color(1.0, 0.93, 0.74, 0.88), true)
				else:
					var x1: float = (coord - hw) * sx + shake_off.x
					draw_rect(Rect2(x1, 0.0, hw * 2.0 * sx, size.y), Color(1.0, 0.52, 0.18, 0.42), true)
					draw_rect(Rect2((coord - hw * 0.45) * sx + shake_off.x, 0.0, hw * 0.9 * sx, size.y), Color(1.0, 0.93, 0.74, 0.88), true)

		# Tractor Pulse Wave & Tethers
		var ship_screen: Vector2 = Vector2(core.ship_pos.x * sx, core.ship_pos.y * sy) + shake_off
		if core.tractor_wave_radius > 1.0:
			var rad_s: float = core.tractor_wave_radius * minf(sx, sy)
			var alpha: float = clampf(core.tractor_timer / StarDriftCore.TRACTOR_DURATION, 0.0, 1.0)
			draw_arc(ship_screen, rad_s, 0.0, TAU, 48, Color(a_col.r, a_col.g, a_col.b, alpha * 0.75), 3.0, true)
			draw_arc(ship_screen, rad_s * 0.72, 0.0, TAU, 36, Color(p_col.r, p_col.g, p_col.b, alpha * 0.45), 1.8, true)

		# Harvestable Crystal Nodes & Entropy Shards
		for nd: Dictionary in core.nodes:
			var np: Vector2 = nd["pos"] as Vector2
			var sp_n: Vector2 = Vector2(np.x * sx, np.y * sy) + shake_off
			var is_ent: bool = str(nd["kind"]) == "entropy_shard"
			var col_n: Color = Color("#F0ABFC") if is_ent else a_col
			if bool(nd.get("tethered", false)):
				draw_line(ship_screen, sp_n, Color(col_n.r, col_n.g, col_n.b, 0.65), 2.4, true)
			var r_n: float = float(nd["radius"]) * minf(sx, sy)
			draw_circle(sp_n, r_n * 1.55, Color(col_n.r, col_n.g, col_n.b, 0.18))
			var poly: PackedVector2Array = PackedVector2Array()
			var rot_n: float = float(nd["rot"])
			var pts_cnt: int = 6 if is_ent else 4
			for k: int in range(pts_cnt):
				var ang: float = rot_n + float(k) * TAU / float(pts_cnt)
				var rr: float = r_n * (1.18 if k % 2 == 0 else 0.78)
				poly.append(sp_n + Vector2(cos(ang) * rr, sin(ang) * rr))
			draw_colored_polygon(poly, col_n)
			draw_polyline(poly + PackedVector2Array([poly[0]]), Color(1.0, 0.98, 1.0, 0.85), 1.6, true)

		# Asteroids
		for ast: Dictionary in core.asteroids:
			var ap: Vector2 = ast["pos"] as Vector2
			var sp_a: Vector2 = Vector2(ap.x * sx, ap.y * sy) + shake_off
			var rot_a: float = float(ast["rot"])
			var raw_v: PackedVector2Array = ast["verts"] as PackedVector2Array
			var xform_v: PackedVector2Array = PackedVector2Array()
			for v: Vector2 in raw_v:
				var rv: Vector2 = v.rotated(rot_a)
				xform_v.append(sp_a + Vector2(rv.x * sx, rv.y * sy))
			draw_colored_polygon(xform_v, Color(0.22, 0.25, 0.30, 0.94))
			draw_polyline(xform_v + PackedVector2Array([xform_v[0]]), Color(p_col.r, p_col.g, p_col.b, 0.65), 2.0, true)

		# Ion Mines
		for mn: Dictionary in core.mines:
			var mp: Vector2 = mn["pos"] as Vector2
			var sp_m: Vector2 = Vector2(mp.x * sx, mp.y * sy) + shake_off
			var det: float = float(mn["detonate_timer"])
			var trig_r: float = float(mn["trigger_radius"]) * minf(sx, sy)
			var mcol: Color = Color("#FF5964") if det >= 0.0 else Color("#F59E0B")
			draw_arc(sp_m, trig_r * (0.45 if det < 0.0 else 0.85), 0.0, TAU, 28, Color(mcol.r, mcol.g, mcol.b, 0.42), 1.5, true)
			draw_circle(sp_m, 10.0 * minf(sx, sy), Color(0.14, 0.10, 0.16, 0.95))
			draw_arc(sp_m, 10.0 * minf(sx, sy), 0.0, TAU, 16, mcol, 2.4, true)
			draw_circle(sp_m, 4.2 * minf(sx, sy), mcol)

		# Mine Blasts
		for bl: Dictionary in owner_view._blasts:
			var bp: Vector2 = bl["pos"] as Vector2
			var sp_b: Vector2 = Vector2(bp.x * sx, bp.y * sy) + shake_off
			var prog: float = 1.0 - (float(bl["life"]) / 0.42)
			var brad: float = float(bl["radius"]) * minf(sx, sy) * lerpf(0.35, 1.15, prog)
			draw_circle(sp_b, brad, Color(1.0, 0.38, 0.44, (1.0 - prog) * 0.30))
			draw_arc(sp_b, brad, 0.0, TAU, 32, Color(1.0, 0.78, 0.52, (1.0 - prog) * 0.85), 3.0, true)

		# Shuttle Trail & Phase-Dash Afterimages
		for tr: Dictionary in core.trail:
			var tp: Vector2 = tr["pos"] as Vector2
			var sp_t: Vector2 = Vector2(tp.x * sx, tp.y * sy) + shake_off
			var is_d: bool = bool(tr["dash"])
			var a_t: float = clampf(float(tr["life"]) / (0.28 if is_d else 0.16), 0.0, 1.0)
			var tcol: Color = Color(0.40, 0.92, 1.0, a_t * 0.55) if is_d else Color(p_col.r, p_col.g, p_col.b, a_t * 0.32)
			draw_circle(sp_t, (13.0 if is_d else 6.0) * minf(sx, sy) * a_t, tcol)

		# Micro-Shuttle Craft (metallic beveled vector polygon + glowing engine plume)
		var blink_hide: bool = (core.invuln_timer > 0.0 and core.dash_timer <= 0.0 and int(star_time * 18.0) % 2 == 0)
		if not blink_hide:
			var ang: float = core.ship_angle
			var scale_u: float = minf(sx, sy)
			var hull_pts: PackedVector2Array = PackedVector2Array([
				ship_screen + Vector2(22.0, 0.0).rotated(ang) * scale_u,
				ship_screen + Vector2(-14.0, -14.0).rotated(ang) * scale_u,
				ship_screen + Vector2(-8.0, 0.0).rotated(ang) * scale_u,
				ship_screen + Vector2(-14.0, 14.0).rotated(ang) * scale_u,
			])
			# Thruster plume
			var flame_len: float = (34.0 if core.dash_timer > 0.0 else 18.0 + sin(star_time * 40.0) * 4.0) * scale_u
			var flame_pts: PackedVector2Array = PackedVector2Array([
				ship_screen + Vector2(-9.0, -5.5).rotated(ang) * scale_u,
				ship_screen + Vector2(-9.0 - flame_len, 0.0).rotated(ang),
				ship_screen + Vector2(-9.0, 5.5).rotated(ang) * scale_u,
			])
			draw_colored_polygon(flame_pts, Color("#67E8F9") if core.dash_timer > 0.0 else Color("#F59E0B"))
			draw_colored_polygon(hull_pts, Color("#E2F1F8") if core.dash_timer > 0.0 else Color("#CBD5E1"))
			draw_polyline(hull_pts + PackedVector2Array([hull_pts[0]]), Color("#67E8F9") if core.dash_timer > 0.0 else Color("#F0C975"), 2.2, true)
			draw_circle(ship_screen + Vector2(4.0, 0.0).rotated(ang) * scale_u, 4.2 * scale_u, Color("#38BDF8"))

		# Floating score / near-miss popups
		var fnt: Font = UiTheme.get_ui_font_bold()
		for pop: Dictionary in owner_view._popups:
			var pp: Vector2 = pop["pos"] as Vector2
			var sp_p: Vector2 = Vector2(pp.x * sx, pp.y * sy)
			var pcol: Color = pop["color"] as Color
			var al: float = clampf(float(pop["life"]) * 1.4, 0.0, 1.0)
			draw_string(fnt, sp_p - Vector2(36.0, 0.0), str(pop["text"]), HORIZONTAL_ALIGNMENT_CENTER, 120.0, 16, Color(pcol.r, pcol.g, pcol.b, al))
