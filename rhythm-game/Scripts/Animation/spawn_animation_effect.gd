extends Node2D
class_name SpawnAnimationEffect

@export var characterBody: CharacterBody2D
@export var animationSprite2D: AnimatedSprite2D
@export var effects: Array[EffectData]
@export var duration: float = 0.3

func _ready() -> void:
	var context: Dictionary = {
		"position": characterBody.global_position,
	}
	
	GlobalEffectManagers.spawn_effects(effects, context)
	
	var target_scale: Vector2 = animationSprite2D.scale
	animationSprite2D.scale = Vector2.ZERO
	
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(animationSprite2D, "scale", target_scale, duration)
