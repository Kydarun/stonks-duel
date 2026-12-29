extends Control

const ICON_CROWN := preload("res://assets/ui/icons/crown.png")
const ICON_TROPHY := preload("res://assets/ui/icons/trophy.png")


class StarIcon extends Control:
	@export var fill_col: Color = Color("#FFD54F")

	func _draw() -> void:
		var c := size * 0.5
		var outer := size.x * 0.46
		var inner := size.x * 0.20
		var pts: PackedVector2Array = []
		for i in range(10):
			var ang := -PI * 0.5 + float(i) * PI / 5.0
			var r := outer if (i % 2 == 0) else inner
			pts.append(c + Vector2(cos(ang) * r, sin(ang) * r))
		draw_circle(c, outer * 1.15, Color(fill_col.r, fill_col.g, fill_col.b, 0.25))
		draw_colored_polygon(pts, fill_col)
		draw_circle(c, inner * 0.55, Color("#FFF9C4"))


class LightningIcon extends Control:
	func _draw() -> void:
		var pts := PackedVector2Array([
			Vector2(size.x * 0.56, size.y * 0.06),
			Vector2(size.x * 0.16, size.y * 0.54),
			Vector2(size.x * 0.46, size.y * 0.54),
			Vector2(size.x * 0.34, size.y * 0.94),
			Vector2(size.x * 0.84, size.y * 0.42),
			Vector2(size.x * 0.54, size.y * 0.42),
		])
		draw_colored_polygon(pts, Color("#FFD54F"))
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_polyline(closed, Color("#FFF6BD"), 2.0, true)


class XpBar extends Control:
	var progress: float = 0.85

	func _draw() -> void:
		var h := size.y
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#162130")
		bg.border_color = Color("#465D78")
		bg.set_border_width_all(2)
		bg.set_corner_radius_all(int(h * 0.5))
		bg.draw(get_canvas_item(), Rect2(Vector2.ZERO, size))

		var pad := 4.0
		var fw := maxf((size.x - pad * 2.0) * progress, h)
		var fh := h - pad * 2.0
		var r_end := fh * 0.5
		draw_circle(Vector2(pad + r_end, pad + r_end), r_end, Color("#5472FF"))
		var inner_x := pad + r_end
		var inner_w := maxf(fw - fh, 0.0)
		var steps := 24
		var c1 := Color("#5472FF")
		var c2 := Color("#2EF8FF")
		for i in range(steps):
			var t := float(i) / float(steps - 1)
			var x0 := inner_x + inner_w * float(i) / float(steps)
			draw_rect(Rect2(Vector2(x0, pad), Vector2(inner_w / float(steps) + 1.0, fh)), c1.lerp(c2, t))
		draw_circle(Vector2(inner_x + inner_w, pad + r_end), r_end, c2)
		draw_rect(Rect2(Vector2(inner_x, pad), Vector2(inner_w, fh * 0.30)), Color(1, 1, 1, 0.22))


func _ready() -> void:
	_build_ui()


func _resolve_data() -> Dictionary:
	if not GameStateManager.last_scorecard.is_empty():
		var sc: Dictionary = GameStateManager.last_scorecard
		if sc.has("p1_pts"):
			return sc
		var hid := GameStateManager.human_player_id
		var roi_w := (str(sc.get("roi_winner_id", "")) == hid) if not hid.is_empty() else (GameStateManager.p1_roi >= GameStateManager.p2_roi)
		var dd_w := (str(sc.get("drawdown_winner_id", "")) == hid) if not hid.is_empty() else (GameStateManager.p1_max_drawdown <= GameStateManager.p2_max_drawdown)
		var sh_w := (str(sc.get("sharpe_winner_id", "")) == hid) if not hid.is_empty() else (GameStateManager.p1_sharpe >= GameStateManager.p2_sharpe)
		var p1_pts := (1 if roi_w else 0) + (1 if dd_w else 0) + (1 if sh_w else 0)
		var p1_win := (str(sc.get("winner_id", "")) == hid) if not hid.is_empty() else (p1_pts >= 2)
		return {
			"p1_roi": GameStateManager.p1_roi,
			"p2_roi": GameStateManager.p2_roi,
			"p1_dd": GameStateManager.p1_max_drawdown,
			"p2_dd": GameStateManager.p2_max_drawdown,
			"p1_sharpe": GameStateManager.p1_sharpe,
			"p2_sharpe": GameStateManager.p2_sharpe,
			"p1_roi_win": roi_w,
			"p1_dd_win": dd_w,
			"p1_sharpe_win": sh_w,
			"p1_pts": p1_pts,
			"p2_pts": 3 - p1_pts,
			"p1_overall_win": p1_win,
			"p1_trophy_delta": 25 if p1_win else -15,
			"p2_trophy_delta": -15 if p1_win else 25,
			"reward_xp": 350 if p1_win else 120,
			"reward_coins": int(sc.get("rewards", {}).get("coins", 150)) if p1_win else 40,
		}
	return GameStateManager.build_scorecard()


