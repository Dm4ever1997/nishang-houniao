class_name PreBattleLoadoutUI
extends Control
## Flagship Pre-Battle Tactical Briefing & 3-Element / 5x30-Card Loadout War-Room.
## Responsive from 1280x720 up to 1920x1080 with zero plain ColorRect placeholders.

signal loadout_confirmed(equipped_elements: Array, deck_cards: Array, active_preset_idx: int)
signal cancelled

const ROMAN_SLOTS: Array[String] = ["I", "II", "III", "IV", "V"]
const CURVE_BUCKETS: Array[String] = ["0-1", "2-3", "4-6", "7-10", "11-14"]
const CURVE_LABELS: Array[String] = ["0-1", "2-3", "4-6", "7-10", "11-14超限"]
const Z_PREBATTLE: int = 96

var auto_confirm_headless: bool = false
var skip_prebattle: bool = false

var _gd: GameData = null
var _reg: OntologyRegistry = null
var _prologue_state: Node = null
var _encounter_id: String = ""
var _battle_opts: Dictionary = {}
var _briefing: Dictionary = {}

var _unlocked_elements: Array[String] = []
var _collection: Dictionary = {}
var _presets: Array[Dictionary] = []
var _active_preset_idx: int = 0
var _equipped_elements: Array[String] = []
var _deck_cards: Array[String] = []
var _drawer_expanded: bool = false

var _bg_tex: Texture2D = null
var _anim_t: float = 0.0

# Header widgets
var _title_lbl: Label = null
var _tier_badge: Label = null
var _weather_lbl: Label = null
var _weather_desc_lbl: Label = null
var _back_btn: Button = null

# Left column: Opponent Dossier
var _enemy_list_vb: VBoxContainer = null
var _hints_lbl: Label = null

# Center-top: 3-Element Loadout Rack
var _elem_grid: GridContainer = null
var _elem_cards: Dictionary[String, Button] = {}
var _counter_match_lbl: Label = null
var _resonance_lbl: Label = null
var _elem_slot_lbl: Label = null

# Center-bottom & Right: 5x30 Presets, Curve & Deck Customizer
var _preset_tabs: Array[Button] = []
var _preset_name_edit: LineEdit = null
var _smart_build_btn: Button = null
var _save_preset_btn: Button = null
var _toggle_drawer_btn: Button = null
var _curve_chart: Control = null
var _deck_count_lbl: Label = null
var _validation_lbl: Label = null
var _deck_list_vb: VBoxContainer = null
var _collection_drawer_panel: PanelContainer = null
var _collection_list_vb: VBoxContainer = null
var _status_toast_lbl: Label = null
var _engage_btn: Button = null


func _init() -> void:
	name = "PreBattleLoadoutUI"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = Z_PREBATTLE
	visible = false
	_build_ui()


