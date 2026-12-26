class_name PrologueSkillTreeModal
extends Control

## 第一章《赤沙》· 电磁元素树（T 键打开）
signal closed

var _p_state: PrologueStateManager = null
var _p_data: PrologueData = null
var _title_lbl: Label = null
var _points_lbl: Label = null
var _body_hint: Label = null
var _list: VBoxContainer = null
var _close_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.012, 0.040, 0.045, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(760.0, 560.0)
	panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.030, 0.105, 0.115, 0.98), PrologueTheme.COL_GOLD, 2, 12, 28, 22))
	center.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var eyebrow: Label = Label.new()
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.text = "ELEMENT TREE // ELECTROMAGNETIC"
	eyebrow.add_theme_font_size_override("font_size", 12)
	eyebrow.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	vb.add_child(eyebrow)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.text = "元素树 · 电磁"
	_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 26)
	_title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	vb.add_child(_title_lbl)

	_points_lbl = Label.new()
	_points_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_points_lbl.add_theme_font_size_override("font_size", 15)
	_points_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	vb.add_child(_points_lbl)

	_body_hint = Label.new()
	_body_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_hint.add_theme_font_size_override("font_size", 13)
	_body_hint.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	vb.add_child(_body_hint)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(700.0, 360.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)

	_close_btn = Button.new()
	_close_btn.text = "关闭"
	_close_btn.custom_minimum_size = Vector2(140.0, 40.0)
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(_on_close_pressed)
	var hb: HBoxContainer = HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_child(_close_btn)
	vb.add_child(hb)


func _on_close_pressed() -> void:
	visible = false
	closed.emit()


func open_tree(p_state: PrologueStateManager, p_data: PrologueData) -> void:
	_p_state = p_state
	_p_data = p_data
	visible = true
	_refresh()


func is_open() -> bool:
	return visible


func _refresh() -> void:
	if _p_state == null or _p_data == null:
		return
	_points_lbl.text = "科技点：%d" % _p_state.skill_points
	var em_unlocked: bool = _p_state.is_flag_true("m2_em_unlocked")
	_body_hint.text = "元素树只加强对应元素。科技点有限——点了电磁，就点不了别的系。" if em_unlocked else "电磁尚未觉醒（S2 磁选机房）。"
	for ch: Node in _list.get_children():
		ch.queue_free()
	if not em_unlocked:
		return
	for sk_id: String in _p_data.skill_order:
		_list.add_child(_make_row(sk_id, _p_data.get_skill(sk_id)))


func _make_row(sk_id: String, sk: Dictionary) -> Control:
	var row: PanelContainer = PanelContainer.new()
	row.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.040, 0.130, 0.140, 0.96), PrologueTheme.COL_GOLD_DIM, 1, 8, 14, 10))
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	row.add_child(hb)

	var left: VBoxContainer = VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 2)
	hb.add_child(left)

	var name_lbl: Label = Label.new()
	name_lbl.text = "%s  ·  %d 点" % [str(sk.get("name", sk_id)), int(roundf(float(sk.get("cost", 0))))]
	name_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	name_lbl.add_theme_font_size_override("font_size", 17)
	var learned: bool = _p_state.has_skill(sk_id)
	name_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT if learned else PrologueTheme.COL_TEXT)
	left.add_child(name_lbl)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = str(sk.get("desc", ""))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_font_size_override("font_size", 13)
	desc_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	left.add_child(desc_lbl)

	var reqs: Array = sk.get("requires", []) as Array
	if not reqs.is_empty():
		var req_txt: String = "需要："
		var parts: Array[String] = []
		for r_var: Variant in reqs:
			var r_def: Dictionary = _p_data.get_skill(str(r_var))
			parts.append(str(r_def.get("name", str(r_var))))
		req_txt += "、".join(parts)
		var req_lbl: Label = Label.new()
		req_lbl.text = req_txt
		req_lbl.add_theme_font_size_override("font_size", 12)
		req_lbl.add_theme_color_override("font_color", Color("#8FB6B4"))
		left.add_child(req_lbl)

	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(128.0, 38.0)
	if learned:
		btn.text = "已学会"
		btn.disabled = true
	else:
		var chk: Dictionary = _p_state.can_learn_skill(sk_id)
		if bool(chk.get("ok", false)):
			btn.text = "学习（%d）" % int(chk.get("cost", 0))
			PrologueTheme.style_primary_button(btn)
			var sid_local: String = sk_id
			btn.pressed.connect(func() -> void: _on_learn_pressed(sid_local))
		else:
			var reason: String = str(chk.get("reason", ""))
			if reason == "missing_requires":
				var req_def: Dictionary = _p_data.get_skill(str(chk.get("requires", "")))
				btn.text = "需先学%s" % str(req_def.get("name", "前置"))
			elif reason == "no_points":
				btn.text = "科技点不足"
			else:
				btn.text = "不可学习"
			btn.disabled = true
	hb.add_child(btn)
	return row


func _on_learn_pressed(skill_id: String) -> void:
	if _p_state == null:
		return
	var res: Dictionary = _p_state.learn_skill(skill_id)
	if bool(res.get("ok", false)):
		var sk_def: Dictionary = _p_data.get_skill(skill_id)
		_p_state.save_game()
		_p_points_flash("已学会：%s（-%d 科技点）" % [str(sk_def.get("name", skill_id)), int(res.get("cost", 0))])
		_refresh()


func _p_points_flash(_txt: String) -> void:
	# 弹一句提示：由主场景的 HUD 负责（modal 没有 hud 引用）；此处保持接口以便后续接入。
	pass
