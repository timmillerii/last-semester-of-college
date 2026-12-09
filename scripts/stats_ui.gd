
extends CanvasLayer

@onready var stress_label: Label = $StatsPanel/StressLabel
@onready var graduation_label: Label = $StatsPanel/GraduationLabel
@onready var career_label: Label = $StatsPanel/CareerLabel
@onready var social_label: Label = $StatsPanel/SocialLabel
@onready var money_label: Label = $StatsPanel/MoneyLabel
@onready var date_label: Label = $StatsPanel/DateLabel
@onready var cs_project_label: Label = $StatsPanel/CSProjectLabel
@onready var brooke_label: Label = $StatsPanel/BrookeLabel

var carl_label: Label
var objective_panel: PanelContainer
var objective_label: Label
var last_objective: String = ""

var stress_bar: ProgressBar
var graduation_bar: ProgressBar
var career_bar: ProgressBar
var social_bar: ProgressBar
var project_bar: ProgressBar
var brooke_bar: ProgressBar

var brooke_row: VBoxContainer
var hud_content: VBoxContainer
var hud_details: VBoxContainer

var hud_panel: PanelContainer
var hud_toggle_button: Button
var hud_collapsed: bool = false

const PANEL_COLOR = Color("#181C24")
const BORDER_COLOR = Color("#55515A")
const GOLD = Color("#D9BD80")
const TEXT_COLOR = Color("#F1EEE8")
const MUTED = Color("#BCC2CC")
const GREEN = Color("#77B78B")
const BLUE = Color("#719DD5")
const PURPLE = Color("#B29AD9")
const TEAL = Color("#62B9BA")
const RED = Color("#D76B6B")
const PINK = Color("#D98CA8")


func _ready() -> void:
	_create_hud()
	_create_objective_panel()
	_update_objective()


# ==================================================
# SHARED UI STYLING
# ==================================================

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()

	style.bg_color = Color(0.075, 0.09, 0.125, 0.96)
	style.border_color = BORDER_COLOR
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.set_content_margin_all(12)

	style.shadow_color = Color(0, 0, 0, 0.25)
	style.shadow_size = 5
	style.shadow_offset = Vector2(3, 4)

	return style


func _style_label(
	label: Label,
	font_size: int,
	color: Color
) -> void:
	label.add_theme_font_size_override(
		"font_size",
		font_size
	)

	label.add_theme_color_override(
		"font_color",
		color
	)

	label.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _section_title(
	parent: VBoxContainer,
	title_text: String
) -> void:
	var heading := Label.new()
	heading.text = title_text

	_style_label(heading, 12, GOLD)

	parent.add_child(heading)


func _separator(parent: VBoxContainer) -> void:
	var line := ColorRect.new()

	line.color = Color("#3C414B")
	line.custom_minimum_size = Vector2(0, 1)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE

	parent.add_child(line)


func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(3)

	return style


func _create_bar(color: Color) -> ProgressBar:
	var bar := ProgressBar.new()

	bar.min_value = 0
	bar.max_value = 100
	bar.step = 1
	bar.show_percentage = false

	bar.custom_minimum_size = Vector2(0, 6)

	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	bar.add_theme_stylebox_override(
		"background",
		_bar_style(Color("#353B46"))
	)

	bar.add_theme_stylebox_override(
		"fill",
		_bar_style(color)
	)

	return bar


func _move_label(
	label: Label,
	parent: Control
) -> void:
	label.reparent(parent, false)

	label.set_anchors_and_offsets_preset(
		Control.PRESET_TOP_LEFT
	)

	label.custom_minimum_size = Vector2.ZERO

	label.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	_style_label(label, 14, TEXT_COLOR)


func _create_stat(
	label: Label,
	color: Color
) -> ProgressBar:
	var row := VBoxContainer.new()

	row.add_theme_constant_override(
		"separation",
		3
	)

	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	hud_details.add_child(row)

	_move_label(label, row)

	var bar := _create_bar(color)
	row.add_child(bar)

	return bar


