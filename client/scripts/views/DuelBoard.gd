extends Control

var _top_bar: DuelTopBar
var _title_lbl: Label
var _price_top_lbl: Label
var _price_bot_lbl: Label
var _chg_top_lbl: Label
var _chg_bot_lbl: Label
var _pnl_badge_lbl: Label
var _signal_pill: Panel
var _signal_lbl: Label
var _timer_lbl: Label
var _cash_lbl: Label
var _turn_toast: Label
var _match_ended: bool = false
var _chart: ChartRenderer2D
var _slider: SteppedSlider
var _chip_buttons: Array[Button] = []
var _chip_val_labels: Array[Label] = []
var _buy_btn: Button
var _sell_btn: Button
var _card: Panel
var _left_peek_card: Panel
var _left_peek_title: Label
var _left_peek_bot: Label
var _left_peek_chart: ChartRenderer2D
var _right_peek_card: Panel
var _right_peek_title: Label
var _right_peek_bot: Label
var _right_peek_chart: ChartRenderer2D

var _drag_active: bool = false
var _drag_start_x: float = 0.0
var _card_base_x: float = 140.0

var _turn_timer: float = 30.0
var _last_tick_sec: int = 6
var _locking: bool = false
var _locked_turn_number: int = 0
var _turn_poll_timer: Timer


func _ready() -> void:
	GameStateManager.active_asset_index = 0
	_build_ui()
	ChiptuneAudioManager.play_duel_bgm(GameStateManager.current_turn >= GameStateManager.max_turns - 4)
	GameStateManager.asset_selected.connect(func(_i: int) -> void: _refresh_ui())
	GameStateManager.telemetry_updated.connect(_refresh_ui)
	GameStateManager.charts_updated.connect(_refresh_ui)
	GameStateManager.allocation_changed.connect(func(p: int) -> void:
		if _slider != null:
			_slider.set_percent(p)
	)
	_turn_poll_timer = Timer.new()
	_turn_poll_timer.wait_time = 1.5
	_turn_poll_timer.timeout.connect(_poll_for_turn_advance)
	add_child(_turn_poll_timer)
	_refresh_ui()


func _process(delta: float) -> void:
	if _locking:
		return
	_turn_timer = maxf(0.0, _turn_timer - delta)
	var secs := int(ceil(_turn_timer))
	if secs >= 1 and secs <= 5 and secs != _last_tick_sec:
		_last_tick_sec = secs
		ChiptuneAudioManager.play_timer_tick(secs)
	if _timer_lbl != null:
		_timer_lbl.text = "%ds" % secs
	if _top_bar != null:
		_top_bar.update_telemetry(
			GameStateManager.p1_nav,
			GameStateManager.p2_nav,
			LocalizationManager.tf("phase_turn_fmt", [GameStateManager.current_turn, GameStateManager.max_turns]),
			"00:%02d" % secs
		)
	if _turn_timer <= 0.0:
		_on_lock_turn()


func _on_trade(side: String) -> void:
	var res := GameStateManager.execute_local_trade(side)
	if not bool(res.get("ok", false)):
		ChiptuneAudioManager.play_click()
		_flash_toast(str(res.get("reason", LocalizationManager.t("order_failed"))), Color("#FF6B8A"))
		return
	var sym := str(GameStateManager.assets_state[GameStateManager.active_asset_index]["short_label"])
	var executed_type := str(res.get("type", side))
	ChiptuneAudioManager.play_trade(executed_type == "BUY" or executed_type == "COVER")
	var toast_col := Color("#77F7B5") if (executed_type == "BUY" or executed_type == "COVER") else Color("#FF6B8A")
	_flash_toast("%s %s (%d%%)" % [executed_type, sym, GameStateManager.allocation_percent], toast_col)
	if bool(res.get("has_realized", false)):
		var realized := float(res.get("realized_pnl", 0.0))
		if realized >= 0.0:
			ChiptuneAudioManager.play_coin_spill()
		else:
			ChiptuneAudioManager.play_loss_close()
		_spawn_realized_pnl_popup(realized)
	if not GameStateManager.match_id.is_empty() and not str(res.get("instrument_id", "")).is_empty():
		NetworkManager.execute_trade(
			GameStateManager.match_id,
			str(res["instrument_id"]),
			executed_type,
			float(res["quantity"]),
			float(res["price"])
		)


