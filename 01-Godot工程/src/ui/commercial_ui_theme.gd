class_name CommercialUiTheme
extends RefCounted
## Commercial v2.0 Design System: Brushed Obsidian-Titanium + Golden/Cyan Reverse-Entropy
## Holographic Glassmorphism. Zero plain flat rectangles — every surface carries chamfered
## metallic bevels, precision corner L-rivets, subtle scanlines, and specular rim-glow.

const COL_OBSIDIAN_DEEP: Color = Color("#050A0F")
const COL_OBSIDIAN: Color = Color("#09131B")
const COL_TITANIUM: Color = Color("#11212D")
const COL_TITANIUM_HOVER: Color = Color("#183040")
const COL_TITANIUM_BRIGHT: Color = Color("#204054")

const COL_GOLD_CORE: Color = Color("#F2B84B")
const COL_GOLD_BRIGHT: Color = Color("#FFE49E")
const COL_GOLD_DIM: Color = Color("#7A5E35")

const COL_CYAN_HOLO: Color = Color("#3FE0C8")
const COL_CYAN_BRIGHT: Color = Color("#8AF6E8")
const COL_CYAN_DIM: Color = Color("#1A5D5C")

const COL_OVERCAP_VIOLET: Color = Color("#C084FC")
const COL_OVERCAP_GOLD: Color = Color("#FDE047")
const COL_OVERCAP_DEEP: Color = Color("#3B1764")

const COL_TEXT_PRIMARY: Color = Color("#F5EFE2")
const COL_TEXT_SECONDARY: Color = Color("#B7C4CE")
const COL_TEXT_MUTED: Color = Color("#7E8E9B")
const COL_EMERALD: Color = Color("#34D399")
const COL_CRIMSON: Color = Color("#F43F5E")

const V2_ART_ROOT: String = "res://assets/art/v2_commercial/"

const ELEMENT_TAGLINES: Dictionary = {
	"kinetic": "动能 · 全方位位移碰撞",
	"thermal": "热能 · 高热爆燃 / 低温霜灼",
	"gravity": "重力 · 禁锢质量碾压",
	"electromagnetic": "电磁 · 连锁瘫痪超频",
	"pressure": "气压 · 富氧助燃 / 真空剥离",
	"radiation": "辐射 · 半衰裂变蓄能",
	"biochemical": "生化 · 孢子增殖融甲",
}

const ELEMENT_SHORT_ROLES: Dictionary = {
	"kinetic": "位移 · 聚散 · 撞击",
	"thermal": "灼烧 · 霜灼 · 热震",
	"gravity": "重力井 · 质量碾压",
	"electromagnetic": "连锁 · 瘫痪 · 超频",
	"pressure": "富氧 · 风压 · 真空",
	"radiation": "污染 · 裂变 · 蓄能",
	"biochemical": "酸蚀 · 吸血 · 孢子",
}

const TRIAD_SYNERGY_HINTS: Array[Dictionary] = [
	{
		"pair": ["kinetic", "thermal"],
		"name": "聚怪爆燃阵",
		"desc": "动能聚怪 + 热能高热铺火与双温热冲击，触发连环范围爆发。",
	},
	{
		"pair": ["thermal", "pressure"],
		"name": "富氧热爆链",
		"desc": "气压富氧格 + 热能火格与引爆，触发双倍真伤爆燃与回能。",
	},
	{
		"pair": ["kinetic", "gravity"],
		"name": "奇点弹珠网",
		"desc": "重力井锚定增伤 + 动能强力推拉碰撞，打出高频撞击追伤。",
	},
	{
		"pair": ["gravity", "radiation"],
		"name": "视界衰变阱",
		"desc": "重力奇点封锁位移 + 辐射污染裂变翻倍，持续穿盾溶解重甲。",
	},
	{
		"pair": ["electromagnetic", "biochemical"],
		"name": "破盾融甲组",
		"desc": "电磁破盾瘫痪打断高危意图 + 生化酸蚀抵消机械抗性并吸血续航。",
	},
	{
		"pair": ["electromagnetic", "radiation"],
		"name": "超频蓄容炉",
		"desc": "电磁电荷超频回能 + 辐射反应堆存熵，快速蓄满 11–14 EP 超限终极卡。",
	},
	{
		"pair": ["pressure", "kinetic"],
		"name": "风洞穿墙流",
		"desc": "气压全排风压推波 + 动能动量叠层，最大化长距撞墙与连环击退。",
	},
	{
		"pair": ["thermal", "biochemical"],
		"name": "双蚀过载核",
		"desc": "热能高过载爆发 + 生化吸血续航，稳态驾驭 60% 临界与失控狂暴。",
	},
]

