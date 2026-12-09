
extends Area2D

var entering: bool = false

func _ready():
	monitoring = true
	print("COMPUTER LAB ENTRANCE LOADED")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	print("COMPUTER LAB DETECTED: ", body.name)

	if body.name != "Player":
		return

	if entering:
		return

	entering = true

	print("ENTERING COMPUTER LAB - WEEK ", GameState.current_week)

	get_tree().call_deferred(
		"change_scene_to_file",
		"res://scenes/week6_computer_lab.tscn"
	)
