extends Control

@onready var cash_label = $TopPanel/CashLabel
@onready var score_label = $TopPanel/ScoreLabel
@onready var day_label = $TopPanel/DayLabel
@onready var difficulty_label = $TopPanel/DifficultyLabel
@onready var orders_list = $OrdersPanel/OrdersList
@onready var minimap_strip = $MinimapPanel/MinimapStrip
@onready var photo_hint = $PhotoHint

var active_order_displays: Array = []

func _ready():
	# Connect to GameState signals
	GameState.day_completed.connect(_on_day_completed)
	GameState.difficulty_changed.connect(_on_difficulty_changed)
	GameState.tone_changed.connect(_on_tone_changed)
	
	# Connect to OrderSystem signals
	OrderSystem.order_created.connect(_on_order_created)
	OrderSystem.order_picked_up.connect(_on_order_picked_up)
	OrderSystem.order_delivered.connect(_on_order_delivered)
	OrderSystem.order_failed.connect(_on_order_failed)
	
	# Connect to PhotoSystem signals
	PhotoSystem.photo_modal_opened.connect(_on_photo_modal_opened)
	PhotoSystem.photo_modal_closed.connect(_on_photo_modal_closed)
	
	# Initialize display
	_update_display()

func _process(delta):
	_update_display()
	_update_minimap()

func _update_display():
	var player = get_tree().get_first_node_in_group("player")
	
	# Update papers count
	if cash_label and player:
		cash_label.text = "PAPERS: " + str(player.papers_count)
	
	# Update score
	if score_label and player:
		score_label.text = "SCORE: " + str(player.score)
	
	# Update day
	if day_label:
		day_label.text = "Day " + str(GameState.current_day)
	
	# Update difficulty
	if difficulty_label:
		var diff_text = ""
		match GameState.difficulty:
			GameState.Difficulty.EASY:
				diff_text = "Easy Street"
			GameState.Difficulty.MIDDLE:
				diff_text = "Middle Road"
			GameState.Difficulty.HARD:
				diff_text = "Hard Way"
		difficulty_label.text = diff_text

func _update_minimap():
	if not minimap_strip:
		return
	
	# Clear previous minimap items
	for child in minimap_strip.get_children():
		child.queue_free()
	
	# Get player position for minimap reference
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return
	
	var player_progress = abs(player.position.y) / GameState.current_level_data.get("length_m", 600.0)
	player_progress = clamp(player_progress, 0.0, 1.0)
	
	# Draw minimap strip (simple progress bar style)
	var minimap_bg = ColorRect.new()
	minimap_bg.color = Color.DARK_GRAY
	minimap_bg.size = minimap_strip.size
	minimap_strip.add_child(minimap_bg)
	
	# Draw player position
	var player_indicator = ColorRect.new()
	player_indicator.color = Color.GREEN
	player_indicator.size = Vector2(4, minimap_strip.size.y)
	player_indicator.position.x = player_progress * (minimap_strip.size.x - 4)
	minimap_strip.add_child(player_indicator)
	
	# Draw vendors and addresses on minimap
	_draw_minimap_points()

func _draw_minimap_points():
	var level_length = GameState.current_level_data.get("length_m", 600.0)
	
	# Draw vendors
	var vendors = GameState.current_level_data.get("vendors", [])
	for vendor in vendors:
		var vendor_pos = vendor.get("pos_m", 0) / level_length
		var vendor_dot = ColorRect.new()
		vendor_dot.color = Color.ORANGE
		vendor_dot.size = Vector2(3, 6)
		vendor_dot.position = Vector2(vendor_pos * (minimap_strip.size.x - 3), minimap_strip.size.y * 0.2)
		minimap_strip.add_child(vendor_dot)
	
	# Draw delivery addresses
	var addresses = GameState.current_level_data.get("addresses", [])
	for address in addresses:
		var addr_pos = address.get("pos_m", 0) / level_length
		var addr_dot = ColorRect.new()
		addr_dot.color = Color.BLUE if address.get("subscriber", false) else Color.LIGHT_BLUE
		addr_dot.size = Vector2(3, 6)
		addr_dot.position = Vector2(addr_pos * (minimap_strip.size.x - 3), minimap_strip.size.y * 0.7)
		minimap_strip.add_child(addr_dot)

func _on_order_created(order):
	_update_orders_display()

