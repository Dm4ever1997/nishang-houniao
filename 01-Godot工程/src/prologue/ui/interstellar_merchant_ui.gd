class_name InterstellarMerchantUI
extends Control
## 《星际黑市货栈与军需交易港》——直连 EconomyEngine 与 data/merchant_catalog.json
## 四大功能区：
## 1. 定向单卡直购（星际信用点 + 逆熵晶尘 + 星球特产）
## 2. 元素加密卡包破译（7 系定向卡包，高权重倾向未拥有卡牌）
## 3. 突破熵限 · 神话王牌锻造（9 张 11–14 EP 神话超限终极卡，消耗奇点母核 + 跨星特产）
## 4. 船员军需委托（内嵌 CrewCommissionUI，8 项船员专长委托）

signal closed
signal item_purchased(item_id: String, card_id: String)
signal pack_decrypted(element_id: String, cards: Array[String])
signal planet_locate_requested(planet_id: String)

const SECTION_DEFS: Array[Dictionary] = [
	{ "id": "singles", "label": "定向单卡直购" },
	{ "id": "packs", "label": "元素加密卡包破译" },
	{ "id": "mythic", "label": "突破熵限 · 神话王牌锻造" },
	{ "id": "commissions", "label": "船员军需委托（8 项）" },
]

const ELEMENT_PACKS: Array[Dictionary] = [
	{ "element": "kinetic", "name": "动能碎环加密包", "cost_credits": 85, "cost_dust": 45, "mat_id": "mat_tauceti_meteor_alloy", "mat_qty": 2 },
	{ "element": "thermal", "name": "热能双温加密包", "cost_credits": 85, "cost_dust": 45, "mat_id": "mat_teegarden_basalt_core", "mat_qty": 2 },
	{ "element": "gravity", "name": "重力奇点加密包", "cost_credits": 85, "cost_dust": 45, "mat_id": "mat_lhs_heavy_iridium", "mat_qty": 2 },
	{ "element": "electromagnetic", "name": "电磁超导加密包", "cost_credits": 90, "cost_dust": 50, "mat_id": "mat_mars_hematite_core", "mat_qty": 2 },
	{ "element": "pressure", "name": "气压富氧加密包", "cost_credits": 90, "cost_dust": 50, "mat_id": "mat_venus_sulfur_crystal", "mat_qty": 2 },
	{ "element": "radiation", "name": "辐射裂变加密包", "cost_credits": 95, "cost_dust": 55, "mat_id": "mat_proxima_flarestone", "mat_qty": 2 },
	{ "element": "biochemical", "name": "生化孢核加密包", "cost_credits": 95, "cost_dust": 55, "mat_id": "mat_k218_spore_nucleus", "mat_qty": 2 },
]

var _p_state: PrologueStateManager = null
var _gd: GameData = null
var _chapter_override: int = -1
var _active_section: String = "singles"
var _pack_roll_counter: int = 0

var _lbl_credits: Label = null
var _lbl_dust: Label = null
var _lbl_cores: Label = null
var _lbl_chapter: Label = null
var _feedback_lbl: Label = null
var _sec_btns: Dictionary = {}
var _sec_pages: Dictionary = {}

