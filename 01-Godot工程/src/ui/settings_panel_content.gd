class_name SettingsPanelContent
extends VBoxContainer

## 统一可复用的商业级设置面板内容（标题 / 探索暂停 / 战斗 三端共享）。
## 包含三大分区：画面显示（显示模式/分辨率/画质预设/VSync/帧率上限）、音频（主/音乐/音效/语音/氛围/静音）、体验与无障碍。
## 严格适配 1280×720 视口，零裁切、零重叠，暖黄铜主题风格。

signal settings_changed
signal text_speed_changed(chars_per_sec: float)
signal arrow_toggled(enabled: bool)
signal shake_toggled(reduce: bool)
signal flash_toggled(reduce: bool)

var _prologue_audio: PrologueAudio = null
var _battle_sfx: SfxSynth = null
var _world_env: Environment = null
var _show_explore_opts: bool = true
var _show_battle_opts: bool = true

var _tab_btns: Array[Button] = []
var _pages: Array[Control] = []
var _active_tab: int = 0

# Display / Graphics controls
var display_mode_opt: OptionButton = null
var resolution_opt: OptionButton = null
var resolution_hint_lbl: Label = null
var quality_opt: OptionButton = null
var quality_desc_lbl: Label = null
var vsync_chk: CheckButton = null
var fps_opt: OptionButton = null

# Audio controls
var master_slider: HSlider = null
var bgm_slider: HSlider = null
var sfx_slider: HSlider = null
var voice_slider: HSlider = null
var amb_slider: HSlider = null
var _pct_lbls: Dictionary[String, Label] = {}
var mute_chk: CheckButton = null

# Gameplay / Accessibility controls
var speed_opt: OptionButton = null
var arrow_chk: CheckButton = null
var shake_chk: CheckButton = null
var flash_chk: CheckButton = null
var _hotkey_lbl: Label = null


func _init(show_explore: bool = true, show_battle: bool = true) -> void:
	_show_explore_opts = show_explore
	_show_battle_opts = show_battle
	add_theme_constant_override("separation", 10)
	_build_ui()


func bind_targets(
	prologue_audio: PrologueAudio = null,
	battle_sfx: SfxSynth = null,
	world_env: Environment = null
) -> void:
	if prologue_audio != null:
		_prologue_audio = prologue_audio
	if battle_sfx != null:
		_battle_sfx = battle_sfx
	if world_env != null:
		_world_env = world_env
	sync_from_settings()


func _build_ui() -> void:
	# Segmented warm-brass tab bar
	var tab_hb: HBoxContainer = HBoxContainer.new()
	tab_hb.add_theme_constant_override("separation", 8)
	add_child(tab_hb)

	var tab_titles: Array[String] = ["画面显示", "音频控制", "体验与操作"]
	_tab_btns.clear()
	for ti: int in range(tab_titles.size()):
		var btn: Button = Button.new()
		btn.text = tab_titles[ti]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0.0, 34.0)
		var idx_cap: int = ti
		btn.pressed.connect(func() -> void: select_tab(idx_cap))
		tab_hb.add_child(btn)
		_tab_btns.append(btn)

	# Content stack container (compact height so modal stays <= 580px in 1280x720)
	var page_holder: Control = VBoxContainer.new()
	page_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(page_holder)

	var display_page: VBoxContainer = _build_display_page()
	var audio_page: VBoxContainer = _build_audio_page()
	var game_page: VBoxContainer = _build_gameplay_page()

	_pages = [display_page, audio_page, game_page]
	for p: Control in _pages:
		page_holder.add_child(p)

	select_tab(0)
	sync_from_settings()


func select_tab(idx: int) -> void:
	_active_tab = clampi(idx, 0, _pages.size() - 1)
	for i: int in range(_pages.size()):
		_pages[i].visible = (i == _active_tab)
		var b: Button = _tab_btns[i]
		var active: bool = (i == _active_tab)
		var bg: Color = Color("#7A5420") if active else Color("#0F2D30")
		var bg_hov: Color = Color("#946728") if active else Color("#174246")
		var bd: Color = Color("#FFE08A") if active else Color("#6E542B")
		b.add_theme_stylebox_override("normal", PrologueTheme.make_button(bg, bd, 6, 10, 4))
		b.add_theme_stylebox_override("hover", PrologueTheme.make_button(bg_hov, bd, 6, 10, 4))
		b.add_theme_stylebox_override("pressed", PrologueTheme.make_button(bg_hov, bd, 6, 10, 4))
		b.add_theme_stylebox_override("focus", PrologueTheme.make_button(bg, Color("#FFF0B8"), 6, 10, 4))
		var tc: Color = Color("#FFF9E6") if active else Color("#C9B896")
		b.add_theme_color_override("font_color", tc)
		b.add_theme_color_override("font_hover_color", tc)
		b.add_theme_color_override("font_pressed_color", tc)
		b.add_theme_color_override("font_focus_color", tc)


