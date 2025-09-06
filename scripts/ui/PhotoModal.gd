extends Control

@onready var viewport_container = $PhoneFrame/ViewportContainer
@onready var sub_viewport = $PhoneFrame/ViewportContainer/SubViewport
@onready var capture_preview = $PhoneFrame/ViewportContainer/CapturePreview
@onready var quality_label = $PhoneFrame/QualityDisplay/QualityLabel
@onready var retake_button = $PhoneFrame/ButtonPanel/ButtonContainer/RetakeButton
@onready var capture_button = $PhoneFrame/ButtonPanel/ButtonContainer/CaptureButton
@onready var submit_button = $PhoneFrame/ButtonPanel/ButtonContainer/SubmitButton
@onready var instructions = $Instructions

var current_photo: ImageTexture
var current_quality: float = 0.0
var has_captured: bool = false

func _ready():
	# Connect to PhotoSystem signals
	PhotoSystem.photo_captured.connect(_on_photo_captured)
	PhotoSystem.photo_modal_opened.connect(_on_photo_modal_opened)
	PhotoSystem.photo_modal_closed.connect(_on_photo_modal_closed)
	
	# Initial button states
	submit_button.disabled = true
	retake_button.disabled = true

func show_modal():
	visible = true
	has_captured = false
	current_photo = null
	current_quality = 0.0
	
	# Reset button states
	capture_button.disabled = false
	submit_button.disabled = true
	retake_button.disabled = true
	
	# Update quality display
	quality_label.text = "Quality: --"
	quality_label.modulate = Color.WHITE
	
	# Clear preview
	capture_preview.texture = null
	
	# Show instructions based on family mode
	_update_instructions()

func hide_modal():
	visible = false

func _update_instructions():
	if GameState.is_family_friendly:
		instructions.text = "Frame the delivery location and capture photo"
	else:
		instructions.text = "Get a good shot of the delivery spot"

func _on_capture_button_pressed():
	# Trigger photo capture through PhotoSystem
	var quality = PhotoSystem.capture_photo()
	
	# The actual capture will be handled by _on_photo_captured signal
	capture_button.disabled = true

func _on_retake_button_pressed():
	PhotoSystem.retake_photo()
	
	# Reset UI state
	has_captured = false
	current_photo = null
	current_quality = 0.0
	capture_preview.texture = null
	
	# Update buttons
	capture_button.disabled = false
	submit_button.disabled = true
	retake_button.disabled = true
	
	# Update quality display
	quality_label.text = "Quality: --"
	quality_label.modulate = Color.WHITE

func _on_submit_button_pressed():
	if has_captured:
		PhotoSystem.submit_photo()
		# The modal will be closed by PhotoSystem

func _on_close_button_pressed():
	PhotoSystem.close_photo_modal()

func _on_photo_captured(image: ImageTexture, score: float):
	current_photo = image
	current_quality = score
	has_captured = true
	
	# Display the captured photo
	capture_preview.texture = image
	
	# Update quality display
	quality_label.text = "Quality: " + str(int(score * 100)) + "%"
	quality_label.modulate = PhotoSystem.get_quality_color(score)
	
	# Update buttons
	capture_button.disabled = false
	submit_button.disabled = false
	retake_button.disabled = false
	
	# Show quality feedback
	_show_quality_feedback(score)

func _show_quality_feedback(score: float):
	var feedback_text = PhotoSystem.get_quality_description(score)
	var feedback_color = PhotoSystem.get_quality_color(score)
	
	# Create temporary feedback label
	var feedback_label = Label.new()
	feedback_label.text = feedback_text
	feedback_label.modulate = feedback_color
	feedback_label.theme_override_font_sizes.font_size = 18
	feedback_label.position = Vector2(size.x * 0.5 - 80, size.y * 0.2)
	add_child(feedback_label)
	
	# Animate feedback
	var tween = create_tween()
	tween.parallel().tween_property(feedback_label, "position", feedback_label.position + Vector2(0, -30), 2.0)
	tween.parallel().tween_property(feedback_label, "modulate", Color.TRANSPARENT, 2.0)
	tween.tween_callback(feedback_label.queue_free)

func _on_photo_modal_opened():
	# Additional setup when modal opens
	pass

func _on_photo_modal_closed():
	hide_modal()

func _input(event):
	if not visible:
		return
	
	# Handle keyboard shortcuts
	if event.is_action_pressed("ui_cancel"):
		_on_close_button_pressed()
	elif event.is_action_pressed("ui_accept") and not submit_button.disabled:
		_on_submit_button_pressed()
	elif event.is_action_pressed("take_photo") and not capture_button.disabled:
		_on_capture_button_pressed()