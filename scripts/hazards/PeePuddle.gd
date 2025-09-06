extends StaticBody2D

@onready var sprite = $Sprite2D
@onready var lifetime_timer = $LifetimeTimer

var slip_duration: float = 1.0
var is_slippery: bool = true

func _ready():
	# Puddle appearance
	if sprite:
		sprite.modulate = Color(1, 1, 0.3, 0.6)  # Yellow, semi-transparent
	
	# Animate appearance
	_animate_spawn()

func _animate_spawn():
	if sprite:
		sprite.scale = Vector2.ZERO
		var tween = create_tween()
		tween.tween_property(sprite, "scale", Vector2(2.5, 1.5), 0.5)
		tween.tween_property(sprite, "modulate:a", 0.7, 0.2)

func _on_area_2d_body_entered(body):
	if body.is_in_group("player") and is_slippery:
		_cause_slip(body)

func _cause_slip(player: Player):
	if not player:
		return
	
	# Stun the player (slip effect)
	player.stun(slip_duration)
	
	# Visual feedback
	_show_slip_effect()
	
	# Sound effect placeholder
	print("*SLIP!*")

func _show_slip_effect():
	if sprite:
		# Flash the puddle
		var original_color = sprite.modulate
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", Color.CYAN, 0.1)
		tween.tween_property(sprite, "modulate", original_color, 0.1)
		tween.set_loops(3)
	
	# Create slip text effect
	var slip_label = Label.new()
	slip_label.text = "SLIP!"
	slip_label.modulate = Color.RED
	slip_label.position = Vector2(-20, -40)
	add_child(slip_label)
	
	var label_tween = create_tween()
	label_tween.parallel().tween_property(slip_label, "position", slip_label.position + Vector2(0, -30), 1.5)
	label_tween.parallel().tween_property(slip_label, "modulate", Color.TRANSPARENT, 1.5)
	label_tween.tween_callback(slip_label.queue_free)

func _on_lifetime_timer_timeout():
	# Puddle dries up
	_dry_up()

func _dry_up():
	is_slippery = false
	
	if sprite:
		# Fade out
		var tween = create_tween()
		tween.parallel().tween_property(sprite, "modulate:a", 0.0, 2.0)
		tween.parallel().tween_property(sprite, "scale", Vector2(3, 2), 2.0)
		tween.tween_callback(queue_free)

func on_collision_with_player(player: Player):
	_cause_slip(player)