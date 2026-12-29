class_name ArmoryBackpackUI
extends Control
## 《候鸟号军需库》——v2.0 商业旗舰四标签页背包 / 192 卡全图鉴与获取指南 / 5×30 预设构筑器 / 船员与信物档案

signal closed
signal planet_locate_requested(planet_id: String)
signal preset_saved(slot_index: int)

const TAB_DEFS: Array[Dictionary] = [
	{ "id": "materials", "label": "星球特产与勘探物资" },
	{ "id": "codex", "label": "全卡池图鉴与获取指南" },
	{ "id": "presets", "label": "战术卡组预设配装" },
	{ "id": "crew", "label": "航行信物与船员档案" },
]

const ELEMENT_FILTERS: Array[Dictionary] = [
	{ "id": "all", "label": "全部" },
	{ "id": "universal", "label": "通用" },
	{ "id": "form", "label": "形态" },
	{ "id": "kinetic", "label": "动能" },
	{ "id": "thermal", "label": "热能" },
	{ "id": "gravity", "label": "重力" },
	{ "id": "electromagnetic", "label": "电磁" },
	{ "id": "pressure", "label": "气压" },
	{ "id": "radiation", "label": "辐射" },
	{ "id": "biochemical", "label": "生化" },
]

const COST_FILTERS: Array[Dictionary] = [
	{ "id": "all", "label": "全部费用" },
	{ "id": "0-1", "label": "0-1" },
	{ "id": "2-3", "label": "2-3" },
	{ "id": "4-6", "label": "4-6" },
	{ "id": "7-10", "label": "7-10" },
	{ "id": "11-14", "label": "11-14超限" },
]

const RARITY_FILTERS: Array[Dictionary] = [
	{ "id": "all", "label": "全部稀有度" },
	{ "id": "starter", "label": "基础" },
	{ "id": "common", "label": "常规" },
	{ "id": "uncommon", "label": "精良" },
	{ "id": "rare", "label": "稀有" },
	{ "id": "mythic", "label": "神话超限" },
]

const OWN_FILTERS: Array[Dictionary] = [
	{ "id": "all", "label": "全部持有" },
	{ "id": "owned", "label": "已拥有" },
	{ "id": "unowned", "label": "未拥有" },
]

## 8 名核心船员 + 312 遗留记录档案（严格遵守 417/418 同龄 17 岁、417 义体右臂、林砚 CH03 入队与五阶认知门控）
const CREW_DOSSIER: Array[Dictionary] = [
	{
		"id": "417",
		"name": "417（{hero}）",
		"age": "17 岁（序章起）",
		"role": "逆熵核心第七号载体 / 战术核心",
		"portrait": "417",
		"join_chapter": 0,
		"commission_id": "",
		"bio": "夜城第九层出身，右臂装配逆熵核心义体，核心同步率 99.7%。随候鸟号穿梭十四星域，扛起整支队伍的战术破局。",
	},
	{
		"id": "418",
		"name": "418（{guide}）",
		"age": "17 岁（与 417 同龄）",
		"role": "通讯解码与星图导航员 / 《名字簿》记录者",
		"portrait": "418",
		"join_chapter": 0,
		"commission_id": "comm_418_star_atlas",
		"bio": "与 417 同龄起步的航线领航员，随身携带《名字簿》，记录沿途每一位曾被抹除编号的同行者。",
	},
	{
		"id": "chen",
		"name": "老陈（陈守义）",
		"age": "60 岁",
		"role": "管线与船体总工程师",
		"portrait": "chen",
		"join_chapter": 0,
		"commission_id": "comm_chen_capacitor_weld",
		"bio": "精通第三车间防松焊工艺，负责候鸟号动力改装与蓄容电容加固，沿途始终记挂十年前离港的女儿。",
	},
	{
		"id": "toma",
		"name": "托马",
		"age": "35 岁",
		"role": "前治安队机械师 / 外舱守备",
		"portrait": "toma",
		"join_chapter": 0,
		"commission_id": "comm_toma_riot_retrofit",
		"bio": "曾在夜城巡防系统任职，熟悉旧式机甲编号与清场频率，负责为 K-7 改装冲锋护甲与破阵组件。",
	},
	{
		"id": "ines",
		"name": "伊内斯",
		"age": "50 岁",
		"role": "公共食堂主厨 / 后勤补给协调",
		"portrait": "ines",
		"join_chapter": 0,
		"commission_id": "comm_ines_star_rations",
		"bio": "照料过许多未入册孩子的星际厨娘。她衡量宜居度的标尺始终朴素：能种出青菜、烧热一锅水的地方才算家。",
	},
	{
		"id": "miaolan",
		"name": "苗岚",
		"age": "40 岁",
		"role": "神经义体兼容科医生",
		"portrait": "miao",
		"join_chapter": 0,
		"commission_id": "comm_miao_bio_serum",
		"bio": "冷静严谨的义体兼容医师，持续监测 417 右臂核心的异常稳定读数与全员跨星生理耐受。",
	},
	{
		"id": "seven",
		"name": "7",
		"age": "19 岁",
		"role": "下城区黑客 / 加密频谱破译员",
		"portrait": "seven",
		"join_chapter": 0,
		"commission_id": "comm_seven_blueprint_decrypt",
		"bio": "只叫 7、不接受编号称谓。擅长旧网渗透与黑市蓝图破译，保存着被划掉的名字与数据备份。",
	},
	{
		"id": "linyan",
		"name": "林砚（E-04）",
		"age": "生理 27 岁（低温休眠 7 年）",
		"role": "行星地质与辐射勘测员（K-7 第 8 名成员）",
		"portrait": "linyan",
		"join_chapter": 3,
		"commission_id": "comm_linyan_cryo_optic",
		"bio": "于比邻星 b 地下 18 米掩体低温停滞舱获救入队，精通极端地热与辐射频谱分析，专攻低温光学热冲击腔研发。",
	},
	{
		"id": "v312",
		"name": "312 遗留档案台",
		"age": "新历 384 年已故（仅以旧录音与遗留记录存在）",
		"role": "逆熵核心研制者 / 加密航迹记录源",
		"portrait": "",
		"join_chapter": 0,
		"commission_id": "comm_312_beacon_archive",
		"bio": "312 仅以加密终端与遗留录音陪伴航程。由 418 与林砚协作解密其旧航迹扇区。",
	},
]


