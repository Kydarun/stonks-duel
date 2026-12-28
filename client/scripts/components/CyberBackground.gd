class_name CyberBackground
extends Control

@export var show_circuit: bool = true
@export var show_scanlines: bool = true


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#050914"))

	draw_circle(Vector2(w * 0.5, h * 0.12), w * 0.55, Color(0.0, 0.72, 0.9, 0.055))
	draw_circle(Vector2(w * 0.15, h * 0.50), w * 0.48, Color(0.85, 0.15, 0.65, 0.05))
	draw_circle(Vector2(w * 0.88, h * 0.58), w * 0.42, Color(0.0, 0.75, 1.0, 0.045))
	draw_circle(Vector2(w * 0.5, h * 0.88), w * 0.55, Color(0.0, 0.5, 0.8, 0.04))

	if show_circuit:
		var c_mag := Color(0.75, 0.2, 0.6, 0.22)
		var c_cyn := Color(0.0, 0.78, 0.95, 0.20)
		var c_dim := Color(0.18, 0.28, 0.45, 0.20)

		var traces: Array = [
			[PackedVector2Array([Vector2(0, 320), Vector2(68, 320), Vector2(92, 344), Vector2(142, 344)]), c_mag],
			[PackedVector2Array([Vector2(0, 382), Vector2(44, 382), Vector2(64, 402), Vector2(138, 402)]), c_cyn],
			[PackedVector2Array([Vector2(0, 468), Vector2(88, 468), Vector2(114, 494), Vector2(142, 494)]), c_mag],
			[PackedVector2Array([Vector2(0, 620), Vector2(56, 620), Vector2(86, 650), Vector2(140, 650)]), c_cyn],
			[PackedVector2Array([Vector2(28, 720), Vector2(28, 780), Vector2(78, 830), Vector2(140, 830)]), c_dim],
			[PackedVector2Array([Vector2(768, 290), Vector2(710, 290), Vector2(688, 312), Vector2(630, 312)]), c_cyn],
			[PackedVector2Array([Vector2(768, 760), Vector2(692, 760), Vector2(666, 734), Vector2(616, 734)]), c_mag],
			[PackedVector2Array([Vector2(0, 1080), Vector2(94, 1080), Vector2(128, 1114), Vector2(230, 1114)]), c_dim],
			[PackedVector2Array([Vector2(768, 1130), Vector2(674, 1130), Vector2(640, 1096), Vector2(540, 1096)]), c_cyn],
			[PackedVector2Array([Vector2(0, 990), Vector2(52, 990), Vector2(82, 1020), Vector2(140, 1020)]), c_mag],
		]
		for tr in traces:
			var pts: PackedVector2Array = tr[0]
			var col: Color = tr[1]
			draw_polyline(pts, col, 2.0, true)
			draw_circle(pts[pts.size() - 1], 4.0, col)

		for y in [340, 440, 560, 680, 840, 960, 1180]:
			draw_line(Vector2(0, y), Vector2(w, y), Color(0.08, 0.14, 0.25, 0.14), 1.0)

	if show_scanlines:
		var scan_col := Color(0.0, 0.0, 0.0, 0.16)
		var y := 0.0
		while y < h:
			draw_line(Vector2(0, y), Vector2(w, y), scan_col, 1.0)
			y += 4.0
