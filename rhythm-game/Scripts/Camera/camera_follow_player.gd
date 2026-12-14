extends Node
class_name CameraFollowComponent

@export var target_group: StringName = &"Player_Body"
@export var smooth_speed: float = 10.0
@export var use_smoothing: bool = true

@onready var game_camera: Camera2D = $".."

var target: Node2D

func _ready() -> void:
	_find_target()

func _physics_process(delta: float) -> void:
	if not game_camera:
		return
		
	if not is_instance_valid(target):
		_find_target()
		if not is_instance_valid(target):
			return
			
	var target_pos: Vector2 = target.global_position
	
	var half_screen: Vector2 = (game_camera.get_viewport_rect().size * 0.5) / game_camera.zoom
	target_pos.x = clampf(target_pos.x, game_camera.limit_left + half_screen.x, game_camera.limit_right - half_screen.x)
	target_pos.y = clampf(target_pos.y, game_camera.limit_top + half_screen.y, game_camera.limit_bottom - half_screen.y)
	
	if use_smoothing:
		game_camera.global_position = game_camera.global_position.lerp(target_pos, smooth_speed * delta)
	else:
		game_camera.global_position = target_pos

func _find_target() -> void:
	target = get_tree().get_first_node_in_group(target_group) as Node2D
