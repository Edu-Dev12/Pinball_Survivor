extends Node
class_name PassThroughControllerComponent

signal start_through
signal end_through

@export var flipper_hit_component: FlipperHitComponent
@export var duration: float = 1.0
@export var hit_stop_duration: float = 0.08
@export var active_color: Color = Color.CYAN

var pass_through_enabled: bool = false
var _execution_id: int = 0

func _ready() -> void:
	if flipper_hit_component:
		flipper_hit_component.heavy_impact.connect(start_pass_through)

func start_pass_through() -> void:
	start_through.emit()
	_execution_id += 1
	var current_id: int = _execution_id
	pass_through_enabled = true
	
	if hit_stop_duration > 0.0:
		TimeManager.hit_stop(hit_stop_duration)
	
	await get_tree().create_timer(duration).timeout
	
	if current_id == _execution_id:
		pass_through_enabled = false
		end_through.emit()
