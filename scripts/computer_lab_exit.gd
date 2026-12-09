
extends Area2D

var exiting: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if exiting:
		return

	if body.name != "Player":
		return

	if not GameState.week6_career_completed:
		return

	exiting = true
	GameState.campus_spawn_location = "career_fair"

	get_tree().call_deferred(
		"change_scene_to_file",
		"res://scenes/campus.tscn"
	)
