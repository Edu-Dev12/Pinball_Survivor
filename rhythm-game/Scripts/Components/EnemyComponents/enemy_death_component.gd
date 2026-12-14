extends Node
class_name EnemyDeathComponent

const DEAD_BODY_EFFECT = preload("uid://u116yfkbse07")

@export var enemy: Node2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var health_component: HealthComponent
@export var score_value : int = 100

@export var effects: Array[EffectData]

@export_group("Audio")
@export var death_sound: AudioStream
@export var volume_death_sound: float
@export var low_pitch: float = 0.95
@export var high_pitch: float = 1.05


var final_score: int = 0

func _ready() -> void:
	health_component.died.connect(death)

func death() -> void:
	if death_sound:
		AudioManager.play_sound_effect(death_sound,"SFX" ,volume_death_sound, low_pitch, high_pitch)

	animated_sprite_2d.set_deferred("visible", false)
	calculate_final_score()
	Ui.add_score(final_score)
	create_effects()
	enemy.queue_free()

func create_effects():
	var context: Dictionary = {
		"position": enemy.global_position,
		"score": final_score,
		"direction": get_effect_direction(),
		"sprite": animated_sprite_2d.sprite_frames.get_frame_texture(animated_sprite_2d.animation, animated_sprite_2d.frame),
		"scale": animated_sprite_2d.scale,
	}
	
	GlobalEffectManagers.spawn_effects(effects, context)

func calculate_final_score():
	final_score = score_value
	var player_streak = get_tree().get_first_node_in_group(Global.PLAYER_STREAK_GROUP) as PlayerStreakComponent
	
	if player_streak:
		var bonus = 1.0 + (player_streak.player_streak_kill * player_streak.streak_multiplayer)
		final_score = int(score_value * bonus)
		player_streak.add_kill()
		PlayerLevelManager.add_score_to_level(final_score)
		
func get_effect_direction() -> Vector2:
	var player = get_tree().get_first_node_in_group(Global.PLAYER_BODY_GROUP)
	
	return (enemy.global_position - player.global_position).normalized()
