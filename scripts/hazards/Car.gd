extends CharacterBody2D

@onready var hazard_ai = $HazardAI
@onready var sprite = $Sprite2D

var car_types = ["sedan", "truck", "van"]
var current_type: String = "sedan"

func _ready():
	current_type = car_types[randi() % car_types.size()]
	_setup_car_appearance()
	
	# Connect AI signals
	if hazard_ai:
		hazard_ai.player_collision.connect(_on_player_collision)

func _setup_car_appearance():
	if not sprite:
		return
	
	match current_type:
		"sedan":
			sprite.modulate = Color(0.8, 0.2, 0.2, 1)  # Red
			sprite.scale = Vector2(4, 2)
		"truck":
			sprite.modulate = Color(0.3, 0.3, 0.8, 1)  # Blue
			sprite.scale = Vector2(6, 3)
		"van":
			sprite.modulate = Color(0.6, 0.6, 0.6, 1)  # Gray
			sprite.scale = Vector2(5, 2.5)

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
	
	# Visual feedback for collision
	_show_collision_effect()

func _show_collision_effect():
	if sprite:
		# Flash white briefly
		var original_color = sprite.modulate
		sprite.modulate = Color.WHITE
		
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", original_color, 0.3)

func on_collision_with_player(player: Player):
	_handle_collision_with_player(player)

func _on_player_collision(hazard: Node2D, player: Player):
	# Additional car-specific collision behavior
	print("Car collision with player!")
	
	# Cars might honk or show anger
	_play_honk_sound()

func _play_honk_sound():
	# Placeholder for sound effect
	print("HONK HONK!")