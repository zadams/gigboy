extends Node2D

@export var subscriber: bool = true
@export var house_number: int = 101
var has_been_hit: bool = false

func _ready():
	# Connect the StaticBody2D collision
	var area = $House1Area if has_node("House1Area") else $House2Area
	if area:
		area.add_to_group("houses")
		# Store reference to parent house
		area.set_meta("house", self)

func hit_by_paper(paper):
	if has_been_hit:
		return
		
	has_been_hit = true
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		if subscriber:
			player.add_score(100)  # Good delivery
			print("Good delivery to subscriber house ", house_number, "!")
		else:
			player.add_score(-50)  # Hit non-subscriber
			print("Hit non-subscriber house ", house_number, " - points deducted!")
	
	# Visual feedback
	var mailbox = $House1Mailbox if has_node("House1Mailbox") else $House2Mailbox
	if mailbox:
		mailbox.modulate = Color.GREEN if subscriber else Color.RED
		
		var tween = create_tween()
		tween.tween_property(mailbox, "modulate", Color.WHITE, 2.0)