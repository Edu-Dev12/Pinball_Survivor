extends Node2D
class_name RingShieldBarrier

@export var staticBody2D: StaticBody2D
@export var max_life: int

var current_life: int

func _ready() -> void:
	
	current_life = max_life
	
func _ring_hitted(_body: Node2D) -> void:
	current_life -= 1
	if current_life <= 0:
		kill_ring()

func kill_ring() -> void:
	if not is_queued_for_deletion():
		queue_free()