func _on_lock_turn() -> void:
	if _locking:
		return
	_locking = true
	_locked_turn_number = GameStateManager.server_turn
	ChiptuneAudioManager.play_lock()
	if not GameStateManager.match_id.is_empty():
		NetworkManager.lock_turn(GameStateManager.match_id, func(ok: bool, _code: int, payload: Dictionary) -> void:
			if ok:
				GameStateManager.apply_match_payload(payload)
				var data: Dictionary = payload.get("data", payload)
				if str(data.get("status", "")) == "COMPLETED":
					_show_match_ended_and_proceed()
					return
				if GameStateManager.server_turn > _locked_turn_number:
					_turn_timer = 30.0
					_last_tick_sec = 6
					_locking = false
					_flash_toast(LocalizationManager.tf("phase_turn_fmt", [GameStateManager.current_turn, GameStateManager.max_turns]), Color("#56F8FF"))
					_refresh_ui()
				else:
					_flash_toast(LocalizationManager.t("waiting_rival"), Color("#FFD54F"))
					_turn_poll_timer.start()
			else:
				_advance_offline()
		)
	else:
		_advance_offline()


func _poll_for_turn_advance() -> void:
	if GameStateManager.match_id.is_empty():
		_turn_poll_timer.stop()
		return
	NetworkManager.fetch_match(GameStateManager.match_id, func(ok: bool, _code: int, payload: Dictionary) -> void:
		if not ok:
			return
		var data: Dictionary = payload.get("data", payload)
		var server_status := str(data.get("status", ""))
		var server_turn := int(data.get("current_turn", _locked_turn_number))
		if server_status == "COMPLETED" or server_turn > _locked_turn_number:
			_turn_poll_timer.stop()
			GameStateManager.apply_match_payload(payload)
			if server_status == "COMPLETED":
				_show_match_ended_and_proceed()
				return
			_turn_timer = 30.0
			_last_tick_sec = 6
			_locking = false
			_flash_toast(LocalizationManager.tf("phase_turn_fmt", [GameStateManager.current_turn, GameStateManager.max_turns]), Color("#56F8FF"))
			_refresh_ui()
	)


func _advance_offline() -> void:
	var finished := GameStateManager.advance_local_turn()
	if finished:
		_show_match_ended_and_proceed()
		return
	_turn_timer = 30.0
	_last_tick_sec = 6
	_locking = false
	_flash_toast(LocalizationManager.tf("phase_turn_fmt", [GameStateManager.current_turn, GameStateManager.max_turns]), Color("#56F8FF"))
	_refresh_ui()


