extends Node

signal request_completed(endpoint: String, status_code: int, payload: Dictionary)
signal request_failed(endpoint: String, status_code: int, error_message: String)
signal runtime_config_loaded()

var base_url: String = "http://127.0.0.1:8000/api"
var timeout_sec: float = 3.0
var config_ready: bool = false


func _ready() -> void:
	var env_api := OS.get_environment("API_URL")
	if not env_api.is_empty():
		base_url = env_api.trim_suffix("/")
	var env_ws := OS.get_environment("REVERB_WS_URL")
	if not env_ws.is_empty():
		ReverbClient.ws_url = env_ws

	if OS.has_feature("web"):
		_fetch_web_runtime_config()
	else:
		config_ready = true
		runtime_config_loaded.emit()


func _fetch_web_runtime_config() -> void:
	var http := HTTPRequest.new()
	http.timeout = 2.0
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _resp_headers: PackedStringArray, resp_body: PackedByteArray) -> void:
		if result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300:
			var text := resp_body.get_string_from_utf8().strip_edges()
			if not text.is_empty():
				var parsed: Variant = JSON.parse_string(text)
				if parsed is Dictionary:
					var api_val := str(parsed.get("api_url", "")).strip_edges()
					if not api_val.is_empty():
						base_url = api_val.trim_suffix("/")
					var ws_val := str(parsed.get("reverb_ws_url", "")).strip_edges()
					if not ws_val.is_empty():
						ReverbClient.ws_url = ws_val
		config_ready = true
		runtime_config_loaded.emit()
		http.queue_free()
	)
	var origin := str(JavaScriptBridge.eval("window.location.origin")).trim_suffix("/")
	var config_url := origin + "/config.json?t=" + str(Time.get_unix_time_from_system())
	var err := http.request(config_url)
	if err != OK:
		config_ready = true
		runtime_config_loaded.emit()
		http.queue_free()


func _headers() -> PackedStringArray:
	var headers := PackedStringArray([
		"Accept: application/json",
		"Content-Type: application/json",
	])
	if not GameStateManager.auth_token.is_empty():
		headers.append("Authorization: Bearer " + GameStateManager.auth_token)
	return headers


func request_json(
	endpoint: String,
	method: HTTPClient.Method = HTTPClient.METHOD_GET,
	body: Dictionary = {},
	on_done: Callable = Callable()
) -> void:
	var http := HTTPRequest.new()
	http.timeout = timeout_sec
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _resp_headers: PackedStringArray, resp_body: PackedByteArray) -> void:
		var text := resp_body.get_string_from_utf8().strip_edges()
		var parsed: Variant = null
		if not text.is_empty():
			parsed = JSON.parse_string(text)
		var dict_payload: Dictionary = {}
		if parsed is Dictionary:
			dict_payload = parsed
		elif parsed is Array:
			dict_payload = {"data": parsed}

		var ok := (result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300)
		if ok:
			GameStateManager.backend_online = true
			request_completed.emit(endpoint, response_code, dict_payload)
		else:
			if result != HTTPRequest.RESULT_SUCCESS or response_code == 0:
				GameStateManager.backend_online = false
			var err_msg := _extract_error_message(dict_payload, response_code, result)
			request_failed.emit(endpoint, response_code, err_msg)

		if on_done.is_valid():
			on_done.call(ok, response_code, dict_payload)
		http.queue_free()
	)
	var body_text := "" if body.is_empty() else JSON.stringify(body)
	var err := http.request(base_url + endpoint, _headers(), method, body_text)
	if err != OK:
		GameStateManager.backend_online = false
		request_failed.emit(endpoint, 0, "Request init failed")
		if on_done.is_valid():
			on_done.call(false, 0, {})
		http.queue_free()


func _extract_error_message(payload: Dictionary, code: int, result: int) -> String:
	if payload.has("message"):
		return str(payload["message"])
	if payload.has("error"):
		return str(payload["error"])
	if result != HTTPRequest.RESULT_SUCCESS:
		return "Offline"
	return "HTTP %d" % code


func auth_guest(on_done: Callable = Callable()) -> void:
	request_json("/auth/guest", HTTPClient.METHOD_POST, {}, on_done)


func auth_register(player_name: String, email: String, password: String, on_done: Callable = Callable()) -> void:
	request_json("/auth/register", HTTPClient.METHOD_POST, {
		"name": player_name,
		"email": email,
		"password": password,
	}, on_done)


func auth_login(email: String, password: String, on_done: Callable = Callable()) -> void:
	request_json("/auth/login", HTTPClient.METHOD_POST, {
		"email": email,
		"password": password,
	}, on_done)


func auth_google(id_token: String, on_done: Callable = Callable()) -> void:
	request_json("/auth/google", HTTPClient.METHOD_POST, {
		"id_token": id_token,
	}, on_done)


func auth_logout(on_done: Callable = Callable()) -> void:
	request_json("/auth/logout", HTTPClient.METHOD_POST, {}, on_done)


func fetch_profile(on_done: Callable = Callable()) -> void:
	request_json("/me", HTTPClient.METHOD_GET, {}, on_done)


func update_profile(fields: Dictionary, on_done: Callable = Callable()) -> void:
	request_json("/me", HTTPClient.METHOD_PATCH, fields, on_done)


func fetch_config(on_done: Callable = Callable()) -> void:
	request_json("/config", HTTPClient.METHOD_GET, {}, on_done)


func fetch_match_history(on_done: Callable = Callable()) -> void:
	request_json("/user/matches", HTTPClient.METHOD_GET, {}, on_done)


func fetch_leaderboard(on_done: Callable = Callable()) -> void:
	request_json("/leaderboard", HTTPClient.METHOD_GET, {}, on_done)


func join_matchmaking(on_done: Callable = Callable()) -> void:
	request_json("/matchmaking/join", HTTPClient.METHOD_POST, {}, on_done)


func cancel_matchmaking(on_done: Callable = Callable()) -> void:
	request_json("/matchmaking/cancel", HTTPClient.METHOD_POST, {}, on_done)


func check_matchmaking_status(on_done: Callable = Callable()) -> void:
	request_json("/matchmaking/status", HTTPClient.METHOD_GET, {}, on_done)


func start_practice_match(on_done: Callable = Callable()) -> void:
	request_json("/matches/practice", HTTPClient.METHOD_POST, {}, on_done)


func fetch_match(match_id: String, on_done: Callable = Callable()) -> void:
	request_json("/matches/%s" % match_id, HTTPClient.METHOD_GET, {}, on_done)


func mark_ready(match_id: String, on_done: Callable = Callable()) -> void:
	request_json("/matches/%s/ready" % match_id, HTTPClient.METHOD_POST, {}, on_done)


func submit_charts(match_id: String, drawn_charts: Dictionary, on_done: Callable = Callable()) -> void:
	request_json("/matches/%s/submit-charts" % match_id, HTTPClient.METHOD_POST, {"drawn_charts": drawn_charts}, on_done)


func execute_trade(match_id: String, instrument_id: String, side: String, quantity: float, price: float, on_done: Callable = Callable()) -> void:
	request_json("/matches/%s/trade" % match_id, HTTPClient.METHOD_POST, {
		"instrument_id": instrument_id,
		"type": side,
		"quantity": quantity,
		"price": price,
	}, on_done)


func lock_turn(match_id: String, on_done: Callable = Callable()) -> void:
	request_json("/matches/%s/lock-turn" % match_id, HTTPClient.METHOD_POST, {}, on_done)
