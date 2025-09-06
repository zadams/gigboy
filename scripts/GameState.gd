extends Node

signal day_completed(cash_earned: int)
signal game_over()
signal difficulty_changed(level: String)
signal tone_changed(is_family_friendly: bool)

enum GamePhase { MENU, PLAYING, PHOTO_MODE, RESULTS, BONUS_COURSE }
enum Difficulty { EASY, MIDDLE, HARD }

var current_phase: GamePhase = GamePhase.MENU
var current_day: int = 1
var current_cash: int = 0
var difficulty: Difficulty = Difficulty.MIDDLE
var is_family_friendly: bool = true
var current_level_data: Dictionary = {}
var day_start_time: float = 0.0

const DAYS_PER_WEEK = 7
const ECONOMY_DATA_PATH = "res://data/economy.json"

var economy_data: Dictionary = {}

func _ready():
	load_economy_data()

func load_economy_data():
	if FileAccess.file_exists(ECONOMY_DATA_PATH):
		var file = FileAccess.open(ECONOMY_DATA_PATH, FileAccess.READ)
		var json = JSON.new()
		var parse_result = json.parse(file.get_as_text())
		file.close()
		
		if parse_result == OK:
			economy_data = json.data
		else:
			print("Error parsing economy.json: ", json.error_string)
			_create_default_economy_data()
	else:
		_create_default_economy_data()

func _create_default_economy_data():
	economy_data = {
		"difficulty": {
			"easy": {"payout_mult": 1.0, "hazard_density": 0.7},
			"middle": {"payout_mult": 1.25, "hazard_density": 1.0},
			"hard": {"payout_mult": 1.6, "hazard_density": 1.3}
		},
		"delivery": {
			"base_pay": {"food": 6, "groceries": 8, "pharmacy": 9},
			"tip_window_bonus_s": [10, 6, 3],
			"late_penalty": 4,
			"wrong_address_penalty": 6,
			"photo_ok_bonus": 2,
			"photo_bad_penalty": 2
		}
	}

func start_day(level_path: String) -> void:
	current_phase = GamePhase.PLAYING
	day_start_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
	
	if FileAccess.file_exists(level_path):
		var file = FileAccess.open(level_path, FileAccess.READ)
		var json = JSON.new()
		var parse_result = json.parse(file.get_as_text())
		file.close()
		
		if parse_result == OK:
			current_level_data = json.data
		else:
			print("Error loading level: ", json.error_string)
	else:
		print("Level file not found: ", level_path)

func end_day() -> void:
	current_phase = GamePhase.RESULTS
	day_completed.emit(current_cash)
	
	current_day += 1
	if current_day > DAYS_PER_WEEK:
		game_over.emit()

func add_cash(amount: int) -> void:
	current_cash += amount
	current_cash = max(0, current_cash)

func subtract_cash(amount: int) -> void:
	current_cash -= amount
	current_cash = max(0, current_cash)

func get_current_cash() -> int:
	return current_cash

func set_difficulty(level: String) -> void:
	match level.to_lower():
		"easy":
			difficulty = Difficulty.EASY
		"middle":
			difficulty = Difficulty.MIDDLE
		"hard":
			difficulty = Difficulty.HARD
	
	difficulty_changed.emit(level)

func set_family_mode(enabled: bool) -> void:
	is_family_friendly = enabled
	tone_changed.emit(enabled)

func get_difficulty_multiplier() -> float:
	var difficulty_name = _get_difficulty_name()
	return economy_data.get("difficulty", {}).get(difficulty_name, {}).get("payout_mult", 1.0)

func get_hazard_density() -> float:
	var difficulty_name = _get_difficulty_name()
	return economy_data.get("difficulty", {}).get(difficulty_name, {}).get("hazard_density", 1.0)

func _get_difficulty_name() -> String:
	match difficulty:
		Difficulty.EASY:
			return "easy"
		Difficulty.MIDDLE:
			return "middle"
		Difficulty.HARD:
			return "hard"
		_:
			return "middle"

func get_base_pay(gig_type: String) -> int:
	return economy_data.get("delivery", {}).get("base_pay", {}).get(gig_type, 6)

func enter_photo_mode() -> void:
	current_phase = GamePhase.PHOTO_MODE

func exit_photo_mode() -> void:
	current_phase = GamePhase.PLAYING