static var _v2_tex_cache: Dictionary[String, Texture2D] = {}


## Safely loads an optional v2 commercial texture under res://assets/art/v2_commercial/.
## Always guards with ResourceLoader.exists so missing Wave 2 Art Track files never error.
static func load_v2_texture_safe(rel_path: String) -> Texture2D:
	if rel_path == "":
		return null
	var full: String = rel_path if rel_path.begins_with("res://") else (V2_ART_ROOT + rel_path)
	if _v2_tex_cache.has(full):
		return _v2_tex_cache[full]
	if not ResourceLoader.exists(full):
		return null
	var tex: Texture2D = ResourceLoader.load(full) as Texture2D
	if tex != null:
		_v2_tex_cache[full] = tex
	return tex


static func clear_v2_cache() -> void:
	_v2_tex_cache.clear()


static func element_tagline(elem_id: String) -> String:
	return str(ELEMENT_TAGLINES.get(elem_id, UiTheme.element_cn(elem_id)))


static func element_short_role(elem_id: String) -> String:
	return str(ELEMENT_SHORT_ROLES.get(elem_id, ""))


static func describe_triad_resonance(elements: Array[String]) -> String:
	if elements.is_empty():
		return "请选择 1–3 种已解锁元素以激活三元共鸣链路。"
	var matched: Array[String] = []
	for syn: Dictionary in TRIAD_SYNERGY_HINTS:
		var pair: Array = syn.get("pair", []) as Array
		if pair.size() == 2 and elements.has(str(pair[0])) and elements.has(str(pair[1])):
			matched.append("【%s】%s" % [str(syn["name"]), str(syn["desc"])])
	if not matched.is_empty():
		return matched[0]
	var names: Array[String] = []
	for el: String in elements:
		names.append(UiTheme.element_cn(el))
	return "【三元相位矩阵】%s 自由轮转切态，连续触发相变红利并协同蓄容。" % " × ".join(names)


## Beveled metallic titanium-glass panel StyleBoxFlat with layered top/bottom catchlights.
static func make_beveled_panel(
	accent: Color = COL_GOLD_CORE,
	alpha: float = 0.92,
	radius: int = 8,
	pad_h: int = 12,
	pad_v: int = 10
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(COL_OBSIDIAN.r, COL_OBSIDIAN.g, COL_OBSIDIAN.b, alpha)
	sb.border_color = accent
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(radius)
	sb.corner_detail = 2
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.62)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0.0, 4.0)
	return sb


static func make_glass_card(
	accent: Color = COL_CYAN_DIM,
	bg_tint: Color = COL_TITANIUM,
	alpha: float = 0.88,
	radius: int = 7,
	pad_h: int = 10,
	pad_v: int = 8
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(bg_tint.r, bg_tint.g, bg_tint.b, alpha)
	sb.border_color = accent
	sb.border_width_left = 2
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(radius)
	sb.corner_detail = 2
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.44)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0.0, 2.0)
	return sb


static func make_badge_pill(bg: Color, border: Color, pad_h: int = 8, pad_v: int = 2) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(6)
	sb.corner_detail = 2
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	return sb


