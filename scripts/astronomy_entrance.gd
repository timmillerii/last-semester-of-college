
extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name != "Player":
		return

	if GameState.current_week != 4:
		print("Astronomy lab is scheduled for Week 4.")
		return

	if GameState.week4_astronomy_completed:
		print("You already completed the astronomy lab.")
		return

	GameState.campus_spawn_location = "astronomy"
	get_tree().change_scene_to_file("res://scenes/astronomy_classroom.tscn")
