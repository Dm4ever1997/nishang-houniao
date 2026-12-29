class_name HarmonicCoreView
extends Control

## 迷你游戏 3 视图：《炉心谐振调律 · Core Harmonic Calibration》
## 同心发光星盘脉冲环 + 双振子相位干涉示波器 + 逆熵超频辉光 + 实时程序化和弦合成。

signal game_completed(summary: Dictionary)
signal back_requested

var core: HarmonicCore = HarmonicCore.new()
var sfx: MinigameSfx = null

var _difficulty: String = MinigameRewards.DIFF_STANDARD
var _canvas: _HarmonicCanvas = null
var _score_lbl: Label = null
var _combo_lbl: Label = null
var _fidelity_lbl: Label = null
var _stability_lbl: Label = null
var _time_lbl: Label = null
var _phase_slider: HSlider = null
var _result_overlay: PanelContainer = null
var _result_title: Label = null
var _result_body: Label = null

var _hit_rings: Array[Dictionary] = []
var _last_judge_text: String = ""
var _last_judge_color: Color = Color("#67E8F9")
var _last_judge_timer: float = 0.0
var _has_player_input: bool = false
var _emitted_completion: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	_build_ui()


func start_session(p_difficulty: String, p_sfx: MinigameSfx) -> void:
	sfx = p_sfx
	_difficulty = p_difficulty
	_start_round()


func _start_round() -> void:
	_hit_rings.clear()
	_last_judge_text = ""
	_last_judge_timer = 0.0
	_has_player_input = false
	_emitted_completion = false
	if _result_overlay != null:
		_result_overlay.visible = false
	core.start_round(_difficulty, int(Time.get_ticks_msec() & 0x7FFFFFFF) + 53)
	if _phase_slider != null:
		_phase_slider.set_value_no_signal(core.phase_value)
	_refresh_hud()
	if _canvas != null:
		_canvas.queue_redraw()