class CostCurveHistogram:
	extends Control
	var curve: Dictionary = { "0-1": 0, "2-3": 0, "4-6": 0, "7-10": 0, "11-14": 0 }
	const BUCKETS: Array[String] = ["0-1", "2-3", "4-6", "7-10", "11-14"]
	const BUCKET_COLS: Array[Color] = [
		Color("#55C7B8"),
		Color("#68B5E8"),
		Color("#E0B04A"),
		Color("#FF7A3D"),
		Color("#F5C35A"),
	]

	func set_curve(p_curve: Dictionary) -> void:
		curve = p_curve.duplicate(true)
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		if sz.x < 40.0 or sz.y < 30.0:
			return
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.020, 0.068, 0.078, 0.92), true)
		draw_rect(Rect2(Vector2.ZERO, sz), PrologueTheme.COL_GOLD_DIM, false, 1.0)
		var font: Font = UiTheme.get_ui_font()
		var max_v: int = 1
		for b: String in BUCKETS:
			max_v = maxi(max_v, int(curve.get(b, 0)))
		var pad_x: float = 10.0
		var pad_top: float = 18.0
		var pad_bot: float = 20.0
		var usable_w: float = maxf(20.0, sz.x - pad_x * 2.0)
		var usable_h: float = maxf(16.0, sz.y - pad_top - pad_bot)
		var slot_w: float = usable_w / float(BUCKETS.size())
		var bar_w: float = minf(36.0, slot_w * 0.56)
		for i: int in range(BUCKETS.size()):
			var b: String = BUCKETS[i]
			var val: int = int(curve.get(b, 0))
			var ratio: float = float(val) / float(maxi(max_v, 6))
			var bh: float = maxf(3.0 if val > 0 else 1.0, usable_h * clampf(ratio, 0.0, 1.0))
			var cx: float = pad_x + slot_w * (float(i) + 0.5)
			var bx: float = cx - bar_w * 0.5
			var by: float = sz.y - pad_bot - bh
			var col: Color = BUCKET_COLS[i]
			draw_rect(Rect2(bx, by, bar_w, bh), col, true)
			draw_rect(Rect2(bx, by, bar_w, bh), Color(1.0, 1.0, 1.0, 0.35), false, 1.0)
			if font != null:
				var vstr: String = str(val)
				var vw: float = font.get_string_size(vstr, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
				draw_string(font, Vector2(cx - vw * 0.5, by - 3.0), vstr, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, PrologueTheme.COL_TEXT_WARM)
				var bw: float = font.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
				draw_string(font, Vector2(cx - bw * 0.5, sz.y - 5.0), b, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PrologueTheme.COL_MUTED)


var _p_state: PrologueStateManager = null
var _p_data: PrologueData = null
var _gd: GameData = null

var _active_tab: String = "materials"
var _tab_btns: Dictionary = {}
var _tab_pages: Dictionary = {}

# Top resource bar labels
var _lbl_credits: Label = null
var _lbl_dust: Label = null
var _lbl_cores: Label = null
var _lbl_codex_prog: Label = null
var _close_btn: Button = null

# Tab 1: 14-Planet Specialty Vault
var _mat_grid: GridContainer = null
var _selected_mat_id: String = ""
var _mat_det_title: Label = null
var _mat_det_origin: Label = null
var _mat_det_status: Label = null
var _mat_det_lore: Label = null
var _mat_det_vein: Label = null
var _mat_det_usage: VBoxContainer = null
var _mat_locate_btn: Button = null

# Tab 2: 192-Card Master Codex
var _filter_elem: String = "all"
var _filter_cost: String = "all"
var _filter_rarity: String = "all"
var _filter_own: String = "all"
var _elem_filter_btns: Dictionary = {}
var _cost_filter_btns: Dictionary = {}
var _rarity_filter_btns: Dictionary = {}
var _own_filter_btns: Dictionary = {}
var _codex_count_lbl: Label = null
var _codex_grid: GridContainer = null
var _filtered_card_ids: Array[String] = []
var _selected_card_id: String = "pulse"
var _card_det_art: TextureRect = null
var _card_det_title: Label = null
var _card_det_meta: Label = null
var _card_det_desc: Label = null
var _card_det_tags: Label = null
var _card_det_vfx: Label = null
var _card_det_acquire_vb: VBoxContainer = null

# Tab 3: 5x30 Preset Deck Builder
var _edit_slot_idx: int = 0
var _edit_name: String = ""
var _edit_elements: Array[String] = []
var _edit_cards: Array[String] = []
var _preset_slot_btns: Array[Button] = []
var _preset_name_edit: LineEdit = null
var _preset_active_btn: Button = null
var _preset_elem_btns: Dictionary = {}
var _preset_col_list: VBoxContainer = null
var _preset_deck_list: VBoxContainer = null
var _preset_counter_lbl: Label = null
var _preset_valid_lbl: Label = null
var _preset_curve: CostCurveHistogram = null
var _preset_feedback_lbl: Label = null

# Tab 4: Relics & 8-Crew Dossier
var _relics_vb: VBoxContainer = null
var _crew_grid: GridContainer = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	var bg: V2MetaUiChrome.TitaniumAstrolabeBackdrop = V2MetaUiChrome.TitaniumAstrolabeBackdrop.new()
	bg.setup(V2MetaUiChrome.BG_BACKPACK, PrologueTheme.COL_GOLD)
	add_child(bg)

	var frame: PanelContainer = PanelContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 18.0
	frame.offset_right = -18.0
	frame.offset_top = 14.0
	frame.offset_bottom = -14.0
	frame.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.018, 0.060, 0.070, 0.58), PrologueTheme.COL_GOLD, 2, 12, 14, 10))
	add_child(frame)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 8)
	frame.add_child(root_vb)

	# ---- Top Persistent 3-Tier Resource Bar ----
	var top_hb: HBoxContainer = HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 12)
	root_vb.add_child(top_hb)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", 1)
	top_hb.add_child(title_vb)

	var eye: Label = Label.new()
	eye.text = "MIGRATORY ARK // 候鸟号军需库 · 192 卡图鉴与构筑中枢"
	eye.add_theme_font_size_override("font_size", 11)
	eye.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	title_vb.add_child(eye)

	var title_l: Label = Label.new()
	title_l.text = "候鸟号军需库"
	title_l.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title_l.add_theme_font_size_override("font_size", 22)
	title_l.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	title_vb.add_child(title_l)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(sp)

	var res_box: PanelContainer = PanelContainer.new()
	res_box.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.025, 0.092, 0.104, 0.95), PrologueTheme.COL_GOLD_DIM, 1, 8, 12, 6))
	top_hb.add_child(res_box)

	var res_hb: HBoxContainer = HBoxContainer.new()
	res_hb.add_theme_constant_override("separation", 14)
	res_box.add_child(res_hb)

	_lbl_credits = _make_res_pill(res_hb, "credits", "星际信用点 0", PrologueTheme.COL_GOLD_BRIGHT, "Tier 1 航行基础通货（兼容光铸点），用于常规兑换与卡组微调")
	_lbl_dust = _make_res_pill(res_hb, "dust", "逆熵晶尘 0", PrologueTheme.COL_CYAN, "Tier 1 战斗副产物，用于卡牌铸造与星轨科技升级")
	_lbl_cores = _make_res_pill(res_hb, "core", "奇点母核 0", Color("#F5C35A"), "Tier 3 稀缺母核，用于合成 11-14 EP 神话超限终极卡与终阶科技")
	_lbl_codex_prog = _make_res_pill(res_hb, "cards", "已收集 0 / 192", PrologueTheme.COL_TEXT_WARM, "全卡池 192 张卡牌收藏进度")

	_close_btn = Button.new()
	_close_btn.text = "关闭 [B / Esc]"
	_close_btn.custom_minimum_size = Vector2(118.0, 36.0)
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(close_armory)
	top_hb.add_child(_close_btn)

	# ---- 4-Tab Navigation Bar ----
	var tab_hb: HBoxContainer = HBoxContainer.new()
	tab_hb.add_theme_constant_override("separation", 8)
	root_vb.add_child(tab_hb)

	for td: Dictionary in TAB_DEFS:
		var tid: String = str(td["id"])
		var btn: Button = Button.new()
		btn.text = str(td["label"])
		btn.toggle_mode = true
		btn.custom_minimum_size = Vector2(168.0, 36.0)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 14)
		btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color(0.036, 0.118, 0.130, 0.94), PrologueTheme.COL_GOLD_DIM, 8, 12, 6))
		btn.add_theme_stylebox_override("pressed", PrologueTheme.make_button(Color(0.18, 0.15, 0.06, 0.96), PrologueTheme.COL_GOLD_BRIGHT, 8, 12, 6))
		btn.add_theme_stylebox_override("hover", PrologueTheme.make_button(Color(0.060, 0.175, 0.190, 0.96), PrologueTheme.COL_GOLD, 8, 12, 6))
		btn.add_theme_color_override("font_pressed_color", PrologueTheme.COL_GOLD_BRIGHT)
		btn.pressed.connect(func() -> void: set_active_tab(tid))
		tab_hb.add_child(btn)
		_tab_btns[tid] = btn

	# ---- Content Container ----
	var pages_holder: Control = Control.new()
	pages_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pages_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.add_child(pages_holder)

	_tab_pages["materials"] = _build_materials_tab(pages_holder)
	_tab_pages["codex"] = _build_codex_tab(pages_holder)
	_tab_pages["presets"] = _build_presets_tab(pages_holder)
	_tab_pages["crew"] = _build_crew_tab(pages_holder)


func _make_res_pill(parent: HBoxContainer, kind: String, init_txt: String, col: Color, tip: String) -> Label:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 5)
	hb.tooltip_text = tip
	parent.add_child(hb)
	var ic: V2MetaUiChrome.ResourceCrystalIcon = V2MetaUiChrome.ResourceCrystalIcon.new()
	ic.setup(kind, col, 18.0)
	hb.add_child(ic)
	var lbl: Label = Label.new()
	lbl.text = init_txt
	lbl.tooltip_text = tip
	lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", col)
	hb.add_child(lbl)
	return lbl


# ---------------------------------------------------------------------------
# Tab 1: 14-Planet Specialty Vault
# ---------------------------------------------------------------------------

