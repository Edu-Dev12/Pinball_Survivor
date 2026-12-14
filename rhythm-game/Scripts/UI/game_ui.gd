extends Node2D
class_name GameUI

@onready var score_points: Label = $Score/ScoreLabel
@onready var timer_countdown: Label = $Timer/TimerLabel

# --- SCORE ---
func set_score(score: int) -> void:
	print("vem vem")
	score_points.text = str(score).pad_zeros(6)

# --- TIMER (Formato MM:SS) ---
func set_time(total_seconds: int) -> void:
	print("time")
	var minutes := floori(total_seconds / 60.0)
	var seconds := total_seconds % 60
	timer_countdown.text = "%02d:%02d" % [minutes, seconds]
