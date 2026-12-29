extends Control

const STAGE_TEX := preload("res://assets/stages/stage_basement_garage.png")
const ICON_COIN := preload("res://assets/ui/icons/coin.png")
const ICON_GEM := preload("res://assets/ui/icons/gem.png")
const ICON_TROPHY := preload("res://assets/ui/icons/trophy.png")
const ICON_SETTINGS := preload("res://assets/ui/icons/icon_settings.png")
const ICON_KEY := preload("res://assets/ui/icons/key_icon.png")
const ICON_TAB_STATS := preload("res://assets/ui/icons/tab_stats.png")
const ICON_TAB_DUEL := preload("res://assets/ui/icons/tab_duel.png")
const ICON_TAB_RANKS := preload("res://assets/ui/icons/tab_ranks.png")
const ICON_LOCK := preload("res://assets/ui/icons/lock_icon.png")
const AVATAR_BULL := preload("res://assets/ui/avatars/avatar_bull_runner.png")
const AVATAR_BEAR := preload("res://assets/ui/avatars/avatar_bear_raider.png")

var _name_lbl: Label
var _lvl_lbl: Label
var _avatar_rect: TextureRect
var _coin_lbl: Label
var _gem_lbl: Label
var _trophy_lbl: Label
var _tier_lbl: Label
var _tier_bar: GradientProgressBar
const QUEUE_BOT_FALLBACK_SEC: float = 15.0

var _overlay: Control
var _queue_poll_timer: Timer
var _queue_timer_lbl: Label
var _queue_elapsed: float = 0.0
var _is_searching: bool = false
var _selected_avatar: String = "avatar_bull_runner"


class GradientProgressBar extends Control:
	var progress: float = 0.78

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#18212C")
		bg.border_color = Color("#465970")
		bg.set_border_width_all(2)
		bg.set_corner_radius_all(int(size.y * 0.5))
		bg.draw(get_canvas_item(), r)

		var pad := 4.0
		var fill_w := maxf((size.x - pad * 2.0) * progress, size.y)
		var fill_h := size.y - pad * 2.0
		var r_end := fill_h * 0.5
		var c1 := Color("#23A89A")
		var c2 := Color("#F4C453")
		draw_circle(Vector2(pad + r_end, pad + r_end), r_end, c1)
		var inner_x := pad + r_end
		var inner_w := maxf(fill_w - fill_h, 0.0)
		var steps := 24
		for i in range(steps):
			var t := float(i) / float(steps - 1)
			var x0 := inner_x + inner_w * float(i) / float(steps)
			var sw := (inner_w / float(steps)) + 1.0
			draw_rect(Rect2(Vector2(x0, pad), Vector2(sw, fill_h)), c1.lerp(c2, t))
		draw_rect(Rect2(Vector2(inner_x, pad), Vector2(inner_w, fill_h * 0.35)), Color(1, 1, 1, 0.22))


class BullCircleIcon extends Control:
	func _draw() -> void:
		var c := size * 0.5
		var rad := size.x * 0.5
		draw_circle(c, rad, Color("#202B3A"))
		draw_arc(c, rad - 1.5, 0.0, TAU, 36, Color("#566A82"), 3.0, true)
		var ox := c.x
		var oy := c.y + 4.0
		draw_colored_polygon(PackedVector2Array([Vector2(ox - 24, oy - 12), Vector2(ox - 32, oy - 28), Vector2(ox - 12, oy - 20)]), Color("#C6A888"))
		draw_colored_polygon(PackedVector2Array([Vector2(ox + 24, oy - 12), Vector2(ox + 32, oy - 28), Vector2(ox + 12, oy - 20)]), Color("#C6A888"))
		draw_circle(Vector2(ox - 22, oy - 6), 8.0, Color("#5A3B2E"))
		draw_circle(Vector2(ox + 22, oy - 6), 8.0, Color("#5A3B2E"))
		draw_rect(Rect2(Vector2(ox - 17, oy - 16), Vector2(34, 32)), Color("#6F4736"))
		draw_rect(Rect2(Vector2(ox - 12, oy - 16), Vector2(24, 12)), Color("#845742"))
		draw_rect(Rect2(Vector2(ox - 12, oy - 5), Vector2(6, 5)), Color("#141923"))
		draw_rect(Rect2(Vector2(ox + 6, oy - 5), Vector2(6, 5)), Color("#141923"))
		draw_rect(Rect2(Vector2(ox - 10, oy - 4), Vector2(2, 2)), Color.WHITE)
		draw_rect(Rect2(Vector2(ox + 8, oy - 4), Vector2(2, 2)), Color.WHITE)
		draw_rect(Rect2(Vector2(ox - 13, oy + 4), Vector2(26, 15)), Color("#A97B62"))
		draw_rect(Rect2(Vector2(ox - 9, oy + 9), Vector2(5, 6)), Color("#2A1B16"))
		draw_rect(Rect2(Vector2(ox + 4, oy + 9), Vector2(5, 6)), Color("#2A1B16"))
		draw_arc(Vector2(ox, oy + 17), 6.0, 0.0, PI, 16, Color("#D6C08A"), 2.5, true)


class CrossedSwordsIcon extends Control:
	func _draw() -> void:
		var c := size * 0.5
		draw_line(c + Vector2(-18, 16), c + Vector2(18, -18), Color("#DDE8F2"), 6.0)
		draw_line(c + Vector2(-16, 14), c + Vector2(16, -16), Color("#90A4AE"), 2.0)
		draw_line(c + Vector2(-20, 4), c + Vector2(-6, 18), Color("#C98E34"), 5.0)
		draw_line(c + Vector2(18, 16), c + Vector2(-18, -18), Color("#F0F6FC"), 6.0)
		draw_line(c + Vector2(16, 14), c + Vector2(-16, -16), Color("#9EB4C2"), 2.0)
		draw_line(c + Vector2(20, 4), c + Vector2(6, 18), Color("#FFC93C"), 5.0)
		draw_line(c + Vector2(-14, 12), c + Vector2(-21, 19), Color("#6D4C2B"), 5.0)
		draw_line(c + Vector2(14, 12), c + Vector2(21, 19), Color("#6D4C2B"), 5.0)


class PixelBotIcon extends Control:
	func _draw() -> void:
		var c := size * 0.5
		draw_line(c + Vector2(0, -24), c + Vector2(0, -14), Color("#9FB2C6"), 3.0)
		draw_circle(c + Vector2(0, -25), 4.0, Color("#FF4660"))
		draw_rect(Rect2(c + Vector2(-25, -8), Vector2(6, 14)), Color("#5A7188"))
		draw_rect(Rect2(c + Vector2(19, -8), Vector2(6, 14)), Color("#5A7188"))
		draw_rect(Rect2(c + Vector2(-19, -15), Vector2(38, 30)), Color("#CFDCE8"))
		draw_rect(Rect2(c + Vector2(-19, -15), Vector2(38, 30)), Color("#1B2432"), false, 3.0)
		draw_rect(Rect2(c + Vector2(-14, -9), Vector2(28, 16)), Color("#162130"))
		draw_rect(Rect2(c + Vector2(-9, -4), Vector2(6, 6)), Color("#3BFAFF"))
		draw_rect(Rect2(c + Vector2(3, -4), Vector2(6, 6)), Color("#3BFAFF"))
		draw_rect(Rect2(c + Vector2(-8, 10), Vector2(16, 3)), Color("#1B2432"))


