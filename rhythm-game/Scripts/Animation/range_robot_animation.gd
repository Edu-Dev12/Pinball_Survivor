@icon("res://Assets/Icon/node/components/icon-comp-person.svg")
extends Node
class_name RangedRobotAnimation

var is_chasing: bool = true
var is_shooting: bool = false

@export var animatedSprite2D: AnimatedSprite2D
@export var characterBody2D: CharacterBody2D

@onready var enemy_chase_state: EnemyChaseState = $"../../FSM/EnemyChaseState"
@onready var enemy_shoot_state: EnemyShootState = $"../../FSM/EnemyShootState"


func _ready() -> void:
	enemy_chase_state.is_chasing.connect(set_chasing)
	enemy_shoot_state.is_shooting.connect(set_shooting)
	
func _physics_process(_delta: float) -> void:
		if animatedSprite2D and is_chasing:
			animatedSprite2D.flip_h = characterBody2D.velocity.x >= 0

func set_chasing(active: bool):
	is_chasing = active
	
func set_shooting(active: bool):
	is_shooting = active
	