# ==================================================
# MAIN HUD
# ==================================================

func _create_hud() -> void:
	var original_panel: Control = $StatsPanel

	hud_panel = PanelContainer.new()

	hud_panel.name = "ModernHUD"
	hud_panel.position = Vector2(12, 12)

	hud_panel.custom_minimum_size = Vector2(
		265,
		0
	)

	hud_panel.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	hud_panel.add_theme_stylebox_override(
		"panel",
		_panel_style()
	)

	add_child(hud_panel)

	hud_content = VBoxContainer.new()

	hud_content.add_theme_constant_override(
		"separation",
		7
	)

	hud_content.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	hud_panel.add_child(hud_content)

	# Game title and collapse button.
	var header := HBoxContainer.new()

	header.mouse_filter = Control.MOUSE_FILTER_IGNORE

	header.add_theme_constant_override(
		"separation",
		6
	)

	hud_content.add_child(header)

	var game_title := Label.new()

	game_title.text = "LAST SEMESTER OF COLLEGE"

	game_title.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	_style_label(game_title, 12, GOLD)

	header.add_child(game_title)

	# Collapse / expand arrow.
	hud_toggle_button = Button.new()

	hud_toggle_button.text = "▲"

	hud_toggle_button.custom_minimum_size = (
		Vector2(26, 24)
	)

	hud_toggle_button.focus_mode = (
		Control.FOCUS_NONE
	)

	hud_toggle_button.mouse_filter = (
		Control.MOUSE_FILTER_STOP
	)

	hud_toggle_button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)

	hud_toggle_button.tooltip_text = (
		"Collapse statistics"
	)

	hud_toggle_button.add_theme_font_size_override(
		"font_size",
		14
	)

	hud_toggle_button.add_theme_color_override(
		"font_color",
		GOLD
	)

	hud_toggle_button.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)

	hud_toggle_button.add_theme_color_override(
		"font_pressed_color",
		GOLD
	)

	hud_toggle_button.add_theme_stylebox_override(
		"normal",
		_bar_style(Color("#292E38"))
	)

	hud_toggle_button.add_theme_stylebox_override(
		"hover",
		_bar_style(Color("#454B58"))
	)

	hud_toggle_button.add_theme_stylebox_override(
		"pressed",
		_bar_style(Color("#555B68"))
	)

	header.add_child(hud_toggle_button)

	hud_toggle_button.pressed.connect(
		_toggle_hud
	)

	# Date stays visible even when collapsed.
	_move_label(date_label, hud_content)
	_style_label(date_label, 19, TEXT_COLOR)

	# Everything below the date can be collapsed.
	hud_details = VBoxContainer.new()

	hud_details.add_theme_constant_override(
		"separation",
		7
	)

	hud_details.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	hud_content.add_child(hud_details)

	_separator(hud_details)

	_section_title(
		hud_details,
		"STUDENT STATUS"
	)

	# Main statistics.
	stress_bar = _create_stat(
		stress_label,
		GOLD
	)

	graduation_bar = _create_stat(
		graduation_label,
		GREEN
	)

	career_bar = _create_stat(
		career_label,
		BLUE
	)

	social_bar = _create_stat(
		social_label,
		PURPLE
	)

	project_bar = _create_stat(
		cs_project_label,
		TEAL
	)

	_separator(hud_details)

	# Money.
	_move_label(money_label, hud_details)
	_style_label(money_label, 18, GREEN)

	_separator(hud_details)

	_section_title(
		hud_details,
		"RELATIONSHIPS"
	)

	# Carl.
	_create_carl_label()

	# Brooke.
	brooke_row = VBoxContainer.new()

	brooke_row.add_theme_constant_override(
		"separation",
		3
	)

	brooke_row.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	hud_details.add_child(brooke_row)

	_move_label(brooke_label, brooke_row)
	_style_label(brooke_label, 14, PINK)

	brooke_bar = _create_bar(PINK)
	brooke_row.add_child(brooke_bar)

	brooke_row.visible = GameState.brooke_text_sent

	# Hide the old empty background.
	original_panel.hide()


