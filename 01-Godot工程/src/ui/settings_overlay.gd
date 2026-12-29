class_name SettingsOverlay
extends PanelContainer

signal closed
signal shake_toggled(reduce: bool)
signal flash_toggled(reduce: bool)

var _sfx: SfxSynth = null
var _world_env: Environment = null
var settings_content: SettingsPanelContent = null
var _close_btn: Button = null


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_stylebox_override("panel", UiTheme.make_box(Color(0.03, 0.04, 0.07, 0.88), Color.TRANSPARENT, 0, 0, 24, 24))
	visible = false
	z_index = 90
	_build_ui()


func bind_audio(sfx: SfxSynth) -> void:
	_sfx = sfx
	if settings_content != null:
		settings_content.bind_targets(null, _sfx, _world_env)


func bind_world_env(env: Environment) -> void:
	_world_env = env
	if settings_content != null:
		settings_content.bind_targets(null, _sfx, _world_env)


func sync_accessibility(reduce_shake: bool, reduce_flash: bool) -> void:
	GameSettings.reduce_shake = reduce_shake
	GameSettings.reduce_flash = reduce_flash
	if settings_content != null:
		settings_content.sync_from_settings()


func sync_from_settings() -> void:
	if settings_content != null:
		settings_content.sync_from_settings()


func open_overlay() -> void:
	sync_from_settings()
	visible = true
	if _close_btn != null:
		_close_btn.grab_focus()


func close_overlay() -> void:
	visible = false
	closed.emit()


func _build_ui() -> void:
	var center: CenterContainer = CenterContainer.new()
	add_child(center)

	var box: PanelContainer = PanelContainer.new()
	box.custom_minimum_size = Vector2(640.0, 500.0)
	box.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_GOLD_CORE, 0.96, 10, 22, 18))
	CommercialUiTheme.attach_beveled_chrome(box, CommercialUiTheme.COL_GOLD_CORE, 12.0, true)
	center.add_child(box)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	box.add_child(vb)

	var hdr: HBoxContainer = HBoxContainer.new()
	vb.add_child(hdr)

	var title: Label = Label.new()
	title.text = "系统设置 · 显示与音频"
	title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", UiTheme.COL_GOLD)
	hdr.add_child(title)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	_close_btn = Button.new()
	_close_btn.text = "完成并返回 [Esc]"
	_close_btn.custom_minimum_size = Vector2(148.0, 34.0)
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(close_overlay)
	hdr.add_child(_close_btn)

	settings_content = SettingsPanelContent.new(false, true)
	settings_content.name = "SettingsPanelContent"
	settings_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_content.shake_toggled.connect(func(on: bool) -> void: shake_toggled.emit(on))
	settings_content.flash_toggled.connect(func(on: bool) -> void: flash_toggled.emit(on))
	vb.add_child(settings_content)