func _build_ui() -> void:
	var m: MarginContainer = MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 16)
	add_child(m)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	m.add_child(vb)

	# Header
	var hdr_panel: PanelContainer = PanelContainer.new()
	hdr_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.032, 0.068, 0.105, 0.94), Color("#A78BFA"), 1, 10, 18, 10)
	)
	vb.add_child(hdr_panel)

	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	hdr_panel.add_child(hdr)

	var tvb: VBoxContainer = VBoxContainer.new()
	tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tvb.add_theme_constant_override("separation", 2)
	hdr.add_child(tvb)

	var title: Label = Label.new()
	title.text = "炉心谐振调律 · Core Harmonic Calibration"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#F8F1E1"))
	tvb.add_child(title)

	var sub: Label = Label.new()
	sub.text = "脉冲环收缩至金色锁区时按 [Space / 左键 / J·K·L] 精准调律（±45ms PERFECT），用 [A/D 或滑块] 跟踪相位锁定高倍率"
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color("#C4B5FD"))
	tvb.add_child(sub)

	var retry_btn: Button = Button.new()
	retry_btn.text = "重新调律"
	retry_btn.custom_minimum_size = Vector2(96.0, 34.0)
	retry_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		_start_round()
	)
	hdr.add_child(retry_btn)

	var back_btn: Button = Button.new()
	back_btn.text = "返回大厅 [Esc]"
	back_btn.custom_minimum_size = Vector2(128.0, 34.0)
	back_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		back_requested.emit()
	)
	hdr.add_child(back_btn)

	# HUD Strip
	var hud_hb: HBoxContainer = HBoxContainer.new()
	hud_hb.add_theme_constant_override("separation", 12)
	vb.add_child(hud_hb)

	_score_lbl = _make_pill(hud_hb, "积分：0", Color("#F0C975"))
	_combo_lbl = _make_pill(hud_hb, "连击：0 · 超频 0/4", Color("#E879F9"))
	_fidelity_lbl = _make_pill(hud_hb, "相位保真：×1.50", Color("#67E8F9"))
	_stability_lbl = _make_pill(hud_hb, "炉心稳定：100%", Color("#34D399"))
	_time_lbl = _make_pill(hud_hb, "剩余：36.0s", Color("#CBD5E1"))

	# Astrolabe + Oscilloscope Canvas
	var stage_panel: PanelContainer = PanelContainer.new()
	stage_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.015, 0.022, 0.044, 0.96), Color("#8B5CF6"), 2, 12, 4, 4)
	)
	vb.add_child(stage_panel)

	var host: Control = Control.new()
	host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.clip_contents = true
	stage_panel.add_child(host)

	_canvas = _HarmonicCanvas.new()
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.owner_view = self
	host.add_child(_canvas)

	# End Overlay
	var rc: CenterContainer = CenterContainer.new()
	rc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(rc)

	_result_overlay = PanelContainer.new()
	_result_overlay.visible = false
	_result_overlay.custom_minimum_size = Vector2(540.0, 270.0)
	_result_overlay.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.028, 0.048, 0.088, 0.96), Color("#F0C975"), 2, 14, 28, 22)
	)
	rc.add_child(_result_overlay)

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
	rbtns.add_theme_constant_override("separation", 14)
	rvb.add_child(rbtns)

	var again_btn: Button = Button.new()
	again_btn.text = "再次调律"
	again_btn.custom_minimum_size = Vector2(144.0, 40.0)
	PrologueTheme.style_primary_button(again_btn)
	again_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_launch")
		_start_round()
	)
	rbtns.add_child(again_btn)

	var exit_btn: Button = Button.new()
	exit_btn.text = "返回终端"
	exit_btn.custom_minimum_size = Vector2(144.0, 40.0)
	exit_btn.pressed.connect(func() -> void:
		if sfx != null:
			sfx.play("ui_click")
		back_requested.emit()
	)
	rbtns.add_child(exit_btn)

	# Bottom Phase Tuner Bar + Pulse Trigger Button
	var foot_panel: PanelContainer = PanelContainer.new()
	foot_panel.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.028, 0.056, 0.085, 0.94), Color("#67E8F9"), 1, 10, 18, 10)
	)
	vb.add_child(foot_panel)

	var fhb: HBoxContainer = HBoxContainer.new()
	fhb.add_theme_constant_override("separation", 16)
	foot_panel.add_child(fhb)

	var ph_lbl: Label = Label.new()
	ph_lbl.text = "频率相位对齐 [A / D]："
	ph_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	ph_lbl.add_theme_font_size_override("font_size", 14)
	ph_lbl.add_theme_color_override("font_color", Color("#67E8F9"))
	fhb.add_child(ph_lbl)

	_phase_slider = HSlider.new()
	_phase_slider.min_value = 0.0
	_phase_slider.max_value = 1.0
	_phase_slider.step = 0.005
	_phase_slider.value = 0.5
	_phase_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_phase_slider.value_changed.connect(func(v: float) -> void:
		core.set_phase_value(v)
	)
	fhb.add_child(_phase_slider)

	var hit_btn: Button = Button.new()
	hit_btn.text = "击发谐振脉冲 [Space]"
	hit_btn.custom_minimum_size = Vector2(210.0, 40.0)
	PrologueTheme.style_primary_button(hit_btn)
	hit_btn.pressed.connect(func() -> void:
		_trigger_lane(-1)
	)
	fhb.add_child(hit_btn)


func _make_pill(parent: HBoxContainer, txt: String, col: Color) -> Label:
	var pc: PanelContainer = PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override(
		"panel",
		PrologueTheme.make_panel(Color(0.025, 0.052, 0.085, 0.90), Color(col.r, col.g, col.b, 0.55), 1, 8, 12, 6)
	)
	parent.add_child(pc)
	var l: Label = Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", col)
	pc.add_child(l)
	return l


func _unhandled_input(event: InputEvent) -> void:
	if not visible or core.finished:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_SPACE:
				_trigger_lane(-1)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_J:
				_trigger_lane(0)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_K:
				_trigger_lane(1)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_L and core.lane_count >= 3:
				_trigger_lane(2)
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _canvas != null and _canvas.get_global_rect().has_point(mb.global_position):
			_trigger_lane(-1)


