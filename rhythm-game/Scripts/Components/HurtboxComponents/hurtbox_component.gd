extends Area2D
class_name HurtboxComponent

signal was_hurt(hitbox: HitboxComponent)

@export var health_component : HealthComponent
@export var is_active : bool = true

@export_group("Audio")
@export var hit_sound: AudioStream
@export var volume_hit_sound: float
@export var low_pitch: float = 0.95
@export var high_pitch: float = 1.05

func hurt(damage: int, hitbox: HitboxComponent) -> void:
	if is_active:
		if health_component:
			if hit_sound:
				AudioManager.play_sound_effect(hit_sound,"SFX" ,volume_hit_sound, low_pitch, high_pitch)
			health_component.receive_damage(damage)
		was_hurt.emit(hitbox)

func set_active_state(state: bool) -> void:
	self.is_active = state
