extends Node2D

@onready var player = $Player
@onready var obstacles_node = $Obstacles
@onready var photo_targets_node = $PhotoTargets
@onready var checkpoints_node = $Checkpoints
@onready var objectives_list = $TrainingUI/ObjectivesList
@onready var timer_label = $TrainingUI/Timer
@onready var score_label = $TrainingUI/Score

var course_data: Dictionary = {}
var training_score: int = 0
var course_start_time: float = 0.0
var time_limit: float = 480.0  # 8 minutes default
var completed_objectives: Array = []
var photo_targets_hit: Array = []

func _ready():
	course_start_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0

func _process(delta):
	_update_timer()
	_update_score_display()

func load_course(data: Dictionary):
	course_data = data
	time_limit = data.get("goal", {}).get("time_limit_minutes", 8) * 60.0
	
	_setup_training_objectives()
	_spawn_obstacles()
	_spawn_photo_targets()
	_spawn_checkpoints()

func _setup_training_objectives():
	# Clear existing objectives
	for child in objectives_list.get_children():
		if child != objectives_list.get_child(0):  # Keep title
			child.queue_free()
	
	var objectives = course_data.get("goal", {}).get("training_objectives", [])
	for objective in objectives:
		var objective_label = CheckBox.new()
		objective_label.text = objective
		objective_label.disabled = true
		objectives_list.add_child(objective_label)

func _spawn_obstacles():
	var obstacles = course_data.get("training_obstacles", [])
	
	for obstacle_data in obstacles:
		var obstacle = _create_obstacle(obstacle_data)
		if obstacle:
			obstacles_node.add_child(obstacle)

func _create_obstacle(data: Dictionary) -> Node2D:
	var obstacle_type = data.get("type", "")
	var lane = data.get("lane", 2)
	var pos_m = data.get("pos_m", 0)
	
	var obstacle = ColorRect.new()
	obstacle.size = Vector2(40, 40)
	obstacle.position = Vector2(Player.BASE_LANE_X + lane * Player.LANE_WIDTH, -pos_m)
	
	match obstacle_type:
		"slalom_cones":
			obstacle.color = Color.ORANGE
			_setup_slalom_cones(obstacle, data)
		"speed_boost":
			obstacle.color = Color.CYAN
			_setup_speed_boost(obstacle, data)
		"narrow_passage":
			obstacle.color = Color.GRAY
			_setup_narrow_passage(obstacle, data)
		"jump_ramp":
			obstacle.color = Color.YELLOW
			_setup_jump_ramp(obstacle, data)
		"moving_barrier":
			obstacle.color = Color.RED
			_setup_moving_barrier(obstacle, data)
		"precision_gate":
			obstacle.color = Color.GREEN
			_setup_precision_gate(obstacle, data)
	
	return obstacle

func _setup_slalom_cones(obstacle: Node2D, data: Dictionary):
	var width = data.get("width", 3)
	var spacing = data.get("cone_spacing", 20)
	
	# Create multiple cones for slalom
	for i in range(width):
		if i > 0:
			var cone = ColorRect.new()
			cone.size = Vector2(20, 20)
			cone.color = Color.ORANGE
			cone.position = Vector2(i * spacing, 0)
			obstacle.add_child(cone)

func _setup_speed_boost(obstacle: Node2D, data: Dictionary):
	var area = Area2D.new()
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(40, 40)
	collision.shape = shape
	area.add_child(collision)
	obstacle.add_child(area)
	
	area.body_entered.connect(_on_speed_boost_entered.bind(data))

func _setup_narrow_passage(obstacle: Node2D, data: Dictionary):
	var width = data.get("width", 1.5)
	var length = data.get("length", 30)
	
	# Create walls on sides
	var left_wall = ColorRect.new()
	left_wall.size = Vector2(10, length)
	left_wall.color = Color.GRAY
	left_wall.position = Vector2(-width * 32, 0)
	obstacle.add_child(left_wall)
	
	var right_wall = ColorRect.new()
	right_wall.size = Vector2(10, length)
	right_wall.color = Color.GRAY
	right_wall.position = Vector2(width * 32, 0)
	obstacle.add_child(right_wall)

func _setup_jump_ramp(obstacle: Node2D, data: Dictionary):
	# Visual representation of jump ramp
	var ramp = Polygon2D.new()
	ramp.polygon = PackedVector2Array([Vector2(0, 0), Vector2(40, 0), Vector2(40, -20), Vector2(0, -10)])
	ramp.color = Color.YELLOW
	obstacle.add_child(ramp)

func _setup_moving_barrier(obstacle: Node2D, data: Dictionary):
	var speed = data.get("speed", 50)
	var range_dist = data.get("range", 60)
	
	# Add movement logic
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(obstacle, "position:x", obstacle.position.x + range_dist, range_dist / speed)
	tween.tween_property(obstacle, "position:x", obstacle.position.x - range_dist, range_dist / speed)