class ActiveTabBar extends Control:
	func _draw() -> void:
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#13303C")
		bg.border_color = Color("#00F0FF")
		bg.border_width_left = 3
		bg.border_width_top = 4
		bg.border_width_right = 3
		bg.border_width_bottom = 0
		bg.corner_radius_top_left = 14
		bg.corner_radius_top_right = 14
		bg.shadow_color = Color(0.0, 0.94, 1.0, 0.45)
		bg.shadow_size = 12
		bg.draw(get_canvas_item(), Rect2(Vector2.ZERO, size))


func _ready() -> void:
	ChiptuneAudioManager.play_lobby_bgm()
	_build_ui()
	_queue_poll_timer = Timer.new()
	_queue_poll_timer.wait_time = 2.0
	_queue_poll_timer.timeout.connect(_poll_matchmaking)
	add_child(_queue_poll_timer)

	GameStateManager.profile_updated.connect(_refresh_profile)
	if NetworkManager.config_ready:
		_on_runtime_config_ready()
	else:
		NetworkManager.runtime_config_loaded.connect(_on_runtime_config_ready, CONNECT_ONE_SHOT)


func _on_runtime_config_ready() -> void:
	_bootstrap_session()
	NetworkManager.fetch_config(func(ok: bool, _code: int, payload: Dictionary) -> void:
		if ok:
			GameStateManager.apply_config_payload(payload)
	)


func _bootstrap_session() -> void:
	if GameStateManager.auth_token.is_empty():
		_create_guest_session()
		return
	NetworkManager.fetch_profile(func(ok: bool, code: int, payload: Dictionary) -> void:
		if ok:
			GameStateManager.apply_profile_payload(payload)
		elif code == 401:
			GameStateManager.clear_auth_token()
			_create_guest_session()
	)


func _create_guest_session() -> void:
	NetworkManager.auth_guest(func(ok: bool, _code: int, payload: Dictionary) -> void:
		if ok:
			GameStateManager.apply_auth_payload(payload)
	)


func _avatar_texture(avatar_key: String) -> Texture2D:
	if avatar_key == "avatar_bear_raider":
		return AVATAR_BEAR
	return AVATAR_BULL


func _refresh_profile() -> void:
	if _name_lbl != null:
		_name_lbl.text = GameStateManager.player_name
	if _lvl_lbl != null:
		_lvl_lbl.text = LocalizationManager.tf("lvl_fmt", [GameStateManager.player_level])
	if _avatar_rect != null:
		_avatar_rect.texture = _avatar_texture(GameStateManager.player_avatar)
	if _coin_lbl != null:
		_coin_lbl.text = UIStyleFactory.format_int_commas(GameStateManager.coins)
	if _gem_lbl != null:
		_gem_lbl.text = str(GameStateManager.gems)
	if _trophy_lbl != null:
		_trophy_lbl.text = UIStyleFactory.format_int_commas(GameStateManager.trophies)
	if _tier_lbl != null:
		_tier_lbl.text = LocalizationManager.localize_tier(GameStateManager.rank_tier, true)
	if _tier_bar != null:
		_tier_bar.progress = GameStateManager.get_tier_progress()
		_tier_bar.queue_redraw()


func _start_vs_ai() -> void:
	ChiptuneAudioManager.play_click()
	GameStateManager.reset_match_assets()
	GameStateManager.is_practice_match = true
	NetworkManager.start_practice_match(func(ok: bool, _code: int, payload: Dictionary) -> void:
		if ok:
			GameStateManager.apply_match_payload(payload)
		GameStateManager.go_to_screen(2)
	)


func _start_ranked_duel() -> void:
	ChiptuneAudioManager.play_click()
	GameStateManager.reset_match_assets()
	GameStateManager.is_practice_match = false
	NetworkManager.join_matchmaking(func(ok: bool, _code: int, payload: Dictionary) -> void:
		if not ok:
			GameStateManager.go_to_screen(2)
			return
		var st := str(payload.get("status", ""))
		if st == "MATCH_FOUND":
			var mid := str(payload.get("match_id", ""))
			if payload.has("match") and payload["match"] is Dictionary:
				GameStateManager.apply_match_payload(payload["match"])
				GameStateManager.go_to_screen(2)
			elif not mid.is_empty():
				NetworkManager.fetch_match(mid, func(mok: bool, _mcode: int, mpayload: Dictionary) -> void:
					if mok:
						GameStateManager.apply_match_payload(mpayload)
					GameStateManager.go_to_screen(2)
				)
			else:
				GameStateManager.go_to_screen(2)
		elif st == "QUEUED":
			_is_searching = true
			_queue_elapsed = 0.0
			_queue_poll_timer.start()
			_show_queue_modal()
		else:
			GameStateManager.go_to_screen(2)
	)


func _process(delta: float) -> void:
	if not _is_searching:
		return
	_queue_elapsed += delta
	var elapsed_sec := int(floor(_queue_elapsed))
	var remain_sec := maxi(0, int(ceil(QUEUE_BOT_FALLBACK_SEC - _queue_elapsed)))
	if _queue_timer_lbl != null:
		_queue_timer_lbl.text = LocalizationManager.tf("search_timer_fmt", [elapsed_sec, remain_sec])
	if _queue_elapsed >= QUEUE_BOT_FALLBACK_SEC:
		_is_searching = false
		_queue_poll_timer.stop()
		_queue_timer_lbl = null
		_close_overlay()
		NetworkManager.cancel_matchmaking()
		_start_vs_ai()


func _poll_matchmaking() -> void:
	if not _is_searching:
		_queue_poll_timer.stop()
		return
	NetworkManager.check_matchmaking_status(func(ok: bool, _code: int, payload: Dictionary) -> void:
		if not ok:
			return
		if str(payload.get("status", "")) == "MATCH_FOUND":
			_is_searching = false
			_queue_poll_timer.stop()
			_close_overlay()
			var mid := str(payload.get("match_id", ""))
			if payload.has("match") and payload["match"] is Dictionary:
				GameStateManager.apply_match_payload(payload["match"])
				GameStateManager.go_to_screen(2)
			elif not mid.is_empty():
				NetworkManager.fetch_match(mid, func(mok: bool, _mcode: int, mpayload: Dictionary) -> void:
					if mok:
						GameStateManager.apply_match_payload(mpayload)
					GameStateManager.go_to_screen(2)
				)
			else:
				GameStateManager.go_to_screen(2)
	)


func _close_overlay() -> void:
	_queue_timer_lbl = null
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null


func _make_modal(title: String, height: float = 540.0) -> Panel:
	_close_overlay()
	_overlay = Control.new()
	_overlay.size = Vector2(768, 1376)
	add_child(_overlay)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.08, 0.78)
	backdrop.size = Vector2(768, 1376)
	_overlay.add_child(backdrop)

	var panel := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0D1524"), Color("#3BF5FF"), 3, 20, 0.6, 14),
		Vector2(64, (1376.0 - height) * 0.5),
		Vector2(640, height)
	)
	_overlay.add_child(panel)

	var hdr := UIStyleFactory.make_label(title, 22, Color("#56F8FF"), true, HORIZONTAL_ALIGNMENT_CENTER)
	hdr.position = Vector2(20, 24)
	hdr.size = Vector2(600, 38)
	panel.add_child(hdr)

	var sep := ColorRect.new()
	sep.color = Color("#2C3E56")
	sep.position = Vector2(28, 74)
	sep.size = Vector2(584, 2)
	panel.add_child(sep)

	return panel


