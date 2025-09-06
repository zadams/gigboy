extends StaticBody2D

@export var vendor_id: String = ""
@export var gig_types: Array[String] = ["food"]
@export var is_active: bool = true

@onready var label = $Label
@onready var sprite = $Sprite2D

var available_orders: Array = []
var vendor_data: Dictionary = {}

func _ready():
	# Connect to OrderSystem signals
	OrderSystem.order_created.connect(_on_order_created)

func setup_vendor(data: Dictionary):
	vendor_data = data
	vendor_id = data.get("id", "unknown")
	gig_types = data.get("gig_types", ["food"])
	
	# Update visual appearance based on vendor type
	_update_appearance()
	
	# Generate initial orders
	_generate_orders()

func _update_appearance():
	if label:
		label.text = vendor_id.to_upper()
	
	if sprite:
		# Color code vendors by primary type
		match gig_types[0]:
			"food":
				sprite.modulate = Color.ORANGE
			"groceries":
				sprite.modulate = Color.GREEN
			"pharmacy":
				sprite.modulate = Color.BLUE
			_:
				sprite.modulate = Color.GRAY

func _generate_orders():
	if not is_active:
		return
	
	# Generate 1-2 orders for this vendor
	var num_orders = randi_range(1, 2)
	
	for i in range(num_orders):
		var random_address = _get_random_address()
		var random_gig_type = gig_types[randi() % gig_types.size()]
		
		var order = OrderSystem.create_order(vendor_id, random_address, random_gig_type)
		available_orders.append(order)

func _get_random_address() -> int:
	# Get a random address from the current level
	var addresses = GameState.current_level_data.get("addresses", [])
	if addresses.is_empty():
		return 100 + randi() % 100  # Fallback random address
	
	var address_data = addresses[randi() % addresses.size()]
	return address_data.get("num", 100)

func _on_area_2d_body_entered(body):
	if body.is_in_group("player") and body.has_method("pickup_order"):
		_handle_pickup(body)

func _handle_pickup(player: Player):
	if available_orders.is_empty():
		return
	
	# Try to give player an order
	var order = available_orders[0]
	if player.pickup_order(order):
		available_orders.erase(order)
		OrderSystem.pickup_order(order)
		
		# Visual feedback
		_show_pickup_feedback()
		
		# Generate new order after a delay
		get_tree().create_timer(5.0).timeout.connect(_generate_single_order)

func _show_pickup_feedback():
	# Simple visual feedback - flash the vendor
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", Color.WHITE, 0.2)
		tween.tween_property(sprite, "modulate", _get_vendor_color(), 0.2)

func _get_vendor_color() -> Color:
	match gig_types[0]:
		"food":
			return Color.ORANGE
		"groceries":
			return Color.GREEN
		"pharmacy":
			return Color.BLUE
		_:
			return Color.GRAY

func _generate_single_order():
	if not is_active or available_orders.size() >= 3:
		return
	
	var random_address = _get_random_address()
	var random_gig_type = gig_types[randi() % gig_types.size()]
	
	var order = OrderSystem.create_order(vendor_id, random_address, random_gig_type)
	available_orders.append(order)

func _on_order_created(order):
	# Visual indicator that this vendor has orders available
	if order.vendor_id == vendor_id and sprite:
		sprite.scale = Vector2(3.2, 3.2)  # Slightly bigger
		var tween = create_tween()
		tween.tween_property(sprite, "scale", Vector2(3, 3), 0.3)

func get_order_count() -> int:
	return available_orders.size()

func has_orders() -> bool:
	return available_orders.size() > 0