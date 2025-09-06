extends Node

# Central audio management system for music, SFX, and voice barks
# Handles 80s-style chiptune music and retro sound effects

signal music_changed(track_name: String)
signal sfx_played(effect_name: String)
signal voice_bark_played(bark_text: String)

@onready var music_player = AudioStreamPlayer.new()
@onready var sfx_player = AudioStreamPlayer.new()
@onready var voice_player = AudioStreamPlayer.new()

# Audio configuration
var master_volume: float = 0.8
var music_volume: float = 0.7
var sfx_volume: float = 0.9
var voice_volume: float = 0.8

# Current audio state
var current_music_track: String = ""
var is_music_playing: bool = false
var pending_voice_barks: Array = []

# 80s-style voice barks for different situations
var voice_barks = {
	"family": {
		"delivery_success": ["Nice!", "Awesome!", "Great job!", "Perfect!"],
		"delivery_late": ["Hurry up!", "Come on!", "Rush rush!", "Move it!"],
		"collision": ["Whoops!", "Watch out!", "Careful!", "Oh no!"],
		"pickup": ["Got it!", "Let's go!", "Time to ride!", "On it!"],
		"photo_good": ["Sweet shot!", "Nice pic!", "Looking good!", "Perfect!"],
		"photo_bad": ["Try again!", "Blurry!", "Not quite!", "Redo!"],
		"westie_chase": ["Run!", "Go go go!", "Faster!", "Escape!"],
		"course_complete": ["Finished!", "You did it!", "All done!", "Success!"]
	},
	"edgy": {
		"delivery_success": ["Nailed it!", "Boom!", "Crushed it!", "Sick!"],
		"delivery_late": ["Move your butt!", "Speed up!", "Come on!", "Hustle!"],
		"collision": ["Dang it!", "Watch it!", "Come on!", "Seriously?"],
		"pickup": ["Let's roll!", "Time to cruise!", "Got the goods!", "Rolling out!"],
		"photo_good": ["Money shot!", "Killer pic!", "That's the stuff!", "Perfect shot!"],
		"photo_bad": ["Garbage!", "Weak sauce!", "Do better!", "Trash!"],
		"westie_chase": ["Book it!", "Get outta here!", "Run for it!", "Bail!"],
		"course_complete": ["Dominated!", "Crushed it!", "Victory!", "Total win!"]
	}
}

# Chiptune-style music tracks (placeholder names)
var music_tracks = {
	"main_theme": "80s Courier",
	"bonus_course": "Training Montage",
	"results": "Day's End",
	"suburb": "Neighborhood Cruise",
	"downtown": "City Rush"
}

func _ready():
	# Setup audio players
	add_child(music_player)
	add_child(sfx_player)
	add_child(voice_player)
	
	# Configure audio players
	music_player.bus = "Music"
	sfx_player.bus = "SFX"
	voice_player.bus = "SFX"
	
	# Set initial volumes
	_update_volumes()
	
	# Start with main theme
	play_music("main_theme")

func play_music(track_name: String, fade_in: bool = true):
	if current_music_track == track_name and is_music_playing:
		return
	
	var audio_stream = AssetManager.get_sound("music_" + track_name)
	if not audio_stream:
		print("Music track not found: ", track_name)
		return
	
	if fade_in and is_music_playing:
		_fade_out_music()
		await get_tree().create_timer(0.5).timeout
	
	music_player.stream = audio_stream
	music_player.play()
	current_music_track = track_name
	is_music_playing = true
	
	if fade_in:
		_fade_in_music()
	
	music_changed.emit(track_name)

func stop_music(fade_out: bool = true):
	if not is_music_playing:
		return
	
	if fade_out:
		_fade_out_music()
		await get_tree().create_timer(0.5).timeout
	
	music_player.stop()
	is_music_playing = false
	current_music_track = ""

func play_sfx(effect_name: String, pitch_variation: float = 0.0):
	var audio_stream = AssetManager.get_sound("sfx_" + effect_name)
	if not audio_stream:
		print("SFX not found: ", effect_name)
		return
	
	# Clone the audio player for overlapping sounds
	var sfx_instance = AudioStreamPlayer.new()
	add_child(sfx_instance)
	sfx_instance.stream = audio_stream
	sfx_instance.bus = "SFX"
	
	# Apply pitch variation for variety
	if pitch_variation > 0:
		sfx_instance.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	
	sfx_instance.play()
	sfx_played.emit(effect_name)
	
	# Clean up when finished
	sfx_instance.finished.connect(_cleanup_sfx_instance.bind(sfx_instance))

