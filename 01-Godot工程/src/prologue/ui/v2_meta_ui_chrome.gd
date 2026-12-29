class_name V2MetaUiChrome
extends RefCounted
## Commercial ¥268 Flagship UI Chrome, procedural brushed-titanium + holographic astrolabe backdrop,
## crystalline 3-tier resource vector icons, shared planet/element/rarity metadata,
## and 192-card explicit acquisition pathway resolver.

const BG_TECH_TREE: String = "res://assets/art/v2_commercial/ui/tech_tree_matrix_bg.png"
const BG_BACKPACK: String = "res://assets/art/v2_commercial/ui/backpack_armory_bg.png"
const BG_CLUE_BOARD: String = "res://assets/art/v2_commercial/ui/clue_board_deduction_bg.png"
const BG_MERCHANT: String = "res://assets/art/v2_commercial/ui/merchant_bazaar_bg.png"

const PLANET_NAMES: Dictionary = {
	"earth": "地球 · 夜城",
	"mars": "火星 · 赤沙",
	"venus": "金星 · 熔压",
	"proxima_b": "比邻星 b · 永昼",
	"tau_ceti_e": "Tau Ceti e · 碎环",
	"teegarden_b": "蒂加登星 b · 灼缘",
	"trappist_1e": "TRAPPIST-1e · 磁暴",
	"lhs_1140_b": "LHS 1140 b · 高重",
	"toi_700_d": "TOI-700 d · 长夜紫晶极光星",
	"k2_18b": "K2-18b · 深蓝",
	"kepler_186f": "Kepler-186f · 寒岸",
	"kepler_442b": "Kepler-442b · 长庚",
	"kepler_452b": "Kepler-452b · 古表",
	"guichao": "第 13 颗 · 终章静区",
}

const PLANET_SHORT_CHAPTER: Dictionary = {
	"earth": "CH00",
	"mars": "CH01",
	"venus": "CH02",
	"proxima_b": "CH03",
	"tau_ceti_e": "CH04",
	"teegarden_b": "CH05",
	"trappist_1e": "CH06",
	"lhs_1140_b": "CH07",
	"toi_700_d": "CH08",
	"k2_18b": "CH09",
	"kepler_186f": "CH10",
	"kepler_442b": "CH11",
	"kepler_452b": "CH12",
	"guichao": "CH14",
}

const ELEMENT_NAMES: Dictionary = {
	"universal": "通用",
	"form": "形态",
	"kinetic": "动能",
	"thermal": "热能",
	"gravity": "重力",
	"electromagnetic": "电磁",
	"pressure": "气压",
	"radiation": "辐射",
	"biochemical": "生化",
}

const ELEMENT_COLORS: Dictionary = {
	"universal": Color("#D6CFC2"),
	"form": Color("#E0C88F"),
	"kinetic": Color("#68B5E8"),
	"thermal": Color("#FF7A3D"),
	"gravity": Color("#A78BFA"),
	"electromagnetic": Color("#55C7F2"),
	"pressure": Color("#E0B04A"),
	"radiation": Color("#B7E34A"),
	"biochemical": Color("#C978D8"),
}

const RARITY_NAMES: Dictionary = {
	"starter": "基础",
	"common": "常规",
	"uncommon": "精良",
	"rare": "稀有",
	"mythic": "神话超限",
	"status": "状态",
}

const RARITY_COLORS: Dictionary = {
	"starter": Color("#9DB5B2"),
	"common": Color("#D6E4E2"),
	"uncommon": Color("#55C7B8"),
	"rare": Color("#68B5E8"),
	"mythic": Color("#F5C35A"),
	"status": Color("#E06C75"),
}

const ACQUIRE_WAY_LABELS: Dictionary = {
	"starter": "初始核心牌库 / 元素觉醒附赠",
	"puzzle_vault": "行星遗迹机关谜题秘宝",
	"wild_merchant": "星际商人 / 黑市货栈定向兑换",
	"boss_trophy": "星域章节首领首胜战利品",
	"tech_crew_bond": "逆熵科技矩阵 / 船员军需委托奖励",
	"status_generated": "战斗中由特定状态动态生成（不可编入构筑）",
}

