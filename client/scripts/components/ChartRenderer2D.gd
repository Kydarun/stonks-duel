class_name ChartRenderer2D
extends Control

@export var accent_color: Color = Color("#00F0FF")
@export var is_peeking: bool = false
@export var show_pnl_badge: bool = true
@export var pnl_text: String = "+$1,240"

var _candles: Array[Dictionary] = [
	{"o": 0.12, "c": 0.25, "h": 0.28, "l": 0.08, "v": 0.28},
	{"o": 0.25, "c": 0.34, "h": 0.38, "l": 0.22, "v": 0.35},
	{"o": 0.34, "c": 0.39, "h": 0.44, "l": 0.30, "v": 0.42},
	{"o": 0.39, "c": 0.29, "h": 0.41, "l": 0.25, "v": 0.30},
	{"o": 0.29, "c": 0.38, "h": 0.43, "l": 0.27, "v": 0.40},
	{"o": 0.38, "c": 0.30, "h": 0.40, "l": 0.26, "v": 0.24},
	{"o": 0.30, "c": 0.37, "h": 0.42, "l": 0.28, "v": 0.36},
	{"o": 0.37, "c": 0.26, "h": 0.39, "l": 0.22, "v": 0.28},
	{"o": 0.26, "c": 0.34, "h": 0.36, "l": 0.24, "v": 0.46},
	{"o": 0.34, "c": 0.45, "h": 0.50, "l": 0.31, "v": 0.55},
	{"o": 0.45, "c": 0.56, "h": 0.62, "l": 0.42, "v": 0.68},
	{"o": 0.56, "c": 0.72, "h": 0.80, "l": 0.52, "v": 0.78},
	{"o": 0.72, "c": 0.65, "h": 0.77, "l": 0.60, "v": 0.58},
	{"o": 0.65, "c": 0.74, "h": 0.79, "l": 0.61, "v": 0.52},
	{"o": 0.74, "c": 0.66, "h": 0.76, "l": 0.58, "v": 0.45},
	{"o": 0.66, "c": 0.79, "h": 0.88, "l": 0.62, "v": 0.60},
	{"o": 0.79, "c": 0.63, "h": 0.82, "l": 0.56, "v": 0.72},
	{"o": 0.63, "c": 0.58, "h": 0.68, "l": 0.52, "v": 0.48},
	{"o": 0.58, "c": 0.64, "h": 0.69, "l": 0.54, "v": 0.40},
	{"o": 0.64, "c": 0.55, "h": 0.66, "l": 0.49, "v": 0.35},
	{"o": 0.55, "c": 0.49, "h": 0.57, "l": 0.44, "v": 0.32},
	{"o": 0.49, "c": 0.45, "h": 0.52, "l": 0.40, "v": 0.44},
	{"o": 0.45, "c": 0.52, "h": 0.56, "l": 0.42, "v": 0.38},
	{"o": 0.52, "c": 0.59, "h": 0.64, "l": 0.48, "v": 0.46},
	{"o": 0.59, "c": 0.68, "h": 0.74, "l": 0.56, "v": 0.52},
	{"o": 0.68, "c": 0.77, "h": 0.84, "l": 0.64, "v": 0.62},
	{"o": 0.77, "c": 0.86, "h": 0.92, "l": 0.74, "v": 0.58},
	{"o": 0.86, "c": 0.78, "h": 0.90, "l": 0.72, "v": 0.50},
	{"o": 0.78, "c": 0.85, "h": 0.89, "l": 0.74, "v": 0.44},
	{"o": 0.85, "c": 0.79, "h": 0.88, "l": 0.70, "v": 0.38},
]

var _entry_level: float = 0.37
var _has_entry_marker: bool = false
var _entry_label_text: String = ""
var _entry_color: Color = Color("#FFD54F")
var _current_level: float = -1.0


