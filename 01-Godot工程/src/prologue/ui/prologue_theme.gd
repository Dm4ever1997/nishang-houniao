class_name PrologueTheme
extends RefCounted

# Night City v0.7 palette: Zaun-like deep teal / cold blue-black + brushed brass.
# Teal replaces the old mid-blue UI surfaces; gold stays the emphasis/heading colour,
# danger red and amber are preserved. Archive paper panels keep their own warm texture.
const COL_NAVY_DEEP: Color = Color("#071A1C")
const COL_NAVY_MID: Color = Color("#0B2427")
const COL_NAVY_CARD: Color = Color("#10363A")
const COL_NAVY_HOVER: Color = Color("#17494C")
const COL_GOLD: Color = Color("#D4A853")
const COL_GOLD_BRIGHT: Color = Color("#F0C975")
const COL_GOLD_DIM: Color = Color("#6E5A36")
const COL_TEXT: Color = Color("#EDF2F7")
const COL_TEXT_WARM: Color = Color("#F8F1E1")
const COL_MUTED: Color = Color("#9DB5B2")
const COL_CYAN: Color = Color("#55C7B8")
const COL_TEAL_DEEP: Color = Color("#0B2A2E")
const COL_TEAL_CARD: Color = Color("#10363A")
const COL_TEAL_HOVER: Color = Color("#17494C")
const COL_TEAL_LINE: Color = Color("#2E8F86")
const COL_AMBER: Color = Color("#F59E0B")
const COL_RED: Color = Color("#E06C75")
const COL_GREEN: Color = Color("#34D399")
const COL_CRT_BG: Color = Color("#061411")
const COL_CRT_TEXT: Color = Color("#5CE6A0")
const COL_CRT_BORDER: Color = Color("#2FA676")

# Wave 2 commercial map icons (128x128 RGBA with mipmaps)
const MAP_ICON_PATHS: Dictionary = {
	"player": "res://assets/icons/map_player.png",
	"objective": "res://assets/icons/map_quest.png",
	"quest": "res://assets/icons/map_quest.png",
	"portal_open": "res://assets/icons/map_door.png",
	"portal_locked": "res://assets/icons/map_door.png",
	"door": "res://assets/icons/map_door.png",
	"elevator": "res://assets/icons/map_elevator.png",
	"k7": "res://assets/icons/map_k7.png",
	"clue": "res://assets/icons/map_clue.png",
	"puzzle": "res://assets/icons/map_clue.png",
	"battle_optional": "res://assets/icons/map_battle.png",
	"battle": "res://assets/icons/map_battle.png",
	"shop": "res://assets/icons/map_shop.png",
}

static var _tex_cache: Dictionary[String, Texture2D] = {}


static func load_tex_optional(rel_path: String) -> Texture2D:
	var full: String = rel_path if rel_path.begins_with("res://") else ("res://assets/prologue/" + rel_path)
	if _tex_cache.has(full):
		return _tex_cache[full]
	if not ResourceLoader.exists(full):
		return null
	return load_tex(rel_path)


static func load_map_icon(slot_key: String) -> Texture2D:
	var rel: String = str(MAP_ICON_PATHS.get(slot_key, ""))
	if rel == "":
		return null
	return load_tex_optional(rel)


static func load_branding(file_name: String) -> Texture2D:
	if file_name == "":
		return null
	return load_tex_optional("res://assets/branding/" + file_name)


static func load_tex(rel_path: String) -> Texture2D:
	var full: String = rel_path if rel_path.begins_with("res://") else ("res://assets/prologue/" + rel_path)
	if _tex_cache.has(full):
		return _tex_cache[full]
	var tex: Texture2D = null
	if ResourceLoader.exists(full):
		tex = ResourceLoader.load(full) as Texture2D
	if tex != null:
		_tex_cache[full] = tex
	return tex


