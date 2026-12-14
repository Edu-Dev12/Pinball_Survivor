extends EnemyState
class_name EnemyShootState

signal is_shooting(active: bool)

const projectile_scene: PackedScene = preload("uid://c5vhcbswc1tbw")
@export var navigation_component : EnemyNavigationComponent
@export var shoot_timer_interval: float = 5.0
var state_change_counter = 0

func enter() -> void:
	connect_target_death()
	await get_tree().create_timer(shoot_timer_interval, true, false, false).timeout
	shoot_projectile(state_change_counter)

func exit() -> void:
	state_change_counter += 1

func shoot_projectile(current_state_change_counter: int) -> void:
	is_shooting.emit(true)
	if not projectile_scene or not character or current_state_change_counter != state_change_counter: return
	if navigation_component.target:
		var projectile = projectile_scene.instantiate()
		projectile.global_position = character.global_position + Vector2(0, -25)
		character.get_parent().add_child(projectile)
		projectile.start_trajectory(navigation_component.target.global_position)
		get_tree().create_timer(shoot_timer_interval, true, false, false).timeout.connect(shoot_projectile.bind(current_state_change_counter))

func connect_target_death() -> void:
	var component = navigation_component.target.get_node_or_null("HealthComponent")
	if component and component.has_signal("died"):
		if not component.died.is_connected(redirect):
			component.died.connect(redirect)

func redirect() -> void:
	transitioned.emit(self, "EnemyChaseState")
