extends Control

@onready var difficulty_option = $SettingsPanel/SettingsContainer/DifficultyContainer/DifficultyOptionButton
@onready var tone_option = $SettingsPanel/SettingsContainer/ToneContainer/ToneOptionButton
@onready var master_volume_slider = $SettingsPanel/SettingsContainer/VolumeContainer/MasterVolumeContainer/MasterVolumeSlider
@onready var music_volume_slider = $SettingsPanel/SettingsContainer/VolumeContainer/MusicVolumeContainer/MusicVolumeSlider
@onready var sfx_volume_slider = $SettingsPanel/SettingsContainer/VolumeContainer/SFXVolumeContainer/SFXVolumeSlider

# Temporary settings storage (before apply)
var temp_difficulty: int = 1
var temp_family_mode: bool = true
var temp_master_volume: float = 80.0
var temp_music_volume: float = 70.0
var temp_sfx_volume: float = 90.0

func _ready():
	# Load current settings when menu opens
	_load_current_settings()

func show_settings():
	visible = true
	_load_current_settings()

func hide_settings():
	visible = false

func _load_current_settings():
	# Load from GameState
	temp_difficulty = int(GameState.difficulty)
	temp_family_mode = GameState.is_family_friendly
	
	# Update UI to reflect current settings
	difficulty_option.selected = temp_difficulty
	tone_option.selected = 0 if temp_family_mode else 1
	
	# Load volume settings (would be from a settings manager in full game)
	master_volume_slider.value = temp_master_volume
	music_volume_slider.value = temp_music_volume
	sfx_volume_slider.value = temp_sfx_volume

func _on_difficulty_option_button_item_selected(index):
	temp_difficulty = index

func _on_tone_option_button_item_selected(index):
	temp_family_mode = (index == 0)

func _on_master_volume_slider_value_changed(value):
	temp_master_volume = value
	_preview_volume_change()

func _on_music_volume_slider_value_changed(value):
	temp_music_volume = value
	_preview_volume_change()

func _on_sfx_volume_slider_value_changed(value):
	temp_sfx_volume = value
	_preview_volume_change()

func _preview_volume_change():
	# Apply volume changes immediately for preview
	_apply_volume_settings()

func _on_apply_button_pressed():
	_apply_all_settings()
	hide_settings()

func _on_cancel_button_pressed():
	# Revert any temporary changes
	_load_current_settings()
	hide_settings()

func _apply_all_settings():
	# Apply difficulty
	var difficulty_names = ["easy", "middle", "hard"]
	GameState.set_difficulty(difficulty_names[temp_difficulty])
	
	# Apply tone
	GameState.set_family_mode(temp_family_mode)
	
	# Apply volume settings
	_apply_volume_settings()
	
	# Save settings to file (in full game)
	_save_settings_to_file()

func _apply_volume_settings():
	# Set audio bus volumes
	var master_db = linear_to_db(temp_master_volume / 100.0)
	var music_db = linear_to_db(temp_music_volume / 100.0)
	var sfx_db = linear_to_db(temp_sfx_volume / 100.0)
	
	AudioServer.set_bus_volume_db(0, master_db)  # Master bus
	
	# Find or create music and SFX buses
	var music_bus_idx = AudioServer.get_bus_index("Music")
	if music_bus_idx == -1:
		AudioServer.add_bus()
		music_bus_idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(music_bus_idx, "Music")
	AudioServer.set_bus_volume_db(music_bus_idx, music_db)
	
	var sfx_bus_idx = AudioServer.get_bus_index("SFX")
	if sfx_bus_idx == -1:
		AudioServer.add_bus()
		sfx_bus_idx = AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(sfx_bus_idx, "SFX")
	AudioServer.set_bus_volume_db(sfx_bus_idx, sfx_db)

func _save_settings_to_file():
	# Save settings to a configuration file
	var config = ConfigFile.new()
	
	config.set_value("gameplay", "difficulty", temp_difficulty)
	config.set_value("gameplay", "family_mode", temp_family_mode)
	config.set_value("audio", "master_volume", temp_master_volume)
	config.set_value("audio", "music_volume", temp_music_volume)
	config.set_value("audio", "sfx_volume", temp_sfx_volume)
	
	config.save("user://settings.cfg")

func _load_settings_from_file():
	# Load settings from configuration file
	var config = ConfigFile.new()
	var err = config.load("user://settings.cfg")
	
	if err == OK:
		temp_difficulty = config.get_value("gameplay", "difficulty", 1)
		temp_family_mode = config.get_value("gameplay", "family_mode", true)
		temp_master_volume = config.get_value("audio", "master_volume", 80.0)
		temp_music_volume = config.get_value("audio", "music_volume", 70.0)
		temp_sfx_volume = config.get_value("audio", "sfx_volume", 90.0)
		
		# Apply loaded settings
		_apply_all_settings()

func _input(event):
	if visible and event.is_action_pressed("ui_cancel"):
		_on_cancel_button_pressed()