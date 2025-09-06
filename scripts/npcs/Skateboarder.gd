extends CharacterBody2D

@onready var hazard_ai = $HazardAI
@onready var sprite = $Sprite2D

var trick_phrases = ["Gnarly!", "Radical!", "Cowabunga!", "Tubular!"]
var is_doing_tricks: bool = false

func _ready():
	# Skateboarder appearance
	if sprite:
		sprite.modulate = Color(0.2, 0.8, 0.6, 1)  # Teal
	
	# Connect AI signals
	if hazard_ai:
		hazard_ai.player_collision.connect(_on_player_collision)
		# Set to pass_by pattern by default
		hazard_ai.set_ai_pattern("pass_by")
	
	# Randomly do tricks while moving
	_start_trick_timer()

func _physics_process(delta):
	# Add some visual flair while moving
	if velocity.length() > 50 and sprite:
		sprite.rotation = sin(Time.get_time_dict_from_system()["second"] * 10) * 0.1

func set_ai_pattern(pattern: String):
	if hazard_ai:
		hazard_ai.set_ai_pattern(pattern)

func apply_difficulty(multiplier: float):
	if hazard_ai:
		hazard_ai.apply_difficulty(multiplier)

func _on_area_2d_body_entered(body):
	if body.is_in_group("player"):
		_handle_collision_with_player(body)

func _handle_collision_with_player(player: Player):
	if hazard_ai:
		hazard_ai.on_collision_with_player(player)
	
	# Skateboarder specific behavior
	_shout_phrase()
	_show_collision_effect()

func _show_collision_effect():
	if sprite:
		# Spin dramatically
		var tween = create_tween()
		tween.tween_property(sprite, "rotation", sprite.rotation + PI * 2, 0.5)
		tween.tween_callback(func(): sprite.rotation = 0)

func _shout_phrase():
	var phrase = trick_phrases[randi() % trick_phrases.size()]
	print(phrase)
	
	# Show phrase as text
	var phrase_label = Label.new()
	phrase_label.text = phrase
	phrase_label.modulate = Color.CYAN
	phrase_label.position = Vector2(-30, -50)
	add_child(phrase_label)
	
	var tween = create_tween()
	tween.parallel().tween_property(phrase_label, "position", phrase_label.position + Vector2(0, -20), 1.0)
	tween.parallel().tween_property(phrase_label, "modulate", Color.TRANSPARENT, 1.0)
	tween.tween_callback(phrase_label.queue_free)

func _start_trick_timer():
	# Randomly do tricks
	var timer = Timer.new()
	timer.wait_time = randf_range(2.0, 5.0)
	timer.timeout.connect(_do_random_trick)
	add_child(timer)
	timer.start()

func _do_random_trick():
	if is_doing_tricks:
		return
	
	is_doing_tricks = true
	
	# Random trick animation
	if sprite:
		var trick_type = randi() % 3
		var tween = create_tween()
		
		match trick_type:
			0: # Spin
				tween.tween_property(sprite, "rotation", PI * 2, 0.8)
			1: # Flip
				tween.tween_property(sprite, "scale:y", -3, 0.4)
				tween.tween_property(sprite, "scale:y", 3, 0.4)
			2: # Jump
				tween.tween_property(sprite, "position:y", sprite.position.y - 30, 0.4)
				tween.tween_property(sprite, "position:y", sprite.position.y, 0.4)
		
		tween.tween_callback(_finish_trick)

func _finish_trick():
	is_doing_tricks = false
	if sprite:
		sprite.rotation = 0
		sprite.scale = Vector2(1.5, 3)
		sprite.position = Vector2.ZERO
	
	# Start next trick timer
	_start_trick_timer()

func on_collision_with_player(player: Player):
	_handle_collision_with_player(player)

func _on_player_collision(hazard: Node2D, player: Player):
	print("Skateboarder collision!")
	
	# Skateboarder might fall off board
	_fall_off_board()

func _fall_off_board():
	_shout_phrase()
	
	if sprite:
		# Dramatic fall animation
		var tween = create_tween()
		tween.parallel().tween_property(sprite, "rotation", PI, 0.6)
		tween.parallel().tween_property(sprite, "position:y", 20, 0.6)
		tween.tween_interval(1.0)
		tween.parallel().tween_property(sprite, "rotation", 0, 0.4)
		tween.parallel().tween_property(sprite, "position:y", 0, 0.4)