func _build_ui() -> void:
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 10)
	margin.add_child(root_vb)

	# --- TOP HEADER BAR ---
	var hdr_panel: PanelContainer = PanelContainer.new()
	hdr_panel.name = "PreBattleHeader"
	hdr_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_GOLD_CORE, 0.85, 8, 22, 14))
	CommercialUiTheme.attach_beveled_chrome(hdr_panel, CommercialUiTheme.COL_GOLD_CORE, 9.0, true)
	root_vb.add_child(hdr_panel)

	var hdr_hb: HBoxContainer = HBoxContainer.new()
	hdr_hb.add_theme_constant_override("separation", 14)
	hdr_panel.add_child(hdr_hb)

	var title_vb: VBoxContainer = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.add_theme_constant_override("separation", 2)
	hdr_hb.add_child(title_vb)

	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	title_vb.add_child(title_row)

	var k_lbl: Label = _make_lbl("战前战术整备 · TACTICAL BRIEFING", 11, CommercialUiTheme.COL_CYAN_BRIGHT, true)
	title_row.add_child(k_lbl)

	_tier_badge = _make_lbl("常规遭遇", 10, CommercialUiTheme.COL_GOLD_BRIGHT, true)
	title_row.add_child(_tier_badge)

	_title_lbl = _make_lbl("未知战区", 20, CommercialUiTheme.COL_GOLD_BRIGHT, true)
	title_vb.add_child(_title_lbl)

	# Weather / Star-Sign forecast pill (wide + smart 2-line wrap so ZERO characters truncate)
	var w_panel: PanelContainer = PanelContainer.new()
	w_panel.name = "WeatherForecastPanel"
	w_panel.custom_minimum_size = Vector2(410.0, 0.0)
	w_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_CYAN_HOLO, CommercialUiTheme.COL_TITANIUM, 0.86, 6, 14, 7))
	hdr_hb.add_child(w_panel)

	var w_vb: VBoxContainer = VBoxContainer.new()
	w_vb.add_theme_constant_override("separation", 2)
	w_panel.add_child(w_vb)

	_weather_lbl = _make_lbl("星象预报 · 静谧", 12, CommercialUiTheme.COL_CYAN_BRIGHT, true)
	w_vb.add_child(_weather_lbl)

	_weather_desc_lbl = _make_lbl("常规星象环境", 10, CommercialUiTheme.COL_TEXT_SECONDARY, false)
	_weather_desc_lbl.custom_minimum_size = Vector2(382.0, 0.0)
	_weather_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weather_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_weather_desc_lbl.clip_text = false
	w_vb.add_child(_weather_desc_lbl)

	_back_btn = Button.new()
	_back_btn.name = "BackButton"
	_back_btn.text = "返回 [Esc]"
	_back_btn.custom_minimum_size = Vector2(104.0, 36.0)
	CommercialUiTheme.style_tab_button(_back_btn, false, CommercialUiTheme.COL_GOLD_DIM)
	_back_btn.pressed.connect(close_cancelled)
	hdr_hb.add_child(_back_btn)

	# --- MAIN 3-COLUMN WAR-ROOM BODY ---
	var body_hb: HBoxContainer = HBoxContainer.new()
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_theme_constant_override("separation", 12)
	root_vb.add_child(body_hb)

	# 1. LEFT COLUMN: Opponent Tactical Dossier
	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.name = "OpponentDossierPanel"
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.05
	left_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_CRIMSON.lerp(CommercialUiTheme.COL_GOLD_CORE, 0.35), 0.85, 8, 22, 14))
	CommercialUiTheme.attach_beveled_chrome(left_panel, CommercialUiTheme.COL_GOLD_CORE, 9.0, true)
	body_hb.add_child(left_panel)

	var left_vb: VBoxContainer = VBoxContainer.new()
	left_vb.add_theme_constant_override("separation", 8)
	left_panel.add_child(left_vb)

	left_vb.add_child(_make_lbl("敌情战术简报 · OPPONENT DOSSIER", 13, CommercialUiTheme.COL_GOLD_BRIGHT, true))

	var enemy_sc: ScrollContainer = ScrollContainer.new()
	enemy_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vb.add_child(enemy_sc)

	_enemy_list_vb = VBoxContainer.new()
	_enemy_list_vb.name = "EnemyRosterList"
	_enemy_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_enemy_list_vb.add_theme_constant_override("separation", 8)
	enemy_sc.add_child(_enemy_list_vb)

	var hint_box: PanelContainer = PanelContainer.new()
	hint_box.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_CYAN_DIM, CommercialUiTheme.COL_OBSIDIAN, 0.92, 6, 10, 6))
	left_vb.add_child(hint_box)

	_hints_lbl = _make_lbl("战术提示：针对敌方弱点配置 3 元素与 30 张构筑卡组。", 11, CommercialUiTheme.COL_TEXT_SECONDARY, false)
	_hints_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_box.add_child(_hints_lbl)

	# 2. CENTER COLUMN: 3-Element Rack (Top) + Preset/Curve/Controls (Bottom)
	var center_vb: VBoxContainer = VBoxContainer.new()
	center_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_vb.size_flags_stretch_ratio = 1.45
	center_vb.add_theme_constant_override("separation", 10)
	body_hb.add_child(center_vb)

	# Center-Top: 3-Element Tactical Loadout Rack
	var elem_panel: PanelContainer = PanelContainer.new()
	elem_panel.name = "ElementLoadoutRack"
	elem_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_CYAN_HOLO, 0.85, 8, 22, 14))
	CommercialUiTheme.attach_beveled_chrome(elem_panel, CommercialUiTheme.COL_CYAN_HOLO, 9.0, true)
	center_vb.add_child(elem_panel)

	var elem_vb: VBoxContainer = VBoxContainer.new()
	elem_vb.add_theme_constant_override("separation", 6)
	elem_panel.add_child(elem_vb)

	var elem_hdr: HBoxContainer = HBoxContainer.new()
	elem_vb.add_child(elem_hdr)
	var el_t: Label = _make_lbl("三元素挂载槽位 · 3-ELEMENT TRIAD RACK", 13, CommercialUiTheme.COL_CYAN_BRIGHT, true)
	el_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elem_hdr.add_child(el_t)
	_elem_slot_lbl = _make_lbl("已挂载 0 / 3", 12, CommercialUiTheme.COL_GOLD_BRIGHT, true)
	elem_hdr.add_child(_elem_slot_lbl)

	_elem_grid = GridContainer.new()
	_elem_grid.name = "ElementGrid"
	_elem_grid.columns = 4
	_elem_grid.add_theme_constant_override("h_separation", 6)
	_elem_grid.add_theme_constant_override("v_separation", 6)
	elem_vb.add_child(_elem_grid)

	var syn_box: PanelContainer = PanelContainer.new()
	syn_box.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_GOLD_DIM, CommercialUiTheme.COL_OBSIDIAN, 0.92, 6, 10, 6))
	elem_vb.add_child(syn_box)

	var syn_vb: VBoxContainer = VBoxContainer.new()
	syn_vb.add_theme_constant_override("separation", 2)
	syn_box.add_child(syn_vb)

	_counter_match_lbl = _make_lbl("克制分析加载中...", 11, CommercialUiTheme.COL_EMERALD, true)
	_counter_match_lbl.name = "CounterMatchLabel"
	syn_vb.add_child(_counter_match_lbl)

	_resonance_lbl = _make_lbl("", 10, CommercialUiTheme.COL_TEXT_SECONDARY, false)
	_resonance_lbl.name = "ResonancePreviewLabel"
	_resonance_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	syn_vb.add_child(_resonance_lbl)

	# Center-Bottom: 5x30 Preset Switcher & Cost Curve + Collection Drawer
	var preset_panel: PanelContainer = PanelContainer.new()
	preset_panel.name = "PresetWorkbenchPanel"
	preset_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preset_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_GOLD_CORE, 0.85, 8, 22, 14))
	CommercialUiTheme.attach_beveled_chrome(preset_panel, CommercialUiTheme.COL_GOLD_CORE, 9.0, true)
	center_vb.add_child(preset_panel)

	var pr_vb: VBoxContainer = VBoxContainer.new()
	pr_vb.add_theme_constant_override("separation", 7)
	preset_panel.add_child(pr_vb)

	# 5 Preset Tabs
	var tab_hb: HBoxContainer = HBoxContainer.new()
	tab_hb.name = "PresetTabs"
	tab_hb.add_theme_constant_override("separation", 5)
	pr_vb.add_child(tab_hb)
	_preset_tabs.clear()
	for i: int in range(DeckBuilder.PRESET_SLOTS):
		var tb: Button = Button.new()
		tb.name = "PresetTab_%d" % i
		tb.text = "预设 %s" % ROMAN_SLOTS[i]
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0.0, 30.0)
		var slot_cap: int = i
		tb.pressed.connect(func() -> void: select_preset(slot_cap))
		tab_hb.add_child(tb)
		_preset_tabs.append(tb)

	# Preset rename + Smart Counter-Build + Save + Drawer toggle
	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 6)
	pr_vb.add_child(act_hb)

	_preset_name_edit = LineEdit.new()
	_preset_name_edit.name = "PresetNameEdit"
	_preset_name_edit.placeholder_text = "预设名称"
	_preset_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_name_edit.custom_minimum_size = Vector2(110.0, 30.0)
	_preset_name_edit.text_changed.connect(_on_preset_name_changed)
	act_hb.add_child(_preset_name_edit)

	_smart_build_btn = Button.new()
	_smart_build_btn.name = "SmartRecommendButton"
	_smart_build_btn.text = "★ 针对敌情智能配卡"
	_smart_build_btn.custom_minimum_size = Vector2(158.0, 30.0)
	CommercialUiTheme.style_cta_button(_smart_build_btn, CommercialUiTheme.COL_CYAN_HOLO, Color("#0E3A44"))
	_smart_build_btn.pressed.connect(apply_smart_recommendation)
	act_hb.add_child(_smart_build_btn)

	_save_preset_btn = Button.new()
	_save_preset_btn.name = "SavePresetButton"
	_save_preset_btn.text = "保存预设"
	_save_preset_btn.custom_minimum_size = Vector2(82.0, 30.0)
	CommercialUiTheme.style_tab_button(_save_preset_btn, true, CommercialUiTheme.COL_GOLD_CORE)
	_save_preset_btn.pressed.connect(save_current_preset)
	act_hb.add_child(_save_preset_btn)

	_toggle_drawer_btn = Button.new()
	_toggle_drawer_btn.name = "ToggleCollectionDrawerButton"
	_toggle_drawer_btn.text = "展开牌库"
	_toggle_drawer_btn.custom_minimum_size = Vector2(82.0, 30.0)
	CommercialUiTheme.style_tab_button(_toggle_drawer_btn, false, CommercialUiTheme.COL_CYAN_HOLO)
	_toggle_drawer_btn.pressed.connect(toggle_collection_drawer)
	act_hb.add_child(_toggle_drawer_btn)

	# Cost-curve mini bar chart (0-1, 2-3, 4-6, 7-10, 11-14 超限)
	var curve_box: PanelContainer = PanelContainer.new()
	curve_box.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_GOLD_DIM, CommercialUiTheme.COL_OBSIDIAN, 0.92, 6, 8, 6))
	pr_vb.add_child(curve_box)

	_curve_chart = Control.new()
	_curve_chart.name = "CostCurveChart"
	_curve_chart.custom_minimum_size = Vector2(0.0, 86.0)
	_curve_chart.draw.connect(_draw_cost_curve)
	curve_box.add_child(_curve_chart)

	# Expandable Owned-Collection Swap Drawer
	_collection_drawer_panel = PanelContainer.new()
	_collection_drawer_panel.name = "CollectionSwapDrawer"
	_collection_drawer_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_collection_drawer_panel.visible = false
	_collection_drawer_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(CommercialUiTheme.COL_CYAN_DIM, CommercialUiTheme.COL_OBSIDIAN, 0.94, 6, 8, 6))
	pr_vb.add_child(_collection_drawer_panel)

	var col_sc: ScrollContainer = ScrollContainer.new()
	col_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_collection_drawer_panel.add_child(col_sc)

	_collection_list_vb = VBoxContainer.new()
	_collection_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_collection_list_vb.add_theme_constant_override("separation", 4)
	col_sc.add_child(_collection_list_vb)

	_status_toast_lbl = _make_lbl("", 11, CommercialUiTheme.COL_GOLD_BRIGHT, false)
	_status_toast_lbl.name = "StatusToastLabel"
	pr_vb.add_child(_status_toast_lbl)

	# 3. RIGHT COLUMN: Active 30-Card Deck + ENGAGE CTA
	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.name = "ActiveDeckPanel"
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 1.05
	right_panel.add_theme_stylebox_override("panel", CommercialUiTheme.make_beveled_panel(CommercialUiTheme.COL_GOLD_CORE, 0.85, 8, 22, 14))
	CommercialUiTheme.attach_beveled_chrome(right_panel, CommercialUiTheme.COL_GOLD_CORE, 9.0, true)
	body_hb.add_child(right_panel)

	var right_vb: VBoxContainer = VBoxContainer.new()
	right_vb.add_theme_constant_override("separation", 7)
	right_panel.add_child(right_vb)

	var d_hdr: HBoxContainer = HBoxContainer.new()
	right_vb.add_child(d_hdr)
	var d_title: Label = _make_lbl("当前构筑卡组 · 30-CARD DECK", 13, CommercialUiTheme.COL_GOLD_BRIGHT, true)
	d_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_hdr.add_child(d_title)
	_deck_count_lbl = _make_lbl("30 / 30", 13, CommercialUiTheme.COL_EMERALD, true)
	_deck_count_lbl.name = "DeckCountLabel"
	d_hdr.add_child(_deck_count_lbl)

	_validation_lbl = _make_lbl("✓ 构筑合法", 11, CommercialUiTheme.COL_EMERALD, false)
	_validation_lbl.name = "DeckValidationLabel"
	right_vb.add_child(_validation_lbl)

	var deck_sc: ScrollContainer = ScrollContainer.new()
	deck_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vb.add_child(deck_sc)

	_deck_list_vb = VBoxContainer.new()
	_deck_list_vb.name = "ActiveDeckList"
	_deck_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deck_list_vb.add_theme_constant_override("separation", 4)
	deck_sc.add_child(_deck_list_vb)

	_engage_btn = Button.new()
	_engage_btn.name = "EngageBattleButton"
	_engage_btn.text = "确认配装 · 投入战斗 (ENGAGE)"
	_engage_btn.custom_minimum_size = Vector2(0.0, 48.0)
	CommercialUiTheme.style_cta_button(_engage_btn, CommercialUiTheme.COL_GOLD_CORE, Color("#13524C"))
	_engage_btn.pressed.connect(confirm_loadout)
	right_vb.add_child(_engage_btn)