func _build_display_page() -> VBoxContainer:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.name = "DisplaySettingsPage"
	vb.add_theme_constant_override("separation", 10)

	# 1. Display Mode
	var dm_hb: HBoxContainer = _make_row(vb, "显示模式")
	display_mode_opt = OptionButton.new()
	display_mode_opt.name = "DisplayModeOption"
	display_mode_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	display_mode_opt.custom_minimum_size = Vector2(180.0, 32.0)
	for i: int in range(GameSettings.DISPLAY_MODE_LABELS.size()):
		display_mode_opt.add_item(GameSettings.DISPLAY_MODE_LABELS[i], i)
	display_mode_opt.item_selected.connect(func(idx: int) -> void:
		GameSettings.display_mode = idx
		_update_resolution_enabled()
		GameSettings.apply_display(get_window() if is_inside_tree() else null)
		GameSettings.save_settings()
		settings_changed.emit()
	)
	dm_hb.add_child(display_mode_opt)

	var fs_tip: Label = Label.new()
	fs_tip.text = "快捷：Alt+Enter / F11"
	fs_tip.add_theme_font_size_override("font_size", 11)
	fs_tip.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	dm_hb.add_child(fs_tip)

	# 2. Window Resolution
	var res_hb: HBoxContainer = _make_row(vb, "窗口分辨率")
	resolution_opt = OptionButton.new()
	resolution_opt.name = "ResolutionOption"
	resolution_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resolution_opt.custom_minimum_size = Vector2(180.0, 32.0)
	for i: int in range(GameSettings.RESOLUTION_LABELS.size()):
		resolution_opt.add_item(GameSettings.RESOLUTION_LABELS[i], i)
	resolution_opt.item_selected.connect(func(idx: int) -> void:
		GameSettings.resolution_index = idx
		if GameSettings.display_mode == GameSettings.DISPLAY_WINDOWED:
			GameSettings.apply_display(get_window() if is_inside_tree() else null)
		GameSettings.save_settings()
		settings_changed.emit()
	)
	res_hb.add_child(resolution_opt)

	resolution_hint_lbl = Label.new()
	resolution_hint_lbl.text = "窗口化生效"
	resolution_hint_lbl.add_theme_font_size_override("font_size", 11)
	resolution_hint_lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	res_hb.add_child(resolution_hint_lbl)

	# 3. Graphics Quality Preset
	var q_hb: HBoxContainer = _make_row(vb, "画质预设")
	quality_opt = OptionButton.new()
	quality_opt.name = "QualityOption"
	quality_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quality_opt.custom_minimum_size = Vector2(180.0, 32.0)
	for i: int in range(GameSettings.QUALITY_LABELS.size()):
		quality_opt.add_item(GameSettings.QUALITY_LABELS[i], i)
	quality_opt.item_selected.connect(func(idx: int) -> void:
		GameSettings.quality_preset = idx
		var vp: Viewport = get_viewport() if is_inside_tree() else null
		GameSettings.apply_quality(vp, _world_env)
		_refresh_quality_desc()
		GameSettings.save_settings()
		settings_changed.emit()
	)
	q_hb.add_child(quality_opt)

	quality_desc_lbl = Label.new()
	quality_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quality_desc_lbl.add_theme_font_size_override("font_size", 12)
	quality_desc_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	vb.add_child(quality_desc_lbl)

	# 4. VSync
	var vs_hb: HBoxContainer = _make_row(vb, "垂直同步")
	vsync_chk = CheckButton.new()
	vsync_chk.name = "VsyncCheck"
	vsync_chk.text = "开启 VSync（减少画面撕裂）"
	vsync_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vsync_chk.toggled.connect(func(on: bool) -> void:
		GameSettings.vsync_enabled = on
		GameSettings.apply_fps_and_vsync()
		GameSettings.save_settings()
		settings_changed.emit()
	)
	vs_hb.add_child(vsync_chk)

	# 5. FPS Cap
	var fps_hb: HBoxContainer = _make_row(vb, "帧率上限")
	fps_opt = OptionButton.new()
	fps_opt.name = "FpsCapOption"
	fps_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fps_opt.custom_minimum_size = Vector2(180.0, 32.0)
	for i: int in range(GameSettings.FPS_CAP_LABELS.size()):
		fps_opt.add_item(GameSettings.FPS_CAP_LABELS[i], i)
	fps_opt.item_selected.connect(func(idx: int) -> void:
		GameSettings.fps_cap_index = idx
		GameSettings.apply_fps_and_vsync()
		GameSettings.save_settings()
		settings_changed.emit()
	)
	fps_hb.add_child(fps_opt)

	return vb


