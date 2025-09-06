extends Node

# Performance benchmark tool for Gigboy
# Tests frame rate, memory usage, and system performance under load

var benchmark_results: Dictionary = {}
var frame_count: int = 0
var start_time: float = 0.0
var memory_samples: Array = []
var fps_samples: Array = []

signal benchmark_complete(results: Dictionary)

func _ready():
	print("Performance Benchmark Tool Initialized")
	print("Target: 60 FPS on mid-range hardware")

func run_full_benchmark():
	print("\n=== GIGBOY PERFORMANCE BENCHMARK ===")
	start_time = Time.get_time_dict_from_system()["second"]
	
	benchmark_results.clear()
	
	await _test_basic_performance()
	await _test_spawner_stress()
	await _test_ui_performance()
	await _test_audio_performance()
	await _test_memory_usage()
	
	_generate_report()
	benchmark_complete.emit(benchmark_results)

func _test_basic_performance():
	print("\n1. Testing Basic Game Performance...")
	
	var initial_fps = Engine.get_frames_per_second()
	var test_duration = 5.0
	var start_time = Time.get_time_dict_from_system()["second"]
	
	fps_samples.clear()
	
	# Run basic game loop for test duration
	while Time.get_time_dict_from_system()["second"] - start_time < test_duration:
		fps_samples.append(Engine.get_frames_per_second())
		await get_tree().process_frame
	
	var avg_fps = _calculate_average(fps_samples)
	var min_fps = fps_samples.min()
	
	benchmark_results["basic_performance"] = {
		"average_fps": avg_fps,
		"minimum_fps": min_fps,
		"target_fps": 60,
		"passed": avg_fps >= 55 and min_fps >= 45  # Allow some tolerance
	}
	
	print("  Average FPS: %.1f" % avg_fps)
	print("  Minimum FPS: %.1f" % min_fps)
	print("  Status: %s" % ("PASS" if benchmark_results["basic_performance"]["passed"] else "FAIL"))

func _test_spawner_stress():
	print("\n2. Testing Spawner Stress Performance...")
	
	# Create multiple spawners with high hazard density
	var spawners = []
	var street_scene = preload("res://scenes/Street.tscn")
	
	for i in range(3):
		var street = street_scene.instantiate()
		add_child(street)
		spawners.append(street.get_node("Spawner"))
	
	var test_level_data = {
		"hazards": [],
		"length_m": 600
	}
	
	# Generate many hazards
	for i in range(50):
		test_level_data.hazards.append({
			"type": "car",
			"lane": randi() % 5,
			"pos_m": i * 12,
			"pattern": "pass_by"
		})
	
	# Initialize spawners
	for spawner in spawners:
		if spawner:
			spawner.initialize_level(test_level_data)
	
	# Measure performance with high object count
	fps_samples.clear()
	var test_start = Time.get_time_dict_from_system()["second"]
	var test_duration = 3.0
	
	while Time.get_time_dict_from_system()["second"] - test_start < test_duration:
		fps_samples.append(Engine.get_frames_per_second())
		await get_tree().process_frame
	
	var stress_avg_fps = _calculate_average(fps_samples)
	var stress_min_fps = fps_samples.min()
	
	benchmark_results["spawner_stress"] = {
		"average_fps": stress_avg_fps,
		"minimum_fps": stress_min_fps,
		"target_fps": 50,  # Lower target under stress
		"passed": stress_avg_fps >= 45 and stress_min_fps >= 30
	}
	
	# Cleanup
	for i in range(spawners.size()):
		var street = get_child(-1)  # Get last child (newest)
		street.queue_free()
	
	print("  Stress Average FPS: %.1f" % stress_avg_fps)
	print("  Stress Minimum FPS: %.1f" % stress_min_fps)
	print("  Status: %s" % ("PASS" if benchmark_results["spawner_stress"]["passed"] else "FAIL"))

func _test_ui_performance():
	print("\n3. Testing UI Performance...")
	
	# Create UI elements and measure performance impact
	var hud_scene = preload("res://scenes/UI/HUD.tscn")
	var photo_modal_scene = preload("res://scenes/UI/PhotoModal.tscn")
	var results_scene = preload("res://scenes/UI/ResultsScreen.tscn")
	
	var ui_nodes = []
	ui_nodes.append(hud_scene.instantiate())
	ui_nodes.append(photo_modal_scene.instantiate())
	ui_nodes.append(results_scene.instantiate())
	
	for node in ui_nodes:
		add_child(node)
		node.visible = true
	
	# Measure FPS with UI active
	fps_samples.clear()
	var ui_test_start = Time.get_time_dict_from_system()["second"]
	var ui_test_duration = 2.0
	
	while Time.get_time_dict_from_system()["second"] - ui_test_start < ui_test_duration:
		fps_samples.append(Engine.get_frames_per_second())
		await get_tree().process_frame
	
	var ui_avg_fps = _calculate_average(fps_samples)
	
	benchmark_results["ui_performance"] = {
		"average_fps": ui_avg_fps,
		"target_fps": 60,
		"passed": ui_avg_fps >= 55
	}
	
	# Cleanup
	for node in ui_nodes:
		node.queue_free()
	
	print("  UI Average FPS: %.1f" % ui_avg_fps)
	print("  Status: %s" % ("PASS" if benchmark_results["ui_performance"]["passed"] else "FAIL"))

