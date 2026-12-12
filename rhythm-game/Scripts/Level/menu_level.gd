extends BaseLevel
class_name MenuLevel

@onready var start_run_button = $%StartRun
@onready var credits_button = $%Credits
@onready var close_game_button = $%CloseGame

func _ready() -> void:
	Ui.disable_ui()
	
	start_run_button.pressed.connect(start_run)
	credits_button.pressed.connect(credits)
	close_game_button.pressed.connect(close_game)

func start_run() -> void:
	Ui.restart_ui()
	SignalManager.next_level_reached.emit(next_level)

func credits() -> void:
	pass

func close_game() -> void:
	get_tree().quit()
