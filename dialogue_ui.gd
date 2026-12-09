
extends CanvasLayer

signal choice_selected(choice: int)

@onready var panel = $Panel
@onready var label = $Panel/Label
@onready var choice1 = $Panel/Choice1
@onready var choice2 = $Panel/Choice2

var choice3: Button
var speaker_label: Label
var instruction_label: Label
var divider: ColorRect

const GOLD = Color("#D9BD80")
const TEXT_COLOR = Color("#F1EEE8")
const MUTED = Color("#BCC2CC")
const BORDER_COLOR = Color("#55515A")


func _ready() -> void:
	# Keep dialogue above the other HUD elements.
	layer = 10

	# Main dialogue panel.
	panel.position = Vector2(175, 365)
	panel.size = Vector2(800, 265)

	var panel_style := StyleBoxFlat.new()

	panel_style.bg_color = Color(
		0.075, 0.09, 0.125, 0.98
	)

	panel_style.border_color = GOLD
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(10)

	panel_style.shadow_color = Color(
		0, 0, 0, 0.35
	)

	panel_style.shadow_size = 8
	panel_style.shadow_offset = Vector2(3, 5)

	panel.add_theme_stylebox_override(
		"panel",
		panel_style
	)

	# Speaker name.
	speaker_label = Label.new()
	speaker_label.name = "SpeakerLabel"

	speaker_label.position = Vector2(20, 10)
	speaker_label.size = Vector2(760, 25)

	speaker_label.add_theme_font_size_override(
		"font_size",
		19
	)

	speaker_label.add_theme_color_override(
		"font_color",
		GOLD
	)

	speaker_label.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	panel.add_child(speaker_label)

	# Decorative divider.
	divider = ColorRect.new()

	divider.position = Vector2(20, 40)
	divider.size = Vector2(760, 1)
	divider.color = Color("#45434A")

	divider.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	panel.add_child(divider)

	# Main dialogue text.
	label.position = Vector2(20, 50)
	label.size = Vector2(760, 75)

	label.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	label.vertical_alignment = (
		VERTICAL_ALIGNMENT_TOP
	)

	label.add_theme_font_size_override(
		"font_size",
		17
	)

	label.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	label.add_theme_constant_override(
		"line_spacing",
		4
	)

	label.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	# Create the third choice.
	choice3 = Button.new()
	choice3.name = "Choice3"

	panel.add_child(choice3)

	choice3.theme = choice2.theme

	choice3.theme_type_variation = (
		choice2.theme_type_variation
	)

	choice3.pressed.connect(
		_on_choice_3_pressed
	)

	# Style all three response buttons.
	_style_choice_button(choice1)
	_style_choice_button(choice2)
	_style_choice_button(choice3)

	# Continue / response instructions.
	instruction_label = Label.new()

	instruction_label.name = "InstructionLabel"

	instruction_label.size = Vector2(760, 20)

	instruction_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_RIGHT
	)

	instruction_label.add_theme_font_size_override(
		"font_size",
		12
	)

	instruction_label.add_theme_color_override(
		"font_color",
		MUTED
	)

	instruction_label.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	panel.add_child(instruction_label)

	choice1.hide()
	choice2.hide()
	choice3.hide()

	panel.hide()


# ==================================================
# BUTTON APPEARANCE
# ==================================================

func _button_style(
	background: Color,
	border: Color
) -> StyleBoxFlat:

	var style := StyleBoxFlat.new()

	style.bg_color = background
	style.border_color = border

	style.set_border_width_all(1)
	style.set_corner_radius_all(6)

	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8

	return style


func _style_choice_button(button: Button) -> void:
	button.size = Vector2(760, 42)

	button.alignment = HORIZONTAL_ALIGNMENT_LEFT

	button.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	button.focus_mode = Control.FOCUS_NONE

	button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	button.add_theme_font_size_override(
		"font_size",
		16
	)

	button.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	button.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)

	button.add_theme_color_override(
		"font_pressed_color",
		GOLD
	)

	button.add_theme_stylebox_override(
		"normal",
		_button_style(
			Color("#292F3A"),
			BORDER_COLOR
		)
	)

	button.add_theme_stylebox_override(
		"hover",
		_button_style(
			Color("#3B4350"),
			GOLD
		)
	)

	button.add_theme_stylebox_override(
		"pressed",
		_button_style(
			Color("#454D59"),
			GOLD
		)
	)


