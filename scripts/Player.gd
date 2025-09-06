extends CharacterBody2D
class_name Player

signal crashed(hazard: Node2D)
signal order_delivered(order, success: bool)
signal photo_taken(quality_score: float)

@export var speed: float = 200.0
@export var lane_switch_speed: float = 400.0
@export var max_speed: float = 300.0
@export var acceleration: float = 600.0
@export var friction: float = 400.0

var current_lane: int = 1  # Start in middle lane (0-indexed, so lane 1 of 3)
var target_lane: int = 1
var is_stunned: bool = false
var stun_timer: float = 0.0
var carried_orders: Array = []
var papers_count: int = 20
var score: int = 0

const MAX_LANES = 3
const LANE_WIDTH = 40.0  # pixels between lane centers  
const BASE_LANE_X = 360.0  # X position of lane 0 (left side of road)

@onready var sprite = $PlayerBody
@onready var collision_shape = $CollisionShape2D
@onready var stun_timer_node = $StunTimer

func _ready():
	position.x = BASE_LANE_X + current_lane * LANE_WIDTH
	target_lane = current_lane
	
	if stun_timer_node and not stun_timer_node.timeout.is_connected(_on_stun_timeout):
		stun_timer_node.timeout.connect(_on_stun_timeout)

func _physics_process(delta):
	handle_input()
	update_movement(delta)
	update_lane_position(delta)
	
	if is_stunned:
		stun_timer -= delta
		if stun_timer <= 0:
			_unstun()

func handle_input():
	if is_stunned or GameState.current_phase == GameState.GamePhase.PHOTO_MODE:
		return
	
	if Input.is_action_just_pressed("ui_left"):
		move_to_lane(current_lane - 1)
	elif Input.is_action_just_pressed("ui_right"):
		move_to_lane(current_lane + 1)
	
	if Input.is_action_just_pressed("throw_order") and papers_count > 0:
		throw_paper()
	
	if Input.is_action_just_pressed("take_photo"):
		take_photo()

func update_movement(delta):
	if is_stunned:
		velocity.y = 0
		return
	
	# Handle acceleration/braking
	if Input.is_action_pressed("ui_up"):
		velocity.y = move_toward(velocity.y, -max_speed, acceleration * delta)
	elif Input.is_action_pressed("brake"):
		velocity.y = move_toward(velocity.y, 0, friction * 2 * delta)
	else:
		# Natural deceleration
		velocity.y = move_toward(velocity.y, -speed, friction * delta)
	
	move_and_slide()

func update_lane_position(delta):
	var target_x = BASE_LANE_X + target_lane * LANE_WIDTH
	position.x = move_toward(position.x, target_x, lane_switch_speed * delta)
	
	# Update current_lane when we're close enough to target
	if abs(position.x - target_x) < 5.0:
		current_lane = target_lane

func move_to_lane(lane: int) -> void:
	if is_stunned:
		return
	
	target_lane = clamp(lane, 0, MAX_LANES - 1)

func accelerate() -> void:
	if is_stunned:
		return
	velocity.y = move_toward(velocity.y, -max_speed, acceleration * get_physics_process_delta_time())

func brake() -> void:
	if is_stunned:
		return
	velocity.y = move_toward(velocity.y, 0, friction * 2 * get_physics_process_delta_time())

func throw_order(order) -> void:
	if not order or carried_orders.is_empty():
		return
	
	carried_orders.erase(order)
	
	# Calculate delivery success based on proximity to correct address
	var success = _check_delivery_accuracy(order)
	order_delivered.emit(order, success)

func take_photo() -> void:
	if GameState.current_phase == GameState.GamePhase.PLAYING:
		GameState.enter_photo_mode()
		PhotoSystem.open_photo_modal()

func stun(duration: float) -> void:
	is_stunned = true
	stun_timer = duration
	velocity = Vector2.ZERO
	
	# Visual feedback
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", Color.RED, 0.1)
		tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)
		tween.set_loops(int(duration * 5))

func _unstun() -> void:
	is_stunned = false
	stun_timer = 0.0

func _on_stun_timeout():
	_unstun()

func pickup_order(order) -> bool:
	if carried_orders.size() < 3:  # Max 3 orders
		carried_orders.append(order)
		return true
	return false

func throw_paper():
	if papers_count <= 0:
		return
	
	papers_count -= 1
	
	# Load paper scene
	var paper_scene = preload("res://scenes/Paper.tscn")
	var paper = paper_scene.instantiate()
	
	# Add paper to the scene
	get_parent().add_child(paper)
	paper.global_position = global_position + Vector2(0, -10)
	
	# Determine throw direction based on input or default to left
	var throw_direction = Vector2(-1, 0)  # Default throw left
	if Input.is_action_pressed("ui_right"):
		throw_direction = Vector2(1, 0)  # Throw right
	
	paper.throw_paper(throw_direction)
	
	print("Paper thrown! Papers remaining: ", papers_count)

func add_score(points: int):
	score += points
	print("Score: ", score)

func _check_delivery_accuracy(order) -> bool:
	# This would check if we're close to the correct address
	# For now, return true - will be enhanced with proper address checking
	return true

func _on_area_2d_body_entered(body):
	if body.has_method("on_collision_with_player"):
		body.on_collision_with_player(self)

func _on_area_2d_area_entered(area):
	if area.get_parent().has_method("on_collision_with_player"):
		area.get_parent().on_collision_with_player(self)