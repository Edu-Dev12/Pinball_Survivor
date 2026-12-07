extends EnemyState
class_name EnemyShootState

const projectile_scene: PackedScene = preload("uid://c5vhcbswc1tbw")
@export var navigation_component : EnemyNavigationComponent
@export var shoot_timer_interval: float = 5.0
var active : bool = false

func enter() -> void:
	active = true
	connect_target_death()
	shoot_projectile()

func exit() -> void:
	active = false

func shoot_projectile() -> void:
	if not projectile_scene or not character or not active: return
	if navigation_component.target:
		var projectile = projectile_scene.instantiate()
		projectile.global_position = character.global_position
		character.get_parent().add_child(projectile)
		projectile.start_trajectory(navigation_component.target.global_position)
		get_tree().create_timer(shoot_timer_interval, true, false, true).timeout.connect(shoot_projectile)

func connect_target_death() -> void:
	var component = navigation_component.target.get_node_or_null("HealthComponent")
	if component and component.has_signal("died"):
		if not component.died.is_connected(redirect):
			component.died.connect(redirect)

func redirect() -> void:
	transitioned.emit(self, "EnemyChaseState")
