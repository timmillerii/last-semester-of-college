
extends Area2D

var entering: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" and not entering:
		entering = true
		get_tree().call_deferred(
			"change_scene_to_file",
			"res://scenes/sigma_chi.tscn"
		)
