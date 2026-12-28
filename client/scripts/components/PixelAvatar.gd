class_name PixelAvatar
extends Control

@export var variant: String = "p1"
@export var pixel_scale: float = 1.0


func _draw() -> void:
	var s := size.x / 16.0
	if variant == "p1":
		_draw_bull_trader(s)
	else:
		_draw_bear_trader(s)


func _px(x: float, y: float, w: float, h: float, col: Color, s: float) -> void:
	draw_rect(Rect2(Vector2(x * s, y * s), Vector2(w * s, h * s)), col)


func _draw_bull_trader(s: float) -> void:
	var outline := Color("#0B0D14")
	var hair := Color("#5A3222")
	var hair_hi := Color("#8B5133")
	var skin := Color("#E8A782")
	var skin_sh := Color("#C97E5C")
	var eye := Color("#161A26")
	var shirt := Color("#D82C58")
	var shirt_sh := Color("#A31C41")
	var pants := Color("#3E5F8F")
	var shoe := Color("#232938")

	# Hair
	_px(4, 1, 8, 1, outline, s)
	_px(3, 2, 10, 3, hair, s)
	_px(4, 2, 3, 1, hair_hi, s)
	_px(8, 2, 3, 1, hair_hi, s)
	_px(3, 1, 2, 1, hair, s)
	# Head
	_px(4, 4, 8, 5, skin, s)
	_px(4, 4, 1, 2, hair, s)
	_px(11, 4, 1, 2, hair, s)
	_px(3, 5, 1, 2, skin_sh, s)
	_px(12, 5, 1, 2, skin_sh, s)
	_px(5, 5, 2, 2, eye, s)
	_px(9, 5, 2, 2, eye, s)
	_px(5, 5, 1, 1, Color.WHITE, s)
	_px(9, 5, 1, 1, Color.WHITE, s)
	_px(6, 7.5, 4, 1, skin_sh, s)
	# Torso (pink/red tee)
	_px(4, 9, 8, 4, shirt, s)
	_px(4, 12, 8, 1, shirt_sh, s)
	_px(2, 9, 2, 3, shirt_sh, s)
	_px(12, 9, 2, 3, shirt_sh, s)
	_px(2, 11, 2, 2, skin, s)
	_px(12, 11, 2, 2, skin, s)
	# Pants & shoes
	_px(4, 13, 3.5, 2, pants, s)
	_px(8.5, 13, 3.5, 2, pants, s)
	_px(4, 15, 3.5, 1, shoe, s)
	_px(8.5, 15, 3.5, 1, shoe, s)


func _draw_bear_trader(s: float) -> void:
	var hair := Color("#7D8596")
	var skin := Color("#C98A74")
	var skin_sh := Color("#9E624E")
	var eye := Color("#161A26")
	var suit := Color("#232A40")
	var suit_hi := Color("#394361")
	var shirt := Color("#ECEFF6")
	var tie := Color("#E52E52")
	var shoe := Color("#111520")

	# Hair
	_px(4, 1, 8, 3, hair, s)
	_px(4, 1, 2, 1, Color("#A4ACBD"), s)
	# Head
	_px(4, 4, 8, 5, skin, s)
	_px(3, 5, 1, 2, skin_sh, s)
	_px(12, 5, 1, 2, skin_sh, s)
	_px(5, 5, 2, 1.5, eye, s)
	_px(9, 5, 2, 1.5, eye, s)
	_px(6, 7.2, 4, 0.9, skin_sh, s)
	# Suit jacket
	_px(3, 9, 10, 4, suit, s)
	_px(3, 9, 2, 4, suit_hi, s)
	_px(6.5, 9, 3, 2.5, shirt, s)
	_px(7.4, 9.5, 1.2, 3, tie, s)
	_px(2, 9, 1.5, 3, suit, s)
	_px(12.5, 9, 1.5, 3, suit, s)
	_px(2, 11.5, 1.5, 1.5, skin, s)
	_px(12.5, 11.5, 1.5, 1.5, skin, s)
	# Trousers & shoes
	_px(4, 13, 3.5, 2, suit, s)
	_px(8.5, 13, 3.5, 2, suit, s)
	_px(4, 15, 3.5, 1, shoe, s)
	_px(8.5, 15, 3.5, 1, shoe, s)
