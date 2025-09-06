extends CharacterBody2D

@onready var hazard_ai = $HazardAI
@onready var sprite = $Sprite2D

var pedestrian_types = ["walker", "jogger", "phone_user"]
var current_type: String = "walker"
var complaint_phrases = ["Hey!", "Watch it!", "Rude!", "Ow!"]

func _ready():
	current_type = pedestrian_types[randi() % pedestrian_types.size()]
	_setup_pedestrian_appearance()
	
	# Connect AI signals
	if hazard_ai:
		hazard_ai.player_collision.connect(_on_player_collision)
		hazard_ai.set_ai_pattern("patrol")

func _setup_pedestrian_appearance():
	if not sprite:
		return
	
	match current_type:
		"walker":
			sprite.modulate = Color(0.6, 0.4, 0.8, 1)  # Purple
			hazard_ai.movement_speed = 40.0
		"jogger":
			sprite.modulate = Color(0.2, 0.6, 0.2, 1)  # Green
			hazard_ai.movement_speed = 100.0
			sprite.scale = Vector2(1.0, 2.8)  # Taller/thinner
		"phone_user":
			sprite.modulate = Color(0.8, 0.8, 0.2, 1)  # Yellow
			hazard_ai.movement_speed = 20.0  # Very slow, distracted

func _physics_process(delta):
	# Add walking animation
	if velocity.length() > 10 and sprite:
		var bob_amount = sin(Time.get_time_dict_from_system()["second"] * 8) * 2
		sprite.position.y = bob_amount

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
	
	# Pedestrian specific behavior
	_complain()
	_show_collision_effect()

func _show_collision_effect():
	if sprite:
		# Show anger/surprise
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", Color.RED, 0.2)
		tween.tween_property(sprite, "modulate", _get_original_color(), 0.3)

func _get_original_color() -> Color:
	match current_type:
		"walker":
			return Color(0.6, 0.4, 0.8, 1)
		"jogger":
			return Color(0.2, 0.6, 0.2, 1)
		"phone_user":
			return Color(0.8, 0.8, 0.2, 1)
		_:
			return Color.WHITE

func _complain():
	var phrase = complaint_phrases[randi() % complaint_phrases.size()]
	print(phrase)
	
	# Show complaint as text
	var complaint_label = Label.new()
	complaint_label.text = phrase
	complaint_label.modulate = Color.RED
	complaint_label.position = Vector2(-15, -40)
	add_child(complaint_label)
	
	var tween = create_tween()
	tween.parallel().tween_property(complaint_label, "position", complaint_label.position + Vector2(0, -25), 1.5)
	tween.parallel().tween_property(complaint_label, "modulate", Color.TRANSPARENT, 1.5)
	tween.tween_callback(complaint_label.queue_free)

func on_collision_with_player(player: Player):
	_handle_collision_with_player(player)

func _on_player_collision(hazard: Node2D, player: Player):
	print("Pedestrian collision!")
	
	match current_type:
		"walker":
			# Walker just gets annoyed
			_complain()
		"jogger":
			# Jogger stumbles but recovers quickly
			_stumble()
		"phone_user":
			# Phone user is very confused
			_confused_reaction()

func _stumble():
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "rotation", deg_to_rad(15), 0.3)
		tween.tween_property(sprite, "rotation", deg_to_rad(-10), 0.2)
		tween.tween_property(sprite, "rotation", 0, 0.2)

func _confused_reaction():
	_complain()
	
	# Look around confused
	if sprite:
		var tween = create_tween()
		tween.set_loops(3)
		tween.tween_property(sprite, "rotation", deg_to_rad(30), 0.3)
		tween.tween_property(sprite, "rotation", deg_to_rad(-30), 0.3)
		tween.tween_callback(func(): sprite.rotation = 0)