static func style_cta_button(btn: Button, primary_col: Color = COL_GOLD_CORE, fill_col: Color = Color("#134B4E")) -> void:
	if btn == null:
		return
	var normal_sb: StyleBoxFlat = make_glass_card(primary_col, fill_col, 0.96, 8, 16, 8)
	normal_sb.border_width_top = 2
	normal_sb.border_width_bottom = 3
	var hover_sb: StyleBoxFlat = make_glass_card(primary_col.lightened(0.24), fill_col.lightened(0.14), 0.98, 8, 16, 8)
	hover_sb.border_width_top = 2
	hover_sb.border_width_bottom = 3
	hover_sb.shadow_color = Color(primary_col.r, primary_col.g, primary_col.b, 0.32)
	hover_sb.shadow_size = 10
	var press_sb: StyleBoxFlat = make_glass_card(COL_GOLD_BRIGHT, fill_col.lightened(0.22), 1.0, 8, 16, 8)
	var dis_sb: StyleBoxFlat = make_glass_card(Color("#36414B"), Color("#0B1319"), 0.82, 8, 16, 8)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", press_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)
	btn.add_theme_stylebox_override("disabled", dis_sb)
	btn.add_theme_font_override("font", UiTheme.get_ui_font_bold())
	btn.add_theme_color_override("font_color", Color("#FFF9EB"))
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_disabled_color", Color("#6C7A86"))


static func style_tab_button(btn: Button, active: bool, accent: Color = COL_GOLD_CORE) -> void:
	if btn == null:
		return
	var bg: Color = Color(accent.r * 0.24, accent.g * 0.22, accent.b * 0.16, 0.96) if active else Color(0.05, 0.11, 0.15, 0.90)
	var bd: Color = accent.lightened(0.18) if active else Color(0.32, 0.40, 0.46, 0.72)
	var sb_n: StyleBoxFlat = make_glass_card(bd, bg, 0.96, 6, 10, 5)
	var sb_h: StyleBoxFlat = make_glass_card(accent.lightened(0.28), bg.lightened(0.08), 0.98, 6, 10, 5)
	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_stylebox_override("focus", sb_h)
	btn.add_theme_font_override("font", UiTheme.get_ui_font_bold() if active else UiTheme.get_ui_font())
	var tc: Color = Color("#FFF9EB") if active else COL_TEXT_SECONDARY
	btn.add_theme_color_override("font_color", tc)
	btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
	btn.add_theme_color_override("font_pressed_color", Color("#FFFFFF"))


static func apply_specular_bar_styles(bar: ProgressBar, fill_col: Color, border_col: Color = COL_GOLD_DIM) -> void:
	if bar == null:
		return
	var bg_sb: StyleBoxFlat = StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.03, 0.06, 0.09, 0.95)
	bg_sb.border_color = border_col
	bg_sb.set_border_width_all(1)
	bg_sb.set_corner_radius_all(4)
	var fill_sb: StyleBoxFlat = StyleBoxFlat.new()
	fill_sb.bg_color = fill_col
	fill_sb.border_color = fill_col.lightened(0.32)
	fill_sb.border_width_top = 2
	fill_sb.border_width_bottom = 1
	fill_sb.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg_sb)
	bar.add_theme_stylebox_override("fill", fill_sb)


## Safely draws a filled polygon with deduplication, area validation, and triangulation guard
## so Metal/Vulkan never logs "Invalid polygon data, triangulation failed.".
static func safe_draw_polygon(
	canvas: CanvasItem,
	pts: PackedVector2Array,
	color: Color
) -> bool:
	return safe_draw_polygon_colors(canvas, pts, PackedColorArray([color]))


