extends Node

enum MatchState { IDLE, MATCHMAKING, PREP, IN_ROUND, RESULT }

signal state_changed(new_state: MatchState)
signal asset_selected(index: int)
signal allocation_changed(percent: int)
signal charts_updated()
signal telemetry_updated()
signal profile_updated()
signal toast_requested(message: String, is_error: bool)

const DEFAULT_ASSETS: Array[Dictionary] = [
	{
		"id": "",
		"symbol": "BTC",
		"pair": "BTC/USD",
		"short_label": "BTC",
		"peeking_name": "TSLA",
		"base_price": 64200.0,
		"price": 64200.0,
		"prev_price": 61670.0,
		"change_pct": 4.1,
		"pnl": 0.0,
		"position_qty": 0.0,
		"position_pct": 0,
		"avg_entry": 0.0,
		"status": "READY",
		"cv": 0.082,
		"anchors": [0.22, 0.62, 0.16, 0.78, 0.36],
		"color_type": "cyan",
	},
	{
		"id": "",
		"symbol": "TSLA",
		"pair": "TSLA/USD",
		"short_label": "TSLA",
		"peeking_name": "EUR",
		"base_price": 248.50,
		"price": 248.50,
		"prev_price": 253.05,
		"change_pct": -1.8,
		"pnl": 0.0,
		"position_qty": 0.0,
		"position_pct": 0,
		"avg_entry": 0.0,
		"status": "READY",
		"cv": 0.068,
		"anchors": [0.70, 0.56, 0.68, 0.38, 0.44],
		"color_type": "magenta",
	},
	{
		"id": "",
		"symbol": "EUR",
		"pair": "EUR/USD",
		"short_label": "EUR",
		"peeking_name": "GOLD",
		"base_price": 1.0842,
		"price": 1.0842,
		"prev_price": 1.0842,
		"change_pct": 0.0,
		"pnl": 0.0,
		"position_qty": 0.0,
		"position_pct": 0,
		"avg_entry": 0.0,
		"status": "READY",
		"cv": 0.056,
		"anchors": [0.40, 0.62, 0.34, 0.58, 0.48],
		"color_type": "neutral",
	},
	{
		"id": "",
		"symbol": "GOLD",
		"pair": "XAU/USD",
		"short_label": "GOLD",
		"peeking_name": "BTC",
		"base_price": 2345.0,
		"price": 2345.0,
		"prev_price": 2317.20,
		"change_pct": 1.2,
		"pnl": 0.0,
		"position_qty": 0.0,
		"position_pct": 0,
		"avg_entry": 0.0,
		"status": "READY",
		"cv": 0.064,
		"anchors": [0.30, 0.42, 0.58, 0.52, 0.74],
		"color_type": "green",
	},
]

const STARTING_CASH: float = 10000.0
const SCENE_PATHS: Dictionary = {
	1: "res://scenes/views/MainLobby.tscn",
	2: "res://scenes/views/MatchmakingVS.tscn",
	3: "res://scenes/views/DuelPrep.tscn",
	4: "res://scenes/views/DuelBoard.tscn",
	5: "res://scenes/views/DuelResult.tscn",
}

const PRESET_TEMPLATES: Dictionary = {
	"BULL RUN": [0.22, 0.62, 0.16, 0.78, 0.36],
	"CRASH": [0.82, 0.65, 0.72, 0.32, 0.14],
	"SAWTOOTH": [0.20, 0.78, 0.24, 0.80, 0.26],
	"REVERSAL": [0.76, 0.42, 0.18, 0.56, 0.84],
}

var min_volatility_cv: float = 0.05
var max_turns: int = 20
var warmup_steps: int = 10
var backend_online: bool = false
var is_practice_match: bool = true
var google_auth_enabled: bool = false
var google_client_id: String = ""