func _build_materials_tab(parent: Control) -> Control:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.add_theme_constant_override("separation", 12)
	parent.add_child(hb)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.7
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hb.add_child(scroll)

	var mat_margin: MarginContainer = MarginContainer.new()
	mat_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mat_margin.add_theme_constant_override("margin_right", 6)
	mat_margin.add_theme_constant_override("margin_bottom", 18)
	scroll.add_child(mat_margin)

	_mat_grid = GridContainer.new()
	_mat_grid.columns = 2
	_mat_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mat_grid.add_theme_constant_override("h_separation", 8)
	_mat_grid.add_theme_constant_override("v_separation", 8)
	mat_margin.add_child(_mat_grid)

	# Right-side material dossier
	var det_panel: PanelContainer = PanelContainer.new()
	det_panel.custom_minimum_size = Vector2(340.0, 0.0)
	det_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	det_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	det_panel.size_flags_stretch_ratio = 1.0
	det_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.025, 0.088, 0.100, 0.85), PrologueTheme.COL_GOLD, 1, 10, 14, 12))
	hb.add_child(det_panel)

	var dvb: VBoxContainer = VBoxContainer.new()
	dvb.add_theme_constant_override("separation", 8)
	det_panel.add_child(dvb)

	_mat_det_title = Label.new()
	_mat_det_title.text = "选择一种星球特产查看详情"
	_mat_det_title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_mat_det_title.add_theme_font_size_override("font_size", 20)
	_mat_det_title.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	dvb.add_child(_mat_det_title)

	_mat_det_origin = Label.new()
	_mat_det_origin.add_theme_font_size_override("font_size", 13)
	_mat_det_origin.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	dvb.add_child(_mat_det_origin)

	_mat_det_status = Label.new()
	_mat_det_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mat_det_status.add_theme_font_size_override("font_size", 12)
	_mat_det_status.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
	dvb.add_child(_mat_det_status)

	var dscroll: ScrollContainer = ScrollContainer.new()
	dscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dvb.add_child(dscroll)

	var inner: VBoxContainer = VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 8)
	dscroll.add_child(inner)

	_mat_det_lore = Label.new()
	_mat_det_lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mat_det_lore.add_theme_font_size_override("font_size", 13)
	_mat_det_lore.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	inner.add_child(_mat_det_lore)

	_mat_det_vein = Label.new()
	_mat_det_vein.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mat_det_vein.add_theme_font_size_override("font_size", 12)
	_mat_det_vein.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	inner.add_child(_mat_det_vein)

	var use_hdr: Label = Label.new()
	use_hdr.text = "关联消耗用途（商人兑换 / 科技矩阵 / 船员委托）"
	use_hdr.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	use_hdr.add_theme_font_size_override("font_size", 13)
	use_hdr.add_theme_color_override("font_color", PrologueTheme.COL_GOLD)
	inner.add_child(use_hdr)

	_mat_det_usage = VBoxContainer.new()
	_mat_det_usage.add_theme_constant_override("separation", 4)
	inner.add_child(_mat_det_usage)

	_mat_locate_btn = Button.new()
	_mat_locate_btn.text = "星图定位产出星球"
	_mat_locate_btn.custom_minimum_size = Vector2(0.0, 38.0)
	PrologueTheme.style_primary_button(_mat_locate_btn)
	_mat_locate_btn.pressed.connect(_on_locate_selected_material_planet)
	dvb.add_child(_mat_locate_btn)
	return hb


# ---------------------------------------------------------------------------
# Tab 2: 192-Card Master Codex & Explicit Acquisition Guide
# ---------------------------------------------------------------------------

func _build_codex_tab(parent: Control) -> Control:
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 6)
	parent.add_child(root)

	# Multi-filter strip row 1: Elements
	var f1: HFlowContainer = HFlowContainer.new()
	f1.add_theme_constant_override("h_separation", 4)
	f1.add_theme_constant_override("v_separation", 4)
	root.add_child(f1)
	for ef: Dictionary in ELEMENT_FILTERS:
		var fid: String = str(ef["id"])
		var b: Button = _make_filter_chip(str(ef["label"]), func() -> void: set_codex_filters(fid, _filter_cost, _filter_rarity, _filter_own))
		f1.add_child(b)
		_elem_filter_btns[fid] = b

	# Multi-filter strip row 2: Cost Tier + Rarity + Ownership + match counter
	var f2: HFlowContainer = HFlowContainer.new()
	f2.add_theme_constant_override("h_separation", 4)
	f2.add_theme_constant_override("v_separation", 4)
	root.add_child(f2)
	for cf: Dictionary in COST_FILTERS:
		var cid: String = str(cf["id"])
		var b: Button = _make_filter_chip(str(cf["label"]), func() -> void: set_codex_filters(_filter_elem, cid, _filter_rarity, _filter_own))
		f2.add_child(b)
		_cost_filter_btns[cid] = b
	for rf: Dictionary in RARITY_FILTERS:
		var rid: String = str(rf["id"])
		var b: Button = _make_filter_chip(str(rf["label"]), func() -> void: set_codex_filters(_filter_elem, _filter_cost, rid, _filter_own))
		f2.add_child(b)
		_rarity_filter_btns[rid] = b
	for of: Dictionary in OWN_FILTERS:
		var oid: String = str(of["id"])
		var b: Button = _make_filter_chip(str(of["label"]), func() -> void: set_codex_filters(_filter_elem, _filter_cost, _filter_rarity, oid))
		f2.add_child(b)
		_own_filter_btns[oid] = b

	_codex_count_lbl = Label.new()
	_codex_count_lbl.text = "匹配：192 / 192"
	_codex_count_lbl.add_theme_font_size_override("font_size", 12)
	_codex_count_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	f2.add_child(_codex_count_lbl)

	# Gallery + Right Magnified Card & Acquisition Dossier
	var body: HBoxContainer = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	root.add_child(body)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.65
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)

	var codex_margin: MarginContainer = MarginContainer.new()
	codex_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	codex_margin.add_theme_constant_override("margin_right", 6)
	codex_margin.add_theme_constant_override("margin_bottom", 18)
	scroll.add_child(codex_margin)

	_codex_grid = GridContainer.new()
	_codex_grid.columns = 4
	_codex_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_codex_grid.add_theme_constant_override("h_separation", 6)
	_codex_grid.add_theme_constant_override("v_separation", 6)
	codex_margin.add_child(_codex_grid)

	var dossier: PanelContainer = PanelContainer.new()
	dossier.custom_minimum_size = Vector2(360.0, 0.0)
	dossier.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dossier.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dossier.size_flags_stretch_ratio = 1.0
	dossier.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.024, 0.086, 0.098, 0.85), PrologueTheme.COL_GOLD, 1, 10, 14, 12))
	body.add_child(dossier)

	var dscroll: ScrollContainer = ScrollContainer.new()
	dscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dossier.add_child(dscroll)

	var dvb: VBoxContainer = VBoxContainer.new()
	dvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dvb.add_theme_constant_override("separation", 8)
	dscroll.add_child(dvb)

	var top_card_hb: HBoxContainer = HBoxContainer.new()
	top_card_hb.add_theme_constant_override("separation", 10)
	dvb.add_child(top_card_hb)

	_card_det_art = TextureRect.new()
	_card_det_art.custom_minimum_size = Vector2(96.0, 120.0)
	_card_det_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_det_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top_card_hb.add_child(_card_det_art)

	var card_head_vb: VBoxContainer = VBoxContainer.new()
	card_head_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_head_vb.add_theme_constant_override("separation", 4)
	top_card_hb.add_child(card_head_vb)

	_card_det_title = Label.new()
	_card_det_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_det_title.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_card_det_title.add_theme_font_size_override("font_size", 19)
	_card_det_title.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	card_head_vb.add_child(_card_det_title)

	_card_det_meta = Label.new()
	_card_det_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_det_meta.add_theme_font_size_override("font_size", 12)
	_card_det_meta.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	card_head_vb.add_child(_card_det_meta)

	_card_det_vfx = Label.new()
	_card_det_vfx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_det_vfx.add_theme_font_size_override("font_size", 11)
	_card_det_vfx.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
	card_head_vb.add_child(_card_det_vfx)

	var desc_box: PanelContainer = PanelContainer.new()
	desc_box.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.036, 0.130, 0.142, 0.94), PrologueTheme.COL_GOLD_DIM, 1, 8, 10, 8))
	dvb.add_child(desc_box)

	_card_det_desc = Label.new()
	_card_det_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_det_desc.add_theme_font_size_override("font_size", 13)
	_card_det_desc.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
	desc_box.add_child(_card_det_desc)

	_card_det_tags = Label.new()
	_card_det_tags.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_det_tags.add_theme_font_size_override("font_size", 12)
	_card_det_tags.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	dvb.add_child(_card_det_tags)

	var acq_hdr: Label = Label.new()
	acq_hdr.text = "明确获取途径指南（Acquisition Guide）"
	acq_hdr.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	acq_hdr.add_theme_font_size_override("font_size", 14)
	acq_hdr.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	dvb.add_child(acq_hdr)

	_card_det_acquire_vb = VBoxContainer.new()
	_card_det_acquire_vb.add_theme_constant_override("separation", 5)
	dvb.add_child(_card_det_acquire_vb)

	return root


func _make_filter_chip(lbl: String, cb: Callable) -> Button:
	var b: Button = Button.new()
	b.text = lbl
	b.toggle_mode = true
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color(0.034, 0.105, 0.116, 0.92), PrologueTheme.COL_GOLD_DIM, 12, 8, 3))
	b.add_theme_stylebox_override("pressed", PrologueTheme.make_button(Color(0.18, 0.15, 0.06, 0.96), PrologueTheme.COL_GOLD_BRIGHT, 12, 8, 3))
	b.add_theme_color_override("font_pressed_color", PrologueTheme.COL_GOLD_BRIGHT)
	b.pressed.connect(cb)
	return b


