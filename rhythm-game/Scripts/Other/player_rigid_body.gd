extends RigidBody2D

@export var player: PlayerBody
@export var effects: Array[EffectData]
@export var min_effect_scale: float = 0.4
@export var max_effect_scale: float = 1.8
@export var effect_color: Color = Color.WHITE

var _wall_layer_index: int = -1

func _ready() -> void:
	_wall_layer_index = _get_physics_layer_by_name(Global.WALL_LAYER)

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if _wall_layer_index != -1:
		for i in range(state.get_contact_count()):
			var collider := state.get_contact_collider_object(i) as CollisionObject2D
			if collider and collider.get_collision_layer_value(_wall_layer_index):
				var hit_position: Vector2 = state.get_contact_collider_position(i)
				var hit_normal: Vector2 = state.get_contact_local_normal(i)
				_on_wall_hit(hit_position, hit_normal, state.linear_velocity.length())

	if player:
		if state.linear_velocity.length() > player.max_speed:
			state.linear_velocity = state.linear_velocity.limit_length(player.max_speed)

func _on_wall_hit(hit_position: Vector2, hit_normal: Vector2, current_speed: float) -> void:
	var max_spd: float = player.max_speed if player else 1200.0
	
	AudioManager.play_sound_effect(Global.SFX_WALL_COLLISION, "SFX", -10)
	
	var camera = get_tree().get_first_node_in_group(Global.CAMERA_GROUP)
	if camera and camera.has_node("CameraShakeComponent"):
		var shake_force: float = remap(current_speed, 0.0, max_spd, 0.4, 1.0)
		camera.cameraShakeComponent.trigger_shake_custom(shake_force, 7)
			
	var mapped_scale: float = clampf(
		remap(current_speed, 0.0, max_spd, min_effect_scale, max_effect_scale),
		min_effect_scale,
		max_effect_scale
	)
	
	var context: Dictionary = {
		"position": hit_position,
		"direction": hit_normal,
		"scale": Vector2(mapped_scale, mapped_scale),
		"color": effect_color
	}
	
	GlobalEffectManagers.spawn_effects(effects, context)

func _get_physics_layer_by_name(layer_name: String) -> int:
	for i in range(1, 33):
		var setting_name: String = "layer_names/2d_physics/layer_%d" % i
		if ProjectSettings.get_setting(setting_name, "") == layer_name:
			return i
	return -1
