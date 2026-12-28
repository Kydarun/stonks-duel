class_name NeonVSBadge
extends Control

@export var compact: bool = false


func _draw() -> void:
	var c := size * 0.5
	var s := 1.0 if not compact else 0.55

	# Radiating lightning arcs (only full size on MatchmakingVS)
	if not compact:
		draw_circle(c, 118.0 * s, Color(0.95, 0.22, 0.78, 0.14))
		draw_circle(c, 92.0 * s, Color(0.0, 0.92, 1.0, 0.18))
		var bolts: Array = [
			[PackedVector2Array([c + Vector2(-70, -82), c + Vector2(-42, -52), c + Vector2(-56, -34), c + Vector2(-22, -16)]), Color("#8DFBFF"), 3.5],
			[PackedVector2Array([c + Vector2(-98, -28), c + Vector2(-70, -12), c + Vector2(-82, 4), c + Vector2(-48, 12)]), Color("#FF7AD9"), 3.0],
			[PackedVector2Array([c + Vector2(56, -98), c + Vector2(44, -62), c + Vector2(60, -48), c + Vector2(26, -18)]), Color("#FF94E6"), 3.5],
			[PackedVector2Array([c + Vector2(88, -68), c + Vector2(66, -36), c + Vector2(84, -22), c + Vector2(50, 2)]), Color("#8DFBFF"), 3.0],
			[PackedVector2Array([c + Vector2(-54, 42), c + Vector2(-40, 74), c + Vector2(-56, 92), c + Vector2(-28, 122)]), Color("#FF94E6"), 3.0],
			[PackedVector2Array([c + Vector2(42, 44), c + Vector2(66, 78), c + Vector2(50, 96), c + Vector2(78, 126)]), Color("#8DFBFF"), 3.5],
			[PackedVector2Array([c + Vector2(18, 56), c + Vector2(12, 92), c + Vector2(28, 108), c + Vector2(16, 134)]), Color("#FF7AD9"), 2.5],
		]
		for b in bolts:
			var pts: PackedVector2Array = b[0]
			var col: Color = b[1]
			var width: float = b[2]
			draw_polyline(pts, Color(col.r, col.g, col.b, 0.45), width + 5.0, true)
			draw_polyline(pts, col, width, true)
			draw_polyline(pts, Color.WHITE, 1.3, true)

	var font := UIStyleFactory.pixel_font()
	var fsize := int(round(78.0 * s))
	var v_pos := c + Vector2(-78.0 * s, 28.0 * s)
	var s_pos := c + Vector2(2.0 * s, 28.0 * s)

	# Soft glow
	draw_string_outline(font, v_pos, "V", HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, int(18 * s), Color(0.95, 0.25, 0.85, 0.55))
	draw_string_outline(font, s_pos, "S", HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, int(18 * s), Color(0.0, 0.90, 1.0, 0.55))

	# Crisp neon outline
	draw_string_outline(font, v_pos, "V", HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, int(8 * s), Color("#0A1020"))
	draw_string_outline(font, s_pos, "S", HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, int(8 * s), Color("#0A1020"))

	draw_string(font, v_pos, "V", HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#C472FF"))
	draw_string(font, s_pos, "S", HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, Color("#56F6FF"))
