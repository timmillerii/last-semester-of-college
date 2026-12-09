
extends Node2D

const REQUIRED_COURSES := [
	"Computer Science",
	"Astronomy"
]

const ELECTIVE_COURSES := [
	"Psychology",
	"Biology",
	"Economics",
	"Philosophy"
]

const LOBBY_SCENE := "res://scenes/goodrich_lobby.tscn"

const BACKGROUND := Color("#101319")
const PANEL_COLOR := Color("#181C24")
const CARD_COLOR := Color("#242C36")
const BORDER_COLOR := Color("#55515A")
const GOLD := Color("#D9BD80")
const TEXT_COLOR := Color("#F1EEE8")
const MUTED := Color("#BCC2CC")
const SCARLET := Color("#A32939")
const GREEN := Color("#77B78B")

var elective_buttons: Array[CheckBox] = []
var status: Label
var confirm_button: Button
var exit_button: Button

var selected_elective: String = ""
var schedule_saved: bool = false
var transitioning: bool = false


func _ready() -> void:
	schedule_saved = GameState.week0_advising_complete

	for course in ELECTIVE_COURSES:
		if GameState.is_enrolled(course):
			selected_elective = course
			break

	_build_ui()
	_update_status()


# ==================================================
# MAIN USER INTERFACE
# ==================================================

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 25
	add_child(canvas)

	var background := ColorRect.new()
	background.color = BACKGROUND
	canvas.add_child(background)

	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	# Center the registration panel.
	var center := CenterContainer.new()
	canvas.add_child(center)

	center.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 610)

	var panel_style := _make_style(
		PANEL_COLOR,
		BORDER_COLOR,
		14
	)

	panel_style.content_margin_left = 24
	panel_style.content_margin_right = 24
	panel_style.content_margin_top = 18
	panel_style.content_margin_bottom = 18

	panel_style.shadow_color = Color(0, 0, 0, 0.45)
	panel_style.shadow_size = 12

	panel.add_theme_stylebox_override(
		"panel",
		panel_style
	)

	center.add_child(panel)

	var main_column := VBoxContainer.new()
	main_column.add_theme_constant_override(
		"separation", 10
	)
	panel.add_child(main_column)

	# ----------------------------------------------
	# WABASH HEADER
	# ----------------------------------------------

	var header := HBoxContainer.new()
	header.add_theme_constant_override(
		"separation", 16
	)
	main_column.add_child(header)

	var logo := PanelContainer.new()
	logo.custom_minimum_size = Vector2(58, 58)

	logo.add_theme_stylebox_override(
		"panel",
		_make_style(SCARLET, SCARLET, 8)
	)

	header.add_child(logo)

	var logo_text := Label.new()
	logo_text.text = "W"
	logo_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	logo_text.add_theme_font_size_override(
		"font_size", 36
	)

	logo_text.add_theme_color_override(
		"font_color", Color.WHITE
	)

	logo.add_child(logo_text)

	var header_text := VBoxContainer.new()
	header_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_text.add_theme_constant_override(
		"separation", 2
	)
	header.add_child(header_text)

	_label(
		header_text,
		"WABASH COLLEGE  |  GOODRICH HALL",
		12,
		GOLD
	)

	_label(
		header_text,
		"Academic Advising",
		28,
		TEXT_COLOR
	)

	var week_label := _label(
		header,
		"WEEK 0",
		13,
		GOLD
	)

	week_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	_add_divider(main_column)

	# ----------------------------------------------
	# SCROLLABLE REGISTRATION CONTENT
	# ----------------------------------------------

	var scroll := ScrollContainer.new()

	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

	scroll.horizontal_scroll_mode = (
		ScrollContainer.SCROLL_MODE_DISABLED
	)

	main_column.add_child(scroll)

	var content := VBoxContainer.new()

	content.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	content.add_theme_constant_override(
		"separation", 7
	)

	scroll.add_child(content)

	if schedule_saved:
		_label(
			content,
			"Your semester schedule is already confirmed.",
			17,
			GREEN
		)

	else:
		_label(
			content,
			"Welcome back for your final semester!",
			18,
			TEXT_COLOR
		)

		_label(
			content,
			"Choose one elective to complete your semester schedule.",
			14,
			MUTED
		)

	# ----------------------------------------------
	# REQUIRED COURSES
	# ----------------------------------------------

	_label(
		content,
		"REQUIRED COURSES",
		13,
		GOLD
	)

	for course in REQUIRED_COURSES:
		var checkbox := CheckBox.new()

		checkbox.text = course
		checkbox.button_pressed = true
		checkbox.disabled = true

		_style_course_checkbox(
			checkbox,
			true
		)

		content.add_child(checkbox)

	# ----------------------------------------------
	# ELECTIVE COURSES
	# ----------------------------------------------

	_label(
		content,
		"SELECT YOUR ELECTIVE",
		13,
		GOLD
	)

	for course in ELECTIVE_COURSES:
		var checkbox := CheckBox.new()

		checkbox.text = course

		checkbox.button_pressed = (
			course == selected_elective
		)

		checkbox.disabled = schedule_saved

		_style_course_checkbox(
			checkbox,
			false
		)

		checkbox.toggled.connect(
			_on_elective_toggled.bind(checkbox)
		)

		content.add_child(checkbox)
		elective_buttons.append(checkbox)

	# ----------------------------------------------
	# SCHEDULE SUMMARY
	# ----------------------------------------------

	_add_divider(main_column)

	var summary_panel := PanelContainer.new()

	var summary_style := _make_style(
		Color("#202630"),
		BORDER_COLOR,
		8
	)

	summary_style.content_margin_left = 14
	summary_style.content_margin_right = 14
	summary_style.content_margin_top = 8
	summary_style.content_margin_bottom = 8

	summary_panel.add_theme_stylebox_override(
		"panel",
		summary_style
	)

	main_column.add_child(summary_panel)

	var summary_content := VBoxContainer.new()

	summary_content.add_theme_constant_override(
		"separation", 4
	)

	summary_panel.add_child(summary_content)

	_label(
		summary_content,
		"YOUR SEMESTER SCHEDULE",
		12,
		GOLD
	)

	status = _label(
		summary_content,
		"",
		15,
		TEXT_COLOR
	)

	# ----------------------------------------------
	# CONFIRMATION BUTTON
	# ----------------------------------------------

	confirm_button = Button.new()

	confirm_button.text = "Confirm Semester Schedule"

	confirm_button.custom_minimum_size = Vector2(
		0, 42
	)

	_style_button(
		confirm_button,
		SCARLET,
		Color("#C33B4C")
	)

	confirm_button.pressed.connect(_confirm)

	main_column.add_child(confirm_button)

	# ----------------------------------------------
	# RETURN BUTTON
	# ----------------------------------------------

	exit_button = Button.new()

	exit_button.text = "Return to Goodrich Hall Lobby"

	exit_button.custom_minimum_size = Vector2(
		0, 38
	)

	_style_button(
		exit_button,
		Color("#292F3A"),
		BORDER_COLOR
	)

	exit_button.pressed.connect(_leave)

	main_column.add_child(exit_button)