func _trigger_lane(lane: int) -> void:
	_has_player_input = true
	core.trigger_pulse(lane)
	_process_events()
	_refresh_hud()


func _process(delta: float) -> void:
	if not visible:
		return
	if _last_judge_timer > 0.0:
		_last_judge_timer = maxf(0.0, _last_judge_timer - delta)
	var kept_r: Array[Dictionary] = []
	for hr: Dictionary in _hit_rings:
		var nl: float = float(hr["life"]) - delta
		if nl > 0.0:
			hr["life"] = nl
			kept_r.append(hr)
	_hit_rings = kept_r

	if core.running and not core.finished:
		var p_in: float = 0.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			p_in -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			p_in += 1.0
		core.step(delta, p_in)
		if _phase_slider != null and absf(p_in) > 0.01:
			_phase_slider.set_value_no_signal(core.phase_value)
		_process_events()
		_refresh_hud()

	if _canvas != null and DisplayServer.get_name() != "headless":
		_canvas.wave_t += delta
		_canvas.queue_redraw()


func _process_events() -> void:
	var evs: Array[Dictionary] = core.consume_events()
	for ev: Dictionary in evs:
		var t: String = str(ev.get("type", ""))
		match t:
			"hit":
				var j: String = str(ev.get("judgement", "GOOD"))
				var nidx: int = int(ev.get("note_idx", 0))
				var oc: int = int(ev.get("overcharge", 0))
				if sfx != null:
					sfx.play_harmonic_note(nidx, oc, j == "PERFECT")
				var col: Color = Color("#F0C975") if j == "PERFECT" else (Color("#67E8F9") if j == "GREAT" else Color("#34D399"))
				_last_judge_text = "%s +%d" % [j, int(ev.get("points", 0))]
				_last_judge_color = col
				_last_judge_timer = 0.72
				_hit_rings.append({ "lane": int(ev.get("lane", 0)), "color": col, "life": 0.45 })
			"miss":
				if _has_player_input:
					if sfx != null:
						sfx.play("harmonic_miss")
					_last_judge_text = "MISS"
					_last_judge_color = Color("#FF6B6B")
					_last_judge_timer = 0.65
			"round_end":
				_show_result()


func _refresh_hud() -> void:
	if _score_lbl == null:
		return
	_score_lbl.text = "积分：%d" % core.score
	_combo_lbl.text = "连击：%d · 超频 %d/4" % [core.combo, core.overcharge_stacks]
	_fidelity_lbl.text = "相位保真：×%.2f" % core.phase_fidelity
	_stability_lbl.text = "炉心稳定：%d%%" % int(roundf(core.stability))
	_time_lbl.text = "剩余：%.1fs" % maxf(0.0, core.duration - core.elapsed)


func _show_result() -> void:
	if _emitted_completion:
		return
	_emitted_completion = true
	if sfx != null:
		sfx.play("victory")
	var summary: Dictionary = core.get_summary()
	_result_title.text = "谐振调律完成 · 评级 %s" % str(summary["rank"])
	var body_raw: String = "总积分：%d　｜　准确度：%.1f%%　｜　最高连击：%d\nPERFECT：%d　｜　GREAT：%d　｜　GOOD：%d　｜　MISS：%d" % [
		int(summary["score"]),
		float(summary["accuracy"]),
		int(summary["max_combo"]),
		int(summary["perfect"]),
		int(summary["great"]),
		int(summary["good"]),
		int(summary["miss"]),
	]
	_result_body.text = UiTheme.wrap_cjk_kinsoku(body_raw, UiTheme.get_ui_font(), 15, 480.0)
	_result_overlay.visible = true
	game_completed.emit(summary)


