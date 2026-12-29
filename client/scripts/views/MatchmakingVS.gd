extends Control

const STAGE_TEX := preload("res://assets/stages/stage_basement_garage.png")
const AVATAR_BULL := preload("res://assets/ui/avatars/avatar_bull_runner.png")
const AVATAR_BEAR := preload("res://assets/ui/avatars/avatar_bear_raider.png")
const ICON_TROPHY := preload("res://assets/ui/icons/trophy.png")
const ICON_STNK := preload("res://assets/ui/icons/asset_stnk.png")
const ICON_CRYP := preload("res://assets/ui/icons/asset_cryp.png")
const ICON_FOREX := preload("res://assets/ui/icons/asset_forex.png")
const ICON_GOLD := preload("res://assets/ui/icons/asset_gold.png")

var _countdown: float = 5.0
var _last_tick_sec: int = 6
var _transitioned: bool = false
var _bar: CountdownBar
var _bar_lbl: Label
var _ring: CountdownRing
var _p1_ready_btn: Button
var _p2_status_btn: Button
var _p1_ready: bool = false
var _p2_ready: bool = false
var _ready_poll_timer: Timer


class DiagonalCardP1 extends Control:
	func _draw() -> void:
		var pts := PackedVector2Array([
			Vector2(0, 0),
			Vector2(size.x, 0),
			Vector2(size.x - 165, size.y),
			Vector2(0, size.y),
		])
		draw_colored_polygon(pts, Color(0.05, 0.09, 0.14, 0.88))
		var closed := PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]])
		draw_polyline(closed, Color(0.0, 0.94, 1.0, 0.25), 14.0, true)
		draw_polyline(closed, Color(0.0, 0.94, 1.0, 0.45), 7.0, true)
		draw_polyline(closed, Color("#40F8FF"), 3.5, true)


class DiagonalCardP2 extends Control:
	func _draw() -> void:
		var pts := PackedVector2Array([
			Vector2(180, 0),
			Vector2(size.x, 0),
			Vector2(size.x, size.y),
			Vector2(0, size.y),
		])
		draw_colored_polygon(pts, Color(0.09, 0.05, 0.13, 0.88))
		var closed := PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]])
		draw_polyline(closed, Color(0.95, 0.22, 0.78, 0.25), 14.0, true)
		draw_polyline(closed, Color(0.95, 0.22, 0.78, 0.45), 7.0, true)
		draw_polyline(closed, Color("#F456C6"), 3.5, true)
		draw_line(pts[0], pts[3], Color(0.0, 0.94, 1.0, 0.35), 12.0, true)
		draw_line(pts[0], pts[3], Color("#68F9FF"), 4.0, true)


class CountdownBar extends Control:
	var progress: float = 1.0

	func _draw() -> void:
		var h := size.y
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#121928")
		bg.border_color = Color("#00E8FF")
		bg.set_border_width_all(3)
		bg.set_corner_radius_all(int(h * 0.5))
		bg.shadow_color = Color(0.0, 0.92, 1.0, 0.45)
		bg.shadow_size = 10
		bg.draw(get_canvas_item(), Rect2(Vector2.ZERO, size))

		var pad := 4.0
		var fw := maxf((size.x - pad * 2.0) * clampf(progress, 0.0, 1.0), h)
		var fh := h - pad * 2.0
		var r_end := fh * 0.5
		var c1 := Color("#D84CF0")
		var c2 := Color("#00E8FF")
		draw_circle(Vector2(pad + r_end, pad + r_end), r_end, c1)
		var inner_x := pad + r_end
		var inner_w := maxf(fw - fh, 0.0)
		var steps := 30
		for i in range(steps):
			var t := float(i) / float(steps - 1)
			var x0 := inner_x + inner_w * float(i) / float(steps)
			draw_rect(Rect2(Vector2(x0, pad), Vector2(inner_w / float(steps) + 1.0, fh)), c1.lerp(c2, t))
		draw_rect(Rect2(Vector2(inner_x, pad), Vector2(inner_w, fh * 0.3)), Color(1, 1, 1, 0.22))