var _singles_grid: GridContainer = null
var _packs_grid: GridContainer = null
var _pack_reveal_lbl: Label = null
var _pack_reveal_hb: HBoxContainer = null
var _mythic_grid: GridContainer = null
var _commissions_ui: CrewCommissionUI = null
var _close_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PrologueTheme.build_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	var bg: V2MetaUiChrome.TitaniumAstrolabeBackdrop = V2MetaUiChrome.TitaniumAstrolabeBackdrop.new()
	bg.setup(V2MetaUiChrome.BG_MERCHANT, PrologueTheme.COL_AMBER)
	add_child(bg)

	var frame: PanelContainer = PanelContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 18.0
	frame.offset_right = -18.0
	frame.offset_top = 14.0
	frame.offset_bottom = -14.0
	frame.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.020, 0.064, 0.074, 0.58), PrologueTheme.COL_GOLD, 2, 12, 14, 10))
	add_child(frame)

	var root_vb: VBoxContainer = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 8)
	frame.add_child(root_vb)

	# Header + 3-Tier Wallet Bar
	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vb.add_child(hdr)

	var tvb: VBoxContainer = VBoxContainer.new()
	tvb.add_theme_constant_override("separation", 1)
	hdr.add_child(tvb)

	var eye: Label = Label.new()
	eye.text = "INTERSTELLAR BAZAAR // 星际黑市货栈与神话铸造港"
	eye.add_theme_font_size_override("font_size", 11)
	eye.add_theme_color_override("font_color", PrologueTheme.COL_AMBER)
	tvb.add_child(eye)

	var title_l: Label = Label.new()
	title_l.text = "星际商人 · 军需交易港"
	title_l.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title_l.add_theme_font_size_override("font_size", 22)
	title_l.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	tvb.add_child(title_l)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	var wallet_box: PanelContainer = PanelContainer.new()
	wallet_box.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.026, 0.092, 0.104, 0.95), PrologueTheme.COL_GOLD_DIM, 1, 8, 12, 6))
	hdr.add_child(wallet_box)
	var whb: HBoxContainer = HBoxContainer.new()
	whb.add_theme_constant_override("separation", 14)
	wallet_box.add_child(whb)

	_lbl_credits = _make_wallet_chip(whb, "credits", "信用点 0", PrologueTheme.COL_GOLD_BRIGHT)
	_lbl_dust = _make_wallet_chip(whb, "dust", "晶尘 0", PrologueTheme.COL_CYAN)
	_lbl_cores = _make_wallet_chip(whb, "core", "奇点母核 0", Color("#F5C35A"))
	_lbl_chapter = Label.new()
	_lbl_chapter.text = "当前航程 CH00"
	_lbl_chapter.add_theme_font_size_override("font_size", 12)
	_lbl_chapter.add_theme_color_override("font_color", PrologueTheme.COL_MUTED)
	whb.add_child(_lbl_chapter)

	_close_btn = Button.new()
	_close_btn.text = "关闭 [Esc]"
	_close_btn.custom_minimum_size = Vector2(104.0, 36.0)
	PrologueTheme.style_primary_button(_close_btn)
	_close_btn.pressed.connect(close_merchant)
	hdr.add_child(_close_btn)

	# Section Tabs
	var tab_hb: HBoxContainer = HBoxContainer.new()
	tab_hb.add_theme_constant_override("separation", 8)
	root_vb.add_child(tab_hb)
	for sd: Dictionary in SECTION_DEFS:
		var sid: String = str(sd["id"])
		var b: Button = Button.new()
		b.text = str(sd["label"])
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(150.0, 36.0)
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_stylebox_override("normal", PrologueTheme.make_button(Color(0.036, 0.118, 0.130, 0.94), PrologueTheme.COL_GOLD_DIM, 8, 10, 6))
		b.add_theme_stylebox_override("pressed", PrologueTheme.make_button(Color(0.20, 0.15, 0.05, 0.96), PrologueTheme.COL_GOLD_BRIGHT, 8, 10, 6))
		b.add_theme_color_override("font_pressed_color", PrologueTheme.COL_GOLD_BRIGHT)
		b.pressed.connect(func() -> void: set_active_section(sid))
		tab_hb.add_child(b)
		_sec_btns[sid] = b

	_feedback_lbl = Label.new()
	_feedback_lbl.text = "支持星际信用点、逆熵晶尘、14 星特产与逆熵奇点母核交易；所有兑换立即可编入 5 套 30 张卡组。"
	_feedback_lbl.add_theme_font_size_override("font_size", 12)
	_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	root_vb.add_child(_feedback_lbl)

	var body: Control = Control.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.add_child(body)

	_sec_pages["singles"] = _build_singles_page(body)
	_sec_pages["packs"] = _build_packs_page(body)
	_sec_pages["mythic"] = _build_mythic_page(body)
	_sec_pages["commissions"] = _build_commissions_page(body)