func open_briefing(
	gd: GameData,
	encounter_id: String,
	unlocked_elements: Array[String],
	collection: Dictionary,
	presets: Array = [],
	active_preset_idx: int = 0,
	battle_opts: Dictionary = {},
	reg: OntologyRegistry = null,
	prologue_state: Node = null
) -> void:
	_gd = gd
	_reg = reg
	_prologue_state = prologue_state
	_encounter_id = encounter_id
	_battle_opts = battle_opts.duplicate(true)
	_bg_tex = CommercialUiTheme.load_v2_texture_safe("ui/prebattle_holotable_bg.png")

	_unlocked_elements = []
	for el: String in unlocked_elements:
		if _gd != null and _gd.elements.has(el) and not _unlocked_elements.has(el):
			_unlocked_elements.append(el)
	if _unlocked_elements.is_empty():
		_unlocked_elements = DeckBuilder.DEFAULT_STARTER_ELEMENTS.duplicate()

	_collection = collection.duplicate(true)
	if DeckBuilder.count_total_copies(_collection) < DeckBuilder.DECK_SIZE:
		var starter: Dictionary = DeckBuilder.build_starter_collection(_gd)
		for sk: Variant in starter.keys():
			_collection[str(sk)] = maxi(int(_collection.get(str(sk), 0)), int(starter[sk]))

	_presets = []
	for pr_raw: Variant in presets:
		if typeof(pr_raw) == TYPE_DICTIONARY:
			_presets.append((pr_raw as Dictionary).duplicate(true))
	if _presets.size() != DeckBuilder.PRESET_SLOTS:
		_presets = DeckBuilder.build_default_presets(_gd, _collection, _unlocked_elements)

	_briefing = DeckBuilder.build_enemy_briefing(_gd, _encounter_id, _reg, _battle_opts)
	_active_preset_idx = clampi(active_preset_idx, 0, DeckBuilder.PRESET_SLOTS - 1)
	_load_preset_into_editor(_active_preset_idx)

	_rebuild_header_and_dossier()
	_rebuild_element_rack()
	_refresh_preset_tabs()
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	_set_toast("")

	if skip_prebattle or (auto_confirm_headless and DisplayServer.get_name() == "headless"):
		confirm_loadout()
		return

	visible = true
	if _engage_btn != null and is_inside_tree():
		_engage_btn.grab_focus()
	queue_redraw()


