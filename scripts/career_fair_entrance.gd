
extends Area2D

var entering: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name != "Player":
		return

	if entering:
		return

	var target_scene: String = ""

	if GameState.current_week == 5 and not GameState.week5_career_completed:
		target_scene = "res://scenes/Career_Fair.tscn"

	elif GameState.current_week == 6 and not GameState.week6_career_completed:
		target_scene = "res://scenes/week_6_computer_lab.tscn"

	else:
		return

	entering = true
	GameState.campus_spawn_location = "career_fair"

	get_tree().call_deferred("change_scene_to_file", target_scene)
