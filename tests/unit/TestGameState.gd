extends GutTest

# Unit tests for GameState management and economy calculations

var game_state: Node

func before_each():
	game_state = GameState
	
	# Reset game state
	game_state.current_cash = 0
	game_state.current_day = 1
	game_state.difficulty = GameState.Difficulty.MIDDLE
	game_state.is_family_friendly = true
	game_state.current_phase = GameState.GamePhase.MENU

func after_each():
	# Clean up
	game_state.current_phase = GameState.GamePhase.MENU

func test_initial_state():
	# Test initial game state
	assert_eq(game_state.current_day, 1, "Should start on day 1")
	assert_eq(game_state.current_cash, 0, "Should start with no cash")
	assert_eq(game_state.difficulty, GameState.Difficulty.MIDDLE, "Should start on middle difficulty")
	assert_true(game_state.is_family_friendly, "Should start in family-friendly mode")

func test_cash_management():
	# Test cash addition and subtraction
	game_state.add_cash(50)
	assert_eq(game_state.get_current_cash(), 50, "Cash should be added correctly")
	
	game_state.subtract_cash(20)
	assert_eq(game_state.get_current_cash(), 30, "Cash should be subtracted correctly")
	
	# Test cash can't go negative
	game_state.subtract_cash(100)
	assert_eq(game_state.get_current_cash(), 0, "Cash should not go below zero")

func test_difficulty_setting():
	# Test difficulty setting functionality
	var signal_fired = false
	game_state.difficulty_changed.connect(func(level): signal_fired = true)
	
	game_state.set_difficulty("hard")
	assert_eq(game_state.difficulty, GameState.Difficulty.HARD, "Difficulty should be set to hard")
	assert_true(signal_fired, "Difficulty changed signal should fire")
	
	game_state.set_difficulty("easy")
	assert_eq(game_state.difficulty, GameState.Difficulty.EASY, "Difficulty should be set to easy")

func test_difficulty_multipliers():
	# Test difficulty multiplier calculations
	game_state.set_difficulty("easy")
	assert_eq(game_state.get_difficulty_multiplier(), 1.0, "Easy should have 1.0x multiplier")
	assert_eq(game_state.get_hazard_density(), 0.7, "Easy should have 0.7x hazard density")
	
	game_state.set_difficulty("middle")
	assert_eq(game_state.get_difficulty_multiplier(), 1.25, "Middle should have 1.25x multiplier")
	assert_eq(game_state.get_hazard_density(), 1.0, "Middle should have 1.0x hazard density")
	
	game_state.set_difficulty("hard")
	assert_eq(game_state.get_difficulty_multiplier(), 1.6, "Hard should have 1.6x multiplier")
	assert_eq(game_state.get_hazard_density(), 1.3, "Hard should have 1.3x hazard density")

func test_family_mode_toggle():
	# Test family mode toggle
	var signal_fired = false
	game_state.tone_changed.connect(func(is_family): signal_fired = true)
	
	game_state.set_family_mode(false)
	assert_false(game_state.is_family_friendly, "Family mode should be disabled")
	assert_true(signal_fired, "Tone changed signal should fire")
	
	game_state.set_family_mode(true)
	assert_true(game_state.is_family_friendly, "Family mode should be enabled")

func test_base_pay_calculation():
	# Test base pay for different gig types
	assert_eq(game_state.get_base_pay("food"), 6, "Food should have base pay of 6")
	assert_eq(game_state.get_base_pay("groceries"), 8, "Groceries should have base pay of 8")
	assert_eq(game_state.get_base_pay("pharmacy"), 9, "Pharmacy should have base pay of 9")
	assert_eq(game_state.get_base_pay("unknown"), 6, "Unknown gig type should default to 6")

func test_day_progression():
	# Test day progression and week completion
	var day_completed_signal = false
	var game_over_signal = false
	
	game_state.day_completed.connect(func(cash): day_completed_signal = true)
	game_state.game_over.connect(func(): game_over_signal = true)
	
	# Complete days 1-7
	for day in range(1, 8):
		game_state.current_day = day
		game_state.end_day()
		
		if day < 7:
			assert_true(day_completed_signal, "Day completed signal should fire")
			assert_false(game_over_signal, "Game over should not fire before day 7")
		else:
			assert_true(game_over_signal, "Game over should fire after day 7")
		
		day_completed_signal = false  # Reset for next iteration