const VFX_STYLE_NAMES_CN: Dictionary = {
	"acid_enzyme_dissolve": "酸酶溶蚀射线",
	"adaptive_prism_slash": "棱镜自适应光斩",
	"arc_chain_overclock": "链式电弧超频",
	"autonomous_deploy_drop": "自主空投部署",
	"bioluminescent_hive_bloom": "荧光孢巢绽放",
	"celestial_astrolabe_shift": "天球星象偏转",
	"cryo_crystal_shatter": "极寒冰晶碎裂",
	"cryo_frost_spear": "霜冻冰枪穿刺",
	"entropy_capacitor_charge": "逆熵电容蓄能",
	"event_horizon_implosion": "事件视界坍缩",
	"gamma_halflife_pulse": "伽马半衰脉冲",
	"graviton_aegis_dome": "引力子穹盾",
	"hex_aegis_projection": "六角力场投影",
	"hyperbaric_vacuum_tear": "超压真空撕裂",
	"magnetic_vortex_gather": "磁暴涡旋聚拢",
	"mythic_timestop_burst": "超限星穹时停终结",
	"negentropy_pulse_wave": "逆熵相位冲击波",
	"orbital_mass_crush": "轨道质量天降碾压",
	"parasitic_siphon_tendril": "共生虹吸触须",
	"phase_swap_afterimage": "相位瞬移残影",
	"plasma_ember_flare": "等离子余烬耀斑",
	"pneumatic_jet_surge": "高压气动喷流",
	"radial_shockwave_scatter": "径向震荡波扩散",
	"rail_pierce_streak": "电磁导轨贯冲",
	"thermobaric_detonation": "温压爆燃引爆",
	"thermobaric_shock_fracture": "双温热震碎裂",
}

const VFX_IMPACT_NAMES_CN: Dictionary = {
	"acid_splash_melt": "酸蚀溅射融解",
	"aurora_curtain_drop": "极光天幕垂落",
	"brittle_cross_shatter": "脆性十字爆裂",
	"clean_vector_flash": "矢量精密切闪",
	"concentric_wall_slam": "同心壁垒重撞",
	"contagion_hex_ripple": "六角裂变扩散",
	"crater_gravity_ripple": "引力坑涟漪",
	"cross_blast_pillar": "十字爆燃光柱",
	"crystalline_freeze_ring": "寒晶冻结环",
	"deploy_anchor_flash": "空投锚定闪光",
	"emp_static_burst": "电磁静电爆涌",
	"harmonic_halo_pulse": "谐振光环脉动",
	"ignition_ring_burst": "烈焰引燃环爆",
	"kinetic_cross_flash": "动能十字锋闪",
	"kinetic_shock_cone": "超音速马赫锥",
	"mycelium_bloom_ring": "菌丝光环蔓延",
	"overcap_supernova": "超容超新星爆发",
	"prism_refract_burst": "多维棱镜折射",
	"shield_hex_lock": "蜂巢护盾锁定",
	"singularity_snap_implode": "奇点骤缩内爆",
	"vacuum_implosion_ring": "真空内爆塌缩",
}

const SYNERGY_TAG_NAMES_CN: Dictionary = {
	"adaptive_form": "自适应形态",
	"aoe": "范围群攻",
	"biochemical": "生化系",
	"burn": "灼烧体系",
	"charge": "电荷叠层",
	"collision": "碰撞追伤",
	"corrode": "酸蚀破甲",
	"deflagration": "富氧爆燃",
	"displacement": "位移操控",
	"draw": "过牌循环",
	"electromagnetic": "电磁系",
	"ep_economy": "熵能续航",
	"frostburn": "霜灼低温",
	"gather_scatter": "聚散控场",
	"gravity": "重力系",
	"kinetic": "动能系",
	"overcap": "超限蓄容",
	"overload_build": "过载升温",
	"overload_vent": "过载散热",
	"phase_shift": "切态相变",
	"pollution": "辐射污染",
	"pressure": "气压系",
	"radiation": "辐射系",
	"shield": "护盾防御",
	"shield_break": "破盾压制",
	"stun": "瘫痪打断",
	"summon": "自律召唤",
	"sustain": "生命续航",
	"thermal": "热能系",
	"thermal_shock": "冷热双温震",
	"tile_bio": "菌毯地形",
	"tile_debris": "碎石地形",
	"tile_fire": "烈焰地形",
	"tile_gravity": "重力井地形",
	"tile_radiation": "辐射场地形",
	"universal": "通用战术",
	"vulnerable": "易伤增幅",
	"weaken": "虚弱压制",
	"weather_control": "星象调控",
}


