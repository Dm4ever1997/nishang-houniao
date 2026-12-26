class_name PrologueClueBoard
extends Control

signal closed
signal synth_succeeded(synth_id: String, result_text: String, question: String)
signal synth_failed
signal tutorial_skipped

# Kept for backwards compatibility with any external readers of the old tab list.
# The live tab bar is now driven by synthesis conclusions (see GROUP_TAB_LABELS).
const CATEGORIES: Array[Dictionary] = [
	{ "id": "all", "label": "全部" },
	{ "id": "father", "label": "父亲" },
	{ "id": "fan", "label": "凡恩" },
	{ "id": "city", "label": "夜城" },
	{ "id": "tech", "label": "技术" },
]

# Four short archive labels derived from synth.json's titles / results / questions.
const GROUP_TAB_LABELS: Dictionary = {
	"S01": "第七号载体",
	"S02": "封闭天幕",
	"S03": "父亲的线",
	"S04": "上行信号",
}

const BOARD_BG_PATH: String = "res://assets/prologue/ui/clue_board_bg.png"
const FALLBACK_CLUE_ICON: String = "res://assets/icons/map_clue.png"

var _state: PrologueStateManager = null
var _data: PrologueData = null
var _tutorial_mode: bool = false
var _active_category: String = "all"
var _selected_clue_id: String = ""
var _slots: Array[String] = ["", "", ""]

var _header_lbl: Label = null
var _progress_lbl: Label = null
var _tutorial_banner: PanelContainer = null
var _tutorial_banner_lbl: Label = null
var _cat_hb: HBoxContainer = null
var _cat_btns: Dictionary[String, Button] = {}
var _clue_scroll: ScrollContainer = null
var _clue_grid: GridContainer = null
var _clue_cards: Dictionary[String, Button] = {}
var _clue_icons: Dictionary[String, Texture2D] = {}
var _empty_state: CenterContainer = null
var _empty_icon: TextureRect = null
var _empty_title_lbl: Label = null
var _empty_body_lbl: Label = null
var _slot_btns: Array[Button] = []
var _synth_btn: Button = null
var _clear_btn: Button = null
var _status_lbl: Label = null
var _detail_icon: TextureRect = null
var _detail_title: Label = null
var _detail_meta: Label = null
var _detail_body: Label = null
var _conclusions_vb: VBoxContainer = null
var _questions_vb: VBoxContainer = null
var _close_btn: Button = null

var _hover_panel: PanelContainer = null
var _hover_icon: TextureRect = null
var _hover_title: Label = null
var _hover_meta: Label = null
var _hover_body: Label = null
var _hover_clue_id: String = ""


class DraggableClueButton:
	extends Button
	var clue_id: String = ""
	var card_title: String = ""
	var card_icon: Texture2D = null

	func _get_drag_data(_at_position: Vector2) -> Variant:
		if disabled or clue_id == "":
			return null
		var preview: PanelContainer = PanelContainer.new()
		preview.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.025, 0.090, 0.100, 0.97), PrologueTheme.COL_GOLD_BRIGHT, 1, 8, 12, 8))
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		preview.add_child(hb)
		if card_icon != null:
			var ir: TextureRect = TextureRect.new()
			ir.texture = card_icon
			ir.custom_minimum_size = Vector2(40.0, 40.0)
			ir.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ir.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			hb.add_child(ir)
		var lbl: Label = Label.new()
		lbl.text = card_title
		lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
		lbl.add_theme_font_size_override("font_size", 15)
		hb.add_child(lbl)
		set_drag_preview(preview)
		return { "clue_id": clue_id }


class DropSlotButton:
	extends Button
	signal clue_dropped(slot_index: int, clue_id: String)
	var slot_index: int = 0

	func _can_drop_data(_at_position: Vector2, drag_data: Variant) -> bool:
		return typeof(drag_data) == TYPE_DICTIONARY and (drag_data as Dictionary).has("clue_id")

	func _drop_data(_at_position: Vector2, drag_data: Variant) -> void:
		if typeof(drag_data) == TYPE_DICTIONARY:
			var cid: String = str((drag_data as Dictionary).get("clue_id", ""))
			if cid != "":
				clue_dropped.emit(slot_index, cid)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	_build_ui()