func _setup_precision_gate(obstacle: Node2D, data: Dictionary):
	var gate_width = data.get("gate_width", 1.8)
	
	# Create gate posts
	var left_post = ColorRect.new()
	left_post.size = Vector2(10, 50)
	left_post.color = Color.GREEN
	left_post.position = Vector2(-gate_width * 32, 0)
	obstacle.add_child(left_post)
	
	var right_post = ColorRect.new()
	right_post.size = Vector2(10, 50)
	right_post.color = Color.GREEN  
	right_post.position = Vector2(gate_width * 32, 0)
	obstacle.add_child(right_post)

func _spawn_photo_targets():
	var targets = course_data.get("photo_targets", [])
	
	for target_data in targets:
		var target = _create_photo_target(target_data)
		if target:
			photo_targets_node.add_child(target)

func _create_photo_target(data: Dictionary) -> Node2D:
	var target = ColorRect.new()
	var size_type = data.get("size", "medium")
	
	match size_type:
		"large":
			target.size = Vector2(80, 80)
		"medium":
			target.size = Vector2(60, 60)
		"small":
			target.size = Vector2(40, 40)
		"moving":
			target.size = Vector2(50, 50)
			_setup_moving_target(target)
	
	target.color = Color.MAGENTA
	var lane = data.get("lane", 2)
	var pos_m = data.get("pos_m", 0)
	target.position = Vector2(Player.BASE_LANE_X + lane * Player.LANE_WIDTH, -pos_m)
	
	# Add target label
	var label = Label.new()
	label.text = data.get("id", "TARGET")
	label.position = Vector2(10, -20)
	target.add_child(label)
	
	target.set_meta("target_data", data)
	
	return target

func _setup_moving_target(target: Node2D):
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(target, "position:x", target.position.x + 100, 2.0)
	tween.tween_property(target, "position:x", target.position.x - 100, 2.0)

func _spawn_checkpoints():
	var checkpoints = course_data.get("environmental_features", [])
	
	for checkpoint_data in checkpoints:
		if checkpoint_data.get("type") in ["checkpoint", "finish_line"]:
			var checkpoint = _create_checkpoint(checkpoint_data)
			if checkpoint:
				checkpoints_node.add_child(checkpoint)

func _create_checkpoint(data: Dictionary) -> Node2D:
	var checkpoint = ColorRect.new()
	checkpoint.size = Vector2(200, 10)
	checkpoint.color = Color.CYAN if data.get("type") == "checkpoint" else Color.GOLD
	
	var lane = data.get("lane", 3)
	var pos_m = data.get("pos_m", 0)
	checkpoint.position = Vector2(Player.BASE_LANE_X + lane * Player.LANE_WIDTH - 100, -pos_m)
	
	# Add checkpoint label
	var label = Label.new()
	label.text = data.get("checkpoint_name", "CHECKPOINT")
	label.position = Vector2(50, -25)
	checkpoint.add_child(label)
	
	# Add collision detection
	var area = Area2D.new()
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = checkpoint.size
	collision.shape = shape
	area.add_child(collision)
	checkpoint.add_child(area)
	
	area.body_entered.connect(_on_checkpoint_entered.bind(data))
	
	return checkpoint

func _update_timer():
	var current_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
	var elapsed = current_time - course_start_time
	var remaining = time_limit - elapsed
	
	if remaining <= 0:
		_course_timeout()
		return
	
	var minutes = int(remaining / 60)
	var seconds = int(remaining) % 60
	timer_label.text = "%d:%02d" % [minutes, seconds]

func _update_score_display():
	score_label.text = "Score: " + str(training_score)

func _on_speed_boost_entered(data: Dictionary, body: Node2D):
	if body == player:
		var multiplier = data.get("boost_multiplier", 1.5)
		var duration = data.get("duration", 2.0)
		# Apply speed boost to player
		player.max_speed *= multiplier
		get_tree().create_timer(duration).timeout.connect(_remove_speed_boost.bind(multiplier))

func _remove_speed_boost(multiplier: float):
	player.max_speed /= multiplier

func _on_checkpoint_entered(data: Dictionary, body: Node2D):
	if body == player:
		var checkpoint_name = data.get("checkpoint_name", "")
		print("Reached checkpoint: ", checkpoint_name)
		
		if data.get("type") == "finish_line":
			_complete_course()

func _complete_course():
	var current_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
	var completion_time = current_time - course_start_time
	
	_show_course_results(completion_time)

func _course_timeout():
	timer_label.text = "TIME'S UP!"
	timer_label.modulate = Color.RED
	_show_course_results(time_limit)

func _show_course_results(completion_time: float):
	# Calculate final score and show results
	var final_score = training_score
	if completion_time < 300:  # Under 5 minutes
		final_score += 50
	
	print("Course completed! Final score: ", final_score)
	print("Time: ", completion_time, " seconds")
	
	# Return to main game or menu
	get_tree().create_timer(3.0).timeout.connect(_return_to_main)

func _return_to_main():
	# Return to main game scene
	get_tree().change_scene_to_file("res://scenes/Main.tscn")