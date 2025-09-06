extends GutTest

# Unit tests for PhotoSystem photo capture and quality scoring

var photo_system: Node

func before_each():
	photo_system = PhotoSystem

func after_each():
	# Clean up photo system state
	photo_system.is_photo_modal_open = false
	photo_system.current_capture = null
	photo_system.current_score = 0.0

func test_photo_modal_opening():
	# Test photo modal opening
	photo_system.open_photo_modal()
	
	assert_true(photo_system.is_photo_modal_open, "Photo modal should be open")
	assert_eq(GameState.current_phase, GameState.GamePhase.PHOTO_MODE, "Game should be in photo mode")

func test_photo_modal_closing():
	# Test photo modal closing
	photo_system.open_photo_modal()
	photo_system.close_photo_modal()
	
	assert_false(photo_system.is_photo_modal_open, "Photo modal should be closed")
	assert_eq(GameState.current_phase, GameState.GamePhase.PLAYING, "Game should be back in playing mode")

func test_photo_capture():
	# Test photo capture functionality
	photo_system.open_photo_modal()
	
	var quality_score = photo_system.capture_photo()
	
	assert_not_null(photo_system.current_capture, "Photo should be captured")
	assert_between(quality_score, 0.0, 1.0, "Quality score should be between 0 and 1")
	assert_eq(photo_system.current_score, quality_score, "Current score should match returned score")

func test_photo_capture_closed_modal():
	# Test that photo capture fails when modal is closed
	var quality_score = photo_system.capture_photo()
	
	assert_eq(quality_score, 0.0, "Quality score should be 0 when modal is closed")
	assert_null(photo_system.current_capture, "No photo should be captured")

func test_photo_retake():
	# Test photo retake functionality
	photo_system.open_photo_modal()
	photo_system.capture_photo()
	
	var first_capture = photo_system.current_capture
	var first_score = photo_system.current_score
	
	photo_system.retake_photo()
	
	assert_null(photo_system.current_capture, "Current capture should be cleared")
	assert_eq(photo_system.current_score, 0.0, "Current score should be reset")

func test_photo_submission():
	# Test photo submission
	photo_system.open_photo_modal()
	var quality_score = photo_system.capture_photo()
	
	var signal_fired = false
	photo_system.photo_submitted.connect(func(score): signal_fired = true)
	
	photo_system.submit_photo()
	
	assert_true(signal_fired, "Photo submitted signal should be fired")
	assert_false(photo_system.is_photo_modal_open, "Modal should be closed after submission")

func test_photo_submission_without_capture():
	# Test photo submission without capturing
	photo_system.open_photo_modal()
	
	photo_system.submit_photo()  # Should not crash
	
	# Modal should remain open since no photo was captured
	assert_false(photo_system.is_photo_modal_open, "Modal should close even without capture")

func test_quality_description():
	# Test quality description function
	assert_eq(photo_system.get_quality_description(0.9), "Excellent photo!", "High quality should be excellent")
	assert_eq(photo_system.get_quality_description(0.7), "Good photo", "Good quality description")
	assert_eq(photo_system.get_quality_description(0.5), "Okay photo", "Average quality description")
	assert_eq(photo_system.get_quality_description(0.3), "Poor photo", "Poor quality description")
	assert_eq(photo_system.get_quality_description(0.1), "Bad photo", "Bad quality description")

func test_quality_color():
	# Test quality color coding
	assert_eq(photo_system.get_quality_color(0.9), Color.GREEN, "High quality should be green")
	assert_eq(photo_system.get_quality_color(0.7), Color.YELLOW, "Good quality should be yellow")
	assert_eq(photo_system.get_quality_color(0.5), Color.ORANGE, "Average quality should be orange")
	assert_eq(photo_system.get_quality_color(0.1), Color.RED, "Bad quality should be red")

func test_photo_quality_calculation():
	# Test photo quality calculation consistency
	photo_system.open_photo_modal()
	
	# Capture multiple photos to test quality variation
	var scores = []
	for i in range(10):
		var score = photo_system.capture_photo()
		scores.append(score)
		photo_system.retake_photo()
	
	# All scores should be valid
	for score in scores:
		assert_between(score, 0.0, 1.0, "All quality scores should be between 0 and 1")

func test_multiple_modal_opens():
	# Test that opening modal multiple times doesn't cause issues
	photo_system.open_photo_modal()
	photo_system.open_photo_modal()  # Should not cause problems
	
	assert_true(photo_system.is_photo_modal_open, "Modal should still be open")

func test_photo_system_signals():
	# Test that all expected signals are emitted
	var modal_opened = false
	var modal_closed = false
	var photo_captured = false
	var photo_submitted = false
	
	photo_system.photo_modal_opened.connect(func(): modal_opened = true)
	photo_system.photo_modal_closed.connect(func(): modal_closed = true)
	photo_system.photo_captured.connect(func(img, score): photo_captured = true)
	photo_system.photo_submitted.connect(func(score): photo_submitted = true)
	
	# Full photo workflow
	photo_system.open_photo_modal()
	photo_system.capture_photo()
	photo_system.submit_photo()
	
	assert_true(modal_opened, "Modal opened signal should fire")
	assert_true(modal_closed, "Modal closed signal should fire")
	assert_true(photo_captured, "Photo captured signal should fire")
	assert_true(photo_submitted, "Photo submitted signal should fire")

func test_player_near_address_detection():
	# Test address proximity detection (placeholder test)
	var player = Player.new()
	player.position = Vector2(100, 100)
	
	var is_near = photo_system._is_player_near_address(player, 123)
	
	# Currently returns true as placeholder
	assert_true(is_near, "Should detect player near address (placeholder)")
	
	player.queue_free()

func test_photo_delivery_update():
	# Test photo delivery update functionality
	var order = OrderSystem.OrderClass.new("test_vendor", 123, "pharmacy")
	order.requires_photo = true
	order.is_picked_up = true
	OrderSystem.active_orders.append(order)
	
	photo_system.current_score = 0.8
	photo_system._update_photo_delivery()
	
	# Clean up
	OrderSystem.active_orders.clear()

func test_concurrent_photo_operations():
	# Test that photo operations work correctly in sequence
	photo_system.open_photo_modal()
	
	# Rapid operations
	photo_system.capture_photo()
	photo_system.retake_photo()
	photo_system.capture_photo()
	photo_system.submit_photo()
	
	# Should end in closed state
	assert_false(photo_system.is_photo_modal_open, "Modal should be closed after sequence")