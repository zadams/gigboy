extends Node

signal order_created(order)
signal order_picked_up(order)
signal order_delivered(order, on_time: bool, photo_score: float)
signal order_failed(order, reason: String)

class_name OrderClass extends RefCounted:
	var id: String
	var vendor_id: String
	var address: int
	var gig_type: String
	var pickup_time: float
	var deadline: float
	var base_pay: int
	var requires_photo: bool
	var is_delivered: bool = false
	var is_picked_up: bool = false
	
	func _init(p_vendor_id: String, p_address: int, p_gig_type: String):
		id = str(Time.get_unix_time_from_system()) + "_" + str(randi())
		vendor_id = p_vendor_id
		address = p_address
		gig_type = p_gig_type
		pickup_time = 0.0
		deadline = 0.0
		base_pay = GameState.get_base_pay(gig_type)
		requires_photo = _should_require_photo()
	
	func _should_require_photo() -> bool:
		# Pharmacy always requires photo, others random chance
		if gig_type == "pharmacy":
			return true
		return randf() < 0.3  # 30% chance for others

var active_orders: Array = []
var completed_orders: Array = []
var available_vendors: Array = []
var delivery_addresses: Array = []

const ORDER_TIMEOUT_BASE = 180.0  # 3 minutes base time
const ORDER_TIMEOUT_VARIANCE = 60.0  # ±1 minute variance

func _ready():
	# Connect to player signals
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.order_delivered.connect(_on_order_delivered)

func initialize_vendors_and_addresses(level_data: Dictionary):
	available_vendors = level_data.get("vendors", [])
	delivery_addresses = level_data.get("addresses", [])

func create_order(vendor_id: String, address: int, gig_type: String):
	var order = OrderClass.new(vendor_id, address, gig_type)
	
	# Set pickup time and deadline
	order.pickup_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
	order.deadline = order.pickup_time + ORDER_TIMEOUT_BASE + (randf() - 0.5) * ORDER_TIMEOUT_VARIANCE
	
	# Apply difficulty multiplier to pay
	order.base_pay = int(order.base_pay * GameState.get_difficulty_multiplier())
	
	active_orders.append(order)
	order_created.emit(order)
	
	return order

func pickup_order(order) -> bool:
	if not order or order.is_picked_up:
		return false
	
	order.is_picked_up = true
	order.pickup_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
	order_picked_up.emit(order)
	
	return true

func deliver_order(order, photo_score: float = 0.0) -> int:
	if not order or order.is_delivered:
		return 0
	
	order.is_delivered = true
	var current_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
	var on_time = current_time <= order.deadline
	
	# Calculate payment
	var payment = _calculate_payment(order, on_time, photo_score)
	
	# Move to completed orders
	active_orders.erase(order)
	completed_orders.append(order)
	
	# Update game state
	GameState.add_cash(payment)
	
	order_delivered.emit(order, on_time, photo_score)
	
	return payment

func get_active_orders() -> Array:
	return active_orders.duplicate()

func _calculate_payment(order, on_time: bool, photo_score: float) -> int:
	var payment = order.base_pay
	
	# Time bonus/penalty
	if on_time:
		var time_left = order.deadline - (Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0)
		var tip_windows = GameState.economy_data.get("delivery", {}).get("tip_window_bonus_s", [10, 6, 3])
		
		if time_left >= tip_windows[0]:
			payment += 3  # Best tip
		elif time_left >= tip_windows[1]:
			payment += 2  # Good tip
		elif time_left >= tip_windows[2]:
			payment += 1  # Small tip
	else:
		var late_penalty = GameState.economy_data.get("delivery", {}).get("late_penalty", 4)
		payment -= late_penalty
	
	# Photo bonus/penalty
	if order.requires_photo:
		var photo_ok_bonus = GameState.economy_data.get("delivery", {}).get("photo_ok_bonus", 2)
		var photo_bad_penalty = GameState.economy_data.get("delivery", {}).get("photo_bad_penalty", 2)
		
		if photo_score >= 0.7:  # Good photo
			payment += photo_ok_bonus
		elif photo_score < 0.3:  # Bad photo
			payment -= photo_bad_penalty
	
	return max(1, payment)  # Minimum 1 cash

func _on_order_delivered(order, success: bool):
	if success:
		var photo_score = 1.0  # Default for throw delivery
		# If this was a photo delivery, get actual score from PhotoSystem
		if order.requires_photo:
			photo_score = 0.5  # Placeholder - will be set by photo system
		
		deliver_order(order, photo_score)
	else:
		# Failed delivery
		var wrong_penalty = GameState.economy_data.get("delivery", {}).get("wrong_address_penalty", 6)
		GameState.subtract_cash(wrong_penalty)
		order_failed.emit(order, "wrong_address")

func generate_random_orders():
	# Generate 1-3 random orders from available vendors
	var num_orders = randi_range(1, 3)
	
	for i in range(num_orders):
		if available_vendors.is_empty() or delivery_addresses.is_empty():
			continue
		
		var vendor = available_vendors[randi() % available_vendors.size()]
		var address_data = delivery_addresses[randi() % delivery_addresses.size()]
		var gig_types = vendor.get("gig_types", ["food"])
		var gig_type = gig_types[randi() % gig_types.size()]
		
		create_order(vendor.get("id", "unknown"), address_data.get("num", 100), gig_type)

func check_expired_orders():
	var current_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
	
	for order in active_orders.duplicate():
		if current_time > order.deadline and not order.is_delivered:
			# Order expired
			active_orders.erase(order)
			order_failed.emit(order, "expired")

func _physics_process(delta):
	check_expired_orders()