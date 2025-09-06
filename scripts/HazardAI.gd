extends Node
class_name HazardAI

enum AIPattern { STATIC, PASS_BY, CHASE, PATROL, RANDOM_MOVEMENT }
enum AIState { IDLE, MOVING, CHASING, STUNNED, CLEANUP }

signal player_collision(hazard: Node2D, player: Player)
signal hazard_spawned(hazard: Node2D)
signal hazard_destroyed(hazard: Node2D)

@export var ai_pattern: AIPattern = AIPattern.STATIC
@export var movement_speed: float = 100.0
@export var chase_speed: float = 150.0
@export var detection_range: float = 100.0
@export var stun_duration: float = 1.5
@export var damage_to_player: float = 1.0

var current_state: AIState = AIState.IDLE
var target_position: Vector2 = Vector2.ZERO
var movement_timer: float = 0.0
var state_timer: float = 0.0
var player_reference: Player
var parent_hazard: Node2D

var difficulty_multiplier: float = 1.0

func _ready():
	parent_hazard = get_parent()
	player_reference = get_tree().get_first_node_in_group("player")
	
	# Initialize based on pattern
	_initialize_pattern()

func _physics_process(delta):
	state_timer += delta
	movement_timer += delta
	
	match current_state:
		AIState.IDLE:
			_handle_idle_state(delta)
		AIState.MOVING:
			_handle_moving_state(delta)
		AIState.CHASING:
			_handle_chasing_state(delta)
		AIState.STUNNED:
			_handle_stunned_state(delta)
		AIState.CLEANUP:
			_handle_cleanup_state(delta)

func set_ai_pattern(pattern_name: String):
	match pattern_name.to_lower():
		"static":
			ai_pattern = AIPattern.STATIC
		"pass_by":
			ai_pattern = AIPattern.PASS_BY
		"chase":
			ai_pattern = AIPattern.CHASE
		"patrol":
			ai_pattern = AIPattern.PATROL
		"random":
			ai_pattern = AIPattern.RANDOM_MOVEMENT
	
	_initialize_pattern()

func apply_difficulty(multiplier: float):
	difficulty_multiplier = multiplier
	movement_speed *= multiplier
	chase_speed *= multiplier
	detection_range *= multiplier

func _initialize_pattern():
	match ai_pattern:
		AIPattern.STATIC:
			current_state = AIState.IDLE
		AIPattern.PASS_BY:
			current_state = AIState.MOVING
			_set_pass_by_target()
		AIPattern.CHASE:
			current_state = AIState.IDLE
		AIPattern.PATROL:
			current_state = AIState.MOVING
			_set_patrol_target()
		AIPattern.RANDOM_MOVEMENT:
			current_state = AIState.MOVING
			_set_random_target()

func _handle_idle_state(delta):
	match ai_pattern:
		AIPattern.CHASE:
			_check_for_player()
		AIPattern.STATIC:
			# Do nothing, just stay still
			pass

func _handle_moving_state(delta):
	if not parent_hazard:
		return
	
	# Move towards target
	var direction = (target_position - parent_hazard.global_position).normalized()
	var speed = movement_speed * difficulty_multiplier
	
	if parent_hazard.has_method("set_velocity"):
		parent_hazard.velocity = direction * speed
		parent_hazard.move_and_slide()
	else:
		parent_hazard.global_position += direction * speed * delta
	
	# Check if reached target
	if parent_hazard.global_position.distance_to(target_position) < 20.0:
		_handle_target_reached()

func _handle_chasing_state(delta):
	if not player_reference or not parent_hazard:
		current_state = AIState.IDLE
		return
	
	# Chase the player
	target_position = player_reference.global_position
	var direction = (target_position - parent_hazard.global_position).normalized()
	var speed = chase_speed * difficulty_multiplier
	
	if parent_hazard.has_method("set_velocity"):
		parent_hazard.velocity = direction * speed
		parent_hazard.move_and_slide()
	else:
		parent_hazard.global_position += direction * speed * delta
	
	# Check if player is too far away
	var distance = parent_hazard.global_position.distance_to(player_reference.global_position)
	if distance > detection_range * 2:
		current_state = AIState.IDLE

func _handle_stunned_state(delta):
	if state_timer >= stun_duration:
		current_state = AIState.IDLE
		state_timer = 0.0

func _handle_cleanup_state(delta):
	# Fade out and destroy
	if parent_hazard and parent_hazard.has_method("set_modulate"):
		var alpha = 1.0 - (state_timer / 2.0)
		parent_hazard.modulate = Color(1, 1, 1, alpha)
		
		if state_timer >= 2.0:
			parent_hazard.queue_free()

func _check_for_player():
	if not player_reference or not parent_hazard:
		return
	
	var distance = parent_hazard.global_position.distance_to(player_reference.global_position)
	if distance <= detection_range:
		current_state = AIState.CHASING
		state_timer = 0.0

func _set_pass_by_target():
	if not parent_hazard:
		return
	
	# Move across the screen
	var start_x = parent_hazard.global_position.x
	target_position = Vector2(start_x + 400, parent_hazard.global_position.y)

func _set_patrol_target():
	if not parent_hazard:
		return
	
	# Simple back-and-forth patrol
	var patrol_distance = 200.0
	if movement_timer > 3.0:  # Change direction every 3 seconds
		target_position = parent_hazard.global_position + Vector2(randf_range(-patrol_distance, patrol_distance), 0)
		movement_timer = 0.0

func _set_random_target():
	if not parent_hazard:
		return
	
	var random_offset = Vector2(randf_range(-150, 150), randf_range(-100, 100))
	target_position = parent_hazard.global_position + random_offset

func _handle_target_reached():
	match ai_pattern:
		AIPattern.PASS_BY:
			current_state = AIState.CLEANUP
			state_timer = 0.0
		AIPattern.PATROL:
			_set_patrol_target()
		AIPattern.RANDOM_MOVEMENT:
			_set_random_target()

func on_collision_with_player(player: Player):
	if current_state == AIState.STUNNED:
		return
	
	# Stun the player
	player.stun(stun_duration)
	player_collision.emit(parent_hazard, player)
	
	# Some hazards might get stunned after collision
	if ai_pattern == AIPattern.CHASE:
		current_state = AIState.STUNNED
		state_timer = 0.0

func stun_hazard(duration: float):
	current_state = AIState.STUNNED
	state_timer = 0.0
	stun_duration = duration

func destroy_hazard():
	current_state = AIState.CLEANUP
	state_timer = 0.0
	hazard_destroyed.emit(parent_hazard)