class TitaniumAstrolabeBackdrop:
	extends Control
	var bg_path: String = ""
	var accent_color: Color = PrologueTheme.COL_CYAN
	var gold_color: Color = PrologueTheme.COL_GOLD
	var _tex: Texture2D = null
	var _t: float = 0.0

	func setup(p_bg_path: String, p_accent: Color = PrologueTheme.COL_CYAN) -> void:
		bg_path = p_bg_path
		accent_color = p_accent
		if bg_path != "" and ResourceLoader.exists(bg_path):
			_tex = ResourceLoader.load(bg_path) as Texture2D
		queue_redraw()

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		if sz.x <= 4.0 or sz.y <= 4.0:
			return
		var rect: Rect2 = Rect2(Vector2.ZERO, sz)
		if _tex != null:
			draw_texture_rect(_tex, rect, false, Color.WHITE)
			draw_rect(rect, Color(0.012, 0.036, 0.046, 0.42))
		else:
			# Multi-layered dark brushed titanium base
			draw_rect(rect, Color(0.022, 0.052, 0.062, 0.97))
			# Subtle horizontal brushed titanium sheen bands
			var band_h: float = maxf(6.0, sz.y / 36.0)
			for i: int in range(36):
				var y: float = float(i) * band_h
				var lum: float = 0.012 + 0.008 * sin(float(i) * 0.7)
				draw_rect(Rect2(0.0, y, sz.x, band_h * 0.5), Color(0.18, 0.34, 0.38, lum))
			# Subtle blueprint tactical grid
			var step: float = 48.0
			var gx: float = 0.0
			while gx < sz.x:
				draw_line(Vector2(gx, 0.0), Vector2(gx, sz.y), Color(accent_color.r, accent_color.g, accent_color.b, 0.038), 1.0)
				gx += step
			var gy: float = 0.0
			while gy < sz.y:
				draw_line(Vector2(0.0, gy), Vector2(sz.x, gy), Color(accent_color.r, accent_color.g, accent_color.b, 0.038), 1.0)
				gy += step
			# Holographic astrolabe rings centered slightly left of inspector
			var ctr: Vector2 = Vector2(sz.x * 0.42, sz.y * 0.52)
			var base_r: float = minf(sz.x, sz.y) * 0.40
			for ring_mult: float in [0.46, 0.72, 0.98, 1.24]:
				var rr: float = base_r * ring_mult
				draw_arc(ctr, rr, 0.0, TAU, 96, Color(gold_color.r, gold_color.g, gold_color.b, 0.065), 1.2, true)
			# Rotating astrolabe degree ticks
			var rot: float = _t * 0.04
			for ti: int in range(36):
				var ang: float = rot + TAU * float(ti) / 36.0
				var r0: float = base_r * 0.94
				var r1: float = base_r * (1.02 if (ti % 3 == 0) else 0.98)
				var p0: Vector2 = ctr + Vector2(cos(ang), sin(ang)) * r0
				var p1: Vector2 = ctr + Vector2(cos(ang), sin(ang)) * r1
				draw_line(p0, p1, Color(accent_color.r, accent_color.g, accent_color.b, 0.14 if (ti % 3 == 0) else 0.07), 1.2, true)
			# Diagonal meridian hairlines
			for di: int in range(4):
				var dang: float = float(di) * PI * 0.25 + PI * 0.125
				var dv: Vector2 = Vector2(cos(dang), sin(dang))
				draw_line(ctr - dv * base_r * 1.4, ctr + dv * base_r * 1.4, Color(gold_color.r, gold_color.g, gold_color.b, 0.045), 1.0, true)
		# Crisp corner chamfered brass accents
		var pad: float = 14.0
		var clen: float = 28.0
		var bcol: Color = Color(gold_color.r, gold_color.g, gold_color.b, 0.55)
		draw_line(Vector2(pad, pad), Vector2(pad + clen, pad), bcol, 2.0)
		draw_line(Vector2(pad, pad), Vector2(pad, pad + clen), bcol, 2.0)
		draw_line(Vector2(sz.x - pad, pad), Vector2(sz.x - pad - clen, pad), bcol, 2.0)
		draw_line(Vector2(sz.x - pad, pad), Vector2(sz.x - pad, pad + clen), bcol, 2.0)
		draw_line(Vector2(pad, sz.y - pad), Vector2(pad + clen, sz.y - pad), bcol, 2.0)
		draw_line(Vector2(pad, sz.y - pad), Vector2(pad, sz.y - pad - clen), bcol, 2.0)
		draw_line(Vector2(sz.x - pad, sz.y - pad), Vector2(sz.x - pad - clen, sz.y - pad), bcol, 2.0)
		draw_line(Vector2(sz.x - pad, sz.y - pad), Vector2(sz.x - pad, sz.y - pad - clen), bcol, 2.0)