func _build_ui() -> void:
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.012, 0.030, 0.035, 0.86)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var frame: PanelContainer = PanelContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 34.0
	frame.offset_right = -34.0
	frame.offset_top = 24.0
	frame.offset_bottom = -24.0
	frame.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.030, 0.105, 0.115, 0.98), PrologueTheme.COL_GOLD, 2, 10, 18, 14))
	add_child(frame)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 10)
	frame.add_child(root_vb)

	# Header bar
	var header_hb: HBoxContainer = HBoxContainer.new()
	header_hb.add_theme_constant_override("separation", 14)
	root_vb.add_child(header_hb)

	_header_lbl = Label.new()
	_header_lbl.text = "记录板 · 线索拼合"
	_header_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_header_lbl.add_theme_font_size_override("font_size", 22)
	_header_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	header_hb.add_child(_header_lbl)

	_progress_lbl = Label.new()
	_progress_lbl.text = "必得 0/8 · 补充 0/4"
	_progress_lbl.add_theme_font_size_override("font_size", 14)
	_progress_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	header_hb.add_child(_progress_lbl)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hb.add_child(sp)

	_close_btn = Button.new()
	_close_btn.text = "关闭 [Tab / Esc]"
	_close_btn.pressed.connect(_on_close_pressed)
	header_hb.add_child(_close_btn)

	# Tutorial banner (S01 guided mode)
	_tutorial_banner = PanelContainer.new()
	_tutorial_banner.visible = false
	_tutorial_banner.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.035, 0.125, 0.135, 0.97), PrologueTheme.COL_GOLD_BRIGHT, 1, 8, 12, 8))
	root_vb.add_child(_tutorial_banner)

	var tb_hb: HBoxContainer = HBoxContainer.new()
	tb_hb.add_theme_constant_override("separation", 12)
	_tutorial_banner.add_child(tb_hb)

	var tb_lbl: Label = Label.new()
	tb_lbl.text = "【418 引导教学】点击或拖拽 C01（312号封条）+ C03（逆熵核心）+ C04（回收优先级）进入下方 3 个拼合槽，点击「拼合」得出结论 S01。"
	_tutorial_banner_lbl = tb_lbl
	tb_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tb_lbl.add_theme_font_size_override("font_size", 14)
	tb_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	tb_hb.add_child(tb_lbl)

	var skip_btn: Button = Button.new()
	skip_btn.text = "跳过教学"
	skip_btn.pressed.connect(skip_tutorial)
	tb_hb.add_child(skip_btn)

	# Main 2-column body
	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 14)
	root_vb.add_child(body_hb)

	# Column 1: unlocked conclusion tabs + pinned clue board + synthesis workbench
	var left_vb: VBoxContainer = VBoxContainer.new()
	left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.size_flags_stretch_ratio = 1.55
	left_vb.add_theme_constant_override("separation", 10)
	body_hb.add_child(left_vb)

	_cat_hb = HBoxContainer.new()
	_cat_hb.add_theme_constant_override("separation", 8)
	left_vb.add_child(_cat_hb)

	_build_board(left_vb)
	_build_workbench(left_vb)
	_build_right_column(body_hb)
	_build_hover_panel()


func _build_board(parent: VBoxContainer) -> void:
	var board_frame: PanelContainer = PanelContainer.new()
	board_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_frame.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.07, 0.052, 0.038, 0.98), PrologueTheme.COL_GOLD, 1, 10, 8, 8))
	parent.add_child(board_frame)

	var board_stack: Control = Control.new()
	board_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_stack.custom_minimum_size = Vector2(0.0, 215.0)
	board_frame.add_child(board_stack)

	var bg_tex: TextureRect = TextureRect.new()
	bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_tex.texture = PrologueTheme.load_tex(BOARD_BG_PATH)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_TILE
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_stack.add_child(bg_tex)

	var tint: ColorRect = ColorRect.new()
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint.color = Color(0.02, 0.014, 0.01, 0.18)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_stack.add_child(tint)

	_clue_scroll = ScrollContainer.new()
	_clue_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_clue_scroll.offset_left = 4.0
	_clue_scroll.offset_top = 4.0
	_clue_scroll.offset_right = -4.0
	_clue_scroll.offset_bottom = -4.0
	_clue_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	board_stack.add_child(_clue_scroll)

	var board_margin: MarginContainer = MarginContainer.new()
	board_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_margin.add_theme_constant_override("margin_left", 6)
	board_margin.add_theme_constant_override("margin_right", 10)
	board_margin.add_theme_constant_override("margin_top", 8)
	board_margin.add_theme_constant_override("margin_bottom", 8)
	_clue_scroll.add_child(board_margin)

	_clue_grid = GridContainer.new()
	_clue_grid.columns = 3
	_clue_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clue_grid.add_theme_constant_override("h_separation", 10)
	_clue_grid.add_theme_constant_override("v_separation", 12)
	board_margin.add_child(_clue_grid)

	_empty_state = _build_empty_state()
	_empty_state.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_empty_state.offset_left = 16.0
	_empty_state.offset_top = 12.0
	_empty_state.offset_right = -16.0
	_empty_state.offset_bottom = -12.0
	board_stack.add_child(_empty_state)


func _build_empty_state() -> CenterContainer:
	var center: CenterContainer = CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vb: VBoxContainer = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	center.add_child(vb)

	_empty_icon = TextureRect.new()
	_empty_icon.texture = PrologueTheme.load_tex(FALLBACK_CLUE_ICON)
	_empty_icon.custom_minimum_size = Vector2(68.0, 68.0)
	_empty_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_empty_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_empty_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_empty_icon.modulate = Color(1.0, 1.0, 1.0, 0.42)
	vb.add_child(_empty_icon)

	_empty_title_lbl = Label.new()
	_empty_title_lbl.text = "板上还没有线索"
	_empty_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_empty_title_lbl.add_theme_font_size_override("font_size", 19)
	_empty_title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	vb.add_child(_empty_title_lbl)

	_empty_body_lbl = Label.new()
	_empty_body_lbl.text = "继续探索夜城。获得的线索会像卡片一样钉在这块板上；完成拼合后，新的分组才会解锁。"
	_empty_body_lbl.custom_minimum_size = Vector2(420.0, 0.0)
	_empty_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty_body_lbl.add_theme_font_size_override("font_size", 14)
	_empty_body_lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	vb.add_child(_empty_body_lbl)

	_set_mouse_ignore_recursive(center)
	return center


