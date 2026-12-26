class_name PrologueChapterEndOverlay
extends Control

## 第一章《赤沙》· 完 —— 黑屏字幕收束（S5 启程）
signal return_to_title_pressed

var _title_lbl: Label = null
var _lines_lbl: Label = null
var _title_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _build_ui() -> void:
	var veil: ColorRect = ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.008, 0.014, 0.022, 0.985)
	add_child(veil)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 22)
	center.add_child(vb)

	var eyebrow: Label = Label.new()
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.text = "CHAPTER 1 // CHISHA"
	eyebrow.add_theme_font_size_override("font_size", 13)
	eyebrow.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	vb.add_child(eyebrow)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.text = "第一章《赤沙》 · 完"
	_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 34)
	_title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	vb.add_child(_title_lbl)

	_lines_lbl = Label.new()
	_lines_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lines_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lines_lbl.add_theme_font_size_override("font_size", 20)
	_lines_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	vb.add_child(_lines_lbl)

	var btn_hb: HBoxContainer = HBoxContainer.new()
	btn_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(btn_hb)

	_title_btn = Button.new()
	_title_btn.text = "返回标题"
	_title_btn.custom_minimum_size = Vector2(200.0, 46.0)
	PrologueTheme.style_primary_button(_title_btn)
	_title_btn.pressed.connect(func() -> void: return_to_title_pressed.emit())
	btn_hb.add_child(_title_btn)


func open_ending(lines_text: String, title_text: String = "第一章《赤沙》 · 完") -> void:
	_title_lbl.text = title_text
	_lines_lbl.text = lines_text
	visible = true
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	if _title_btn != null:
		_title_btn.grab_focus()


func _process(delta: float) -> void:
	if not visible:
		return
	if modulate.a < 1.0:
		modulate.a = minf(1.0, modulate.a + delta * 1.4)