class CountdownRing extends Control:
	var value_text: String = "5"

	func _draw() -> void:
		var c := size * 0.5
		var rad := size.x * 0.5 - 4.0
		draw_circle(c, rad, Color("#0E1522"))
		draw_arc(c, rad, 0.0, TAU, 40, Color("#29394D"), 6.0, true)
		draw_arc(c, rad, -PI * 0.6, PI * 0.25, 28, Color("#E040FB"), 5.5, true)
		draw_arc(c, rad, PI * 0.25, PI * 1.4, 32, Color("#00F0FF"), 5.5, true)
		var f := UIStyleFactory.mono_font()
		draw_string(f, Vector2(0, c.y + 12), value_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 34, Color("#6BF8FF"))


func _pick_asset_icon(asset: Dictionary) -> Texture2D:
	var atype := str(asset.get("asset_type", "")).to_lower()
	var sym := str(asset.get("short_label", "")).to_upper()
	if atype.contains("crypto") or sym == "BTC" or sym == "ETH" or sym == "CRYP":
		return ICON_CRYP
	if atype.contains("forex") or sym == "EUR" or sym == "USD" or sym == "FOREX":
		return ICON_FOREX
	if atype.contains("commod") or sym == "GOLD" or sym == "XAU":
		return ICON_GOLD
	return ICON_STNK


func _ready() -> void:
	_p2_ready = GameStateManager.is_practice_match
	ChiptuneAudioManager.play_match_found()
	_build_ui()
	_update_opponent_button()
	_ready_poll_timer = Timer.new()
	_ready_poll_timer.wait_time = 1.2
	_ready_poll_timer.timeout.connect(_poll_match_ready)
	add_child(_ready_poll_timer)
	if not GameStateManager.is_practice_match and not GameStateManager.match_id.is_empty():
		_ready_poll_timer.start()


func _process(delta: float) -> void:
	if _transitioned:
		return
	if GameStateManager.is_practice_match or GameStateManager.match_id.is_empty():
		_countdown = maxf(0.0, _countdown - delta)
		var secs := int(ceil(_countdown))
		if secs >= 1 and secs <= 5 and secs != _last_tick_sec:
			_last_tick_sec = secs
			ChiptuneAudioManager.play_timer_tick(secs)
		if _bar != null:
			_bar.progress = clampf(_countdown / 5.0, 0.08, 1.0)
			_bar.queue_redraw()
		if _bar_lbl != null:
			_bar_lbl.text = LocalizationManager.tf("preparing_charts_fmt", [secs])
		if _ring != null:
			_ring.value_text = str(secs)
			_ring.queue_redraw()
		if _countdown <= 0.0:
			_proceed_to_prep()
	else:
		if _bar != null:
			_bar.progress = 1.0 if (_p1_ready and _p2_ready) else (0.55 if (_p1_ready or _p2_ready) else 0.25)
			_bar.queue_redraw()
		if _bar_lbl != null:
			if _p1_ready and not _p2_ready:
				_bar_lbl.text = LocalizationManager.t("waiting_for_rival")
			elif not _p1_ready and _p2_ready:
				_bar_lbl.text = LocalizationManager.t("rival_ready_tap")
			else:
				_bar_lbl.text = LocalizationManager.t("tap_ready_start")
		if _ring != null:
			_ring.value_text = "✓" if (_p1_ready and _p2_ready) else "!"
			_ring.queue_redraw()