func _build_workbench(parent: VBoxContainer) -> void:
	# 3-slot synthesis workbench
	var synth_panel: PanelContainer = PanelContainer.new()
	synth_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.032, 0.120, 0.130, 0.97), PrologueTheme.COL_GOLD, 1, 8, 12, 10))
	parent.add_child(synth_panel)

	var synth_vb: VBoxContainer = VBoxContainer.new()
	synth_vb.add_theme_constant_override("separation", 8)
	synth_panel.add_child(synth_vb)

	var sw_hdr: HBoxContainer = HBoxContainer.new()
	synth_vb.add_child(sw_hdr)
	var sw_lbl: Label = Label.new()
	sw_lbl.text = "拼合工作台（点击线索入槽，或直接拖拽到槽位；点击槽位取出）"
	sw_lbl.add_theme_font_size_override("font_size", 13)
	sw_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD)
	sw_hdr.add_child(sw_lbl)

	var slot_hb: HBoxContainer = HBoxContainer.new()
	slot_hb.add_theme_constant_override("separation", 10)
	synth_vb.add_child(slot_hb)

	_slot_btns = []
	for si: int in range(3):
		var sb: DropSlotButton = DropSlotButton.new()
		sb.slot_index = si
		sb.custom_minimum_size = Vector2(150.0, 52.0)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.text = "槽位 %d（空）" % (si + 1)
		sb.pressed.connect(func() -> void: clear_slot(si))
		sb.clue_dropped.connect(func(idx: int, cid: String) -> void: set_slot(idx, cid))
		slot_hb.add_child(sb)
		_slot_btns.append(sb)

	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 10)
	synth_vb.add_child(act_hb)

	_status_lbl = Label.new()
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.text = "放入 3 条相关线索尝试拼合。"
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	act_hb.add_child(_status_lbl)

	_clear_btn = Button.new()
	_clear_btn.text = "清空"
	_clear_btn.pressed.connect(clear_all_slots)
	act_hb.add_child(_clear_btn)

	_synth_btn = Button.new()
	_synth_btn.text = "拼合验证"
	_synth_btn.custom_minimum_size = Vector2(124.0, 38.0)
	PrologueTheme.style_primary_button(_synth_btn)
	_synth_btn.pressed.connect(attempt_current_synth)
	act_hb.add_child(_synth_btn)


func _build_right_column(body_hb: HBoxContainer) -> void:
	# Column 2: Selected clue detail + Conclusions + Unsolved Questions
	var right_vb: VBoxContainer = VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.size_flags_stretch_ratio = 1.0
	right_vb.add_theme_constant_override("separation", 10)
	body_hb.add_child(right_vb)

	var detail_panel: PanelContainer = PanelContainer.new()
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_panel.size_flags_stretch_ratio = 1.0
	detail_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.032, 0.120, 0.130, 0.97), PrologueTheme.COL_GOLD_DIM, 1, 8, 14, 12))
	right_vb.add_child(detail_panel)

	var det_vb: VBoxContainer = VBoxContainer.new()
	det_vb.add_theme_constant_override("separation", 6)
	detail_panel.add_child(det_vb)

	var det_header: HBoxContainer = HBoxContainer.new()
	det_header.add_theme_constant_override("separation", 10)
	det_vb.add_child(det_header)

	_detail_icon = TextureRect.new()
	_detail_icon.texture = PrologueTheme.load_tex(FALLBACK_CLUE_ICON)
	_detail_icon.custom_minimum_size = Vector2(48.0, 48.0)
	_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	det_header.add_child(_detail_icon)

	var det_title_vb: VBoxContainer = VBoxContainer.new()
	det_title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_title_vb.add_theme_constant_override("separation", 2)
	det_header.add_child(det_title_vb)

	_detail_title = Label.new()
	_detail_title.text = "悬停或选中一条线索查看原文"
	_detail_title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_detail_title.add_theme_font_size_override("font_size", 16)
	_detail_title.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	_detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det_title_vb.add_child(_detail_title)

	_detail_meta = Label.new()
	_detail_meta.text = "线索获得后会钉在板上"
	_detail_meta.add_theme_font_size_override("font_size", 12)
	_detail_meta.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	_detail_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det_title_vb.add_child(_detail_meta)

	var det_scroll: ScrollContainer = ScrollContainer.new()
	det_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	det_vb.add_child(det_scroll)

	_detail_body = Label.new()
	_detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_body.add_theme_font_size_override("font_size", 14)
	_detail_body.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	det_scroll.add_child(_detail_body)

	var cq_panel: PanelContainer = PanelContainer.new()
	cq_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cq_panel.size_flags_stretch_ratio = 1.05
	cq_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.030, 0.115, 0.125, 0.97), PrologueTheme.COL_GOLD_DIM, 1, 8, 12, 10))
	right_vb.add_child(cq_panel)

	var cq_scroll: ScrollContainer = ScrollContainer.new()
	cq_panel.add_child(cq_scroll)

	var cq_vb: VBoxContainer = VBoxContainer.new()
	cq_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cq_vb.add_theme_constant_override("separation", 8)
	cq_scroll.add_child(cq_vb)

	var con_hdr: Label = Label.new()
	con_hdr.text = "已拼合结论（S01–S04）"
	con_hdr.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	con_hdr.add_theme_font_size_override("font_size", 15)
	con_hdr.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	cq_vb.add_child(con_hdr)

	_conclusions_vb = VBoxContainer.new()
	_conclusions_vb.add_theme_constant_override("separation", 6)
	cq_vb.add_child(_conclusions_vb)

	var q_hdr: Label = Label.new()
	q_hdr.text = "未解问题"
	q_hdr.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	q_hdr.add_theme_font_size_override("font_size", 15)
	q_hdr.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	cq_vb.add_child(q_hdr)

	_questions_vb = VBoxContainer.new()
	_questions_vb.add_theme_constant_override("separation", 4)
	cq_vb.add_child(_questions_vb)