func _test_audio_performance():
	print("\n4. Testing Audio Performance...")
	
	# Test audio system impact on performance
	var audio_start_fps = Engine.get_frames_per_second()
	
	# Play multiple sounds simultaneously
	for i in range(10):
		AudioManager.play_sfx("honk", 0.3)
		AudioManager.play_voice_bark("delivery_success")
		await get_tree().create_timer(0.1).timeout
	
	await get_tree().create_timer(1.0).timeout  # Let audio settle
	
	var audio_end_fps = Engine.get_frames_per_second()
	var fps_impact = audio_start_fps - audio_end_fps
	
	benchmark_results["audio_performance"] = {
		"fps_before": audio_start_fps,
		"fps_after": audio_end_fps,
		"fps_impact": fps_impact,
		"passed": abs(fps_impact) <= 5  # Audio should not significantly impact FPS
	}
	
	print("  FPS Before Audio: %.1f" % audio_start_fps)
	print("  FPS After Audio: %.1f" % audio_end_fps)
	print("  FPS Impact: %.1f" % fps_impact)
	print("  Status: %s" % ("PASS" if benchmark_results["audio_performance"]["passed"] else "FAIL"))

func _test_memory_usage():
	print("\n5. Testing Memory Usage...")
	
	var initial_memory = OS.get_static_memory_usage_by_type()
	
	# Simulate memory usage during gameplay
	var test_objects = []
	
	# Create and destroy objects to test memory management
	for i in range(100):
		var player_scene = preload("res://scenes/Player.tscn")
		var player = player_scene.instantiate()
		test_objects.append(player)
		add_child(player)
		
		if i % 10 == 0:
			# Clean up some objects
			for j in range(min(5, test_objects.size())):
				var obj = test_objects.pop_front()
				obj.queue_free()
	
	# Force garbage collection
	for i in range(3):
		await get_tree().process_frame
	
	# Cleanup remaining objects
	for obj in test_objects:
		obj.queue_free()
	
	await get_tree().create_timer(1.0).timeout  # Let cleanup complete
	
	var final_memory = OS.get_static_memory_usage_by_type()
	var memory_growth = final_memory.get("total", 0) - initial_memory.get("total", 0)
	
	benchmark_results["memory_usage"] = {
		"initial_memory_mb": initial_memory.get("total", 0) / (1024 * 1024),
		"final_memory_mb": final_memory.get("total", 0) / (1024 * 1024),
		"memory_growth_mb": memory_growth / (1024 * 1024),
		"passed": abs(memory_growth) < 50 * 1024 * 1024  # Less than 50MB growth
	}
	
	print("  Initial Memory: %.2f MB" % benchmark_results["memory_usage"]["initial_memory_mb"])
	print("  Final Memory: %.2f MB" % benchmark_results["memory_usage"]["final_memory_mb"])
	print("  Memory Growth: %.2f MB" % benchmark_results["memory_usage"]["memory_growth_mb"])
	print("  Status: %s" % ("PASS" if benchmark_results["memory_usage"]["passed"] else "FAIL"))

func _calculate_average(samples: Array) -> float:
	if samples.is_empty():
		return 0.0
	
	var total = 0.0
	for sample in samples:
		total += sample
	
	return total / samples.size()

func _generate_report():
	print("\n=== BENCHMARK RESULTS SUMMARY ===")
	
	var total_tests = benchmark_results.size()
	var passed_tests = 0
	
	for test_name in benchmark_results.keys():
		var result = benchmark_results[test_name]
		if result.get("passed", false):
			passed_tests += 1
		
		print("%s: %s" % [test_name.capitalize().replace("_", " "), "PASS" if result.get("passed", false) else "FAIL"])
	
	print("\nOverall Score: %d/%d tests passed" % [passed_tests, total_tests])
	
	if passed_tests == total_tests:
		print("✅ All performance benchmarks PASSED!")
		print("Game is ready for release on target hardware.")
	elif passed_tests >= total_tests * 0.8:
		print("⚠️  Most benchmarks passed with minor issues.")
		print("Game should run acceptably on target hardware.")
	else:
		print("❌ Multiple performance issues detected.")
		print("Optimization required before release.")
	
	print("\n=== END BENCHMARK REPORT ===\n")

func quick_fps_check() -> Dictionary:
	# Quick FPS check for CI/automated testing
	fps_samples.clear()
	var check_duration = 2.0
	var check_start = Time.get_time_dict_from_system()["second"]
	
	while Time.get_time_dict_from_system()["second"] - check_start < check_duration:
		fps_samples.append(Engine.get_frames_per_second())
		await get_tree().process_frame
	
	var avg_fps = _calculate_average(fps_samples)
	var min_fps = fps_samples.min()
	
	return {
		"average_fps": avg_fps,
		"minimum_fps": min_fps,
		"passed": avg_fps >= 55 and min_fps >= 45
	}