# ==================================================
# COLLAPSE / EXPAND HUD
# ==================================================

func _toggle_hud() -> void:
	hud_collapsed = not hud_collapsed

	hud_details.visible = not hud_collapsed

	if hud_collapsed:
		hud_toggle_button.text = "▼"
		hud_toggle_button.tooltip_text = "Expand statistics"

	else:
		hud_toggle_button.text = "▲"
		hud_toggle_button.tooltip_text = "Collapse statistics"

	hud_panel.set_deferred(
		"size",
		Vector2(265, 0)
	)


# ==================================================
# OBJECTIVE PANEL
# ==================================================

func _create_objective_panel() -> void:
	var objective_canvas := Control.new()

	objective_canvas.name = "ObjectiveCanvas"

	objective_canvas.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	add_child(objective_canvas)

	objective_canvas.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	objective_panel = PanelContainer.new()
	objective_panel.name = "ObjectivePanel"

	objective_panel.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	objective_panel.add_theme_stylebox_override(
		"panel",
		_panel_style()
	)

	objective_canvas.add_child(objective_panel)

	objective_panel.set_anchors_preset(
		Control.PRESET_TOP_RIGHT
	)

	objective_panel.offset_left = -445
	objective_panel.offset_top = 12
	objective_panel.offset_right = -12
	objective_panel.offset_bottom = 12

	var content := VBoxContainer.new()

	content.add_theme_constant_override(
		"separation",
		8
	)

	content.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	objective_panel.add_child(content)

	_section_title(
		content,
		"CURRENT OBJECTIVE"
	)

	_separator(content)

	objective_label = Label.new()
	objective_label.name = "ObjectiveLabel"

	objective_label.custom_minimum_size = Vector2(
		405,
		0
	)

	objective_label.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	objective_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_LEFT
	)

	_style_label(
		objective_label,
		16,
		TEXT_COLOR
	)

	content.add_child(objective_label)

	objective_label.visibility_changed.connect(
		_on_objective_visibility_changed
	)


func _on_objective_visibility_changed() -> void:
	if not is_instance_valid(objective_panel):
		return

	objective_panel.visible = objective_label.visible


# ==================================================
# STAT DESCRIPTIONS
# ==================================================

func get_stress_description(value: int) -> String:
	if value < 20:
		return "Relaxed"
	elif value < 40:
		return "Comfortable"
	elif value < 60:
		return "Stressed"
	elif value < 80:
		return "Overwhelmed"
	else:
		return "Freaking Out"


func get_social_description(value: int) -> String:
	if value < 20:
		return "Isolated"
	elif value < 40:
		return "Lonely"
	elif value < 60:
		return "Getting By"
	elif value < 80:
		return "Popular"
	else:
		return "Thriving"


func _stress_color(value: int) -> Color:
	if value < 20:
		return GREEN
	elif value < 40:
		return GOLD
	elif value < 60:
		return Color("#E0A05E")
	elif value < 80:
		return Color("#D98161")
	else:
		return RED


# ==================================================
# LIVE HUD UPDATES
# ==================================================