static func load_portrait(portrait_id: String) -> Texture2D:
	if portrait_id == "":
		return null
	return load_tex_optional("portraits/%s.png" % portrait_id)


static func load_avatar(avatar_id: String) -> Texture2D:
	if avatar_id == "":
		return null
	return load_tex("avatars/%s.png" % avatar_id)


static func load_sprite(sprite_file: String) -> Texture2D:
	if sprite_file == "":
		return null
	return load_tex("sprites/%s" % sprite_file)


static func load_prop(prop_file: String) -> Texture2D:
	if prop_file == "":
		return null
	return load_tex("props/%s" % prop_file)


static func load_icon(icon_name: String) -> Texture2D:
	if icon_name == "":
		return null
	return load_tex("icons/%s.png" % icon_name)


static func clear_cache() -> void:
	_tex_cache.clear()
	V2MetaUiChrome.clear_chrome_cache()


# 深色旧纸 / 旧档案底纹面板（对话、线索板、地图等共用）
# 512x512 无缝纸纹 + 9-slice（黄铜细边 + 四角铆钉）。传入 pad_h / pad_v 可控制内容边距。
static func make_paper_panel(
	pad_h: int = 20,
	pad_v: int = 14,
	tint: Color = Color(1.0, 1.0, 1.0, 1.0),
	margin: int = 64
) -> StyleBoxTexture:
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = load_tex("ui/dialogue_paper.png")
	sb.texture_margin_left = float(margin)
	sb.texture_margin_right = float(margin)
	sb.texture_margin_top = float(margin)
	sb.texture_margin_bottom = float(margin)
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.modulate_color = tint
	return sb


static func make_panel(
	bg: Color = Color(0.030, 0.056, 0.102, 0.86),
	border: Color = COL_GOLD,
	border_w: int = 2,
	radius: int = 12,
	pad_h: int = 14,
	pad_v: int = 10
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.border_width_top = maxi(border_w, 2)
	sb.border_width_bottom = maxi(border_w, 2)
	# 45-degree asymmetric chamfered corners (corner_detail = 1)
	sb.corner_radius_top_left = maxi(radius, 12)
	sb.corner_radius_top_right = mini(radius, 5)
	sb.corner_radius_bottom_right = maxi(radius, 14)
	sb.corner_radius_bottom_left = mini(radius, 5)
	sb.corner_detail = 1
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	sb.shadow_color = Color(0.01, 0.02, 0.05, 0.62)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0.0, 3.0)
	return sb


