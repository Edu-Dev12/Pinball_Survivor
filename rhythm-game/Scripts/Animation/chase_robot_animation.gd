@icon("res://Assets/Icon/node/components/icon-comp-person.svg")
extends Node
class_name ChaseRobotAnimation

@export var animatedSprite2D: AnimatedSprite2D
@export var characterBody2D: CharacterBody2D
	
func _physics_process(_delta: float) -> void:
		if animatedSprite2D:
			animatedSprite2D.flip_h = !characterBody2D.velocity.x >= 0
