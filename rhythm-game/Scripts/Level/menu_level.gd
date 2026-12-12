extends BaseLevel
class_name MenuLevel

@onready var start_run_button = $%StartRun
@onready var credits_button = $%Credits
@onready var credits_close_button = $%CloseCredits
@onready var close_game_button = $%CloseGame
@onready var credits_panel = $%CreditsPanel

func _ready() -> void:
	Ui.disable_ui()
	
	start_run_button.pressed.connect(start_run)
	credits_button.pressed.connect(credits_open)
	credits_close_button.pressed.connect(credits_close)
	close_game_button.pressed.connect(close_game)

func start_run() -> void:
	Ui.restart_ui()
	credits_panel.visible = false
	SignalManager.next_level_reached.emit(next_level)

func credits_open() -> void:
	credits_panel.visible = true

func credits_close() -> void:
	credits_panel.visible = false

func close_game() -> void:
	get_tree().quit()
