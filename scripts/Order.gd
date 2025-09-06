extends Node2D

@onready var sprite = $Sprite2D
@onready var label = $Label
@onready var timer_bar = $TimerBar

var order_data
var is_floating: bool = false

func _ready():
	# Start floating animation
	_start_floating_animation()

func setup_order(data):
	order_data = data
	
	if label:
		# Show gig type and address
		label.text = data.gig_type.substr(0, 1).to_upper() + str(data.address)
	
	if sprite:
		# Color code by gig type
		match data.gig_type:
			"food":
				sprite.modulate = Color(1.0, 0.8, 0.4, 0.9)
			"groceries":
				sprite.modulate = Color(0.4, 1.0, 0.4, 0.9)
			"pharmacy":
				sprite.modulate = Color(0.4, 0.8, 1.0, 0.9)

func _physics_process(delta):
	if order_data:
		_update_timer_display()

func _update_timer_display():
	if not timer_bar or not order_data:
		return
	
	var current_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
	var time_left = order_data.deadline - current_time
	var total_time = order_data.deadline - order_data.pickup_time
	
	if total_time > 0:
		var progress = clamp(time_left / total_time, 0.0, 1.0)
		timer_bar.value = progress
		
		# Color code the timer bar
		if progress > 0.6:
			timer_bar.modulate = Color.GREEN
		elif progress > 0.3:
			timer_bar.modulate = Color.YELLOW
		else:
			timer_bar.modulate = Color.RED

func _start_floating_animation():
	is_floating = true
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "position:y", position.y - 10, 1.0)
	tween.tween_property(self, "position:y", position.y + 10, 1.0)

func pickup():
	# Called when order is picked up
	is_floating = false
	
	# Fade out and remove
	var tween = create_tween()
	tween.parallel().tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	tween.parallel().tween_property(self, "scale", Vector2.ZERO, 0.5)
	tween.tween_callback(queue_free)

func get_gig_type() -> String:
	return order_data.gig_type if order_data else "unknown"

func get_address() -> int:
	return order_data.address if order_data else 0

func requires_photo() -> bool:
	return order_data.requires_photo if order_data else false