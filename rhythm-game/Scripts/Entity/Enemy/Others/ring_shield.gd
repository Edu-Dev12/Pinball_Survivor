extends Node2D
class_name RingShield

@export var staticBody2D: StaticBody2D
@export var max_life: int
@export var duration: float = 5.0

var current_life: int

func _ready() -> void:
	current_life = max_life
	
	get_tree().create_timer(duration).timeout.connect(kill_ring)
	
func _ring_hitted(_body: Node2D) -> void:
	current_life -= 1
	
	if current_life <= 0:
		kill_ring()
		
func kill_ring() -> void:
	if not is_queued_for_deletion():
		queue_free()
