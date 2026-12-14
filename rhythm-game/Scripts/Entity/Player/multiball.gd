extends Node2D
class_name Multiball

@export var rigidBody2D: RigidBody2D
@export var launch_force: float = 500.0
@export var lifetime: float = 5.0
@export var fade_duration: float = 0.5

@onready var visual_container: Node2D = $VisualContainer
@onready var trail_effect: Line2D = $Trail_Effect

func _ready() -> void:
	if rigidBody2D:
		var random_angle: float = randf() * TAU
		var random_direction: Vector2 = Vector2.from_angle(random_angle)
		rigidBody2D.apply_central_impulse(random_direction * launch_force)
	
	var wait_time: float = maxf(lifetime - fade_duration, 0.0)
	await get_tree().create_timer(wait_time).timeout
	
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	if visual_container:
		tween.tween_property(visual_container, "modulate:a", 0.0, fade_duration)
	if trail_effect:
		tween.tween_property(trail_effect, "modulate:a", 0.0, fade_duration)
	await tween.finished
	
	queue_free()