# ---------------------------------------------------------------------------
# Tab 3: 5x30-Card Preset Deck Builder
# ---------------------------------------------------------------------------

func _build_presets_tab(parent: Control) -> Control:
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 8)
	parent.add_child(root)

	# Row 1: 5 Preset Slot Selector + Name Input + Set Active
	var p_hb: HBoxContainer = HBoxContainer.new()
	p_hb.add_theme_constant_override("separation", 6)
	root.add_child(p_hb)

	_preset_slot_btns = []
	for si: int in range(DeckBuilder.PRESET_SLOTS):
		var sb: Button = Button.new()
		sb.text = "预设 %d" % (si + 1)
		sb.toggle_mode = true
		sb.custom_minimum_size = Vector2(118.0, 34.0)
		sb.add_theme_font_size_override("font_size", 13)
		var slot_local: int = si
		sb.pressed.connect(func() -> void: select_preset_slot(slot_local))
		p_hb.add_child(sb)
		_preset_slot_btns.append(sb)

	_preset_name_edit = LineEdit.new()
	_preset_name_edit.placeholder_text = "预设名称..."
	_preset_name_edit.custom_minimum_size = Vector2(160.0, 34.0)
	_preset_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_name_edit.text_changed.connect(func(nt: String) -> void: _edit_name = nt)
	p_hb.add_child(_preset_name_edit)

	_preset_active_btn = Button.new()
	_preset_active_btn.text = "设为出战预设"
	_preset_active_btn.custom_minimum_size = Vector2(116.0, 34.0)
	_preset_active_btn.pressed.connect(_on_set_active_preset)
	p_hb.add_child(_preset_active_btn)

	# Row 2: 3-Element Loadout Selector + Smart Fill + Save
	var el_hb: HBoxContainer = HBoxContainer.new()
	el_hb.add_theme_constant_override("separation", 6)
	root.add_child(el_hb)

	var el_lbl: Label = Label.new()
	el_lbl.text = "三元素挂载（上限 3）："
	el_lbl.add_theme_font_size_override("font_size", 13)
	el_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD)
	el_hb.add_child(el_lbl)

	for el_id: String in ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]:
		var eb: Button = Button.new()
		eb.text = V2MetaUiChrome.get_element_name(el_id)
		eb.toggle_mode = true
		eb.custom_minimum_size = Vector2(64.0, 30.0)
		eb.add_theme_font_size_override("font_size", 12)
		var el_local: String = el_id
		eb.pressed.connect(func() -> void: toggle_preset_element(el_local))
		el_hb.add_child(eb)
		_preset_elem_btns[el_id] = eb

	var sp2: Control = Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	el_hb.add_child(sp2)

	var smart_btn: Button = Button.new()
	smart_btn.text = "智能配卡补齐"
	smart_btn.custom_minimum_size = Vector2(118.0, 32.0)
	PrologueTheme.style_primary_button(smart_btn)
	smart_btn.pressed.connect(smart_fill_current_preset)
	el_hb.add_child(smart_btn)

	var save_btn: Button = Button.new()
	save_btn.text = "保存预设"
	save_btn.custom_minimum_size = Vector2(96.0, 32.0)
	PrologueTheme.style_primary_button(save_btn)
	save_btn.pressed.connect(func() -> void: save_current_preset())
	el_hb.add_child(save_btn)

	# Row 3: Two-column deck builder (Left Collection / Right 30-Card Deck + Cost Curve)
	var body: HBoxContainer = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	root.add_child(body)

	# Left: Eligible Collection
	var col_panel: PanelContainer = PanelContainer.new()
	col_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_panel.size_flags_stretch_ratio = 1.25
	col_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.022, 0.078, 0.088, 0.94), PrologueTheme.COL_GOLD_DIM, 1, 8, 10, 8))
	body.add_child(col_panel)

	var col_vb: VBoxContainer = VBoxContainer.new()
	col_vb.add_theme_constant_override("separation", 6)
	col_panel.add_child(col_vb)

	var col_hdr: Label = Label.new()
	col_hdr.text = "可编入收藏库（点击「+」加入当前预设）"
	col_hdr.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	col_hdr.add_theme_font_size_override("font_size", 13)
	col_hdr.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	col_vb.add_child(col_hdr)

	var col_scroll: ScrollContainer = ScrollContainer.new()
	col_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col_vb.add_child(col_scroll)

	_preset_col_list = VBoxContainer.new()
	_preset_col_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_col_list.add_theme_constant_override("separation", 4)
	col_scroll.add_child(_preset_col_list)

	# Right: Active 30-card Deck + Cost Curve Histogram
	var deck_panel: PanelContainer = PanelContainer.new()
	deck_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deck_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	deck_panel.size_flags_stretch_ratio = 1.0
	deck_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.024, 0.086, 0.098, 0.96), PrologueTheme.COL_GOLD, 1, 8, 10, 8))
	body.add_child(deck_panel)

	var deck_vb: VBoxContainer = VBoxContainer.new()
	deck_vb.add_theme_constant_override("separation", 6)
	deck_panel.add_child(deck_vb)

	var deck_hdr_hb: HBoxContainer = HBoxContainer.new()
	deck_vb.add_child(deck_hdr_hb)

	_preset_counter_lbl = Label.new()
	_preset_counter_lbl.text = "当前卡组：0 / 30"
	_preset_counter_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_counter_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_preset_counter_lbl.add_theme_font_size_override("font_size", 15)
	_preset_counter_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	deck_hdr_hb.add_child(_preset_counter_lbl)

	_preset_valid_lbl = Label.new()
	_preset_valid_lbl.text = "校验中..."
	_preset_valid_lbl.add_theme_font_size_override("font_size", 12)
	deck_hdr_hb.add_child(_preset_valid_lbl)

	_preset_curve = CostCurveHistogram.new()
	_preset_curve.custom_minimum_size = Vector2(0.0, 84.0)
	deck_vb.add_child(_preset_curve)

	var deck_scroll: ScrollContainer = ScrollContainer.new()
	deck_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	deck_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	deck_vb.add_child(deck_scroll)

	_preset_deck_list = VBoxContainer.new()
	_preset_deck_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_deck_list.add_theme_constant_override("separation", 4)
	deck_scroll.add_child(_preset_deck_list)

	_preset_feedback_lbl = Label.new()
	_preset_feedback_lbl.text = ""
	_preset_feedback_lbl.add_theme_font_size_override("font_size", 12)
	_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	deck_vb.add_child(_preset_feedback_lbl)

	return root


# ---------------------------------------------------------------------------
# Tab 4: Relics & 8-Crew Dossier
# ---------------------------------------------------------------------------

func _build_crew_tab(parent: Control) -> Control:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.add_theme_constant_override("separation", 12)
	parent.add_child(hb)

	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(300.0, 0.0)
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 0.72
	left_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.024, 0.086, 0.098, 0.95), PrologueTheme.COL_GOLD_DIM, 1, 10, 12, 10))
	hb.add_child(left_panel)

	var lscroll: ScrollContainer = ScrollContainer.new()
	lscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_panel.add_child(lscroll)

	_relics_vb = VBoxContainer.new()
	_relics_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_relics_vb.add_theme_constant_override("separation", 8)
	lscroll.add_child(_relics_vb)

	var right_scroll: ScrollContainer = ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_stretch_ratio = 1.65
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hb.add_child(right_scroll)

	_crew_grid = GridContainer.new()
	_crew_grid.columns = 2
	_crew_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crew_grid.add_theme_constant_override("h_separation", 10)
	_crew_grid.add_theme_constant_override("v_separation", 10)
	right_scroll.add_child(_crew_grid)
	return hb


# ---------------------------------------------------------------------------
# Public API & State Sync
# ---------------------------------------------------------------------------

func open_armory(p_state: PrologueStateManager, p_data: PrologueData = null, gd: GameData = null, initial_tab: String = "materials") -> void:
	_p_state = p_state
	_p_data = p_data
	_gd = V2MetaUiChrome.ensure_game_data(gd)
	if _p_state != null and _gd != null:
		_p_state.ensure_v2_presets_initialized(_gd)
		_edit_slot_idx = clampi(_p_state.active_preset_index, 0, DeckBuilder.PRESET_SLOTS - 1)
		_load_preset_into_editor(_edit_slot_idx)
	visible = true
	set_active_tab(initial_tab)
	refresh_all()