static func safe_draw_polygon_colors(
	canvas: CanvasItem,
	pts: PackedVector2Array,
	colors: PackedColorArray
) -> bool:
	if canvas == null or pts.size() < 3 or colors.is_empty():
		return false
	var clean: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in pts:
		if not is_finite(pt.x) or not is_finite(pt.y):
			continue
		if clean.is_empty() or clean[clean.size() - 1].distance_squared_to(pt) >= 0.25:
			clean.append(pt)
	while clean.size() >= 2 and clean[0].distance_squared_to(clean[clean.size() - 1]) < 0.25:
		clean.remove_at(clean.size() - 1)
	if clean.size() < 3:
		return false
	var area2: float = 0.0
	for i: int in range(clean.size()):
		var a: Vector2 = clean[i]
		var b: Vector2 = clean[(i + 1) % clean.size()]
		area2 += a.x * b.y - b.x * a.y
	if absf(area2) < 2.0:
		return false
	var base_col: Color = colors[0]
	var tris: PackedInt32Array = Geometry2D.triangulate_polygon(clean)
	if not tris.is_empty():
		if colors.size() == clean.size():
			canvas.draw_polygon(clean, colors)
		else:
			canvas.draw_colored_polygon(clean, base_col)
		return true
	# Fallback for self-intersecting polygons: triangle fan from centroid, then polyline
	var centroid: Vector2 = Vector2.ZERO
	for p: Vector2 in clean:
		centroid += p
	centroid /= float(clean.size())
	var drew_fan: bool = false
	for i: int in range(clean.size()):
		var tri: PackedVector2Array = PackedVector2Array([centroid, clean[i], clean[(i + 1) % clean.size()]])
		var ta2: float = (tri[1].x - tri[0].x) * (tri[2].y - tri[0].y) - (tri[2].x - tri[0].x) * (tri[1].y - tri[0].y)
		if absf(ta2) >= 2.0 and not Geometry2D.triangulate_polygon(tri).is_empty():
			canvas.draw_colored_polygon(tri, base_col)
			drew_fan = true
	if not drew_fan:
		var closed: PackedVector2Array = clean.duplicate()
		closed.append(clean[0])
		canvas.draw_polyline(closed, base_col, 2.0, true)
	return drew_fan