# ==================================================
# STYLE HELPERS
# ==================================================

func _make_style(
	background: Color,
	border: Color,
	radius: int
) -> StyleBoxFlat:

	var style := StyleBoxFlat.new()

	style.bg_color = background
	style.border_color = border

	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)

	return style


func _make_course_style(
	background: Color,
	border: Color
) -> StyleBoxFlat:

	var style := _make_style(
		background,
		border,
		6
	)

	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 5
	style.content_margin_bottom = 5

	return style


func _style_course_checkbox(
	checkbox: CheckBox,
	required: bool
) -> void:

	checkbox.custom_minimum_size = Vector2(0, 34)

	checkbox.add_theme_font_size_override(
		"font_size", 16
	)

	checkbox.add_theme_constant_override(
		"h_separation", 10
	)

	checkbox.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	checkbox.add_theme_color_override(
		"font_pressed_color",
		GOLD
	)

	checkbox.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)

	checkbox.add_theme_color_override(
		"font_hover_pressed_color",
		GOLD
	)

	checkbox.add_theme_color_override(
		"font_disabled_color",
		GREEN if required else MUTED
	)

	checkbox.add_theme_stylebox_override(
		"normal",
		_make_course_style(
			CARD_COLOR,
			Color("#45434A")
		)
	)

	checkbox.add_theme_stylebox_override(
		"hover",
		_make_course_style(
			Color("#343C48"),
			GOLD
		)
	)

	checkbox.add_theme_stylebox_override(
		"pressed",
		_make_course_style(
			Color("#38363A"),
			GOLD
		)
	)

	checkbox.add_theme_stylebox_override(
		"hover_pressed",
		_make_course_style(
			Color("#45413B"),
			GOLD
		)
	)

	checkbox.add_theme_stylebox_override(
		"disabled",
		_make_course_style(
			Color("#222D2B") if required else CARD_COLOR,
			Color("#486656") if required else BORDER_COLOR
		)
	)

	checkbox.mouse_default_cursor_shape = (
		Control.CURSOR_ARROW if required
		else Control.CURSOR_POINTING_HAND
	)


