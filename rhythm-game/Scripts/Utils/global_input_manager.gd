extends Node

signal use_special
signal use_pause

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Special"):
		use_special.emit()
		
	if event.is_action_pressed("Pause"):
		use_pause.emit()
