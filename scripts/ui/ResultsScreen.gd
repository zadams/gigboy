extends Control

@onready var title_label = $ResultsPanel/TitleLabel
@onready var cash_earned_label = $ResultsPanel/StatsContainer/CashEarned
@onready var total_cash_label = $ResultsPanel/StatsContainer/TotalCash
@onready var orders_completed_label = $ResultsPanel/StatsContainer/OrdersCompleted
@onready var ontime_deliveries_label = $ResultsPanel/StatsContainer/OnTimeDeliveries
@onready var photos_submitted_label = $ResultsPanel/StatsContainer/PhotosSubmitted
@onready var avg_photo_quality_label = $ResultsPanel/StatsContainer/AveragePhotoQuality
@onready var performance_rating_label = $ResultsPanel/StatsContainer/PerformanceRating
@onready var continue_button = $ResultsPanel/ButtonContainer/ContinueButton
@onready var bonus_course_button = $ResultsPanel/ButtonContainer/BonusCourseButton

var day_stats: Dictionary = {}

func display_results(cash_earned: int):
	visible = true
	_calculate_day_stats(cash_earned)
	_update_display()

func _calculate_day_stats(cash_earned: int):
	day_stats = {
		"cash_earned": cash_earned,
		"total_cash": GameState.get_current_cash(),
		"orders_completed": _count_completed_orders(),
		"ontime_deliveries": _count_ontime_deliveries(),
		"photos_submitted": _count_photos_submitted(),
		"avg_photo_quality": _calculate_avg_photo_quality(),
		"performance_rating": _calculate_performance_rating()
	}

func _count_completed_orders() -> int:
	return OrderSystem.completed_orders.size()

func _count_ontime_deliveries() -> int:
	var count = 0
	for order in OrderSystem.completed_orders:
		var current_time = Time.get_time_dict_from_system()["hour"] * 3600.0 + Time.get_time_dict_from_system()["minute"] * 60.0
		if current_time <= order.deadline:
			count += 1
	return count

func _count_photos_submitted() -> int:
	var count = 0
	for order in OrderSystem.completed_orders:
		if order.requires_photo:
			count += 1
	return count

func _calculate_avg_photo_quality() -> float:
	var total_quality = 0.0
	var photo_count = 0
	
	for order in OrderSystem.completed_orders:
		if order.requires_photo:
			# For now, use a placeholder quality score
			# In a full implementation, this would track actual photo scores
			total_quality += 0.7
			photo_count += 1
	
	return total_quality / photo_count if photo_count > 0 else 0.0

func _calculate_performance_rating() -> String:
	var total_orders = OrderSystem.completed_orders.size()
	if total_orders == 0:
		return "No Orders Completed"
	
	var ontime_rate = float(day_stats.ontime_deliveries) / float(total_orders)
	var avg_photo = day_stats.avg_photo_quality
	
	# Calculate overall score
	var score = (ontime_rate * 0.6) + (avg_photo * 0.4)
	
	if score >= 0.8:
		return "Excellent!" if GameState.is_family_friendly else "Crushing it!"
	elif score >= 0.6:
		return "Good Job" if GameState.is_family_friendly else "Solid Work"
	elif score >= 0.4:
		return "Average" if GameState.is_family_friendly else "Meh..."
	else:
		return "Needs Improvement" if GameState.is_family_friendly else "Rough Day"

func _update_display():
	# Update all labels with day stats
	cash_earned_label.text = "Cash Earned: $" + str(day_stats.cash_earned)
	total_cash_label.text = "Total Cash: $" + str(day_stats.total_cash)
	orders_completed_label.text = "Orders Delivered: " + str(day_stats.orders_completed)
	ontime_deliveries_label.text = "On-Time Deliveries: " + str(day_stats.ontime_deliveries)
	photos_submitted_label.text = "Photos Submitted: " + str(day_stats.photos_submitted)
	
	if day_stats.avg_photo_quality > 0:
		avg_photo_quality_label.text = "Average Photo Quality: " + str(int(day_stats.avg_photo_quality * 100)) + "%"
	else:
		avg_photo_quality_label.text = "No Photos Taken"
	
	performance_rating_label.text = "Performance: " + day_stats.performance_rating
	
	# Set performance rating color
	var rating = day_stats.performance_rating
	if rating.contains("Excellent") or rating.contains("Crushing"):
		performance_rating_label.modulate = Color.GREEN
	elif rating.contains("Good") or rating.contains("Solid"):
		performance_rating_label.modulate = Color.YELLOW
	elif rating.contains("Average") or rating.contains("Meh"):
		performance_rating_label.modulate = Color.WHITE
	else:
		performance_rating_label.modulate = Color.ORANGE
	
	# Update title based on day
	if GameState.current_day <= 7:
		title_label.text = "DAY " + str(GameState.current_day - 1) + " COMPLETE"
	else:
		title_label.text = "WEEK COMPLETE"
	
	# Show/hide bonus course button
	bonus_course_button.visible = (GameState.current_day <= 7)

func _on_continue_button_pressed():
	if GameState.current_day > 7:
		# Week complete - could show final results or restart
		_handle_week_complete()
	else:
		# Continue to next day
		_continue_to_next_day()

func _on_bonus_course_button_pressed():
	# Load bonus skills course
	_start_bonus_course()

func _continue_to_next_day():
	visible = false
	
	# Determine next level based on day
	var next_level = ""
	var day_mod = (GameState.current_day - 1) % 7
	
	if day_mod < 3:
		next_level = "res://data/levels/suburb_day" + str(day_mod + 1) + ".json"
	else:
		next_level = "res://data/levels/downtown_day" + str(day_mod + 1) + ".json"
	
	# Start next day
	get_tree().get_first_node_in_group("main").start_day(next_level)

func _start_bonus_course():
	visible = false
	
	# Load bonus skills course
	get_tree().get_first_node_in_group("main").start_bonus_course("res://data/levels/bonus_course.json")

func _handle_week_complete():
	# Show final week summary or return to main menu
	title_label.text = "WEEK COMPLETE!"
	continue_button.text = "Play Again"
	bonus_course_button.visible = false
	
	# Could show total week stats here
	_show_week_summary()

func _show_week_summary():
	# Calculate week totals
	var week_cash = GameState.get_current_cash()
	var week_text = "Week Total: $" + str(week_cash)
	
	# Add week summary label
	var week_label = Label.new()
	week_label.text = week_text
	week_label.theme_override_font_sizes.font_size = 24
	week_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Insert before performance rating
	var stats_container = $ResultsPanel/StatsContainer
	stats_container.add_child(week_label)
	stats_container.move_child(week_label, stats_container.get_child_count() - 3)