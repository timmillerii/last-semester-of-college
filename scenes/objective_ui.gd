
extends CanvasLayer

@onready var objective_label = $ObjectiveLabel

func _process(_delta):
	objective_label.text = GameState.get_objective()