var current_state: MatchState = MatchState.IDLE
var player_name: String = "PLAYER"
var player_avatar: String = "avatar_bull_runner"
var user_id: String = ""
var opponent_name: String = "BEAR_RAIDER"
var player_level: int = 1
var player_xp_pct: int = 0
var coins: int = 0
var gems: int = 0
var trophies: int = 0
var opponent_trophies: int = 0
var season_text: String = "SEASON 1: 14D LEFT"
var rank_tier: String = "THE BASEMENT GARAGE"
var arena_name: String = "THE BASEMENT GARAGE"
var has_live_profile: bool = false
var has_live_match: bool = false

var p1_cash: float = STARTING_CASH
var p1_nav: float = STARTING_CASH
var p1_peak_nav: float = STARTING_CASH
var p1_roi: float = 0.0
var p1_max_drawdown: float = 0.0
var p1_sharpe: float = 0.0

var p2_cash: float = STARTING_CASH
var p2_nav: float = STARTING_CASH
var p2_peak_nav: float = STARTING_CASH
var p2_roi: float = 0.0
var p2_max_drawdown: float = 0.0
var p2_sharpe: float = 0.0

var active_asset_index: int = 0
var allocation_percent: int = 50
var current_turn: int = 1
var server_turn: int = 0
var selected_template: String = "BULL RUN"
var match_id: String = ""
var human_player_id: String = ""
var opponent_player_id: String = ""
var auth_token: String = ""
var user_email: String = ""
var is_guest: bool = true
const AUTH_CFG_PATH := "user://auth.cfg"

var assets_state: Array[Dictionary] = []
var sim_price_series: Array = []
var sim_candles: Array = []
var last_scorecard: Dictionary = {}


func _ready() -> void:
	load_auth_token()
	reset_match_assets()


func save_auth_token(token: String) -> void:
	auth_token = token
	var cfg := ConfigFile.new()
	cfg.set_value("auth", "token", token)
	cfg.save(AUTH_CFG_PATH)


func load_auth_token() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(AUTH_CFG_PATH) == OK:
		auth_token = str(cfg.get_value("auth", "token", ""))


func clear_auth_token() -> void:
	auth_token = ""
	user_email = ""
	is_guest = true
	var cfg := ConfigFile.new()
	cfg.set_value("auth", "token", "")
	cfg.save(AUTH_CFG_PATH)


func apply_auth_payload(payload: Dictionary) -> void:
	var token := str(payload.get("token", ""))
	if not token.is_empty():
		save_auth_token(token)
	var user_data: Variant = payload.get("user", null)
	if user_data is Dictionary:
		apply_profile_payload({"data": user_data})


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				go_to_screen(1)
			KEY_2:
				go_to_screen(2)
			KEY_3:
				go_to_screen(3)
			KEY_4:
				go_to_screen(4)
			KEY_5:
				go_to_screen(5)


func reset_match_assets() -> void:
	assets_state.clear()
	sim_price_series.clear()
	sim_candles.clear()
	for i in range(DEFAULT_ASSETS.size()):
		var copy: Dictionary = DEFAULT_ASSETS[i].duplicate(true)
		copy["cv"] = compute_cv(copy["anchors"])
		copy["status"] = "READY" if float(copy["cv"]) >= min_volatility_cv else "FLAT"
		assets_state.append(copy)
		var series: Array[float] = _generate_price_series(copy["anchors"], float(copy["base_price"]), warmup_steps + max_turns, i)
		sim_price_series.append(series)
		sim_candles.append(_series_to_candles(series, warmup_steps))
	active_asset_index = 0
	allocation_percent = 50
	selected_template = "BULL RUN"
	current_turn = 1
	server_turn = 0
	p1_cash = STARTING_CASH
	p1_nav = STARTING_CASH
	p1_peak_nav = STARTING_CASH
	p1_roi = 0.0
	p1_max_drawdown = 0.0
	p1_sharpe = 0.0
	p2_cash = STARTING_CASH
	p2_nav = STARTING_CASH
	p2_peak_nav = STARTING_CASH
	p2_roi = 0.0
	p2_max_drawdown = 0.0
	p2_sharpe = 0.0
	last_scorecard = {}
	charts_updated.emit()
	telemetry_updated.emit()


func get_tier_progress() -> float:
	if trophies >= 2000:
		return 1.0
	return clampf(float(trophies % 500) / 500.0, 0.06, 1.0)


