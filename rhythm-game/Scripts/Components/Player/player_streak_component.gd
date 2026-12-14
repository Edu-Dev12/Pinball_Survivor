extends Node
class_name PlayerStreakComponent

signal streak_started(current_streak: int, max_streak: int)
signal streak_updated(current_streak: int, max_streak: int)
signal streak_ended

@export var streak_timeout: float = 4.0
@export var streak_multiplayer: float = 0.2
@export var max_streak: int = 10

var player_streak_kill: int = 0
var streak_timer: Timer

func _ready() -> void:
	streak_timer = Timer.new()
	streak_timer.one_shot = true
	streak_timer.wait_time = streak_timeout
	add_child(streak_timer)
	
	streak_timer.timeout.connect(_on_streak_timeout)

func add_kill() -> void:
	var was_zero: bool = player_streak_kill == 0
	player_streak_kill = clampi(player_streak_kill + 1, 0, max_streak)
	streak_timer.start()
	
	if was_zero and player_streak_kill > 0:
		streak_started.emit(player_streak_kill, max_streak)
		
	streak_updated.emit(player_streak_kill, max_streak)

func _on_streak_timeout() -> void:
	player_streak_kill = 0
	streak_updated.emit(0, max_streak)
	streak_ended.emit()
