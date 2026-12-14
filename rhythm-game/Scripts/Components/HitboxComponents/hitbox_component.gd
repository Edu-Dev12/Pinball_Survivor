extends Area2D
class_name HitboxComponent

signal hit

@export var damage : int
@export var apply_ball_bounce: bool = false
@export var is_temporary: bool = false
@export var lifetime: float = 1.0

@export_group("Audio")
@export var hit_sound: AudioStream
@export var volume_hit_sound: float
@export var low_pitch: float = 0.95
@export var high_pitch: float = 1.05

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	if is_temporary:
		await get_tree().create_timer(lifetime).timeout
		self.call_deferred("queue_free")

func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		if hit_sound:
			AudioManager.play_sound_effect(hit_sound,"SFX" ,volume_hit_sound, low_pitch, high_pitch)
		area.hurt(damage, self)
		hit.emit()
