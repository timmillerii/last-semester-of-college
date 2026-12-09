
extends Control

@onready var title_label = $VBoxContainer/TitleLabel
@onready var name_input = $VBoxContainer/NameInput
@onready var skin_tone = $VBoxContainer/SkinTone
@onready var hairstyle = $VBoxContainer/Hairstyle
@onready var hair_color = $VBoxContainer/HairColor
@onready var outfit = $VBoxContainer/Outfit
@onready var start_button = $VBoxContainer/StartButton

const FIRST_SCENE = "res://scenes/campus.tscn"

const GOLD = Color("#D9BD80")
const SCARLET = Color("#A52A36")
const TEXT_COLOR = Color("#F1EEE8")
const MUTED = Color("#BCC2CC")
const BACKGROUND = Color("#10151E")
const CARD_COLOR = Color("#1C222D")
const FIELD_COLOR = Color("#292F3A")
const BORDER_COLOR = Color("#454B58")


func _ready() -> void:
	title_label.text = "Create Your Character"
	name_input.placeholder_text = "Enter your name"

	add_options(skin_tone, [
		"Skin Tone: Light",
		"Skin Tone: Medium",
		"Skin Tone: Tan",
		"Skin Tone: Dark"
	])

	add_options(hairstyle, [
		"Hairstyle: Short",
		"Hairstyle: Medium",
		"Hairstyle: Long",
		"Hairstyle: Buzz Cut"
	])

	add_options(hair_color, [
		"Hair Color: Black",
		"Hair Color: Brown",
		"Hair Color: Blonde",
		"Hair Color: Red"
	])

	add_options(outfit, [
		"Outfit: Casual",
		"Outfit: Athletic",
		"Outfit: Formal",
		"Outfit: Hoodie"
	])

	start_button.text = "Begin Semester  →"

	if not start_button.pressed.is_connected(_on_start_pressed):
		start_button.pressed.connect(_on_start_pressed)

	_create_new_layout()


# ==================================================
# BACKGROUND AND MAIN LAYOUT
# ==================================================

