extends Node2D

@onready var camera = $Camera2D
@onready var street = $Street
@onready var hud = $UI/HUD
@onready var photo_modal = $UI/PhotoModal
@onready var results_screen = $UI/ResultsScreen
@onready var settings_menu = $UI/SettingsMenu

var player: Player

func _ready():
	# Connect to GameState signals
	GameState.day_completed.connect(_on_day_completed)
	GameState.game_over.connect(_on_game_over)
	PhotoSystem.photo_captured.connect(_on_photo_captured)
	
	# Start first day
	start_day("res://data/levels/suburb_day1.json")

func _process(delta):
	update_camera()

func start_day(level_path: String):
	GameState.start_day(level_path)
	
	# Initialize street with level data
	if street and street.has_method("load_level"):
		street.load_level(GameState.current_level_data)
	
	# Get player reference
	player = street.get_node("Player") if street else null
	
	# Setup audio connections after player is available
	_setup_audio_connections()
	
	# Update music based on level theme
	var level_theme = GameState.current_level_data.get("theme", "suburban")
	AudioManager.update_music_for_situation(level_theme)
	
	# Show HUD
	if hud:
		hud.visible = true

func update_camera():
	if player and camera:
		# Follow player with smooth camera movement
		var target_pos = player.global_position
		target_pos.y -= 100  # Offset to show more ahead
		
		camera.global_position = camera.global_position.lerp(target_pos, 0.05)

func _on_day_completed(cash_earned: int):
	# Show results screen
	if results_screen:
		results_screen.visible = true
		results_screen.display_results(cash_earned)
	
	# Hide HUD
	if hud:
		hud.visible = false

func _on_game_over():
	print("Game Over! Week completed.")
	# Could show final results or return to menu

func _on_photo_captured(image: ImageTexture, score: float):
	# Handle photo capture results
	print("Photo captured with score: ", score)

func _input(event):
	# Handle global input (pause, settings, etc.)
	if event.is_action_pressed("ui_cancel"):
		toggle_settings()

func toggle_settings():
	if settings_menu:
		settings_menu.visible = !settings_menu.visible

func _setup_audio_connections():
	# Connect game events to audio manager
	if player:
		if not player.crashed.is_connected(AudioManager.on_player_crash):
			player.crashed.connect(AudioManager.on_player_crash)
		if not player.order_delivered.is_connected(_on_player_order_delivered):
			player.order_delivered.connect(_on_player_order_delivered)
	
	# Connect OrderSystem events
	if not OrderSystem.order_picked_up.is_connected(_on_order_picked_up):
		OrderSystem.order_picked_up.connect(_on_order_picked_up)
	if not OrderSystem.order_delivered.is_connected(_on_order_delivered):
		OrderSystem.order_delivered.connect(_on_order_delivered)
	if not OrderSystem.order_failed.is_connected(_on_order_failed):
		OrderSystem.order_failed.connect(_on_order_failed)
	
	# Connect PhotoSystem events
	if not PhotoSystem.photo_captured.is_connected(_on_photo_captured_for_audio):
		PhotoSystem.photo_captured.connect(_on_photo_captured_for_audio)

func _on_player_order_delivered(order, success: bool):
	if success:
		AudioManager.on_delivery_success()
	else:
		AudioManager.on_delivery_late()

func _on_order_picked_up(order):
	AudioManager.on_order_pickup()

func _on_order_delivered(order, on_time: bool, photo_score: float):
	if on_time:
		AudioManager.on_delivery_success()
	else:
		AudioManager.on_delivery_late()

func _on_order_failed(order, reason: String):
	AudioManager.play_sfx("error")

func _on_photo_captured_for_audio(image: ImageTexture, score: float):
	AudioManager.on_photo_captured(score)

func start_bonus_course(level_path: String):
	AudioManager.update_music_for_situation("bonus_course")
	# Load bonus course scene
	get_tree().change_scene_to_file("res://scenes/BonusCourse.tscn")