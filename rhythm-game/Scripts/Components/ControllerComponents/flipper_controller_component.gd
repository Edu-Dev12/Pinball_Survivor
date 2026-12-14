extends Node
class_name FlipperControllerComponent

@export_custom(ETP.NONE, ETP.PROPERTY) var hit_cooldown: float = 0.5 

@export_group("Components")
@export var inputControllerComponent: InputControllerComponent
@export var flipperHitComponent: FlipperHitComponent
@export var flipper: Flipper
@export var flipperAnimation: AnimatedSprite2D

@export_group("Camera Zoom")
@export var min_charge_zoom: float = 1.0
@export var max_charge_zoom: float = 1.25
@export var zoom_curve: Curve

@export_group("Audio Scaling")
@export var weak_min_volume_db: float = -6.0
@export var weak_max_volume_db: float = 2.0
@export var weak_min_pitch: float = 0.85
@export var weak_max_pitch: float = 1.25

var flipper_charging: bool = false
var can_use_flipper: bool = true

func update(input_direction: Vector2) -> void:
	if not inputControllerComponent:
		return
	
	if input_direction != Vector2.ZERO and can_use_flipper:
		flipper_charging = true
		flipperHitComponent.flipper_charge(input_direction)
		
		var current_charge_percent: float = _get_charge_percent()
		
		if flipperAnimation and flipperAnimation.sprite_frames:
			if current_charge_percent >= 1.0:
				if flipperAnimation.animation != &"pass_through" and flipperAnimation.sprite_frames.has_animation(&"pass_through"):
					flipperAnimation.play(&"pass_through")
			elif flipperAnimation.animation != &"default" and flipperAnimation.sprite_frames.has_animation(&"default"):
				flipperAnimation.play(&"default")
		
		if zoom_curve:
			var curve_progress: float = zoom_curve.sample(current_charge_percent)
			var camera = get_tree().get_first_node_in_group(Global.CAMERA_GROUP)
			if camera and camera.has_node("CameraZoomComponent"):
				camera.cameraZoomComponent.add_zoom(
					0.0,
					1.0,
					min_charge_zoom,
					max_charge_zoom,
					curve_progress,
					true
				)
		
		if flipperHitComponent.slow_motion_curve:
			var target_scale: float = flipperHitComponent.slow_motion_curve.sample(current_charge_percent)
			Engine.time_scale = target_scale
			#AudioServer.playback_speed_scale = target_scale
		
		if flipper:
			flipper.rotation = inputControllerComponent.get_attack_direction().angle() + deg_to_rad(90.0)
			flipper.animate_charge(flipperHitComponent.hit_force, flipperHitComponent.hit_min_charge, flipperHitComponent.hit_max_charge)
			
	elif flipper_charging and can_use_flipper:
		flipper_charging = false
		can_use_flipper = false
		
		var final_charge_percent: float = _get_charge_percent()
		
		Engine.time_scale = 1.0
		#AudioServer.playback_speed_scale = 1.0
		
		if flipperAnimation and flipperAnimation.sprite_frames and flipperAnimation.sprite_frames.has_animation(&"default"):
			flipperAnimation.play(&"default")
		
		var camera = get_tree().get_first_node_in_group(Global.CAMERA_GROUP)
		if camera and camera.has_node("CameraZoomComponent"):
			camera.cameraZoomComponent.release_zoom()
			
		var attack_direction = inputControllerComponent.get_attack_direction()
		
		if flipper:
			await flipper.animate_release()
		
		if final_charge_percent >= 1.0:
			AudioManager.play_sound_effect(Global.SFX_FLIPPER_HEAVY_IMPACT, "SFX", -10, 0.7, 1.20)
		else:
			var dynamic_volume: float = lerpf(weak_min_volume_db, weak_max_volume_db, final_charge_percent)
			var dynamic_pitch: float = lerpf(weak_min_pitch, weak_max_pitch, final_charge_percent)
			AudioManager.play_sound_effect(
				Global.SFX_FLIPPER_WEAK_IMPACT, 
				"SFX", 
				dynamic_volume, 
				dynamic_pitch, 
				dynamic_pitch
			)
			
		flipperHitComponent.flipper_hit(attack_direction)
		start_cooldown()

func _get_charge_percent() -> float:
	return clampf(
		remap(
			flipperHitComponent.hit_force, 
			flipperHitComponent.hit_min_charge, 
			flipperHitComponent.hit_max_charge, 
			0.0, 1.0
		),
		0.0, 1.0
	)

func start_cooldown() -> void:
	can_use_flipper = false
	await get_tree().create_timer(hit_cooldown).timeout
	can_use_flipper = true
