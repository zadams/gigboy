extends Node

# Singleton asset manager that handles loading and caching of all game assets
# Provides fallback to placeholder art when real assets don't exist

var sprite_cache: Dictionary = {}
var tile_cache: Dictionary = {}
var sound_cache: Dictionary = {}

# Asset paths
const SPRITE_PATHS = {
	"player_bike": "res://assets/sprites/player/bike.png",
	"player_scooter": "res://assets/sprites/player/scooter.png",
	"player_ebike": "res://assets/sprites/player/ebike.png",
	"car_sedan": "res://assets/sprites/vehicles/sedan.png",
	"car_truck": "res://assets/sprites/vehicles/truck.png",
	"car_van": "res://assets/sprites/vehicles/van.png",
	"car_bus": "res://assets/sprites/vehicles/bus.png",
	"car_taxi": "res://assets/sprites/vehicles/taxi.png",
	"npc_pedestrian": "res://assets/sprites/npcs/pedestrian.png",
	"npc_skateboarder": "res://assets/sprites/npcs/skateboarder.png",
	"npc_westie": "res://assets/sprites/npcs/westie.png",
	"item_order": "res://assets/sprites/items/order.png",
	"item_vendor": "res://assets/sprites/items/vendor.png",
	"item_puddle": "res://assets/sprites/items/puddle.png"
}

const TILE_PATHS = {
	"road": "res://assets/tiles/road.png",
	"sidewalk": "res://assets/tiles/sidewalk.png",
	"grass": "res://assets/tiles/grass.png",
	"building": "res://assets/tiles/building.png"
}

const SOUND_PATHS = {
	"music_main": "res://assets/music/main_theme.ogg",
	"music_bonus": "res://assets/music/bonus_course.ogg",
	"sfx_honk": "res://assets/sfx/car_honk.ogg",
	"sfx_bark": "res://assets/sfx/dog_bark.ogg",
	"sfx_crash": "res://assets/sfx/crash.ogg",
	"sfx_pickup": "res://assets/sfx/pickup.ogg",
	"sfx_delivery": "res://assets/sfx/delivery.ogg",
	"sfx_photo": "res://assets/sfx/camera_click.ogg"
}

func _ready():
	# Preload critical assets
	_preload_essential_assets()

func get_sprite(sprite_key: String) -> Texture2D:
	# Check cache first
	if sprite_cache.has(sprite_key):
		return sprite_cache[sprite_key]
	
	# Try to load real asset
	var asset_path = SPRITE_PATHS.get(sprite_key, "")
	var texture: Texture2D = null
	
	if asset_path != "" and FileAccess.file_exists(asset_path):
		texture = load(asset_path)
	
	# Fall back to placeholder if real asset doesn't exist
	if not texture:
		texture = _create_placeholder_sprite(sprite_key)
	
	# Cache for future use
	sprite_cache[sprite_key] = texture
	return texture

func get_tile(tile_key: String) -> Texture2D:
	if tile_cache.has(tile_key):
		return tile_cache[tile_key]
	
	var asset_path = TILE_PATHS.get(tile_key, "")
	var texture: Texture2D = null
	
	if asset_path != "" and FileAccess.file_exists(asset_path):
		texture = load(asset_path)
	
	if not texture:
		texture = _create_placeholder_tile(tile_key)
	
	tile_cache[tile_key] = texture
	return texture

func get_sound(sound_key: String) -> AudioStream:
	if sound_cache.has(sound_key):
		return sound_cache[sound_key]
	
	var asset_path = SOUND_PATHS.get(sound_key, "")
	var audio_stream: AudioStream = null
	
	if asset_path != "" and FileAccess.file_exists(asset_path):
		audio_stream = load(asset_path)
	
	if not audio_stream:
		audio_stream = _create_placeholder_sound(sound_key)
	
	sound_cache[sound_key] = audio_stream
	return audio_stream

func _create_placeholder_sprite(sprite_key: String) -> Texture2D:
	match sprite_key:
		"player_bike":
			return PlaceholderArt.create_player_sprite("bike")
		"player_scooter":
			return PlaceholderArt.create_player_sprite("scooter")
		"player_ebike":
			return PlaceholderArt.create_player_sprite("ebike")
		"car_sedan":
			return PlaceholderArt.create_car_sprite("sedan")
		"car_truck":
			return PlaceholderArt.create_car_sprite("truck")
		"car_van":
			return PlaceholderArt.create_car_sprite("van")
		"car_bus":
			return PlaceholderArt.create_car_sprite("bus")
		"car_taxi":
			return PlaceholderArt.create_car_sprite("taxi")
		"npc_pedestrian":
			return PlaceholderArt.create_npc_sprite("pedestrian")
		"npc_skateboarder":
			return PlaceholderArt.create_npc_sprite("skateboarder")
		"npc_westie":
			return PlaceholderArt.create_npc_sprite("westie")
		"item_order":
			return PlaceholderArt.create_item_sprite("order")
		"item_vendor":
			return PlaceholderArt.create_item_sprite("vendor")
		"item_puddle":
			return PlaceholderArt.create_item_sprite("puddle")
		_:
			# Default placeholder
			return _create_default_sprite()

func _create_placeholder_tile(tile_key: String) -> Texture2D:
	match tile_key:
		"road":
			return PlaceholderArt.create_tile_sprite("road")
		"sidewalk":
			return PlaceholderArt.create_tile_sprite("sidewalk")
		"grass":
			return PlaceholderArt.create_tile_sprite("grass")
		"building":
			return PlaceholderArt.create_tile_sprite("building")
		_:
			return _create_default_tile()

func _create_placeholder_sound(sound_key: String) -> AudioStream:
	# Create simple placeholder sounds using AudioStreamGenerator
	var generator = AudioStreamGenerator.new()
	generator.mix_rate = 22050
	generator.buffer_length = 0.1
	
	# Different sounds would have different frequencies/patterns
	match sound_key:
		"sfx_honk":
			generator.buffer_length = 0.3
		"sfx_bark":
			generator.buffer_length = 0.2
		"sfx_crash":
			generator.buffer_length = 0.5
		"sfx_pickup", "sfx_delivery", "sfx_photo":
			generator.buffer_length = 0.1
		"music_main", "music_bonus":
			generator.buffer_length = 1.0  # Longer for music
	
	return generator

func _create_default_sprite() -> Texture2D:
	# Create a simple colored square as default
	var image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.MAGENTA)  # Obvious placeholder color
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

func _create_default_tile() -> Texture2D:
	var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color.GRAY)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

func _preload_essential_assets():
	# Preload the most commonly used assets
	get_sprite("player_bike")
	get_sprite("car_sedan")
	get_sprite("npc_pedestrian")
	get_tile("road")
	get_tile("sidewalk")

func clear_cache():
	sprite_cache.clear()
	tile_cache.clear()
	sound_cache.clear()

func get_cache_info() -> Dictionary:
	return {
		"sprites_cached": sprite_cache.size(),
		"tiles_cached": tile_cache.size(),
		"sounds_cached": sound_cache.size()
	}