class _HarmonicCanvas extends Control:
	var owner_view: HarmonicCoreView = null
	var wave_t: float = 0.0

	const LANE_COLORS: Array[Color] = [
		Color("#67E8F9"), # Inner Cyan
		Color("#F0C975"), # Mid Gold
		Color("#E879F9"), # Outer Magenta
	]

	func _draw() -> void:
		if owner_view == null or size.x < 40.0 or size.y < 40.0:
			return
		var core: HarmonicCore = owner_view.core
		var w: float = size.x
		var h: float = size.y
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.012, 0.018, 0.038, 0.98), true)

		# Astrolabe center (left-middle) + Oscilloscope waveform (right panel)
		var astro_c: Vector2 = Vector2(w * 0.34, h * 0.50)
		var max_r: float = minf(w * 0.28, h * 0.43)

		# Overcharge ambient bloom
		if core.overcharge_stacks > 0:
			var oc_a: float = 0.04 + float(core.overcharge_stacks) * 0.025
			draw_circle(astro_c, max_r * 1.18, Color(0.94, 0.78, 0.42, oc_a))
			draw_circle(astro_c, max_r * 0.85, Color(0.88, 0.46, 0.96, oc_a * 0.9))

		# Rotating astrolabe graduation ticks
		for ti: int in range(36):
			var ang: float = float(ti) * TAU / 36.0 + wave_t * 0.14
			var r0: float = max_r * (1.03 if ti % 3 == 0 else 1.06)
			var r1: float = max_r * 1.10
			draw_line(astro_c + Vector2(cos(ang) * r0, sin(ang) * r0), astro_c + Vector2(cos(ang) * r1, sin(ang) * r1), Color(0.55, 0.72, 0.92, 0.28), 1.4, true)

		# Target Lock Rings (1 per lane)
		var lane_radii: Array[float] = []
		for l: int in range(core.lane_count):
			var frac: float = 0.38 + float(l) * (0.50 / float(maxi(1, core.lane_count - 1))) if core.lane_count > 1 else 0.62
			var rr: float = max_r * frac
			lane_radii.append(rr)
			var lcol: Color = LANE_COLORS[l % LANE_COLORS.size()]
			draw_arc(astro_c, rr, 0.0, TAU, 64, Color(lcol.r, lcol.g, lcol.b, 0.28), 8.0, true)
			draw_arc(astro_c, rr, 0.0, TAU, 64, Color(lcol.r, lcol.g, lcol.b, 0.88), 2.2, true)

		# Active Contracting Pulse Rings
		var active_notes: Array[Dictionary] = core.get_active_notes()
		for nd: Dictionary in active_notes:
			var l: int = clampi(int(nd["lane"]), 0, lane_radii.size() - 1)
			var target_r: float = lane_radii[l]
			var prog: float = float(nd["progress"])
			var cur_r: float = lerpf(target_r + max_r * 0.42, target_r, prog)
			var lcol: Color = LANE_COLORS[l % LANE_COLORS.size()]
			var near_lock: bool = absf(float(nd["time_to_hit"])) <= HarmonicCore.GREAT_WINDOW
			var ring_col: Color = Color("#FFF4CC") if near_lock else lcol
			draw_arc(astro_c, maxf(10.0, cur_r), 0.0, TAU, 56, Color(ring_col.r, ring_col.g, ring_col.b, 0.30), 7.5, true)
			draw_arc(astro_c, maxf(10.0, cur_r), 0.0, TAU, 56, ring_col, 2.8, true)

		# Hit Burst Rings
		for hr: Dictionary in owner_view._hit_rings:
			var l2: int = clampi(int(hr["lane"]), 0, lane_radii.size() - 1)
			var rr2: float = lane_radii[l2]
			var al: float = clampf(float(hr["life"]) / 0.45, 0.0, 1.0)
			var hc: Color = hr["color"] as Color
			draw_arc(astro_c, rr2 * (1.0 + (1.0 - al) * 0.16), 0.0, TAU, 48, Color(hc.r, hc.g, hc.b, al), 5.0 * al + 1.2, true)

		# Center Core Jewel + Judgement Readout
		draw_circle(astro_c, max_r * 0.16, Color(0.06, 0.14, 0.22, 0.94))
		draw_arc(astro_c, max_r * 0.16, 0.0, TAU, 32, Color("#F0C975"), 2.4, true)
		var f_bold: Font = UiTheme.get_ui_font_bold()
		if owner_view._has_player_input and owner_view._last_judge_timer > 0.0:
			var jc: Color = owner_view._last_judge_color
			var ja: float = clampf(owner_view._last_judge_timer * 2.0, 0.0, 1.0)
			draw_string(f_bold, astro_c + Vector2(-90.0, 6.0), owner_view._last_judge_text, HORIZONTAL_ALIGNMENT_CENTER, 180.0, 18, Color(jc.r, jc.g, jc.b, ja))
		else:
			draw_string(f_bold, astro_c + Vector2(-60.0, 1.0), "待调律", HORIZONTAL_ALIGNMENT_CENTER, 120.0, 15, Color("#67E8F9"))
			draw_string(f_bold, astro_c + Vector2(-60.0, 17.0), "READY", HORIZONTAL_ALIGNMENT_CENTER, 120.0, 11, Color("#F0C975"))

		# Right-Side Dual-Oscillator Phase Interference Oscilloscope
		var scope: Rect2 = Rect2(w * 0.62, h * 0.12, w * 0.34, h * 0.76)
		draw_rect(scope, Color(0.018, 0.035, 0.060, 0.92), true)
		draw_rect(scope, Color(0.40, 0.78, 0.96, 0.45), false, 1.6)

		var sc_cy: float = scope.position.y + scope.size.y * 0.46
		var steps: int = 56
		var pts_target: PackedVector2Array = PackedVector2Array()
		var pts_player: PackedVector2Array = PackedVector2Array()
		var freq_t: float = 2.2 + core.target_phase * 2.8
		var freq_p: float = 2.2 + core.phase_value * 2.8
		for i: int in range(steps + 1):
			var u: float = float(i) / float(steps)
			var px: float = lerpf(scope.position.x + 14.0, scope.end.x - 14.0, u)
			var yt: float = sc_cy + sin(u * TAU * freq_t - wave_t * 3.6) * (scope.size.y * 0.22)
			var yp: float = sc_cy + sin(u * TAU * freq_p - wave_t * 3.6) * (scope.size.y * 0.22)
			pts_target.append(Vector2(px, yt))
			pts_player.append(Vector2(px, yp))
		draw_polyline(pts_target, Color(0.94, 0.78, 0.42, 0.55), 3.0, true)
		var locked: bool = absf(core.phase_value - core.target_phase) <= 0.10
		draw_polyline(pts_player, Color("#34D399") if locked else Color("#67E8F9"), 2.8, true)

		# Phase lock indicator bar inside oscilloscope
		var bar_y: float = scope.end.y - 44.0
		var bx0: float = scope.position.x + 20.0
		var bw: float = scope.size.x - 40.0
		draw_line(Vector2(bx0, bar_y), Vector2(bx0 + bw, bar_y), Color(0.30, 0.42, 0.56, 0.65), 4.0, true)
		var tx: float = bx0 + bw * core.target_phase
		var px_m: float = bx0 + bw * core.phase_value
		draw_rect(Rect2(tx - 16.0, bar_y - 10.0, 32.0, 20.0), Color(0.94, 0.78, 0.42, 0.30), true)
		draw_rect(Rect2(tx - 16.0, bar_y - 10.0, 32.0, 20.0), Color("#F0C975"), false, 1.6)
		draw_circle(Vector2(px_m, bar_y), 7.5, Color("#34D399") if locked else Color("#67E8F9"))
		draw_string(f_bold, Vector2(scope.position.x + 14.0, scope.position.y + 26.0), "相位干涉示波器（金框=目标相位）", HORIZONTAL_ALIGNMENT_LEFT, scope.size.x - 28.0, 13, Color("#E2E8F0"))
		draw_string(f_bold, Vector2(scope.position.x + 14.0, scope.end.y - 14.0), "保真锁定 ×%.2f" % core.phase_fidelity, HORIZONTAL_ALIGNMENT_CENTER, scope.size.x - 28.0, 14, Color("#34D399") if locked else Color("#67E8F9"))
