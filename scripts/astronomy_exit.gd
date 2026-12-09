
extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.name != "Player":
		return

	if not GameState.week4_astronomy_completed:
		return

	GameState.campus_spawn_location = "astronomy"
	get_tree().change_scene_to_file("res://scenes/campus.tscn")
