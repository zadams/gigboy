extends Node2D

@onready var tilemap = $TileMap
@onready var player = $Player
@onready var spawner = $Spawner
@onready var vendors_node = $Vendors
@onready var hazards_node = $Hazards
@onready var npcs_node = $NPCs
@onready var orders_node = $Orders

var current_level_data: Dictionary = {}

func _ready():
	if spawner:
		spawner.vendor_spawned.connect(_on_vendor_spawned)
		spawner.hazard_spawned.connect(_on_hazard_spawned)

func load_level(level_data: Dictionary):
	current_level_data = level_data
	
	# Initialize spawner with level data
	if spawner:
		spawner.initialize_level(level_data)
	
	# Setup tilemap based on tileset
	setup_tilemap(level_data.get("tileset", "suburb_a"))

func setup_tilemap(tileset_name: String):
	# This would load the appropriate tileset and create the street layout
	# For now, create a simple placeholder street
	_create_placeholder_street()

func _create_placeholder_street():
	# Create a simple 5-lane street using built-in colors as placeholders
	# Each lane is 64 pixels wide
	var street_length = current_level_data.get("length_m", 600)
	var lane_count = current_level_data.get("lanes", 5)
	
	# This is a placeholder - in a real implementation, you'd use proper tiles
	print("Creating street: ", lane_count, " lanes, ", street_length, "m long")

func _on_vendor_spawned(vendor: Node2D):
	# Move vendor to vendors node for organization
	if vendor.get_parent() != vendors_node:
		vendor.reparent(vendors_node)

func _on_hazard_spawned(hazard: Node2D):
	# Move hazard to appropriate container based on type
	var target_node = hazards_node
	
	# Check if it's an NPC type hazard
	if hazard.get_script() and hazard.get_script().get_path().contains("NPC"):
		target_node = npcs_node
	
	if hazard.get_parent() != target_node:
		hazard.reparent(target_node)

func get_lane_x_position(lane: int) -> float:
	return Player.BASE_LANE_X + lane * Player.LANE_WIDTH

func _physics_process(delta):
	# Cleanup distant objects periodically
	if spawner:
		spawner.cleanup_distant_objects()