extends Node

signal connected()
signal disconnected()
signal event_received(event_name: String, data: Dictionary)

var ws_url: String = "ws://127.0.0.1:8080/app/stonks-duel-key"
var _peer: WebSocketPeer = WebSocketPeer.new()
var _is_connected: bool = false


func connect_to_reverb() -> void:
	_peer.connect_to_url(ws_url)


func subscribe_channel(channel_name: String) -> void:
	if _peer.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	var payload := {
		"event": "pusher:subscribe",
		"data": {"channel": channel_name},
	}
	_peer.send_text(JSON.stringify(payload))


func _process(_delta: float) -> void:
	if _peer.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		if _is_connected:
			_is_connected = false
			disconnected.emit()
		return
	_peer.poll()
	var state := _peer.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		if not _is_connected:
			_is_connected = true
			connected.emit()
		while _peer.get_available_packet_count() > 0:
			var raw := _peer.get_packet().get_string_from_utf8()
			var parsed: Variant = JSON.parse_string(raw)
			if parsed is Dictionary and parsed.has("event"):
				var data: Dictionary = parsed["data"] if parsed.get("data") is Dictionary else {}
				event_received.emit(str(parsed["event"]), data)