func _build_audio_page() -> VBoxContainer:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.name = "AudioSettingsPage"
	vb.add_theme_constant_override("separation", 9)

	master_slider = _add_slider_row(vb, "master", "主音量", 0.85, func(v: float) -> void:
		GameSettings.master_volume = v
		GameSettings.apply_audio_buses(_prologue_audio, _battle_sfx)
		GameSettings.save_settings()
		settings_changed.emit()
	)
	bgm_slider = _add_slider_row(vb, "bgm", "背景音乐", 0.80, func(v: float) -> void:
		GameSettings.bgm_volume = v
		GameSettings.apply_audio_buses(_prologue_audio, _battle_sfx)
		GameSettings.save_settings()
		settings_changed.emit()
	)
	sfx_slider = _add_slider_row(vb, "sfx", "交互音效", 0.85, func(v: float) -> void:
		GameSettings.sfx_volume = v
		GameSettings.apply_audio_buses(_prologue_audio, _battle_sfx)
		GameSettings.save_settings()
		settings_changed.emit()
	)
	voice_slider = _add_slider_row(vb, "voice", "角色语音", 0.90, func(v: float) -> void:
		GameSettings.voice_volume = v
		GameSettings.apply_audio_buses(_prologue_audio, _battle_sfx)
		GameSettings.save_settings()
		settings_changed.emit()
	)
	amb_slider = _add_slider_row(vb, "amb", "环境氛围", 0.60, func(v: float) -> void:
		GameSettings.ambience_volume = v
		GameSettings.apply_audio_buses(_prologue_audio, _battle_sfx)
		GameSettings.save_settings()
		settings_changed.emit()
	)

	mute_chk = CheckButton.new()
	mute_chk.name = "MuteCheck"
	mute_chk.text = "全局静音"
	mute_chk.toggled.connect(func(on: bool) -> void:
		GameSettings.muted = on
		GameSettings.apply_audio_buses(_prologue_audio, _battle_sfx)
		GameSettings.save_settings()
		settings_changed.emit()
	)
	vb.add_child(mute_chk)
	return vb


func _build_gameplay_page() -> VBoxContainer:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.name = "GameplaySettingsPage"
	vb.add_theme_constant_override("separation", 10)

	var spd_hb: HBoxContainer = _make_row(vb, "对话文字速度")
	speed_opt = OptionButton.new()
	speed_opt.name = "TextSpeedOption"
	speed_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speed_opt.custom_minimum_size = Vector2(180.0, 32.0)
	for i: int in range(GameSettings.TEXT_SPEED_LABELS.size()):
		speed_opt.add_item(GameSettings.TEXT_SPEED_LABELS[i], i)
	speed_opt.item_selected.connect(func(idx: int) -> void:
		GameSettings.text_speed_index = idx
		GameSettings.save_settings()
		text_speed_changed.emit(GameSettings.get_text_speed_rate(idx))
		settings_changed.emit()
	)
	spd_hb.add_child(speed_opt)

	arrow_chk = CheckButton.new()
	arrow_chk.name = "ArrowGuideCheck"
	arrow_chk.text = "显示屏幕边缘目标方向指引"
	arrow_chk.visible = _show_explore_opts
	arrow_chk.toggled.connect(func(on: bool) -> void:
		GameSettings.arrow_enabled = on
		GameSettings.save_settings()
		arrow_toggled.emit(on)
		settings_changed.emit()
	)
	vb.add_child(arrow_chk)

	shake_chk = CheckButton.new()
	shake_chk.name = "ReduceShakeCheck"
	shake_chk.text = "减弱战斗屏幕震动与顿帧"
	shake_chk.visible = _show_battle_opts
	shake_chk.toggled.connect(func(on: bool) -> void:
		GameSettings.reduce_shake = on
		GameSettings.save_settings()
		shake_toggled.emit(on)
		settings_changed.emit()
	)
	vb.add_child(shake_chk)

	flash_chk = CheckButton.new()
	flash_chk.name = "ReduceFlashCheck"
	flash_chk.text = "减弱狂暴闪烁与红边强光"
	flash_chk.visible = _show_battle_opts
	flash_chk.toggled.connect(func(on: bool) -> void:
		GameSettings.reduce_flash = on
		GameSettings.save_settings()
		flash_toggled.emit(on)
		settings_changed.emit()
	)
	vb.add_child(flash_chk)

	var hk_panel: PanelContainer = PanelContainer.new()
	hk_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.024, 0.088, 0.096, 0.92), PrologueTheme.COL_GOLD_DIM, 1, 6, 12, 8))
	vb.add_child(hk_panel)

	_hotkey_lbl = Label.new()
	_hotkey_lbl.text = "探索：WASD 移动 · E 交互 · M 地图 · Tab 线索 · Esc 菜单\n战斗：1–7 切主元素 · E 结束回合 · D 牌组 · L 日志 · Alt+Enter / F11 全屏"
	_hotkey_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hotkey_lbl.add_theme_font_size_override("font_size", 12)
	_hotkey_lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	hk_panel.add_child(_hotkey_lbl)

	return vb


