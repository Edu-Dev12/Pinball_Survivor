extends Node
class_name PassThroughControllerComponent

@export var flipper_hit_component: FlipperHitComponent
@export var duration: float = 1.0
@export var active_color: Color = Color.CYAN

@onready var pinball_image: AnimatedSprite2D = $"../../VisualContainer/PinballImage"

var pass_through_enabled: bool = false
var _execution_id: int = 0

func _ready():
	if flipper_hit_component:
		flipper_hit_component.heavy_impact.connect(start_pass_through)

func start_pass_through():
	_execution_id += 1
	var current_id = _execution_id
	pass_through_enabled = true
	
	if pinball_image:
		pinball_image.modulate = active_color
	
	await get_tree().create_timer(duration).timeout
	
	if current_id == _execution_id:
		pass_through_enabled = false
		if pinball_image:
			pinball_image.modulate = Color.WHITE
