class_name TrajectoryCanvas
extends Control

signal anchors_changed(anchors: Array)

var anchors: Array[float] = [0.22, 0.62, 0.16, 0.78, 0.36]
var _dragging_index: int = -1
var _accent_color: Color = Color("#00F0FF")


func set_anchors(values: Array, accent: Color = Color("#00F0FF")) -> void:
	anchors.clear()
	for v in values:
		anchors.append(clampf(float(v), 0.08, 0.92))
	_accent_color = accent
	queue_redraw()


func _anchor_pos(idx: int) -> Vector2:
	var pad_x := 36.0
	var pad_y := 26.0
	var usable_w := size.x - pad_x * 2.0
	var usable_h := size.y - pad_y * 2.0
	var x := pad_x + usable_w * (float(idx) / float(maxi(anchors.size() - 1, 1)))
	var y := pad_y + usable_h * (1.0 - anchors[idx])
	return Vector2(x, y)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var best_idx := -1
			var best_dist := 44.0
			for i in range(anchors.size()):
				var d: float = event.position.distance_to(_anchor_pos(i))
				if d < best_dist:
					best_dist = d
					best_idx = i
			if best_idx != -1:
				_dragging_index = best_idx
				ChiptuneAudioManager.play_draw_handle()
		else:
			_dragging_index = -1
	elif event is InputEventMouseMotion and _dragging_index != -1:
		var pad_y := 26.0
		var usable_h := maxf(size.y - pad_y * 2.0, 1.0)
		var norm := 1.0 - clampf((event.position.y - pad_y) / usable_h, 0.08, 0.92)
		anchors[_dragging_index] = norm
		queue_redraw()
		anchors_changed.emit(anchors.duplicate())


func _sample_spline(samples: int = 80) -> PackedVector2Array:
	var pts: PackedVector2Array = []
	var ctrl: Array[Vector2] = []
	for i in range(anchors.size()):
		ctrl.append(_anchor_pos(i))
	var n := ctrl.size()
	for s in range(samples + 1):
		var t_all := (float(s) / float(samples)) * float(n - 1)
		var i := mini(int(floor(t_all)), n - 2)
		var t := t_all - float(i)
		var p0 := ctrl[maxi(i - 1, 0)]
		var p1 := ctrl[i]
		var p2 := ctrl[i + 1]
		var p3 := ctrl[mini(i + 2, n - 1)]
		var t2 := t * t
		var t3 := t2 * t
		var pt := 0.5 * (
			(2.0 * p1)
			+ (-p0 + p2) * t
			+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
			+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
		)
		pts.append(pt)
	return pts


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#080E1B"))

	var grid_col := Color(0.24, 0.34, 0.52, 0.35)
	var cols := 6
	var rows := 6
	for c in range(cols + 1):
		var gx := (w / float(cols)) * float(c)
		draw_line(Vector2(gx, 0), Vector2(gx, h), grid_col, 1.5)
	for r in range(rows + 1):
		var gy := (h / float(rows)) * float(r)
		draw_line(Vector2(0, gy), Vector2(w, gy), grid_col, 1.5)

	# Vertical dashed anchor guide lines
	for i in range(anchors.size()):
		var ap := _anchor_pos(i)
		var top_y := maxf(ap.y - 90.0, 12.0)
		var bot_y := minf(ap.y + 90.0, h - 12.0)
		var y := top_y
		while y < bot_y:
			draw_line(Vector2(ap.x, y), Vector2(ap.x, minf(y + 10.0, bot_y)), Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.45), 2.5)
			y += 18.0

	# Glowing spline curve
	var curve := _sample_spline(96)
	draw_polyline(curve, Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.16), 20.0, true)
	draw_polyline(curve, Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.32), 11.0, true)
	draw_polyline(curve, _accent_color, 5.5, true)
	draw_polyline(curve, Color(0.82, 1.0, 1.0, 0.95), 2.0, true)

	# 5 glowing circular anchor handles
	for i in range(anchors.size()):
		var ap := _anchor_pos(i)
		draw_circle(ap, 26.0, Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.18))
		draw_circle(ap, 18.0, Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.42))
		draw_circle(ap, 13.0, Color("#0A1220"))
		draw_arc(ap, 13.0, 0.0, TAU, 28, _accent_color, 3.5, true)
		draw_circle(ap, 6.0, Color(0.75, 1.0, 1.0, 1.0))
