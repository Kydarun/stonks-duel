extends Node

signal queue_entered()
signal queue_cancelled()
signal match_found(match_data: Dictionary)

var is_queued: bool = false


func join_queue() -> void:
	is_queued = true
	queue_entered.emit()


func cancel_queue() -> void:
	is_queued = false
	queue_cancelled.emit()


func notify_match_found(match_data: Dictionary) -> void:
	is_queued = false
	match_found.emit(match_data)