func _update_opponent_button() -> void:
	if _p2_status_btn == null:
		return
	_p2_status_btn.disabled = true
	if _p2_ready:
		_p2_status_btn.text = LocalizationManager.t("ready")
		UIStyleFactory.apply_arcade_button(
			_p2_status_btn,
			UIStyleFactory.solid_arcade_button(Color("#00E676"), Color("#008F48"), Color("#006A35"), 12, 8, 0.5),
			UIStyleFactory.solid_arcade_button(Color("#00E676"), Color("#008F48"), Color("#006A35"), 12, 8, 0.5),
			UIStyleFactory.solid_arcade_button(Color("#00E676"), Color("#008F48"), Color("#006A35"), 12, 8, 0.5),
			Color("#061C12"),
			18
		)
	else:
		_p2_status_btn.text = LocalizationManager.t("not_ready")
		UIStyleFactory.apply_arcade_button(
			_p2_status_btn,
			UIStyleFactory.solid_arcade_button(Color("#253042"), Color("#161E2C"), Color("#111722"), 12, 6, 0.25),
			UIStyleFactory.solid_arcade_button(Color("#253042"), Color("#161E2C"), Color("#111722"), 12, 6, 0.25),
			UIStyleFactory.solid_arcade_button(Color("#253042"), Color("#161E2C"), Color("#111722"), 12, 6, 0.25),
			Color("#90A4AE"),
			15
		)
	_p2_status_btn.add_theme_stylebox_override("disabled", _p2_status_btn.get_theme_stylebox("normal"))
	_p2_status_btn.add_theme_color_override("font_disabled_color", Color("#061C12") if _p2_ready else Color("#90A4AE"))


func _poll_match_ready() -> void:
	if _transitioned or GameStateManager.match_id.is_empty():
		_ready_poll_timer.stop()
		return
	NetworkManager.fetch_match(GameStateManager.match_id, func(ok: bool, _code: int, payload: Dictionary) -> void:
		if not ok:
			return
		var data: Dictionary = payload.get("data", payload)
		if str(data.get("status", "")) == "PREPARATION":
			_p2_ready = true
			_update_opponent_button()
			_proceed_to_prep()
			return
		var players: Variant = data.get("players", [])
		if players is Array:
			for p in players:
				if p is Dictionary and str(p.get("id", "")) != GameStateManager.human_player_id:
					var now_ready := bool(p.get("is_turn_ready", false))
					if now_ready and not _p2_ready:
						ChiptuneAudioManager.play_turn_ready()
					_p2_ready = now_ready
					_update_opponent_button()
	)


func _on_ready_pressed() -> void:
	if _p1_ready:
		return
	_p1_ready = true
	ChiptuneAudioManager.play_turn_ready()
	if _p1_ready_btn != null:
		_p1_ready_btn.text = LocalizationManager.t("ready_exclaim")
		_p1_ready_btn.disabled = true
	if not GameStateManager.match_id.is_empty() and not GameStateManager.is_practice_match:
		NetworkManager.mark_ready(GameStateManager.match_id, func(ok: bool, _code: int, payload: Dictionary) -> void:
			if ok and str(payload.get("status", "")) == "PREPARATION":
				_p2_ready = true
				_update_opponent_button()
				_proceed_to_prep()
		)
	else:
		if not GameStateManager.match_id.is_empty():
			NetworkManager.mark_ready(GameStateManager.match_id)
		_proceed_to_prep()


func _proceed_to_prep() -> void:
	if _transitioned:
		return
	_transitioned = true
	if _ready_poll_timer != null:
		_ready_poll_timer.stop()
	GameStateManager.go_to_screen(3)