func _build_ui() -> void:
	var data := _resolve_data()
	var p1_won := bool(data["p1_overall_win"])
	ChiptuneAudioManager.stop_bgm()
	if p1_won and int(data["reward_coins"]) > 0:
		ChiptuneAudioManager.play_coin_spill()

	var bg := CyberBackground.new()
	bg.show_circuit = true
	bg.size = Vector2(768, 1376)
	add_child(bg)

	var banner_text := LocalizationManager.t("victory_banner") if p1_won else LocalizationManager.t("defeat_banner")
	var banner_col := Color("#FFE175") if p1_won else Color("#FF6B8A")
	var banner_glow := Color(1.0, 0.72, 0.15, 0.35) if p1_won else Color(1.0, 0.16, 0.36, 0.35)

	var star_l := StarIcon.new()
	star_l.fill_col = banner_col
	star_l.position = Vector2(88, 66)
	star_l.size = Vector2(58, 58)
	add_child(star_l)

	var star_r := StarIcon.new()
	star_r.fill_col = banner_col
	star_r.position = Vector2(622, 66)
	star_r.size = Vector2(58, 58)
	add_child(star_r)

	var v_shadow := UIStyleFactory.make_label(banner_text, 50, banner_glow, true, HORIZONTAL_ALIGNMENT_CENTER)
	v_shadow.position = Vector2(126, 62)
	v_shadow.size = Vector2(516, 76)
	add_child(v_shadow)

	var v_lbl := UIStyleFactory.make_label(banner_text, 50, banner_col, true, HORIZONTAL_ALIGNMENT_CENTER)
	v_lbl.position = Vector2(124, 58)
	v_lbl.size = Vector2(516, 76)
	add_child(v_lbl)

	var line_l := ColorRect.new()
	line_l.color = Color("#3BF5FF")
	line_l.position = Vector2(114, 152)
	line_l.size = Vector2(540, 3)
	add_child(line_l)

	var p1_box := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0A1220"), UIStyleFactory.COL_CYAN, 3, 14, 0.6, 12),
		Vector2(102, 248),
		Vector2(138, 128)
	)
	add_child(p1_box)
	var p1_tag := UIStyleFactory.make_label("P1", 14, UIStyleFactory.COL_CYAN, true)
	p1_tag.position = Vector2(12, 8)
	p1_tag.size = Vector2(36, 18)
	p1_box.add_child(p1_tag)
	var p1_av := PixelAvatar.new()
	p1_av.variant = "p1"
	p1_av.position = Vector2(24, 24)
	p1_av.size = Vector2(92, 92)
	p1_box.add_child(p1_av)

	var p2_box := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#120A1E"), UIStyleFactory.COL_MAGENTA, 3, 14, 0.6, 12),
		Vector2(528, 248),
		Vector2(138, 128)
	)
	add_child(p2_box)
	var p2_tag := UIStyleFactory.make_label("P2", 14, UIStyleFactory.COL_MAGENTA, true, HORIZONTAL_ALIGNMENT_RIGHT)
	p2_tag.position = Vector2(90, 8)
	p2_tag.size = Vector2(36, 18)
	p2_box.add_child(p2_tag)
	var p2_av := PixelAvatar.new()
	p2_av.variant = "p2"
	p2_av.position = Vector2(24, 24)
	p2_av.size = Vector2(92, 92)
	p2_box.add_child(p2_av)

	var winner_crown := TextureRect.new()
	winner_crown.texture = ICON_CROWN
	winner_crown.position = Vector2(136 if p1_won else 562, 206)
	winner_crown.size = Vector2(72, 54)
	winner_crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	winner_crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	winner_crown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(winner_crown)

	var p1_final_nav := GameStateManager.p1_nav
	var p2_final_nav := GameStateManager.p2_nav

	var p1_name := UIStyleFactory.make_label("P1 - " + GameStateManager.player_name, 17, Color("#77D4FF"), false, HORIZONTAL_ALIGNMENT_CENTER)
	p1_name.position = Vector2(36, 392)
	p1_name.size = Vector2(270, 26)
	add_child(p1_name)

	var p1_money := UIStyleFactory.make_label(UIStyleFactory.format_money(p1_final_nav, true), 23, Color("#6BF7A8") if p1_won else Color("#FF6B86"), false, HORIZONTAL_ALIGNMENT_CENTER)
	p1_money.position = Vector2(36, 424)
	p1_money.size = Vector2(270, 34)
	add_child(p1_money)

	var p1_delta := int(data["p1_trophy_delta"])
	var p1_tpill := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#121A24"), Color("#FFD54F") if p1_delta >= 0 else Color("#806848"), 2, 10, 0.4, 8),
		Vector2(98, 472),
		Vector2(146, 44)
	)
	add_child(p1_tpill)
	var p1_ti := TextureRect.new()
	p1_ti.texture = ICON_TROPHY
	p1_ti.position = Vector2(16, 8)
	p1_ti.size = Vector2(28, 28)
	p1_ti.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p1_ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p1_ti.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p1_tpill.add_child(p1_ti)
	var p1_tv := UIStyleFactory.make_label(("%+d" % p1_delta), 20, Color("#FFD54F") if p1_delta >= 0 else Color("#FF8068"), false, HORIZONTAL_ALIGNMENT_CENTER)
	p1_tv.position = Vector2(48, 2)
	p1_tv.size = Vector2(88, 40)
	p1_tpill.add_child(p1_tv)

	var vs_badge := NeonVSBadge.new()
	vs_badge.compact = true
	vs_badge.position = Vector2(292, 264)
	vs_badge.size = Vector2(184, 120)
	add_child(vs_badge)

	var score_pill := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0E1726"), Color("#3BF5FF"), 3, 12, 0.55, 10),
		Vector2(320, 412),
		Vector2(128, 52)
	)
	add_child(score_pill)
	var sc_l := UIStyleFactory.make_label(str(int(data["p1_pts"])), 25, Color("#FFD54F"), true, HORIZONTAL_ALIGNMENT_RIGHT)
	sc_l.position = Vector2(10, 4)
	sc_l.size = Vector2(38, 44)
	score_pill.add_child(sc_l)
	var sc_mid := UIStyleFactory.make_label("-", 22, Color("#8BA2BD"), true, HORIZONTAL_ALIGNMENT_CENTER)
	sc_mid.position = Vector2(48, 4)
	sc_mid.size = Vector2(32, 44)
	score_pill.add_child(sc_mid)
	var sc_r := UIStyleFactory.make_label(str(int(data["p2_pts"])), 25, Color("#FF4A6E"), true, HORIZONTAL_ALIGNMENT_LEFT)
	sc_r.position = Vector2(80, 4)
	sc_r.size = Vector2(38, 44)
	score_pill.add_child(sc_r)

	var p2_name := UIStyleFactory.make_label("P2 - " + GameStateManager.opponent_name, 17, Color("#FF8098"), false, HORIZONTAL_ALIGNMENT_CENTER)
	p2_name.position = Vector2(462, 392)
	p2_name.size = Vector2(270, 26)
	add_child(p2_name)

	var p2_money := UIStyleFactory.make_label(UIStyleFactory.format_money(p2_final_nav, true), 23, Color("#FF6B86") if p1_won else Color("#6BF7A8"), false, HORIZONTAL_ALIGNMENT_CENTER)
	p2_money.position = Vector2(462, 424)
	p2_money.size = Vector2(270, 34)
	add_child(p2_money)

	var p2_delta := int(data["p2_trophy_delta"])
	var p2_tpill := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#121A24"), Color("#FFD54F") if p2_delta >= 0 else Color("#806848"), 2, 10, 0.35, 6),
		Vector2(524, 472),
		Vector2(146, 44)
	)
	add_child(p2_tpill)
	var p2_ti := TextureRect.new()
	p2_ti.texture = ICON_TROPHY
	p2_ti.position = Vector2(16, 8)
	p2_ti.size = Vector2(28, 28)
	p2_ti.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	p2_ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p2_ti.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p2_tpill.add_child(p2_ti)
	var p2_tv := UIStyleFactory.make_label(("%+d" % p2_delta), 20, Color("#FFD54F") if p2_delta >= 0 else Color("#FF8068"), false, HORIZONTAL_ALIGNMENT_CENTER)
	p2_tv.position = Vector2(48, 2)
	p2_tv.size = Vector2(88, 40)
	p2_tpill.add_child(p2_tv)

	var scorecard := UIStyleFactory.make_panel(
		UIStyleFactory.glow_card(Color("#0A1222"), Color("#3BF5FF"), 4, 20, 0.65, 16),
		Vector2(44, 540),
		Vector2(680, 444)
	)
	add_child(scorecard)

	var rows := [
		{
			"title": LocalizationManager.t("roi"),
			"p1": "%+.1f%%" % float(data["p1_roi"]),
			"p2": "%+.1f%%" % float(data["p2_roi"]),
			"p1_win": bool(data["p1_roi_win"]),
			"y": 28,
		},
		{
			"title": LocalizationManager.t("max_drawdown"),
			"p1": "%.1f%%" % float(data["p1_dd"]),
			"p2": "%.1f%%" % float(data["p2_dd"]),
			"p1_win": bool(data["p1_dd_win"]),
			"y": 172,
		},
		{
			"title": LocalizationManager.t("sharpe_ratio"),
			"p1": "%.2f" % float(data["p1_sharpe"]),
			"p2": "%.2f" % float(data["p2_sharpe"]),
			"p1_win": bool(data["p1_sharpe_win"]),
			"y": 316,
		},
	]
	for i in range(rows.size()):
		var r: Dictionary = rows[i]
		var ry: float = r["y"]
		if i > 0:
			var sep := ColorRect.new()
			sep.color = Color("#2D3E54")
			sep.position = Vector2(34, ry - 18)
			sep.size = Vector2(612, 2)
			scorecard.add_child(sep)

		var lbl := UIStyleFactory.make_label(r["title"], 20, Color.WHITE, true, HORIZONTAL_ALIGNMENT_CENTER)
		lbl.position = Vector2(20, ry)
		lbl.size = Vector2(640, 32)
		scorecard.add_child(lbl)

		var p1_win: bool = r["p1_win"]
		var box_l := UIStyleFactory.make_panel(
			UIStyleFactory.glow_card(
				Color("#0E3622") if p1_win else Color("#30121D"),
				Color("#00E676") if p1_win else Color("#FF2A5E"),
				3, 12, 0.55, 10
			),
			Vector2(36, ry + 42),
			Vector2(292, 66)
		)
		scorecard.add_child(box_l)
		var val_l := UIStyleFactory.make_label(r["p1"], 24, Color("#6BF7A8") if p1_win else Color("#FF7590"), false, HORIZONTAL_ALIGNMENT_CENTER)
		val_l.position = Vector2(46 if p1_win else 8, 6)
		val_l.size = Vector2(238 if p1_win else 276, 54)
		box_l.add_child(val_l)
		if p1_win:
			var cr_l := TextureRect.new()
			cr_l.texture = ICON_CROWN
			cr_l.position = Vector2(18, 13)
			cr_l.size = Vector2(42, 40)
			cr_l.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			cr_l.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			cr_l.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			box_l.add_child(cr_l)

		var box_r := UIStyleFactory.make_panel(
			UIStyleFactory.glow_card(
				Color("#0E3622") if not p1_win else Color("#30121D"),
				Color("#00E676") if not p1_win else Color("#FF2A5E"),
				3, 12, 0.55, 10
			),
			Vector2(352, ry + 42),
			Vector2(292, 66)
		)
		scorecard.add_child(box_r)
		var val_r := UIStyleFactory.make_label(r["p2"], 24, Color("#6BF7A8") if not p1_win else Color("#FF7590"), false, HORIZONTAL_ALIGNMENT_CENTER)
		val_r.position = Vector2(8, 6)
		val_r.size = Vector2(238 if not p1_win else 276, 54)
		box_r.add_child(val_r)
		if not p1_win:
			var cr_r := TextureRect.new()
			cr_r.texture = ICON_CROWN
			cr_r.position = Vector2(230, 13)
			cr_r.size = Vector2(42, 40)
			cr_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			cr_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			cr_r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			box_r.add_child(cr_r)

	var rew_lbl := UIStyleFactory.make_label(LocalizationManager.t("rewards"), 18, Color.WHITE, true)
	rew_lbl.position = Vector2(46, 1034)
	rew_lbl.size = Vector2(180, 32)
	add_child(rew_lbl)

	var rew_val := UIStyleFactory.make_label(LocalizationManager.tf("rewards_fmt", [int(data["reward_xp"]), int(data["reward_coins"])]), 18, Color("#F5C35C"), true)
	rew_val.position = Vector2(218, 1034)
	rew_val.size = Vector2(480, 32)
	add_child(rew_val)

	var xp_bar := XpBar.new()
	xp_bar.progress = float(GameStateManager.player_xp_pct) / 100.0
	xp_bar.position = Vector2(46, 1084)
	xp_bar.size = Vector2(618, 40)
	add_child(xp_bar)

	var xp_lbl := UIStyleFactory.make_label(LocalizationManager.tf("lvl_pct_fmt", [GameStateManager.player_level, GameStateManager.player_xp_pct]), 18, Color("#0E1726"), true, HORIZONTAL_ALIGNMENT_CENTER)
	xp_lbl.position = Vector2(46, 1084)
	xp_lbl.size = Vector2(560, 40)
	add_child(xp_lbl)

	var xp_star := StarIcon.new()
	xp_star.position = Vector2(668, 1072)
	xp_star.size = Vector2(62, 62)
	add_child(xp_star)

	var play_btn := Button.new()
	play_btn.position = Vector2(44, 1176)
	play_btn.size = Vector2(394, 128)
	play_btn.text = ""
	UIStyleFactory.apply_arcade_button(
		play_btn,
		UIStyleFactory.neon_outline_button(Color("#083320"), Color("#00F07A"), 16, 10, 0.65),
		UIStyleFactory.neon_outline_button(Color("#062618"), Color("#00C866"), 16, 4, 0.3),
		UIStyleFactory.neon_outline_button(Color("#0D4A2E"), Color("#42FFA4"), 16, 10, 0.82),
		Color("#6BF7A8"),
		24
	)
	play_btn.pressed.connect(func() -> void:
		ChiptuneAudioManager.play_click()
		GameStateManager.reset_match_assets()
		GameStateManager.go_to_screen(2)
	)
	add_child(play_btn)

	var bolt := LightningIcon.new()
	bolt.position = Vector2(34, 24)
	bolt.size = Vector2(66, 72)
	bolt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_btn.add_child(bolt)

	var play_lbl := UIStyleFactory.make_label(LocalizationManager.t("play_again_btn"), 28, Color("#6BF7A8"), true, HORIZONTAL_ALIGNMENT_CENTER)
	play_lbl.position = Vector2(104, 14)
	play_lbl.size = Vector2(262, 92)
	play_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_btn.add_child(play_lbl)

	var lobby_btn := Button.new()
	lobby_btn.position = Vector2(468, 1176)
	lobby_btn.size = Vector2(258, 128)
	lobby_btn.text = LocalizationManager.t("lobby")
	UIStyleFactory.apply_arcade_button(
		lobby_btn,
		UIStyleFactory.solid_arcade_button(Color("#2D4A5B"), Color("#182B36"), Color("#1C3442"), 16, 10, 0.45),
		UIStyleFactory.solid_arcade_button(Color("#213846"), Color("#12212A"), Color("#14242E"), 16, 4, 0.2),
		UIStyleFactory.solid_arcade_button(Color("#395E73"), Color("#203948"), Color("#1C3442"), 16, 10, 0.6),
		Color("#BFD6E6"),
		28
	)
	lobby_btn.pressed.connect(func() -> void:
		ChiptuneAudioManager.play_click()
		GameStateManager.go_to_screen(1)
	)
	add_child(lobby_btn)