func get_briefing() -> Dictionary:
	return _briefing.duplicate(true)


func get_equipped_elements() -> Array[String]:
	return _equipped_elements.duplicate()


func get_deck_cards() -> Array[String]:
	return _deck_cards.duplicate()


func get_active_preset_index() -> int:
	return _active_preset_idx


func get_presets() -> Array[Dictionary]:
	return _presets.duplicate(true)


func select_preset(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _presets.size():
		return
	_active_preset_idx = slot_idx
	_load_preset_into_editor(_active_preset_idx)
	_rebuild_element_rack()
	_refresh_preset_tabs()
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	_set_toast("已切换至预设 %s「%s」" % [ROMAN_SLOTS[slot_idx], str(_presets[slot_idx].get("name", ""))])


func toggle_element(elem_id: String) -> bool:
	if not _unlocked_elements.has(elem_id):
		_set_toast("元素「%s」尚未解锁，推进主线章节后开启。" % UiTheme.element_cn(elem_id))
		return false
	if _equipped_elements.has(elem_id):
		if _equipped_elements.size() <= 1:
			_set_toast("至少保留 1 种主战元素。")
			return false
		_equipped_elements.erase(elem_id)
		_prune_illegal_element_cards()
	else:
		if _equipped_elements.size() >= DeckBuilder.MAX_EQUIPPED_ELEMENTS:
			_set_toast("最多挂载 3 种元素，请先取消一种后再挂载「%s」。" % UiTheme.element_cn(elem_id))
			return false
		_equipped_elements.append(elem_id)
	_rebuild_element_rack()
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	return true


func apply_smart_recommendation() -> Dictionary:
	if _gd == null:
		return {}
	var rec: Dictionary = DeckBuilder.build_recommended_loadout(_gd, _encounter_id, _unlocked_elements, _collection, _battle_opts)
	var rec_elems: Array[String] = []
	for ev: Variant in (rec.get("elements", []) as Array):
		rec_elems.append(str(ev))
	var rec_cards: Array[String] = []
	for cv: Variant in (rec.get("cards", []) as Array):
		rec_cards.append(str(cv))
	if not rec_elems.is_empty():
		_equipped_elements = rec_elems
	if not rec_cards.is_empty():
		_deck_cards = rec_cards
	_rebuild_element_rack()
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	_set_toast("★ 已根据敌阵弱点与星象自动生成最优 3 元素 + 30 卡构筑！")
	return rec


func save_current_preset() -> Dictionary:
	if _gd == null or _active_preset_idx < 0 or _active_preset_idx >= _presets.size():
		return { "ok": false }
	var vres: Dictionary = DeckBuilder.validate_deck(_gd, _deck_cards, _equipped_elements, _collection, false)
	if not bool(vres.get("ok", false)):
		_set_toast("保存失败：请确保卡组满 30 张且符合元素与拷贝上限。")
		return vres
	var nm: String = _preset_name_edit.text.strip_edges() if _preset_name_edit != null else ""
	if nm == "":
		nm = "战术预设 %s" % ROMAN_SLOTS[_active_preset_idx]
	_presets[_active_preset_idx] = {
		"id": "preset_%d" % (_active_preset_idx + 1),
		"name": nm,
		"elements": _equipped_elements.duplicate(),
		"cards": _deck_cards.duplicate(),
	}
	if _prologue_state != null and _prologue_state.has_method("set_deck_preset"):
		_prologue_state.call("set_deck_preset", _active_preset_idx, nm, _equipped_elements, _deck_cards, _gd)
	_refresh_preset_tabs()
	_set_toast("✓ 已保存至预设 %s「%s」" % [ROMAN_SLOTS[_active_preset_idx], nm])
	return { "ok": true, "slot": _active_preset_idx }


func toggle_collection_drawer() -> void:
	_drawer_expanded = not _drawer_expanded
	if _collection_drawer_panel != null:
		_collection_drawer_panel.visible = _drawer_expanded
	if _toggle_drawer_btn != null:
		_toggle_drawer_btn.text = "收起牌库" if _drawer_expanded else "展开牌库"
		CommercialUiTheme.style_tab_button(_toggle_drawer_btn, _drawer_expanded, CommercialUiTheme.COL_CYAN_HOLO)
	if _drawer_expanded:
		_refresh_collection_drawer()


func add_card_to_deck(card_id: String) -> bool:
	if _gd == null or not _gd.cards.has(card_id):
		return false
	if _deck_cards.size() >= DeckBuilder.DECK_SIZE:
		_set_toast("卡组已满 30 张，请先移除 1 张卡牌。")
		return false
	var cdef: Dictionary = _gd.get_card(card_id)
	var scope: String = str(cdef.get("scope", "universal"))
	var el: String = str(cdef.get("element", ""))
	if scope == "element" and not _equipped_elements.has(el):
		_set_toast("需先挂载「%s」元素才可编入此卡。" % UiTheme.element_cn(el))
		return false
	var cur_cnt: int = _count_in_deck(card_id)
	var lim: int = mini(DeckBuilder.copy_limit_for_card(cdef), int(_collection.get(card_id, 0)))
	if cur_cnt >= lim:
		_set_toast("「%s」已达上限（当前 %d / %d）。" % [str(cdef.get("name", card_id)), cur_cnt, lim])
		return false
	_deck_cards.append(card_id)
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	return true


func remove_card_from_deck(card_id: String) -> bool:
	var idx: int = _deck_cards.find(card_id)
	if idx < 0:
		return false
	_deck_cards.remove_at(idx)
	_refresh_deck_and_curve()
	_refresh_collection_drawer()
	return true


func confirm_loadout() -> bool:
	if _gd == null:
		return false
	var vres: Dictionary = DeckBuilder.validate_deck(_gd, _deck_cards, _equipped_elements, _collection, false)
	if not bool(vres.get("ok", false)):
		_set_toast("构筑尚未合法，可点击「★ 针对敌情智能配卡」一键补齐。")
		return false
	save_current_preset()
	if _prologue_state != null:
		if "active_preset_index" in _prologue_state:
			_prologue_state.set("active_preset_index", _active_preset_idx)
	visible = false
	loadout_confirmed.emit(_equipped_elements.duplicate(), _deck_cards.duplicate(), _active_preset_idx)
	return true


func close_cancelled() -> void:
	visible = false
	cancelled.emit()


func _load_preset_into_editor(slot_idx: int) -> void:
	var pr: Dictionary = _presets[slot_idx]
	_equipped_elements = []
	for ev: Variant in (pr.get("elements", []) as Array):
		var s: String = str(ev)
		if _unlocked_elements.has(s) and not _equipped_elements.has(s) and _equipped_elements.size() < DeckBuilder.MAX_EQUIPPED_ELEMENTS:
			_equipped_elements.append(s)
	if _equipped_elements.is_empty():
		for ul: String in _unlocked_elements:
			if _equipped_elements.size() < DeckBuilder.MAX_EQUIPPED_ELEMENTS:
				_equipped_elements.append(ul)
	_deck_cards = []
	for cv: Variant in (pr.get("cards", []) as Array):
		_deck_cards.append(str(cv))
	if _preset_name_edit != null:
		_preset_name_edit.text = str(pr.get("name", "战术预设 %s" % ROMAN_SLOTS[slot_idx]))


func _prune_illegal_element_cards() -> void:
	if _gd == null:
		return
	var kept: Array[String] = []
	var removed: int = 0
	for cid: String in _deck_cards:
		var cdef: Dictionary = _gd.get_card(cid)
		var sc: String = str(cdef.get("scope", "universal"))
		var el: String = str(cdef.get("element", ""))
		if sc == "element" and not _equipped_elements.has(el):
			removed += 1
		else:
			kept.append(cid)
	_deck_cards = kept
	if removed > 0:
		_set_toast("已自动卸下 %d 张未挂载元素的卡牌，请补足 30 张或点智能配卡。" % removed)


func _on_preset_name_changed(new_txt: String) -> void:
	if _active_preset_idx >= 0 and _active_preset_idx < _presets.size():
		_presets[_active_preset_idx]["name"] = new_txt


func _rebuild_header_and_dossier() -> void:
	var enc: Dictionary = _gd.get_encounter(_encounter_id) if _gd != null else {}
	_title_lbl.text = str(enc.get("name", _encounter_id))
	var tier: String = str(_briefing.get("tier", "normal"))
	_tier_badge.text = "【首领决战】" if tier == "boss" else ("【精英强敌】" if tier == "elite" else "【战术遭遇】")
	_tier_badge.add_theme_color_override("font_color", CommercialUiTheme.COL_CRIMSON if tier == "boss" else CommercialUiTheme.COL_GOLD_BRIGHT)
	_weather_lbl.text = "星象预报 · %s" % str(_briefing.get("weather_name", "静谧"))
	_weather_desc_lbl.text = str(_briefing.get("weather_desc", ""))

	for ch: Node in _enemy_list_vb.get_children():
		ch.queue_free()

	var enemies: Array = _briefing.get("enemies", []) as Array
	for e_raw: Variant in enemies:
		var e: Dictionary = e_raw as Dictionary
		_enemy_list_vb.add_child(_build_enemy_dossier_card(e))

	var hints: Array = _briefing.get("tactical_hints", []) as Array
	if not hints.is_empty():
		_hints_lbl.text = "战术情报：" + "  ".join(hints)
	else:
		var wks: Array = _briefing.get("weak_elements", []) as Array
		var wk_names: Array[String] = []
		for wv: Variant in wks:
			wk_names.append(UiTheme.element_cn(str(wv)))
		_hints_lbl.text = ("建议优先挂载敌方弱点元素：%s（×1.5 伤害）。" % " / ".join(wk_names)) if not wk_names.is_empty() else "建议保持低/中/高费平衡与蓄容终结手段。"


func _build_enemy_dossier_card(e: Dictionary) -> PanelContainer:
	var eid: String = str(e.get("enemy_id", ""))
	var tags: Array = e.get("tags", []) as Array
	var is_mech: bool = tags.has("mechanical")
	var weak: String = str(e.get("weak", ""))
	var resist: String = str(e.get("resist", ""))
	var hp: int = int(e.get("hp", 0))
	var sh: int = int(e.get("shield", 0))
	var sz_t: int = int(e.get("size_tiles", 1))

	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", CommercialUiTheme.make_glass_card(
		UiTheme.element_color(weak) if weak != "" else CommercialUiTheme.COL_GOLD_DIM,
		CommercialUiTheme.COL_TITANIUM, 0.90, 7, 10, 8
	))

	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	card.add_child(hb)

	# Portrait inside beveled frame
	var av_frame: PanelContainer = PanelContainer.new()
	av_frame.custom_minimum_size = Vector2(56.0, 56.0)
	av_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	av_frame.add_theme_stylebox_override("panel", CommercialUiTheme.make_badge_pill(CommercialUiTheme.COL_OBSIDIAN_DEEP, CommercialUiTheme.COL_GOLD_DIM, 2, 2))
	hb.add_child(av_frame)

	var av: TextureRect = TextureRect.new()
	av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	av.texture = ArtRegistry.get_unit_avatar("enemy", eid)
	av_frame.add_child(av)

	var info_vb: VBoxContainer = VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.add_theme_constant_override("separation", 3)
	hb.add_child(info_vb)

	# Row 1: Name + Armor Badge + Size
	var r1: HBoxContainer = HBoxContainer.new()
	r1.add_theme_constant_override("separation", 6)
	info_vb.add_child(r1)
	var nm_lbl: Label = _make_lbl(str(e.get("name", eid)), 13, CommercialUiTheme.COL_TEXT_PRIMARY, true)
	r1.add_child(nm_lbl)
	var armor_lbl: Label = _make_lbl("◆ 机械" if is_mech else "● 有机", 10, Color("#93C5FD") if is_mech else Color("#86EFAC"), true)
	r1.add_child(armor_lbl)
	if sz_t >= 2:
		r1.add_child(_make_lbl("大型%d格" % sz_t, 10, CommercialUiTheme.COL_GOLD_BRIGHT, true))

	# Row 2: HP & Shield (exact BattleScreen integer scale)
	var stat_txt: String = "HP %d" % hp
	if sh > 0:
		stat_txt += "  ·  护盾 %d" % sh
	info_vb.add_child(_make_lbl(stat_txt, 11, Color("#FCA5A5"), true))

	# Row 3: Weak ×1.5 & Resist ×0.5 badges
	var wr_hb: HBoxContainer = HBoxContainer.new()
	wr_hb.add_theme_constant_override("separation", 6)
	info_vb.add_child(wr_hb)
	if weak != "":
		var wp: PanelContainer = PanelContainer.new()
		var wc: Color = UiTheme.element_color(weak)
		wp.add_theme_stylebox_override("panel", CommercialUiTheme.make_badge_pill(Color(wc.r * 0.22, wc.g * 0.22, wc.b * 0.22, 0.94), wc, 6, 1))
		wp.add_child(_make_lbl("★ 弱 %s ×1.5" % UiTheme.element_cn(weak), 10, wc.lerp(Color.WHITE, 0.25), true))
		wr_hb.add_child(wp)
	if resist != "":
		var rp: PanelContainer = PanelContainer.new()
		rp.add_theme_stylebox_override("panel", CommercialUiTheme.make_badge_pill(Color(0.08, 0.11, 0.16, 0.94), Color("#64748B"), 6, 1))
		rp.add_child(_make_lbl("■ 抗 %s ×0.5" % UiTheme.element_cn(resist), 10, Color("#CBD5E1"), false))
		wr_hb.add_child(rp)

	# Row 4: Signature Intent Preview list
	var intents: Array = e.get("preview_intents", []) as Array
	if not intents.is_empty():
		var iparts: Array[String] = []
		for ir_v: Variant in intents:
			var ir: Dictionary = ir_v as Dictionary
			var d: int = int(ir.get("damage", 0))
			var iname: String = str(ir.get("name", ""))
			iparts.append("T%d:%s%s" % [int(ir.get("turn", 1)), iname, ("(%d)" % d) if d > 0 else ""])
		var il: Label = _make_lbl("意图: " + " / ".join(iparts), 10, CommercialUiTheme.COL_TEXT_MUTED, false)
		il.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_vb.add_child(il)

	return card