# ==================================================
# SPEAKER NAME AND DIALOGUE TEXT
# ==================================================

func _set_dialogue_text(text: String) -> void:
	var colon_position: int = text.find(":")

	speaker_label.text = "CONVERSATION"
	label.text = text

	# Separate a speaker's name from their dialogue.
	if colon_position > 0 and colon_position <= 30:

		var possible_speaker: String = (
			text.substr(0, colon_position).strip_edges()
		)

		if not possible_speaker.contains("\n"):

			var known_speakers: Array[String] = [
				"Carl",
				"Brooke",
				"You",
				"Advisor",
				"Professor",
				"Recruiter",
				"Summit Technologies",
				"Harbor Solutions"
			]

			if possible_speaker in known_speakers:
				speaker_label.text = possible_speaker

				label.text = (
					text.substr(
						colon_position + 1
					).strip_edges()
				)


# ==================================================
# AUTOMATIC PANEL SIZING
# ==================================================

func _resize_dialogue(number_of_choices: int) -> void:
	# Calculate how much room the dialogue needs.
	label.size = Vector2(760, 0)

	var text_height: float = maxf(
		45.0,
		label.get_minimum_size().y
	)

	label.size = Vector2(
		760,
		text_height
	)

	var next_y: float = 50.0 + text_height + 12.0

	# Position each available response.
	if number_of_choices >= 1:
		choice1.position = Vector2(20, next_y)

		choice1.size = Vector2(
			760,
			maxf(42.0, choice1.get_minimum_size().y)
		)

		next_y += choice1.size.y + 6.0

	if number_of_choices >= 2:
		choice2.position = Vector2(20, next_y)

		choice2.size = Vector2(
			760,
			maxf(42.0, choice2.get_minimum_size().y)
		)

		next_y += choice2.size.y + 6.0

	if number_of_choices >= 3:
		choice3.position = Vector2(20, next_y)

		choice3.size = Vector2(
			760,
			maxf(42.0, choice3.get_minimum_size().y)
		)

		next_y += choice3.size.y + 6.0

	# Position the instruction at the bottom.
	instruction_label.position = Vector2(
		20,
		next_y + 2
	)

	var panel_height: float = next_y + 35.0

	panel.size = Vector2(
		800,
		panel_height
	)

	# Keep the panel centered near the bottom.
	var viewport_size: Vector2 = (
		get_viewport().get_visible_rect().size
	)

	panel.position = Vector2(
		(viewport_size.x - 800.0) / 2.0,
		maxf(
			12.0,
			viewport_size.y - panel_height - 18.0
		)
	)


# ==================================================
# STANDARD DIALOGUE
# ==================================================

func show_dialogue(text: String) -> void:
	_set_dialogue_text(text)

	choice1.hide()
	choice2.hide()
	choice3.hide()

	instruction_label.text = (
		"Press Enter to continue"
	)

	panel.show()

	_resize_dialogue(0)


# ==================================================
# PLAYER DECISIONS
# ==================================================

func show_choices(
	text: String,
	option1: String,
	option2: String,
	option3: String = ""
) -> void:

	_set_dialogue_text(text)

	choice1.text = "01   " + option1
	choice2.text = "02   " + option2

	choice1.show()
	choice2.show()

	var number_of_choices: int = 2

	if option3 != "":
		choice3.text = "03   " + option3
		choice3.show()

		number_of_choices = 3

	else:
		choice3.hide()

	instruction_label.text = (
		"Select a response"
	)

	panel.show()

	_resize_dialogue(number_of_choices)


# ==================================================
# CLOSE DIALOGUE
# ==================================================

func hide_dialogue() -> void:
	panel.hide()


# ==================================================
# CHOICE SIGNALS
# ==================================================

func _on_choice_1_pressed() -> void:
	choice_selected.emit(1)


func _on_choice_2_pressed() -> void:
	choice_selected.emit(2)


func _on_choice_3_pressed() -> void:
	choice_selected.emit(3)
