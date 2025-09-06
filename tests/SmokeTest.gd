extends Node

# Smoke test checklist for Gigboy
# Quick verification that core game functionality works

var checklist_results: Dictionary = {}
var current_test_index: int = 0

var smoke_tests = [
	{"name": "Game Startup", "function": "_test_game_startup"},
	{"name": "Player Movement", "function": "_test_player_movement"},
	{"name": "Order System", "function": "_test_order_system"},
	{"name": "Photo System", "function": "_test_photo_system"},
	{"name": "Audio System", "function": "_test_audio_system"},
	{"name": "UI Systems", "function": "_test_ui_systems"},
	{"name": "Collision Detection", "function": "_test_collision_detection"},
	{"name": "Level Loading", "function": "_test_level_loading"},
	{"name": "Settings Persistence", "function": "_test_settings"},
	{"name": "Performance Check", "function": "_test_performance"}
]

signal smoke_test_complete(results: Dictionary)

func run_smoke_tests():
	print("\n🧪 GIGBOY SMOKE TEST SUITE")
	print("=" * 40)
	
	checklist_results.clear()
	current_test_index = 0
	
	for test in smoke_tests:
		print("\n🔍 Testing: %s" % test.name)
		var result = await call(test.function)
		checklist_results[test.name] = result
		
		var status = "✅ PASS" if result.passed else "❌ FAIL"
		print("   Result: %s" % status)
		if not result.passed and result.has("error"):
			print("   Error: %s" % result.error)
	
	_generate_smoke_report()
	smoke_test_complete.emit(checklist_results)

func _test_game_startup() -> Dictionary:
	# Test that the game starts without critical errors
	try:
		# Check core singletons
		var singletons_ok = (
			GameState != null and
			OrderSystem != null and
			PhotoSystem != null and
			AssetManager != null and
			AudioManager != null
		)
		
		if not singletons_ok:
			return {"passed": false, "error": "Core singletons not initialized"}
		
		# Check main scene loads
		var main_scene = get_tree().current_scene
		if not main_scene:
			return {"passed": false, "error": "Main scene not loaded"}
		
		return {"passed": true}
	except:
		return {"passed": false, "error": "Critical startup failure"}

func _test_player_movement() -> Dictionary:
	# Test basic player movement functionality
	try:
		var player_scene = preload("res://scenes/Player.tscn")
		var player = player_scene.instantiate()
		add_child(player)
		
		var initial_position = player.position
		var initial_lane = player.current_lane
		
		# Test lane switching
		player.move_to_lane(initial_lane + 1)
		
		# Simulate physics for lane change
		for i in range(10):
			player._physics_process(0.016)
		
		var movement_successful = (
			player.target_lane == initial_lane + 1 and
			player.position != initial_position
		)
		
		player.queue_free()
		
		if not movement_successful:
			return {"passed": false, "error": "Player movement not working"}
		
		return {"passed": true}
	except:
		return {"passed": false, "error": "Player movement test crashed"}

func _test_order_system() -> Dictionary:
	# Test order creation, pickup, and delivery
	try:
		# Clear existing orders
		OrderSystem.active_orders.clear()
		OrderSystem.completed_orders.clear()
		
		# Test order creation
		var order = OrderSystem.create_order("test_vendor", 123, "food")
		if not order:
			return {"passed": false, "error": "Order creation failed"}
		
		# Test order pickup
		var pickup_success = OrderSystem.pickup_order(order)
		if not pickup_success:
			return {"passed": false, "error": "Order pickup failed"}
		
		# Test order delivery
		var payment = OrderSystem.deliver_order(order, 0.8)
		if payment <= 0:
			return {"passed": false, "error": "Order delivery failed"}
		
		return {"passed": true}
	except:
		return {"passed": false, "error": "Order system test crashed"}

func _test_photo_system() -> Dictionary:
	# Test photo capture functionality
	try:
		# Test modal opening
		PhotoSystem.open_photo_modal()
		if not PhotoSystem.is_photo_modal_open:
			return {"passed": false, "error": "Photo modal failed to open"}
		
		# Test photo capture
		var quality = PhotoSystem.capture_photo()
		if quality <= 0:
			return {"passed": false, "error": "Photo capture failed"}
		
		# Test modal closing
		PhotoSystem.close_photo_modal()
		if PhotoSystem.is_photo_modal_open:
			return {"passed": false, "error": "Photo modal failed to close"}
		
		return {"passed": true}
	except:
		return {"passed": false, "error": "Photo system test crashed"}

func _test_audio_system() -> Dictionary:
	# Test audio playback
	try:
		var initial_track = AudioManager.current_music_track
		
		# Test music playback
		AudioManager.play_music("main_theme")
		if not AudioManager.is_music_playing:
			return {"passed": false, "error": "Music playback failed"}
		
		# Test SFX playback (should not crash)
		AudioManager.play_sfx("honk")
		
		# Test voice bark (should not crash)
		AudioManager.play_voice_bark("delivery_success")
		
		return {"passed": true}
	except:
		return {"passed": false, "error": "Audio system test crashed"}