func set_entry_marker(has_position: bool, entry_price: float, series: Array, step_count: int, is_long: bool, current_price: float, label_text: String) -> void:
	_has_entry_marker = has_position
	_entry_label_text = label_text
	if not has_position or series.is_empty():
		_current_level = -1.0
		queue_redraw()
		return
	var mn := 999999999.0
	var mx := -999999999.0
	var upto := mini(step_count, series.size())
	for i in range(upto):
		mn = minf(mn, float(series[i]))
		mx = maxf(mx, float(series[i]))
	var span := maxf(mx - mn, 0.0001)
	_entry_level = clampf((entry_price - mn) / span * 0.78 + 0.11, 0.06, 0.94)
	_current_level = clampf((current_price - mn) / span * 0.78 + 0.11, 0.06, 0.94)
	var is_profit := (current_price > entry_price) if is_long else (current_price < entry_price)
	var is_loss := (current_price < entry_price) if is_long else (current_price > entry_price)
	_entry_color = Color("#00E676") if is_profit else (Color("#FF4A6E") if is_loss else Color("#FFD54F"))
	queue_redraw()


func set_candles(candles: Array, pnl_val: float) -> void:
	_candles.clear()
	for c in candles:
		if c is Dictionary:
			_candles.append(c)
	var prefix := "+" if pnl_val >= 0.0 else ""
	pnl_text = prefix + UIStyleFactory.format_money(pnl_val, false)
	queue_redraw()


