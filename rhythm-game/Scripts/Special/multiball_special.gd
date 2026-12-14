extends Special
class_name MultiBallSpecial

@export var multiball_scene: PackedScene
@export var amount: int = 3
@export var min_radius: float = 50.0
@export var max_radius: float = 120.0

var player: PlayerBody
var rigidBody2D: RigidBody2D

func use_special(playerBody: PlayerBody, rigidBody: RigidBody2D) -> void:
	AudioManager.play_sound_effect(Global.SFX_SPECIAL_PRESSED)
	player = playerBody
	rigidBody2D = rigidBody
	
	global_position = rigidBody2D.global_position
	
	spawn_multi_ball()

func spawn_multi_ball() -> void:
	
	if not multiball_scene:
		return
	
	for i in range(amount):
		var multiball = multiball_scene.instantiate()
		var random_angle: float = randf() * TAU
		var random_distance: float = sqrt(randf_range(min_radius * min_radius, max_radius * max_radius))
		var spawn_offset: Vector2 = Vector2.from_angle(random_angle) * random_distance
		
		multiball.global_position = global_position + spawn_offset
		get_tree().current_scene.add_child(multiball)