func _make_row(parent: VBoxContainer, label_txt: String) -> HBoxContainer:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	parent.add_child(hb)

	var lbl: Label = Label.new()
	lbl.text = label_txt
	lbl.custom_minimum_size = Vector2(96.0, 0.0)
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	hb.add_child(lbl)
	return hb


func _add_slider_row(parent: VBoxContainer, key: String, label_txt: String, init_val: float, cb: Callable) -> HSlider:
	var hb: HBoxContainer = _make_row(parent, label_txt)
	var sl: HSlider = HSlider.new()
	sl.name = "Slider_%s" % key
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = init_val
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(sl)

	var pct_lbl: Label = Label.new()
	pct_lbl.text = "%d%%" % int(roundf(init_val * 100.0))
	pct_lbl.custom_minimum_size = Vector2(44.0, 0.0)
	pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pct_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	pct_lbl.add_theme_font_size_override("font_size", 13)
	pct_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	hb.add_child(pct_lbl)
	_pct_lbls[key] = pct_lbl

	sl.value_changed.connect(func(v: float) -> void:
		pct_lbl.text = "%d%%" % int(roundf(v * 100.0))
		cb.call(v)
	)
	return sl


func _update_resolution_enabled() -> void:
	if resolution_opt == null:
		return
	var is_win: bool = (GameSettings.display_mode == GameSettings.DISPLAY_WINDOWED)
	resolution_opt.disabled = not is_win
	if resolution_hint_lbl != null:
		resolution_hint_lbl.text = "窗口化生效" if is_win else "全屏自动适配"


func _refresh_quality_desc() -> void:
	if quality_desc_lbl == null:
		return
	var prof: Dictionary = GameSettings.get_quality_profile()
	quality_desc_lbl.text = "当前画质说明：%s" % str(prof.get("summary", ""))


func sync_from_settings() -> void:
	GameSettings.ensure_loaded()
	if display_mode_opt != null:
		display_mode_opt.selected = GameSettings.display_mode
	if resolution_opt != null:
		resolution_opt.selected = GameSettings.resolution_index
	_update_resolution_enabled()
	if quality_opt != null:
		quality_opt.selected = GameSettings.quality_preset
	_refresh_quality_desc()
	if vsync_chk != null:
		vsync_chk.set_pressed_no_signal(GameSettings.vsync_enabled)
	if fps_opt != null:
		fps_opt.selected = GameSettings.fps_cap_index

	_sync_slider(master_slider, "master", GameSettings.master_volume)
	_sync_slider(bgm_slider, "bgm", GameSettings.bgm_volume)
	_sync_slider(sfx_slider, "sfx", GameSettings.sfx_volume)
	_sync_slider(voice_slider, "voice", GameSettings.voice_volume)
	_sync_slider(amb_slider, "amb", GameSettings.ambience_volume)
	if mute_chk != null:
		mute_chk.set_pressed_no_signal(GameSettings.muted)

	if speed_opt != null:
		speed_opt.selected = GameSettings.text_speed_index
	if arrow_chk != null:
		arrow_chk.set_pressed_no_signal(GameSettings.arrow_enabled)
	if shake_chk != null:
		shake_chk.set_pressed_no_signal(GameSettings.reduce_shake)
	if flash_chk != null:
		flash_chk.set_pressed_no_signal(GameSettings.reduce_flash)


func _sync_slider(sl: HSlider, key: String, val: float) -> void:
	if sl != null:
		sl.set_value_no_signal(val)
	if _pct_lbls.has(key):
		_pct_lbls[key].text = "%d%%" % int(roundf(val * 100.0))
