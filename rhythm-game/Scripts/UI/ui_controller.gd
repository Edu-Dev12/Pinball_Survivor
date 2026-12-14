extends CanvasLayer

@onready var ui: UI = $UIController/UI
@onready var pause_panel: CenterContainer = $%PausePanel
@onready var resume_button = $%Resume
@onready var restart_run_button = $%RestartRun
@onready var go_to_menu_button = $%GoToMenu

var active : bool = true
var current_health: int = 100
var current_score: int = 0
var current_time: int = 300
var timer: Timer

func _ready() -> void:
	GlobalInputManager.use_pause.connect(ui_pause_menu)
	resume_button.pressed.connect(resume)
	restart_run_button.pressed.connect(restart_run)
	go_to_menu_button.pressed.connect(go_to_menu)
	restart_ui()

func restart_ui() -> void:
	if not self.visible:
		self.visible = true
	active = true
	setup_timer()
	set_player_health(0)
	set_initial_time(0)
	set_score(0)
	run_timer()

func disable_ui():
	stop_timer()
	active = false
	self.visible = false

# --- PLAYER ---
func set_player_health(amount: int) -> void:
	current_health = amount
	ui.set_player_health(current_health)

func add_player_health(heal_amount: int) -> void:
	for i in range(heal_amount):
		current_health += 1
		ui.set_player_health(current_health)
		await get_tree().create_timer(0.2).timeout

func remove_player_health(damage_amount: int) -> void:
	current_health = max(0, current_health - damage_amount)
	ui.set_player_health(current_health)
	if current_health <= 0:
		SignalManager.run_over.emit()

# --- SCORE ---
func add_score(amount: int) -> void:
	current_score += amount
	ui.set_score(current_score)

func set_score(amount: int) -> void:
	current_score = amount
	ui.set_score(current_score)

# --- TIMER ---
func setup_timer() -> void:
	timer = Timer.new()
	timer.wait_time = 1.0
	timer.autostart = false
	timer.ignore_time_scale = true
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)

func set_initial_time(seconds: int) -> void:
	current_time = seconds
	ui.set_time(current_time)

func run_timer() -> void:
	if timer.is_stopped():
		timer.start()

func stop_timer() -> void:
	timer.stop()

func _on_timer_timeout() -> void:
	current_time -= 1
	ui.set_time(current_time)
	
	if current_time < 30:
		pass # AudioManager.play_sound_effect(TIME_SFX, "SFX", -5, 1, 1)
		
	if current_time <= 0:
		stop_timer()
		SignalManager.level_timer_ended.emit()

# --- PAUSE MENU ---
func ui_pause_menu():
	if not active:
		return
	if pause_panel.visible == false:
		stop_timer()
		pause_panel.visible = true
	else:
		run_timer()
		pause_panel.visible = false

func resume():
	GlobalInputManager.use_pause.emit()

func restart_run():
	Ui.restart_ui()
	pause_panel.visible = false
	SignalManager.next_level_reached.emit("level_1")

func go_to_menu():
	pause_panel.visible = false
	SignalManager.next_level_reached.emit("menu")

# --- AUXILIAR ---
func kill_player() -> void:
	stop_timer()
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("death"):
		player.death()
