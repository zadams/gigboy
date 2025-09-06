extends Node

signal photo_captured(image: ImageTexture, score: float)
signal photo_submitted(final_score: float)
signal photo_modal_opened()
signal photo_modal_closed()

var is_photo_modal_open: bool = false
var current_capture: ImageTexture
var current_score: float = 0.0
var viewport_capture: ViewportTexture

func _ready():
	# Connect to GameState for photo mode transitions
	pass

func open_photo_modal() -> void:
	if is_photo_modal_open:
		return
	
	is_photo_modal_open = true
	GameState.enter_photo_mode()
	
	# Get reference to photo modal UI
	var photo_modal = get_tree().get_first_node_in_group("photo_modal")
	if photo_modal and photo_modal.has_method("show_modal"):
		photo_modal.show_modal()
	
	photo_modal_opened.emit()

func capture_photo() -> float:
	if not is_photo_modal_open:
		return 0.0
	
	# Capture the current viewport
	var viewport = get_viewport()
	var image = viewport.get_texture().get_image()
	
	# Create texture from image
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	current_capture = texture
	
	# Calculate photo quality score
	current_score = _calculate_photo_quality()
	
	photo_captured.emit(current_capture, current_score)
	return current_score

func submit_photo() -> void:
	if not is_photo_modal_open or not current_capture:
		return
	
	# Close modal
	close_photo_modal()
	
	# Submit the photo with final score
	photo_submitted.emit(current_score)
	
	# If there's an active delivery order that requires photo, update it
	_update_photo_delivery()

func retake_photo() -> void:
	if not is_photo_modal_open:
		return
	
	# Clear current capture
	current_capture = null
	current_score = 0.0
	
	# Keep modal open for new photo

func close_photo_modal() -> void:
	if not is_photo_modal_open:
		return
	
	is_photo_modal_open = false
	GameState.exit_photo_mode()
	
	# Hide photo modal UI
	var photo_modal = get_tree().get_first_node_in_group("photo_modal")
	if photo_modal and photo_modal.has_method("hide_modal"):
		photo_modal.hide_modal()
	
	photo_modal_closed.emit()

func _calculate_photo_quality() -> float:
	# This is a placeholder photo quality algorithm
	# In a real implementation, this would analyze:
	# - Target visibility (is the delivery location in frame?)
	# - Image composition (centered, not too much sky/ground)
	# - Blur detection (is the image sharp enough?)
	# - Lighting conditions
	
	var base_score = 0.7  # Base score
	
	# Add some randomness for now (will be replaced with actual analysis)
	var random_factor = (randf() - 0.5) * 0.4  # ±0.2
	var final_score = base_score + random_factor
	
	# Clamp between 0 and 1
	return clamp(final_score, 0.0, 1.0)

func _update_photo_delivery():
	# Find the current order being delivered that requires photo
	var active_orders = OrderSystem.get_active_orders()
	var player = get_tree().get_first_node_in_group("player")
	
	if not player:
		return
	
	# Check if player is near a delivery address with photo requirement
	for order in active_orders:
		if order.requires_photo and order.is_picked_up and not order.is_delivered:
			# Check if player is near the delivery address
			if _is_player_near_address(player, order.address):
				# Deliver the order with the photo score
				OrderSystem.deliver_order(order, current_score)
				break

func _is_player_near_address(player: Node2D, address: int) -> bool:
	# This is a placeholder - should check if player is actually near the specified address
	# Would need to cross-reference with level data to find address position
	return true  # For now, assume player is always "near enough"

func get_quality_description(score: float) -> String:
	if score >= 0.8:
		return "Excellent photo!"
	elif score >= 0.6:
		return "Good photo"
	elif score >= 0.4:
		return "Okay photo"
	elif score >= 0.2:
		return "Poor photo"
	else:
		return "Bad photo"

func get_quality_color(score: float) -> Color:
	if score >= 0.8:
		return Color.GREEN
	elif score >= 0.6:
		return Color.YELLOW
	elif score >= 0.4:
		return Color.ORANGE
	else:
		return Color.RED