func _add_close_button(panel: Panel, text: String = "", on_close: Callable = Callable()) -> void:
	var btn := Button.new()
	btn.position = Vector2(180, panel.size.y - 86)
	btn.size = Vector2(280, 60)
	btn.text = LocalizationManager.t("close") if text.is_empty() else text
	UIStyleFactory.apply_arcade_button(
		btn,
		UIStyleFactory.neon_outline_button(Color("#1A2436"), Color("#567090"), 12, 6, 0.35),
		UIStyleFactory.neon_outline_button(Color("#111926"), Color("#445B78"), 12, 3, 0.2),
		UIStyleFactory.neon_outline_button(Color("#243248"), Color("#7A98BC"), 12, 6, 0.5),
		Color.WHITE,
		16
	)
	btn.pressed.connect(func() -> void:
		if on_close.is_valid():
			on_close.call()
		_close_overlay()
	)
	panel.add_child(btn)


func _show_queue_modal() -> void:
	var panel := _make_modal(LocalizationManager.t("search_title"), 380.0)
	var sub := UIStyleFactory.make_label(LocalizationManager.t("search_sub"), 18, Color("#DCE6F5"), false, HORIZONTAL_ALIGNMENT_CENTER)
	sub.position = Vector2(30, 106)
	sub.size = Vector2(580, 74)
	panel.add_child(sub)
	_queue_timer_lbl = UIStyleFactory.make_label(
		LocalizationManager.tf("search_timer_fmt", [0, int(QUEUE_BOT_FALLBACK_SEC)]),
		16,
		Color("#56F8FF"),
		false,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	_queue_timer_lbl.position = Vector2(30, 194)
	_queue_timer_lbl.size = Vector2(580, 36)
	panel.add_child(_queue_timer_lbl)
	_add_close_button(panel, LocalizationManager.t("cancel"), func() -> void:
		_is_searching = false
		_queue_elapsed = 0.0
		_queue_timer_lbl = null
		_queue_poll_timer.stop()
		NetworkManager.cancel_matchmaking()
	)


func _show_coming_soon(feature: String) -> void:
	ChiptuneAudioManager.play_click()
	var panel := _make_modal(feature, 320.0)
	var msg := UIStyleFactory.make_label(LocalizationManager.t("coming_soon"), 19, Color("#FFD54F"), false, HORIZONTAL_ALIGNMENT_CENTER)
	msg.position = Vector2(30, 118)
	msg.size = Vector2(580, 60)
	panel.add_child(msg)
	_add_close_button(panel)


func _show_stats_modal() -> void:
	ChiptuneAudioManager.play_click()
	var panel := _make_modal(LocalizationManager.t("stats_title"), 620.0)
	var loading := UIStyleFactory.make_label(LocalizationManager.t("stats_loading"), 17, Color("#9BB0C6"), false, HORIZONTAL_ALIGNMENT_CENTER)
	loading.position = Vector2(30, 110)
	loading.size = Vector2(580, 40)
	panel.add_child(loading)
	_add_close_button(panel)

	NetworkManager.fetch_match_history(func(ok: bool, _code: int, payload: Dictionary) -> void:
		if _overlay == null:
			return
		loading.queue_free()
		var rows: Array = []
		if ok and payload.get("data") is Array:
			rows = payload["data"]
		if rows.is_empty():
			var empty_msg := "No matches played yet." if ok else "Backend offline — connect in Settings\nto view your match history."
			var empty_lbl := UIStyleFactory.make_label(empty_msg, 18, Color("#9BB0C6"), false, HORIZONTAL_ALIGNMENT_CENTER)
			empty_lbl.position = Vector2(30, 180)
			empty_lbl.size = Vector2(580, 90)
			panel.add_child(empty_lbl)
			return
		var shown := mini(rows.size(), 6)
		for i in range(shown):
			var item: Dictionary = rows[i]
			var row_box := UIStyleFactory.make_panel(
				UIStyleFactory.panel_box(Color("#151F30"), Color("#334760"), 2, 10, Color(0, 0, 0, 0.3), 4, Vector2(0, 2)),
				Vector2(32, 98 + float(i) * 68),
				Vector2(576, 56)
			)
			panel.add_child(row_box)
			var arena := str(item.get("arena", "ARENA"))
			var status := str(item.get("result", item.get("status", "DONE")))
			var col := Color("#6BF7A8") if status.contains("WIN") else (Color("#FF6B8A") if status.contains("LOSS") else Color("#DCE6F5"))
			var l_lbl := UIStyleFactory.make_label(arena, 16, Color.WHITE, false)
			l_lbl.position = Vector2(18, 6)
			l_lbl.size = Vector2(390, 44)
			row_box.add_child(l_lbl)
			var r_lbl := UIStyleFactory.make_label(status, 16, col, false, HORIZONTAL_ALIGNMENT_RIGHT)
			r_lbl.position = Vector2(390, 6)
			r_lbl.size = Vector2(168, 44)
			row_box.add_child(r_lbl)
	)


func _show_ranks_modal() -> void:
	ChiptuneAudioManager.play_click()
	var panel := _make_modal(LocalizationManager.t("ranks_title"), 620.0)
	var loading := UIStyleFactory.make_label(LocalizationManager.t("ranks_loading"), 17, Color("#9BB0C6"), false, HORIZONTAL_ALIGNMENT_CENTER)
	loading.position = Vector2(30, 110)
	loading.size = Vector2(580, 40)
	panel.add_child(loading)
	_add_close_button(panel)

	NetworkManager.fetch_leaderboard(func(ok: bool, _code: int, payload: Dictionary) -> void:
		if _overlay == null:
			return
		loading.queue_free()
		var rows: Array = []
		if ok and payload.get("data") is Array:
			rows = payload["data"]
		if rows.is_empty():
			var empty_msg := "No ranked players yet." if ok else "Backend offline — connect in Settings\nto view the live leaderboard."
			var empty_lbl := UIStyleFactory.make_label(empty_msg, 18, Color("#9BB0C6"), false, HORIZONTAL_ALIGNMENT_CENTER)
			empty_lbl.position = Vector2(30, 180)
			empty_lbl.size = Vector2(580, 90)
			panel.add_child(empty_lbl)
			return
		var shown := mini(rows.size(), 6)
		for i in range(shown):
			var item: Dictionary = rows[i]
			var row_box := UIStyleFactory.make_panel(
				UIStyleFactory.panel_box(Color("#151F30"), Color("#334760"), 2, 10, Color(0, 0, 0, 0.3), 4, Vector2(0, 2)),
				Vector2(32, 98 + float(i) * 68),
				Vector2(576, 56)
			)
			panel.add_child(row_box)
			var rk := int(item.get("rank", i + 1))
			var nm := str(item.get("name", "PLAYER"))
			var tr := int(item.get("trophies", 0))
			var l_lbl := UIStyleFactory.make_label("#%d  %s" % [rk, nm], 17, Color("#FFD54F") if rk == 1 else Color.WHITE, false)
			l_lbl.position = Vector2(18, 6)
			l_lbl.size = Vector2(390, 44)
			row_box.add_child(l_lbl)
			var r_lbl := UIStyleFactory.make_label(UIStyleFactory.format_int_commas(tr), 17, Color("#56F8FF"), false, HORIZONTAL_ALIGNMENT_RIGHT)
			r_lbl.position = Vector2(400, 6)
			r_lbl.size = Vector2(158, 44)
			row_box.add_child(r_lbl)
	)


func _show_profile_modal() -> void:
	ChiptuneAudioManager.play_click()
	var panel := _make_modal(LocalizationManager.t("profile_title"), 560.0)
	_selected_avatar = GameStateManager.player_avatar

	var nl := UIStyleFactory.make_label(LocalizationManager.t("display_name"), 16, Color("#9BB0C6"), true)
	nl.position = Vector2(40, 98)
	nl.size = Vector2(360, 26)
	panel.add_child(nl)

	var name_edit := LineEdit.new()
	name_edit.text = GameStateManager.player_name
	name_edit.max_length = 32
	name_edit.position = Vector2(40, 130)
	name_edit.size = Vector2(560, 52)
	name_edit.add_theme_font_override("font", UIStyleFactory.mono_font())
	name_edit.add_theme_font_size_override("font_size", 20)
	panel.add_child(name_edit)

	var al := UIStyleFactory.make_label(LocalizationManager.t("profile_image"), 16, Color("#9BB0C6"), true)
	al.position = Vector2(40, 204)
	al.size = Vector2(360, 26)
	panel.add_child(al)

	var bull_btn := Button.new()
	bull_btn.position = Vector2(110, 240)
	bull_btn.size = Vector2(170, 140)
	bull_btn.text = ""
	panel.add_child(bull_btn)

	var bull_img := TextureRect.new()
	bull_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bull_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bull_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bull_img.texture = AVATAR_BULL
	bull_img.position = Vector2(39, 12)
	bull_img.size = Vector2(92, 92)
	bull_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bull_btn.add_child(bull_img)

	var bull_lbl := UIStyleFactory.make_label(LocalizationManager.t("avatar_bull"), 15, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	bull_lbl.position = Vector2(8, 108)
	bull_lbl.size = Vector2(154, 24)
	bull_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bull_btn.add_child(bull_lbl)

	var bear_btn := Button.new()
	bear_btn.position = Vector2(360, 240)
	bear_btn.size = Vector2(170, 140)
	bear_btn.text = ""
	panel.add_child(bear_btn)

	var bear_img := TextureRect.new()
	bear_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bear_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bear_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bear_img.texture = AVATAR_BEAR
	bear_img.position = Vector2(39, 12)
	bear_img.size = Vector2(92, 92)
	bear_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bear_btn.add_child(bear_img)

	var bear_lbl := UIStyleFactory.make_label(LocalizationManager.t("avatar_bear"), 15, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	bear_lbl.position = Vector2(8, 108)
	bear_lbl.size = Vector2(154, 24)
	bear_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bear_btn.add_child(bear_lbl)

	var refresh_choice := func(sel: String) -> void:
		var bull_sel := (sel == "avatar_bull_runner")
		UIStyleFactory.apply_arcade_button(
			bull_btn,
			UIStyleFactory.neon_outline_button(Color("#0E2A33") if bull_sel else Color("#141C2B"), Color("#3BF5FF") if bull_sel else Color("#3E5066"), 14, 6, 0.55 if bull_sel else 0.15),
			UIStyleFactory.neon_outline_button(Color("#0E2A33"), Color("#3BF5FF"), 14, 3, 0.25),
			UIStyleFactory.neon_outline_button(Color("#163844"), Color("#6BF8FF"), 14, 6, 0.65),
			Color.WHITE,
			15
		)
		UIStyleFactory.apply_arcade_button(
			bear_btn,
			UIStyleFactory.neon_outline_button(Color("#26122E") if not bull_sel else Color("#141C2B"), Color("#F038B8") if not bull_sel else Color("#3E5066"), 14, 6, 0.55 if not bull_sel else 0.15),
			UIStyleFactory.neon_outline_button(Color("#26122E"), Color("#F038B8"), 14, 3, 0.25),
			UIStyleFactory.neon_outline_button(Color("#361842"), Color("#FF7AD9"), 14, 6, 0.65),
			Color.WHITE,
			15
		)
	refresh_choice.call(_selected_avatar)

	bull_btn.pressed.connect(func() -> void:
		_selected_avatar = "avatar_bull_runner"
		refresh_choice.call(_selected_avatar)
	)
	bear_btn.pressed.connect(func() -> void:
		_selected_avatar = "avatar_bear_raider"
		refresh_choice.call(_selected_avatar)
	)

	var err_lbl := UIStyleFactory.make_label("", 16, Color("#FF6B8A"), false, HORIZONTAL_ALIGNMENT_CENTER)
	err_lbl.position = Vector2(40, 392)
	err_lbl.size = Vector2(560, 28)
	panel.add_child(err_lbl)

	var save_btn := Button.new()
	save_btn.position = Vector2(40, 424)
	save_btn.size = Vector2(270, 60)
	save_btn.text = LocalizationManager.t("save")
	UIStyleFactory.apply_arcade_button(
		save_btn,
		UIStyleFactory.solid_arcade_button(Color("#00C86B"), Color("#00743D"), Color("#005C30"), 12, 7, 0.5),
		UIStyleFactory.solid_arcade_button(Color("#00A859"), Color("#005C30"), Color("#004222"), 12, 3, 0.25),
		UIStyleFactory.solid_arcade_button(Color("#0AE07D"), Color("#008245"), Color("#005C30"), 12, 7, 0.65),
		Color.WHITE,
		17
	)
	save_btn.pressed.connect(func() -> void:
		var new_name := name_edit.text.strip_edges()
		if new_name.length() < 2:
			err_lbl.text = LocalizationManager.t("err_name_short")
			return
		save_btn.disabled = true
		var fields := {"name": new_name, "avatar": _selected_avatar}
		if GameStateManager.auth_token.is_empty():
			GameStateManager.player_name = new_name
			GameStateManager.player_avatar = _selected_avatar
			GameStateManager.profile_updated.emit()
			_close_overlay()
			return
		NetworkManager.update_profile(fields, func(ok: bool, _code: int, payload: Dictionary) -> void:
			save_btn.disabled = false
			if ok:
				GameStateManager.apply_profile_payload(payload)
				_close_overlay()
			else:
				err_lbl.text = str(payload.get("message", LocalizationManager.t("err_profile_update")))
		)
	)
	panel.add_child(save_btn)

	var cancel_btn := Button.new()
	cancel_btn.position = Vector2(330, 424)
	cancel_btn.size = Vector2(270, 60)
	cancel_btn.text = LocalizationManager.t("cancel")
	UIStyleFactory.apply_arcade_button(
		cancel_btn,
		UIStyleFactory.neon_outline_button(Color("#1A2436"), Color("#567090"), 12, 6, 0.35),
		UIStyleFactory.neon_outline_button(Color("#111926"), Color("#445B78"), 12, 3, 0.2),
		UIStyleFactory.neon_outline_button(Color("#243248"), Color("#7A98BC"), 12, 6, 0.5),
		Color.WHITE,
		16
	)
	cancel_btn.pressed.connect(_close_overlay)
	panel.add_child(cancel_btn)


func _show_settings_modal() -> void:
	ChiptuneAudioManager.play_click()
	var panel := _make_modal(LocalizationManager.t("settings_title"), 610.0)
	var status_txt := LocalizationManager.t("online") if GameStateManager.backend_online else LocalizationManager.t("offline")
	var status_col := Color("#6BF7A8") if GameStateManager.backend_online else Color("#FFD54F")
	var st_lbl := UIStyleFactory.make_label(LocalizationManager.tf("backend_fmt", [status_txt]), 17, status_col, false, HORIZONTAL_ALIGNMENT_CENTER)
	st_lbl.position = Vector2(28, 92)
	st_lbl.size = Vector2(584, 30)
	panel.add_child(st_lbl)

	var acct_txt := ("GUEST: " + GameStateManager.player_name) if GameStateManager.is_guest else ("SIGNED IN: " + GameStateManager.user_email)
	var acct_lbl := UIStyleFactory.make_label(acct_txt, 15, Color("#DCE6F5"), false, HORIZONTAL_ALIGNMENT_CENTER)
	acct_lbl.position = Vector2(28, 126)
	acct_lbl.size = Vector2(584, 28)
	panel.add_child(acct_lbl)

	var auth_btn := Button.new()
	auth_btn.position = Vector2(40, 168)
	auth_btn.size = Vector2(560, 58)
	auth_btn.text = LocalizationManager.t("login_register") if GameStateManager.is_guest else LocalizationManager.t("log_out")
	var auth_border := Color("#00E676") if GameStateManager.is_guest else Color("#FF2A5E")
	var auth_bg := Color("#0A2C1E") if GameStateManager.is_guest else Color("#32101B")
	UIStyleFactory.apply_arcade_button(
		auth_btn,
		UIStyleFactory.neon_outline_button(auth_bg, auth_border, 12, 6, 0.45),
		UIStyleFactory.neon_outline_button(auth_bg.darkened(0.15), auth_border, 12, 3, 0.25),
		UIStyleFactory.neon_outline_button(auth_bg.lightened(0.08), auth_border, 12, 6, 0.65),
		Color("#6BF7A8") if GameStateManager.is_guest else Color("#FF8098"),
		16
	)
	auth_btn.pressed.connect(func() -> void:
		if GameStateManager.is_guest:
			_show_auth_modal("login")
		else:
			NetworkManager.auth_logout(func(_ok: bool, _code: int, _p: Dictionary) -> void:
				GameStateManager.clear_auth_token()
				_close_overlay()
				_create_guest_session()
			)
	)
	panel.add_child(auth_btn)

	var sfx_btn := Button.new()
	sfx_btn.position = Vector2(40, 256)
	sfx_btn.size = Vector2(266, 56)
	sfx_btn.text = LocalizationManager.tf("sfx_fmt", [LocalizationManager.t("on") if ChiptuneAudioManager.sfx_enabled else LocalizationManager.t("off")])
	UIStyleFactory.apply_arcade_button(
		sfx_btn,
		UIStyleFactory.neon_outline_button(Color("#122634"), Color("#3BF5FF"), 10, 5, 0.35),
		UIStyleFactory.neon_outline_button(Color("#0D1C26"), Color("#29BFD0"), 10, 2, 0.2),
		UIStyleFactory.neon_outline_button(Color("#183446"), Color("#6BF8FF"), 10, 5, 0.5),
		Color.WHITE,
		15
	)
	sfx_btn.pressed.connect(func() -> void:
		ChiptuneAudioManager.sfx_enabled = not ChiptuneAudioManager.sfx_enabled
		if ChiptuneAudioManager.sfx_enabled:
			ChiptuneAudioManager.play_click()
		sfx_btn.text = LocalizationManager.tf("sfx_fmt", [LocalizationManager.t("on") if ChiptuneAudioManager.sfx_enabled else LocalizationManager.t("off")])
	)
	panel.add_child(sfx_btn)

	var mus_btn := Button.new()
	mus_btn.position = Vector2(334, 256)
	mus_btn.size = Vector2(266, 56)
	mus_btn.text = LocalizationManager.tf("music_fmt", [LocalizationManager.t("on") if ChiptuneAudioManager.music_enabled else LocalizationManager.t("off")])
	UIStyleFactory.apply_arcade_button(
		mus_btn,
		UIStyleFactory.neon_outline_button(Color("#122634"), Color("#3BF5FF"), 10, 5, 0.35),
		UIStyleFactory.neon_outline_button(Color("#0D1C26"), Color("#29BFD0"), 10, 2, 0.2),
		UIStyleFactory.neon_outline_button(Color("#183446"), Color("#6BF8FF"), 10, 5, 0.5),
		Color.WHITE,
		15
	)
	mus_btn.pressed.connect(func() -> void:
		ChiptuneAudioManager.music_enabled = not ChiptuneAudioManager.music_enabled
		ChiptuneAudioManager.play_click()
		mus_btn.text = LocalizationManager.tf("music_fmt", [LocalizationManager.t("on") if ChiptuneAudioManager.music_enabled else LocalizationManager.t("off")])
	)
	panel.add_child(mus_btn)

	var lang_lbl := UIStyleFactory.make_label(LocalizationManager.t("language"), 16, Color("#9BB0C6"), true)
	lang_lbl.position = Vector2(40, 338)
	lang_lbl.size = Vector2(240, 26)
	panel.add_child(lang_lbl)

	var lang_w := 178.0
	var lang_gap := 13.0
	for i in range(LocalizationManager.SUPPORTED_LOCALES.size()):
		var code: String = LocalizationManager.SUPPORTED_LOCALES[i]
		var active: bool = (LocalizationManager.current_locale == code)
		var lbtn := Button.new()
		lbtn.position = Vector2(40.0 + float(i) * (lang_w + lang_gap), 372)
		lbtn.size = Vector2(lang_w, 56)
		lbtn.text = LocalizationManager.locale_display_name(code)
		var border := Color("#00F0FF") if active else Color("#3E5066")
		var bg := Color("#0E303B") if active else Color("#121A26")
		var fg := Color("#5EF8FF") if active else Color("#9BB0C6")
		UIStyleFactory.apply_arcade_button(
			lbtn,
			UIStyleFactory.neon_outline_button(bg, border, 10, 5, 0.55 if active else 0.2),
			UIStyleFactory.neon_outline_button(bg.darkened(0.15), border, 10, 2, 0.2),
			UIStyleFactory.neon_outline_button(bg.lightened(0.08), border, 10, 5, 0.65),
			fg,
			14,
			code == "en"
		)
		lbtn.pressed.connect(func() -> void:
			ChiptuneAudioManager.play_click()
			if LocalizationManager.current_locale != code:
				LocalizationManager.set_locale(code)
				get_tree().reload_current_scene()
		)
		panel.add_child(lbtn)

	var app_version := str(ProjectSettings.get_setting("application/config/version", "0.0.1"))
	var ver_lbl := UIStyleFactory.make_label(LocalizationManager.tf("version_fmt", [app_version]), 15, Color("#8B9BB0"), false, HORIZONTAL_ALIGNMENT_CENTER)
	ver_lbl.position = Vector2(40, 464)
	ver_lbl.size = Vector2(560, 28)
	panel.add_child(ver_lbl)

	_add_close_button(panel)


func _show_auth_modal(mode: String = "login") -> void:
	var is_reg := (mode == "register")
	var show_google := GameStateManager.google_auth_enabled
	var modal_h := (690.0 if is_reg else 610.0) if show_google else (620.0 if is_reg else 540.0)
	var panel := _make_modal("CREATE ACCOUNT" if is_reg else "SIGN IN", modal_h)

	var login_tab := Button.new()
	login_tab.position = Vector2(40, 96)
	login_tab.size = Vector2(272, 48)
	login_tab.text = LocalizationManager.t("login")
	UIStyleFactory.apply_arcade_button(
		login_tab,
		UIStyleFactory.neon_outline_button(Color("#0E2A33") if not is_reg else Color("#121A28"), Color("#3BF5FF") if not is_reg else Color("#3E5066"), 10, 4, 0.45 if not is_reg else 0.15),
		UIStyleFactory.neon_outline_button(Color("#0E2A33"), Color("#3BF5FF"), 10, 2, 0.2),
		UIStyleFactory.neon_outline_button(Color("#163844"), Color("#6BF8FF"), 10, 4, 0.55),
		Color("#56F8FF") if not is_reg else Color("#8B9BB0"),
		15
	)
	login_tab.pressed.connect(func() -> void: _show_auth_modal("login"))
	panel.add_child(login_tab)

	var reg_tab := Button.new()
	reg_tab.position = Vector2(328, 96)
	reg_tab.size = Vector2(272, 48)
	reg_tab.text = LocalizationManager.t("register")
	UIStyleFactory.apply_arcade_button(
		reg_tab,
		UIStyleFactory.neon_outline_button(Color("#0E2A33") if is_reg else Color("#121A28"), Color("#3BF5FF") if is_reg else Color("#3E5066"), 10, 4, 0.45 if is_reg else 0.15),
		UIStyleFactory.neon_outline_button(Color("#0E2A33"), Color("#3BF5FF"), 10, 2, 0.2),
		UIStyleFactory.neon_outline_button(Color("#163844"), Color("#6BF8FF"), 10, 4, 0.55),
		Color("#56F8FF") if is_reg else Color("#8B9BB0"),
		15
	)
	reg_tab.pressed.connect(func() -> void: _show_auth_modal("register"))
	panel.add_child(reg_tab)

	var y := 166.0
	var name_edit: LineEdit = null
	if is_reg:
		var nl := UIStyleFactory.make_label(LocalizationManager.t("username"), 16, Color("#9BB0C6"), true)
		nl.position = Vector2(40, y)
		nl.size = Vector2(300, 24)
		panel.add_child(nl)
		name_edit = LineEdit.new()
		name_edit.placeholder_text = LocalizationManager.t("username_placeholder")
		name_edit.position = Vector2(40, y + 28)
		name_edit.size = Vector2(560, 46)
		name_edit.add_theme_font_override("font", UIStyleFactory.mono_font())
		name_edit.add_theme_font_size_override("font_size", 17)
		panel.add_child(name_edit)
		y += 86.0

	var el := UIStyleFactory.make_label(LocalizationManager.t("email"), 16, Color("#9BB0C6"), true)
	el.position = Vector2(40, y)
	el.size = Vector2(300, 24)
	panel.add_child(el)
	var email_edit := LineEdit.new()
	email_edit.placeholder_text = "trader@example.com"
	email_edit.position = Vector2(40, y + 28)
	email_edit.size = Vector2(560, 46)
	email_edit.add_theme_font_override("font", UIStyleFactory.mono_font())
	email_edit.add_theme_font_size_override("font_size", 17)
	panel.add_child(email_edit)
	y += 86.0

	var pl := UIStyleFactory.make_label(LocalizationManager.t("password"), 16, Color("#9BB0C6"), true)
	pl.position = Vector2(40, y)
	pl.size = Vector2(300, 24)
	panel.add_child(pl)
	var pass_edit := LineEdit.new()
	pass_edit.secret = true
	pass_edit.placeholder_text = LocalizationManager.t("password_placeholder")
	pass_edit.position = Vector2(40, y + 28)
	pass_edit.size = Vector2(560, 46)
	pass_edit.add_theme_font_override("font", UIStyleFactory.mono_font())
	pass_edit.add_theme_font_size_override("font_size", 17)
	panel.add_child(pass_edit)
	y += 86.0

	var err_lbl := UIStyleFactory.make_label("", 16, Color("#FF6B8A"), false, HORIZONTAL_ALIGNMENT_CENTER)
	err_lbl.position = Vector2(40, y - 4)
	err_lbl.size = Vector2(560, 28)
	panel.add_child(err_lbl)
	y += 30.0

	var submit_btn := Button.new()
	submit_btn.position = Vector2(40, y)
	submit_btn.size = Vector2(560, 60)
	submit_btn.text = LocalizationManager.t("create_account") if is_reg else LocalizationManager.t("sign_in")
	UIStyleFactory.apply_arcade_button(
		submit_btn,
		UIStyleFactory.solid_arcade_button(Color("#00C86B"), Color("#00743D"), Color("#005C30"), 12, 7, 0.5),
		UIStyleFactory.solid_arcade_button(Color("#00A859"), Color("#005C30"), Color("#004222"), 12, 3, 0.25),
		UIStyleFactory.solid_arcade_button(Color("#0AE07D"), Color("#008245"), Color("#005C30"), 12, 7, 0.65),
		Color.WHITE,
		17
	)
	submit_btn.pressed.connect(func() -> void:
		var email := email_edit.text.strip_edges()
		var pwd := pass_edit.text
		if email.is_empty() or pwd.is_empty():
			err_lbl.text = LocalizationManager.t("err_email_pass")
			return
		submit_btn.disabled = true
		var on_auth := func(ok: bool, _code: int, payload: Dictionary) -> void:
			submit_btn.disabled = false
			if ok:
				GameStateManager.apply_auth_payload(payload)
				_close_overlay()
			else:
				err_lbl.text = str(payload.get("message", LocalizationManager.t("err_auth_failed")))
		if is_reg:
			var uname := name_edit.text.strip_edges() if name_edit != null else ""
			if uname.is_empty():
				submit_btn.disabled = false
				err_lbl.text = LocalizationManager.t("err_enter_username")
				return
			NetworkManager.auth_register(uname, email, pwd, on_auth)
		else:
			NetworkManager.auth_login(email, pwd, on_auth)
	)
	panel.add_child(submit_btn)

	if show_google:
		y += 74.0
		var google_btn := Button.new()
		google_btn.position = Vector2(40, y)
		google_btn.size = Vector2(560, 56)
		google_btn.text = LocalizationManager.t("continue_google")
		UIStyleFactory.apply_arcade_button(
			google_btn,
			UIStyleFactory.neon_outline_button(Color("#1A2438"), Color("#5EA3FF"), 12, 6, 0.4),
			UIStyleFactory.neon_outline_button(Color("#121A2A"), Color("#4380D6"), 12, 3, 0.2),
			UIStyleFactory.neon_outline_button(Color("#24324E"), Color("#82B8FF"), 12, 6, 0.55),
			Color("#DCEAFF"),
			15
		)
		google_btn.pressed.connect(func() -> void:
			err_lbl.text = LocalizationManager.t("google_ready")
		)
		panel.add_child(google_btn)

	_add_close_button(panel, "CANCEL")


func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.texture = STAGE_TEX
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.position = Vector2(-280, 0)
	bg.size = Vector2(1328, 1376)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bg)

	var top_fade := ColorRect.new()
	top_fade.color = Color(0.03, 0.05, 0.09, 0.52)
	top_fade.size = Vector2(768, 340)
	add_child(top_fade)

	var bot_fade := ColorRect.new()
	bot_fade.color = Color(0.03, 0.05, 0.09, 0.58)
	bot_fade.position = Vector2(0, 990)
	bot_fade.size = Vector2(768, 386)
	add_child(bot_fade)

	# 1. TOP PLAYER & CURRENCY BAR
	var top_bar := UIStyleFactory.make_panel(
		UIStyleFactory.panel_box(Color(0.11, 0.16, 0.22, 0.92), Color("#465970"), 3, 18, Color(0, 0, 0, 0.55), 14, Vector2(0, 6)),
		Vector2(24, 24),
		Vector2(720, 108)
	)
	add_child(top_bar)

	var av_frame := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0E1826"), Color("#3BF5FF"), 2, 14, 0.45, 8),
		Vector2(16, 12),
		Vector2(84, 84)
	)
	av_frame.clip_contents = true
	top_bar.add_child(av_frame)

	_avatar_rect = TextureRect.new()
	_avatar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_avatar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_avatar_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_avatar_rect.texture = _avatar_texture(GameStateManager.player_avatar)
	_avatar_rect.position = Vector2(5, 5)
	_avatar_rect.size = Vector2(74, 74)
	av_frame.add_child(_avatar_rect)

	_name_lbl = UIStyleFactory.make_label(GameStateManager.player_name, 19, Color("#F2F6FC"), true)
	_name_lbl.position = Vector2(118, 20)
	_name_lbl.size = Vector2(340, 32)
	top_bar.add_child(_name_lbl)

	_lvl_lbl = UIStyleFactory.make_label(LocalizationManager.tf("lvl_fmt", [GameStateManager.player_level]), 18, Color("#9BB0C6"), true)
	_lvl_lbl.position = Vector2(118, 56)
	_lvl_lbl.size = Vector2(180, 28)
	top_bar.add_child(_lvl_lbl)

	var profile_hit := Button.new()
	profile_hit.flat = true
	profile_hit.position = Vector2(12, 8)
	profile_hit.size = Vector2(440, 92)
	profile_hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	profile_hit.pressed.connect(_show_profile_modal)
	top_bar.add_child(profile_hit)

	var coin_icon := TextureRect.new()
	coin_icon.texture = ICON_COIN
	coin_icon.position = Vector2(490, 18)
	coin_icon.size = Vector2(34, 34)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	top_bar.add_child(coin_icon)

	_coin_lbl = UIStyleFactory.make_label(UIStyleFactory.format_int_commas(GameStateManager.coins), 21, Color("#FFD54F"), false)
	_coin_lbl.position = Vector2(534, 16)
	_coin_lbl.size = Vector2(110, 38)
	top_bar.add_child(_coin_lbl)

	var gem_icon := TextureRect.new()
	gem_icon.texture = ICON_GEM
	gem_icon.position = Vector2(490, 56)
	gem_icon.size = Vector2(34, 34)
	gem_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gem_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gem_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	top_bar.add_child(gem_icon)

	_gem_lbl = UIStyleFactory.make_label(str(GameStateManager.gems), 21, Color("#56E4FF"), false)
	_gem_lbl.position = Vector2(534, 54)
	_gem_lbl.size = Vector2(100, 38)
	top_bar.add_child(_gem_lbl)

	var settings_btn := Button.new()
	settings_btn.position = Vector2(638, 22)
	settings_btn.size = Vector2(64, 64)
	settings_btn.text = ""
	UIStyleFactory.apply_arcade_button(
		settings_btn,
		UIStyleFactory.panel_box(Color("#2D3A49"), Color("#566A82"), 2, 10, Color(0, 0, 0, 0.4), 4, Vector2(0, 2)),
		UIStyleFactory.panel_box(Color("#222C38"), Color("#465970"), 2, 10, Color(0, 0, 0, 0.2), 2, Vector2(0, 1)),
		UIStyleFactory.panel_box(Color("#38485C"), Color("#6C829C"), 2, 10, Color(0, 0, 0, 0.45), 6, Vector2(0, 2)),
		Color.WHITE,
		14
	)
	settings_btn.pressed.connect(_show_settings_modal)
	top_bar.add_child(settings_btn)

	var gear := TextureRect.new()
	gear.texture = ICON_SETTINGS
	gear.position = Vector2(12, 12)
	gear.size = Vector2(40, 40)
	gear.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gear.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gear.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gear.mouse_filter = Control.MOUSE_FILTER_IGNORE
	settings_btn.add_child(gear)

	# 2. TROPHY & SEASON CARD
	var rank_card := UIStyleFactory.make_panel(
		UIStyleFactory.panel_box(Color(0.11, 0.16, 0.22, 0.90), Color("#465970"), 3, 18, Color(0, 0, 0, 0.55), 14, Vector2(0, 6)),
		Vector2(24, 162),
		Vector2(720, 152)
	)
	add_child(rank_card)

	var trophy_pill := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0E1520"), Color("#FFD54F"), 3, 28, 0.45, 10),
		Vector2(18, 22),
		Vector2(236, 60)
	)
	rank_card.add_child(trophy_pill)

	var t_icon := TextureRect.new()
	t_icon.texture = ICON_TROPHY
	t_icon.position = Vector2(20, 10)
	t_icon.size = Vector2(40, 40)
	t_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	trophy_pill.add_child(t_icon)

	_trophy_lbl = UIStyleFactory.make_label(UIStyleFactory.format_int_commas(GameStateManager.trophies), 28, Color("#FFFFFF"), false, HORIZONTAL_ALIGNMENT_CENTER)
	_trophy_lbl.position = Vector2(68, 4)
	_trophy_lbl.size = Vector2(150, 52)
	trophy_pill.add_child(_trophy_lbl)

	var season_lbl := UIStyleFactory.make_label(GameStateManager.season_text, 16, Color("#DCE6F5"), false, HORIZONTAL_ALIGNMENT_RIGHT)
	season_lbl.position = Vector2(420, 22)
	season_lbl.size = Vector2(276, 32)
	rank_card.add_child(season_lbl)

	_tier_lbl = UIStyleFactory.make_label(LocalizationManager.localize_tier(GameStateManager.rank_tier, true), 13, Color("#FFD54F"), true, HORIZONTAL_ALIGNMENT_CENTER)
	_tier_lbl.position = Vector2(12, 88)
	_tier_lbl.size = Vector2(138, 48)
	rank_card.add_child(_tier_lbl)

	_tier_bar = GradientProgressBar.new()
	_tier_bar.progress = GameStateManager.get_tier_progress()
	_tier_bar.position = Vector2(158, 98)
	_tier_bar.size = Vector2(538, 30)
	rank_card.add_child(_tier_bar)

	# 3. ACTION BUTTONS DOCK
	var dock := UIStyleFactory.make_panel(
		UIStyleFactory.panel_box(Color(0.11, 0.16, 0.22, 0.90), Color("#465970"), 3, 18, Color(0, 0, 0, 0.6), 14, Vector2(0, 6)),
		Vector2(24, 1028),
		Vector2(720, 174)
	)
	add_child(dock)

	var vs_ai_btn := Button.new()
	vs_ai_btn.position = Vector2(16, 20)
	vs_ai_btn.size = Vector2(180, 134)
	vs_ai_btn.text = ""
	UIStyleFactory.apply_arcade_button(
		vs_ai_btn,
		UIStyleFactory.solid_arcade_button(Color("#00BFD4"), Color("#006D7E"), Color("#005262"), 16, 10, 0.45),
		UIStyleFactory.solid_arcade_button(Color("#009CB0"), Color("#005262"), Color("#003A46"), 16, 4, 0.25),
		UIStyleFactory.solid_arcade_button(Color("#12D4EA"), Color("#007E92"), Color("#005262"), 16, 10, 0.6),
		Color.WHITE,
		16
	)
	vs_ai_btn.pressed.connect(_start_vs_ai)
	dock.add_child(vs_ai_btn)

	var bot_icon := PixelBotIcon.new()
	bot_icon.position = Vector2(60, 18)
	bot_icon.size = Vector2(60, 60)
	bot_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vs_ai_btn.add_child(bot_icon)

	var bot_lbl := UIStyleFactory.make_label(LocalizationManager.t("vs_ai"), 17, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	bot_lbl.position = Vector2(8, 86)
	bot_lbl.size = Vector2(164, 30)
	bot_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vs_ai_btn.add_child(bot_lbl)

	var duel_btn := Button.new()
	duel_btn.position = Vector2(212, 16)
	duel_btn.size = Vector2(296, 142)
	duel_btn.text = ""
	UIStyleFactory.apply_arcade_button(
		duel_btn,
		UIStyleFactory.solid_arcade_button(Color("#00C86B"), Color("#00743D"), Color("#005C30"), 16, 12, 0.5),
		UIStyleFactory.solid_arcade_button(Color("#00A859"), Color("#005C30"), Color("#004222"), 16, 4, 0.25),
		UIStyleFactory.solid_arcade_button(Color("#0AE07D"), Color("#008245"), Color("#005C30"), 16, 12, 0.65),
		Color.WHITE,
		26
	)
	duel_btn.pressed.connect(_start_ranked_duel)
	dock.add_child(duel_btn)

	var swords := CrossedSwordsIcon.new()
	swords.position = Vector2(24, 42)
	swords.size = Vector2(56, 56)
	swords.mouse_filter = Control.MOUSE_FILTER_IGNORE
	duel_btn.add_child(swords)

	var duel_lbl := UIStyleFactory.make_label(LocalizationManager.t("duel"), 29, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	duel_lbl.position = Vector2(82, 42)
	duel_lbl.size = Vector2(196, 52)
	duel_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	duel_btn.add_child(duel_lbl)

	var priv_btn := Button.new()
	priv_btn.position = Vector2(524, 20)
	priv_btn.size = Vector2(180, 134)
	priv_btn.text = ""
	UIStyleFactory.apply_arcade_button(
		priv_btn,
		UIStyleFactory.solid_arcade_button(Color("#2D3A4D"), Color("#192230"), Color("#141C28"), 16, 10, 0.35),
		UIStyleFactory.solid_arcade_button(Color("#232E3E"), Color("#141C28"), Color("#0E141D"), 16, 4, 0.2),
		UIStyleFactory.solid_arcade_button(Color("#38485E"), Color("#1E2938"), Color("#141C28"), 16, 10, 0.45),
		Color.WHITE,
		14
	)
	priv_btn.pressed.connect(func() -> void: _show_coming_soon(LocalizationManager.t("private_room")))
	dock.add_child(priv_btn)

	var key_tex := TextureRect.new()
	key_tex.texture = ICON_KEY
	key_tex.position = Vector2(66, 20)
	key_tex.size = Vector2(48, 48)
	key_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	key_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	key_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	key_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	priv_btn.add_child(key_tex)

	var priv_lbl := UIStyleFactory.make_label(LocalizationManager.t("private_room_btn"), 15, Color("#F0F4FA"), true, HORIZONTAL_ALIGNMENT_CENTER)
	priv_lbl.position = Vector2(8, 72)
	priv_lbl.size = Vector2(164, 48)
	priv_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	priv_btn.add_child(priv_lbl)

	# 4. BOTTOM NAVIGATION BAR
	var nav_bg := ColorRect.new()
	nav_bg.color = Color("#1A2430")
	nav_bg.position = Vector2(0, 1236)
	nav_bg.size = Vector2(768, 140)
	add_child(nav_bg)

	var nav_top_line := ColorRect.new()
	nav_top_line.color = Color("#344558")
	nav_top_line.position = Vector2(0, 1236)
	nav_top_line.size = Vector2(768, 3)
	add_child(nav_top_line)

	var tabs := [
		{"label": LocalizationManager.t("stats"), "icon": ICON_TAB_STATS, "active": false, "action": _show_stats_modal},
		{"label": LocalizationManager.t("duel"), "icon": ICON_TAB_DUEL, "active": true, "action": _start_ranked_duel},
		{"label": LocalizationManager.t("ranks"), "icon": ICON_TAB_RANKS, "active": false, "action": _show_ranks_modal},
		{"label": LocalizationManager.t("shop"), "icon": ICON_LOCK, "active": false, "action": func() -> void: _show_coming_soon(LocalizationManager.t("shop"))},
	]
	var tab_w := 192.0
	for i in range(tabs.size()):
		var t: Dictionary = tabs[i]
		var tx := tab_w * float(i)
		if t["active"]:
			var active_box := ActiveTabBar.new()
			active_box.position = Vector2(tx + 2, 1232)
			active_box.size = Vector2(tab_w - 4, 144)
			add_child(active_box)
		elif i > 0:
			var sep := ColorRect.new()
			sep.color = Color("#2C3B4D")
			sep.position = Vector2(tx, 1244)
			sep.size = Vector2(2, 124)
			add_child(sep)

		var icon := TextureRect.new()
		icon.texture = t["icon"]
		icon.position = Vector2(tx + 68, 1258)
		icon.size = Vector2(56, 56)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if not t["active"]:
			icon.modulate = Color(0.55, 0.65, 0.76, 0.72)
		add_child(icon)

		var lbl := UIStyleFactory.make_label(
			t["label"],
			18,
			Color("#3BF5FF") if t["active"] else Color("#7B8FA6"),
			true,
			HORIZONTAL_ALIGNMENT_CENTER
		)
		lbl.position = Vector2(tx, 1324)
		lbl.size = Vector2(tab_w, 34)
		add_child(lbl)

		var hit := Button.new()
		hit.flat = true
		hit.position = Vector2(tx, 1236)
		hit.size = Vector2(tab_w, 140)
		var cb: Callable = t["action"]
		hit.pressed.connect(cb)
		add_child(hit)