func _create_new_layout() -> void:
	var original_container: Control = $VBoxContainer

	# Full-screen background.
	var background := ColorRect.new()
	background.color = BACKGROUND
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(background)

	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	move_child(background, 0)

	# Decorative scarlet stripe at the top.
	var top_stripe := ColorRect.new()
	top_stripe.color = SCARLET
	top_stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(top_stripe)

	top_stripe.set_anchors_preset(
		Control.PRESET_TOP_WIDE
	)

	top_stripe.offset_bottom = 6

	# Decorative gold stripe at the bottom.
	var bottom_stripe := ColorRect.new()
	bottom_stripe.color = GOLD
	bottom_stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(bottom_stripe)

	bottom_stripe.set_anchors_preset(
		Control.PRESET_BOTTOM_WIDE
	)

	bottom_stripe.offset_top = -3

	# Center everything on the screen.
	var center := CenterContainer.new()

	add_child(center)

	center.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# Main vertical layout.
	var main := VBoxContainer.new()

	main.custom_minimum_size = Vector2(620, 0)

	main.add_theme_constant_override(
		"separation",
		10
	)

	center.add_child(main)

	# College name.
	_add_text(
		main,
		"W A B A S H   C O L L E G E",
		14,
		GOLD
	)

	# Main game title.
	_add_text(
		main,
		"Last Semester of College",
		38,
		TEXT_COLOR
	)

	# Game subtitle.
	_add_text(
		main,
		"Your semester. Your choices. Your future.",
		17,
		MUTED
	)

	_add_space(main, 8)

	# Character creation card.
	var card := PanelContainer.new()

	card.add_theme_stylebox_override(
		"panel",
		_card_style()
	)

	main.add_child(card)

	var content := VBoxContainer.new()

	content.add_theme_constant_override(
		"separation",
		10
	)

	card.add_child(content)

	# Existing character creation title.
	title_label.reparent(content, false)

	title_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	title_label.add_theme_font_size_override(
		"font_size",
		26
	)

	title_label.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	_add_text(
		content,
		"Customize your student before beginning your journey.",
		14,
		MUTED
	)

	_add_separator(content)

	# Name input.
	var name_heading := Label.new()
	name_heading.text = "STUDENT NAME"

	name_heading.add_theme_font_size_override(
		"font_size",
		12
	)

	name_heading.add_theme_color_override(
		"font_color",
		GOLD
	)

	content.add_child(name_heading)

	name_input.reparent(content, false)

	name_input.custom_minimum_size = Vector2(0, 44)

	name_input.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	_style_name_input()

	# Two-column customization layout.
	var grid := GridContainer.new()
	grid.columns = 2

	grid.add_theme_constant_override(
		"h_separation",
		14
	)

	grid.add_theme_constant_override(
		"v_separation",
		12
	)

	content.add_child(grid)

	_add_option_field(
		grid,
		hairstyle,
		"HAIRSTYLE"
	)

	_add_option_field(
		grid,
		skin_tone,
		"SKIN TONE"
	)

	_add_option_field(
		grid,
		hair_color,
		"HAIR COLOR"
	)

	_add_option_field(
		grid,
		outfit,
		"OUTFIT"
	)

	_add_space(content, 4)

	# Begin Semester button.
	start_button.reparent(content, false)

	start_button.custom_minimum_size = (
		Vector2(0, 50)
	)

	start_button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	_style_start_button()
	# Continue Saved Game button.
	var continue_button := Button.new()
	continue_button.text = "Continue Saved Game"
	continue_button.custom_minimum_size = Vector2(0, 44)

	continue_button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	continue_button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	continue_button.add_theme_font_size_override(
		"font_size", 18
	)

	continue_button.add_theme_color_override(
		"font_color", GOLD
	)

	continue_button.add_theme_stylebox_override(
		"normal",
		_field_style(FIELD_COLOR, GOLD)
	)

	continue_button.add_theme_stylebox_override(
		"hover",
		_field_style(Color("#353D4A"), GOLD)
	)

	continue_button.add_theme_stylebox_override(
		"pressed",
		_field_style(Color("#454D59"), GOLD)
	)

	continue_button.add_theme_stylebox_override(
		"disabled",
		_field_style(Color("#20242C"), BORDER_COLOR)
	)

	continue_button.disabled = not GameState.has_saved_game()

	continue_button.pressed.connect(_on_continue_pressed)

	content.add_child(continue_button)

	# Footer.
	_add_text(
		main,
		"Every decision shapes your story.",
		13,
		MUTED
	)

	# All original controls have been moved.
	original_container.hide()


# ==================================================
# CUSTOMIZATION FIELDS
# ==================================================

func _add_option_field(
	parent: GridContainer,
	button: OptionButton,
	heading_text: String
) -> void:

	var field := VBoxContainer.new()

	field.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	field.add_theme_constant_override(
		"separation",
		5
	)

	parent.add_child(field)

	var heading := Label.new()
	heading.text = heading_text

	heading.add_theme_font_size_override(
		"font_size",
		12
	)

	heading.add_theme_color_override(
		"font_color",
		GOLD
	)

	field.add_child(heading)

	button.reparent(field, false)

	button.custom_minimum_size = (
		Vector2(250, 44)
	)

	button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	# Remove repeated category names.
	for i in range(button.item_count):
		var item_text: String = button.get_item_text(i)
		var colon: int = item_text.find(":")

		if colon >= 0:
			button.set_item_text(
				i,
				item_text.substr(colon + 1).strip_edges()
			)

	_style_option_button(button)


# ==================================================
# SHARED UI ELEMENTS
# ==================================================

func _add_text(
	parent: VBoxContainer,
	text: String,
	font_size: int,
	color: Color
) -> void:

	var new_label := Label.new()
	new_label.text = text

	new_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	new_label.add_theme_font_size_override(
		"font_size",
		font_size
	)

	new_label.add_theme_color_override(
		"font_color",
		color
	)

	new_label.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	parent.add_child(new_label)


func _add_space(
	parent: VBoxContainer,
	height: float
) -> void:

	var space := Control.new()

	space.custom_minimum_size = (
		Vector2(0, height)
	)

	space.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	parent.add_child(space)


func _add_separator(parent: VBoxContainer) -> void:
	var line := ColorRect.new()

	line.color = BORDER_COLOR
	line.custom_minimum_size = Vector2(0, 1)

	line.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	parent.add_child(line)


