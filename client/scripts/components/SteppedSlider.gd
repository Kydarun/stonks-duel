class_name SteppedSlider
extends Control

signal value_changed(percent: int)

var percent: int = 50
var _dragging: bool = false


func set_percent(value: int) -> void:
	percent = clampi(roundi(float(value) / 10.0) * 10, 0, 100)
	queue_redraw()


func _pos_to_percent(x: float) -> int:
	var pad := 16.0
	var track_w := maxf(size.x - pad * 2.0, 1.0)
	var ratio := clampf((x - pad) / track_w, 0.0, 1.0)
	return clampi(roundi(ratio * 10.0) * 10, 0, 100)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if _dragging:
			var np := _pos_to_percent(event.position.x)
			if np != percent:
				percent = np
				ChiptuneAudioManager.play_slider_tick()
				queue_redraw()
				value_changed.emit(percent)
	elif event is InputEventMouseMotion and _dragging:
		var np := _pos_to_percent(event.position.x)
		if np != percent:
			percent = np
			ChiptuneAudioManager.play_slider_tick()
			queue_redraw()
			value_changed.emit(percent)


func _draw() -> void:
	var pad := 16.0
	var track_w := size.x - pad * 2.0
	var track_y := 26.0
	var track_h := 16.0

	# Track background
	draw_rect(Rect2(Vector2(pad, track_y), Vector2(track_w, track_h)), Color("#1B2638"))
	draw_rect(Rect2(Vector2(pad, track_y), Vector2(track_w, track_h)), Color("#5A718E"), false, 2.0)

	# Active cyan fill
	var fill_w := track_w * (float(percent) / 100.0)
	if fill_w > 0.0:
		draw_rect(Rect2(Vector2(pad + 2, track_y + 2), Vector2(maxf(fill_w - 2.0, 0.0), track_h - 4.0)), Color("#00E5FF"))
		draw_rect(Rect2(Vector2(pad + 2, track_y + 2), Vector2(maxf(fill_w - 2.0, 0.0), 4.0)), Color("#84FBFF"))

	# Ticks and labels
	var font := UIStyleFactory.mono_font()
	for i in range(11):
		var tx := pad + track_w * (float(i) / 10.0)
		draw_line(Vector2(tx, track_y + track_h + 2), Vector2(tx, track_y + track_h + 10), Color("#6D84A0"), 2.0)
		var is_active := (i * 10 == percent)
		var col := Color("#00F0FF") if is_active else Color("#C8D6E8")
		var txt := "%d%%" % (i * 10)
		draw_string(font, Vector2(tx - 20.0, track_y + track_h + 32.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 40.0, 15, col)

	# Glowing cyan diamond thumb
	var thumb_x := pad + fill_w
	var thumb_y := track_y + track_h * 0.5
	var center := Vector2(thumb_x, thumb_y)
	draw_circle(center, 34.0, Color(0.0, 0.90, 1.0, 0.22))
	draw_circle(center, 22.0, Color(0.0, 0.90, 1.0, 0.35))
	var diamond_outer := PackedVector2Array([
		center + Vector2(0, -28),
		center + Vector2(24, 0),
		center + Vector2(0, 28),
		center + Vector2(-24, 0),
	])
	var diamond_mid := PackedVector2Array([
		center + Vector2(0, -22),
		center + Vector2(18, 0),
		center + Vector2(0, 22),
		center + Vector2(-18, 0),
	])
	var diamond_inner := PackedVector2Array([
		center + Vector2(0, -12),
		center + Vector2(10, 0),
		center + Vector2(0, 12),
		center + Vector2(-10, 0),
	])
	draw_colored_polygon(diamond_outer, Color("#00D8F5"))
	draw_colored_polygon(diamond_mid, Color("#3BFAFF"))
	draw_colored_polygon(diamond_inner, Color("#E6FFFF"))
