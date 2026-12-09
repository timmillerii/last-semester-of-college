
extends CanvasLayer

signal choice_selected(choice: int)

@onready var panel = $Panel
@onready var label = $Panel/Label
@onready var choice1 = $Panel/Choice1
@onready var choice2 = $Panel/Choice2

var choice3: Button


func _ready() -> void:
	# Move the dialogue panel higher on screen.
	panel.position = Vector2(175, 365)
	panel.size = Vector2(800, 245)

	# Adjust dialogue text.
	label.position = Vector2(20, 15)
	label.size = Vector2(760, 65)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Arrange the existing choices.
	choice1.position = Vector2(20, 85)
	choice1.size = Vector2(760, 42)

	choice2.position = Vector2(20, 132)
	choice2.size = Vector2(760, 42)

	# Create a third choice automatically.
	choice3 = Button.new()
	choice3.name = "Choice3"
	panel.add_child(choice3)

	choice3.theme = choice2.theme
	choice3.theme_type_variation = choice2.theme_type_variation

	choice3.position = Vector2(20, 179)
	choice3.size = Vector2(760, 42)

	choice3.pressed.connect(_on_choice_3_pressed)

	choice3.hide()
	panel.hide()


func show_dialogue(text: String) -> void:
	label.text = text

	choice1.hide()
	choice2.hide()
	choice3.hide()

	panel.show()


func show_choices(
	text: String,
	option1: String,
	option2: String,
	option3: String = ""
) -> void:
	label.text = text

	choice1.text = option1
	choice2.text = option2

	choice1.show()
	choice2.show()

	if option3 != "":
		choice3.text = option3
		choice3.show()
	else:
		choice3.hide()

	panel.show()


func hide_dialogue() -> void:
	panel.hide()


func _on_choice_1_pressed() -> void:
	choice_selected.emit(1)


func _on_choice_2_pressed() -> void:
	choice_selected.emit(2)


func _on_choice_3_pressed() -> void:
	choice_selected.emit(3)