func close_armory() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func set_active_tab(tab_id: String) -> void:
	if not _tab_pages.has(tab_id):
		tab_id = "materials"
	_active_tab = tab_id
	for k: String in _tab_btns.keys():
		(_tab_btns[k] as Button).set_pressed_no_signal(k == _active_tab)
	for k2: String in _tab_pages.keys():
		(_tab_pages[k2] as Control).visible = (k2 == _active_tab)
	if _p_state != null:
		match _active_tab:
			"materials":
				_refresh_materials_tab()
			"codex":
				_refresh_codex_tab()
			"presets":
				_refresh_presets_tab()
			"crew":
				_refresh_crew_tab()


func get_active_tab() -> String:
	return _active_tab


func refresh_all() -> void:
	if _p_state == null or _gd == null:
		return
	_refresh_top_bar()
	_refresh_materials_tab()
	_refresh_codex_tab()
	_refresh_presets_tab()
	_refresh_crew_tab()


func _refresh_top_bar() -> void:
	if _p_state == null or _gd == null:
		return
	_lbl_credits.text = "星际信用点 %d" % _p_state.shards
	_lbl_dust.text = "逆熵晶尘 %d" % _p_state.entropy_dust
	_lbl_cores.text = "奇点母核 %d" % _p_state.singularity_cores
	var owned_unique: int = 0
	for cid: String in _gd.card_order:
		if int(_p_state.card_collection.get(cid, 0)) > 0:
			owned_unique += 1
	_lbl_codex_prog.text = "已收集 %d / %d" % [owned_unique, _gd.cards.size()]


# ---- Tab 1 Refresh ----

func get_displayed_material_count() -> int:
	return _mat_grid.get_child_count() if _mat_grid != null else 0


func select_material(mat_id: String) -> void:
	_selected_mat_id = mat_id
	_refresh_material_detail()


func _refresh_materials_tab() -> void:
	if _mat_grid == null or _gd == null or _p_state == null:
		return
	_clear_children(_mat_grid)
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var ch_now: int = V2MetaUiChrome.infer_chapter_num(_p_state)
	var unlocked_elems: Array[String] = _p_state.get_unlocked_elements()
	var alerts_by_planet: Dictionary = _index_alerts()
	if _selected_mat_id == "" and not _gd.planet_material_order.is_empty():
		_selected_mat_id = _gd.planet_material_order[0]

	for mid: String in _gd.planet_material_order:
		var mdef: Dictionary = _gd.get_planet_material(mid)
		var pid: String = str(mdef.get("planet_id", ""))
		var qty: int = EconomyEngine.get_material_qty(wallet, mid)
		var col: Color = Color(str(mdef.get("color", "#55C7B8")))
		var is_sel: bool = (mid == _selected_mat_id)

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(0.0, 84.0)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = ""
		btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(
			Color(0.045, 0.145, 0.160, 0.96) if is_sel else Color(0.026, 0.088, 0.100, 0.94),
			PrologueTheme.COL_GOLD_BRIGHT if is_sel else PrologueTheme.COL_GOLD_DIM, 8, 8, 6
		))
		var mid_local: String = mid
		btn.pressed.connect(func() -> void:
			select_material(mid_local)
			_refresh_materials_tab()
		)
		_mat_grid.add_child(btn)

		var row: HBoxContainer = HBoxContainer.new()
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 10.0
		row.offset_right = -10.0
		row.offset_top = 6.0
		row.offset_bottom = -6.0
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(row)

		var ic: V2MetaUiChrome.ResourceCrystalIcon = V2MetaUiChrome.ResourceCrystalIcon.new()
		ic.setup("mat", col, 32.0)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(ic)

		var info_vb: VBoxContainer = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 2)
		info_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(info_vb)

		var h_hb: HBoxContainer = HBoxContainer.new()
		h_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_vb.add_child(h_hb)

		var nm_l: Label = Label.new()
		nm_l.text = str(mdef.get("name", mid))
		nm_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm_l.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		nm_l.add_theme_font_size_override("font_size", 14)
		nm_l.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
		nm_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h_hb.add_child(nm_l)

		var qty_l: Label = Label.new()
		qty_l.text = "×%d" % qty
		qty_l.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		qty_l.add_theme_font_size_override("font_size", 15)
		qty_l.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT if qty > 0 else PrologueTheme.COL_MUTED)
		qty_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h_hb.add_child(qty_l)

		var orig_l: Label = Label.new()
		orig_l.text = "%s · %s" % [str(V2MetaUiChrome.PLANET_SHORT_CHAPTER.get(pid, "")), V2MetaUiChrome.get_planet_display_name(pid, ch_now)]
		orig_l.add_theme_font_size_override("font_size", 11)
		orig_l.add_theme_color_override("font_color", col)
		orig_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_vb.add_child(orig_l)

		# Live status line: Sector Alert + Sealed Vein
		var badges: Array[String] = []
		if alerts_by_planet.has(pid):
			var atype: String = str((alerts_by_planet[pid] as Dictionary).get("alert_type", ""))
			if atype == "star_tide_surge":
				badges.append("◆ 星象丰产潮×2")
			elif atype == "elite_bounty":
				badges.append("★ 异变悬赏母核")
		var vchk: Dictionary = EconomyEngine.can_harvest_sealed_vein(_gd, pid, unlocked_elems, _p_state.skills, _p_state.sealed_veins_harvested)
		if bool(vchk.get("ok", false)):
			badges.append("◆ 矿脉可破障")
		elif str(vchk.get("reason", "")) == "already_harvested":
			badges.append("✓ 矿脉已采掘")
		else:
			badges.append("◇ 密封矿脉")
		var st_l: Label = Label.new()
		st_l.text = " · ".join(badges)
		st_l.add_theme_font_size_override("font_size", 11)
		st_l.add_theme_color_override("font_color", PrologueTheme.COL_AMBER if alerts_by_planet.has(pid) else PrologueTheme.COL_MUTED)
		st_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_vb.add_child(st_l)

	_refresh_material_detail()


func _refresh_material_detail() -> void:
	if _gd == null or _p_state == null or _selected_mat_id == "":
		return
	var mdef: Dictionary = _gd.get_planet_material(_selected_mat_id)
	if mdef.is_empty():
		return
	var pid: String = str(mdef.get("planet_id", ""))
	var ch_now: int = V2MetaUiChrome.infer_chapter_num(_p_state)
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var qty: int = EconomyEngine.get_material_qty(wallet, _selected_mat_id)

	_mat_det_title.text = "%s（持有 ×%d）" % [str(mdef.get("name", _selected_mat_id)), qty]
	_mat_det_origin.text = "产区：%s · %s" % [str(V2MetaUiChrome.PLANET_SHORT_CHAPTER.get(pid, "")), V2MetaUiChrome.get_planet_display_name(pid, ch_now)]
	_mat_det_lore.text = str(mdef.get("lore", ""))

	var alerts_by_planet: Dictionary = _index_alerts()
	if alerts_by_planet.has(pid):
		var al: Dictionary = alerts_by_planet[pid] as Dictionary
		if str(al.get("alert_type", "")) == "star_tide_surge":
			_mat_det_status.text = "◆ 当前星象丰产潮激活：本星巡逻与采集特产掉落 ×2！"
		else:
			_mat_det_status.text = "★ 当前异变悬赏信标激活：击败精英必掉 3 份特产 + 1 枚逆熵奇点母核！"
	else:
		_mat_det_status.text = "当前星象平稳（常规巡逻掉落 %d-%d 份）" % [int(mdef.get("patrol_drop_min", 2)), int(mdef.get("patrol_drop_max", 3))]

	var vein: Dictionary = mdef.get("sealed_vein", {}) as Dictionary
	if not vein.is_empty():
		var vchk: Dictionary = EconomyEngine.can_harvest_sealed_vein(_gd, pid, _p_state.get_unlocked_elements(), _p_state.skills, _p_state.sealed_veins_harvested)
		var vstate: String = "【可立即破障采掘！】" if bool(vchk.get("ok", false)) else ("【已采掘】" if str(vchk.get("reason", "")) == "already_harvested" else "【暂未满足破障条件】")
		_mat_det_vein.text = "深层密封矿脉：%s %s\n%s（产出 ×%d + 晶尘 %d）" % [
			str(vein.get("name", "")), vstate, str(vein.get("desc", "")),
			int(vein.get("yield_qty", 4)), int(vein.get("bonus_dust", 30)),
		]
	else:
		_mat_det_vein.text = ""

	_clear_children(_mat_det_usage)
	var uses: Array[String] = []
	for item_id: String in _gd.merchant_catalog_order:
		var item: Dictionary = _gd.get_merchant_item(item_id)
		var cm: Dictionary = item.get("cost_materials", {}) as Dictionary
		if cm.has(_selected_mat_id):
			var cdef: Dictionary = _gd.get_card(str(item.get("target_id", "")))
			var tag: String = "神话锻造" if int(roundf(float(item.get("cost_cores", 0)))) > 0 else "商人兑换"
			uses.append("• [%s] %s（需 ×%d）" % [tag, str(cdef.get("name", item.get("target_id", ""))), int(roundf(float(cm[_selected_mat_id])))])
	for comm_id: String in _gd.crew_commission_order:
		var comm: Dictionary = _gd.get_crew_commission(comm_id)
		var cm2: Dictionary = comm.get("cost_materials", {}) as Dictionary
		if cm2.has(_selected_mat_id):
			uses.append("• [船员委托] %s · %s（需 ×%d）" % [str(comm.get("crew_name", "")), str(comm.get("title", "")), int(roundf(float(cm2[_selected_mat_id])))])
	for nd: Dictionary in PrologueSkillTreeModal.MATRIX_NODES:
		var cm3: Dictionary = nd.get("cost_materials", {}) as Dictionary
		if cm3.has(_selected_mat_id):
			uses.append("• [星轨科技] %s（需 ×%d）" % [str(nd.get("name", "")), int(cm3[_selected_mat_id])])
	if uses.is_empty():
		uses.append("• 终章珍稀藏品与高阶逆熵构筑储备。")
	for u: String in uses:
		var ul: Label = Label.new()
		ul.text = u
		ul.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ul.add_theme_font_size_override("font_size", 12)
		ul.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
		_mat_det_usage.add_child(ul)


