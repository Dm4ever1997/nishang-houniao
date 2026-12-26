class_name PrologueCraftingModal
extends Control

## 第一章《赤沙》· 前哨工作台（3 个配方：磁选护目镜 / 磁砂护盾 / 水氧燃料包）
signal closed

var _p_state: PrologueStateManager = null
var _p_data: PrologueData = null
var _title_lbl: Label = null
var _res_lbl: Label = null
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
	panel.custom_minimum_size = Vector2(760.0, 520.0)
	panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.030, 0.105, 0.115, 0.98), PrologueTheme.COL_GOLD, 2, 12, 28, 22))
	center.add_child(panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)

	var eyebrow: Label = Label.new()
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.text = "ARES-1 // WORKBENCH"
	eyebrow.add_theme_font_size_override("font_size", 12)
	eyebrow.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	vb.add_child(eyebrow)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.text = "前哨工作台"
	_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 26)
	_title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	vb.add_child(_title_lbl)

	_res_lbl = Label.new()
	_res_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_res_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_res_lbl.add_theme_font_size_override("font_size", 14)
	_res_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	vb.add_child(_res_lbl)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(700.0, 330.0)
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


func open_bench(p_state: PrologueStateManager, p_data: PrologueData) -> void:
	_p_state = p_state
	_p_data = p_data
	visible = true
	_refresh()


func is_open() -> bool:
	return visible


func _res_text() -> String:
	var parts: Array[String] = []
	for rid: String in _p_data.crafting_resource_order:
		var res_def: Dictionary = _p_data.crafting_resources.get(rid, {}) as Dictionary
		parts.append("%s %d" % [str(res_def.get("name", rid)), _p_state.get_resource(rid)])
	return "材料：" + "  ·  ".join(parts)


func _refresh() -> void:
	if _p_state == null or _p_data == null:
		return
	_res_lbl.text = _res_text()
	for ch: Node in _list.get_children():
		ch.queue_free()
	for recipe_id: String in _p_data.crafting_recipe_order:
		_list.add_child(_make_row(recipe_id, _p_data.get_crafting_recipe(recipe_id)))


func _make_row(recipe_id: String, recipe: Dictionary) -> Control:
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
	name_lbl.text = str(recipe.get("name", recipe_id))
	name_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	name_lbl.add_theme_font_size_override("font_size", 17)
	name_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	left.add_child(name_lbl)

	var cost: Dictionary = recipe.get("cost", {}) as Dictionary
	var cost_parts: Array[String] = []
	for res_var: Variant in cost.keys():
		var rid: String = str(res_var)
		var res_def: Dictionary = _p_data.crafting_resources.get(rid, {}) as Dictionary
		cost_parts.append("%s×%d" % [str(res_def.get("name", rid)), int(roundf(float(cost[res_var])))])
	var cost_lbl: Label = Label.new()
	cost_lbl.text = "需要：" + "、".join(cost_parts)
	cost_lbl.add_theme_font_size_override("font_size", 12)
	cost_lbl.add_theme_color_override("font_color", Color("#8FB6B4"))
	left.add_child(cost_lbl)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = str(recipe.get("desc", ""))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_font_size_override("font_size", 13)
	desc_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	left.add_child(desc_lbl)

	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(128.0, 38.0)
	var chk: Dictionary = _p_state.can_craft(recipe_id)
	if bool(chk.get("ok", false)):
		btn.text = "制作"
		PrologueTheme.style_primary_button(btn)
		var rid_local: String = recipe_id
		btn.pressed.connect(func() -> void: _on_craft_pressed(rid_local))
	else:
		var reason: String = str(chk.get("reason", ""))
		if reason == "already_crafted":
			btn.text = "已制作"
		elif reason == "missing_resources":
			btn.text = "材料不足"
		else:
			btn.text = "不可制作"
		btn.disabled = true
	hb.add_child(btn)
	return row


func _on_craft_pressed(recipe_id: String) -> void:
	if _p_state == null:
		return
	var res: Dictionary = _p_state.craft(recipe_id)
	if bool(res.get("ok", false)):
		_p_state.save_game()
		_refresh()
