extends Control

const ICON_LEFT := preload("res://assets/ui/icons/chevron_left.png")
const ICON_RIGHT := preload("res://assets/ui/icons/chevron_right.png")

var _top_bar: DuelTopBar
var _title_lbl: Label
var _cv_lbl: Label
var _timer_lbl: Label
var _status_banner: Label
var _canvas: TrajectoryCanvas
var _chip_buttons: Array[Button] = []
var _chip_status_labels: Array[Label] = []
var _preset_buttons: Array[Button] = []
var _peeking_title: Label
var _prep_timer: float = 30.0
var _last_tick_sec: int = 6
var _submitting: bool = false
var _waiting_poll_timer: Timer


func _ready() -> void:
	ChiptuneAudioManager.play_lobby_bgm()
	_build_ui()
	GameStateManager.asset_selected.connect(func(_i: int) -> void: _refresh_ui())
	GameStateManager.charts_updated.connect(_refresh_ui)
	_waiting_poll_timer = Timer.new()
	_waiting_poll_timer.wait_time = 1.5
	_waiting_poll_timer.timeout.connect(_poll_for_trading_start)
	add_child(_waiting_poll_timer)
	_refresh_ui()


func _process(delta: float) -> void:
	if _submitting:
		return
	_prep_timer = maxf(0.0, _prep_timer - delta)
	var secs := int(ceil(_prep_timer))
	if secs >= 1 and secs <= 5 and secs != _last_tick_sec:
		_last_tick_sec = secs
		ChiptuneAudioManager.play_timer_tick(secs)
	if _timer_lbl != null:
		_timer_lbl.text = "%ds" % secs
	if _top_bar != null:
		_top_bar.update_telemetry(
			GameStateManager.p1_cash,
			GameStateManager.p2_cash,
			LocalizationManager.t("phase_preparation"),
			"00:%02d" % secs
		)
	if _prep_timer <= 0.0:
		_auto_fix_and_lock()


func _auto_fix_and_lock() -> void:
	for i in range(GameStateManager.assets_state.size()):
		if float(GameStateManager.assets_state[i]["cv"]) < GameStateManager.min_volatility_cv:
			var prev_idx := GameStateManager.active_asset_index
			GameStateManager.active_asset_index = i
			GameStateManager.apply_preset_template("BULL RUN")
			GameStateManager.active_asset_index = prev_idx
	_on_lock_charts()


func _on_lock_charts() -> void:
	if _submitting:
		return
	if not GameStateManager.all_charts_valid():
		ChiptuneAudioManager.play_elastic_warp()
		if _status_banner != null:
			_status_banner.text = LocalizationManager.tf("cv_err_all_fmt", [GameStateManager.min_volatility_cv])
			_status_banner.visible = true
		return
	_submitting = true
	ChiptuneAudioManager.play_lock()
	if not GameStateManager.match_id.is_empty():
		var drawn := GameStateManager.build_drawn_charts_payload()
		NetworkManager.submit_charts(GameStateManager.match_id, drawn, func(ok: bool, code: int, payload: Dictionary) -> void:
			if ok:
				GameStateManager.apply_match_payload(payload)
				var data: Dictionary = payload.get("data", payload)
				if str(data.get("status", "")) == "TRADING":
					GameStateManager.go_to_screen(4)
				else:
					if _status_banner != null:
						_status_banner.text = LocalizationManager.t("waiting_rival_charts")
						_status_banner.add_theme_color_override("font_color", Color("#56F8FF"))
						_status_banner.visible = true
					_waiting_poll_timer.start()
			elif code == 422:
				_submitting = false
				ChiptuneAudioManager.play_elastic_warp()
				if _status_banner != null:
					_status_banner.text = str(payload.get("message", LocalizationManager.t("chart_too_flat")))
					_status_banner.add_theme_color_override("font_color", Color("#FF6B8A"))
					_status_banner.visible = true
			else:
				GameStateManager.go_to_screen(4)
		)
	else:
		GameStateManager.go_to_screen(4)


