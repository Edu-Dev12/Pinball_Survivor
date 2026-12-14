extends EnemyState
class_name EnemyOrbitStructureState

@export var navigation_component: EnemyNavigationComponent
@export var rebounce_behavior_component: RebounceBehaviorComponent
@export var orbit_speed: float = 2.5

var target: Node2D
var angle: float = 0.0
var radius: float = 0.0

func enter() -> void:
	if not navigation_component or not navigation_component.target:
		redirect()
		return
	
	target = navigation_component.target
	navigation_component.stop()
	connect_target_death()
	sync_orbit_from_position()

func physics_update(delta: float) -> void:
	if not is_instance_valid(character) or not is_instance_valid(target):
		return

	if rebounce_behavior_component and rebounce_behavior_component.is_knockbacked():
		sync_orbit_from_position()
		return

	angle += orbit_speed * delta
	var desired_pos := target.global_position + Vector2.from_angle(angle) * radius
	character.velocity = (desired_pos - character.global_position) / max(delta, 0.0001)
	character.move_and_slide()

func sync_orbit_from_position() -> void:
	var offset := character.global_position - target.global_position
	angle = offset.angle()
	radius = max(offset.length(), 16.0)

func connect_target_death() -> void:
	var component := target.get_node_or_null("HealthComponent")
	if component and component.has_signal("died") and not component.died.is_connected(redirect):
		component.died.connect(redirect)

func redirect() -> void:
	transitioned.emit(self, "EnemyChaseState")