func _build_hover_panel() -> void:
	_hover_panel = PanelContainer.new()
	_hover_panel.visible = false
	_hover_panel.z_index = 90
	_hover_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hover_panel.custom_minimum_size = Vector2(392.0, 0.0)
	_hover_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.025, 0.090, 0.100, 0.985), PrologueTheme.COL_GOLD_BRIGHT, 1, 8, 14, 10))
	add_child(_hover_panel)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_hover_panel.add_child(vb)

	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	vb.add_child(top_hb)

	_hover_icon = TextureRect.new()
	_hover_icon.custom_minimum_size = Vector2(50.0, 50.0)
	_hover_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hover_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top_hb.add_child(_hover_icon)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 3)
	top_hb.add_child(title_vb)

	_hover_title = Label.new()
	_hover_title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_hover_title.add_theme_font_size_override("font_size", 17)
	_hover_title.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	_hover_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_vb.add_child(_hover_title)

	_hover_meta = Label.new()
	_hover_meta.add_theme_font_size_override("font_size", 12)
	_hover_meta.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	_hover_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_vb.add_child(_hover_meta)

	_hover_body = Label.new()
	_hover_body.custom_minimum_size = Vector2(356.0, 0.0)
	_hover_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hover_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hover_body.add_theme_font_size_override("font_size", 14)
	_hover_body.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	vb.add_child(_hover_body)

	_set_mouse_ignore_recursive(_hover_panel)


func open_board(p_state: PrologueStateManager, p_data: PrologueData, tutorial_mode: bool = false) -> void:
	_state = p_state
	_data = p_data
	_tutorial_mode = tutorial_mode
	_active_category = "all"
	_slots = ["", "", ""]
	_selected_clue_id = ""
	_tutorial_banner.visible = tutorial_mode
	if tutorial_mode and _tutorial_banner_lbl != null:
		var guide_label: String = "418"
		if p_state != null and p_state.is_flag_true("guide_named"):
			guide_label = p_state.guide_name
		_tutorial_banner_lbl.text = "【%s 引导教学】点击或拖拽 C01（312号封条）+ C03（逆熵核心）+ C04（回收优先级）进入下方 3 个拼合槽，点击「拼合」得出结论 S01。" % guide_label
	_header_lbl.text = "记录板 · 首次拼合教学（S01）" if tutorial_mode else "记录板 · 线索拼合"
	_status_lbl.text = "放入 C01 + C03 + C04 拼合第一条结论。" if tutorial_mode else "放入 3 条相关线索尝试拼合。"
	_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT if tutorial_mode else PrologueTheme.COL_MUTED)
	_reset_clue_detail()
	hide_clue_hover()
	refresh_view()
	visible = true
	if _close_btn != null:
		_close_btn.grab_focus()


func is_tutorial_mode() -> bool:
	return _tutorial_mode


## 强制引导用：返回线索卡 / 拼合按钮 / 关闭按钮的屏幕矩形（不可见时返回空 Rect2）。
func get_tutorial_card_rect(cid: String) -> Rect2:
	if _clue_cards.has(cid):
		var c: Control = _clue_cards[cid] as Control
		if c != null and is_instance_valid(c) and c.is_visible_in_tree():
			return c.get_global_rect()
	return Rect2()


func get_tutorial_synth_rect() -> Rect2:
	if _synth_btn != null and is_instance_valid(_synth_btn) and _synth_btn.is_visible_in_tree():
		return _synth_btn.get_global_rect()
	return Rect2()


func get_tutorial_close_rect() -> Rect2:
	if _close_btn != null and is_instance_valid(_close_btn) and _close_btn.is_visible_in_tree():
		return _close_btn.get_global_rect()
	return Rect2()


func get_tutorial_banner_rect() -> Rect2:
	if _tutorial_banner != null and is_instance_valid(_tutorial_banner) and _tutorial_banner.is_visible_in_tree():
		return _tutorial_banner.get_global_rect()
	return Rect2()


func skip_tutorial() -> void:
	if _state != null:
		_state.set_flag("clue_tutorial_skipped", true)
	_tutorial_mode = false
	_tutorial_banner.visible = false
	_header_lbl.text = "记录板 · 线索拼合"
	hide_clue_hover()
	tutorial_skipped.emit()
	refresh_view()


func refresh_view() -> void:
	if _state == null or _data == null:
		return
	var prog: Dictionary = _state.get_clue_progress()
	_progress_lbl.text = "必得 %d/%d · 补充 %d/%d" % [
		int(prog.get("required_found", 0)),
		int(prog.get("required_total", 8)),
		int(prog.get("optional_found", 0)),
		int(prog.get("optional_total", 4)),
	]
	_rebuild_category_tabs()
	_rebuild_clue_cards()
	_refresh_slot_buttons()
	_refresh_conclusions_and_questions()
	if _selected_clue_id != "" and _state.has_clue(_selected_clue_id):
		_show_clue_detail(_selected_clue_id)
	else:
		_selected_clue_id = ""
		_reset_clue_detail()


# ---------------------------------------------------------------------------
# Tab / group unlocking
# ---------------------------------------------------------------------------


func get_unlocked_group_ids() -> Array[String]:
	var out: Array[String] = []
	if _state == null or _data == null:
		return out
	for sid: String in _data.synth_order:
		if _state.synth_done.has(sid):
			out.append(sid)
	return out


