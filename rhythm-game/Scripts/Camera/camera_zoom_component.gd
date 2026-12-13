extends Node
class_name CameraZoomComponent

@export var default_zoom: Vector2 = Vector2.ONE
@export var zoom_in_duration: float = 0.2
@export var release_duration: float = 0.4

@onready var game_camera: Camera2D = $".."

var _zoom_tween: Tween

func _ready() -> void:
	if game_camera:
		default_zoom = game_camera.zoom

func add_zoom(min_value: float, max_value: float, new_min_value: float, new_max_value: float, value: float, instant: bool = false) -> void:
	if not game_camera:
		return
		
	var mapped_zoom: float = remap(value, min_value, max_value, new_min_value, new_max_value)
	var min_bound: float = minf(new_min_value, new_max_value)
	var max_bound: float = maxf(new_min_value, new_max_value)
	mapped_zoom = clampf(mapped_zoom, min_bound, max_bound)
	
	var target_zoom := Vector2(mapped_zoom, mapped_zoom)
	
	if instant:
		if _zoom_tween and _zoom_tween.is_valid():
			_zoom_tween.kill()
		game_camera.zoom = target_zoom
	else:
		_tween_zoom_to(target_zoom, zoom_in_duration)

func release_zoom() -> void:
	if not game_camera:
		return
		
	_tween_zoom_to(default_zoom, release_duration)

func _tween_zoom_to(target_zoom: Vector2, duration: float) -> void:
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
		
	_zoom_tween = create_tween()
	_zoom_tween.set_ignore_time_scale(true)
	_zoom_tween.set_trans(Tween.TRANS_SINE)
	_zoom_tween.set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_property(game_camera, "zoom", target_zoom, duration)