func _style_button(
	button: Button,
	background: Color,
	border: Color
) -> void:

	button.add_theme_font_size_override(
		"font_size", 16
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
		TEXT_COLOR
	)

	button.add_theme_color_override(
		"font_disabled_color",
		Color("#777D87")
	)

	button.add_theme_stylebox_override(
		"normal",
		_make_style(
			background,
			border,
			8
		)
	)

	button.add_theme_stylebox_override(
		"hover",
		_make_style(
			background.lightened(0.15),
			GOLD,
			8
		)
	)

	button.add_theme_stylebox_override(
		"pressed",
		_make_style(
			background.darkened(0.15),
			GOLD,
			8
		)
	)

	button.add_theme_stylebox_override(
		"disabled",
		_make_style(
			Color("#252932"),
			Color("#3B4049"),
			8
		)
	)

	button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)


func _add_divider(parent: Node) -> void:
	var divider := ColorRect.new()

	divider.custom_minimum_size = Vector2(0, 1)
	divider.color = Color("#45434A")

	divider.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	parent.add_child(divider)


func _label(
	parent: Node,
	message: String,
	font_size: int,
	color: Color = TEXT_COLOR
) -> Label:

	var new_label := Label.new()

	new_label.text = message

	new_label.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	new_label.add_theme_font_size_override(
		"font_size",
		font_size
	)

	new_label.add_theme_color_override(
		"font_color",
		color
	)

	parent.add_child(new_label)

	return new_label


# ==================================================
# ELECTIVE SELECTION
# ==================================================

func _on_elective_toggled(
	pressed: bool,
	chosen: CheckBox
) -> void:

	if schedule_saved:
		return

	if pressed:
		selected_elective = chosen.text

		for checkbox in elective_buttons:
			if checkbox != chosen:
				checkbox.set_pressed_no_signal(false)

	elif selected_elective == chosen.text:
		selected_elective = ""

	_update_status()


# ==================================================
# SCHEDULE STATUS
# ==================================================

func _update_status() -> void:

	if schedule_saved:
		status.text = (
			"Schedule confirmed!\n"
			+ "Computer Science, Astronomy, and "
			+ selected_elective
			+ "."
		)

		status.add_theme_color_override(
			"font_color",
			GREEN
		)

		confirm_button.disabled = true
		confirm_button.text = "Schedule Confirmed"

	elif selected_elective == "":
		status.text = (
			"Select one elective to complete "
			+ "your three-course schedule."
		)

		status.add_theme_color_override(
			"font_color",
			MUTED
		)

		confirm_button.disabled = true
		confirm_button.text = "Confirm Semester Schedule"

	else:
		status.text = (
			"Computer Science, Astronomy, and "
			+ selected_elective
		)

		status.add_theme_color_override(
			"font_color",
			TEXT_COLOR
		)

		confirm_button.disabled = false
		confirm_button.text = "Confirm Semester Schedule"

	# Highlight the selected elective.
	for checkbox in elective_buttons:

		if checkbox.text == selected_elective:

			checkbox.add_theme_stylebox_override(
				"disabled",
				_make_course_style(
					Color("#38363A"),
					GOLD
				)
			)

			checkbox.add_theme_color_override(
				"font_disabled_color",
				GOLD
			)

		else:

			checkbox.add_theme_stylebox_override(
				"disabled",
				_make_course_style(
					CARD_COLOR,
					BORDER_COLOR
				)
			)

			checkbox.add_theme_color_override(
				"font_disabled_color",
				MUTED
			)


# ==================================================
# CONFIRM SEMESTER SCHEDULE
# ==================================================

func _confirm() -> void:

	if schedule_saved or selected_elective == "":
		return

	var chosen: Array[String] = [
		"Computer Science",
		"Astronomy",
		selected_elective
	]

	if GameState.enroll_in_courses(chosen):

		schedule_saved = true

		for checkbox in elective_buttons:
			checkbox.disabled = true

		_update_status()


# ==================================================
# RETURN TO GOODRICH LOBBY
# ==================================================

func _leave() -> void:

	if transitioning:
		return

	transitioning = true

	get_tree().call_deferred(
		"change_scene_to_file",
		LOBBY_SCENE
	)


func _draw() -> void:

	draw_rect(
		Rect2(0, 0, 1152, 648),
		BACKGROUND
	)
