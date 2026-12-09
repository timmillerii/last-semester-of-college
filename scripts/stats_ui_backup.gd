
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


func _ready() -> void:
	var objective_canvas := Control.new()
	objective_canvas.name = "ObjectiveCanvas"
	objective_canvas.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	objective_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(objective_canvas)

	objective_panel = PanelContainer.new()
	objective_panel.name = "ObjectivePanel"

	objective_panel.set_anchors_preset(
		Control.PRESET_TOP_RIGHT
	)

	objective_panel.offset_left = -465
	objective_panel.offset_top = 12
	objective_panel.offset_right = -15
	objective_panel.offset_bottom = 160

	objective_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.10, 0.13, 0.9)
	style.border_color = Color(0.75, 0.66, 0.50, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.set_content_margin_all(10)

	objective_panel.add_theme_stylebox_override(
		"panel",
		style
	)

	objective_canvas.add_child(objective_panel)

	objective_label = Label.new()
	objective_label.name = "ObjectiveLabel"

	objective_label.custom_minimum_size = Vector2(420, 120)

	objective_label.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	objective_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_LEFT
	)

	objective_label.vertical_alignment = (
		VERTICAL_ALIGNMENT_CENTER
	)

	objective_label.add_theme_font_size_override(
		"font_size",
		16
	)

	objective_label.add_theme_color_override(
		"font_color",
		Color.WHITE
	)

	objective_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	objective_panel.add_child(objective_label)

	_update_objective()
	_create_carl_label()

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


func _process(_delta: float) -> void:
	stress_label.text = (
		"Stress: "
		+ str(GameState.stress)
		+ " ("
		+ get_stress_description(GameState.stress)
		+ ")"
	)

	graduation_label.text = (
		"Graduation: "
		+ str(GameState.graduation_chance)
		+ "%"
	)

	career_label.text = (
		"Career: "
		+ str(GameState.career_chance)
		+ "%"
	)

	social_label.text = (
		"Social Life: "
		+ str(GameState.social_life)
		+ " ("
		+ get_social_description(GameState.social_life)
		+ ")"
	)

	money_label.text = (
		"Money: $"
		+ str(GameState.money)
	)

	date_label.text = GameState.get_current_date()

	cs_project_label.text = (
		"CS Project: "
		+ str(GameState.cs_project_progress)
		+ "%"
	)

	if GameState.brooke_text_sent:
		brooke_label.show()
		brooke_label.text = (
			"Brooke Relationship: "
			+ str(GameState.brooke_relationship)
			+ "%"
		)
	else:
		brooke_label.hide()

	_update_objective()
	_update_carl_label()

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


func _update_objective() -> void:
	var new_objective: String

	if GameState.current_week == 5:
		new_objective = _get_week5_objective()
	else:
		new_objective = GameState.get_objective()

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

	carl_label.add_theme_font_size_override(
		"font_size", 16
	)

	carl_label.add_theme_color_override(
		"font_color", Color.WHITE
	)

	carl_label.text = (
		GameState.get_carl_relationship_display()
	)

	var stats_panel: Control = $StatsPanel
	stats_panel.add_child(carl_label)

	var reference: Label = brooke_label

	carl_label.position = Vector2(
		reference.position.x,
		reference.position.y + 28
	)

	carl_label.show()


func _update_carl_label() -> void:
	if not is_instance_valid(carl_label):
		_create_carl_label()

	carl_label.text = (
		GameState.get_carl_relationship_display()
	)
