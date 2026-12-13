extends Node2D
class_name BarrierComponent

@export var pivot: Node2D
@export var body: Node2D
@export var orbit_speed: float = 3.0

func _physics_process(delta: float) -> void:
	if pivot:
		self.rotation += orbit_speed * delta