func load_from_anchors(anchors: Array, pnl_val: float) -> void:
	if anchors.size() >= 2:
		var generated: Array[Dictionary] = []
		var count := 28
		for i in range(count):
			var t := float(i) / float(count - 1)
			var seg := t * float(anchors.size() - 1)
			var idx := mini(int(floor(seg)), anchors.size() - 2)
			var frac := seg - float(idx)
			var smooth := (1.0 - cos(frac * PI)) * 0.5
			var base := lerpf(float(anchors[idx]), float(anchors[idx + 1]), smooth)
			var jitter := sin(float(i) * 2.15) * 0.06
			var o := clampf(base - jitter * 0.5, 0.08, 0.90)
			var c := clampf(base + jitter * 0.7, 0.08, 0.92)
			var h := clampf(maxf(o, c) + absf(cos(float(i) * 1.7)) * 0.07, 0.1, 0.96)
			var l := clampf(minf(o, c) - absf(sin(float(i) * 1.3)) * 0.07, 0.04, 0.90)
			var v := 0.22 + absf(sin(float(i) * 0.95)) * 0.56
			generated.append({"o": o, "c": c, "h": h, "l": l, "v": v})
		_candles = generated
	var prefix := "+" if pnl_val >= 0.0 else ""
	pnl_text = prefix + UIStyleFactory.format_money(pnl_val, false)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#080E1B"))

	var plot_h := h * 0.72
	var vol_top := plot_h + 10.0
	var vol_h := h - vol_top - 4.0

	var grid_col := Color(0.24, 0.34, 0.52, 0.35)
	for c in range(7):
		var gx := (w / 6.0) * float(c)
		draw_line(Vector2(gx, 0), Vector2(gx, h), grid_col, 1.5)
	for r in range(6):
		var gy := (plot_h / 5.0) * float(r)
		draw_line(Vector2(0, gy), Vector2(w, gy), grid_col, 1.5)

	var entry_y := plot_h * (1.0 - _entry_level)
	var count := _candles.size()
	var step := w / float(count)

	# Shaded profit area between entry line and close line
	if not is_peeking:
		for i in range(count - 1):
			var x1 := step * (float(i) + 0.5)
			var x2 := step * (float(i + 1) + 0.5)
			var y1 := plot_h * (1.0 - float(_candles[i]["c"]))
			var y2 := plot_h * (1.0 - float(_candles[i + 1]["c"]))
			var d1 := y1 - entry_y
			var d2 := y2 - entry_y
			if d1 * d2 >= 0.0:
				if absf(d1) < 0.5 and absf(d2) < 0.5:
					continue
				var fill_col := Color(0.0, 0.90, 0.46, 0.14) if (d1 + d2) <= 0.0 else Color(1.0, 0.16, 0.36, 0.10)
				draw_colored_polygon(PackedVector2Array([
					Vector2(x1, entry_y),
					Vector2(x1, y1),
					Vector2(x2, y2),
					Vector2(x2, entry_y),
				]), fill_col)
			else:
				var xm := lerpf(x1, x2, absf(d1) / maxf(absf(d1) + absf(d2), 0.001))
				if absf(d1) > 0.5:
					var c1 := Color(0.0, 0.90, 0.46, 0.14) if d1 < 0.0 else Color(1.0, 0.16, 0.36, 0.10)
					draw_colored_polygon(PackedVector2Array([Vector2(x1, entry_y), Vector2(x1, y1), Vector2(xm, entry_y)]), c1)
				if absf(d2) > 0.5:
					var c2 := Color(0.0, 0.90, 0.46, 0.14) if d2 < 0.0 else Color(1.0, 0.16, 0.36, 0.10)
					draw_colored_polygon(PackedVector2Array([Vector2(xm, entry_y), Vector2(x2, y2), Vector2(x2, entry_y)]), c2)

	# Volume bars & candlesticks
	for i in range(count):
		var cd := _candles[i]
		var x_mid := step * (float(i) + 0.5)
		var is_up := float(cd["c"]) >= float(cd["o"])
		var col := Color("#00E676") if is_up else Color("#FF2A62")
		var vol_col := Color(0.0, 0.75, 0.50, 0.45) if is_up else Color(0.85, 0.16, 0.38, 0.45)

		var vh := vol_h * float(cd["v"])
		draw_rect(Rect2(Vector2(x_mid - step * 0.30, h - 4.0 - vh), Vector2(step * 0.60, vh)), vol_col)

		var y_h := plot_h * (1.0 - float(cd["h"]))
		var y_l := plot_h * (1.0 - float(cd["l"]))
		var y_o := plot_h * (1.0 - float(cd["o"]))
		var y_c := plot_h * (1.0 - float(cd["c"]))
		draw_line(Vector2(x_mid, y_h), Vector2(x_mid, y_l), col, 2.0)
		var top_y := minf(y_o, y_c)
		var body_h := maxf(absf(y_c - y_o), 4.0)
		draw_rect(Rect2(Vector2(x_mid - step * 0.27, top_y), Vector2(step * 0.54, body_h)), col)

	# Dashed entry line & label
	if not is_peeking:
		var line_col := _entry_color if _has_entry_marker else Color(accent_color.r, accent_color.g, accent_color.b, 0.45)
		var dx := 4.0
		while dx < w:
			draw_line(Vector2(dx, entry_y), Vector2(minf(dx + 8.0, w), entry_y), line_col, 3.0 if _has_entry_marker else 2.0)
			dx += 15.0

		if _has_entry_marker and not _entry_label_text.is_empty():
			var font := UIStyleFactory.mono_font()
			var pill_w := maxf(float(_entry_label_text.length()) * 8.4 + 18.0, 96.0)
			var pill_h := 22.0
			var pill_y := clampf(entry_y - pill_h - 4.0, 4.0, plot_h - pill_h - 4.0)
			var pill_rect := Rect2(Vector2(6.0, pill_y), Vector2(minf(pill_w, w - 12.0), pill_h))
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.04, 0.07, 0.13, 0.92)
			sb.border_color = _entry_color
			sb.set_border_width_all(1)
			sb.set_corner_radius_all(6)
			sb.draw(get_canvas_item(), pill_rect)
			draw_string(font, Vector2(pill_rect.position.x + 8.0, pill_rect.position.y + 15.5), _entry_label_text, HORIZONTAL_ALIGNMENT_LEFT, pill_rect.size.x - 14.0, 12, _entry_color)

		if _has_entry_marker and _current_level >= 0.0 and count > 0:
			var cur_x := step * (float(count - 1) + 0.5)
			var cur_y := plot_h * (1.0 - _current_level)
			draw_circle(Vector2(cur_x, cur_y), 6.0, Color(_entry_color.r, _entry_color.g, _entry_color.b, 0.35))
			draw_circle(Vector2(cur_x, cur_y), 3.5, _entry_color)
	else:
		var dx := 4.0
		while dx < w:
			draw_line(Vector2(dx, entry_y), Vector2(minf(dx + 8.0, w), entry_y), accent_color, 3.0)
			dx += 15.0