## Draws an octagonal chamfered obsidian-titanium holographic frame with corner L-brackets,
## brass micro-rivets, top specular hairline, and optional subtle scanlines.
static func draw_chamfered_frame(
	canvas: CanvasItem,
	rect: Rect2,
	accent: Color = COL_GOLD_CORE,
	bg: Color = Color(0.035, 0.082, 0.112, 0.92),
	chamfer: float = 10.0,
	show_rivets: bool = true,
	show_scanlines: bool = false,
	anim_t: float = 0.0
) -> void:
	if rect.size.x < 6.0 or rect.size.y < 6.0:
		return
	var c: float = minf(chamfer, minf(rect.size.x, rect.size.y) * 0.25)
	var x0: float = rect.position.x
	var y0: float = rect.position.y
	var x1: float = rect.end.x
	var y1: float = rect.end.y
	var poly: PackedVector2Array = PackedVector2Array([
		Vector2(x0 + c, y0),
		Vector2(x1 - c, y0),
		Vector2(x1, y0 + c),
		Vector2(x1, y1 - c),
		Vector2(x1 - c, y1),
		Vector2(x0 + c, y1),
		Vector2(x0, y1 - c),
		Vector2(x0, y0 + c),
	])
	# Drop shadow
	var shadow_poly: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in poly:
		shadow_poly.append(pt + Vector2(0.0, 3.0))
	safe_draw_polygon(canvas, shadow_poly, Color(0.0, 0.0, 0.0, 0.45))

	# Main obsidian-titanium body
	safe_draw_polygon(canvas, poly, bg)

	# Upper metallic catchlight strip
	var top_band_h: float = clampf(rect.size.y * 0.20, 6.0, 26.0)
	if top_band_h > c + 1.5:
		var sheen_poly: PackedVector2Array = PackedVector2Array([
			Vector2(x0 + c, y0 + 1.0),
			Vector2(x1 - c, y0 + 1.0),
			Vector2(x1 - 1.0, y0 + c),
			Vector2(x1 - 1.0, y0 + top_band_h),
			Vector2(x0 + 1.0, y0 + top_band_h),
			Vector2(x0 + 1.0, y0 + c),
		])
		safe_draw_polygon(canvas, sheen_poly, Color(accent.r * 0.32 + 0.14, accent.g * 0.34 + 0.18, accent.b * 0.36 + 0.20, 0.10))

	# Optional subtle holographic scanlines
	if show_scanlines and rect.size.y >= 32.0:
		var step: float = 6.0
		var phase_y: float = fmod(anim_t * 14.0, step)
		var sy: float = y0 + c + phase_y
		while sy < y1 - c:
			canvas.draw_line(Vector2(x0 + 3.0, sy), Vector2(x1 - 3.0, sy), Color(COL_CYAN_HOLO.r, COL_CYAN_HOLO.g, COL_CYAN_HOLO.b, 0.032), 1.0)
			sy += step

	# Outer chamfered rim + inner hairline glow
	var outline: PackedVector2Array = poly.duplicate()
	outline.append(poly[0])
	canvas.draw_polyline(outline, Color(accent.r, accent.g, accent.b, 0.82), 1.6, true)

	var inset: float = 3.0
	var ci: float = maxf(2.0, c - 2.0)
	var inner: PackedVector2Array = PackedVector2Array([
		Vector2(x0 + inset + ci, y0 + inset),
		Vector2(x1 - inset - ci, y0 + inset),
		Vector2(x1 - inset, y0 + inset + ci),
		Vector2(x1 - inset, y1 - inset - ci),
		Vector2(x1 - inset - ci, y1 - inset),
		Vector2(x0 + inset + ci, y1 - inset),
		Vector2(x0 + inset, y1 - inset - ci),
		Vector2(x0 + inset, y0 + inset + ci),
		Vector2(x0 + inset + ci, y0 + inset),
	])
	canvas.draw_polyline(inner, Color(accent.r, accent.g, accent.b, 0.22), 1.0, true)

	# Precision Corner L-brackets
	var b_len: float = clampf(c * 1.45, 7.0, 18.0)
	var b_col: Color = accent.lerp(Color.WHITE, 0.30)
	# Top-left chamfer accent
	canvas.draw_line(Vector2(x0 + c, y0), Vector2(x0 + c + b_len, y0), b_col, 2.2, true)
	canvas.draw_line(Vector2(x0, y0 + c), Vector2(x0 + c, y0), b_col, 2.2, true)
	# Top-right chamfer accent
	canvas.draw_line(Vector2(x1 - c - b_len, y0), Vector2(x1 - c, y0), b_col, 2.2, true)
	canvas.draw_line(Vector2(x1 - c, y0), Vector2(x1, y0 + c), b_col, 2.2, true)
	# Bottom-left & bottom-right chamfer accents
	canvas.draw_line(Vector2(x0, y1 - c), Vector2(x0 + c, y1), b_col, 2.0, true)
	canvas.draw_line(Vector2(x1 - c, y1), Vector2(x1, y1 - c), b_col, 2.0, true)

	if show_rivets:
		var r_col: Color = COL_GOLD_BRIGHT
		var r_off: float = c + 4.5
		if rect.size.x > r_off * 2.4 and rect.size.y > 24.0:
			canvas.draw_circle(Vector2(x0 + r_off, y0 + 5.0), 1.4, r_col)
			canvas.draw_circle(Vector2(x1 - r_off, y0 + 5.0), 1.4, r_col)
			canvas.draw_circle(Vector2(x0 + r_off, y1 - 5.0), 1.4, r_col)
			canvas.draw_circle(Vector2(x1 - r_off, y1 - 5.0), 1.4, r_col)