func _rebuild_element_rack() -> void:
	for ch: Node in _elem_grid.get_children():
		ch.queue_free()
	_elem_cards.clear()

	var order: Array[String] = _gd.element_order if _gd != null else ["kinetic", "thermal", "gravity", "electromagnetic", "pressure", "radiation", "biochemical"]
	var weak_list: Array = _briefing.get("weak_elements", []) as Array

	for el: String in order:
		var unlocked: bool = _unlocked_elements.has(el)
		var equipped_idx: int = _equipped_elements.find(el)
		var is_eq: bool = (equipped_idx >= 0)
		var is_counter: bool = weak_list.has(el)
		var el_col: Color = UiTheme.element_color(el)
		var el_def: Dictionary = _gd.get_element(el) if _gd != null else {}
		var unlock_ch: int = int(roundf(float(el_def.get("unlock_chapter", 0))))

		var btn: Button = Button.new()
		btn.name = "ElemBtn_%s" % el
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0.0, 56.0)
		btn.disabled = not unlocked
		var slot_tag: String = " [槽%d]" % (equipped_idx + 1) if is_eq else (" [弱点克制]" if (unlocked and is_counter) else "")
		var sub_txt: String = CommercialUiTheme.element_short_role(el) if unlocked else ("CH%02d 解锁" % unlock_ch)
		btn.text = "%s%s\n%s" % [UiTheme.element_cn(el), slot_tag, sub_txt]
		btn.tooltip_text = CommercialUiTheme.element_tagline(el)
		btn.add_theme_font_size_override("font_size", 11)
		if not unlocked:
			CommercialUiTheme.style_tab_button(btn, false, Color("#334155"))
		elif is_eq:
			CommercialUiTheme.style_cta_button(btn, el_col.lightened(0.18), Color(el_col.r * 0.24, el_col.g * 0.24, el_col.b * 0.24, 0.96))
		else:
			CommercialUiTheme.style_tab_button(btn, false, el_col if is_counter else CommercialUiTheme.COL_GOLD_DIM)
		var el_cap: String = el
		btn.pressed.connect(func() -> void: toggle_element(el_cap))
		_elem_grid.add_child(btn)
		_elem_cards[el] = btn

	_elem_slot_lbl.text = "已挂载 %d / %d" % [_equipped_elements.size(), DeckBuilder.MAX_EQUIPPED_ELEMENTS]

	# Counter-match indicator & Tri-element resonance preview
	var matched_weaks: Array[String] = []
	for wv: Variant in weak_list:
		var ws: String = str(wv)
		if _equipped_elements.has(ws):
			matched_weaks.append(UiTheme.element_cn(ws))
	if not matched_weaks.is_empty():
		_counter_match_lbl.text = "★ 克制当前敌阵弱点! (%s ×1.5 伤害)" % " / ".join(matched_weaks)
		_counter_match_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_EMERALD)
	elif not weak_list.is_empty():
		var w_cns: Array[String] = []
		for wv2: Variant in weak_list:
			w_cns.append(UiTheme.element_cn(str(wv2)))
		_counter_match_lbl.text = "⚠ 未挂载敌方弱点元素（敌弱：%s）" % " / ".join(w_cns)
		_counter_match_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_GOLD_CORE)
	else:
		_counter_match_lbl.text = "◆ 自由元素配装 · 已就绪"
		_counter_match_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_CYAN_BRIGHT)

	_resonance_lbl.text = CommercialUiTheme.describe_triad_resonance(_equipped_elements)