func apply_profile_payload(payload: Dictionary) -> void:
	var data: Dictionary = payload.get("data", payload)
	has_live_profile = true
	if data.has("id"):
		user_id = str(data["id"])
	if data.has("name"):
		player_name = str(data["name"])
	if data.has("avatar") and not str(data["avatar"]).is_empty():
		player_avatar = str(data["avatar"])
	if data.has("level"):
		player_level = maxi(1, int(data["level"]))
	if data.has("xp"):
		player_xp_pct = clampi(int(data["xp"]) % 100, 0, 100)
	if data.has("email"):
		user_email = str(data["email"])
	if data.has("is_guest"):
		is_guest = bool(data["is_guest"])
	if data.has("coins"):
		coins = int(data["coins"])
	if data.has("gems"):
		gems = int(data["gems"])
	if data.has("trophies"):
		trophies = int(data["trophies"])
	if data.has("tier") and not str(data["tier"]).is_empty():
		rank_tier = str(data["tier"]).to_upper()
	elif data.has("arena") and not str(data["arena"]).is_empty():
		rank_tier = str(data["arena"]).to_upper()
	elif trophies < 500:
		rank_tier = "BRONZE DESK"
	elif trophies < 1000:
		rank_tier = "SILVER FLOOR"
	elif trophies < 1500:
		rank_tier = "GOLD EXCHANGE"
	elif trophies < 2000:
		rank_tier = "DIAMOND PENTHOUSE"
	else:
		rank_tier = "MASTER SYNDICATE"
	profile_updated.emit()


func apply_config_payload(payload: Dictionary) -> void:
	var data: Dictionary = payload.get("data", payload)
	if data.has("min_volatility"):
		min_volatility_cv = float(data["min_volatility"])
	if data.has("max_turns"):
		max_turns = int(data["max_turns"])
	if data.has("warmup_steps"):
		warmup_steps = int(data["warmup_steps"])
	if data.has("google_auth_enabled"):
		google_auth_enabled = bool(data["google_auth_enabled"])
	if data.has("google_client_id") and data["google_client_id"] != null:
		google_client_id = str(data["google_client_id"])