## Draws a brushed-titanium + holographic astrolabe backdrop when a painted v2 backdrop
## texture is not yet merged (ensures zero flat solid ColorRect backgrounds).
static func draw_holo_astrolabe_bg(
	canvas: CanvasItem,
	rect: Rect2,
	accent: Color = COL_GOLD_CORE,
	anim_t: float = 0.0
) -> void:
	var w: float = rect.size.x
	var h: float = rect.size.y
	var c: Vector2 = rect.position + rect.size * 0.5

	# Deep obsidian base
	canvas.draw_rect(rect, COL_OBSIDIAN_DEEP)

	# Layered vertical titanium-slate gradient bands (smooth procedural shading)
	var bands: int = 12
	for i: int in range(bands):
		var u0: float = float(i) / float(bands)
		var u1: float = float(i + 1) / float(bands)
		var mid_glow: float = 1.0 - absf((u0 + u1) * 0.5 - 0.45) * 1.45
		var bc: Color = Color(
			lerpf(0.022, 0.055, clampf(mid_glow, 0.0, 1.0)),
			lerpf(0.048, 0.105, clampf(mid_glow, 0.0, 1.0)),
			lerpf(0.072, 0.145, clampf(mid_glow, 0.0, 1.0)),
			1.0
		)
		canvas.draw_rect(Rect2(rect.position.x, rect.position.y + h * u0, w, h * (u1 - u0) + 1.0), bc)

	# Subtle tactical coordinate grid
	var grid_col: Color = Color(COL_CYAN_HOLO.r, COL_CYAN_HOLO.g, COL_CYAN_HOLO.b, 0.048)
	var step_x: float = 64.0
	var gx: float = fmod(rect.position.x, step_x)
	while gx < w:
		canvas.draw_line(Vector2(rect.position.x + gx, rect.position.y), Vector2(rect.position.x + gx, rect.end.y), grid_col, 1.0)
		gx += step_x
	var gy: float = 0.0
	while gy < h:
		canvas.draw_line(Vector2(rect.position.x, rect.position.y + gy), Vector2(rect.end.x, rect.position.y + gy), grid_col, 1.0)
		gy += step_x

	# Holographic celestial astrolabe rings centered in the war-room
	var r_outer: float = minf(w, h) * 0.44
	var r_mid: float = r_outer * 0.72
	var r_inner: float = r_outer * 0.42
	canvas.draw_circle(c, r_outer * 0.85, Color(accent.r, accent.g, accent.b, 0.035))
	canvas.draw_circle(c, r_mid * 0.65, Color(COL_CYAN_HOLO.r, COL_CYAN_HOLO.g, COL_CYAN_HOLO.b, 0.045))
	canvas.draw_arc(c, r_outer, 0.0, TAU, 72, Color(accent.r, accent.g, accent.b, 0.16), 1.4, true)
	canvas.draw_arc(c, r_mid, anim_t * 0.12, anim_t * 0.12 + TAU * 0.78, 56, Color(COL_CYAN_HOLO.r, COL_CYAN_HOLO.g, COL_CYAN_HOLO.b, 0.20), 1.5, true)
	canvas.draw_arc(c, r_inner, -anim_t * 0.22, -anim_t * 0.22 + TAU * 0.64, 42, Color(accent.r, accent.g, accent.b, 0.24), 1.8, true)

	# Degree ticks around outer astrolabe
	for ti: int in range(24):
		var a: float = float(ti) * TAU / 24.0 + anim_t * 0.04
		var major: bool = (ti % 3 == 0)
		var p0: Vector2 = c + Vector2(cos(a), sin(a)) * (r_outer - (12.0 if major else 5.0))
		var p1: Vector2 = c + Vector2(cos(a), sin(a)) * (r_outer + (4.0 if major else 1.0))
		canvas.draw_line(p0, p1, Color(accent.r, accent.g, accent.b, 0.30 if major else 0.14), 1.6 if major else 1.0, true)

	# Soft radial corner framing lines
	canvas.draw_line(rect.position + Vector2(24.0, 24.0), rect.position + Vector2(120.0, 24.0), Color(accent.r, accent.g, accent.b, 0.36), 1.5)
	canvas.draw_line(rect.position + Vector2(24.0, 24.0), rect.position + Vector2(24.0, 84.0), Color(accent.r, accent.g, accent.b, 0.36), 1.5)
	canvas.draw_line(Vector2(rect.end.x - 120.0, rect.position.y + 24.0), Vector2(rect.end.x - 24.0, rect.position.y + 24.0), Color(accent.r, accent.g, accent.b, 0.36), 1.5)
	canvas.draw_line(Vector2(rect.end.x - 24.0, rect.position.y + 24.0), Vector2(rect.end.x - 24.0, rect.position.y + 84.0), Color(accent.r, accent.g, accent.b, 0.36), 1.5)