func _refresh_preset_tabs() -> void:
	for i: int in range(_preset_tabs.size()):
		var tb: Button = _preset_tabs[i]
		var active: bool = (i == _active_preset_idx)
		var nm: String = str(_presets[i].get("name", "预设 %s" % ROMAN_SLOTS[i])) if i < _presets.size() else ("预设 %s" % ROMAN_SLOTS[i])
		tb.text = "%s·%s" % [ROMAN_SLOTS[i], nm.left(4)]
		CommercialUiTheme.style_tab_button(tb, active, CommercialUiTheme.COL_GOLD_CORE)


func _refresh_deck_and_curve() -> void:
	if _gd == null:
		return
	var vres: Dictionary = DeckBuilder.validate_deck(_gd, _deck_cards, _equipped_elements, _collection, false)
	var is_ok: bool = bool(vres.get("ok", false))
	_deck_count_lbl.text = "%d / %d" % [_deck_cards.size(), DeckBuilder.DECK_SIZE]
	_deck_count_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_EMERALD if _deck_cards.size() == DeckBuilder.DECK_SIZE else CommercialUiTheme.COL_CRIMSON)

	if is_ok:
		_validation_lbl.text = "✓ 构筑合法 · 30 张卡组与 3 元素校验通过"
		_validation_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_EMERALD)
	else:
		var errs: Array = vres.get("errors", []) as Array
		_validation_lbl.text = "× 构筑未合法（%d 项待修正）" % errs.size()
		_validation_lbl.add_theme_color_override("font_color", CommercialUiTheme.COL_CRIMSON)
	_engage_btn.disabled = not is_ok

	for ch: Node in _deck_list_vb.get_children():
		ch.queue_free()

	# Group active deck cards by card_id sorted by cost then name
	var counts: Dictionary = {}
	for cid: String in _deck_cards:
		counts[cid] = int(counts.get(cid, 0)) + 1
	var unique_ids: Array[String] = []
	for k_v: Variant in counts.keys():
		unique_ids.append(str(k_v))
	unique_ids.sort_custom(func(a: String, b: String) -> bool:
		var ca: int = int(roundf(float(_gd.get_card(a).get("cost", 0))))
		var cb: int = int(roundf(float(_gd.get_card(b).get("cost", 0))))
		if ca != cb:
			return ca < cb
		return a < b
	)

	for cid: String in unique_ids:
		var cdef: Dictionary = _gd.get_card(cid)
		var cost: int = int(roundf(float(cdef.get("cost", 0))))
		var is_overcap: bool = (cost >= 11 or str(cdef.get("rarity", "")) == "mythic")
		var el: String = str(cdef.get("element", ""))
		var accent: Color = CommercialUiTheme.COL_OVERCAP_VIOLET if is_overcap else UiTheme.element_color(el if el != "" else str(cdef.get("scope", "universal")))
		var cnt: int = int(counts[cid])

		var row_p: PanelContainer = PanelContainer.new()
		row_p.add_theme_stylebox_override("panel", CommercialUiTheme.make_badge_pill(Color(0.05, 0.11, 0.15, 0.90), Color(accent.r, accent.g, accent.b, 0.65), 8, 3))
		_deck_list_vb.add_child(row_p)

		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 6)
		row_p.add_child(rhb)

		var cost_l: Label = _make_lbl("%d" % cost, 11, CommercialUiTheme.COL_OVERCAP_GOLD if is_overcap else CommercialUiTheme.COL_GOLD_BRIGHT, true)
		cost_l.custom_minimum_size = Vector2(20.0, 0.0)
		cost_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rhb.add_child(cost_l)

		var name_l: Label = _make_lbl(str(cdef.get("name", cid)) + (" ★超限" if is_overcap else ""), 11, CommercialUiTheme.COL_TEXT_PRIMARY, false)
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.clip_text = true
		rhb.add_child(name_l)

		var cnt_l: Label = _make_lbl("×%d" % cnt, 11, accent.lerp(Color.WHITE, 0.30), true)
		rhb.add_child(cnt_l)

		var rem_btn: Button = Button.new()
		rem_btn.text = "−"
		rem_btn.custom_minimum_size = Vector2(24.0, 22.0)
		var cid_cap: String = cid
		rem_btn.pressed.connect(func() -> void: remove_card_from_deck(cid_cap))
		rhb.add_child(rem_btn)

	if _curve_chart != null:
		_curve_chart.queue_redraw()