func _test_ui_systems() -> Dictionary:
	# Test UI component loading
	try:
		var ui_scenes = [
			"res://scenes/UI/HUD.tscn",
			"res://scenes/UI/PhotoModal.tscn",
			"res://scenes/UI/ResultsScreen.tscn",
			"res://scenes/UI/SettingsMenu.tscn"
		]
		
		var ui_instances = []
		
		for scene_path in ui_scenes:
			if not FileAccess.file_exists(scene_path):
				return {"passed": false, "error": "UI scene missing: " + scene_path}
			
			var scene = load(scene_path)
			var instance = scene.instantiate()
			add_child(instance)
			ui_instances.append(instance)
		
		# Cleanup
		for instance in ui_instances:
			instance.queue_free()
		
		return {"passed": true}
	except:
		return {"passed": false, "error": "UI system test crashed"}

func _test_collision_detection() -> Dictionary:
	# Test collision detection setup
	try:
		var player_scene = preload("res://scenes/Player.tscn")
		var player = player_scene.instantiate()
		add_child(player)
		
		# Check collision components exist
		var has_collision = (
			player.get_node("CollisionShape2D") != null and
			player.get_node("Area2D") != null
		)
		
		player.queue_free()
		
		if not has_collision:
			return {"passed": false, "error": "Collision components missing"}
		
		return {"passed": true}
	except:
		return {"passed": false, "error": "Collision detection test crashed"}

func _test_level_loading() -> Dictionary:
	# Test level data loading
	try:
		var test_levels = [
			"res://data/levels/suburb_day1.json",
			"res://data/levels/downtown_day1.json",
			"res://data/economy.json"
		]
		
		for level_path in test_levels:
			if not FileAccess.file_exists(level_path):
				return {"passed": false, "error": "Level file missing: " + level_path}
			
			# Test JSON parsing
			var file = FileAccess.open(level_path, FileAccess.READ)
			var json = JSON.new()
			var parse_result = json.parse(file.get_as_text())
			file.close()
			
			if parse_result != OK:
				return {"passed": false, "error": "JSON parse error in: " + level_path}
		
		return {"passed": true}
	except:
		return {"passed": false, "error": "Level loading test crashed"}

func _test_settings() -> Dictionary:
	# Test settings functionality
	try:
		var initial_difficulty = GameState.difficulty
		var initial_family_mode = GameState.is_family_friendly
		
		# Test difficulty change
		GameState.set_difficulty("hard")
		if GameState.difficulty == initial_difficulty:
			return {"passed": false, "error": "Difficulty setting failed"}
		
		# Test family mode toggle
		GameState.set_family_mode(not initial_family_mode)
		if GameState.is_family_friendly == initial_family_mode:
			return {"passed": false, "error": "Family mode toggle failed"}
		
		# Restore initial settings
		GameState.difficulty = initial_difficulty
		GameState.set_family_mode(initial_family_mode)
		
		return {"passed": true}
	except:
		return {"passed": false, "error": "Settings test crashed"}

func _test_performance() -> Dictionary:
	# Quick performance check
	try:
		var fps_samples = []
		var test_duration = 1.0  # Short test for smoke test
		var start_time = Time.get_time_dict_from_system()["second"]
		
		while Time.get_time_dict_from_system()["second"] - start_time < test_duration:
			fps_samples.append(Engine.get_frames_per_second())
			await get_tree().process_frame
		
		if fps_samples.is_empty():
			return {"passed": false, "error": "No FPS samples collected"}
		
		var avg_fps = 0.0
		for fps in fps_samples:
			avg_fps += fps
		avg_fps /= fps_samples.size()
		
		# Lower threshold for smoke test (just checking it's not critically broken)
		if avg_fps < 30:
			return {"passed": false, "error": "Critical performance issue: FPS below 30"}
		
		return {"passed": true, "avg_fps": avg_fps}
	except:
		return {"passed": false, "error": "Performance test crashed"}

func _generate_smoke_report():
	print("\n" + "=" * 40)
	print("📋 SMOKE TEST RESULTS SUMMARY")
	print("=" * 40)
	
	var total_tests = smoke_tests.size()
	var passed_tests = 0
	
	for test in smoke_tests:
		var result = checklist_results.get(test.name, {"passed": false})
		if result.passed:
			passed_tests += 1
		
		var status = "✅ PASS" if result.passed else "❌ FAIL"
		print("%s: %s" % [test.name, status])
	
	print("-" * 40)
	print("OVERALL RESULT: %d/%d tests passed" % [passed_tests, total_tests])
	
	if passed_tests == total_tests:
		print("🎉 ALL SMOKE TESTS PASSED! Game is ready for testing.")
	elif passed_tests >= total_tests * 0.8:
		print("⚠️  Most tests passed. Minor issues detected.")
	else:
		print("🚨 CRITICAL ISSUES DETECTED! Game may not be playable.")
	
	print("=" * 40 + "\n")

# Utility function for quick smoke test
func quick_smoke_check() -> bool:
	var critical_systems = [
		GameState != null,
		OrderSystem != null,
		PhotoSystem != null,
		Engine.get_frames_per_second() > 20
	]
	
	for system_ok in critical_systems:
		if not system_ok:
			return false
	
	return true