func _on_order_picked_up(order):
	_update_orders_display()
	
	# Show photo hint if order requires photo
	if order.requires_photo and photo_hint:
		photo_hint.visible = true
		var tween = create_tween()
		tween.tween_property(photo_hint, "modulate", Color.TRANSPARENT, 0.5)
		tween.tween_interval(2.0)
		tween.tween_property(photo_hint, "modulate", Color.WHITE, 0.5)
		tween.tween_interval(1.0)
		tween.tween_callback(func(): photo_hint.visible = false)

func _on_order_delivered(order, on_time: bool, photo_score: float):
	_update_orders_display()
	_show_delivery_feedback(order, on_time, photo_score)

func _on_order_failed(order, reason: String):
	_update_orders_display()
	_show_failure_feedback(reason)

func _update_orders_display():
	# Clear existing order displays
	for child in orders_list.get_children():
		child.queue_free()
	active_order_displays.clear()
	
	# Add current active orders
	var active_orders = OrderSystem.get_active_orders()
	for order in active_orders:
		if order.is_picked_up:
			var order_display = _create_order_display(order)
			orders_list.add_child(order_display)
			active_order_displays.append(order_display)

func _create_order_display(order) -> Control:
	var container = HBoxContainer.new()
	
	# Order type icon (colored rectangle for now)
	var type_icon = ColorRect.new()
	type_icon.size = Vector2(20, 20)
	match order.gig_type:
		"food":
			type_icon.color = Color.ORANGE
		"groceries":
			type_icon.color = Color.GREEN
		"pharmacy":
			type_icon.color = Color.BLUE
	container.add_child(type_icon)
	
	# Order info
	var info_label = Label.new()
	info_label.text = order.gig_type.capitalize() + " → " + str(order.address)
	if order.requires_photo:
		info_label.text += " 📷"
	container.add_child(info_label)
	
	# Timer bar
	var timer_bar = ProgressBar.new()
	timer_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	timer_bar.max_value = 1.0
	container.add_child(timer_bar)
	
	# Update timer bar in process
	timer_bar.set_meta("order", order)
	
	return container

func _process_order_timers():
	for display in active_order_displays:
		var timer_bar = display.get_child(2) as ProgressBar
		if timer_bar and timer_bar.has_meta("order"):
			var order = timer_bar.get_meta("order")
			var current_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
			var time_left = order.deadline - current_time
			var total_time = order.deadline - order.pickup_time
			
			if total_time > 0:
				var progress = clamp(time_left / total_time, 0.0, 1.0)
				timer_bar.value = progress
				
				# Color code based on urgency
				if progress > 0.6:
					timer_bar.modulate = Color.GREEN
				elif progress > 0.3:
					timer_bar.modulate = Color.YELLOW
				else:
					timer_bar.modulate = Color.RED

func _show_delivery_feedback(order, on_time: bool, photo_score: float):
	var feedback_text = ""
	var feedback_color = Color.WHITE
	
	if on_time:
		feedback_text = "Delivered on time!"
		feedback_color = Color.GREEN
		if photo_score > 0.7:
			feedback_text += " Great photo!"
	else:
		feedback_text = "Delivered late..."
		feedback_color = Color.ORANGE
	
	_show_popup_message(feedback_text, feedback_color)

func _show_failure_feedback(reason: String):
	var feedback_text = ""
	match reason:
		"expired":
			feedback_text = "Order expired!"
		"wrong_address":
			feedback_text = "Wrong address!"
		_:
			feedback_text = "Order failed!"
	
	_show_popup_message(feedback_text, Color.RED)

func _show_popup_message(text: String, color: Color):
	var popup = Label.new()
	popup.text = text
	popup.modulate = color
	popup.theme_override_font_sizes.font_size = 20
	popup.position = Vector2(size.x * 0.5 - 100, size.y * 0.3)
	add_child(popup)
	
	var tween = create_tween()
	tween.parallel().tween_property(popup, "position", popup.position + Vector2(0, -50), 2.0)
	tween.parallel().tween_property(popup, "modulate", Color.TRANSPARENT, 2.0)
	tween.tween_callback(popup.queue_free)

func _on_photo_modal_opened():
	# Dim HUD while photo modal is open
	modulate = Color(1, 1, 1, 0.3)

func _on_photo_modal_closed():
	# Restore HUD visibility
	modulate = Color.WHITE

func _on_day_completed(cash_earned: int):
	visible = false

func _on_difficulty_changed(level: String):
	_update_display()

func _on_tone_changed(is_family_friendly: bool):
	# Could adjust UI text based on family mode
	pass