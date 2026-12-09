
extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var player_spawn: Marker2D = $PlayerSpawn
@onready var study_area: Area2D = $StudyArea
@onready var exit_area: Area2D = $ExitArea

var near_study_area: bool = false
var near_exit: bool = false
var interaction_label: Label
var transitioning: bool = false

var week5_confirmation: ConfirmationDialog


# ==================================================
# INITIALIZATION
# ==================================================

func _ready() -> void:
	player.global_position = player_spawn.global_position

	near_exit = true

	study_area.body_entered.connect(_on_study_entered)
	study_area.body_exited.connect(_on_study_exited)

	exit_area.body_entered.connect(_on_exit_entered)
	exit_area.body_exited.connect(_on_exit_exited)


	var canvas := CanvasLayer.new()
	canvas.layer = 20
	add_child(canvas)

	var panel := PanelContainer.new()
	panel.position = Vector2(296, 490)
	panel.custom_minimum_size = Vector2(560, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color("#181C24")
	style.border_color = Color("#D9BD80")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 8
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 12
	style.content_margin_bottom = 12

	panel.add_theme_stylebox_override("panel", style)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	panel.add_child(content)

	var heading := Label.new()
	heading.text = "LILLY LIBRARY"
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", Color("#D9BD80"))
	content.add_child(heading)

	content.add_child(HSeparator.new())

	interaction_label = Label.new()
	interaction_label.custom_minimum_size = Vector2(520, 0)
	interaction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	interaction_label.add_theme_font_size_override("font_size", 16)
	interaction_label.add_theme_color_override("font_color", Color("#F1EEE8"))
	interaction_label.add_theme_constant_override("line_spacing", 3)
	interaction_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(interaction_label)

	panel.resized.connect(func():
		panel.position.y = 648.0 - panel.size.y - 18.0
	)

	_make_week5_confirmation(canvas)

	call_deferred("check_starting_areas")


# ==================================================
# WEEK 5 CONFIRMATION
# ==================================================

func _make_week5_confirmation(
	canvas: CanvasLayer
) -> void:
	week5_confirmation = ConfirmationDialog.new()
	week5_confirmation.title = "Week 5 Main Decision"
	week5_confirmation.ok_button_text = (
		"Work on CS Project"
	)
	week5_confirmation.cancel_button_text = "Not Yet"
	week5_confirmation.min_size = Vector2i(650, 275)

	week5_confirmation.dialog_text = (
		"Work on your CS project at Lilly Library?\n\n"
		+ "CS Project Progress: +10%\n"
		+ "Stress: +5\n\n"
		+ "IMPORTANT: This counts as your ONE "
		+ "main activity for Week 5.\n\n"
		+ "Choosing this activity will LOCK "
		+ "portfolio work at Career Services "
		+ "for the rest of this week.\n\n"
		+ "Choose Not Yet to keep both "
		+ "options available."
	)

	week5_confirmation.confirmed.connect(
		_confirm_week5_project
	)

	canvas.add_child(week5_confirmation)


func _confirm_week5_project() -> void:
	if GameState.current_week != 5:
		return

	if not GameState.week5_carl_introduction_completed:
		interaction_label.text = (
			"Talk to Carl in your dorm first."
		)
		return

	if not GameState.week5_career_completed:
		interaction_label.text = (
			"Complete the Career Fair first."
		)
		return

	if GameState.has_main_choice(5):
		update_instructions()
		return

	if GameState.cs_project_progress >= 100:
		interaction_label.text = (
			"Your CS project is already complete."
		)
		return

	if not GameState.can_choose_main_activity(
		"library"
	):
		interaction_label.text = (
			"CS project work is unavailable."
		)
		return

	if not GameState.complete_week5_project():
		interaction_label.text = (
			"Unable to complete Week 5 project work."
		)
		return

	interaction_label.text = (
		"WEEK 5 MAIN ACTIVITY COMPLETE!\n\n"
		+ "CS Project +10%. Stress +5.\n"
		+ "Portfolio work at Career Services "
		+ "is now locked.\n\n"
		+ "Return to your dorm and sleep "
		+ "to begin Week 6."
	)

	print("Week 5 library main activity completed.")
	print(
		"CS Project Progress: ",
		GameState.cs_project_progress,
		"%"
	)
	print(
		"Week 5 main choice: ",
		GameState.get_main_choice(5)
	)


# ==================================================
# WEEK 4 INVITATION HELPERS
# ==================================================

func _has_week4_marker(marker: String) -> bool:
	if not GameState.weekly_activities.has(4):
		return false

	var activities: Array = (
		GameState.weekly_activities[4]
	)

	return marker in activities


func _week4_library_available() -> bool:
	if GameState.current_week != 4:
		return false

	if not GameState.week4_astronomy_completed:
		return false

	if not _has_week4_marker("week4_invited"):
		return false

	if not _has_week4_marker("week4_plan_library"):
		return false

	if GameState.has_main_choice(4):
		return false

	return GameState.can_choose_main_activity(
		"library"
	)


# ==================================================
# PLAYER AREA DETECTION
# ==================================================

func check_starting_areas() -> void:
	near_study_area = (
		study_area.overlaps_body(player)
	)

	near_exit = (
		exit_area.overlaps_body(player)
	)

	update_instructions()


func _on_study_entered(body: Node2D) -> void:
	if body == player:
		near_study_area = true
		update_instructions()


func _on_study_exited(body: Node2D) -> void:
	if body == player:
		near_study_area = false
		update_instructions()



func _on_exit_entered(body: Node2D) -> void:
	if body == player:
		if near_exit:
			return

		near_exit = true

		if week5_confirmation.visible:
			return

		exit_library()


func _on_exit_exited(body: Node2D) -> void:
	if body == player:
		near_exit = false
		update_instructions()



# ==================================================
# INPUT
# ==================================================


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if event.keycode != KEY_E:
		return

	if transitioning:
		return

	if week5_confirmation.visible:
		return

	if near_study_area:
		get_viewport().set_input_as_handled()
		study_project()


# ==================================================
# INSTRUCTIONS
# ==================================================


func update_instructions() -> void:
	if near_exit:
		interaction_label.text = (
			"Walk through the doorway to return to campus."
		)
		return

	if not near_study_area:
		interaction_label.text = (
			"Find a study desk to work on your CS project."
		)
		return


	if GameState.current_week == 0:
		interaction_label.text = (
			"Complete orientation before studying."
		)
		return

	if GameState.current_week == 1:
		interaction_label.text = (
			"Press E to study for your "
			+ "Week 1 evening."
		)
		return

	if GameState.current_week == 3:
		_show_week3_instructions()
		return

	if GameState.current_week == 4:
		_show_week4_instructions()
		return

	if GameState.current_week == 5:
		_show_week5_instructions()
		return
	if GameState.current_week in [7, 9, 10]:
		show_late_library_instructions()
		return
	if GameState.cs_project_progress >= 100:
		interaction_label.text = (
			"Your CS project is complete!"
		)
		return

	if GameState.has_main_choice():
		var choice: String = (
			GameState.get_main_choice()
		)

		if choice == "library":
			interaction_label.text = (
				"You already worked on your "
				+ "CS project this week."
			)
		else:
			interaction_label.text = (
				"You chose another main activity "
				+ "this week."
			)

		return

	interaction_label.text = (
		"Press E to work on your CS project "
		+ "as this week's main activity."
	)


# ==================================================
# WEEK 3 INSTRUCTIONS
# ==================================================

func _show_week3_instructions() -> void:
	if GameState.has_main_choice(3):
		var choice: String = (
			GameState.get_main_choice(3)
		)

		if choice == "library":
			interaction_label.text = (
				"Week 3: You already worked "
				+ "on your CS project. "
				+ "Return to your dorm."
			)
		else:
			interaction_label.text = (
				"Week 3: You chose to lift "
				+ "with Carl instead. "
				+ "Return to your dorm."
			)

		return

	if GameState.cs_project_progress >= 100:
		interaction_label.text = (
			"Your CS project is complete! "
			+ "Choose the gym activity instead."
		)
		return

	interaction_label.text = (
		"Week 3: Press E to work on your "
		+ "CS project instead of lifting "
		+ "with Carl."
	)


# ==================================================
# WEEK 4 INSTRUCTIONS
# ==================================================

func _show_week4_instructions() -> void:
	if not GameState.week4_astronomy_completed:
		interaction_label.text = (
			"Week 4: Complete your Astronomy "
			+ "lab at Hays Hall first."
		)
		return

	if GameState.has_main_choice(4):
		var choice: String = (
			GameState.get_main_choice(4)
		)

		if choice == "library":
			interaction_label.text = (
				"Week 4: You already completed "
				+ "your CS project work. "
				+ "Dinner with Carl is locked. "
				+ "Return to your dorm."
			)
		else:
			interaction_label.text = (
				"Week 4: You already went "
				+ "to dinner with Carl. "
				+ "Library work is locked."
			)

		return

	if not _has_week4_marker("week4_invited"):
		interaction_label.text = (
			"Week 4: Return to your dorm "
			+ "and talk to Carl before "
			+ "choosing tonight's activity."
		)
		return

	if not _has_week4_marker("week4_plan_library"):
		interaction_label.text = (
			"Week 4: You planned dinner "
			+ "with Carl. Go to the south "
			+ "campus exit instead."
		)
		return

	if GameState.cs_project_progress >= 100:
		interaction_label.text = (
			"Your CS project is already complete."
		)
		return

	interaction_label.text = (
		"Week 4: Press E to work on your "
		+ "CS project (+10% progress, "
		+ "Stress +5). This will lock "
		+ "dinner with Carl."
	)


# ==================================================
# WEEK 5 INSTRUCTIONS
# ==================================================

func _show_week5_instructions() -> void:
	if not GameState.week5_carl_introduction_completed:
		interaction_label.text = (
			"WEEK 5\n"
			+ "Talk to Carl in your dorm "
			+ "about the Career Fair first."
		)
		return

	if not GameState.week5_career_completed:
		interaction_label.text = (
			"WEEK 5\n"
			+ "Complete the Career Fair at "
			+ "Career Services before "
			+ "choosing your main activity."
		)
		return

	if GameState.has_main_choice(5):
		var choice: String = (
			GameState.get_main_choice(5)
		)

		if choice == "library":
			interaction_label.text = (
				"WEEK 5 COMPLETE\n"
				+ "You already completed "
				+ "your CS project work. "
				+ "Portfolio work is locked. "
				+ "Return to your dorm."
			)
		else:
			interaction_label.text = (
				"WEEK 5 COMPLETE\n"
				+ "You chose portfolio work "
				+ "at Career Services. "
				+ "CS project work is locked. "
				+ "Return to your dorm."
			)

		return

	if GameState.cs_project_progress >= 100:
		interaction_label.text = (
			"Your CS project is already complete. "
			+ "Consider improving your portfolio "
			+ "at Career Services."
		)
		return

	interaction_label.text = (
		"WEEK 5 MAIN DECISION\n"
		+ "Press E to work on your CS project.\n"
		+ "Reward: Project +10%, Stress +5.\n"
		+ "This will LOCK portfolio work "
		+ "for the rest of Week 5. "
		+ "You can cancel before confirming."
	)


# ==================================================
# PROJECT PROGRESS REWARDS
# ==================================================

func get_project_gain() -> int:
	# Week 4 and Week 5 use fixed rewards.
	if GameState.current_week == 4:
		return 10

	if GameState.current_week == 5:
		return 10

	var gain: int = 10

	if GameState.current_week >= 7:
		gain = 15

	if GameState.current_week >= 14:
		gain = 20

	if GameState.stress >= 70:
		gain = maxi(5, gain - 5)

	return gain


# ==================================================
# MAIN LIBRARY INTERACTION
# ==================================================

func study_project() -> void:
	print("DEBUG: study_project() called")
	if GameState.semester_finished:
		return

	if GameState.current_week < 1:
		interaction_label.text = (
			"Complete orientation first."
		)
		return
	# Weeks 7, 9, and 10 use location-based activities.
	if GameState.current_week in [7, 9, 10]:
		complete_late_library_activity()
		return




	if GameState.current_week == 1:
		if GameState.week1_evening_completed:
			interaction_label.text = (
				"Week 1 study already completed. "
				+ "Return to your dorm."
			)
			return

		if GameState.first_night_choice != "study":
			interaction_label.text = (
				"You did not choose to study tonight."
			)
			return

		GameState.complete_first_night("study")

		interaction_label.text = (
			"STUDY SESSION COMPLETE!\n"
			+ "Stress -5 | Graduation +2 | "
			+ "Career +2 | Social -5\n"
			+ "Return to your dorm and sleep "
			+ "to begin Week 2."
		)
		return



		if GameState.week1_evening_completed:
			interaction_label.text = (
				"Week 1 study session already complete. "
				+ "Return to your dorm and sleep."
			)
			return

		GameState.complete_first_night("study")

		interaction_label.text = (
			"Week 1 study session complete!\n"
			+ "Stress -5, Graduation +2, "
			+ "Career +2, Social -5.\n"
			+ "Return to your dorm and sleep "
			+ "to begin Week 2."
		)
		return


		if GameState.has_completed_main_event():
			interaction_label.text = (
				"Week 1 study session already completed. "
				+ "Return to your dorm and sleep."
			)
			return

		if not GameState.complete_main_event():
			interaction_label.text = (
				"Unable to complete Week 1 study session."
			)
			return

		interaction_label.text = (
			"Week 1 study session complete! "
			+ "Return to your dorm and sleep "
			+ "to begin Week 2."
		)
		return


	# ------------------------------------------
	# WEEK 5
	# ------------------------------------------

	if GameState.current_week == 5:
		if not GameState.week5_carl_introduction_completed:
			interaction_label.text = (
				"Talk to Carl in your dorm first."
			)
			return

		if not GameState.week5_career_completed:
			interaction_label.text = (
				"Complete the Career Fair first."
			)
			return

		if GameState.has_main_choice(5):
			update_instructions()
			return

		if GameState.cs_project_progress >= 100:
			interaction_label.text = (
				"Your CS project is already complete."
			)
			return

		if not GameState.can_choose_main_activity(
			"library"
		):
			interaction_label.text = (
				"Week 5 library work is unavailable."
			)
			return

		week5_confirmation.popup_centered()
		return

	# ------------------------------------------
	# WEEK 4
	# ------------------------------------------

	if GameState.current_week == 4:
		if not GameState.week4_astronomy_completed:
			interaction_label.text = (
				"Complete Astronomy first."
			)
			return

		if not _has_week4_marker("week4_invited"):
			interaction_label.text = (
				"Talk to Carl in your dorm first."
			)
			return

		if not _has_week4_marker("week4_plan_library"):
			interaction_label.text = (
				"You planned dinner with Carl. "
				+ "Head to the south campus exit."
			)
			return

	# ------------------------------------------
	# OTHER WEEKS
	# ------------------------------------------

	if GameState.has_main_choice():
		interaction_label.text = (
			"You already completed your main "
			+ "activity this week: "
			+ GameState.get_main_choice()
			+ "."
		)
		return

	if GameState.cs_project_progress >= 100:
		interaction_label.text = (
			"Your CS project is already complete!"
		)
		return

	var gain: int = get_project_gain()

	var before_progress: int = (
		GameState.cs_project_progress
	)

	# Week 3 has its own main activity function.
	if GameState.current_week == 3:
		if not GameState.complete_week3_library_activity(
			gain
		):
			interaction_label.text = (
				"Unable to complete Week 3 "
				+ "library activity."
			)
			return

	# Week 4 requires Carl's invitation.
	elif GameState.current_week == 4:
		if not _week4_library_available():
			interaction_label.text = (
				"Week 4 library work is "
				+ "not available right now."
			)
			return

		if not GameState.complete_main_activity(
			"library"
		):
			interaction_label.text = (
				"Unable to complete Week 4 "
				+ "library activity."
			)
			return

		GameState.work_on_cs_project(gain)

		GameState.last_library_study_week = (
			GameState.current_week
		)

		GameState.complete_optional_activity(
			"library"
		)

	# Other weeks use the standard
	# main activity system.
	else:
		if not GameState.complete_main_activity(
			"library"
		):
			interaction_label.text = (
				"Unable to begin another main activity."
			)
			return

		GameState.work_on_cs_project(gain)

		GameState.last_library_study_week = (
			GameState.current_week
		)

		GameState.complete_optional_activity(
			"library"
		)

	# ------------------------------------------
	# NORMAL LIBRARY TRADEOFFS
	# ------------------------------------------

	GameState.stress = clampi(
		GameState.stress + 5,
		0,
		100
	)

	# Preserve the original social-life cost
	# outside Week 4.
	if GameState.current_week != 4:
		GameState.social_life = maxi(
			0,
			GameState.social_life - 5
		)

	var actual_gain: int = (
		GameState.cs_project_progress
		- before_progress
	)

	# ------------------------------------------
	# COMPLETION MESSAGES
	# ------------------------------------------

	if GameState.current_week == 3:
		interaction_label.text = (
			"Week 3 library activity complete! "
			+ "CS Project: "
			+ str(GameState.cs_project_progress)
			+ "% (+"
			+ str(actual_gain)
			+ "%). Return to your dorm. "
			+ "Carl and Brooke are waiting."
		)

	elif GameState.current_week == 4:
		interaction_label.text = (
			"Week 4 library activity complete! "
			+ "CS Project: "
			+ str(GameState.cs_project_progress)
			+ "% (+"
			+ str(actual_gain)
			+ "%). Stress +5. "
			+ "Dinner with Carl is now locked. "
			+ "Return to your dorm."
		)

	else:
		interaction_label.text = (
			"Main activity complete! CS Project: "
			+ str(GameState.cs_project_progress)
			+ "% (+"
			+ str(actual_gain)
			+ "%). Return to your dorm "
			+ "to end the week."
		)

	print(
		"Library main activity completed, Week ",
		GameState.current_week
	)

	print(
		"Weekly main choice: ",
		GameState.get_main_choice()
	)


# ==================================================
# EXIT
# ==================================================

func exit_library() -> void:
	if transitioning:
		return

	transitioning = true

	GameState.campus_spawn_location = "library"

	get_tree().call_deferred(
		"change_scene_to_file",
		"res://scenes/campus.tscn"
	)

# ==================================================
# WEEKS 7, 9, 10 - LIBRARY ACTIVITIES
# ==================================================

func get_late_library_activity_id() -> String:
	match GameState.current_week:
		7:
			return "project_study"
		9:
			return "interview_preparation"
		10:
			return "final_project_work"

	return ""


func show_late_library_instructions() -> void:
	var activity_id: String = (
		get_late_library_activity_id()
	)

	if GameState.late_activity_done(activity_id):
		match GameState.current_week:
			7:
				interaction_label.text = (
					"Week 7: Project preparation complete.\n"
					+ "Go to Goodrich Hall for your checkpoint."
				)
			9:
				interaction_label.text = (
					"Week 9: Interview preparation complete.\n"
					+ "Go to Career Services for your interview."
				)
			10:
				interaction_label.text = (
					"Week 10: Final project work complete.\n"
					+ "Go to Goodrich Hall to submit."
				)
		return

	match GameState.current_week:
		7:
			interaction_label.text = (
				"WEEK 7 - PROJECT CHECKPOINT\n"
				+ "Press E to prepare your CS project.\n"
				+ "Project +10%, Stress +5."
			)

		9:
			interaction_label.text = (
				"WEEK 9 - INTERVIEW PREPARATION\n"
				+ "Press E to prepare for your interview.\n"
				+ "Career Chance +5, Stress +5."
			)

		10:
			interaction_label.text = (
				"WEEK 10 - FINAL PROJECT\n"
				+ "Press E to finish your CS project.\n"
				+ "Project +15%, Stress +8."
			)


func complete_late_library_activity() -> void:
	var activity_id: String = (
		get_late_library_activity_id()
	)

	if activity_id == "":
		return

	if GameState.late_activity_done(activity_id):
		show_late_library_instructions()
		return

	if not GameState.complete_late_activity(activity_id):
		interaction_label.text = (
			"This library activity is not available yet."
		)
		return

	match GameState.current_week:
		7:
			GameState.work_on_cs_project(10)
			GameState.stress = clampi(
				GameState.stress + 5, 0, 100
			)

		9:
			GameState.career_chance = clampi(
				GameState.career_chance + 5, 0, 100
			)
			GameState.stress = clampi(
				GameState.stress + 5, 0, 100
			)

		10:
			GameState.work_on_cs_project(15)
			GameState.stress = clampi(
				GameState.stress + 8, 0, 100
			)

	GameState.last_library_study_week = (
		GameState.current_week
	)

	GameState.complete_optional_activity("library")

	show_late_library_instructions()

	print(
		"Week ", GameState.current_week,
		" library activity completed: ", activity_id
	)