func get_visible_tab_ids() -> Array[String]:
	var out: Array[String] = []
	for key: String in _cat_btns.keys():
		out.append(key)
	return out


func get_group_label(synth_id: String) -> String:
	if GROUP_TAB_LABELS.has(synth_id):
		return str(GROUP_TAB_LABELS[synth_id])
	if _data != null:
		var recipe: Dictionary = _data.get_synth(synth_id)
		if not recipe.is_empty():
			return str(recipe.get("title", synth_id))
	return synth_id


func get_active_category() -> String:
	return _active_category


func set_active_category(category_id: String) -> bool:
	if not _cat_btns.has(category_id):
		return false
	if _tutorial_mode and category_id != "all":
		return false
	if category_id != "all":
		if _state == null or _data == null:
			return false
		if not _state.synth_done.has(category_id) or not _data.synth_recipes.has(category_id):
			return false
	_active_category = category_id
	for key: String in _cat_btns.keys():
		_cat_btns[key].set_pressed_no_signal(key == _active_category)
	_rebuild_clue_cards()
	return true


func _rebuild_category_tabs() -> void:
	if _cat_hb == null:
		return
	_clear_children(_cat_hb)
	_cat_btns.clear()
	_add_category_tab("all", "全部")
	if not _tutorial_mode:
		for sid: String in get_unlocked_group_ids():
			_add_category_tab(sid, get_group_label(sid))
	if not _cat_btns.has(_active_category):
		_active_category = "all"
	for key: String in _cat_btns.keys():
		_cat_btns[key].set_pressed_no_signal(key == _active_category)


func _add_category_tab(tab_id: String, label: String) -> void:
	var btn: Button = Button.new()
	btn.text = label
	btn.toggle_mode = true
	btn.custom_minimum_size = Vector2(86.0, 34.0)
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_stylebox_override("normal", _make_category_tab_style(Color(0.040, 0.135, 0.145, 0.96), PrologueTheme.COL_GOLD_DIM))
	btn.add_theme_stylebox_override("hover", _make_category_tab_style(Color(0.065, 0.185, 0.195, 0.98), PrologueTheme.COL_GOLD_BRIGHT))
	btn.add_theme_stylebox_override("pressed", _make_category_tab_style(Color(0.22, 0.17, 0.09, 0.98), PrologueTheme.COL_GOLD_BRIGHT))
	btn.add_theme_stylebox_override("focus", _make_category_tab_style(Color(0.065, 0.185, 0.195, 0.98), PrologueTheme.COL_GOLD))
	btn.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	btn.add_theme_color_override("font_hover_color", PrologueTheme.COL_TEXT_WARM)
	btn.add_theme_color_override("font_pressed_color", PrologueTheme.COL_GOLD_BRIGHT)
	btn.add_theme_color_override("font_focus_color", PrologueTheme.COL_GOLD_BRIGHT)
	btn.pressed.connect(func() -> void: set_active_category(tab_id))
	_cat_hb.add_child(btn)
	_cat_btns[tab_id] = btn


func _make_category_tab_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = PrologueTheme.make_button(bg, border, 16, 14, 6)
	sb.border_width_bottom = 1
	return sb


# ---------------------------------------------------------------------------
# Clue cards / empty state / visibility
# ---------------------------------------------------------------------------


func get_visible_clue_ids() -> Array[String]:
	return _collect_visible_clue_ids()


func get_clue_card_icon(cid: String) -> Texture2D:
	if not _clue_icons.has(cid):
		return null
	return _clue_icons[cid] as Texture2D


func is_empty_state_visible() -> bool:
	return _empty_state != null and _empty_state.visible


func get_empty_state_title() -> String:
	if _empty_title_lbl == null:
		return ""
	return _empty_title_lbl.text


func _collect_visible_clue_ids() -> Array[String]:
	var out: Array[String] = []
	if _state == null or _data == null:
		return out
	if _tutorial_mode:
		return _collect_owned_for_recipe("S01")
	if _active_category != "all":
		if _state.synth_done.has(_active_category):
			return _collect_owned_for_recipe(_active_category)
		return out
	for cid: String in _data.clue_order:
		if _state.has_clue(cid):
			out.append(cid)
	return out


func _collect_owned_for_recipe(synth_id: String) -> Array[String]:
	var out: Array[String] = []
	if _state == null or _data == null:
		return out
	var recipe: Dictionary = _data.get_synth(synth_id)
	if recipe.is_empty():
		return out
	var required: Dictionary = {}
	for req_var: Variant in (recipe.get("requires", []) as Array):
		required[str(req_var)] = true
	for cid: String in _data.clue_order:
		if required.has(cid) and _state.has_clue(cid):
			out.append(cid)
	return out


func _rebuild_clue_cards() -> void:
	hide_clue_hover()
	if _clue_grid != null:
		_clear_children(_clue_grid)
	_clue_cards.clear()
	_clue_icons.clear()
	if _state == null or _data == null:
		_update_empty_state([])
		return
	var visible_ids: Array[String] = _collect_visible_clue_ids()
	for cid: String in visible_ids:
		var cdef: Dictionary = _data.get_clue(cid)
		var btn: DraggableClueButton = _make_clue_card(cid, cdef)
		_clue_grid.add_child(btn)
		_clue_cards[cid] = btn
	_update_empty_state(visible_ids)


