extends CharacterBody2D

@export var projectile_speed : float = 100.0
@onready var sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var hit_box : HitboxComponent = $HitboxComponent

var direction : Vector2 = Vector2.ZERO
var is_moving : bool = false

@export var effects: Array[EffectData]

func _ready() -> void:
	if hit_box:
		hit_box.area_entered.connect(_on_hitbox_body_entered)

func start_trajectory(target_position: Vector2) -> void:
	direction = global_position.direction_to(target_position)
	is_moving = true

func _physics_process(_delta: float) -> void:
	if not is_moving:
		return
	velocity = direction * projectile_speed
	move_and_slide()

func _on_hitbox_body_entered(_node: Node2D) -> void:
	var context: Dictionary = {
		"position": global_position,
	}
	
	GlobalEffectManagers.spawn_effects(effects, context)
	
	projectile_struck()

func projectile_struck() -> void:
	if sprite:
		sprite.set_deferred("visible", false)
	if hit_box and hit_box.get_child_count() > 0:
		hit_box.get_child(0).set_deferred("disabled", true)
	queue_free()
