extends GutTest

# Unit tests for Player movement, collision, and game mechanics

var player_scene = preload("res://scenes/Player.tscn")
var player: Player
var test_order

func before_each():
	# Create player instance for testing
	player = player_scene.instantiate()
	add_child(player)
	
	# Position player at a known location
	player.position = Vector2(Player.BASE_LANE_X + 2 * Player.LANE_WIDTH, 400)
	player.current_lane = 2
	player.target_lane = 2
	
	# Create a test order
	test_order = OrderSystem.OrderClass.new("test_vendor", 123, "food")

func after_each():
	# Clean up
	if player:
		player.queue_free()
	player = null

func test_initial_position():
	# Test that player starts in correct position
	var expected_x = Player.BASE_LANE_X + 2 * Player.LANE_WIDTH
	assert_eq(player.current_lane, 2, "Player should start in lane 2")
	assert_almost_eq(player.position.x, expected_x, 5.0, "Player should be positioned in correct lane")

func test_lane_switching():
	# Test lane switching functionality
	player.move_to_lane(3)
	
	assert_eq(player.target_lane, 3, "Target lane should be set to 3")
	
	# Simulate some time passing for lane change
	for i in range(10):
		player._physics_process(0.016)  # ~60 FPS
	
	assert_eq(player.current_lane, 3, "Current lane should update to 3")

func test_lane_clamping():
	# Test that lane switching is clamped to valid range
	player.move_to_lane(-1)
	assert_eq(player.target_lane, 0, "Lane should be clamped to minimum 0")
	
	player.move_to_lane(10)
	assert_eq(player.target_lane, Player.MAX_LANES - 1, "Lane should be clamped to maximum")

func test_order_pickup():
	# Test order pickup functionality
	var pickup_success = player.pickup_order(test_order)
	
	assert_true(pickup_success, "Order pickup should succeed")
	assert_true(player.carried_orders.has(test_order), "Order should be in carried orders")
	assert_eq(player.carried_orders.size(), 1, "Should have 1 carried order")

func test_max_carried_orders():
	# Test maximum carried orders limit
	var order1 = OrderSystem.OrderClass.new("vendor1", 123, "food")
	var order2 = OrderSystem.OrderClass.new("vendor2", 124, "groceries")
	var order3 = OrderSystem.OrderClass.new("vendor3", 125, "pharmacy")
	var order4 = OrderSystem.OrderClass.new("vendor4", 126, "food")
	
	assert_true(player.pickup_order(order1), "First order pickup should succeed")
	assert_true(player.pickup_order(order2), "Second order pickup should succeed")
	assert_true(player.pickup_order(order3), "Third order pickup should succeed")
	assert_false(player.pickup_order(order4), "Fourth order pickup should fail (max limit)")
	
	assert_eq(player.carried_orders.size(), 3, "Should have exactly 3 carried orders")

func test_order_delivery():
	# Test order delivery functionality
	player.pickup_order(test_order)
	
	# Mock successful delivery
	player.throw_order(test_order)
	
	assert_false(player.carried_orders.has(test_order), "Order should be removed from carried orders")

func test_player_stun():
	# Test player stun mechanics
	var initial_velocity = player.velocity
	
	player.stun(2.0)
	
	assert_true(player.is_stunned, "Player should be stunned")
	assert_eq(player.velocity, Vector2.ZERO, "Player velocity should be zero when stunned")
	
	# Simulate time passing
	for i in range(121):  # 2+ seconds at 60 FPS
		player._physics_process(0.016)
	
	assert_false(player.is_stunned, "Player should not be stunned after timeout")

func test_movement_physics():
	# Test basic movement physics
	player.velocity = Vector2.ZERO
	
	# Simulate pressing up (accelerate)
	Input.action_press("ui_up")
	player._physics_process(0.016)
	Input.action_release("ui_up")
	
	assert_lt(player.velocity.y, 0, "Player should move forward (negative Y) when accelerating")

func test_stunned_no_movement():
	# Test that stunned player cannot move
	player.stun(1.0)
	var initial_position = player.position
	
	# Try to move while stunned
	Input.action_press("ui_left")
	Input.action_press("ui_up")
	player._physics_process(0.016)
	Input.action_release("ui_left")
	Input.action_release("ui_up")
	
	assert_eq(player.target_lane, player.current_lane, "Target lane should not change when stunned")
	assert_eq(player.velocity, Vector2.ZERO, "Velocity should remain zero when stunned")

func test_lane_position_calculation():
	# Test lane position calculations
	for lane in range(Player.MAX_LANES):
		var expected_x = Player.BASE_LANE_X + lane * Player.LANE_WIDTH
		player.move_to_lane(lane)
		
		# Wait for lane change to complete
		for i in range(20):
			player._physics_process(0.016)
		
		assert_almost_eq(player.position.x, expected_x, 10.0, "Player should be positioned correctly in lane " + str(lane))

func test_collision_detection():
	# Test collision detection setup
	assert_not_null(player.get_node("Area2D"), "Player should have Area2D for collision detection")
	assert_not_null(player.get_node("CollisionShape2D"), "Player should have CollisionShape2D")

func test_input_handling():
	# Test input handling when not stunned
	player.is_stunned = false
	var initial_lane = player.current_lane
	
	# Simulate right arrow key
	Input.action_press("ui_right")
	player.handle_input()
	Input.action_release("ui_right")
	
	assert_gt(player.target_lane, initial_lane, "Target lane should increase when pressing right")

func test_speed_limits():
	# Test speed limits
	player.velocity.y = -1000  # Very fast
	player._physics_process(0.016)
	
	assert_gte(player.velocity.y, -player.max_speed, "Velocity should not exceed max speed")

func test_carried_order_removal():
	# Test proper order removal
	player.pickup_order(test_order)
	assert_eq(player.carried_orders.size(), 1, "Should have 1 order before removal")
	
	player.throw_order(test_order)
	assert_eq(player.carried_orders.size(), 0, "Should have 0 orders after removal")
	assert_false(player.carried_orders.has(test_order), "Order should not be in carried orders")

func test_photo_mode_restrictions():
	# Test that player can't move in photo mode
	GameState.enter_photo_mode()
	var initial_position = player.position
	
	Input.action_press("ui_left")
	Input.action_press("ui_up")
	player._physics_process(0.016)
	Input.action_release("ui_left")
	Input.action_release("ui_up")
	
	# Player should not have moved in photo mode
	assert_eq(player.velocity.y, 0, "Player should not accelerate in photo mode")
	
	GameState.exit_photo_mode()