## Draws an ornate crystalline cost gem (pulsing golden-violet Overcap halo for 11-14 EP cards).
static func draw_cost_orb(
	canvas: CanvasItem,
	center: Vector2,
	radius: float,
	is_overcap: bool,
	can_afford: bool,
	discounted: bool,
	anim_t: float = 0.0
) -> void:
	var sides: int = 8 if is_overcap else 6
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(sides):
		var a: float = float(i) * TAU / float(sides) - PI * 0.5
		pts.append(center + Vector2(cos(a) * radius, sin(a) * radius))
	if is_overcap:
		var pulse: float = 0.65 + 0.35 * sin(anim_t * 5.4)
		canvas.draw_circle(center, radius * (1.38 + 0.10 * pulse), Color(COL_OVERCAP_VIOLET.r, COL_OVERCAP_VIOLET.g, COL_OVERCAP_VIOLET.b, 0.30 * pulse))
		canvas.draw_arc(center, radius * 1.24, anim_t * 1.8, anim_t * 1.8 + PI * 1.35, 24, Color(COL_OVERCAP_GOLD.r, COL_OVERCAP_GOLD.g, COL_OVERCAP_GOLD.b, 0.85 * pulse), 2.0, true)
		safe_draw_polygon(canvas, pts, Color(0.20, 0.07, 0.34, 0.96))
	else:
		var fill: Color = Color(0.06, 0.16, 0.20, 0.95) if can_afford else Color(0.18, 0.07, 0.09, 0.95)
		safe_draw_polygon(canvas, pts, fill)
	var rim: Color = COL_OVERCAP_GOLD if is_overcap else (COL_EMERALD if discounted else (COL_GOLD_CORE if can_afford else COL_CRIMSON))
	var closed: PackedVector2Array = pts.duplicate()
	closed.append(pts[0])
	canvas.draw_polyline(closed, rim, 2.2 if is_overcap else 1.6, true)


## Draws an elemental crest medallion with ArtRegistry icon or bespoke vector emblem fallback.
static func draw_element_crest(
	canvas: CanvasItem,
	center: Vector2,
	radius: float,
	elem_id: String,
	active: bool = true,
	locked: bool = false,
	anim_t: float = 0.0
) -> void:
	var col: Color = UiTheme.element_color(elem_id)
	var ring_col: Color = Color("#46505A") if locked else (col.lerp(Color.WHITE, 0.25) if active else col)
	canvas.draw_circle(center, radius + 2.0, Color(0.02, 0.05, 0.08, 0.92))
	canvas.draw_circle(center, radius, Color(col.r * 0.18, col.g * 0.18, col.b * 0.20, 0.92 if not locked else 0.45))
	if active and not locked:
		var pulse: float = 0.68 + 0.32 * sin(anim_t * 4.2)
		canvas.draw_arc(center, radius + 3.2, anim_t * 0.9, anim_t * 0.9 + PI * 1.4, 24, Color(col.r, col.g, col.b, 0.55 * pulse), 1.8, true)
	canvas.draw_arc(center, radius, 0.0, TAU, 24, ring_col, 2.0 if active else 1.4, true)
	var tex: Texture2D = ArtRegistry.get_element_icon(elem_id)
	if tex != null:
		var isz: float = radius * 1.42
		var mod: Color = Color(0.42, 0.44, 0.48, 0.55) if locked else (Color(1.12, 1.12, 1.12, 1.0) if active else Color.WHITE)
		canvas.draw_texture_rect(tex, Rect2(center - Vector2(isz * 0.5, isz * 0.5), Vector2(isz, isz)), false, mod)
	else:
		canvas.draw_circle(center, radius * 0.42, ring_col)