func test_level_data_loading():
	# Test level data loading
	var test_level_path = "res://data/levels/suburb_day1.json"
	game_state.start_day(test_level_path)
	
	assert_eq(game_state.current_phase, GameState.GamePhase.PLAYING, "Should be in playing phase")
	assert_not_null(game_state.current_level_data, "Level data should be loaded")

func test_phase_transitions():
	# Test game phase transitions
	assert_eq(game_state.current_phase, GameState.GamePhase.MENU, "Should start in menu phase")
	
	game_state.start_day("res://data/levels/suburb_day1.json")
	assert_eq(game_state.current_phase, GameState.GamePhase.PLAYING, "Should transition to playing")
	
	game_state.enter_photo_mode()
	assert_eq(game_state.current_phase, GameState.GamePhase.PHOTO_MODE, "Should transition to photo mode")
	
	game_state.exit_photo_mode()
	assert_eq(game_state.current_phase, GameState.GamePhase.PLAYING, "Should return to playing")
	
	game_state.end_day()
	assert_eq(game_state.current_phase, GameState.GamePhase.RESULTS, "Should transition to results")

func test_economy_data_loading():
	# Test economy data loading
	game_state.load_economy_data()
	
	assert_not_null(game_state.economy_data, "Economy data should be loaded")
	assert_true(game_state.economy_data.has("difficulty"), "Should have difficulty data")
	assert_true(game_state.economy_data.has("delivery"), "Should have delivery data")

func test_invalid_difficulty():
	# Test invalid difficulty input handling
	game_state.set_difficulty("invalid")
	assert_eq(game_state.difficulty, GameState.Difficulty.MIDDLE, "Invalid difficulty should default to middle")

func test_cash_bounds():
	# Test cash bounds checking
	game_state.current_cash = 1000
	game_state.subtract_cash(2000)
	assert_gte(game_state.get_current_cash(), 0, "Cash should never be negative")
	
	game_state.add_cash(-50)  # Negative addition should still increase by absolute value
	assert_gte(game_state.get_current_cash(), 0, "Cash should handle negative additions properly")

func test_day_time_tracking():
	# Test day start time tracking
	game_state.start_day("res://data/levels/suburb_day1.json")
	
	assert_gt(game_state.day_start_time, 0, "Day start time should be recorded")

func test_difficulty_name_conversion():
	# Test internal difficulty name conversion
	game_state.set_difficulty("EASY")  # Test case insensitivity
	assert_eq(game_state.difficulty, GameState.Difficulty.EASY, "Should handle uppercase difficulty names")
	
	game_state.set_difficulty("Hard")  # Test mixed case
	assert_eq(game_state.difficulty, GameState.Difficulty.HARD, "Should handle mixed case difficulty names")

func test_economy_data_fallback():
	# Test fallback behavior when economy data is missing
	game_state.economy_data = {}  # Clear economy data
	
	var multiplier = game_state.get_difficulty_multiplier()
	var density = game_state.get_hazard_density()
	var base_pay = game_state.get_base_pay("food")
	
	# Should not crash and should provide reasonable defaults
	assert_is_not_null(multiplier, "Should provide fallback multiplier")
	assert_is_not_null(density, "Should provide fallback density")
	assert_is_not_null(base_pay, "Should provide fallback base pay")

func test_signal_connections():
	# Test that all expected signals exist
	assert_true(game_state.has_signal("day_completed"), "Should have day_completed signal")
	assert_true(game_state.has_signal("game_over"), "Should have game_over signal")
	assert_true(game_state.has_signal("difficulty_changed"), "Should have difficulty_changed signal")
	assert_true(game_state.has_signal("tone_changed"), "Should have tone_changed signal")

func test_concurrent_cash_operations():
	# Test rapid cash operations
	for i in range(100):
		game_state.add_cash(1)
		game_state.subtract_cash(1)
	
	assert_eq(game_state.get_current_cash(), 0, "Rapid cash operations should result in zero balance")