extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var effect_direction: Vector2 = Vector2.ZERO
var effect_scale: Vector2 = Vector2.ONE
var effect_color: Color = Color.WHITE

func _ready() -> void:
	modulate = effect_color
	
	if effect_scale != Vector2.ZERO:
		scale = effect_scale
		
	if effect_direction != Vector2.ZERO:
		rotation = effect_direction.angle()
		
	if not animated_sprite_2d or not animated_sprite_2d.sprite_frames:
		queue_free()
		return
		
	var animations: PackedStringArray = animated_sprite_2d.sprite_frames.get_animation_names()
	if animations.is_empty():
		queue_free()
		return
		
	var random_anim: StringName = animations[randi() % animations.size()]
	animated_sprite_2d.play(random_anim)
	
	await animated_sprite_2d.animation_finished
	queue_free()