func _update_empty_state(visible_ids: Array[String]) -> void:
	var has_cards: bool = not visible_ids.is_empty()
	if _clue_scroll != null:
		_clue_scroll.visible = has_cards
	if _empty_state != null:
		_empty_state.visible = not has_cards
	if has_cards:
		return
	if _state != null and _state.clues_found.is_empty():
		if _empty_title_lbl != null:
			_empty_title_lbl.text = "板上还没有线索"
		if _empty_body_lbl != null:
			_empty_body_lbl.text = "继续探索夜城。获得的线索会像卡片一样钉在这块板上；完成拼合后，新的分组才会解锁。"
	elif _tutorial_mode:
		if _empty_title_lbl != null:
			_empty_title_lbl.text = "还没有可用于教学的线索"
		if _empty_body_lbl != null:
			_empty_body_lbl.text = "需要先取得 C01、C03、C04，才能完成第一次拼合。"
	else:
		if _empty_title_lbl != null:
			_empty_title_lbl.text = "这一组还没有线索"
		if _empty_body_lbl != null:
			_empty_body_lbl.text = "切换回「全部」查看已获得的其他线索。"


func _make_clue_card(cid: String, cdef: Dictionary) -> DraggableClueButton:
	var title: String = str(cdef.get("title", cid))
	var icon_path: String = str(cdef.get("icon", ""))
	var icon_tex: Texture2D = _load_clue_icon(icon_path)
	_clue_icons[cid] = icon_tex
	var accent: Color = Color(str(cdef.get("color", "#D4A853")))
	var in_slot: bool = _slots.has(cid)

	var btn: DraggableClueButton = DraggableClueButton.new()
	btn.name = "ClueCard_" + cid
	btn.clue_id = cid
	btn.card_title = title
	btn.card_icon = icon_tex
	btn.text = ""
	btn.custom_minimum_size = Vector2(184.0, 90.0)
	btn.size_flags_horizontal = Control.SIZE_FILL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var bg: Color = Color("#0E3236") if not in_slot else Color("#1A4E50")
	var border: Color = PrologueTheme.COL_GOLD_DIM if not in_slot else PrologueTheme.COL_GOLD_BRIGHT
	btn.add_theme_stylebox_override("normal", _make_card_style(bg, border))
	btn.add_theme_stylebox_override("hover", _make_card_style(Color("#16464A"), PrologueTheme.COL_GOLD_BRIGHT))
	btn.add_theme_stylebox_override("pressed", _make_card_style(Color("#226063"), PrologueTheme.COL_GOLD_BRIGHT))
	btn.add_theme_stylebox_override("focus", _make_card_style(Color("#16464A"), PrologueTheme.COL_GOLD))
	btn.add_theme_stylebox_override("disabled", _make_card_style(Color("#0A1D1F"), Color("#2C3E3E")))
	btn.pressed.connect(func() -> void: _on_clue_card_clicked(cid))
	btn.mouse_entered.connect(func() -> void: _on_clue_card_hover(cid))
	btn.mouse_exited.connect(func() -> void: hide_clue_hover())

	# Category colour bar
	var bar: Panel = Panel.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.anchor_left = 0.0
	bar.anchor_top = 0.0
	bar.anchor_right = 0.0
	bar.anchor_bottom = 1.0
	bar.offset_left = 3.0
	bar.offset_right = 7.0
	bar.offset_top = 8.0
	bar.offset_bottom = -8.0
	var bar_sb: StyleBoxFlat = StyleBoxFlat.new()
	bar_sb.bg_color = accent
	bar_sb.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("panel", bar_sb)
	btn.add_child(bar)

	# Icon + short title
	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 14.0
	row.offset_top = 6.0
	row.offset_right = -8.0
	row.offset_bottom = -6.0
	row.add_theme_constant_override("separation", 10)
	btn.add_child(row)

	var icon_rect: TextureRect = TextureRect.new()
	icon_rect.texture = icon_tex
	icon_rect.custom_minimum_size = Vector2(58.0, 58.0)
	icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(icon_rect)

	var text_vb: VBoxContainer = VBoxContainer.new()
	text_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	text_vb.add_theme_constant_override("separation", 2)
	row.add_child(text_vb)

	var meta_lbl: Label = Label.new()
	meta_lbl.text = "%s · %s" % [cid, _clue_category_label(cdef)]
	meta_lbl.clip_text = true
	meta_lbl.add_theme_font_size_override("font_size", 11)
	meta_lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	text_vb.add_child(meta_lbl)

	var title_lbl: Label = Label.new()
	title_lbl.text = title
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	text_vb.add_child(title_lbl)

	if in_slot:
		var slot_lbl: Label = Label.new()
		slot_lbl.text = "已入槽"
		slot_lbl.add_theme_font_size_override("font_size", 11)
		slot_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
		text_vb.add_child(slot_lbl)

	# Brass pushpin
	var pin: Panel = Panel.new()
	pin.anchor_left = 0.5
	pin.anchor_right = 0.5
	pin.anchor_top = 0.0
	pin.anchor_bottom = 0.0
	pin.offset_left = -7.0
	pin.offset_top = -7.0
	pin.offset_right = 7.0
	pin.offset_bottom = 7.0
	var pin_sb: StyleBoxFlat = StyleBoxFlat.new()
	pin_sb.bg_color = Color("#B99143")
	pin_sb.border_color = PrologueTheme.COL_GOLD_BRIGHT
	pin_sb.set_border_width_all(1)
	pin_sb.set_corner_radius_all(8)
	pin_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	pin_sb.shadow_size = 3
	pin_sb.shadow_offset = Vector2(0.0, 2.0)
	pin.add_theme_stylebox_override("panel", pin_sb)
	btn.add_child(pin)

	_set_mouse_ignore_recursive(bar)
	_set_mouse_ignore_recursive(row)
	_set_mouse_ignore_recursive(pin)
	return btn