class ResourceCrystalIcon:
	extends Control
	var kind: String = "credits" # credits | dust | core | cards | mat
	var tint: Color = PrologueTheme.COL_GOLD_BRIGHT

	func setup(p_kind: String, p_tint: Color = PrologueTheme.COL_GOLD_BRIGHT, p_size: float = 22.0) -> void:
		kind = p_kind
		tint = p_tint
		custom_minimum_size = Vector2(p_size, p_size)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		queue_redraw()

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.42
		if r <= 2.0:
			return
		match kind:
			"credits":
				# Hexagonal brushed gold star-credit coin
				var hex: PackedVector2Array = PackedVector2Array()
				for i: int in range(6):
					var a: float = -PI * 0.5 + TAU * float(i) / 6.0
					hex.append(c + Vector2(cos(a), sin(a)) * r)
				draw_colored_polygon(hex, Color(tint.r, tint.g, tint.b, 0.28))
				var ring: PackedVector2Array = hex.duplicate()
				ring.append(hex[0])
				draw_polyline(ring, tint, 1.8, true)
				draw_circle(c, r * 0.34, tint)
			"dust":
				# Faceted cyan entropy crystal diamond
				var pts: PackedVector2Array = PackedVector2Array([
					c + Vector2(0.0, -r),
					c + Vector2(r * 0.72, 0.0),
					c + Vector2(0.0, r),
					c + Vector2(-r * 0.72, 0.0),
				])
				draw_colored_polygon(pts, Color(tint.r, tint.g, tint.b, 0.34))
				var closed: PackedVector2Array = pts.duplicate()
				closed.append(pts[0])
				draw_polyline(closed, tint, 1.8, true)
				draw_line(c + Vector2(0.0, -r * 0.8), c + Vector2(0.0, r * 0.8), Color(1.0, 1.0, 1.0, 0.55), 1.1, true)
			"core":
				# Glowing Singularity Core: double concentric rings + bright core
				draw_circle(c, r * 0.42, tint)
				draw_arc(c, r * 0.78, 0.0, TAU, 28, tint, 1.8, true)
				draw_arc(c, r * 1.02, 0.3, PI * 1.15, 20, Color(1.0, 0.94, 0.72, 0.85), 1.4, true)
				draw_arc(c, r * 1.02, PI * 1.35, TAU - 0.15, 20, Color(1.0, 0.94, 0.72, 0.85), 1.4, true)
			"cards":
				# Stacked tactical card icon
				draw_rect(Rect2(c.x - r * 0.65, c.y - r * 0.75, r * 1.1, r * 1.35), Color(tint.r, tint.g, tint.b, 0.22), true)
				draw_rect(Rect2(c.x - r * 0.65, c.y - r * 0.75, r * 1.1, r * 1.35), tint, false, 1.4)
				draw_rect(Rect2(c.x - r * 0.30, c.y - r * 0.55, r * 1.05, r * 1.35), Color(0.04, 0.14, 0.16, 0.95), true)
				draw_rect(Rect2(c.x - r * 0.30, c.y - r * 0.55, r * 1.05, r * 1.35), Color(1.0, 0.94, 0.78, 0.92), false, 1.5)
			_:
				# Planetary specialty shard polygon
				var oct: PackedVector2Array = PackedVector2Array()
				for i: int in range(8):
					var a: float = TAU * float(i) / 8.0 + PI * 0.125
					var rr: float = r * (1.0 if (i % 2 == 0) else 0.76)
					oct.append(c + Vector2(cos(a), sin(a)) * rr)
				draw_colored_polygon(oct, Color(tint.r, tint.g, tint.b, 0.35))
				var ring2: PackedVector2Array = oct.duplicate()
				ring2.append(oct[0])
				draw_polyline(ring2, tint, 1.6, true)


static func ensure_game_data(gd: GameData = null) -> GameData:
	if gd != null:
		return gd
	var loaded: Dictionary = DataLoader.load_all("res://data")
	if bool(loaded.get("ok", false)):
		return loaded.get("data") as GameData
	return null


static func get_planet_display_name(planet_id: String, chapter_num: int = 14) -> String:
	if planet_id == "guichao":
		if chapter_num >= 14:
			return "归巢 · 终章静区"
		if chapter_num >= 8:
			return "第 13 颗 · 终章静区"
		return "未知远空坐标"
	return str(PLANET_NAMES.get(planet_id, planet_id))