func _make_wallet_chip(parent: HBoxContainer, kind: String, txt: String, col: Color) -> Label:
	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 5)
	parent.add_child(hb)
	var ic: V2MetaUiChrome.ResourceCrystalIcon = V2MetaUiChrome.ResourceCrystalIcon.new()
	ic.setup(kind, col, 18.0)
	hb.add_child(ic)
	var lbl: Label = Label.new()
	lbl.text = txt
	lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", col)
	hb.add_child(lbl)
	return lbl


func _build_singles_page(parent: Control) -> Control:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)

	var s_margin: MarginContainer = MarginContainer.new()
	s_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_margin.add_theme_constant_override("margin_right", 6)
	s_margin.add_theme_constant_override("margin_bottom", 18)
	scroll.add_child(s_margin)

	_singles_grid = GridContainer.new()
	_singles_grid.columns = 2
	_singles_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_singles_grid.add_theme_constant_override("h_separation", 10)
	_singles_grid.add_theme_constant_override("v_separation", 8)
	s_margin.add_child(_singles_grid)
	return scroll


func _build_packs_page(parent: Control) -> Control:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.add_theme_constant_override("separation", 10)
	parent.add_child(vb)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	_packs_grid = GridContainer.new()
	_packs_grid.columns = 2
	_packs_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_packs_grid.add_theme_constant_override("h_separation", 10)
	_packs_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_packs_grid)

	var rev_panel: PanelContainer = PanelContainer.new()
	rev_panel.custom_minimum_size = Vector2(0.0, 128.0)
	rev_panel.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.025, 0.095, 0.108, 0.96), PrologueTheme.COL_GOLD_BRIGHT, 1, 8, 12, 8))
	vb.add_child(rev_panel)

	var rvb: VBoxContainer = VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 6)
	rev_panel.add_child(rvb)

	_pack_reveal_lbl = Label.new()
	_pack_reveal_lbl.text = "卡包破译展示台：选择上方任意元素加密卡包，破译 3 张对应元素卡牌（高权重优先未拥有卡牌）！"
	_pack_reveal_lbl.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	_pack_reveal_lbl.add_theme_font_size_override("font_size", 13)
	_pack_reveal_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GOLD_BRIGHT)
	rvb.add_child(_pack_reveal_lbl)

	_pack_reveal_hb = HBoxContainer.new()
	_pack_reveal_hb.add_theme_constant_override("separation", 10)
	rvb.add_child(_pack_reveal_hb)
	return vb


func _build_mythic_page(parent: Control) -> Control:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)

	var m_margin: MarginContainer = MarginContainer.new()
	m_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_margin.add_theme_constant_override("margin_right", 6)
	m_margin.add_theme_constant_override("margin_bottom", 18)
	scroll.add_child(m_margin)

	_mythic_grid = GridContainer.new()
	_mythic_grid.columns = 2
	_mythic_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mythic_grid.add_theme_constant_override("h_separation", 10)
	_mythic_grid.add_theme_constant_override("v_separation", 10)
	m_margin.add_child(_mythic_grid)
	return scroll


func _build_commissions_page(parent: Control) -> Control:
	_commissions_ui = CrewCommissionUI.new()
	_commissions_ui.set_embedded_mode(true)
	_commissions_ui.commission_completed.connect(func(_id: String, _cards: Array[String], _c: int, _sp: int) -> void: _refresh_wallet())
	_commissions_ui.planet_locate_requested.connect(func(pid: String) -> void: planet_locate_requested.emit(pid))
	parent.add_child(_commissions_ui)
	return _commissions_ui


# ---------------------------------------------------------------------------
# Public API & Actions
# ---------------------------------------------------------------------------

func open_merchant(p_state: PrologueStateManager, gd: GameData = null, initial_section: String = "singles", chapter_override: int = -1) -> void:
	_p_state = p_state
	_gd = V2MetaUiChrome.ensure_game_data(gd)
	_chapter_override = chapter_override
	visible = true
	set_active_section(initial_section)
	refresh_all()


