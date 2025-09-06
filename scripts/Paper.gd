extends RigidBody2D

var thrown_by_player = false
var score_awarded = false

func _ready():
	# Make paper disappear after 5 seconds
	var timer = Timer.new()
	timer.wait_time = 5.0
	timer.timeout.connect(_cleanup)
	add_child(timer)
	timer.start()

func _cleanup():
	queue_free()

func throw_paper(direction: Vector2, force: float = 300.0):
	thrown_by_player = true
	apply_impulse(direction * force)
	
	# Add some rotation for visual effect
	angular_velocity = randf_range(-10, 10)

func _on_area_2d_body_entered(body):
	if thrown_by_player and not score_awarded:
		if body.is_in_group("houses"):
			var house = body.get_meta("house")
			if house and house.has_method("hit_by_paper"):
				house.hit_by_paper(self)
				score_awarded = true