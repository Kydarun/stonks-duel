class_name DuelTopBar
extends Control

@export var phase_text: String = "PREPARATION"
@export var timer_text: String = "00:28"

var _p1_cash_lbl: Label
var _p2_cash_lbl: Label
var _phase_lbl: Label
var _time_val_lbl: Label


func _ready() -> void:
	_build()


func update_telemetry(p1_cash: float, p2_cash: float, phase: String, t_text: String) -> void:
	if _p1_cash_lbl != null:
		_p1_cash_lbl.text = "P1 " + UIStyleFactory.format_money(p1_cash, false)
	if _p2_cash_lbl != null:
		_p2_cash_lbl.text = "P2 " + UIStyleFactory.format_money(p2_cash, false)
	if _phase_lbl != null:
		_phase_lbl.text = phase
	if _time_val_lbl != null:
		_time_val_lbl.text = t_text


func _build() -> void:
	for child in get_children():
		child.queue_free()

	# P1 box
	var p1_box := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0A1220"), UIStyleFactory.COL_CYAN, 3, 12, 0.55, 10),
		Vector2(32, 38),
		Vector2(114, 108)
	)
	add_child(p1_box)
	var p1_lbl := UIStyleFactory.make_label("P1", 12, UIStyleFactory.COL_CYAN, true)
	p1_lbl.position = Vector2(10, 7)
	p1_lbl.size = Vector2(36, 16)
	p1_box.add_child(p1_lbl)
	var p1_av := PixelAvatar.new()
	p1_av.variant = "p1"
	p1_av.position = Vector2(20, 22)
	p1_av.size = Vector2(76, 78)
	p1_box.add_child(p1_av)

	# STONKS DUEL marquee
	var marquee := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#07101E"), UIStyleFactory.COL_CYAN, 3, 16, 0.65, 14),
		Vector2(164, 42),
		Vector2(440, 96)
	)
	add_child(marquee)

	var stonks_shadow := UIStyleFactory.make_label("STONKS", 30, Color(0.0, 0.85, 1.0, 0.38), true, HORIZONTAL_ALIGNMENT_RIGHT)
	stonks_shadow.position = Vector2(16, 4)
	stonks_shadow.size = Vector2(228, 88)
	marquee.add_child(stonks_shadow)

	var stonks_lbl := UIStyleFactory.make_label("STONKS", 30, Color("#56F8FF"), true, HORIZONTAL_ALIGNMENT_RIGHT)
	stonks_lbl.position = Vector2(14, 2)
	stonks_lbl.size = Vector2(228, 88)
	marquee.add_child(stonks_lbl)

	var duel_shadow := UIStyleFactory.make_label("DUEL", 30, Color(0.95, 0.22, 0.72, 0.38), true, HORIZONTAL_ALIGNMENT_LEFT)
	duel_shadow.position = Vector2(262, 4)
	duel_shadow.size = Vector2(168, 88)
	marquee.add_child(duel_shadow)

	var duel_lbl := UIStyleFactory.make_label("DUEL", 30, Color("#F45CC4"), true, HORIZONTAL_ALIGNMENT_LEFT)
	duel_lbl.position = Vector2(260, 2)
	duel_lbl.size = Vector2(168, 88)
	marquee.add_child(duel_lbl)

	# P2 box
	var p2_box := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#120A1E"), UIStyleFactory.COL_MAGENTA, 3, 12, 0.55, 10),
		Vector2(622, 38),
		Vector2(114, 108)
	)
	add_child(p2_box)
	var p2_lbl := UIStyleFactory.make_label("P2", 12, UIStyleFactory.COL_MAGENTA, true, HORIZONTAL_ALIGNMENT_RIGHT)
	p2_lbl.position = Vector2(68, 7)
	p2_lbl.size = Vector2(36, 16)
	p2_box.add_child(p2_lbl)
	var p2_av := PixelAvatar.new()
	p2_av.variant = "p2"
	p2_av.position = Vector2(18, 22)
	p2_av.size = Vector2(76, 78)
	p2_box.add_child(p2_av)

	# Telemetry bar
	var y_tel := 162.0
	_p1_cash_lbl = UIStyleFactory.make_label(
		"P1 " + UIStyleFactory.format_money(GameStateManager.p1_cash, false),
		18,
		Color("#77F7B5"),
		false,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_p1_cash_lbl.position = Vector2(26, y_tel)
	_p1_cash_lbl.size = Vector2(150, 28)
	add_child(_p1_cash_lbl)

	var pipe1 := UIStyleFactory.make_label("|", 18, Color("#566A82"), false, HORIZONTAL_ALIGNMENT_CENTER)
	pipe1.position = Vector2(158, y_tel)
	pipe1.size = Vector2(18, 28)
	add_child(pipe1)

	_phase_lbl = UIStyleFactory.make_label(phase_text, 17, Color("#DCE6F5"), false, HORIZONTAL_ALIGNMENT_CENTER)
	_phase_lbl.position = Vector2(178, y_tel)
	_phase_lbl.size = Vector2(180, 28)
	add_child(_phase_lbl)

	var pipe2 := UIStyleFactory.make_label("|", 18, Color("#566A82"), false, HORIZONTAL_ALIGNMENT_CENTER)
	pipe2.position = Vector2(360, y_tel)
	pipe2.size = Vector2(18, 28)
	add_child(pipe2)

	var time_pre := UIStyleFactory.make_label("TIME:", 17, Color("#DCE6F5"), false, HORIZONTAL_ALIGNMENT_RIGHT)
	time_pre.position = Vector2(376, y_tel)
	time_pre.size = Vector2(66, 28)
	add_child(time_pre)

	_time_val_lbl = UIStyleFactory.make_label(timer_text, 18, UIStyleFactory.COL_GREEN, false, HORIZONTAL_ALIGNMENT_LEFT)
	_time_val_lbl.position = Vector2(452, y_tel)
	_time_val_lbl.size = Vector2(92, 28)
	add_child(_time_val_lbl)

	var pipe3 := UIStyleFactory.make_label("|", 18, Color("#566A82"), false, HORIZONTAL_ALIGNMENT_CENTER)
	pipe3.position = Vector2(548, y_tel)
	pipe3.size = Vector2(18, 28)
	add_child(pipe3)

	_p2_cash_lbl = UIStyleFactory.make_label(
		"P2 " + UIStyleFactory.format_money(GameStateManager.p2_cash, false),
		18,
		Color("#FF688A"),
		false,
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	_p2_cash_lbl.position = Vector2(568, y_tel)
	_p2_cash_lbl.size = Vector2(174, 28)
	add_child(_p2_cash_lbl)