func close_merchant() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func set_active_section(sec_id: String) -> void:
	if not _sec_pages.has(sec_id):
		sec_id = "singles"
	_active_section = sec_id
	for k: String in _sec_btns.keys():
		(_sec_btns[k] as Button).set_pressed_no_signal(k == _active_section)
	for k2: String in _sec_pages.keys():
		(_sec_pages[k2] as Control).visible = (k2 == _active_section)
	if _active_section == "commissions" and _commissions_ui != null and _p_state != null:
		_commissions_ui.open_commissions(_p_state, _gd, _chapter_override)


func get_active_section() -> String:
	return _active_section


func get_commissions_ui() -> CrewCommissionUI:
	return _commissions_ui


func get_singles_listing_count() -> int:
	return _singles_grid.get_child_count() if _singles_grid != null else 0


func get_mythic_listing_count() -> int:
	return _mythic_grid.get_child_count() if _mythic_grid != null else 0


func _effective_chapter() -> int:
	if _chapter_override >= 0:
		return _chapter_override
	return V2MetaUiChrome.infer_chapter_num(_p_state)


func purchase_catalog_item(item_id: String) -> Dictionary:
	if _p_state == null or _gd == null:
		return { "ok": false, "reason": "no_state" }
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var ch: int = _effective_chapter()
	var res: Dictionary = EconomyEngine.execute_purchase(_gd, item_id, wallet, _p_state.merchant_bought, _p_state.card_collection, ch)
	if bool(res.get("ok", false)):
		_p_state.apply_v2_wallet(wallet)
		_p_state.deck_changed.emit()
		_p_state.save_game()
		var cid: String = str(res.get("target_id", ""))
		var cname: String = str(_gd.get_card(cid).get("name", cid))
		var is_mythic: bool = int(roundf(float(_gd.get_merchant_item(item_id).get("cost_cores", 0)))) > 0
		_feedback_lbl.text = "%s成功！获得《%s》×%d（已加入候鸟号军需库收藏）。" % ["神话王牌锻造" if is_mythic else "定向兑换", cname, int(res.get("qty", 1))]
		_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
		item_purchased.emit(item_id, cid)
	else:
		_feedback_lbl.text = "无法完成交易：%s" % _format_purchase_reason(res)
		_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_RED)
	refresh_all()
	return res


func decrypt_element_pack(element_id: String, seed_override: int = 0) -> Dictionary:
	if _p_state == null or _gd == null:
		return { "ok": false, "reason": "no_state" }
	var pdef: Dictionary = {}
	for pd: Dictionary in ELEMENT_PACKS:
		if str(pd["element"]) == element_id:
			pdef = pd
			break
	if pdef.is_empty():
		return { "ok": false, "reason": "unknown_pack" }
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var c_cred: int = int(pdef["cost_credits"])
	var c_dust: int = int(pdef["cost_dust"])
	var mid: String = str(pdef["mat_id"])
	var mqty: int = int(pdef["mat_qty"])
	if int(wallet.get("star_credits", 0)) < c_cred:
		return { "ok": false, "reason": "insufficient_credits" }
	if int(wallet.get("entropy_dust", 0)) < c_dust:
		return { "ok": false, "reason": "insufficient_dust" }
	if EconomyEngine.get_material_qty(wallet, mid) < mqty:
		return { "ok": false, "reason": "insufficient_material", "material_id": mid }

	# Deduct pack cost
	wallet["star_credits"] = int(wallet["star_credits"]) - c_cred
	wallet["entropy_dust"] = int(wallet["entropy_dust"]) - c_dust
	var mats: Dictionary = wallet.get("materials", {}) as Dictionary
	mats[mid] = maxi(0, int(mats.get(mid, 0)) - mqty)
	wallet["materials"] = mats
	_p_state.apply_v2_wallet(wallet)

	# Build weighted candidate pool (heavily favoring unowned non-mythic cards of that element!)
	var weights: Dictionary = {}
	for cid: String in _gd.card_order:
		var cdef: Dictionary = _gd.get_card(cid)
		if bool(cdef.get("uncollectible", false)):
			continue
		if str(cdef.get("scope", "")) != "element" or str(cdef.get("element", "")) != element_id:
			continue
		if str(cdef.get("rarity", "")) == "mythic":
			continue
		var owned: int = int(_p_state.card_collection.get(cid, 0))
		var lim: int = DeckBuilder.copy_limit_for_card(cdef)
		var w: int = 12 if owned == 0 else (5 if owned < lim else 1)
		weights[cid] = w

	var rng: BattleRng = BattleRng.new()
	_pack_roll_counter += 1
	var use_seed: int = seed_override if seed_override > 0 else (_p_state.variation_seed + _pack_roll_counter * 131 + element_id.length() * 17)
	rng.init_seed(use_seed)

	var rolled: Array[String] = []
	for _i: int in range(3):
		var pick: String = rng.pick_weighted(weights)
		if pick != "":
			rolled.append(pick)
			_p_state.grant_collection_card(pick, 1)
			# Lower weight slightly so the 3 cards tend to be distinct
			weights[pick] = maxi(1, int(weights.get(pick, 1)) / 3)
	_p_state.save_game()
	_show_pack_reveal(element_id, rolled)
	_feedback_lbl.text = "加密卡包破译完成！获得 3 张「%s」卡牌并入库。" % V2MetaUiChrome.get_element_name(element_id)
	_feedback_lbl.add_theme_color_override("font_color", PrologueTheme.COL_GREEN)
	pack_decrypted.emit(element_id, rolled)
	refresh_all()
	return { "ok": true, "element": element_id, "cards": rolled }