func _poll_for_trading_start() -> void:
	if GameStateManager.match_id.is_empty():
		_waiting_poll_timer.stop()
		return
	NetworkManager.fetch_match(GameStateManager.match_id, func(ok: bool, _code: int, payload: Dictionary) -> void:
		if not ok:
			return
		var data: Dictionary = payload.get("data", payload)
		if str(data.get("status", "")) == "TRADING":
			_waiting_poll_timer.stop()
			GameStateManager.apply_match_payload(payload)
			GameStateManager.go_to_screen(4)
	)


func _build_ui() -> void:
	var bg := CyberBackground.new()
	bg.size = Vector2(768, 1376)
	add_child(bg)

	_top_bar = DuelTopBar.new()
	_top_bar.phase_text = LocalizationManager.t("phase_preparation")
	_top_bar.timer_text = "00:30"
	_top_bar.size = Vector2(768, 200)
	add_child(_top_bar)

	var peek_card := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0E0B1A"), Color("#E632A8"), 3, 18, 0.45, 10),
		Vector2(660, 290),
		Vector2(220, 560)
	)
	add_child(peek_card)
	_peeking_title = UIStyleFactory.make_label("TSL", 22, Color("#DCE6F5"), true)
	_peeking_title.position = Vector2(22, 26)
	_peeking_title.size = Vector2(120, 32)
	peek_card.add_child(_peeking_title)
	var peek_sub := UIStyleFactory.make_label(LocalizationManager.t("asset_label"), 16, Color("#8899B0"), false)
	peek_sub.position = Vector2(24, 62)
	peek_sub.size = Vector2(100, 24)
	peek_card.add_child(peek_sub)
	var peek_chart := ChartRenderer2D.new()
	peek_chart.is_peeking = true
	peek_chart.accent_color = Color("#E632A8")
	peek_chart.position = Vector2(18, 120)
	peek_chart.size = Vector2(180, 340)
	peek_card.add_child(peek_chart)
	var peek_bot := UIStyleFactory.make_label("TSL", 28, Color("#E632A8"), true)
	peek_bot.position = Vector2(22, 488)
	peek_bot.size = Vector2(120, 40)
	peek_card.add_child(peek_bot)

	var card := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0B1120"), Color("#4AF5FF"), 4, 20, 0.65, 16),
		Vector2(140, 260),
		Vector2(488, 622)
	)
	add_child(card)

	_title_lbl = UIStyleFactory.make_label("BTC/USD - ASSET 1/4", 19, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
	_title_lbl.position = Vector2(18, 22)
	_title_lbl.size = Vector2(452, 34)
	card.add_child(_title_lbl)

	_cv_lbl = UIStyleFactory.make_label("CV: 0.082 (VALID)", 19, Color("#77F7B5"), false, HORIZONTAL_ALIGNMENT_RIGHT)
	_cv_lbl.position = Vector2(24, 72)
	_cv_lbl.size = Vector2(438, 30)
	card.add_child(_cv_lbl)

	_canvas = TrajectoryCanvas.new()
	_canvas.position = Vector2(24, 124)
	_canvas.size = Vector2(440, 466)
	_canvas.anchors_changed.connect(func(new_anchors: Array) -> void:
		if _status_banner != null:
			_status_banner.visible = false
		GameStateManager.update_active_anchors(new_anchors)
	)
	card.add_child(_canvas)

	_status_banner = UIStyleFactory.make_label("", 17, Color("#FF6B8A"), false, HORIZONTAL_ALIGNMENT_CENTER)
	_status_banner.position = Vector2(140, 218)
	_status_banner.size = Vector2(488, 30)
	_status_banner.visible = false
	add_child(_status_banner)

	var left_btn := Button.new()
	left_btn.flat = true
	left_btn.position = Vector2(68, 536)
	left_btn.size = Vector2(56, 84)
	left_btn.pressed.connect(func() -> void:
		ChiptuneAudioManager.play_carousel_swipe()
		GameStateManager.step_asset(-1)
	)
	add_child(left_btn)
	var l_icon := TextureRect.new()
	l_icon.texture = ICON_LEFT
	l_icon.position = Vector2(8, 12)
	l_icon.size = Vector2(40, 60)
	l_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	l_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	l_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	l_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_btn.add_child(l_icon)

	var right_btn := Button.new()
	right_btn.flat = true
	right_btn.position = Vector2(624, 536)
	right_btn.size = Vector2(44, 84)
	right_btn.pressed.connect(func() -> void:
		ChiptuneAudioManager.play_carousel_swipe()
		GameStateManager.step_asset(1)
	)
	add_child(right_btn)
	var r_icon := TextureRect.new()
	r_icon.texture = ICON_RIGHT
	r_icon.position = Vector2(4, 14)
	r_icon.size = Vector2(36, 56)
	r_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_btn.add_child(r_icon)

	var chip_w := 162.0
	var gap := 12.0
	var start_x := 42.0
	_chip_buttons.clear()
	_chip_status_labels.clear()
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

		var name_lbl := UIStyleFactory.make_label("%d. %s:" % [i + 1, GameStateManager.assets_state[i]["short_label"]], 17, Color.WHITE, false, HORIZONTAL_ALIGNMENT_CENTER)
		name_lbl.position = Vector2(4, 10)
		name_lbl.size = Vector2(chip_w - 8, 28)
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(name_lbl)

		var st_lbl := UIStyleFactory.make_label("READY", 17, Color("#77F7B5"), false, HORIZONTAL_ALIGNMENT_CENTER)
		st_lbl.position = Vector2(4, 42)
		st_lbl.size = Vector2(chip_w - 8, 28)
		st_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(st_lbl)
		_chip_status_labels.append(st_lbl)

	var val_caption := UIStyleFactory.make_label(LocalizationManager.t("validation_chips_dock"), 19, Color("#F0F4FA"), true)
	val_caption.position = Vector2(48, 998)
	val_caption.size = Vector2(520, 34)
	add_child(val_caption)

	var preset_keys: Array[String] = ["preset_bull_run", "preset_crash", "preset_sawtooth", "preset_reversal"]
	var presets: Array[String] = ["BULL RUN", "CRASH", "SAWTOOTH", "REVERSAL"]
	_preset_buttons.clear()
	for i in range(presets.size()):
		var pname: String = presets[i]
		var btn := Button.new()
		btn.position = Vector2(42.0 + float(i) * 172.0, 1072)
		btn.size = Vector2(162, 58)
		btn.text = "[" + LocalizationManager.t(preset_keys[i]) + "]"
		btn.pressed.connect(func() -> void:
			ChiptuneAudioManager.play_click()
			GameStateManager.apply_preset_template(pname)
		)
		add_child(btn)
		_preset_buttons.append(btn)

	var preset_caption := UIStyleFactory.make_label(LocalizationManager.t("preset_templates_rail"), 19, Color("#F0F4FA"), true, HORIZONTAL_ALIGNMENT_CENTER)
	preset_caption.position = Vector2(48, 1146)
	preset_caption.size = Vector2(672, 34)
	add_child(preset_caption)

	var reset_btn := Button.new()
	reset_btn.position = Vector2(42, 1212)
	reset_btn.size = Vector2(236, 98)
	reset_btn.text = LocalizationManager.t("reset")
	UIStyleFactory.apply_arcade_button(
		reset_btn,
		UIStyleFactory.neon_outline_button(Color("#1A2232"), Color("#8090A6"), 14, 9, 0.35),
		UIStyleFactory.neon_outline_button(Color("#121824"), Color("#607086"), 14, 4, 0.2),
		UIStyleFactory.neon_outline_button(Color("#243044"), Color("#A2B2C8"), 14, 9, 0.5),
		Color("#F2556E"),
		24
	)
	reset_btn.pressed.connect(func() -> void:
		ChiptuneAudioManager.play_click()
		GameStateManager.reset_active_chart()
	)
	add_child(reset_btn)

	var lock_btn := Button.new()
	lock_btn.position = Vector2(298, 1212)
	lock_btn.size = Vector2(428, 98)
	lock_btn.text = LocalizationManager.t("lock_charts")
	UIStyleFactory.apply_arcade_button(
		lock_btn,
		UIStyleFactory.neon_outline_button(Color("#281D0B"), Color("#F5B841"), 14, 9, 0.60),
		UIStyleFactory.neon_outline_button(Color("#1E1508"), Color("#D99B28"), 14, 4, 0.30),
		UIStyleFactory.neon_outline_button(Color("#36260E"), Color("#FFD26A"), 14, 9, 0.78),
		Color("#F5C35C"),
		24
	)
	lock_btn.pressed.connect(_on_lock_charts)
	add_child(lock_btn)

	_timer_lbl = UIStyleFactory.make_label("30s", 22, Color("#F5C35C"), true, HORIZONTAL_ALIGNMENT_CENTER)
	_timer_lbl.position = Vector2(298, 1322)
	_timer_lbl.size = Vector2(428, 34)
	add_child(_timer_lbl)


func _refresh_ui() -> void:
	var idx := GameStateManager.active_asset_index
	var asset := GameStateManager.assets_state[idx]
	_title_lbl.text = LocalizationManager.tf("asset_title_fmt", [asset["pair"], idx + 1, 4])
	_peeking_title.text = str(asset["peeking_name"]).left(3)

	var cv := float(asset["cv"])
	var valid := cv >= GameStateManager.min_volatility_cv
	_cv_lbl.text = LocalizationManager.tf("cv_fmt", [cv, LocalizationManager.t("cv_valid") if valid else LocalizationManager.t("cv_too_flat")])
	_cv_lbl.add_theme_color_override("font_color", Color("#77F7B5") if valid else Color("#FF5B7A"))

	_canvas.set_anchors(asset["anchors"], Color("#4AF5FF"))

	for i in range(4):
		var a := GameStateManager.assets_state[i]
		var st := str(a["status"])
		var border := Color("#4A5D76")
		var bg := Color("#161D2C")
		var txt := Color("#8B9BB0")
		if st == "READY":
			border = Color("#4AF5FF") if i == idx else Color("#00E676")
			bg = Color("#0D262B") if i == idx else Color("#0C261D")
			txt = Color("#77F7B5")
		elif st == "FLAT":
			border = Color("#FF3B66")
			bg = Color("#2C101B")
			txt = Color("#FF6B8A")
		UIStyleFactory.apply_arcade_button(
			_chip_buttons[i],
			UIStyleFactory.neon_outline_button(bg, border, 10, 5, 0.50 if i == idx else 0.30),
			UIStyleFactory.neon_outline_button(bg, border, 10, 2, 0.25),
			UIStyleFactory.neon_outline_button(bg.lightened(0.08), border, 10, 5, 0.65),
			Color.WHITE,
			14,
			false
		)
		_chip_status_labels[i].text = LocalizationManager.t("status_ready") if st == "READY" else LocalizationManager.t("status_flat")
		_chip_status_labels[i].add_theme_color_override("font_color", txt)

	var presets: Array[String] = ["BULL RUN", "CRASH", "SAWTOOTH", "REVERSAL"]
	for i in range(_preset_buttons.size()):
		var active: bool = (presets[i] == GameStateManager.selected_template)
		var border := Color("#4AF5FF") if active else Color("#526882")
		var bg := Color("#0E2A33") if active else Color("#101724")
		var txt := Color("#5EF8FF") if active else Color("#9BB0C6")
		UIStyleFactory.apply_arcade_button(
			_preset_buttons[i],
			UIStyleFactory.neon_outline_button(bg, border, 8, 4, 0.55 if active else 0.15),
			UIStyleFactory.neon_outline_button(bg, border, 8, 2, 0.25),
			UIStyleFactory.neon_outline_button(bg.lightened(0.08), border, 8, 4, 0.65),
			txt,
			15,
			false
		)