func apply_match_payload(payload: Dictionary) -> void:
	var data: Dictionary = payload.get("data", payload)
	has_live_match = true
	if data.has("id"):
		match_id = str(data["id"])
	if data.has("arena") and not str(data["arena"]).is_empty():
		arena_name = str(data["arena"]).to_upper()
	if data.has("max_turns"):
		max_turns = int(data["max_turns"])
	if data.has("warmup_steps"):
		warmup_steps = int(data["warmup_steps"])
	if data.has("current_turn"):
		server_turn = int(data["current_turn"])
		current_turn = clampi(server_turn + 1, 1, max_turns)

	var instruments: Variant = data.get("instruments", [])
	if instruments is Array and instruments.size() > 0:
		for i in range(mini(instruments.size(), assets_state.size())):
			var inst: Dictionary = instruments[i]
			assets_state[i]["id"] = str(inst.get("id", ""))
			var sym := str(inst.get("symbol", assets_state[i]["symbol"]))
			assets_state[i]["symbol"] = sym
			assets_state[i]["short_label"] = sym.split("/")[0].left(4).to_upper()
			assets_state[i]["pair"] = sym if sym.contains("/") else sym + "/USD"
			assets_state[i]["asset_type"] = str(inst.get("asset_type", ""))
			if inst.has("base_price"):
				var bp := float(inst["base_price"])
				var prev_bp := float(assets_state[i]["base_price"])
				assets_state[i]["base_price"] = bp
				if sim_price_series.size() <= i or absf(bp - prev_bp) > 0.0001:
					var series: Array[float] = _generate_price_series(assets_state[i]["anchors"], bp, warmup_steps + max_turns, i)
					if sim_price_series.size() <= i:
						sim_price_series.append(series)
					else:
						sim_price_series[i] = series
		for i in range(assets_state.size()):
			var next_i := (i + 1) % assets_state.size()
			assets_state[i]["peeking_name"] = assets_state[next_i]["short_label"]

	var players: Variant = data.get("players", [])
	if players is Array:
		var found_human := false
		for p in players:
			if not (p is Dictionary):
				continue
			var is_ai := bool(p.get("is_ai", false))
			var p_uid := str(p.get("user_id", ""))
			var p_user: Variant = p.get("user", null)
			var is_me := (not is_ai) and (
				(not user_id.is_empty() and p_uid == user_id)
				or (user_id.is_empty() and not found_human)
			)
			if is_me:
				found_human = true
				human_player_id = str(p.get("id", ""))
				p1_cash = float(p.get("current_cash", p1_cash))
				p1_nav = p1_cash
				p1_roi = float(p.get("roi", p1_roi))
				p1_max_drawdown = float(p.get("max_drawdown", p1_max_drawdown))
				p1_sharpe = float(p.get("sharpe", p1_sharpe))
				if p_user is Dictionary:
					player_name = str(p_user.get("name", player_name))
					if p_user.has("trophies"):
						trophies = int(p_user["trophies"])
			else:
				opponent_player_id = str(p.get("id", ""))
				p2_cash = float(p.get("current_cash", p2_cash))
				p2_roi = float(p.get("roi", p2_roi))
				p2_nav = maxf(0.01, STARTING_CASH * (1.0 + p2_roi / 100.0))
				p2_max_drawdown = float(p.get("max_drawdown", p2_max_drawdown))
				p2_sharpe = float(p.get("sharpe", p2_sharpe))
				var opp_charts: Variant = p.get("drawn_charts", null)
				if opp_charts is Dictionary:
					for i in range(assets_state.size()):
						var inst_id := str(assets_state[i]["id"])
						if opp_charts.has(inst_id) and opp_charts[inst_id] is Array and (opp_charts[inst_id] as Array).size() > 0:
							var real_series: Array[float] = []
							for val in opp_charts[inst_id]:
								real_series.append(float(val))
							sim_price_series[i] = real_series
							assets_state[i]["base_price"] = real_series[0]
				if is_ai:
					opponent_name = "AI_BOT"
					opponent_trophies = maxi(0, trophies - 40)
				elif p_user is Dictionary:
					opponent_name = str(p_user.get("name", opponent_name))
					if p_user.has("trophies"):
						opponent_trophies = int(p_user["trophies"])

	for i in range(assets_state.size()):
		if i < sim_price_series.size() and (sim_price_series[i] as Array).size() > 0:
			var s: Array = sim_price_series[i]
			var step_idx := mini(warmup_steps + current_turn - 1, s.size() - 1)
			var prev_idx := maxi(0, step_idx - 1)
			var cur_p := float(s[step_idx])
			var prev_p := float(s[prev_idx])
			var base_p := maxf(float(s[0]), 0.0001)
			assets_state[i]["prev_price"] = prev_p
			assets_state[i]["price"] = cur_p
			assets_state[i]["change_pct"] = ((cur_p - base_p) / base_p) * 100.0
			var qty := float(assets_state[i]["position_qty"])
			var entry := float(assets_state[i]["avg_entry"])
			assets_state[i]["pnl"] = qty * (cur_p - entry) if absf(qty) > 0.00001 else 0.0
			var updated_candles := _series_to_candles(s, step_idx + 1)
			if sim_candles.size() <= i:
				sim_candles.append(updated_candles)
			else:
				sim_candles[i] = updated_candles

	_recompute_nav()

	var sc: Variant = data.get("scorecard", null)
	if sc is Dictionary and not sc.is_empty():
		last_scorecard = sc
	telemetry_updated.emit()
	charts_updated.emit()


func set_state(new_state: MatchState) -> void:
	current_state = new_state
	state_changed.emit(new_state)


func go_to_screen(screen_number: int) -> void:
	if not SCENE_PATHS.has(screen_number):
		return
	match screen_number:
		1:
			set_state(MatchState.IDLE)
		2:
			set_state(MatchState.MATCHMAKING)
		3:
			set_state(MatchState.PREP)
		4:
			set_state(MatchState.IN_ROUND)
		5:
			set_state(MatchState.RESULT)
	var tree := get_tree()
	if tree != null:
		tree.change_scene_to_file(SCENE_PATHS[screen_number])