func refresh_all() -> void:
	if _p_state == null or _gd == null:
		return
	_refresh_wallet()
	_refresh_singles()
	_refresh_packs()
	_refresh_mythic()
	if _active_section == "commissions" and _commissions_ui != null:
		_commissions_ui.open_commissions(_p_state, _gd, _chapter_override)


func _refresh_wallet() -> void:
	if _p_state == null:
		return
	_lbl_credits.text = "信用点 %d" % _p_state.shards
	_lbl_dust.text = "晶尘 %d" % _p_state.entropy_dust
	_lbl_cores.text = "奇点母核 %d" % _p_state.singularity_cores
	_lbl_chapter.text = "航程进度 CH%02d" % _effective_chapter()


func _refresh_singles() -> void:
	_clear_children(_singles_grid)
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var ch: int = _effective_chapter()
	for item_id: String in _gd.merchant_catalog_order:
		var item: Dictionary = _gd.get_merchant_item(item_id)
		if int(roundf(float(item.get("cost_cores", 0)))) > 0:
			continue
		_singles_grid.add_child(_make_catalog_card(item_id, item, wallet, ch, false))


func _refresh_mythic() -> void:
	_clear_children(_mythic_grid)
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var ch: int = _effective_chapter()
	for item_id: String in _gd.merchant_catalog_order:
		var item: Dictionary = _gd.get_merchant_item(item_id)
		if int(roundf(float(item.get("cost_cores", 0)))) <= 0:
			continue
		_mythic_grid.add_child(_make_catalog_card(item_id, item, wallet, ch, true))