static func get_element_name(elem: String) -> String:
	return str(ELEMENT_NAMES.get(elem, elem))


static func get_element_color(elem: String) -> Color:
	return ELEMENT_COLORS.get(elem, PrologueTheme.COL_GOLD) as Color


static func get_rarity_name(rarity: String) -> String:
	return str(RARITY_NAMES.get(rarity, rarity))


static func get_rarity_color(rarity: String) -> Color:
	return RARITY_COLORS.get(rarity, PrologueTheme.COL_TEXT) as Color


static func format_vfx_style_cn(style_id: String) -> String:
	return str(VFX_STYLE_NAMES_CN.get(style_id, "逆熵矢量特效"))


static func format_impact_pattern_cn(impact_id: String) -> String:
	return str(VFX_IMPACT_NAMES_CN.get(impact_id, "能量冲击波"))


static func format_synergy_tag_cn(tag_id: String) -> String:
	return str(SYNERGY_TAG_NAMES_CN.get(tag_id, "战术协同"))


static func infer_chapter_num(p_state: PrologueStateManager) -> int:
	if p_state == null:
		return 0
	var f: Dictionary = p_state.flags
	var ch: int = 0
	# Monotonic story-progress chapter floor (preserves current chapter during Star Map backtracking or wild-sector visits!)
	if bool(f.get("ch14_guichao_named", false)) or bool(f.get("ch14_homecoming_started", false)) or bool(f.get("ch14_complete", false)) or p_state.current_area.begins_with("home_") or p_state.current_area == "guichao_wild":
		ch = maxi(ch, 14)
	elif bool(f.get("ch13_earth_started", false)) or bool(f.get("ch13_earth_complete", false)) or p_state.current_area.begins_with("earth_"):
		ch = maxi(ch, 13)
	elif bool(f.get("ch12_kepler452_started", false)) or bool(f.get("ch12_kepler452_complete", false)) or p_state.current_area.begins_with("k452_"):
		ch = maxi(ch, 12)
	elif bool(f.get("ch11_kepler442_started", false)) or bool(f.get("ch11_kepler442_complete", false)) or p_state.current_area.begins_with("k442_"):
		ch = maxi(ch, 11)
	elif bool(f.get("ch10_kepler186_started", false)) or bool(f.get("ch10_kepler186_complete", false)) or p_state.current_area.begins_with("k186_"):
		ch = maxi(ch, 10)
	elif bool(f.get("ch9_k218b_started", false)) or bool(f.get("ch9_k218b_complete", false)) or bool(f.get("ch9_biochemical_unlocked", false)) or p_state.current_area.begins_with("k218"):
		ch = maxi(ch, 9)
	elif bool(f.get("ch8_toi700_started", false)) or bool(f.get("ch8_toi700_complete", false)) or p_state.current_area.begins_with("toi700"):
		ch = maxi(ch, 8)
	elif bool(f.get("ch7_lhs1140_started", false)) or bool(f.get("ch7_lhs1140_complete", false)) or p_state.current_area.begins_with("lhs_"):
		ch = maxi(ch, 7)
	elif bool(f.get("ch6_trappist_started", false)) or bool(f.get("ch6_trappist_complete", false)) or p_state.current_area.begins_with("trappist_"):
		ch = maxi(ch, 6)
	elif bool(f.get("ch5_teegarden_started", false)) or bool(f.get("ch5_teegarden_complete", false)) or p_state.current_area.begins_with("teegarden_"):
		ch = maxi(ch, 5)
	elif bool(f.get("ch4_tauceti_started", false)) or bool(f.get("ch4_tauceti_complete", false)) or p_state.current_area.begins_with("tauceti_"):
		ch = maxi(ch, 4)
	elif bool(f.get("ch3_proxima_started", false)) or bool(f.get("ch3_proxima_complete", false)) or bool(f.get("ch3_radiation_unlocked", false)) or p_state.current_area.begins_with("proxima_"):
		ch = maxi(ch, 3)
	elif bool(f.get("ch2_venus_started", false)) or bool(f.get("ch2_venus_complete", false)) or bool(f.get("ch2_pressure_unlocked", false)) or p_state.current_area.begins_with("venus_"):
		ch = maxi(ch, 2)
	elif bool(f.get("mars_chapter_started", false)) or bool(f.get("chapter1_done", false)) or bool(f.get("m5_complete", false)) or bool(f.get("m2_em_unlocked", false)) or p_state.current_area.begins_with("m"):
		ch = maxi(ch, 1)
	# Also ensure wild_expeditions sector chapter_num never downgrades below current area
	var wild_sec: Dictionary = WorldExpansionRegistry.get_sector_by_id(p_state.current_area)
	if not wild_sec.is_empty():
		ch = maxi(ch, int(roundf(float(wild_sec.get("chapter_num", 0)))))
	return ch