func play_voice_bark(situation: String, delay: float = 0.0):
	if delay > 0:
		await get_tree().create_timer(delay).timeout
	
	var tone = "family" if GameState.is_family_friendly else "edgy"
	var bark_options = voice_barks.get(tone, {}).get(situation, ["Hey!"])
	
	if bark_options.is_empty():
		return
	
	var bark_text = bark_options[randi() % bark_options.size()]
	
	# Create a simple synthesized voice using AudioStreamGenerator
	var voice_stream = _create_voice_bark_audio(bark_text)
	
	voice_player.stream = voice_stream
	voice_player.play()
	
	voice_bark_played.emit(bark_text)
	print("Voice: " + bark_text)

func _create_voice_bark_audio(text: String) -> AudioStream:
	# Create a simple beep/chirp sound to represent voice
	var generator = AudioStreamGenerator.new()
	generator.mix_rate = 22050
	generator.buffer_length = 0.3 + (text.length() * 0.05)  # Length based on text
	
	return generator

func _fade_in_music():
	music_player.volume_db = -40
	var tween = create_tween()
	tween.tween_property(music_player, "volume_db", _volume_to_db(music_volume * master_volume), 0.5)

func _fade_out_music():
	var tween = create_tween()
	tween.tween_property(music_player, "volume_db", -40, 0.5)

func _cleanup_sfx_instance(instance: AudioStreamPlayer):
	instance.queue_free()

func _update_volumes():
	music_player.volume_db = _volume_to_db(music_volume * master_volume)
	sfx_player.volume_db = _volume_to_db(sfx_volume * master_volume)
	voice_player.volume_db = _volume_to_db(voice_volume * master_volume)

func _volume_to_db(linear_volume: float) -> float:
	return 20 * log(linear_volume) / log(10) if linear_volume > 0 else -40

func set_master_volume(volume: float):
	master_volume = clamp(volume, 0.0, 1.0)
	_update_volumes()

func set_music_volume(volume: float):
	music_volume = clamp(volume, 0.0, 1.0)
	_update_volumes()

func set_sfx_volume(volume: float):
	sfx_volume = clamp(volume, 0.0, 1.0)
	_update_volumes()

func set_voice_volume(volume: float):
	voice_volume = clamp(volume, 0.0, 1.0)
	_update_volumes()

# Convenience functions for common game events
func on_delivery_success():
	play_sfx("delivery", 0.2)
	play_voice_bark("delivery_success", 0.1)

func on_delivery_late():
	play_sfx("late", 0.1)
	play_voice_bark("delivery_late")

func on_player_crash():
	play_sfx("crash", 0.3)
	play_voice_bark("collision", 0.2)

func on_order_pickup():
	play_sfx("pickup", 0.1)
	play_voice_bark("pickup")

func on_photo_captured(quality: float):
	play_sfx("photo")
	if quality > 0.7:
		play_voice_bark("photo_good", 0.1)
	else:
		play_voice_bark("photo_bad", 0.1)

func on_westie_chase_start():
	play_voice_bark("westie_chase")

func on_course_complete():
	play_sfx("delivery", 0.2)
	play_voice_bark("course_complete", 0.5)

func on_car_honk():
	play_sfx("honk", 0.3)

func on_westie_bark():
	play_sfx("bark", 0.4)

# Dynamic music system
func update_music_for_situation(situation: String):
	match situation:
		"menu":
			play_music("main_theme")
		"suburb":
			play_music("suburb")
		"downtown":
			play_music("downtown")
		"bonus_course":
			play_music("bonus_course")
		"results":
			play_music("results")

func get_current_track_info() -> Dictionary:
	return {
		"track_name": current_music_track,
		"display_name": music_tracks.get(current_music_track, "Unknown"),
		"is_playing": is_music_playing,
		"position": music_player.get_playback_position() if is_music_playing else 0.0
	}