func _on_locate_selected_material_planet() -> void:
	if _gd == null or _selected_mat_id == "":
		return
	var pid: String = str(_gd.get_planet_material(_selected_mat_id).get("planet_id", ""))
	if pid != "":
		planet_locate_requested.emit(pid)


func _index_alerts() -> Dictionary:
	var out: Dictionary = {}
	if _p_state == null:
		return out
	for al_raw: Variant in _p_state.sector_alerts:
		if typeof(al_raw) == TYPE_DICTIONARY:
			var al: Dictionary = al_raw as Dictionary
			if not bool(al.get("completed", false)):
				out[str(al.get("planet_id", ""))] = al
	return out


# ---- Tab 2 Refresh (192-Card Codex) ----

func set_codex_filters(elem: String, cost: String, rarity: String, own: String) -> void:
	_filter_elem = elem
	_filter_cost = cost
	_filter_rarity = rarity
	_filter_own = own
	_refresh_codex_tab()


func get_filtered_codex_card_ids() -> Array[String]:
	return _filtered_card_ids.duplicate()


func select_codex_card(card_id: String) -> void:
	if _gd == null or not _gd.cards.has(card_id):
		return
	_selected_card_id = card_id
	_refresh_card_dossier()


func get_card_acquisition_summary(card_id: String) -> Array[String]:
	var ch_now: int = V2MetaUiChrome.infer_chapter_num(_p_state)
	return V2MetaUiChrome.build_card_acquisition_lines(_gd, card_id, ch_now)


func _card_matches_codex_filters(cdef: Dictionary, cid: String) -> bool:
	var sc: String = str(cdef.get("scope", "universal"))
	var el: String = str(cdef.get("element", ""))
	if _filter_elem != "all":
		if _filter_elem == "universal" or _filter_elem == "form":
			if sc != _filter_elem:
				return false
		else:
			if sc != "element" or el != _filter_elem:
				return false
	var cost: int = int(roundf(float(cdef.get("cost", 0))))
	match _filter_cost:
		"0-1":
			if cost > 1:
				return false
		"2-3":
			if cost < 2 or cost > 3:
				return false
		"4-6":
			if cost < 4 or cost > 6:
				return false
		"7-10":
			if cost < 7 or cost > 10:
				return false
		"11-14":
			if cost < 11:
				return false
	if _filter_rarity != "all" and str(cdef.get("rarity", "common")) != _filter_rarity:
		return false
	var owned: int = int(_p_state.card_collection.get(cid, 0)) if _p_state != null else 0
	if _filter_own == "owned" and owned <= 0:
		return false
	if _filter_own == "unowned" and owned > 0:
		return false
	return true


func _refresh_codex_tab() -> void:
	if _codex_grid == null or _gd == null or _p_state == null:
		return
	for k: String in _elem_filter_btns.keys():
		(_elem_filter_btns[k] as Button).set_pressed_no_signal(k == _filter_elem)
	for k2: String in _cost_filter_btns.keys():
		(_cost_filter_btns[k2] as Button).set_pressed_no_signal(k2 == _filter_cost)
	for k3: String in _rarity_filter_btns.keys():
		(_rarity_filter_btns[k3] as Button).set_pressed_no_signal(k3 == _filter_rarity)
	for k4: String in _own_filter_btns.keys():
		(_own_filter_btns[k4] as Button).set_pressed_no_signal(k4 == _filter_own)

	_filtered_card_ids.clear()
	for cid: String in _gd.card_order:
		var cdef: Dictionary = _gd.get_card(cid)
		if _card_matches_codex_filters(cdef, cid):
			_filtered_card_ids.append(cid)

	_codex_count_lbl.text = "匹配：%d / %d" % [_filtered_card_ids.size(), _gd.cards.size()]
	_clear_children(_codex_grid)

	for cid: String in _filtered_card_ids:
		var cdef: Dictionary = _gd.get_card(cid)
		var owned: int = int(_p_state.card_collection.get(cid, 0))
		var cost: int = int(roundf(float(cdef.get("cost", 0))))
		var rar: String = str(cdef.get("rarity", "common"))
		var rcol: Color = V2MetaUiChrome.get_rarity_color(rar)
		var is_sel: bool = (cid == _selected_card_id)

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(0.0, 92.0)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = ""
		btn.add_theme_stylebox_override("normal", PrologueTheme.make_button(
			Color(0.045, 0.145, 0.160, 0.96) if is_sel else (Color(0.026, 0.092, 0.104, 0.94) if owned > 0 else Color(0.018, 0.052, 0.060, 0.85)),
			PrologueTheme.COL_GOLD_BRIGHT if is_sel else (rcol if owned > 0 else Color("#2C4044")), 8, 6, 4
		))
		var cid_local: String = cid
		btn.pressed.connect(func() -> void:
			select_codex_card(cid_local)
		)
		_codex_grid.add_child(btn)

		var hb: HBoxContainer = HBoxContainer.new()
		hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hb.offset_left = 6.0
		hb.offset_right = -6.0
		hb.offset_top = 4.0
		hb.offset_bottom = -4.0
		hb.add_theme_constant_override("separation", 6)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(hb)

		var tr: TextureRect = TextureRect.new()
		tr.custom_minimum_size = Vector2(52.0, 68.0)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture = ArtRegistry.get_card_texture(cid)
		tr.modulate = Color(1.0, 1.0, 1.0, 1.0 if owned > 0 else 0.45)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tr)

		var tvb: VBoxContainer = VBoxContainer.new()
		tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tvb.alignment = BoxContainer.ALIGNMENT_CENTER
		tvb.add_theme_constant_override("separation", 2)
		tvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tvb)

		var nm: Label = Label.new()
		nm.text = str(cdef.get("name", cid))
		nm.clip_text = true
		nm.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		nm.add_theme_font_size_override("font_size", 12)
		nm.add_theme_color_override("font_color", rcol if owned > 0 else PrologueTheme.COL_MUTED)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tvb.add_child(nm)

		var sub: Label = Label.new()
		sub.text = "%d EP · %s" % [cost, V2MetaUiChrome.get_rarity_name(rar)]
		sub.clip_text = true
		sub.add_theme_font_size_override("font_size", 11)
		sub.add_theme_color_override("font_color", PrologueTheme.COL_CYAN if cost < 11 else Color("#F5C35A"))
		sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tvb.add_child(sub)

		var own_l: Label = Label.new()
		own_l.text = "持有 ×%d" % owned if owned > 0 else "未收集（点看途径）"
		own_l.clip_text = true
		own_l.add_theme_font_size_override("font_size", 10)
		own_l.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if owned > 0 else PrologueTheme.COL_AMBER)
		own_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tvb.add_child(own_l)

	if not _filtered_card_ids.is_empty() and not _filtered_card_ids.has(_selected_card_id):
		_selected_card_id = _filtered_card_ids[0]
	_refresh_card_dossier()