func _process(_delta: float) -> void:
	stress_label.text = (
		"Stress: "
		+ str(GameState.stress)
		+ " ("
		+ get_stress_description(GameState.stress)
		+ ")"
	)

	stress_bar.value = GameState.stress

	var stress_fill := (
		stress_bar.get_theme_stylebox("fill")
		as StyleBoxFlat
	)

	stress_fill.bg_color = _stress_color(
		GameState.stress
	)

	graduation_label.text = (
		"Graduation: "
		+ str(GameState.graduation_chance)
		+ "%"
	)

	graduation_bar.value = (
		GameState.graduation_chance
	)

	career_label.text = (
		"Career: "
		+ str(GameState.career_chance)
		+ "%"
	)

	career_bar.value = GameState.career_chance

	social_label.text = (
		"Social Life: "
		+ str(GameState.social_life)
		+ " ("
		+ get_social_description(GameState.social_life)
		+ ")"
	)

	social_bar.value = GameState.social_life

	money_label.text = (
		"Money: $"
		+ str(GameState.money)
	)

	if GameState.money < 0:
		money_label.add_theme_color_override(
			"font_color",
			RED
		)
	else:
		money_label.add_theme_color_override(
			"font_color",
			GREEN
		)

	date_label.text = GameState.get_current_date()

	cs_project_label.text = (
		"CS Project: "
		+ str(GameState.cs_project_progress)
		+ "%"
	)

	project_bar.value = (
		GameState.cs_project_progress
	)

	# Brooke remains inside the collapsible section.
	if GameState.brooke_text_sent:
		brooke_row.show()
		brooke_label.show()

		brooke_label.text = (
			"Brooke: "
			+ str(GameState.brooke_relationship)
			+ "%"
		)

		brooke_bar.value = (
			GameState.brooke_relationship
		)

	else:
		brooke_row.hide()
		brooke_label.hide()

	_update_objective()
	_update_carl_label()


# ==================================================
# WEEK 5 OBJECTIVE
# ==================================================

func _get_week5_objective() -> String:
	if not GameState.week5_career_completed:
		if not GameState.week5_attended_fair:
			return (
				"WEEK 5 - CAREER FAIR\n\n"
				+ "Talk to Carl in your dorm, then "
				+ "visit Career Services and speak "
				+ "with both recruiters."
			)

		return (
			"WEEK 5 - CAREER FAIR\n\n"
			+ "Finish speaking with both recruiters."
		)

	if not GameState.has_main_choice(5):
		return (
			"WEEK 5 - MAIN DECISION\n\n"
			+ "Choose ONE activity:\n"
			+ "Portfolio at Career Services: "
			+ "Career +8, Stress +5.\n"
			+ "OR CS project at Lilly Library: "
			+ "Project +10%, Stress +5.\n\n"
			+ "The other activity will be locked."
		)

	var choice: String = GameState.get_main_choice(5)

	if choice == "portfolio":
		return (
			"WEEK 5 COMPLETE\n\n"
			+ "You improved your portfolio. "
			+ "CS project work is locked this week.\n\n"
			+ "Return to your dorm and sleep "
			+ "to begin Week 6."
		)

	if choice == "library":
		return (
			"WEEK 5 COMPLETE\n\n"
			+ "You worked on your CS project. "
			+ "Portfolio work is locked this week.\n\n"
			+ "Return to your dorm and sleep "
			+ "to begin Week 6."
		)

	return (
		"WEEK 5 COMPLETE\n\n"
		+ "Return to your dorm and sleep "
		+ "to begin Week 6."
	)


# ==================================================
# CURRENT OBJECTIVE AND MAP INSTRUCTIONS
# ==================================================

func _update_objective() -> void:
	var new_objective: String

	if GameState.current_week == 5:
		new_objective = _get_week5_objective()
	else:
		new_objective = GameState.get_objective()

	# Teach the player how to access the campus map
	# throughout Week 0 orientation.
	if GameState.current_week == 0:
		new_objective += "\n\nPress M to access the campus map."

	if new_objective == last_objective:
		return

	last_objective = new_objective
	objective_label.text = new_objective


# ==================================================
# CARL RELATIONSHIP HUD
# ==================================================

func _create_carl_label() -> void:
	if is_instance_valid(carl_label):
		return

	carl_label = Label.new()
	carl_label.name = "CarlLabel"

	_style_label(
		carl_label,
		14,
		GOLD
	)

	carl_label.text = (
		GameState.get_carl_relationship_display()
	)

	hud_details.add_child(carl_label)

	carl_label.show()


func _update_carl_label() -> void:
	if not is_instance_valid(carl_label):
		_create_carl_label()

	carl_label.text = (
		GameState.get_carl_relationship_display()
	)
