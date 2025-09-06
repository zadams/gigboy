extends Node
class_name Spawner

signal hazard_spawned(hazard: Node2D)
signal vendor_spawned(vendor: Node2D)

@export var level_length: float = 600.0
@export var spawn_ahead_distance: float = 400.0

var level_data: Dictionary = {}
var spawned_objects: Dictionary = {}
var player_reference: Player

# Preload hazard scenes
const HAZARD_SCENES = {
	"car": preload("res://scenes/Hazard/Car.tscn"),
	"westie": preload("res://scenes/Hazard/Westie.tscn"),
	"pee_puddle": preload("res://scenes/Hazard/PeePuddle.tscn"),
	"skateboarder": preload("res://scenes/NPC/Skateboarder.tscn"),
	"pedestrian": preload("res://scenes/NPC/Pedestrian.tscn")
}

const VENDOR_SCENE = preload("res://scenes/Vendor.tscn")

func _ready():
	player_reference = get_tree().get_first_node_in_group("player")

func initialize_level(data: Dictionary):
	level_data = data
	level_length = data.get("length_m", 600.0)
	spawned_objects.clear()
	
	# Pre-spawn vendors (they're static)
	_spawn_vendors()

func _physics_process(delta):
	if not player_reference:
		return
	
	var player_pos = abs(player_reference.position.y)
	_check_hazard_spawning(player_pos)

func _spawn_vendors():
	var vendors = level_data.get("vendors", [])
	
	for vendor_data in vendors:
		var vendor_scene = VENDOR_SCENE
		if vendor_scene:
			var vendor = vendor_scene.instantiate()
			var lane = vendor_data.get("lane", 2)
			var pos_m = vendor_data.get("pos_m", 0)
			
			# Position vendor in correct lane and distance
			vendor.position.x = Player.BASE_LANE_X + lane * Player.LANE_WIDTH
			vendor.position.y = -pos_m  # Negative because we scroll "down"
			
			# Configure vendor
			if vendor.has_method("setup_vendor"):
				vendor.setup_vendor(vendor_data)
			
			get_parent().add_child(vendor)
			vendor_spawned.emit(vendor)

func _check_hazard_spawning(player_pos: float):
	var hazards = level_data.get("hazards", [])
	var density_multiplier = GameState.get_hazard_density()
	
	for hazard_data in hazards:
		var hazard_id = str(hazard_data.get("pos_m", 0)) + "_" + hazard_data.get("type", "")
		var pos_m = hazard_data.get("pos_m", 0)
		
		# Check if this hazard should be spawned
		if not spawned_objects.has(hazard_id) and pos_m - player_pos <= spawn_ahead_distance:
			_spawn_hazard(hazard_data, hazard_id)

func _spawn_hazard(hazard_data: Dictionary, hazard_id: String):
	var hazard_type = hazard_data.get("type", "")
	var hazard_scene = HAZARD_SCENES.get(hazard_type)
	
	if not hazard_scene:
		print("Unknown hazard type: ", hazard_type)
		return
	
	var hazard = hazard_scene.instantiate()
	var lane = hazard_data.get("lane", 2)
	var pos_m = hazard_data.get("pos_m", 0)
	var pattern = hazard_data.get("pattern", "static")
	
	# Position hazard
	hazard.position.x = Player.BASE_LANE_X + lane * Player.LANE_WIDTH
	hazard.position.y = -pos_m
	
	# Configure hazard AI if it has the method
	if hazard.has_method("set_ai_pattern"):
		hazard.set_ai_pattern(pattern)
	
	# Apply difficulty scaling
	if hazard.has_method("apply_difficulty"):
		var difficulty_mult = GameState.get_hazard_density()
		hazard.apply_difficulty(difficulty_mult)
	
	get_parent().add_child(hazard)
	spawned_objects[hazard_id] = hazard
	hazard_spawned.emit(hazard)
	
	# Clean up hazard when it's far behind player
	hazard.tree_exited.connect(_on_hazard_cleaned_up.bind(hazard_id))

func _on_hazard_cleaned_up(hazard_id: String):
	spawned_objects.erase(hazard_id)

func cleanup_distant_objects():
	if not player_reference:
		return
	
	var player_pos = abs(player_reference.position.y)
	var cleanup_distance = 200.0  # Distance behind player to cleanup
	
	for hazard_id in spawned_objects.keys():
		var hazard = spawned_objects[hazard_id]
		if is_instance_valid(hazard):
			var hazard_pos = abs(hazard.position.y)
			if hazard_pos - player_pos > cleanup_distance:
				hazard.queue_free()
				spawned_objects.erase(hazard_id)

func get_spawn_seed() -> int:
	return level_data.get("seed", 42)