func select_asset(index: int) -> void:
	active_asset_index = clampi(index, 0, assets_state.size() - 1)
	asset_selected.emit(active_asset_index)


func step_asset(delta: int) -> void:
	var count := assets_state.size()
	active_asset_index = (active_asset_index + delta + count) % count
	asset_selected.emit(active_asset_index)


func set_allocation(percent: int) -> void:
	allocation_percent = clampi(roundi(float(percent) / 10.0) * 10, 0, 100)
	allocation_changed.emit(allocation_percent)


func compute_cv(anchors: Array) -> float:
	if anchors.is_empty():
		return 0.0
	var prices: Array[float] = _generate_price_series(anchors, 100.0, 20, 0)
	var sum := 0.0
	for p in prices:
		sum += p
	var mean := sum / float(prices.size())
	if mean <= 0.0001:
		return 0.0
	var sq := 0.0
	for p in prices:
		var d := p - mean
		sq += d * d
	var stddev := sqrt(sq / float(prices.size()))
	return stddev / absf(mean)


func _generate_price_series(anchors: Array, base_price: float, count: int, seed_offset: int) -> Array[float]:
	var out: Array[float] = []
	for i in range(count):
		var t := float(i) / float(maxi(count - 1, 1))
		var seg := t * float(maxi(anchors.size() - 1, 1))
		var idx := mini(int(floor(seg)), maxi(anchors.size() - 2, 0))
		var frac := seg - float(idx)
		var mu_cos := (1.0 - cos(frac * PI)) * 0.5
		var v := lerpf(float(anchors[idx]), float(anchors[mini(idx + 1, anchors.size() - 1)]), mu_cos)
		var micro := sin(float(i + seed_offset) * 1.9) * 0.015
		out.append(roundf(base_price * (0.82 + (v + micro) * 0.36) * 100.0) / 100.0)
	return out