static func get_visited_planets(p_state: PrologueStateManager) -> Array[String]:
	var ch: int = infer_chapter_num(p_state)
	var seq: Array[String] = [
		"earth", "mars", "venus", "proxima_b", "tau_ceti_e",
		"teegarden_b", "trappist_1e", "lhs_1140_b", "toi_700_d",
		"k2_18b", "kepler_186f", "kepler_442b", "kepler_452b",
	]
	var out: Array[String] = []
	for idx: int in range(mini(seq.size(), ch + 1)):
		out.append(seq[idx])
	if ch >= 14:
		out.append("guichao")
	return out


## Generates explicit, human-readable acquisition lines for ANY of the 192 cards in data/cards.json.
static func build_card_acquisition_lines(gd: GameData, card_id: String, chapter_num: int = 14) -> Array[String]:
	var out: Array[String] = []
	if gd == null or not gd.cards.has(card_id):
		return out
	var cdef: Dictionary = gd.get_card(card_id)
	var unlock_ch: int = int(roundf(float(cdef.get("unlock_chapter", 0))))
	var ch_tag: String = "CH%02d 起解锁" % unlock_ch

	# 1. Exact merchant catalog recipes referencing this card
	for item_id: String in gd.merchant_catalog_order:
		var item: Dictionary = gd.get_merchant_item(item_id)
		if str(item.get("target_id", "")) != card_id:
			continue
		var pid: String = str(item.get("planet_id", ""))
		var pname: String = get_planet_display_name(pid, chapter_num)
		var cost_parts: Array[String] = []
		var cc: int = int(roundf(float(item.get("cost_credits", 0))))
		var cd: int = int(roundf(float(item.get("cost_dust", 0))))
		var ccore: int = int(roundf(float(item.get("cost_cores", 0))))
		if cc > 0:
			cost_parts.append("信用点 %d" % cc)
		if cd > 0:
			cost_parts.append("晶尘 %d" % cd)
		if ccore > 0:
			cost_parts.append("奇点母核×%d" % ccore)
		var cmats: Dictionary = item.get("cost_materials", {}) as Dictionary
		for mid_var: Variant in cmats.keys():
			var mid: String = str(mid_var)
			var mdef: Dictionary = gd.get_planet_material(mid)
			cost_parts.append("%s×%d" % [str(mdef.get("name", mid)), int(roundf(float(cmats[mid_var])))])
		var prefix: String = "星际商人神话锻造" if ccore > 0 else "星际商人定向兑换"
		out.append("%s（%s · 需 %s）" % [prefix, pname, " + ".join(cost_parts)])

	# 2. Exact crew commissions rewarding this card
	for comm_id: String in gd.crew_commission_order:
		var comm: Dictionary = gd.get_crew_commission(comm_id)
		var rcards: Array = comm.get("reward_cards", []) as Array
		if rcards.has(card_id):
			out.append("%s 舰内军需委托《%s》（CH%02d+）" % [
				str(comm.get("crew_name", "")),
				str(comm.get("title", "")),
				int(roundf(float(comm.get("unlock_chapter", 0)))),
			])

	# 3. Declared acquire_ways from cards.json
	var ways: Array = cdef.get("acquire_ways", []) as Array
	for w_raw: Variant in ways:
		var wid: String = str(w_raw)
		if wid == "wild_merchant" and not out.is_empty():
			# Already described with exact merchant pricing above; add element pack fallback hint
			var el: String = str(cdef.get("element", ""))
			if el != "":
				out.append("星际商人「%s加密卡包」破译（%s）" % [get_element_name(el), ch_tag])
			continue
		var base_label: String = str(ACQUIRE_WAY_LABELS.get(wid, wid))
		var line: String = "%s（%s）" % [base_label, ch_tag]
		if not out.has(line):
			out.append(line)

	if out.is_empty():
		out.append("航行探索与星际军需渠道获取（%s）" % ch_tag)
	return out