# ==================================================
# PANEL AND FIELD STYLES
# ==================================================

func _card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()

	style.bg_color = CARD_COLOR
	style.border_color = Color("#82745A")

	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(22)

	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 6)

	return style


func _field_style(
	background_color: Color,
	border_color: Color
) -> StyleBoxFlat:

	var style := StyleBoxFlat.new()

	style.bg_color = background_color
	style.border_color = border_color

	style.set_border_width_all(1)
	style.set_corner_radius_all(7)

	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8

	return style


# ==================================================
# NAME INPUT STYLING
# ==================================================

func _style_name_input() -> void:
	name_input.add_theme_font_size_override(
		"font_size",
		18
	)

	name_input.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	name_input.add_theme_color_override(
		"font_placeholder_color",
		Color("#89919E")
	)

	name_input.add_theme_color_override(
		"caret_color",
		GOLD
	)

	name_input.add_theme_stylebox_override(
		"normal",
		_field_style(
			FIELD_COLOR,
			BORDER_COLOR
		)
	)

	name_input.add_theme_stylebox_override(
		"focus",
		_field_style(
			Color("#303744"),
			GOLD
		)
	)


# ==================================================
# DROPDOWN STYLING
# ==================================================

func _style_option_button(button: OptionButton) -> void:
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT

	button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	button.add_theme_font_size_override(
		"font_size",
		17
	)

	button.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	button.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)

	button.add_theme_stylebox_override(
		"normal",
		_field_style(
			FIELD_COLOR,
			BORDER_COLOR
		)
	)

	button.add_theme_stylebox_override(
		"hover",
		_field_style(
			Color("#353D4A"),
			GOLD
		)
	)

	button.add_theme_stylebox_override(
		"pressed",
		_field_style(
			Color("#3D4552"),
			GOLD
		)
	)

	# Style the dropdown popup itself.
	var popup: PopupMenu = button.get_popup()

	popup.add_theme_font_size_override(
		"font_size",
		17
	)

	popup.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	popup.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)

	popup.add_theme_constant_override(
		"v_separation",
		10
	)

	popup.add_theme_stylebox_override(
		"panel",
		_field_style(
			CARD_COLOR,
			BORDER_COLOR
		)
	)

	popup.add_theme_stylebox_override(
		"hover",
		_field_style(
			Color("#454D59"),
			GOLD
		)
	)


# ==================================================
# BEGIN SEMESTER BUTTON
# ==================================================

func _style_start_button() -> void:
	start_button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	start_button.add_theme_font_size_override(
		"font_size",
		20
	)

	start_button.add_theme_color_override(
		"font_color",
		Color.WHITE
	)

	start_button.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)

	start_button.add_theme_stylebox_override(
		"normal",
		_field_style(
			SCARLET,
			Color("#C04B54")
		)
	)

	start_button.add_theme_stylebox_override(
		"hover",
		_field_style(
			Color("#C13B48"),
			GOLD
		)
	)

	start_button.add_theme_stylebox_override(
		"pressed",
		_field_style(
			Color("#801E29"),
			GOLD
		)
	)


# ==================================================
# ORIGINAL CHARACTER CREATION LOGIC
# ==================================================

func add_options(
	button: OptionButton,
	choices: Array
) -> void:

	button.clear()

	for choice in choices:
		button.add_item(choice)

	button.select(0)


func _on_start_pressed() -> void:
	var player_name: String = (
		name_input.text.strip_edges()
	)

	if player_name.is_empty():
		player_name = "Student"

	GameState.player_name = player_name
	GameState.player_skin_tone = skin_tone.selected
	GameState.player_hairstyle = hairstyle.selected
	GameState.player_hair_color = hair_color.selected
	GameState.player_outfit = outfit.selected

	get_tree().change_scene_to_file(FIRST_SCENE)
func _on_continue_pressed() -> void:
	if GameState.load_game():
		print("Continuing saved semester.")
	else:
		var error_dialog := AcceptDialog.new()
		error_dialog.title = "Unable to Load"
		error_dialog.dialog_text = (
			"Your saved game could not be loaded."
		)
		add_child(error_dialog)
		error_dialog.popup_centered()
