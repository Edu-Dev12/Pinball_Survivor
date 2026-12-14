extends Node2D
class_name RingShield

@export var staticBody2D: StaticBody2D
@export var max_life: int = 3
@export var duration: float = 5.0

@onready var front: AnimatedSprite2D = $Front
@onready var back: AnimatedSprite2D = $Back

var current_life: int

func _ready() -> void:
	current_life = max_life
	get_tree().create_timer(duration).timeout.connect(kill_ring)
	
func _ring_hitted(_body: Node2D) -> void:
	current_life -= 1
	
	if current_life <= 0:
		kill_ring()
		return
		
	_update_damage_visuals()

func _update_damage_visuals() -> void:
	var damage_taken: int = max_life - current_life
	var max_damage_steps: int = max_life - 1
	
	if max_damage_steps <= 0:
		return
		
	var damage_ratio: float = clampf(float(damage_taken - 1) / float(max_damage_steps), 0.0, 1.0)
	_apply_damage_frame(front, damage_ratio)
	_apply_damage_frame(back, damage_ratio)

func _apply_damage_frame(sprite: AnimatedSprite2D, damage_ratio: float) -> void:
	if not sprite or not sprite.sprite_frames or not sprite.sprite_frames.has_animation(&"damage"):
		return
		
	sprite.stop()
	sprite.animation = &"damage"
	
	var total_frames: int = sprite.sprite_frames.get_frame_count(&"damage")
	if total_frames > 0:
		sprite.frame = roundi(damage_ratio * float(total_frames - 1))

func kill_ring() -> void:
	if not is_queued_for_deletion():
		queue_free()
