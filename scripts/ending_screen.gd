extends Control

@onready var ending_title: Label = $VBoxContainer/EndingTitle
@onready var ending_paragraph: Label = $VBoxContainer/EndingParagraph

const GOLD := Color("#D9BD80")
const TEXT_COLOR := Color("#F1EEE8")
const MUTED := Color("#BCC2CC")
const GREEN := Color("#77B78B")
const BLUE := Color("#719DD5")
const RED := Color("#D76B6B")
const TEAL := Color("#62B9BA")

var outcome_label: Label


func _ready() -> void:
	_build_ending_ui()
	show_ending()


func _build_ending_ui() -> void:
	$VBoxContainer.hide()

	var background := ColorRect.new()
	background.color = Color("#10141C")
	add_child(background)
	background.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(950, 580)
	center.add_child(panel)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#181C24")
	panel_style.border_color = GOLD
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(14)
	panel_style.shadow_color = Color(0, 0, 0, 0.5)
	panel_style.shadow_size = 12

	panel_style.content_margin_left = 30
	panel_style.content_margin_right = 30
	panel_style.content_margin_top = 22
	panel_style.content_margin_bottom = 22

	panel.add_theme_stylebox_override(
		"panel", panel_style
	)

	var content := VBoxContainer.new()
	content.add_theme_constant_override(
		"separation", 12
	)
	panel.add_child(content)

	# Wabash branding.
	var banner := PanelContainer.new()
	banner.custom_minimum_size = Vector2(0, 42)
	content.add_child(banner)

	var banner_style := StyleBoxFlat.new()
	banner_style.bg_color = Color("#A32939")
	banner_style.border_color = GOLD
	banner_style.set_border_width_all(1)
	banner_style.set_corner_radius_all(6)

	banner.add_theme_stylebox_override(
		"panel", banner_style
	)

	_make_label(
		banner,
		"WABASH COLLEGE  |  CLASS OF 2027",
		19,
		TEXT_COLOR,
		true
	)

	_make_label(
		content,
		"LAST SEMESTER OF COLLEGE",
		14,
		GOLD,
		true
	)

	# Main ending title.
	ending_title.reparent(content, false)

	ending_title.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	ending_title.add_theme_font_size_override(
		"font_size", 38
	)

	ending_title.add_theme_color_override(
		"font_color", GOLD
	)

	ending_title.show()

	outcome_label = _make_label(
		content,
		"",
		15,
		MUTED,
		true
	)

	content.add_child(HSeparator.new())

	_make_label(
		content,
		"YOUR STORY",
		15,
		GOLD
	)

	# Scrollable epilogue.
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 155)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

	scroll.horizontal_scroll_mode = (
		ScrollContainer.SCROLL_MODE_DISABLED
	)

	content.add_child(scroll)

	ending_paragraph.reparent(scroll, false)

	ending_paragraph.custom_minimum_size = Vector2(0, 0)

	ending_paragraph.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	ending_paragraph.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	ending_paragraph.add_theme_font_size_override(
		"font_size", 18
	)

	ending_paragraph.add_theme_color_override(
		"font_color", TEXT_COLOR
	)

	ending_paragraph.add_theme_constant_override(
		"line_spacing", 5
	)

	ending_paragraph.show()

	content.add_child(HSeparator.new())

	_make_label(
		content,
		"FINAL SEMESTER RESULTS",
		15,
		GOLD
	)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override(
		"separation", 14
	)
	content.add_child(stats)

	_make_stat_card(
		stats,
		"CS PROJECT",
		GameState.cs_project_progress,
		TEAL
	)

	_make_stat_card(
		stats,
		"CAREER",
		GameState.career_chance,
		BLUE
	)

	_make_stat_card(
		stats,
		"GRADUATION",
		GameState.graduation_chance,
		GREEN
	)

	_make_label(
		content,
		"Every decision shaped your final semester.",
		15,
		MUTED,
		true
	)

	_make_label(
		content,
		"THE END",
		18,
		GOLD,
		true
	)


func _make_label(
	parent: Node,
	message: String,
	font_size: int,
	color: Color,
	centered: bool = false
) -> Label:

	var new_label := Label.new()
	new_label.text = message

	new_label.add_theme_font_size_override(
		"font_size", font_size
	)

	new_label.add_theme_color_override(
		"font_color", color
	)

	if centered:
		new_label.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_CENTER
		)

	parent.add_child(new_label)

	return new_label


func _make_stat_card(
	parent: Node,
	stat_name: String,
	value: int,
	stat_color: Color
) -> void:

	var card := PanelContainer.new()

	card.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	card.custom_minimum_size = Vector2(0, 95)
	parent.add_child(card)

	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("#242A35")
	card_style.border_color = Color("#55515A")
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(8)

	card_style.content_margin_left = 14
	card_style.content_margin_right = 14
	card_style.content_margin_top = 10
	card_style.content_margin_bottom = 10

	card.add_theme_stylebox_override(
		"panel", card_style
	)

	var column := VBoxContainer.new()
	column.add_theme_constant_override(
		"separation", 5
	)
	card.add_child(column)

	_make_label(
		column,
		stat_name,
		13,
		MUTED,
		true
	)

	_make_label(
		column,
		str(value) + "%",
		28,
		stat_color,
		true
	)

	var progress := ProgressBar.new()
	progress.min_value = 0
	progress.max_value = 100
	progress.value = value
	progress.show_percentage = false
	progress.custom_minimum_size = Vector2(0, 7)

	var track_style := StyleBoxFlat.new()
	track_style.bg_color = Color("#393F49")
	track_style.set_corner_radius_all(4)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = stat_color
	fill_style.set_corner_radius_all(4)

	progress.add_theme_stylebox_override(
		"background", track_style
	)

	progress.add_theme_stylebox_override(
		"fill", fill_style
	)

	column.add_child(progress)


func show_ending() -> void:
	var title: String
	var text: String

	if not GameState.can_graduate():
		title = "Graduation Delayed"

		outcome_label.text = "DEGREE NOT YET COMPLETED"

		outcome_label.add_theme_color_override(
			"font_color", RED
		)

		text = (
			"Your classmates graduated, but your CS project "
			+ "finished at %d%%. Your degree will have to wait. "
			+ "You can still recover and finish what you started."
		) % GameState.cs_project_progress

	elif GameState.job_offer_received:
		title = "A New Beginning"

		outcome_label.text = "GRADUATED  |  JOB OFFER ACCEPTED"

		outcome_label.add_theme_color_override(
			"font_color", GREEN
		)

		text = (
			"You graduated and accepted an offer from %s. "
			+ "Your hard work opened a door to the next chapter."
		) % GameState.hired_company

	else:
		title = "The Uncertain Future"

		outcome_label.text = "GRADUATED  |  CAREER SEARCH CONTINUES"

		outcome_label.add_theme_color_override(
			"font_color", GOLD
		)

		text = (
			"You graduated, but you haven't secured a job yet. "
			+ "Your search continues, and your next chapter "
			+ "is still unwritten."
		)

	if GameState.can_graduate() and GameState.social_life < 40:
		text += (
			"\n\nYour friendships suffered while "
			+ "you focused on your goals."
		)

	elif GameState.can_graduate() and GameState.social_life >= 70:
		text += (
			"\n\nYou leave college with close friendships "
			+ "and lasting memories."
		)

	text += "\n\n" + GameState.get_brooke_ending()

	ending_title.text = title
	ending_paragraph.text = text
