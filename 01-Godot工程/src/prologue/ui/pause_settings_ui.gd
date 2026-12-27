class_name ProloguePauseSettingsModal
extends Control

signal closed
signal return_to_title_requested
signal text_speed_changed(chars_per_sec: float)
signal arrow_toggled(enabled: bool)

var _audio: PrologueAudio = null
var _show_pause_section: bool = true

var _panel: PanelContainer = null
var _title_lbl: Label = null
var _close_btn: Button = null
var _status_panel: PanelContainer = null
var _core_lbl: Label = null
var _supplies_lbl: Label = null
var _deck_lbl: Label = null
var _return_btn: Button = null
var settings_content: SettingsPanelContent = null
var _master_pct_lbl: Label = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()
	if _audio != null:
		bind_audio(_audio)


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.012, 0.040, 0.045, 0.84)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(920.0, 560.0)
	_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.030, 0.105, 0.115, 0.98), PrologueTheme.COL_GOLD, 2, 10, 22, 18))
	center.add_child(_panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	_panel.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	vb.add_child(hdr)

	_title_lbl = Label.new()
	_title_lbl.text = "暂停菜单 · 状态与设置"
	_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 22)
	_title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	hdr.add_child(_title_lbl)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	_close_btn = Button.new()
	_close_btn.text = "继续 [Esc]"
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(_close)
	hdr.add_child(_close_btn)

	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 14)
	vb.add_child(body_hb)

	# Left: Deck / Core / Modules / Supplies status panel (shown during Exploration pause)
	_status_panel = PanelContainer.new()
	_status_panel.custom_minimum_size = Vector2(310.0, 0.0)
	_status_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_panel.size_flags_stretch_ratio = 0.78
	_status_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.032, 0.120, 0.130, 0.96), PrologueTheme.COL_GOLD_DIM, 1, 8, 14, 12))
	body_hb.add_child(_status_panel)

	var st_vb: VBoxContainer = VBoxContainer.new()
	st_vb.add_theme_constant_override("separation", 8)
	_status_panel.add_child(st_vb)

	var st_hdr: Label = Label.new()
	st_hdr.text = "当前携带状态"
	st_hdr.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	st_hdr.add_theme_font_size_override("font_size", 16)
	st_hdr.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	st_vb.add_child(st_hdr)

	_core_lbl = Label.new()
	_core_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_core_lbl.add_theme_font_size_override("font_size", 13)
	st_vb.add_child(_core_lbl)

	_supplies_lbl = Label.new()
	_supplies_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_supplies_lbl.add_theme_font_size_override("font_size", 13)
	_supplies_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	st_vb.add_child(_supplies_lbl)

	var deck_scroll: ScrollContainer = ScrollContainer.new()
	deck_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	st_vb.add_child(deck_scroll)

	_deck_lbl = Label.new()
	_deck_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deck_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_deck_lbl.add_theme_font_size_override("font_size", 13)
	_deck_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	deck_scroll.add_child(_deck_lbl)

	# Right: Full unified Display / Quality / VSync / FPS / Audio / Gameplay Settings
	var set_panel: PanelContainer = PanelContainer.new()
	set_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	set_panel.size_flags_stretch_ratio = 1.22
	set_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.032, 0.120, 0.130, 0.96), PrologueTheme.COL_GOLD_DIM, 1, 8, 16, 12))
	body_hb.add_child(set_panel)

	settings_content = SettingsPanelContent.new(true, true)
	settings_content.name = "SettingsPanelContent"
	settings_content.text_speed_changed.connect(func(rate: float) -> void: text_speed_changed.emit(rate))
	settings_content.arrow_toggled.connect(func(en: bool) -> void: arrow_toggled.emit(en))
	set_panel.add_child(settings_content)
	_master_pct_lbl = settings_content._pct_lbls.get("master", null) as Label

	var foot: HBoxContainer = HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)

	var key_pill: PanelContainer = PanelContainer.new()
	key_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	key_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	key_pill.add_theme_stylebox_override("panel", PrologueTheme.make_pill(Color(0.032, 0.120, 0.130, 0.88), PrologueTheme.COL_GOLD_DIM, 14, 6))
	foot.add_child(key_pill)

	var key_lbl: Label = Label.new()
	key_lbl.text = "WASD 移动 / E 交互 / M 地图 / Tab 线索 / Alt+Enter 全屏 / Esc 菜单"
	key_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key_lbl.add_theme_font_size_override("font_size", 12)
	key_lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	key_pill.add_child(key_lbl)

	_return_btn = Button.new()
	_return_btn.text = "保存并返回标题"
	PrologueTheme.style_danger_button(_return_btn)
	_return_btn.pressed.connect(func() -> void:
		visible = false
		return_to_title_requested.emit()
	)
	foot.add_child(_return_btn)


func bind_audio(audio: PrologueAudio) -> void:
	_audio = audio
	if settings_content != null:
		settings_content.bind_targets(_audio, null, null)


func sync_from_settings() -> void:
	if settings_content != null:
		settings_content.sync_from_settings()


func open_menu(p_state: PrologueStateManager, gd: GameData, in_game: bool) -> void:
	_show_pause_section = in_game
	_status_panel.visible = in_game
	_return_btn.visible = in_game
	if _panel != null:
		_panel.custom_minimum_size = Vector2(920.0, 560.0) if in_game else Vector2(680.0, 520.0)
	_title_lbl.text = "暂停菜单 · 状态与设置" if in_game else "系统设置"
	if _close_btn != null:
		_close_btn.text = "继续 [Esc]" if in_game else "返回 [Esc]"
	if in_game and p_state != null:
		var mods_str: String = "无"
		if not p_state.modules.is_empty():
			var mod_names: Array[String] = []
			for mid: String in p_state.modules:
				var mdef: Dictionary = gd.get_module(mid) if gd != null else {}
				mod_names.append(str(mdef.get("name", mid)))
			mods_str = "、".join(mod_names)
		_core_lbl.text = "核心：%s · 模块：%s\n主角：%s · 同伴：%s" % [p_state.core_id, mods_str, p_state.hero_name, p_state.guide_name]
		_supplies_lbl.text = "光铸点：%d | 氧气罐：%d/2 | 燃料棒：%d/4 | 生物材料：%d/1" % [
			p_state.shards,
			int(p_state.supplies.get("oxygen", 0)),
			int(p_state.supplies.get("fuel", 0)),
			int(p_state.supplies.get("biomaterial", 0)),
		]
		var counts: Dictionary[String, int] = {}
		for entry: Dictionary in p_state.deck_entries:
			var cid: String = str(entry.get("card_id", ""))
			counts[cid] = int(counts.get(cid, 0)) + 1
		var lines: Array[String] = ["当前持久牌组（共 %d 张）：" % p_state.deck_entries.size()]
		for cid: String in counts.keys():
			var cdef: Dictionary = gd.get_card(cid) if gd != null else {}
			lines.append(" · %s ×%d" % [str(cdef.get("name", cid)), int(counts[cid])])
		_deck_lbl.text = "\n".join(lines)
	sync_from_settings()
	visible = true


func _close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(ev: InputEvent) -> void:
	if not visible:
		return
	if GameSettings.is_fullscreen_toggle_event(ev):
		get_viewport().set_input_as_handled()
		GameSettings.toggle_fullscreen(get_window())
		sync_from_settings()
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_close()