func _refresh_collection_drawer() -> void:
	if _gd == null or _collection_list_vb == null:
		return
	for ch: Node in _collection_list_vb.get_children():
		ch.queue_free()

	var eligible: Array[String] = []
	for k_v: Variant in _collection.keys():
		var cid: String = str(k_v)
		if int(_collection[k_v]) <= 0 or not _gd.cards.has(cid):
			continue
		var cdef: Dictionary = _gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			continue
		var sc: String = str(cdef.get("scope", "universal"))
		var el: String = str(cdef.get("element", ""))
		if sc == "element" and not _equipped_elements.has(el):
			continue
		eligible.append(cid)

	eligible.sort_custom(func(a: String, b: String) -> bool:
		var ca: int = int(roundf(float(_gd.get_card(a).get("cost", 0))))
		var cb: int = int(roundf(float(_gd.get_card(b).get("cost", 0))))
		if ca != cb:
			return ca < cb
		return a < b
	)

	for cid: String in eligible:
		var cdef: Dictionary = _gd.get_card(cid)
		var cost: int = int(roundf(float(cdef.get("cost", 0))))
		var owned: int = int(_collection.get(cid, 0))
		var lim: int = mini(owned, DeckBuilder.copy_limit_for_card(cdef))
		var in_deck: int = _count_in_deck(cid)
		var rhb: HBoxContainer = HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 6)
		_collection_list_vb.add_child(rhb)

		var c_lbl: Label = _make_lbl("[%dEP] %s" % [cost, str(cdef.get("name", cid))], 10, CommercialUiTheme.COL_TEXT_PRIMARY, false)
		c_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c_lbl.clip_text = true
		rhb.add_child(c_lbl)

		var u_lbl: Label = _make_lbl("%d/%d" % [in_deck, lim], 10, CommercialUiTheme.COL_TEXT_MUTED, true)
		rhb.add_child(u_lbl)

		var add_btn: Button = Button.new()
		add_btn.text = "+"
		add_btn.custom_minimum_size = Vector2(24.0, 22.0)
		add_btn.disabled = (in_deck >= lim or _deck_cards.size() >= DeckBuilder.DECK_SIZE)
		var cid_cap: String = cid
		add_btn.pressed.connect(func() -> void: add_card_to_deck(cid_cap))
		rhb.add_child(add_btn)


