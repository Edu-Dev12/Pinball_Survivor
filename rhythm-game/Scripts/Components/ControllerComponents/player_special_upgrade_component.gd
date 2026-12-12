extends Node
class_name PlayerSpecialComponent

@export var player: PlayerBody
@export var rigidBody2D: RigidBody2D

@export var special: SpecialData
@export var special_scene: Special
@export var cooldown_time: float = 3.0

var can_use_special: bool = true

func _ready() -> void:
	PlayerInfoManager.selected_ball_changed.connect(set_special)
	GlobalInputManager.use_special.connect(use_special)

func set_special(ball_data: BallData) -> void:
	special = ball_data.ball_special
	
	if special_scene:
		special_scene.queue_free()
		
	special_scene = special.special_scene.instantiate()
	add_child(special_scene)

func use_special() -> void:
	if special_scene and can_use_special:
		can_use_special = false
		special_scene.use_special(player, rigidBody2D)
		await get_tree().create_timer(cooldown_time).timeout
		can_use_special = true
