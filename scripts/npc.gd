extends StaticBody2D

var player_nearby = false

func _on_area_2d_body_entered(body):
	if body.name == "Player":
		player_nearby = true
		print("Player is near NPC")

func _on_area_2d_body_exited(body):
	if body.name == "Player":
		player_nearby = false
		print("Player left NPC")
		
func _process(delta):
	if player_nearby and Input.is_action_just_pressed("ui_accept"):
		get_node("../DialogueUI").show_dialogue("What's up, how's your final semester going?")