func _make_card_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = PrologueTheme.make_button(bg, border, 8, 0, 0)
	sb.border_width_bottom = 3
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.38)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0.0, 2.0)
	return sb


func _load_clue_icon(icon_path: String) -> Texture2D:
	var tex: Texture2D = null
	if icon_path != "":
		tex = PrologueTheme.load_tex(icon_path)
	if tex == null:
		tex = PrologueTheme.load_tex(FALLBACK_CLUE_ICON)
	return tex


func _clue_category_label(cdef: Dictionary) -> String:
	var cat: String = str(cdef.get("category", ""))
	if _data != null:
		var cat_def: Dictionary = _data.clue_categories.get(cat, {})
		var label: String = str(cat_def.get("label", ""))
		if label != "":
			return label
	return cat


func _clue_meta_text(cdef: Dictionary) -> String:
	var kind: String = "必得线索" if bool(cdef.get("required", false)) else "可选补充记录"
	return "%s · 来源：%s" % [kind, str(cdef.get("source_hint", ""))]


func _on_clue_card_clicked(cid: String) -> void:
	_selected_clue_id = cid
	_show_clue_detail(cid)
	place_clue_in_next_slot(cid)


func _on_clue_card_hover(cid: String) -> void:
	show_clue_hover(cid)


func show_clue_hover(cid: String) -> bool:
	if _state == null or _data == null or not _state.has_clue(cid):
		return false
	var cdef: Dictionary = _data.get_clue(cid)
	if cdef.is_empty() or _hover_panel == null:
		return false
	_hover_clue_id = cid
	_hover_icon.texture = _load_clue_icon(str(cdef.get("icon", "")))
	_hover_title.text = "%s · %s" % [cid, str(cdef.get("title", ""))]
	_hover_meta.text = _clue_meta_text(cdef)
	_hover_body.text = str(cdef.get("text", ""))
	_hover_panel.visible = true
	_hover_panel.reset_size()
	# reset_size() can keep a stale full-height size after a previous open; pin it to real content.
	var hover_min: Vector2 = _hover_panel.get_combined_minimum_size()
	_hover_panel.size = Vector2(maxf(392.0, hover_min.x), hover_min.y)
	var holder: Control = null
	if _clue_cards.has(cid):
		holder = _clue_cards[cid] as Control
	if holder != null and is_instance_valid(holder):
		_position_hover_panel(holder)
	else:
		_hover_panel.position = Vector2(36.0, 96.0)
	call_deferred("_reposition_hover_panel", cid)
	return true


func hide_clue_hover() -> void:
	if _hover_panel != null:
		_hover_panel.visible = false
	_hover_clue_id = ""


func is_clue_hover_visible() -> bool:
	return _hover_panel != null and _hover_panel.visible


func get_hover_clue_text() -> String:
	if _hover_body == null:
		return ""
	return _hover_body.text


func _position_hover_panel(card: Control) -> void:
	var root_rect: Rect2 = get_global_rect()
	var card_rect: Rect2 = card.get_global_rect()
	var local_pos: Vector2 = card_rect.position - root_rect.position
	var panel_size: Vector2 = _hover_panel.size
	var x: float = local_pos.x + card_rect.size.x + 14.0
	if x + panel_size.x > size.x - 10.0:
		x = local_pos.x - panel_size.x - 14.0
	var y: float = local_pos.y
	x = maxf(10.0, x)
	y = clampf(y, 10.0, maxf(10.0, size.y - panel_size.y - 10.0))
	_hover_panel.position = Vector2(x, y)


func _reposition_hover_panel(cid: String) -> void:
	if _hover_panel == null or not _hover_panel.visible or cid != _hover_clue_id:
		return
	if not _clue_cards.has(cid):
		return
	var card: Control = _clue_cards[cid] as Control
	if card == null or not is_instance_valid(card):
		return
	# Wait one layout frame: autowrap minimum height at width 0 is far taller than at final width.
	await get_tree().process_frame
	if not _hover_panel.visible or cid != _hover_clue_id:
		return
	_hover_panel.reset_size()
	var hover_min: Vector2 = _hover_panel.get_combined_minimum_size()
	_hover_panel.size = Vector2(maxf(392.0, hover_min.x), hover_min.y)
	_position_hover_panel(card)


# ---------------------------------------------------------------------------
# Slots / synthesis
# ---------------------------------------------------------------------------


func place_clue_in_next_slot(cid: String) -> bool:
	if _state == null or not _state.has_clue(cid):
		return false
	if _slots.has(cid):
		return true
	for i: int in range(_slots.size()):
		if _slots[i] == "":
			_slots[i] = cid
			_refresh_slot_buttons()
			_rebuild_clue_cards()
			return true
	return false


func set_slot(slot_idx: int, cid: String) -> bool:
	if slot_idx < 0 or slot_idx >= _slots.size() or _state == null or not _state.has_clue(cid):
		return false
	for i: int in range(_slots.size()):
		if _slots[i] == cid:
			_slots[i] = ""
	_slots[slot_idx] = cid
	_selected_clue_id = cid
	_show_clue_detail(cid)
	_refresh_slot_buttons()
	_rebuild_clue_cards()
	return true


func clear_slot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _slots.size():
		return
	_slots[slot_idx] = ""
	_refresh_slot_buttons()
	_rebuild_clue_cards()