## Returns the 4 outer corner L-bracket bounding rects in `host` local coordinates.
static func get_beveled_chrome_corner_rects(host: Control) -> Array[Rect2]:
	if host == null:
		return []
	var sz: Vector2 = host.size
	var inset: float = float(host.get_meta("chrome_inset", 3.5))
	var arm: float = float(host.get_meta("chrome_arm", 9.0))
	var x0: float = inset
	var y0: float = inset
	var x1: float = maxf(inset, sz.x - inset)
	var y1: float = maxf(inset, sz.y - inset)
	return [
		Rect2(x0, y0, arm, arm),
		Rect2(x1 - arm, y0, arm, arm),
		Rect2(x0, y1 - arm, arm, arm),
		Rect2(x1 - arm, y1 - arm, arm, arm),
	]


## Attaches a lightweight non-blocking chamfered chrome border directly onto `host`
## (drawn on `host.draw` in outer panel coordinates so PanelContainer content_margin NEVER
## shrinks corner L-brackets inward onto header labels!).
static func attach_beveled_chrome(
	host: Control,
	accent: Color = COL_GOLD_CORE,
	chamfer: float = 9.0,
	show_rivets: bool = true
) -> Control:
	if host == null:
		return null
	var inset: float = 3.5
	var arm_len: float = clampf(chamfer, 6.0, 9.0)
	host.set_meta("chrome_accent", accent)
	host.set_meta("chrome_chamfer", chamfer)
	host.set_meta("chrome_rivets", show_rivets)
	host.set_meta("chrome_inset", inset)
	host.set_meta("chrome_arm", arm_len)
	if not bool(host.get_meta("chrome_bound", false)):
		host.set_meta("chrome_bound", true)
		host.draw.connect(func() -> void:
			var r: Rect2 = Rect2(Vector2.ZERO, host.size)
			if r.size.x < 18.0 or r.size.y < 18.0:
				return
			var ac: Color = host.get_meta("chrome_accent", COL_GOLD_CORE) as Color
			var ins: float = float(host.get_meta("chrome_inset", 3.5))
			var b_len: float = float(host.get_meta("chrome_arm", 9.0))
			var rv: bool = bool(host.get_meta("chrome_rivets", true))
			var hi: Color = ac.lerp(Color.WHITE, 0.30)
			var x0: float = ins
			var y0: float = ins
			var x1: float = r.size.x - ins
			var y1: float = r.size.y - ins
			# Top specular hairline
			host.draw_line(Vector2(x0 + b_len + 2.0, y0), Vector2(x1 - b_len - 2.0, y0), Color(hi.r, hi.g, hi.b, 0.42), 1.3, true)
			# Outer corner L-brackets (cleanly outside >=22px H / >=14px V content margins)
			host.draw_line(Vector2(x0, y0 + b_len), Vector2(x0, y0), hi, 2.0)
			host.draw_line(Vector2(x0, y0), Vector2(x0 + b_len, y0), hi, 2.0)
			host.draw_line(Vector2(x1 - b_len, y0), Vector2(x1, y0), hi, 2.0)
			host.draw_line(Vector2(x1, y0), Vector2(x1, y0 + b_len), hi, 2.0)
			host.draw_line(Vector2(x0, y1 - b_len), Vector2(x0, y1), hi, 2.0)
			host.draw_line(Vector2(x0, y1), Vector2(x0 + b_len, y1), hi, 2.0)
			host.draw_line(Vector2(x1 - b_len, y1), Vector2(x1, y1), hi, 2.0)
			host.draw_line(Vector2(x1, y1 - b_len), Vector2(x1, y1), hi, 2.0)
			if rv and r.size.x >= 48.0 and r.size.y >= 28.0:
				var rc: Color = Color(COL_GOLD_BRIGHT.r, COL_GOLD_BRIGHT.g, COL_GOLD_BRIGHT.b, 0.72)
				host.draw_circle(Vector2(x0 + 4.0, y0 + 4.0), 1.1, rc)
				host.draw_circle(Vector2(x1 - 4.0, y0 + 4.0), 1.1, rc)
				host.draw_circle(Vector2(x0 + 4.0, y1 - 4.0), 1.1, rc)
				host.draw_circle(Vector2(x1 - 4.0, y1 - 4.0), 1.1, rc)
		)
	host.queue_redraw()
	return host