func _refresh_card_dossier() -> void:
	if _gd == null or _p_state == null or _selected_card_id == "":
		return
	var cdef: Dictionary = _gd.get_card(_selected_card_id)
	if cdef.is_empty():
		return
	var owned: int = int(_p_state.card_collection.get(_selected_card_id, 0))
	var lim: int = DeckBuilder.copy_limit_for_card(cdef)
	var cost: int = int(roundf(float(cdef.get("cost", 0))))
	var sc: String = str(cdef.get("scope", "universal"))
	var el: String = str(cdef.get("element", ""))
	var el_label: String = V2MetaUiChrome.get_element_name(el if sc == "element" else sc)
	var rar: String = str(cdef.get("rarity", "common"))

	_card_det_art.texture = ArtRegistry.get_card_texture(_selected_card_id)
	_card_det_title.text = "%s（%d EP）" % [str(cdef.get("name", _selected_card_id)), cost]
	_card_det_meta.text = "归属：%s · 稀有度：%s · 持有：%d（构筑上限 %d 张）" % [el_label, V2MetaUiChrome.get_rarity_name(rar), owned, lim]
	var vp: Dictionary = cdef.get("vfx_profile", {}) as Dictionary
	var style_cn: String = V2MetaUiChrome.format_vfx_style_cn(str(vp.get("style", "")))
	var impact_cn: String = V2MetaUiChrome.format_impact_pattern_cn(str(vp.get("impact_pattern", "")))
	_card_det_vfx.text = "演出特效：%s · %s" % [style_cn, impact_cn]
	_card_det_desc.text = str(cdef.get("desc", ""))
	var tags_arr: Array[String] = []
	for t_raw: Variant in (cdef.get("tags", []) as Array):
		var t_cn: String = V2MetaUiChrome.format_synergy_tag_cn(str(t_raw))
		if not tags_arr.has(t_cn):
			tags_arr.append(t_cn)
	_card_det_tags.text = "协同流派：" + (" · ".join(tags_arr) if not tags_arr.is_empty() else "通用战术")

	_clear_children(_card_det_acquire_vb)
	var lines: Array[String] = get_card_acquisition_summary(_selected_card_id)
	for idx: int in range(lines.size()):
		var box: PanelContainer = PanelContainer.new()
		box.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.032, 0.118, 0.130, 0.94), PrologueTheme.COL_CYAN, 1, 6, 10, 6))
		var lbl: Label = Label.new()
		lbl.text = "途径 %d：%s" % [idx + 1, lines[idx]]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
		box.add_child(lbl)
		_card_det_acquire_vb.add_child(box)


# ---- Tab 3 Refresh (5x30 Preset Deck Builder) ----

func select_preset_slot(slot_idx: int) -> void:
	if _p_state == null or _gd == null:
		return
	_p_state.ensure_v2_presets_initialized(_gd)
	_edit_slot_idx = clampi(slot_idx, 0, DeckBuilder.PRESET_SLOTS - 1)
	_load_preset_into_editor(_edit_slot_idx)
	_preset_feedback_lbl.text = ""
	_refresh_presets_tab()


func _load_preset_into_editor(slot_idx: int) -> void:
	if _p_state == null or slot_idx < 0 or slot_idx >= _p_state.deck_presets.size():
		return
	var p: Dictionary = _p_state.deck_presets[slot_idx]
	_edit_name = str(p.get("name", "预设 %d" % (slot_idx + 1)))
	_edit_elements = []
	for ev: Variant in (p.get("elements", []) as Array):
		_edit_elements.append(str(ev))
	_edit_cards = []
	for cv: Variant in (p.get("cards", []) as Array):
		_edit_cards.append(str(cv))


func toggle_preset_element(el_id: String) -> bool:
	if _p_state == null or _gd == null:
		return false
	var unlocked: Array[String] = _p_state.get_unlocked_elements()
	if not unlocked.has(el_id):
		_preset_feedback_lbl.text = "元素「%s」尚未在航程中觉醒。" % V2MetaUiChrome.get_element_name(el_id)
		_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
		_refresh_presets_tab()
		return false
	if _edit_elements.has(el_id):
		if _edit_elements.size() <= 1:
			_preset_feedback_lbl.text = "每套预设至少保留 1 种主元素。"
			_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
			_refresh_presets_tab()
			return false
		_edit_elements.erase(el_id)
		# Strip cards belonging to the removed element
		var kept: Array[String] = []
		for cid: String in _edit_cards:
			var cdef: Dictionary = _gd.get_card(cid)
			if str(cdef.get("scope", "")) == "element" and str(cdef.get("element", "")) == el_id:
				continue
			kept.append(cid)
		_edit_cards = kept
	else:
		if _edit_elements.size() >= DeckBuilder.MAX_EQUIPPED_ELEMENTS:
			_preset_feedback_lbl.text = "最多只能同时挂载 3 种元素，请先卸下其中一种。"
			_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
			_refresh_presets_tab()
			return false
		_edit_elements.append(el_id)
	_refresh_presets_tab()
	return true


func add_card_to_preset(card_id: String) -> bool:
	if _p_state == null or _gd == null or not _gd.cards.has(card_id):
		return false
	if _edit_cards.size() >= DeckBuilder.DECK_SIZE:
		_preset_feedback_lbl.text = "卡组已满 30 张，请先移出其他卡牌。"
		_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
		return false
	var cdef: Dictionary = _gd.get_card(card_id)
	if bool(cdef.get("uncollectible", false)):
		return false
	if str(cdef.get("scope", "")) == "element" and not _edit_elements.has(str(cdef.get("element", ""))):
		return false
	var owned: int = int(_p_state.card_collection.get(card_id, 0))
	var lim: int = DeckBuilder.copy_limit_for_card(cdef)
	var cur: int = _count_in_edit_deck(card_id)
	if cur >= mini(owned, lim):
		_preset_feedback_lbl.text = "已达该卡持有数或同名上限（%d 张）。" % mini(owned, lim)
		_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
		return false
	_edit_cards.append(card_id)
	_refresh_presets_tab()
	return true


func remove_card_from_preset(card_id: String) -> bool:
	var idx: int = _edit_cards.find(card_id)
	if idx == -1:
		return false
	_edit_cards.remove_at(idx)
	_refresh_presets_tab()
	return true


func smart_fill_current_preset() -> void:
	if _p_state == null or _gd == null:
		return
	var rec: Dictionary = DeckBuilder.build_recommended_loadout(_gd, "z1_riot_pair", _edit_elements, _p_state.card_collection, {})
	if bool(rec.get("ok", false)):
		var new_cards: Array[String] = []
		for cv: Variant in (rec.get("cards", []) as Array):
			new_cards.append(str(cv))
		_edit_cards = new_cards
		_preset_feedback_lbl.text = "已按当前挂载元素智能补齐 30 张合法战术卡组！"
		_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
		_refresh_presets_tab()


func save_current_preset() -> Dictionary:
	if _p_state == null or _gd == null:
		return { "ok": false, "reason": "no_state" }
	var res: Dictionary = _p_state.set_deck_preset(_edit_slot_idx, _edit_name, _edit_elements, _edit_cards, _gd)
	if bool(res.get("ok", false)):
		_p_state.save_game()
		_preset_feedback_lbl.text = "预设「%s」已保存（30/30 张，校验通过）！" % _edit_name
		_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		preset_saved.emit(_edit_slot_idx)
	else:
		_preset_feedback_lbl.text = "保存失败：%s" % ", ".join(res.get("errors", [str(res.get("reason", ""))]) as Array)
		_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)
	_refresh_presets_tab()
	return res


func _on_set_active_preset() -> void:
	if _p_state == null:
		return
	_p_state.active_preset_index = _edit_slot_idx
	_p_state.save_game()
	_preset_feedback_lbl.text = "已将预设 %d 设为默认出战卡组！" % (_edit_slot_idx + 1)
	_preset_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	_refresh_presets_tab()


func _count_in_edit_deck(cid: String) -> int:
	var n: int = 0
	for c: String in _edit_cards:
		if c == cid:
			n += 1
	return n