func _show_match_ended_and_proceed() -> void:
	if _match_ended:
		return
	_match_ended = true
	_locking = true
	_turn_poll_timer.stop()
	_refresh_ui()

	var sc := GameStateManager.last_scorecard
	if sc.is_empty():
		sc = GameStateManager.build_scorecard()
	var hid := GameStateManager.human_player_id
	var p1_won := bool(sc.get("p1_overall_win", true))
	if not sc.has("p1_pts"):
		p1_won = (str(sc.get("winner_id", "")) == hid) if not hid.is_empty() else (GameStateManager.p1_roi >= GameStateManager.p2_roi)
	ChiptuneAudioManager.stop_bgm()
	if p1_won:
		ChiptuneAudioManager.play_victory()
	else:
		ChiptuneAudioManager.play_defeat()

	var overlay := Control.new()
	overlay.size = Vector2(768, 1376)
	add_child(overlay)

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.09, 0.78)
	backdrop.size = Vector2(768, 1376)
	overlay.add_child(backdrop)

	var accent := Color("#FFD54F") if p1_won else Color("#FF3B66")
	var banner := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0C1322"), accent, 4, 22, 0.75, 20),
		Vector2(84, 520),
		Vector2(600, 290)
	)
	overlay.add_child(banner)

	var turn_lbl := UIStyleFactory.make_label(
		LocalizationManager.tf("final_turn_fmt", [GameStateManager.max_turns, GameStateManager.max_turns]),
		18,
		Color("#56F8FF"),
		false,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	turn_lbl.position = Vector2(20, 34)
	turn_lbl.size = Vector2(560, 32)
	banner.add_child(turn_lbl)

	var title_lbl := UIStyleFactory.make_label(LocalizationManager.t("match_complete"), 28, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	title_lbl.position = Vector2(20, 82)
	title_lbl.size = Vector2(560, 48)
	banner.add_child(title_lbl)

	var verdict_lbl := UIStyleFactory.make_label(LocalizationManager.t("victory_banner") if p1_won else LocalizationManager.t("defeat_banner"), 38, accent, true, HORIZONTAL_ALIGNMENT_CENTER)
	verdict_lbl.position = Vector2(20, 146)
	verdict_lbl.size = Vector2(560, 62)
	banner.add_child(verdict_lbl)

	var sub_lbl := UIStyleFactory.make_label(LocalizationManager.t("calculating_scorecard"), 18, Color("#9BB0C6"), false, HORIZONTAL_ALIGNMENT_CENTER)
	sub_lbl.position = Vector2(20, 222)
	sub_lbl.size = Vector2(560, 34)
	banner.add_child(sub_lbl)

	var t := get_tree().create_timer(1.8)
	t.timeout.connect(func() -> void:
		GameStateManager.go_to_screen(5)
	)


func _flash_toast(msg: String, col: Color) -> void:
	if _turn_toast == null:
		return
	_turn_toast.text = msg
	_turn_toast.add_theme_color_override("font_color", col)
	_turn_toast.visible = true
	var t := get_tree().create_timer(1.6)
	t.timeout.connect(func() -> void:
		if _turn_toast != null:
			_turn_toast.visible = false
	)


func _spawn_realized_pnl_popup(amount: float) -> void:
	var is_profit := amount >= 0.0
	var prefix := "+" if is_profit else ""
	var lbl := UIStyleFactory.make_label(
		prefix + UIStyleFactory.format_money(amount, false),
		22,
		Color("#56F59C") if is_profit else Color("#FF5B7A"),
		false,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	lbl.position = Vector2(26, 192)
	lbl.size = Vector2(200, 34)
	lbl.pivot_offset = Vector2(60, 17)
	lbl.scale = Vector2(0.75, 0.75)
	lbl.z_index = 20
	add_child(lbl)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "scale", Vector2(1.12, 1.12), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "position:y", 148.0, 1.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 1.35).set_delay(0.25)
	tw.chain().tween_callback(lbl.queue_free)


func _build_ui() -> void:
	var bg := CyberBackground.new()
	bg.size = Vector2(768, 1376)
	add_child(bg)

	_top_bar = DuelTopBar.new()
	_top_bar.phase_text = LocalizationManager.tf("phase_turn_fmt", [GameStateManager.current_turn, GameStateManager.max_turns])
	_top_bar.timer_text = "00:30"
	_top_bar.size = Vector2(768, 200)
	add_child(_top_bar)

	# Left peeking card (previous asset, visible when idx > 0)
	_left_peek_card = UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0E0B1A"), Color("#E632A8"), 3, 18, 0.45, 10),
		Vector2(-112, 290),
		Vector2(220, 560)
	)
	add_child(_left_peek_card)
	_left_peek_title = UIStyleFactory.make_label("BTC", 22, Color("#DCE6F5"), true, HORIZONTAL_ALIGNMENT_RIGHT)
	_left_peek_title.position = Vector2(78, 26)
	_left_peek_title.size = Vector2(120, 32)
	_left_peek_card.add_child(_left_peek_title)
	var lpeek_sub := UIStyleFactory.make_label(LocalizationManager.t("asset_label"), 16, Color("#8899B0"), false, HORIZONTAL_ALIGNMENT_RIGHT)
	lpeek_sub.position = Vector2(96, 62)
	lpeek_sub.size = Vector2(100, 24)
	_left_peek_card.add_child(lpeek_sub)
	_left_peek_chart = ChartRenderer2D.new()
	_left_peek_chart.is_peeking = true
	_left_peek_chart.accent_color = Color("#E632A8")
	_left_peek_chart.position = Vector2(18, 120)
	_left_peek_chart.size = Vector2(180, 340)
	_left_peek_card.add_child(_left_peek_chart)
	_left_peek_bot = UIStyleFactory.make_label("BTC", 28, Color("#E632A8"), true, HORIZONTAL_ALIGNMENT_RIGHT)
	_left_peek_bot.position = Vector2(78, 488)
	_left_peek_bot.size = Vector2(120, 40)
	_left_peek_card.add_child(_left_peek_bot)
	var lpeek_hit := Button.new()
	lpeek_hit.flat = true
	lpeek_hit.size = Vector2(220, 560)
	lpeek_hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	lpeek_hit.pressed.connect(func() -> void:
		if GameStateManager.active_asset_index > 0:
			ChiptuneAudioManager.play_carousel_swipe()
			GameStateManager.select_asset(GameStateManager.active_asset_index - 1)
	)
	_left_peek_card.add_child(lpeek_hit)

	# Right peeking card (next asset, visible when idx < 3)
	_right_peek_card = UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0E0B1A"), Color("#E632A8"), 3, 18, 0.45, 10),
		Vector2(660, 290),
		Vector2(220, 560)
	)
	add_child(_right_peek_card)
	_right_peek_title = UIStyleFactory.make_label("TSL", 22, Color("#DCE6F5"), true)
	_right_peek_title.position = Vector2(22, 26)
	_right_peek_title.size = Vector2(120, 32)
	_right_peek_card.add_child(_right_peek_title)
	var peek_sub := UIStyleFactory.make_label(LocalizationManager.t("asset_label"), 16, Color("#8899B0"), false)
	peek_sub.position = Vector2(24, 62)
	peek_sub.size = Vector2(100, 24)
	_right_peek_card.add_child(peek_sub)
	_right_peek_chart = ChartRenderer2D.new()
	_right_peek_chart.is_peeking = true
	_right_peek_chart.accent_color = Color("#E632A8")
	_right_peek_chart.position = Vector2(18, 120)
	_right_peek_chart.size = Vector2(180, 340)
	_right_peek_card.add_child(_right_peek_chart)
	_right_peek_bot = UIStyleFactory.make_label("TSL", 28, Color("#E632A8"), true)
	_right_peek_bot.position = Vector2(22, 488)
	_right_peek_bot.size = Vector2(120, 40)
	_right_peek_card.add_child(_right_peek_bot)
	var rpeek_hit := Button.new()
	rpeek_hit.flat = true
	rpeek_hit.size = Vector2(220, 560)
	rpeek_hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	rpeek_hit.pressed.connect(func() -> void:
		if GameStateManager.active_asset_index < GameStateManager.assets_state.size() - 1:
			ChiptuneAudioManager.play_carousel_swipe()
			GameStateManager.select_asset(GameStateManager.active_asset_index + 1)
	)
	_right_peek_card.add_child(rpeek_hit)

	var card := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0B1120"), Color("#4AF5FF"), 4, 20, 0.65, 16),
		Vector2(_card_base_x, 260),
		Vector2(488, 622)
	)
	_card = card
	_card.gui_input.connect(_on_card_gui_input)
	add_child(card)

	_title_lbl = UIStyleFactory.make_label("BTC/USD - ASSET 1/4", 19, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	_title_lbl.position = Vector2(18, 18)
	_title_lbl.size = Vector2(452, 32)
	card.add_child(_title_lbl)

	_signal_pill = UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0E2A33"), Color("#00E5FF"), 2, 12, 0.45, 6),
		Vector2(114, 54),
		Vector2(260, 30)
	)
	_signal_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(_signal_pill)
	_signal_lbl = UIStyleFactory.make_label("SMA: BULLISH ↑", 14, Color("#56F8FF"), false, HORIZONTAL_ALIGNMENT_CENTER)
	_signal_lbl.position = Vector2(6, 1)
	_signal_lbl.size = Vector2(248, 28)
	_signal_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_signal_pill.add_child(_signal_lbl)

	var p_hdr := UIStyleFactory.make_label(LocalizationManager.t("price"), 17, Color("#DCE6F5"), false)
	p_hdr.position = Vector2(26, 86)
	p_hdr.size = Vector2(120, 24)
	card.add_child(p_hdr)

	var chg_hdr := UIStyleFactory.make_label(LocalizationManager.t("chg_24h"), 17, Color("#DCE6F5"), false, HORIZONTAL_ALIGNMENT_RIGHT)
	chg_hdr.position = Vector2(316, 86)
	chg_hdr.size = Vector2(146, 24)
	card.add_child(chg_hdr)

	_price_top_lbl = UIStyleFactory.make_label("$64,200.00", 28, Color("#4CF7FF"), true)
	_price_top_lbl.position = Vector2(24, 114)
	_price_top_lbl.size = Vector2(310, 42)
	card.add_child(_price_top_lbl)

	_chg_top_lbl = UIStyleFactory.make_label("+4.1%", 21, Color("#56F59C"), true, HORIZONTAL_ALIGNMENT_RIGHT)
	_chg_top_lbl.position = Vector2(330, 116)
	_chg_top_lbl.size = Vector2(134, 38)
	card.add_child(_chg_top_lbl)

	_chart = ChartRenderer2D.new()
	_chart.position = Vector2(26, 174)
	_chart.size = Vector2(436, 332)
	_chart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(_chart)

	_price_bot_lbl = UIStyleFactory.make_label("$64,200.00", 26, Color("#4CF7FF"), true)
	_price_bot_lbl.position = Vector2(26, 520)
	_price_bot_lbl.size = Vector2(290, 40)
	card.add_child(_price_bot_lbl)

	var chg_bot_hdr := UIStyleFactory.make_label(LocalizationManager.t("chg_24h"), 16, Color("#DCE6F5"), false, HORIZONTAL_ALIGNMENT_RIGHT)
	chg_bot_hdr.position = Vector2(316, 514)
	chg_bot_hdr.size = Vector2(146, 24)
	card.add_child(chg_bot_hdr)

	_chg_bot_lbl = UIStyleFactory.make_label("+4.1%", 20, Color("#56F59C"), true, HORIZONTAL_ALIGNMENT_RIGHT)
	_chg_bot_lbl.position = Vector2(326, 542)
	_chg_bot_lbl.size = Vector2(138, 32)
	card.add_child(_chg_bot_lbl)

	var t_start := UIStyleFactory.make_label("9:30", 17, Color("#DCE6F5"), false)
	t_start.position = Vector2(26, 582)
	t_start.size = Vector2(80, 24)
	card.add_child(t_start)

	var t_end := UIStyleFactory.make_label("16:00", 17, Color("#DCE6F5"), false, HORIZONTAL_ALIGNMENT_RIGHT)
	t_end.position = Vector2(382, 582)
	t_end.size = Vector2(80, 24)
	card.add_child(t_end)

	_turn_toast = UIStyleFactory.make_label("", 17, Color("#56F8FF"), false, HORIZONTAL_ALIGNMENT_CENTER)
	_turn_toast.position = Vector2(140, 218)
	_turn_toast.size = Vector2(488, 32)
	_turn_toast.visible = false
	add_child(_turn_toast)

	var pnl_pill := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0E3B25"), Color("#2BF58E"), 3, 22, 0.65, 12),
		Vector2(566, 616),
		Vector2(160, 46)
	)
	add_child(pnl_pill)
	_pnl_badge_lbl = UIStyleFactory.make_label("$0", 18, Color("#8EFFC0"), false, HORIZONTAL_ALIGNMENT_CENTER)
	_pnl_badge_lbl.position = Vector2(6, 2)
	_pnl_badge_lbl.size = Vector2(148, 42)
	pnl_pill.add_child(_pnl_badge_lbl)

	var chip_w := 162.0
	var gap := 12.0
	var start_x := 42.0
	_chip_buttons.clear()
	_chip_val_labels.clear()
	for i in range(4):
		var btn := Button.new()
		btn.position = Vector2(start_x + float(i) * (chip_w + gap), 904)
		btn.size = Vector2(chip_w, 82)
		btn.text = ""
		var idx := i
		btn.pressed.connect(func() -> void:
			ChiptuneAudioManager.play_carousel_swipe()
			GameStateManager.select_asset(idx)
		)
		add_child(btn)
		_chip_buttons.append(btn)

		var name_lbl := UIStyleFactory.make_label("%d. %s" % [i + 1, GameStateManager.assets_state[i]["short_label"]], 17, Color.WHITE, false, HORIZONTAL_ALIGNMENT_CENTER)
		name_lbl.position = Vector2(4, 10)
		name_lbl.size = Vector2(chip_w - 8, 28)
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(name_lbl)

		var v_lbl := UIStyleFactory.make_label("FLAT", 18, Color("#8B9BB0"), false, HORIZONTAL_ALIGNMENT_CENTER)
		v_lbl.position = Vector2(4, 42)
		v_lbl.size = Vector2(chip_w - 8, 28)
		v_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(v_lbl)
		_chip_val_labels.append(v_lbl)

	var alloc_hdr := UIStyleFactory.make_label(LocalizationManager.t("capital_allocation"), 21, Color.WHITE, true)
	alloc_hdr.position = Vector2(48, 1006)
	alloc_hdr.size = Vector2(360, 34)
	add_child(alloc_hdr)

	_cash_lbl = UIStyleFactory.make_label(
		LocalizationManager.tf("cash_fmt", [UIStyleFactory.format_money(GameStateManager.p1_cash, false)]),
		16,
		Color("#56F8FF"),
		false,
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	_cash_lbl.position = Vector2(410, 1006)
	_cash_lbl.size = Vector2(310, 34)
	add_child(_cash_lbl)

	_slider = SteppedSlider.new()
	_slider.position = Vector2(36, 1052)
	_slider.size = Vector2(696, 86)
	_slider.value_changed.connect(func(p: int) -> void: GameStateManager.set_allocation(p))
	add_child(_slider)

	_buy_btn = Button.new()
	_buy_btn.position = Vector2(44, 1184)
	_buy_btn.size = Vector2(214, 128)
	_buy_btn.text = LocalizationManager.t("buy_btn")
	UIStyleFactory.apply_arcade_button(
		_buy_btn,
		UIStyleFactory.neon_outline_button(Color("#082D1F"), Color("#00F07A"), 14, 10, 0.65),
		UIStyleFactory.neon_outline_button(Color("#062117"), Color("#00C866"), 14, 4, 0.3),
		UIStyleFactory.neon_outline_button(Color("#0E422E"), Color("#3DFFA0"), 14, 10, 0.8),
		Color("#5EFCA4"),
		24
	)
	_buy_btn.pressed.connect(func() -> void: _on_trade("BUY"))
	add_child(_buy_btn)

	_sell_btn = Button.new()
	_sell_btn.position = Vector2(278, 1184)
	_sell_btn.size = Vector2(214, 128)
	_sell_btn.text = LocalizationManager.t("short_btn")
	UIStyleFactory.apply_arcade_button(
		_sell_btn,
		UIStyleFactory.neon_outline_button(Color("#320E19"), Color("#FF2A5E"), 14, 10, 0.65),
		UIStyleFactory.neon_outline_button(Color("#240912"), Color("#D41E4B"), 14, 4, 0.3),
		UIStyleFactory.neon_outline_button(Color("#471323"), Color("#FF5680"), 14, 10, 0.8),
		Color("#FF688A"),
		22
	)
	_sell_btn.pressed.connect(func() -> void: _on_trade("SHORT"))
	add_child(_sell_btn)

	var lock_btn := Button.new()
	lock_btn.position = Vector2(512, 1184)
	lock_btn.size = Vector2(212, 128)
	lock_btn.text = LocalizationManager.t("lock_turn_btn")
	UIStyleFactory.apply_arcade_button(
		lock_btn,
		UIStyleFactory.neon_outline_button(Color("#2F220B"), Color("#F5B841"), 14, 10, 0.65),
		UIStyleFactory.neon_outline_button(Color("#211807"), Color("#D99B28"), 14, 4, 0.3),
		UIStyleFactory.neon_outline_button(Color("#423010"), Color("#FFD470"), 14, 10, 0.8),
		Color("#F5C35C"),
		23
	)
	lock_btn.pressed.connect(_on_lock_turn)
	add_child(lock_btn)

	_timer_lbl = UIStyleFactory.make_label("30s", 22, Color("#F5C35C"), true, HORIZONTAL_ALIGNMENT_CENTER)
	_timer_lbl.position = Vector2(512, 1326)
	_timer_lbl.size = Vector2(212, 34)
	add_child(_timer_lbl)


func _on_card_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag_active = true
			_drag_start_x = event.global_position.x
		elif _drag_active:
			_drag_active = false
			var dx: float = event.global_position.x - _drag_start_x
			if dx < -55.0 and GameStateManager.active_asset_index < GameStateManager.assets_state.size() - 1:
				ChiptuneAudioManager.play_carousel_swipe()
				GameStateManager.select_asset(GameStateManager.active_asset_index + 1)
			elif dx > 55.0 and GameStateManager.active_asset_index > 0:
				ChiptuneAudioManager.play_carousel_swipe()
				GameStateManager.select_asset(GameStateManager.active_asset_index - 1)
			_snap_card_back()
	elif event is InputEventMouseMotion and _drag_active and _card != null:
		var dx: float = event.global_position.x - _drag_start_x
		_card.position.x = _card_base_x + clampf(dx * 0.45, -75.0, 75.0)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_drag_active = true
			_drag_start_x = event.position.x
		elif _drag_active:
			_drag_active = false
			var dx: float = event.position.x - _drag_start_x
			if dx < -55.0 and GameStateManager.active_asset_index < GameStateManager.assets_state.size() - 1:
				ChiptuneAudioManager.play_carousel_swipe()
				GameStateManager.select_asset(GameStateManager.active_asset_index + 1)
			elif dx > 55.0 and GameStateManager.active_asset_index > 0:
				ChiptuneAudioManager.play_carousel_swipe()
				GameStateManager.select_asset(GameStateManager.active_asset_index - 1)
			_snap_card_back()
	elif event is InputEventScreenDrag and _drag_active and _card != null:
		var dx: float = event.position.x - _drag_start_x
		_card.position.x = _card_base_x + clampf(dx * 0.45, -75.0, 75.0)


func _snap_card_back() -> void:
	if _card == null:
		return
	var tw := create_tween()
	tw.tween_property(_card, "position:x", _card_base_x, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _refresh_ui() -> void:
	ChiptuneAudioManager.set_duel_intensity(GameStateManager.current_turn >= GameStateManager.max_turns - 4)
	var idx := GameStateManager.active_asset_index
	var asset := GameStateManager.assets_state[idx]
	var total := GameStateManager.assets_state.size()
	_title_lbl.text = LocalizationManager.tf("asset_title_fmt", [asset["pair"], idx + 1, total])

	var has_left := idx > 0
	_left_peek_card.visible = has_left
	if has_left:
		var la := GameStateManager.assets_state[idx - 1]
		var lsym := str(la["short_label"]).left(4)
		_left_peek_title.text = lsym
		_left_peek_bot.text = lsym
		if idx - 1 < GameStateManager.sim_candles.size():
			_left_peek_chart.set_candles(GameStateManager.sim_candles[idx - 1], float(la["pnl"]))

	var has_right := idx < total - 1
	_right_peek_card.visible = has_right
	if has_right:
		var ra := GameStateManager.assets_state[idx + 1]
		var rsym := str(ra["short_label"]).left(4)
		_right_peek_title.text = rsym
		_right_peek_bot.text = rsym
		if idx + 1 < GameStateManager.sim_candles.size():
			_right_peek_chart.set_candles(GameStateManager.sim_candles[idx + 1], float(ra["pnl"]))

	var price := float(asset["price"])
	var price_str := UIStyleFactory.format_money(price, true)
	_price_top_lbl.text = price_str
	_price_bot_lbl.text = price_str

	var chg := float(asset["change_pct"])
	var chg_str := ("+%.1f%%" % chg) if chg >= 0.0 else ("%.1f%%" % chg)
	var chg_col := Color("#56F59C") if chg >= 0.0 else Color("#FF5B7A")
	_chg_top_lbl.text = chg_str
	_chg_bot_lbl.text = chg_str
	_chg_top_lbl.add_theme_color_override("font_color", chg_col)
	_chg_bot_lbl.add_theme_color_override("font_color", chg_col)

	var pnl := float(asset["pnl"])
	var active_qty := float(asset["position_qty"])
	var has_cash := GameStateManager.p1_cash >= 1.0
	if _cash_lbl != null:
		_cash_lbl.text = LocalizationManager.tf("cash_fmt", [UIStyleFactory.format_money(GameStateManager.p1_cash, false)]) if has_cash else LocalizationManager.t("insufficient_funds")
		_cash_lbl.add_theme_color_override("font_color", Color("#56F8FF") if has_cash else Color("#FF6B8A"))
	if _buy_btn != null:
		var is_covering := active_qty < -0.00001
		_buy_btn.text = LocalizationManager.t("cover_close_btn") if is_covering else LocalizationManager.t("buy_btn")
		_buy_btn.disabled = (not is_covering) and (not has_cash)
		_buy_btn.modulate = Color(1, 1, 1, 0.42) if _buy_btn.disabled else Color(1, 1, 1, 1.0)
	if _sell_btn != null:
		var is_selling := active_qty > 0.00001
		_sell_btn.text = LocalizationManager.t("sell_close_btn") if is_selling else LocalizationManager.t("short_btn")
		_sell_btn.disabled = (not is_selling) and (not has_cash)
		_sell_btn.modulate = Color(1, 1, 1, 0.42) if _sell_btn.disabled else Color(1, 1, 1, 1.0)
	_pnl_badge_lbl.text = ("+" + UIStyleFactory.format_money(pnl, false)) if pnl > 0.0 else UIStyleFactory.format_money(pnl, false)
	_update_indicator_signal(idx)
	if idx < GameStateManager.sim_candles.size():
		_chart.set_candles(GameStateManager.sim_candles[idx], pnl)
	else:
		_chart.load_from_anchors(asset["anchors"], pnl)
	if idx < GameStateManager.sim_price_series.size() and absf(active_qty) > 0.00001:
		var entry_p := float(asset["avg_entry"])
		var s: Array = GameStateManager.sim_price_series[idx]
		var step_cnt := mini(GameStateManager.warmup_steps + GameStateManager.current_turn, s.size())
		var arrow := " ↑" if price > entry_p else (" ↓" if price < entry_p else "")
		var entry_lbl := LocalizationManager.tf("entry_fmt", [UIStyleFactory.format_money(entry_p, true)]) + arrow
		_chart.set_entry_marker(true, entry_p, s, step_cnt, active_qty > 0.0, price, entry_lbl)
	else:
		_chart.set_entry_marker(false, 0.0, [], 0, true, 0.0, "")
	_slider.set_percent(GameStateManager.allocation_percent)

	for i in range(4):
		var a := GameStateManager.assets_state[i]
		var apnl := float(a["pnl"])
		var border := Color("#4A5D76")
		var bg := Color("#161D2C")
		var txt := Color("#8B9BB0")
		var val_str := LocalizationManager.t("pos_flat")
		if apnl > 0.0:
			border = Color("#4AF5FF") if i == idx else Color("#00E676")
			bg = Color("#0D262B") if i == idx else Color("#0C261D")
			txt = Color("#77F7B5")
			val_str = "+" + UIStyleFactory.format_money(apnl, false)
		elif apnl < 0.0:
			border = Color("#FF3B66")
			bg = Color("#2C101B")
			txt = Color("#FF6B8A")
			val_str = UIStyleFactory.format_money(apnl, false)
		elif absf(float(a["position_qty"])) > 0.00001:
			border = Color("#4AF5FF") if i == idx else Color("#567090")
			txt = Color("#56F8FF")
			val_str = LocalizationManager.t("pos_long") if float(a["position_qty"]) > 0.0 else LocalizationManager.t("pos_short")
		UIStyleFactory.apply_arcade_button(
			_chip_buttons[i],
			UIStyleFactory.neon_outline_button(bg, border, 10, 5, 0.50 if i == idx else 0.30),
			UIStyleFactory.neon_outline_button(bg, border, 10, 2, 0.25),
			UIStyleFactory.neon_outline_button(bg.lightened(0.08), border, 10, 5, 0.65),
			Color.WHITE,
			14,
			false
		)
		_chip_val_labels[i].text = val_str
		_chip_val_labels[i].add_theme_color_override("font_color", txt)


func _update_indicator_signal(idx: int) -> void:
	if _signal_pill == null or _signal_lbl == null:
		return
	if idx >= GameStateManager.sim_price_series.size():
		_signal_pill.visible = false
		return
	var s: Array = GameStateManager.sim_price_series[idx]
	var end_idx := mini(GameStateManager.warmup_steps + GameStateManager.current_turn - 1, s.size() - 1)
	if end_idx < 4:
		_signal_pill.visible = false
		return
	_signal_pill.visible = true

	var cur := float(s[end_idx])
	var win := mini(5, end_idx + 1)
	var sum := 0.0
	for k in range(end_idx - win + 1, end_idx + 1):
		sum += float(s[k])
	var sma := sum / float(win)

	var sq := 0.0
	for k in range(end_idx - win + 1, end_idx + 1):
		var d := float(s[k]) - sma
		sq += d * d
	var stddev := sqrt(sq / float(win))
	var bb_upper := sma + 2.0 * stddev
	var bb_lower := sma - 2.0 * stddev

	var gains := 0.0
	var losses := 0.0
	for k in range(maxi(1, end_idx - 5), end_idx + 1):
		var diff := float(s[k]) - float(s[k - 1])
		if diff >= 0.0:
			gains += diff
		else:
			losses += absf(diff)
	var rsi := 100.0 if losses < 0.0001 else (100.0 - (100.0 / (1.0 + gains / losses)))

	var sig_text := LocalizationManager.t("sig_sma_above") if cur >= sma else LocalizationManager.t("sig_sma_below")
	var col := Color("#00E676") if cur >= sma else Color("#FF4A6E")
	var bg := Color("#0A2C1E") if cur >= sma else Color("#32101B")
	if rsi >= 70.0:
		sig_text = LocalizationManager.tf("sig_rsi_overbought_fmt", [int(round(rsi))])
		col = Color("#FF6B8A")
		bg = Color("#32101B")
	elif rsi <= 30.0:
		sig_text = LocalizationManager.tf("sig_rsi_oversold_fmt", [int(round(rsi))])
		col = Color("#56F59C")
		bg = Color("#0A2C1E")
	elif stddev > 0.0001 and cur >= bb_upper * 0.995:
		sig_text = LocalizationManager.t("sig_bb_upper")
		col = Color("#FFD54F")
		bg = Color("#2E220B")
	elif stddev > 0.0001 and cur <= bb_lower * 1.005:
		sig_text = LocalizationManager.t("sig_bb_lower")
		col = Color("#56F8FF")
		bg = Color("#0E2A33")
	elif cur > float(s[maxi(0, end_idx - 2)]) and cur >= sma:
		sig_text = LocalizationManager.t("sig_macd_bull")
		col = Color("#56F59C")
		bg = Color("#0A2C1E")
	elif cur < float(s[maxi(0, end_idx - 2)]) and cur < sma:
		sig_text = LocalizationManager.t("sig_macd_bear")
		col = Color("#FF6B8A")
		bg = Color("#32101B")

	_signal_pill.add_theme_stylebox_override("panel", UIStyleFactory.glow_card(bg, col, 2, 12, 0.45, 6))
	_signal_lbl.text = sig_text
	_signal_lbl.add_theme_color_override("font_color", col)
