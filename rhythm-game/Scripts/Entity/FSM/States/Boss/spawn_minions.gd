extends EnemyState
class_name SpawnMinions

@export var after_idle_state: State
@export var state_duration: float = 10.0 
@export var spawner: BossWaveSpawner

func enter() -> void:
	spawner.set_spawner_enabled(true)
	get_tree().create_timer(state_duration, true, false, true).timeout.connect(next_state)

func exit() -> void:
	spawner.set_spawner_enabled(false)

func next_state() -> void:
	transitioned.emit(self, after_idle_state.name)