func _series_to_candles(series: Array, count: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var mn := 999999999.0
	var mx := -999999999.0
	var upto := mini(count, series.size())
	for i in range(upto):
		mn = minf(mn, float(series[i]))
		mx = maxf(mx, float(series[i]))
	var span := maxf(mx - mn, 0.0001)
	for i in range(upto):
		var p_now := float(series[i])
		var p_prev := float(series[maxi(i - 1, 0)])
		var o := clampf((p_prev - mn) / span * 0.78 + 0.11, 0.06, 0.92)
		var c := clampf((p_now - mn) / span * 0.78 + 0.11, 0.06, 0.92)
		var wick := absf(c - o) * 0.45 + 0.04
		var h := clampf(maxf(o, c) + wick, 0.10, 0.96)
		var l := clampf(minf(o, c) - wick, 0.04, 0.90)
		var v := 0.24 + absf(sin(float(i) * 0.95)) * 0.58
		out.append({"o": o, "c": c, "h": h, "l": l, "v": v})
	return out


func build_drawn_charts_payload() -> Dictionary:
	var payload: Dictionary = {}
	var total_pts := warmup_steps + max_turns
	for i in range(assets_state.size()):
		var a := assets_state[i]
		var key := str(a["id"]) if not str(a["id"]).is_empty() else str(a["symbol"])
		payload[key] = _generate_price_series(a["anchors"], float(a["base_price"]), total_pts, i)
	return payload


func all_charts_valid() -> bool:
	for a in assets_state:
		if float(a["cv"]) < min_volatility_cv:
			return false
	return true


func update_active_anchors(anchors: Array) -> void:
	var asset := assets_state[active_asset_index]
	asset["anchors"] = anchors.duplicate()
	var cv := compute_cv(anchors)
	asset["cv"] = cv
	asset["status"] = "READY" if cv >= min_volatility_cv else "FLAT"
	charts_updated.emit()


func apply_preset_template(template_name: String) -> void:
	if not PRESET_TEMPLATES.has(template_name):
		return
	selected_template = template_name
	update_active_anchors(PRESET_TEMPLATES[template_name])


func reset_active_chart() -> void:
	update_active_anchors([0.50, 0.50, 0.50, 0.50, 0.50])
	assets_state[active_asset_index]["status"] = "EMPTY"
	charts_updated.emit()


func execute_local_trade(side: String) -> Dictionary:
	var asset := assets_state[active_asset_index]
	var price := maxf(float(asset["price"]), 0.0001)
	var alloc := float(allocation_percent) / 100.0
	if alloc <= 0.0:
		return {"ok": false, "reason": "Select allocation > 0%"}

	var old_qty := float(asset["position_qty"])
	var old_pct := int(asset.get("position_pct", 0))
	var order_type := side
	var qty := 0.0
	var realized_pnl := 0.0
	var has_realized := false

	if side == "BUY":
		if old_qty < -0.00001:
			order_type = "COVER"
			var close_ratio := 1.0 if (old_pct <= 0 or allocation_percent >= old_pct) else (float(allocation_percent) / float(old_pct))
			qty = absf(old_qty) * close_ratio
			var entry := float(asset["avg_entry"])
			realized_pnl = qty * (entry - price)
			has_realized = true
			p1_cash += qty * entry + realized_pnl
			if close_ratio >= 0.9999 or absf(old_qty + qty) <= 0.00001:
				asset["position_qty"] = 0.0
				asset["position_pct"] = 0
				asset["avg_entry"] = 0.0
				asset["pnl"] = 0.0
			else:
				var new_qty := old_qty + qty
				asset["position_qty"] = new_qty
				asset["position_pct"] = maxi(0, old_pct - allocation_percent)
				asset["pnl"] = new_qty * (price - entry)
		else:
			var notional := maxf(p1_cash, 0.0) * alloc
			if notional < 1.0:
				return {"ok": false, "reason": "Insufficient cash"}
			qty = notional / price
			p1_cash -= notional
			var new_qty := old_qty + qty
			asset["position_qty"] = new_qty
			asset["position_pct"] = mini(100, old_pct + allocation_percent)
			asset["avg_entry"] = price if absf(old_qty) < 0.00001 else (float(asset["avg_entry"]) * absf(old_qty) + price * qty) / maxf(absf(new_qty), 0.0001)
			asset["pnl"] = new_qty * (price - float(asset["avg_entry"]))
	elif side == "SHORT":
		if old_qty > 0.00001:
			order_type = "SELL"
			var close_ratio := 1.0 if (old_pct <= 0 or allocation_percent >= old_pct) else (float(allocation_percent) / float(old_pct))
			qty = old_qty * close_ratio
			var entry := float(asset["avg_entry"])
			realized_pnl = qty * (price - entry)
			has_realized = true
			p1_cash += qty * price
			if close_ratio >= 0.9999 or absf(old_qty - qty) <= 0.00001:
				asset["position_qty"] = 0.0
				asset["position_pct"] = 0
				asset["avg_entry"] = 0.0
				asset["pnl"] = 0.0
			else:
				var new_qty := old_qty - qty
				asset["position_qty"] = new_qty
				asset["position_pct"] = maxi(0, old_pct - allocation_percent)
				asset["pnl"] = new_qty * (price - entry)
		else:
			var notional := maxf(p1_cash, 0.0) * alloc
			if notional < 1.0:
				return {"ok": false, "reason": "Insufficient cash"}
			qty = notional / price
			p1_cash -= notional
			var new_qty := old_qty - qty
			asset["position_qty"] = new_qty
			asset["position_pct"] = mini(100, old_pct + allocation_percent)
			asset["avg_entry"] = price if absf(old_qty) < 0.00001 else (float(asset["avg_entry"]) * absf(old_qty) + price * qty) / maxf(absf(new_qty), 0.0001)
			asset["pnl"] = new_qty * (price - float(asset["avg_entry"]))

	_recompute_nav()
	telemetry_updated.emit()
	return {
		"ok": true,
		"instrument_id": str(asset["id"]),
		"type": order_type,
		"quantity": qty,
		"price": price,
		"realized_pnl": realized_pnl,
		"has_realized": has_realized,
	}


func advance_local_turn() -> bool:
	current_turn += 1
	var step_idx := mini(warmup_steps + current_turn - 1, warmup_steps + max_turns - 1)
	for i in range(assets_state.size()):
		var series: Array = sim_price_series[i]
		var prev_p := float(assets_state[i]["price"])
		var next_p := float(series[step_idx])
		assets_state[i]["prev_price"] = prev_p
		assets_state[i]["price"] = next_p
		var base_p := maxf(float(assets_state[i]["base_price"]), 0.0001)
		assets_state[i]["change_pct"] = ((next_p - base_p) / base_p) * 100.0
		var qty := float(assets_state[i]["position_qty"])
		var entry := float(assets_state[i]["avg_entry"])
		assets_state[i]["pnl"] = qty * (next_p - entry) if absf(qty) > 0.00001 else 0.0
		sim_candles[i] = _series_to_candles(series, step_idx + 1)

	# Simulate opponent AI trading activity
	var ai_drift := sin(float(current_turn) * 0.65) * 280.0 + 95.0
	p2_nav = maxf(2000.0, p2_nav + ai_drift)
	p2_cash = p2_nav
	p2_peak_nav = maxf(p2_peak_nav, p2_nav)
	p2_roi = ((p2_nav - STARTING_CASH) / STARTING_CASH) * 100.0
	var p2_dd := ((p2_peak_nav - p2_nav) / p2_peak_nav) * 100.0
	p2_max_drawdown = maxf(p2_max_drawdown, p2_dd)
	p2_sharpe = p2_roi / maxf(1.0, p2_max_drawdown)

	_recompute_nav()
	var finished := current_turn >= max_turns
	if finished:
		last_scorecard = build_scorecard()
		var p1_won := bool(last_scorecard.get("p1_overall_win", true))
		trophies = maxi(0, trophies + (25 if p1_won else -15))
		if p1_won:
			coins += 150
			gems += 5
		profile_updated.emit()
	telemetry_updated.emit()
	charts_updated.emit()
	return finished


func _recompute_nav() -> void:
	var equity := p1_cash
	for a in assets_state:
		var qty := float(a["position_qty"])
		var price := float(a["price"])
		var entry := float(a["avg_entry"])
		if qty > 0.0:
			equity += qty * price
		elif qty < 0.0:
			equity += absf(qty) * entry + absf(qty) * (entry - price)
	p1_nav = maxf(0.01, equity)
	p1_peak_nav = maxf(p1_peak_nav, p1_nav)
	p1_roi = ((p1_nav - STARTING_CASH) / STARTING_CASH) * 100.0
	var dd := ((p1_peak_nav - p1_nav) / p1_peak_nav) * 100.0
	p1_max_drawdown = maxf(p1_max_drawdown, dd)
	p1_sharpe = p1_roi / maxf(1.0, p1_max_drawdown)


func build_scorecard() -> Dictionary:
	var p1_roi_win := p1_roi >= p2_roi
	var p1_dd_win := p1_max_drawdown <= p2_max_drawdown
	var p1_sharpe_win := p1_sharpe >= p2_sharpe
	var p1_pts := (1 if p1_roi_win else 0) + (1 if p1_dd_win else 0) + (1 if p1_sharpe_win else 0)
	var p2_pts := 3 - p1_pts
	var p1_overall := p1_pts >= 2
	return {
		"p1_roi": p1_roi,
		"p2_roi": p2_roi,
		"p1_dd": p1_max_drawdown,
		"p2_dd": p2_max_drawdown,
		"p1_sharpe": p1_sharpe,
		"p2_sharpe": p2_sharpe,
		"p1_roi_win": p1_roi_win,
		"p1_dd_win": p1_dd_win,
		"p1_sharpe_win": p1_sharpe_win,
		"p1_pts": p1_pts,
		"p2_pts": p2_pts,
		"p1_overall_win": p1_overall,
		"p1_trophy_delta": 25 if p1_overall else -15,
		"p2_trophy_delta": -15 if p1_overall else 25,
		"reward_xp": 350 if p1_overall else 120,
		"reward_coins": 150 if p1_overall else 40,
	}