func _refresh_presets_tab() -> void:
	if _p_state == null or _gd == null or _preset_col_list == null:
		return
	_p_state.ensure_v2_presets_initialized(_gd)
	for i: int in range(_preset_slot_btns.size()):
		var p: Dictionary = _p_state.deck_presets[i]
		var star: String = "★ " if i == _p_state.active_preset_index else ""
		_preset_slot_btns[i].text = "%s%s" % [star, str(p.get("name", "预设 %d" % (i + 1)))]
		_preset_slot_btns[i].set_pressed_no_signal(i == _edit_slot_idx)
	if _preset_name_edit.text != _edit_name:
		_preset_name_edit.text = _edit_name
	_preset_active_btn.disabled = (_edit_slot_idx == _p_state.active_preset_index)
	_preset_active_btn.text = "当前出战中" if (_edit_slot_idx == _p_state.active_preset_index) else "设为出战预设"

	var unlocked: Array[String] = _p_state.get_unlocked_elements()
	for el_id: String in _preset_elem_btns.keys():
		var eb: Button = _preset_elem_btns[el_id] as Button
		var is_un: bool = unlocked.has(el_id)
		var is_eq: bool = _edit_elements.has(el_id)
		eb.disabled = not is_un
		eb.set_pressed_no_signal(is_eq)
		eb.text = V2MetaUiChrome.get_element_name(el_id) if is_un else ("[锁]" + V2MetaUiChrome.get_element_name(el_id))

	# Validation & curve
	var vres: Dictionary = DeckBuilder.validate_deck(_gd, _edit_cards, _edit_elements, _p_state.card_collection, false)
	var ok: bool = bool(vres.get("ok", false))
	_preset_counter_lbl.text = "当前卡组：%d / %d" % [_edit_cards.size(), DeckBuilder.DECK_SIZE]
	_preset_counter_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if _edit_cards.size() == DeckBuilder.DECK_SIZE else PrologueTheme.COL_AMBER)
	_preset_valid_lbl.text = "✓ 构筑合法" if ok else "⚠ 需满 30 张且符合元素/拷贝限制"
	_preset_valid_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if ok else PrologueTheme.COL_AMBER)
	_preset_curve.set_curve(DeckBuilder.compute_cost_curve(_gd, _edit_cards))

	# Eligible Collection list
	_clear_children(_preset_col_list)
	for cid: String in _gd.card_order:
		var owned: int = int(_p_state.card_collection.get(cid, 0))
		if owned <= 0:
			continue
		var cdef: Dictionary = _gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			continue
		var sc: String = str(cdef.get("scope", "universal"))
		var el: String = str(cdef.get("element", ""))
		if sc == "element" and not _edit_elements.has(el):
			continue
		var lim: int = DeckBuilder.copy_limit_for_card(cdef)
		var used: int = _count_in_edit_deck(cid)
		var max_add: int = mini(owned, lim)

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		_preset_col_list.add_child(row)

		var info: Label = Label.new()
		info.text = "[%d EP] %s (%s)  %d/%d" % [
			int(roundf(float(cdef.get("cost", 0)))),
			str(cdef.get("name", cid)),
			V2MetaUiChrome.get_element_name(el if sc == "element" else sc),
			used, max_add,
		]
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.clip_text = true
		info.add_theme_font_size_override("font_size", 12)
		info.add_theme_color_override("font_color", PrologueTheme.COL_TEXT if used < max_add else PrologueTheme.COL_MUTED)
		row.add_child(info)

		var add_b: Button = Button.new()
		add_b.text = "+ 加入"
		add_b.custom_minimum_size = Vector2(64.0, 26.0)
		add_b.disabled = (used >= max_add or _edit_cards.size() >= DeckBuilder.DECK_SIZE)
		add_b.add_theme_font_size_override("font_size", 11)
		var cid_local: String = cid
		add_b.pressed.connect(func() -> void: add_card_to_preset(cid_local))
		row.add_child(add_b)

	# Current Deck grouped list
	_clear_children(_preset_deck_list)
	var grouped: Dictionary = {}
	var order: Array[String] = []
	for cid: String in _edit_cards:
		if not grouped.has(cid):
			grouped[cid] = 0
			order.append(cid)
		grouped[cid] = int(grouped[cid]) + 1
	order.sort_custom(func(a: String, b: String) -> bool:
		var ca: int = int(roundf(float(_gd.get_card(a).get("cost", 0))))
		var cb: int = int(roundf(float(_gd.get_card(b).get("cost", 0))))
		if ca != cb:
			return ca < cb
		return a < b
	)
	for cid: String in order:
		var cdef: Dictionary = _gd.get_card(cid)
		var cnt: int = int(grouped[cid])
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		_preset_deck_list.add_child(row)

		var lbl: Label = Label.new()
		lbl.text = "[%d EP] %s  ×%d" % [int(roundf(float(cdef.get("cost", 0)))), str(cdef.get("name", cid)), cnt]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.clip_text = true
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
		row.add_child(lbl)

		var rem_b: Button = Button.new()
		rem_b.text = "- 移出"
		rem_b.custom_minimum_size = Vector2(60.0, 26.0)
		rem_b.add_theme_font_size_override("font_size", 11)
		var cid_local2: String = cid
		rem_b.pressed.connect(func() -> void: remove_card_from_preset(cid_local2))
		row.add_child(rem_b)


# ---- Tab 4 Refresh (Relics & 8-Crew Dossier) ----

func _refresh_crew_tab() -> void:
	if _relics_vb == null or _crew_grid == null or _p_state == null or _gd == null:
		return
	_clear_children(_relics_vb)
	var h1: Label = Label.new()
	h1.text = "已装配核心与航行信物"
	h1.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	h1.add_theme_font_size_override("font_size", 15)
	h1.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	_relics_vb.add_child(h1)

	var core_def: Dictionary = _gd.get_starter_core(_p_state.core_id)
	_add_relic_card("逆熵核心 · %s" % str(core_def.get("name", _p_state.core_id)), str(core_def.get("desc", "417 义体右臂搭载的逆熵核心。")))
	for mid: String in _p_state.modules:
		var mdef: Dictionary = _gd.get_module(mid)
		_add_relic_card("永久模块 · %s" % str(mdef.get("name", mid)), str(mdef.get("desc", "")))
	if _p_state.modules.is_empty():
		_add_relic_card("暂无扩展永久模块", "在各星遗迹探索、前哨工作台与船员委托中解锁永久强化模块。")

	_clear_children(_crew_grid)
	var ch_now: int = V2MetaUiChrome.infer_chapter_num(_p_state)
	for cd: Dictionary in CREW_DOSSIER:
		var join_ch: int = int(cd.get("join_chapter", 0))
		var joined: bool = ch_now >= join_ch
		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", PrologueTheme.make_panel(
			Color(0.028, 0.100, 0.112, 0.96) if joined else Color(0.018, 0.055, 0.064, 0.86),
			PrologueTheme.COL_GOLD_DIM if joined else Color("#2A3D40"), 1, 8, 10, 8
		))
		_crew_grid.add_child(card)

		var chb: HBoxContainer = HBoxContainer.new()
		chb.add_theme_constant_override("separation", 10)
		card.add_child(chb)

		var pt: TextureRect = TextureRect.new()
		pt.custom_minimum_size = Vector2(62.0, 62.0)
		pt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var pkey: String = str(cd.get("portrait", ""))
		if joined and pkey != "":
			pt.texture = PrologueTheme.load_portrait(pkey)
		chb.add_child(pt)

		var cvb: VBoxContainer = VBoxContainer.new()
		cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvb.add_theme_constant_override("separation", 2)
		chb.add_child(cvb)

		var cname: String = _p_state.format_text(str(cd.get("name", ""))) if joined else "【未遇合船员档案】"
		var nl: Label = Label.new()
		nl.text = cname
		nl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		nl.add_theme_font_size_override("font_size", 15)
		nl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT if joined else PrologueTheme.COL_MUTED)
		cvb.add_child(nl)

		var rl: Label = Label.new()
		rl.text = ("%s · %s" % [str(cd.get("age", "")), str(cd.get("role", ""))]) if joined else ("将在 CH%02d 航程后入队解锁" % join_ch)
		rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rl.add_theme_font_size_override("font_size", 11)
		rl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN if joined else PrologueTheme.COL_MUTED)
		cvb.add_child(rl)

		var bl: Label = Label.new()
		bl.text = str(cd.get("bio", "")) if joined else "保持航行以收录该成员的完整舰内档案。"
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.add_theme_font_size_override("font_size", 12)
		bl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
		cvb.add_child(bl)

		var comm_id: String = str(cd.get("commission_id", ""))
		if joined and comm_id != "":
			var done: bool = _p_state.commissions_done.has(comm_id)
			var bond_l: Label = Label.new()
			bond_l.text = "★ 专属军需委托：已完成" if done else "◇ 专属军需委托：可在船员委托台承接"
			bond_l.add_theme_font_size_override("font_size", 11)
			bond_l.add_theme_color_override("font_color", PrologueTheme.COL_GREEN if done else PrologueTheme.COL_AMBER)
			cvb.add_child(bond_l)


func _add_relic_card(title: String, desc: String) -> void:
	var pc: PanelContainer = PanelContainer.new()
	pc.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.032, 0.118, 0.130, 0.94), PrologueTheme.COL_CYAN, 1, 6, 10, 6))
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	pc.add_child(vb)
	var t: Label = Label.new()
	t.text = title
	t.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	t.add_theme_font_size_override("font_size", 13)
	t.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	vb.add_child(t)
	var d: Label = Label.new()
	d.text = desc
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.add_theme_font_size_override("font_size", 12)
	d.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	vb.add_child(d)
	_relics_vb.add_child(pc)


func _clear_children(node: Node) -> void:
	if node == null:
		return
	for ch: Node in node.get_children():
		node.remove_child(ch)
		ch.queue_free()


func _unhandled_input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventKey:
		var ke: InputEventKey = ev as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode == KEY_ESCAPE or ke.keycode == KEY_B):
			get_viewport().set_input_as_handled()
			close_armory()