static func make_button(
	bg: Color,
	border: Color,
	radius: int = 9,
	pad_h: int = 14,
	pad_v: int = 8
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.corner_radius_top_left = maxi(radius, 8)
	sb.corner_radius_top_right = mini(radius, 4)
	sb.corner_radius_bottom_right = maxi(radius, 9)
	sb.corner_radius_bottom_left = mini(radius, 4)
	sb.corner_detail = 1
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	return sb


static func make_pill(bg: Color, border: Color, pad_h: int = 10, pad_v: int = 4) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.border_width_left = 2
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 3
	sb.corner_radius_bottom_right = 8
	sb.corner_radius_bottom_left = 3
	sb.corner_detail = 1
	sb.content_margin_left = float(pad_h)
	sb.content_margin_right = float(pad_h)
	sb.content_margin_top = float(pad_v)
	sb.content_margin_bottom = float(pad_v)
	return sb


static func build_theme() -> Theme:
	var th: Theme = Theme.new()
	var body_f: Font = V2MetaUiChrome.get_cyber_body_font()
	var disp_f: Font = V2MetaUiChrome.get_cyber_display_font()
	th.default_font = body_f
	th.default_font_size = 16
	th.set_font("font", "Button", disp_f)
	th.set_font("font", "Label", body_f)
	th.set_font("font", "LineEdit", body_f)

	th.set_color("font_color", "Label", COL_TEXT)
	th.set_color("font_outline_color", "Label", V2MetaUiChrome.COL_INK_DEEP)
	th.set_constant("outline_size", "Label", 2)
	th.set_color("font_shadow_color", "Label", Color(0.0, 0.0, 0.0, 0.55))
	th.set_constant("shadow_offset_y", "Label", 1)

	th.set_color("font_color", "Button", COL_TEXT_WARM)
	th.set_color("font_hover_color", "Button", Color("#FFFFFF"))
	th.set_color("font_pressed_color", "Button", V2MetaUiChrome.COL_ENTROPY_GOLD)
	th.set_color("font_focus_color", "Button", V2MetaUiChrome.COL_CYBER_CYAN)
	th.set_color("font_disabled_color", "Button", Color("#5B6E82"))
	th.set_color("font_outline_color", "Button", V2MetaUiChrome.COL_INK_DEEP)
	th.set_constant("outline_size", "Button", 3)

	th.set_stylebox("panel", "PanelContainer", make_panel())
	th.set_stylebox("normal", "Button", make_button(Color(0.042, 0.090, 0.148, 0.92), Color("#2D6E8A")))
	th.set_stylebox("hover", "Button", make_button(Color(0.068, 0.145, 0.220, 0.96), V2MetaUiChrome.COL_CYBER_CYAN))
	th.set_stylebox("pressed", "Button", make_button(Color(0.18, 0.13, 0.05, 0.96), V2MetaUiChrome.COL_ENTROPY_GOLD))
	th.set_stylebox("focus", "Button", make_button(Color(0.068, 0.145, 0.220, 0.96), V2MetaUiChrome.COL_CYBER_CYAN))
	th.set_stylebox("disabled", "Button", make_button(Color(0.028, 0.044, 0.068, 0.80), Color("#2B384A")))

	var le_normal: StyleBoxFlat = make_button(Color(0.022, 0.048, 0.088, 0.94), Color("#2D5678"), 8, 12, 8)
	var le_focus: StyleBoxFlat = make_button(Color(0.036, 0.082, 0.138, 0.98), V2MetaUiChrome.COL_CYBER_CYAN, 8, 12, 8)
	th.set_stylebox("normal", "LineEdit", le_normal)
	th.set_stylebox("focus", "LineEdit", le_focus)
	th.set_color("font_color", "LineEdit", COL_TEXT_WARM)
	th.set_color("font_placeholder_color", "LineEdit", COL_MUTED)
	th.set_color("caret_color", "LineEdit", V2MetaUiChrome.COL_CYBER_CYAN)

	var sb_track: StyleBoxFlat = make_button(Color(0.024, 0.048, 0.082, 0.95), Color("#2D5678"), 4, 2, 2)
	var sb_fill: StyleBoxFlat = make_button(V2MetaUiChrome.COL_CYBER_CYAN, V2MetaUiChrome.COL_ENTROPY_GOLD, 4, 2, 2)
	th.set_stylebox("slider", "HSlider", sb_track)
	th.set_stylebox("grabber_area", "HSlider", sb_fill)
	th.set_stylebox("grabber_area_highlight", "HSlider", sb_fill)
	return th


static func style_primary_button(btn: Button) -> void:
	V2MetaUiChrome.style_cyber_button(
		btn,
		V2MetaUiChrome.COL_ENTROPY_GOLD,
		V2MetaUiChrome.COL_CYBER_CYAN,
		Color(0.055, 0.130, 0.185, 0.94),
		16, 8, 11.0, 13.0, true
	)


static func style_danger_button(btn: Button) -> void:
	V2MetaUiChrome.style_cyber_button(
		btn,
		V2MetaUiChrome.COL_CRIMSON_NEON,
		Color("#FF9CB2"),
		Color(0.22, 0.06, 0.11, 0.94),
		14, 8, 10.0, 11.0, false
	)
	btn.add_theme_color_override("font_color", Color("#FFE8EE"))
