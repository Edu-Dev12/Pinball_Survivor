extends Node2D
class_name GameUI

@export var score_lerp_speed: float = 12.0
@export var special_cooldown: float = 3.0
@export var timer_countdown: Label
@export var special_lamps: Array[Control] = []

@export_group("Score Audio")
@export var score_sound_interval: float = 0.05
@export var score_sound_volume_db: float = -6.0
@export var score_sound_pitch_min: float = 0.95
@export var score_sound_pitch_max: float = 1.15

@export_group("Combo Audio")
@export var combo_milestone_sounds: Array[AudioStream] = []
@export var combo_milestone_volume_db: float = 0.0

@export_group("Special Lamps Blink")
@export var special_active_duration: float = 1.5
@export var lamp_blink_frequency: float = 8.0

@export_group("Boss Time")
@export var boss_time_color: Color = Color.YELLOW
@export var boss_blink_interval: float = 0.35

@export_group("Combo Label")
@export var min_combo_font_size: int = 16
@export var max_combo_font_size: int = 32
@export var combo_decay_speed: float = 10.0

@export_group("Combo Shake")
@export_range(0.0, 1.0) var shake_start_ratio: float = 0.3
@export var max_char_shake: float = 4.0
@export var char_shake_rate: float = 30.0

@export_group("Combo Colors")
@export_range(0.0, 1.0) var color_start_ratio: float = 0.7
@export var base_color_flash_speed: float = 4.0
@export var max_color_flash_speed: float = 18.0
@export var combo_colors: Array[Color] = [
	Color.WHITE,
	Color.YELLOW,
	Color.ORANGE_RED,
	Color.CYAN,
	Color.MAGENTA
]

@export_group("Combo Juice")
@export var hit_punch_scale: float = 1.35
@export var hit_punch_rotation_deg: float = 10.0
@export var urgency_warning_time: float = 1.2
@export var urgency_color: Color = Color(1.0, 0.25, 0.25, 1.0)

@onready var score_points: Label = $Score/ScoreLabel
@onready var combo_label: RichTextLabel = $Score/ScoreComboLabel
@onready var special_button: TextureButton = $Special/SpecialButton

var _displayed_score: float = 0.0
var _target_score: int = 0
var _score_sound_timer: float = 0.0
var _can_use_special: bool = true
var _cooldown_tween: Tween
var _boss_time_tween: Tween
var _is_boss_time: bool = false
var _player_streak: PlayerStreakComponent

var _displayed_streak: float = 0.0
var _target_streak: int = 0
var _max_streak_ref: int = 10
var _combo_ratio: float = 0.0
var _color_cycle_time: float = 0.0
var _punch_tween: Tween
var _flash_intensity: float = 0.0

func _ready() -> void:
	special_button.toggle_mode = true
	special_button.focus_mode = Control.FOCUS_NONE
	special_button.mouse_filter = Control.MOUSE_FILTER_STOP
	GlobalInputManager.use_special.connect(use_especial)
	special_button.pressed.connect(_on_special_button_pressed)
	
	if combo_label:
		combo_label.bbcode_enabled = true
		combo_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		combo_label.install_effect(ComboShakeEffect.new())
		combo_label.pivot_offset = combo_label.size * 0.5
	
	_render_combo_text(0)
	_connect_streak_component()

func _process(delta: float) -> void:
	if not is_instance_valid(_player_streak):
		_connect_streak_component()
		
	_process_score_roll(delta)
	_process_combo_decay(delta)
	_process_combo_visuals(delta)

func _process_score_roll(delta: float) -> void:
	if _score_sound_timer > 0.0:
		_score_sound_timer -= delta
		
	var previous_int_score: int = roundi(_displayed_score)
	if previous_int_score != _target_score:
		_displayed_score = lerpf(_displayed_score, float(_target_score), score_lerp_speed * delta)
		if absf(_target_score - _displayed_score) < 0.5:
			_displayed_score = float(_target_score)
			
		var current_int_score: int = roundi(_displayed_score)
		score_points.text = str(current_int_score).pad_zeros(7)
		
		if current_int_score > previous_int_score and _score_sound_timer <= 0.0:
			_score_sound_timer = score_sound_interval
			AudioManager.play_sound_effect(
				Global.SFX_POINT_UP,
				"SFX",
				score_sound_volume_db,
				score_sound_pitch_min,
				score_sound_pitch_max
			)