func _count_in_deck(card_id: String) -> int:
	var n: int = 0
	for cid: String in _deck_cards:
		if cid == card_id:
			n += 1
	return n


func _set_toast(msg: String) -> void:
	if _status_toast_lbl != null:
		_status_toast_lbl.text = msg


func _draw_cost_curve() -> void:
	if _curve_chart == null:
		return
	var curve: Dictionary = DeckBuilder.compute_cost_curve(_gd, _deck_cards) if _gd != null else {}
	var w: float = _curve_chart.size.x
	var h: float = _curve_chart.size.y
	if w < 40.0 or h < 30.0:
		return
	var font: Font = UiTheme.get_ui_font()
	var max_v: int = 1
	for bk: String in CURVE_BUCKETS:
		max_v = maxi(max_v, int(curve.get(bk, 0)))

	var pad_x: float = 12.0
	var top_y: float = 16.0
	var base_y: float = h - 18.0
	var avail_h: float = maxf(18.0, base_y - top_y)
	var col_w: float = (w - pad_x * 2.0) / float(CURVE_BUCKETS.size())
	_curve_chart.draw_line(Vector2(pad_x, base_y), Vector2(w - pad_x, base_y), Color(CommercialUiTheme.COL_GOLD_DIM.r, CommercialUiTheme.COL_GOLD_DIM.g, CommercialUiTheme.COL_GOLD_DIM.b, 0.55), 1.2)

	for i: int in range(CURVE_BUCKETS.size()):
		var bk: String = CURVE_BUCKETS[i]
		var val: int = int(curve.get(bk, 0))
		var bar_h: float = (float(val) / float(max_v)) * avail_h if val > 0 else 2.0
		var bw: float = minf(34.0, col_w - 14.0)
		var bx: float = pad_x + float(i) * col_w + (col_w - bw) * 0.5
		var bar_r: Rect2 = Rect2(bx, base_y - bar_h, bw, bar_h)
		var bar_col: Color = CommercialUiTheme.COL_OVERCAP_VIOLET if i == 4 else (CommercialUiTheme.COL_GOLD_CORE if i == 3 else CommercialUiTheme.COL_CYAN_HOLO)
		_curve_chart.draw_rect(bar_r, Color(bar_col.r, bar_col.g, bar_col.b, 0.85 if val > 0 else 0.20))
		_curve_chart.draw_line(bar_r.position, Vector2(bar_r.end.x, bar_r.position.y), bar_col.lightened(0.35), 2.0)
		if font != null:
			_curve_chart.draw_string(font, Vector2(bx - 8.0, base_y - bar_h - 4.0), str(val), HORIZONTAL_ALIGNMENT_CENTER, bw + 16.0, 10, CommercialUiTheme.COL_TEXT_PRIMARY)
			_curve_chart.draw_string(font, Vector2(pad_x + float(i) * col_w, h - 3.0), CURVE_LABELS[i], HORIZONTAL_ALIGNMENT_CENTER, col_w, 9, CommercialUiTheme.COL_OVERCAP_GOLD if i == 4 else CommercialUiTheme.COL_TEXT_MUTED)


func _make_lbl(txt: String, sz: int, col: Color, bold: bool) -> Label:
	var l: Label = Label.new()
	l.text = txt
	if bold:
		l.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	return l


func _process(delta: float) -> void:
	if not visible or DisplayServer.get_name() == "headless":
		return
	_anim_t += delta
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo and ek.keycode == KEY_ESCAPE:
			close_cancelled()
			get_viewport().set_input_as_handled()


func _draw() -> void:
	var rect: Rect2 = Rect2(Vector2.ZERO, size)
	if _bg_tex != null:
		draw_texture_rect(_bg_tex, rect, false)
		draw_rect(rect, Color(0.02, 0.05, 0.08, 0.56))
	else:
		CommercialUiTheme.draw_holo_astrolabe_bg(self, rect, CommercialUiTheme.COL_GOLD_CORE, _anim_t)
