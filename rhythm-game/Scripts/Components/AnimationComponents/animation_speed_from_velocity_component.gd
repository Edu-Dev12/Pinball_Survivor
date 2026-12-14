extends Node
class_name AnimationSpeedFromVelocityComponent

@export_custom(ETP.NONE, ETP.PROPERTY) var base_speed: float = 150.0
@export_custom(ETP.NONE, ETP.PROPERTY) var min_anim_speed: float = 0.2
@export var min_rotation_speed: float = 10.0

@export_group("Components")
@export var rigid_body: RigidBody2D
@export var playerAnimation: AnimatedSprite2D
@export var PassThroughAnimation: AnimatedSprite2D
@export var player: PlayerBody
@export var passThroughControllerComponent: PassThroughControllerComponent
@export var trail: Line2D


@export_group("Trail")
@export var pass_through_gradient: Gradient

var _is_pass_through_active: bool = false
var _default_gradient: Gradient

func _ready() -> void:
	if trail:
		_default_gradient = trail.gradient
		
	if PassThroughAnimation:
		PassThroughAnimation.visible = false
		
	if passThroughControllerComponent:
		passThroughControllerComponent.start_through.connect(start_pass_through)
		passThroughControllerComponent.end_through.connect(end_pass_through)

func _physics_process(_delta: float) -> void:
	change_speed_animation()
	update_rotation()
		
func change_speed_animation() -> void:
	if rigid_body and playerAnimation:
		var current_speed: float = rigid_body.linear_velocity.length()
		playerAnimation.speed_scale = maxf(min_anim_speed, current_speed / base_speed)

func update_rotation() -> void:
	if not _is_pass_through_active or not rigid_body:
		return
		
	if rigid_body.linear_velocity.length() > min_rotation_speed:
		var target_angle: float = rigid_body.linear_velocity.angle()
		if playerAnimation:
			playerAnimation.rotation = target_angle
		if PassThroughAnimation:
			PassThroughAnimation.rotation = target_angle

func start_pass_through() -> void:
	_is_pass_through_active = true
	
	if trail and pass_through_gradient:
		trail.gradient = pass_through_gradient
		
	if PassThroughAnimation:
		PassThroughAnimation.visible = true
		PassThroughAnimation.play(&"default")
		
	if playerAnimation:
		playerAnimation.play(&"pass_through")
	
func end_pass_through() -> void:
	_is_pass_through_active = false
	
	if trail:
		trail.gradient = _default_gradient
		
	if PassThroughAnimation:
		PassThroughAnimation.visible = false
		PassThroughAnimation.stop()
		PassThroughAnimation.rotation = 0.0
		
	if playerAnimation:
		playerAnimation.rotation = 0.0
		playerAnimation.play(&"default")