func _process_combo_decay(delta: float) -> void:
	if _target_streak == 0 and _displayed_streak > 0.0:
		_displayed_streak = move_toward(_displayed_streak, 0.0, combo_decay_speed * delta)
		_render_combo_text(ceili(_displayed_streak))

func _process_combo_visuals(delta: float) -> void:
	if not combo_label:
		return
		
	_flash_intensity = move_toward(_flash_intensity, 0.0, delta * 5.0)
	var base_color := Color.WHITE
	
	if _combo_ratio > color_start_ratio and _displayed_streak > 0.0 and not combo_colors.is_empty():
		var color_intensity: float = clampf(remap(_combo_ratio, color_start_ratio, 1.0, 0.0, 1.0), 0.0, 1.0)
		var flash_speed: float = lerpf(base_color_flash_speed, max_color_flash_speed, color_intensity)
		_color_cycle_time += delta * flash_speed
		var color_index: int = int(_color_cycle_time) % combo_colors.size()
		base_color = combo_colors[color_index]
	else:
		_color_cycle_time = 0.0
		
	if _target_streak > 0 and is_instance_valid(_player_streak) and _player_streak.streak_timer:
		var time_left: float = _player_streak.streak_timer.time_left
		if time_left > 0.0 and time_left <= urgency_warning_time:
			var pulse: float = sin(Time.get_ticks_msec() * 0.035) * 0.5 + 0.5
			base_color = base_color.lerp(urgency_color, pulse * 0.85)
			base_color.a = lerpf(0.45, 1.0, pulse)
			
	combo_label.modulate = base_color.lerp(Color(2.0, 2.0, 2.0, 1.0), _flash_intensity)

func _connect_streak_component() -> void:
	_player_streak = get_tree().get_first_node_in_group(Global.PLAYER_STREAK_GROUP) as PlayerStreakComponent
	if _player_streak:
		_max_streak_ref = _player_streak.max_streak
		_player_streak.streak_started.connect(_on_streak_started)
		_player_streak.streak_updated.connect(_on_streak_updated)
		_player_streak.streak_ended.connect(_on_streak_ended)
		_on_streak_updated(_player_streak.player_streak_kill, _player_streak.max_streak)

func _on_streak_started(current_streak: int, max_streak: int) -> void:
	_on_streak_updated(current_streak, max_streak)

func _on_streak_updated(current_streak: int, max_streak: int) -> void:
	_max_streak_ref = max_streak
	var increased: bool = current_streak > _target_streak
	_target_streak = current_streak
	
	if current_streak > 0:
		_displayed_streak = float(current_streak)
		_render_combo_text(current_streak)
		if increased:
			_trigger_combo_punch()
			_play_combo_milestone_sound(current_streak)

func _play_combo_milestone_sound(streak: int) -> void:
	if combo_milestone_sounds.is_empty() or streak % 10 != 0:
		return
		
	var index: int = (streak / 10) - 1
	if index >= 0 and index < combo_milestone_sounds.size():
		var sound: AudioStream = combo_milestone_sounds[index]
		if sound:
			AudioManager.play_sound_effect(sound, "SFX", combo_milestone_volume_db, 1.0, 1.0)

func _on_streak_ended() -> void:
	_target_streak = 0

func _render_combo_text(streak_value: int) -> void:
	if not combo_label:
		return
		
	_combo_ratio = 0.0
	if _max_streak_ref > 0:
		_combo_ratio = clampf(float(streak_value) / float(_max_streak_ref), 0.0, 1.0)
		
	var current_shake: float = 0.0
	if _combo_ratio > shake_start_ratio and streak_value > 0:
		var shake_intensity: float = clampf(remap(_combo_ratio, shake_start_ratio, 1.0, 0.0, 1.0), 0.0, 1.0)
		current_shake = max_char_shake * shake_intensity
		
	combo_label.text = "[cshake rate=%.1f level=%.2f]x%d[/cshake]" % [char_shake_rate, current_shake, streak_value]
		
	var target_font_size: int = roundi(lerpf(float(min_combo_font_size), float(max_combo_font_size), _combo_ratio))
	combo_label.add_theme_font_size_override("normal_font_size", target_font_size)
	combo_label.pivot_offset = combo_label.size * 0.5

