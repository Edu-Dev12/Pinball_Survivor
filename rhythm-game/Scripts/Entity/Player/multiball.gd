extends Node2D
class_name Multiball

@export var rigidBody2D: RigidBody2D
@export var launch_force: float = 500.0
@export var lifetime: float = 5.0

func _ready() -> void:
	if rigidBody2D:
		var random_angle: float = randf() * TAU
		var random_direction: Vector2 = Vector2.from_angle(random_angle)
		rigidBody2D.apply_central_impulse(random_direction * launch_force)
	
	await get_tree().create_timer(lifetime).timeout
	queue_free()