func _make_catalog_card(item_id: String, item: Dictionary, wallet: Dictionary, ch: int, is_mythic: bool) -> PanelContainer:
	var cid: String = str(item.get("target_id", ""))
	var cdef: Dictionary = _gd.get_card(cid)
	var chk: Dictionary = EconomyEngine.can_purchase_item(_gd, item_id, wallet, _p_state.merchant_bought, ch)
	var stock: int = int(roundf(float(item.get("stock", 1))))
	var bought: int = int(_p_state.merchant_bought.get(item_id, 0))
	var rem: int = maxi(0, stock - bought)
	var owned: int = int(_p_state.card_collection.get(cid, 0))

	var border: Color = Color("#F5C35A") if is_mythic else (PrologueTheme.COL_GOLD_BRIGHT if bool(chk.get("ok", false)) else PrologueTheme.COL_GOLD_DIM)
	var bg: Color = Color(0.080, 0.055, 0.022, 0.86) if is_mythic else Color(0.026, 0.094, 0.106, 0.85)
	var pc: PanelContainer = PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc.add_theme_stylebox_override("panel", PrologueTheme.make_panel(bg, border, 2 if is_mythic else 1, 10, 10, 8))

	var hb: HBoxContainer = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	pc.add_child(hb)

	var art: TextureRect = TextureRect.new()
	art.custom_minimum_size = Vector2(68.0, 86.0)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture = ArtRegistry.get_card_texture(cid)
	hb.add_child(art)

	var vb: VBoxContainer = VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 3)
	hb.add_child(vb)

	var cost_ep: int = int(roundf(float(cdef.get("cost", 0))))
	var title_l: Label = Label.new()
	title_l.text = "%s（%d EP%s） · 持有 %d · 库存 %d/%d" % [
		str(cdef.get("name", cid)), cost_ep, " · 超限神话" if is_mythic else "", owned, rem, stock
	]
	title_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_l.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	title_l.add_theme_font_size_override("font_size", 14)
	title_l.add_theme_color_override("font_color", Color("#F5C35A") if is_mythic else PrologueTheme.COL_GOLD_BRIGHT)
	vb.add_child(title_l)

	var desc_l: Label = Label.new()
	desc_l.text = str(cdef.get("desc", ""))
	desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_l.add_theme_font_size_override("font_size", 11)
	desc_l.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
	vb.add_child(desc_l)

	# Cost breakdown
	var cost_parts: Array[String] = []
	var c_cred: int = int(roundf(float(item.get("cost_credits", 0))))
	var c_dust: int = int(roundf(float(item.get("cost_dust", 0))))
	var c_core: int = int(roundf(float(item.get("cost_cores", 0))))
	if c_cred > 0:
		cost_parts.append("信用点 %d" % c_cred)
	if c_dust > 0:
		cost_parts.append("晶尘 %d" % c_dust)
	if c_core > 0:
		cost_parts.append("奇点母核×%d" % c_core)
	var cmats: Dictionary = item.get("cost_materials", {}) as Dictionary
	var short_pid: String = ""
	for mid_var: Variant in cmats.keys():
		var mid: String = str(mid_var)
		var need: int = int(roundf(float(cmats[mid_var])))
		var has_q: int = EconomyEngine.get_material_qty(wallet, mid)
		var mdef: Dictionary = _gd.get_planet_material(mid)
		cost_parts.append("%s %d/%d" % [str(mdef.get("name", mid)), has_q, need])
		if has_q < need and short_pid == "":
			short_pid = str(mdef.get("planet_id", ""))

	var cost_l: Label = Label.new()
	cost_l.text = "消耗：" + " · ".join(cost_parts)
	cost_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cost_l.add_theme_font_size_override("font_size", 11)
	cost_l.add_theme_color_override("font_color", PrologueTheme.COL_CYAN)
	vb.add_child(cost_l)

	var act_hb: HBoxContainer = HBoxContainer.new()
	act_hb.add_theme_constant_override("separation", 6)
	vb.add_child(act_hb)

	if short_pid != "" and rem > 0:
		var lb: Button = Button.new()
		lb.text = "定位 %s" % V2MetaUiChrome.get_planet_display_name(short_pid, ch)
		lb.add_theme_font_size_override("font_size", 11)
		var pid_local: String = short_pid
		lb.pressed.connect(func() -> void: planet_locate_requested.emit(pid_local))
		act_hb.add_child(lb)

	var sp: Control = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_hb.add_child(sp)

	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(128.0, 32.0)
	if rem <= 0:
		btn.text = "已售罄"
		btn.disabled = true
	elif bool(chk.get("ok", false)):
		btn.text = "锻造神话王牌" if is_mythic else "定向兑换"
		PrologueTheme.style_primary_button(btn)
		var iid_local: String = item_id
		btn.pressed.connect(func() -> void: purchase_catalog_item(iid_local))
	else:
		btn.text = _format_purchase_reason(chk)
		btn.disabled = true
	act_hb.add_child(btn)
	return pc