func _trigger_combo_punch() -> void:
	if not combo_label:
		return
		
	_flash_intensity = 1.0
	combo_label.pivot_offset = combo_label.size * 0.5
	combo_label.scale = Vector2.ONE * hit_punch_scale
	combo_label.rotation = deg_to_rad(randf_range(-hit_punch_rotation_deg, hit_punch_rotation_deg))
	
	if _punch_tween and _punch_tween.is_valid():
		_punch_tween.kill()
		
	_punch_tween = create_tween()
	_punch_tween.set_parallel(true)
	_punch_tween.set_trans(Tween.TRANS_BACK)
	_punch_tween.set_ease(Tween.EASE_OUT)
	_punch_tween.tween_property(combo_label, "scale", Vector2.ONE, 0.22)
	_punch_tween.tween_property(combo_label, "rotation", 0.0, 0.22)

func set_score(score: int) -> void:
	_target_score = score

func set_time(total_seconds: int) -> void:
	if not timer_countdown:
		return
		
	if total_seconds <= 0:
		timer_countdown.text = "BOSS\nTIME"
		if not _is_boss_time:
			_is_boss_time = true
			_start_boss_time_blink()
		return
		
	if _is_boss_time:
		_is_boss_time = false
		if _boss_time_tween and _boss_time_tween.is_valid():
			_boss_time_tween.kill()
		timer_countdown.modulate = Color.WHITE
		
	var minutes := floori(total_seconds / 60.0)
	var seconds := total_seconds % 60
	timer_countdown.text = "%02d:%02d" % [minutes, seconds]

func _start_boss_time_blink() -> void:
	if _boss_time_tween and _boss_time_tween.is_valid():
		_boss_time_tween.kill()
		
	timer_countdown.modulate = boss_time_color
	_boss_time_tween = create_tween().set_loops()
	_boss_time_tween.set_ignore_time_scale(true)
	_boss_time_tween.tween_property(timer_countdown, "modulate", Color.WHITE, boss_blink_interval)
	_boss_time_tween.tween_property(timer_countdown, "modulate", boss_time_color, boss_blink_interval)

func _on_special_button_pressed() -> void:
	if not _can_use_special:
		return
	GlobalInputManager.use_special.emit()

func use_especial() -> void:
	if not _can_use_special:
		return
		
	_can_use_special = false
	special_button.set_pressed_no_signal(true)
	special_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	if special_lamps.is_empty():
		await get_tree().create_timer(special_cooldown).timeout
	else:
		await _animate_lamps_cooldown()
	
	special_button.set_pressed_no_signal(false)
	special_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_can_use_special = true

func _animate_lamps_cooldown() -> void:
	if _cooldown_tween and _cooldown_tween.is_valid():
		_cooldown_tween.kill()
		
	var lamp_ons: Array[CanvasItem] = []
	for lamp in special_lamps:
		if not is_instance_valid(lamp):
			continue
		var lamp_on := lamp.get_node_or_null("LampOn") as CanvasItem
		if lamp_on:
			lamp_ons.append(lamp_on)
			
	if lamp_ons.is_empty():
		await get_tree().create_timer(special_cooldown).timeout
		return
		
	var blink_duration: float = minf(special_active_duration, special_cooldown)
	if blink_duration > 0.0 and lamp_blink_frequency > 0.0:
		var elapsed: float = 0.0
		while elapsed < blink_duration:
			var wave: float = sin(elapsed * lamp_blink_frequency * TAU) * 0.5 + 0.5
			var alpha_val: float = 1.0 if wave >= 0.5 else 0.0
			for lamp_on in lamp_ons:
				lamp_on.modulate.a = alpha_val
			await get_tree().process_frame
			elapsed += get_process_delta_time()
			
	var remaining_cooldown: float = maxf(special_cooldown - blink_duration, 0.0)
	if remaining_cooldown <= 0.0:
		for lamp_on in lamp_ons:
			lamp_on.modulate.a = 1.0
		return
		
	for lamp_on in lamp_ons:
		lamp_on.modulate.a = 0.0
		
	var time_per_lamp: float = remaining_cooldown / float(lamp_ons.size())
	_cooldown_tween = create_tween()
	
	for lamp_on in lamp_ons:
		_cooldown_tween.tween_property(lamp_on, "modulate:a", 1.0, time_per_lamp)
		
	await _cooldown_tween.finished