func clear_all_slots() -> void:
	_slots = ["", "", ""]
	_refresh_slot_buttons()
	_rebuild_clue_cards()


func _refresh_slot_buttons() -> void:
	for i: int in range(_slot_btns.size()):
		var cid: String = _slots[i]
		if cid == "":
			_slot_btns[i].text = "槽位 %d（空）" % (i + 1)
			_slot_btns[i].add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#081D1F"), PrologueTheme.COL_GOLD_DIM, 6, 8, 6))
		else:
			var title: String = str(_data.get_clue(cid).get("title", cid)) if _data != null else cid
			_slot_btns[i].text = "%s · %s" % [cid, title]
			_slot_btns[i].add_theme_stylebox_override("normal", PrologueTheme.make_button(Color("#17494C"), PrologueTheme.COL_GOLD_BRIGHT, 6, 8, 6))


func attempt_current_synth() -> Dictionary:
	if _state == null:
		return { "ok": false, "reason": "no_state" }
	var chosen: Array[String] = []
	for cid: String in _slots:
		if cid != "":
			chosen.append(cid)
	if chosen.size() < 3:
		_status_lbl.text = "需要放满 3 条线索才能拼合。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
		synth_failed.emit()
		return { "ok": false, "reason": "incomplete_slots" }
	var res: Dictionary = _state.attempt_synth(chosen)
	if bool(res.get("ok", false)):
		var sid: String = str(res.get("synth_id", ""))
		var rtxt: String = str(res.get("result_text", ""))
		var qtxt: String = str(res.get("question", ""))
		_status_lbl.text = "拼合成功：%s — 已解锁未解问题「%s」" % [sid, qtxt]
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		if _tutorial_mode and sid == "S01":
			_tutorial_mode = false
			_tutorial_banner.visible = false
			_header_lbl.text = "记录板 · 线索拼合"
		clear_all_slots()
		refresh_view()
		synth_succeeded.emit(sid, rtxt, qtxt)
	else:
		_status_lbl.text = "这三条线索无法直接拼出结论，已重置槽位。"
		_status_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)
		clear_all_slots()
		synth_failed.emit()
	return res


# ---------------------------------------------------------------------------
# Detail / conclusions
# ---------------------------------------------------------------------------


func _show_clue_detail(cid: String) -> void:
	if _data == null or _state == null or not _state.has_clue(cid):
		return
	var cdef: Dictionary = _data.get_clue(cid)
	_detail_icon.texture = _load_clue_icon(str(cdef.get("icon", "")))
	_detail_title.text = "%s · %s" % [cid, str(cdef.get("title", ""))]
	_detail_meta.text = _clue_meta_text(cdef)
	_detail_body.text = str(cdef.get("text", ""))


func _reset_clue_detail() -> void:
	if _detail_title == null:
		return
	_detail_icon.texture = PrologueTheme.load_tex(FALLBACK_CLUE_ICON)
	_detail_title.text = "悬停或选中一条线索查看原文"
	_detail_meta.text = "线索获得后会钉在板上"
	_detail_body.text = ""


func get_detail_text() -> String:
	if _detail_body == null:
		return ""
	return _detail_body.text


func _refresh_conclusions_and_questions() -> void:
	_clear_children(_conclusions_vb)
	_clear_children(_questions_vb)
	if _state == null or _data == null:
		return

	var has_any_question: bool = false
	for sid: String in _data.synth_order:
		var rec: Dictionary = _data.get_synth(sid)
		var done: bool = _state.synth_done.has(sid)
		var card: PanelContainer = PanelContainer.new()
		card.add_theme_stylebox_override("panel", PrologueTheme.make_panel(
			Color(0.035, 0.135, 0.145, 0.96) if done else Color(0.025, 0.090, 0.100, 0.90),
			PrologueTheme.COL_GOLD if done else Color("#2C4A4C"),
			1, 6, 10, 6
		))
		_conclusions_vb.add_child(card)
		var lbl: Label = Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 13)
		if done:
			lbl.text = "[%s · %s]\n%s" % [sid, str(rec.get("title", "")), str(rec.get("result_text", ""))]
			lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
			var ql: Label = Label.new()
			ql.text = "？ %s" % str(rec.get("question", ""))
			ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ql.add_theme_font_size_override("font_size", 14)
			ql.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
			_questions_vb.add_child(ql)
			has_any_question = true
		else:
			lbl.text = "[%s] 未拼合（需要 3 条线索）" % sid
			lbl.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
		card.add_child(lbl)

	if not has_any_question:
		var q_def: Label = Label.new()
		q_def.text = "？ 为什么是 417？（完成拼合 S01 解锁）"
		q_def.add_theme_font_size_override("font_size", 13)
		q_def.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
		_questions_vb.add_child(q_def)


func _on_close_pressed() -> void:
	hide_clue_hover()
	if _tutorial_mode and _state != null and not _state.is_flag_true("clue_tutorial_done"):
		_state.set_flag("clue_tutorial_skipped", true)
	visible = false
	closed.emit()


func _unhandled_input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode == KEY_TAB or ke.keycode == KEY_ESCAPE):
			get_viewport().set_input_as_handled()
			_on_close_pressed()


# ---------------------------------------------------------------------------
# Small helpers
# ---------------------------------------------------------------------------


func _clear_children(node: Node) -> void:
	if node == null:
		return
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


func _set_mouse_ignore_recursive(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Node in node.get_children():
		_set_mouse_ignore_recursive(child)
