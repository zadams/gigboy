extends CharacterBody2D

@onready var hazard_ai = $HazardAI
@onready var sprite = $Sprite2D
@onready var pee_timer = $PeeTimer

var is_chasing: bool = false
var bark_timer: float = 0.0
var pee_puddle_scene = preload("res://scenes/Hazard/PeePuddle.tscn")

func _ready():
	# Westie appearance
	if sprite:
		sprite.modulate = Color(0.9, 0.9, 0.8, 1)  # Off-white
	
	# Connect AI signals
	if hazard_ai:
		hazard_ai.player_collision.connect(_on_player_collision)
		# Set AI to chase pattern
		hazard_ai.set_ai_pattern("chase")

func _physics_process(delta):
	bark_timer -= delta
	
	# Bark periodically while chasing
	if is_chasing and bark_timer <= 0:
		_bark()
		bark_timer = randf_range(1.0, 3.0)

func set_ai_pattern(pattern: String):
	if hazard_ai:
		hazard_ai.set_ai_pattern(pattern)

func apply_difficulty(multiplier: float):
	if hazard_ai:
		hazard_ai.apply_difficulty(multiplier)

func _on_area_2d_body_entered(body):
	if body.is_in_group("player"):
		_start_chase(body)
		_handle_collision_with_player(body)

func _start_chase(player: Player):
	is_chasing = true
	_bark()
	
	# Visual feedback - Westie gets excited
	if sprite:
		var tween = create_tween()
		tween.set_loops(3)
		tween.tween_property(sprite, "scale", Vector2(2.2, 2.2), 0.1)
		tween.tween_property(sprite, "scale", Vector2(2, 2), 0.1)

func _handle_collision_with_player(player: Player):
	if hazard_ai:
		hazard_ai.on_collision_with_player(player)
	
	# Westie-specific behavior
	_bark()
	_show_collision_effect()

func _show_collision_effect():
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", Color.YELLOW, 0.2)
		tween.tween_property(sprite, "modulate", Color(0.9, 0.9, 0.8, 1), 0.2)

func _bark():
	print("WOOF WOOF!")
	# Add screen shake or visual feedback
	_create_bark_effect()

func _create_bark_effect():
	# Create a small visual "WOOF" effect
	var bark_label = Label.new()
	bark_label.text = "WOOF!"
	bark_label.modulate = Color.WHITE
	bark_label.position = Vector2(-15, -30)
	add_child(bark_label)
	
	# Animate the bark text
	var tween = create_tween()
	tween.parallel().tween_property(bark_label, "position", bark_label.position + Vector2(0, -20), 1.0)
	tween.parallel().tween_property(bark_label, "modulate", Color.TRANSPARENT, 1.0)
	tween.tween_callback(bark_label.queue_free)

func _on_pee_timer_timeout():
	# Create a pee puddle behind the Westie
	if pee_puddle_scene:
		var puddle = pee_puddle_scene.instantiate()
		get_parent().add_child(puddle)
		puddle.global_position = global_position + Vector2(randf_range(-20, 20), 30)
	
	# Reset timer with random interval
	pee_timer.wait_time = randf_range(8.0, 15.0)
	pee_timer.start()

func on_collision_with_player(player: Player):
	_handle_collision_with_player(player)

func _on_player_collision(hazard: Node2D, player: Player):
	print("Westie caught the player!")
	
	# Stop chasing after successful collision
	is_chasing = false
	
	# Westie does a little victory dance
	if sprite:
		var tween = create_tween()
		tween.set_loops(5)
		tween.tween_property(sprite, "rotation", deg_to_rad(10), 0.1)
		tween.tween_property(sprite, "rotation", deg_to_rad(-10), 0.1)
		tween.tween_callback(func(): sprite.rotation = 0)
