@icon("res://Assets/Icon/node/components/icon-comp-person.svg")
extends Node
class_name TankRobotAnimation

var is_chasing: bool = true

@export var animatedSprite2D: AnimatedSprite2D
@export var characterBody2D: CharacterBody2D

@onready var enemy_chase_state: EnemyChaseState = $"../../FSM/EnemyChaseState"


func _ready() -> void:
	enemy_chase_state.is_chasing.connect(set_chasing)
	
func _physics_process(_delta: float) -> void:
		if animatedSprite2D:
			animatedSprite2D.flip_h = !characterBody2D.velocity.x >= 0

func set_chasing(active: bool):
	is_chasing = active
	
