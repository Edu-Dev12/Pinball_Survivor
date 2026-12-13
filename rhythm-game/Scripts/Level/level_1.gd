extends BaseLevel
class_name Level1

func _ready() -> void:
	AudioManager.change_current_music(Global.BGM_SPACE_CADET_PINBALL)
	GlobalInputManager.use_pause.connect(pause_and_unpause_game)
	super()

func pause_and_unpause_game() -> void:
	if self.process_mode == PROCESS_MODE_INHERIT:
		self.process_mode = self.PROCESS_MODE_DISABLED
	elif self.process_mode == PROCESS_MODE_DISABLED:
		self.process_mode = self.PROCESS_MODE_INHERIT
