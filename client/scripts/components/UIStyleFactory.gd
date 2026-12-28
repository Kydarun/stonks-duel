class_name UIStyleFactory
extends RefCounted

const FONT_PIXEL_PATH := "res://assets/fonts/PressStart2P-Regular.ttf"
const FONT_MONO_PATH := "res://assets/fonts/JetBrainsMono-Regular.ttf"

const COL_VOID := Color("#070A12")
const COL_PANEL := Color("#101724")
const COL_PANEL_DEEP := Color("#0A101C")
const COL_PANEL_SLATE := Color("#1B2638")
const COL_DOCK := Color("#1E2836")
const COL_BORDER_SLATE := Color("#3E5066")
const COL_BORDER_DIM := Color("#233044")
const COL_CYAN := Color("#00F0FF")
const COL_CYAN_MID := Color("#00BFD8")
const COL_MAGENTA := Color("#F038B8")
const COL_GREEN := Color("#00E676")
const COL_GREEN_DARK := Color("#083322")
const COL_RED := Color("#FF2A55")
const COL_RED_DARK := Color("#38121E")
const COL_GOLD := Color("#FFC93C")
const COL_GOLD_DARK := Color("#33230A")
const COL_AMBER := Color("#FFD54F")
const COL_TEXT := Color("#F4F8FF")
const COL_MUTED := Color("#8B9BB0")
const COL_DARK_TEXT := Color("#061014")

static var _font_pixel: Font = null
static var _font_mono: Font = null


static func pixel_font() -> Font:
	if _font_pixel == null:
		_font_pixel = load(FONT_PIXEL_PATH) as Font
	return _font_pixel


static func mono_font() -> Font:
	if _font_mono == null:
		_font_mono = load(FONT_MONO_PATH) as Font
	return _font_mono


static func panel_box(
	bg: Color,
	border: Color,
	border_w: int = 2,
	radius: int = 14,
	shadow_col: Color = Color(0, 0, 0, 0.5),
	shadow_size: int = 8,
	shadow_offset: Vector2 = Vector2(0, 4)
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = shadow_col
	sb.shadow_size = shadow_size
	sb.shadow_offset = shadow_offset
	sb.anti_aliasing = true
	return sb


static func glow_card(
	bg: Color,
	border: Color,
	border_w: int = 3,
	radius: int = 16,
	glow_alpha: float = 0.55,
	glow_size: int = 12
) -> StyleBoxFlat:
	var glow := Color(border.r, border.g, border.b, glow_alpha)
	return panel_box(bg, border, border_w, radius, glow, glow_size, Vector2.ZERO)


static func solid_arcade_button(
	top_col: Color,
	bottom_col: Color,
	border_col: Color,
	radius: int = 12,
	bottom_bevel: int = 6,
	glow_alpha: float = 0.35
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = top_col
	sb.border_color = border_col
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = bottom_bevel
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(bottom_col.r, bottom_col.g, bottom_col.b, glow_alpha)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 3)
	sb.anti_aliasing = true
	return sb


static func neon_outline_button(
	bg: Color,
	border: Color,
	radius: int = 10,
	bevel_bottom: int = 7,
	glow_alpha: float = 0.55
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 3
	sb.border_width_top = 3
	sb.border_width_right = 3
	sb.border_width_bottom = bevel_bottom
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(border.r, border.g, border.b, glow_alpha)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 2)
	sb.anti_aliasing = true
	return sb


static func apply_arcade_button(
	btn: Button,
	normal: StyleBoxFlat,
	pressed: StyleBoxFlat,
	hover: StyleBoxFlat,
	text_col: Color,
	font_size: int = 18,
	use_pixel_font: bool = true
) -> void:
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_focus_color", text_col)
	btn.add_theme_font_override("font", pixel_font() if use_pixel_font else mono_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func make_label(
	text: String,
	size: int,
	color: Color,
	use_pixel: bool = true,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", pixel_font() if use_pixel else mono_font())
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	return lbl


static func make_panel(style: StyleBox, pos: Vector2, sz: Vector2) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = sz
	p.add_theme_stylebox_override("panel", style)
	return p


static func format_money(value: float, show_cents: bool = true) -> String:
	var neg := value < 0.0
	var abs_val := absf(value)
	var whole := int(floor(abs_val))
	var cents := int(round((abs_val - float(whole)) * 100.0))
	if cents >= 100:
		whole += 1
		cents -= 100
	var s := str(whole)
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	var prefix := "-$" if neg else "$"
	if show_cents:
		return "%s%s.%02d" % [prefix, out, cents]
	return "%s%s" % [prefix, out]


static func format_int_commas(value: int) -> String:
	var s := str(absi(value))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	return ("-" + out) if value < 0 else out