func _refresh_packs() -> void:
	_clear_children(_packs_grid)
	var wallet: Dictionary = _p_state.get_v2_wallet()
	var unlocked: Array[String] = _p_state.get_unlocked_elements()
	for pd: Dictionary in ELEMENT_PACKS:
		var el: String = str(pd["element"])
		var el_col: Color = V2MetaUiChrome.get_element_color(el)
		var is_un: bool = unlocked.has(el)
		var mid: String = str(pd["mat_id"])
		var mqty: int = int(pd["mat_qty"])
		var mname: String = str(_gd.get_planet_material(mid).get("name", mid))
		var owned_m: int = EconomyEngine.get_material_qty(wallet, mid)
		var can_buy: bool = is_un and int(wallet.get("star_credits", 0)) >= int(pd["cost_credits"]) and int(wallet.get("entropy_dust", 0)) >= int(pd["cost_dust"]) and owned_m >= mqty

		var pc: PanelContainer = PanelContainer.new()
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.026, 0.092, 0.104, 0.95), el_col if is_un else Color("#2C4044"), 1, 8, 12, 8))
		_packs_grid.add_child(pc)

		var vb: VBoxContainer = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		pc.add_child(vb)

		var t: Label = Label.new()
		t.text = "%s（3 张 · 优先未收集）" % str(pd["name"])
		t.add_theme_font_override("font", UiTheme.get_ui_font_bold())
		t.add_theme_font_size_override("font_size", 14)
		t.add_theme_color_override("font_color", el_col if is_un else PrologueTheme.COL_MUTED)
		vb.add_child(t)

		var c_l: Label = Label.new()
		c_l.text = "消耗：信用点 %d · 晶尘 %d · %s %d/%d" % [int(pd["cost_credits"]), int(pd["cost_dust"]), mname, owned_m, mqty]
		c_l.add_theme_font_size_override("font_size", 12)
		c_l.add_theme_color_override("font_color", PrologueTheme.COL_TEXT)
		vb.add_child(c_l)

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(140.0, 32.0)
		if not is_un:
			btn.text = "需先觉醒%s元素" % V2MetaUiChrome.get_element_name(el)
			btn.disabled = true
		elif can_buy:
			btn.text = "破译加密卡包"
			PrologueTheme.style_primary_button(btn)
			var el_local: String = el
			btn.pressed.connect(func() -> void: decrypt_element_pack(el_local))
		else:
			btn.text = "资源不足"
			btn.disabled = true
		vb.add_child(btn)


func _show_pack_reveal(element_id: String, cards: Array[String]) -> void:
	_clear_children(_pack_reveal_hb)
	_pack_reveal_lbl.text = "破译结果（%s 加密包）：" % V2MetaUiChrome.get_element_name(element_id)
	for cid: String in cards:
		var cdef: Dictionary = _gd.get_card(cid)
		var pill: PanelContainer = PanelContainer.new()
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pill.add_theme_stylebox_override("panel", PrologueTheme.make_panel(Color(0.036, 0.132, 0.146, 0.96), PrologueTheme.COL_GOLD_BRIGHT, 1, 8, 8, 6))
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		pill.add_child(hb)
		var tr: TextureRect = TextureRect.new()
		tr.custom_minimum_size = Vector2(44.0, 56.0)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture = ArtRegistry.get_card_texture(cid)
		hb.add_child(tr)
		var lbl: Label = Label.new()
		lbl.text = "%s\n%d EP · %s" % [str(cdef.get("name", cid)), int(roundf(float(cdef.get("cost", 0)))), V2MetaUiChrome.get_rarity_name(str(cdef.get("rarity", "common")))]
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", PrologueTheme.COL_TEXT_WARM)
		hb.add_child(lbl)
		_pack_reveal_hb.add_child(pill)


func _format_purchase_reason(chk: Dictionary) -> String:
	match str(chk.get("reason", "")):
		"chapter_locked":
			return "需 CH%02d+" % int(chk.get("unlock_chapter", 0))
		"out_of_stock":
			return "已售罄"
		"insufficient_credits":
			return "信用点不足"
		"insufficient_dust":
			return "晶尘不足"
		"insufficient_singularity_cores":
			return "奇点母核不足"
		"insufficient_material":
			var mid: String = str(chk.get("material_id", ""))
			var mname: String = str(_gd.get_planet_material(mid).get("name", mid)) if _gd != null else mid
			return "缺 %s" % mname
		_:
			return "暂不可兑换"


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
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			close_merchant()