func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.texture = STAGE_TEX
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.position = Vector2(-280, 0)
	bg.size = Vector2(1328, 1376)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bg)

	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.05, 0.10, 0.52)
	dim.size = Vector2(768, 1376)
	add_child(dim)

	var banner := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color(0.05, 0.09, 0.14, 0.90), Color("#3BF5FF"), 4, 18, 0.65, 16),
		Vector2(66, 56),
		Vector2(636, 114)
	)
	add_child(banner)

	var match_lbl := UIStyleFactory.make_label(LocalizationManager.t("match_word"), 42, Color("#FFD95A"), true, HORIZONTAL_ALIGNMENT_RIGHT)
	match_lbl.position = Vector2(20, 8)
	match_lbl.size = Vector2(292, 98)
	banner.add_child(match_lbl)

	var found_lbl := UIStyleFactory.make_label(LocalizationManager.t("found_word"), 42, Color("#56F8FF"), true, HORIZONTAL_ALIGNMENT_LEFT)
	found_lbl.position = Vector2(332, 8)
	found_lbl.size = Vector2(292, 98)
	banner.add_child(found_lbl)

	var arena_pill := UIStyleFactory.make_panel(
		UIStyleFactory.panel_box(Color("#1A2332"), Color("#4D5F78"), 2, 18, Color(0, 0, 0, 0.5), 8, Vector2(0, 3)),
		Vector2(160, 196),
		Vector2(448, 46)
	)
	add_child(arena_pill)
	var arena_lbl := UIStyleFactory.make_label(LocalizationManager.tf("arena_fmt", [LocalizationManager.localize_tier(GameStateManager.arena_name, false)]), 16, Color("#DCE6F5"), false, HORIZONTAL_ALIGNMENT_CENTER)
	arena_lbl.position = Vector2(8, 2)
	arena_lbl.size = Vector2(432, 42)
	arena_pill.add_child(arena_lbl)

	# P1 Diagonal Card
	var p1_card := DiagonalCardP1.new()
	p1_card.position = Vector2(54, 286)
	p1_card.size = Vector2(578, 396)
	add_child(p1_card)

	var p1_av_frame := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#00E5FF"), Color("#68F9FF"), 3, 14, 0.65, 14),
		Vector2(34, 42),
		Vector2(168, 168)
	)
	p1_card.add_child(p1_av_frame)
	var p1_av := TextureRect.new()
	p1_av.texture = AVATAR_BEAR if GameStateManager.player_avatar == "avatar_bear_raider" else AVATAR_BULL
	p1_av.position = Vector2(6, 6)
	p1_av.size = Vector2(156, 156)
	p1_av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p1_av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p1_av.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p1_av_frame.add_child(p1_av)

	var p1_tag := UIStyleFactory.make_label(LocalizationManager.t("player_1"), 16, Color("#56F5FF"), false)
	p1_tag.position = Vector2(220, 42)
	p1_tag.size = Vector2(220, 26)
	p1_card.add_child(p1_tag)

	var p1_name := UIStyleFactory.make_label(GameStateManager.player_name, 20, Color.WHITE, true)
	p1_name.position = Vector2(220, 74)
	p1_name.size = Vector2(290, 34)
	p1_card.add_child(p1_name)

	var p1_trophy_pill := UIStyleFactory.make_panel(
		UIStyleFactory.panel_box(Color("#121A24"), Color("#D9A84E"), 2, 22, Color(0, 0, 0, 0.45), 6, Vector2(0, 2)),
		Vector2(218, 134),
		Vector2(184, 52)
	)
	p1_card.add_child(p1_trophy_pill)
	var p1_ti := TextureRect.new()
	p1_ti.texture = ICON_TROPHY
	p1_ti.position = Vector2(18, 10)
	p1_ti.size = Vector2(32, 32)
	p1_ti.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p1_ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p1_ti.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p1_trophy_pill.add_child(p1_ti)
	var p1_tv := UIStyleFactory.make_label(UIStyleFactory.format_int_commas(GameStateManager.trophies), 22, Color("#FFD54F"), false)
	p1_tv.position = Vector2(60, 4)
	p1_tv.size = Vector2(114, 44)
	p1_trophy_pill.add_child(p1_tv)

	_p1_ready_btn = Button.new()
	_p1_ready_btn.position = Vector2(38, 226)
	_p1_ready_btn.size = Vector2(236, 76)
	_p1_ready_btn.text = LocalizationManager.t("ready")
	UIStyleFactory.apply_arcade_button(
		_p1_ready_btn,
		UIStyleFactory.solid_arcade_button(Color("#00E676"), Color("#008F48"), Color("#006A35"), 12, 8, 0.5),
		UIStyleFactory.solid_arcade_button(Color("#00C464"), Color("#006A35"), Color("#004A25"), 12, 3, 0.25),
		UIStyleFactory.solid_arcade_button(Color("#1AF288"), Color("#00A452"), Color("#006A35"), 12, 8, 0.65),
		Color("#061C12"),
		20
	)
	_p1_ready_btn.pressed.connect(_on_ready_pressed)
	p1_card.add_child(_p1_ready_btn)

	# P2 Diagonal Card
	var p2_card := DiagonalCardP2.new()
	p2_card.position = Vector2(138, 692)
	p2_card.size = Vector2(578, 376)
	add_child(p2_card)

	var p2_av_frame := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#F038B8"), Color("#FF7AD9"), 3, 14, 0.65, 14),
		Vector2(382, 42),
		Vector2(162, 162)
	)
	p2_card.add_child(p2_av_frame)
	var p2_av := TextureRect.new()
	p2_av.texture = AVATAR_BEAR
	p2_av.position = Vector2(6, 6)
	p2_av.size = Vector2(150, 150)
	p2_av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p2_av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p2_av.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p2_av_frame.add_child(p2_av)

	var p2_name := UIStyleFactory.make_label(GameStateManager.opponent_name, 19, Color.WHITE, true, HORIZONTAL_ALIGNMENT_RIGHT)
	p2_name.position = Vector2(226, 214)
	p2_name.size = Vector2(320, 34)
	p2_card.add_child(p2_name)

	_p2_status_btn = Button.new()
	_p2_status_btn.position = Vector2(138, 270)
	_p2_status_btn.size = Vector2(218, 74)
	_p2_status_btn.disabled = true
	_p2_status_btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p2_card.add_child(_p2_status_btn)

	var p2_trophy_pill := UIStyleFactory.make_panel(
		UIStyleFactory.panel_box(Color("#121A24"), Color("#D9A84E"), 2, 22, Color(0, 0, 0, 0.45), 6, Vector2(0, 2)),
		Vector2(368, 280),
		Vector2(180, 52)
	)
	p2_card.add_child(p2_trophy_pill)
	var p2_ti := TextureRect.new()
	p2_ti.texture = ICON_TROPHY
	p2_ti.position = Vector2(16, 10)
	p2_ti.size = Vector2(32, 32)
	p2_ti.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p2_ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p2_ti.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p2_trophy_pill.add_child(p2_ti)
	var p2_tv := UIStyleFactory.make_label(UIStyleFactory.format_int_commas(GameStateManager.opponent_trophies), 22, Color("#FFD54F"), false)
	p2_tv.position = Vector2(58, 4)
	p2_tv.size = Vector2(114, 44)
	p2_trophy_pill.add_child(p2_tv)

	var vs_badge := NeonVSBadge.new()
	vs_badge.position = Vector2(218, 520)
	vs_badge.size = Vector2(332, 310)
	add_child(vs_badge)

	var asset_dock := UIStyleFactory.make_panel(
		UIStyleFactory.panel_box(Color(0.08, 0.12, 0.18, 0.94), Color("#465970"), 3, 18, Color(0, 0, 0, 0.5), 10, Vector2(0, 4)),
		Vector2(62, 1106),
		Vector2(644, 110)
	)
	add_child(asset_dock)

	for i in range(mini(4, GameStateManager.assets_state.size())):
		var a := GameStateManager.assets_state[i]
		var ix := 16.0 + float(i) * 156.0
		var icon := TextureRect.new()
		icon.texture = _pick_asset_icon(a)
		icon.position = Vector2(ix + 44, 10)
		icon.size = Vector2(58, 58)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		asset_dock.add_child(icon)
		var lbl := UIStyleFactory.make_label("[ %s ]" % str(a.get("short_label", "STNK")), 15, Color("#DCE8F6"), false, HORIZONTAL_ALIGNMENT_CENTER)
		lbl.position = Vector2(ix, 72)
		lbl.size = Vector2(146, 28)
		asset_dock.add_child(lbl)

	_bar = CountdownBar.new()
	_bar.position = Vector2(62, 1260)
	_bar.size = Vector2(560, 62)
	add_child(_bar)

	_bar_lbl = UIStyleFactory.make_label(LocalizationManager.tf("preparing_charts_fmt", [5]), 19, Color.WHITE, false, HORIZONTAL_ALIGNMENT_CENTER)
	_bar_lbl.position = Vector2(62, 1260)
	_bar_lbl.size = Vector2(548, 62)
	add_child(_bar_lbl)

	_ring = CountdownRing.new()
	_ring.value_text = "5"
	_ring.position = Vector2(604, 1240)
	_ring.size = Vector2(104, 104)
	add_child(_ring)
