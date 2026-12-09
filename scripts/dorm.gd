
extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var bed_area: Area2D = $BedArea
@onready var brooke: Node2D = get_node_or_null("Brooke") as Node2D

var near_bed: bool = false
var prompt_label: Label
var sleep_dialog: ConfirmationDialog
var message_dialog: AcceptDialog
var late_semester_controller: Node

# ==================================================
# WEEK 3 ARGUMENT STATE
# ==================================================

var argument_active := false
var argument_choosing := false
var argument_line := 0
var argument_finished_locally := false

var argument_canvas: CanvasLayer
var argument_panel: PanelContainer
var argument_label: Label
var argument_hint: Label

var argument_lines: Array[String] = [
	"Carl: Yo, check out this TikTok I just found.",
	"Carl: It's this video joking about how women can't drive.",
	"Brooke: Seriously, Carl? That's not funny.",
	"Carl: What? It's literally just a joke.",
	"Brooke: It's a sexist joke. Why is that supposed to be funny?",
	"Carl: You're taking it way too seriously.",
	"Brooke: I'm not. It's just annoying when people act like that.",
	"Carl: Come on, man. Back me up here.",
	"Brooke: Actually, I'd like to hear what you think too."
]

# ==================================================
# WEEK 4 INVITATION STATE
# ==================================================

var invitation_active := false
var invitation_choosing := false
var invitation_finished := false
var invitation_line := 0

var invitation_panel: PanelContainer
var invitation_label: Label
var invitation_hint: Label

var invitation_lines: Array[String] = [
	"You return to your dorm after Astronomy lab. Carl is relaxing in the room.",
	"Carl: Yo, how'd your Astronomy lab go?",
	"You: Not bad. Just glad it's finally over.",
	"Carl: Bro, Grub Hallow's looking mid tonight. You tryna grab McDonald's or Steak 'n Shake instead?",
	"You: Honestly, that sounds pretty good. I still got some stuff I need to get done though.",
	"Carl: Come on, we've been doing schoolwork all day. Let's get off campus for a bit."
]

# ==================================================
# WEEK 5 CARL INTRODUCTION STATE
# ==================================================

var week5_intro_active: bool = false
var week5_intro_choosing: bool = false
var week5_intro_finished: bool = false
var week5_intro_line: int = 0

var week5_intro_canvas: CanvasLayer
var week5_intro_panel: PanelContainer
var week5_intro_label: Label
var week5_intro_hint: Label

var week5_intro_lines: Array[String] = [
	"It's Week 5. You wake up in your dorm, thinking about how quickly your final semester is moving.",
	"Carl: Yo, you know the Career Fair is happening this week, right?",
	"You: Career Fair? Already?",
	"Carl: Yeah, man. Career Services has a bunch of employers coming in.",
	"Carl: There's Summit Technologies. They're looking for software developers and people who know how to code.",
	"Carl: And Harbor Solutions is gonna be there too. They're more focused on IT, data, and working with clients.",
	"Carl: We're graduating soon. Might as well start making connections now.",
	"Carl: You thinking about going?"
]


func _ready() -> void:
	bed_area.body_entered.connect(_on_bed_entered)
	bed_area.body_exited.connect(_on_bed_exited)

	var canvas := CanvasLayer.new()
	canvas.layer = 20
	add_child(canvas)

	var screen_ui := Control.new()
	screen_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_ui.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	canvas.add_child(screen_ui)

	prompt_label = Label.new()
	prompt_label.set_anchors_preset(
		Control.PRESET_CENTER_BOTTOM
	)
	prompt_label.position = Vector2(-300, -100)
	prompt_label.custom_minimum_size = Vector2(600, 55)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_label.add_theme_font_size_override("font_size", 20)
	prompt_label.add_theme_color_override("font_color", Color.WHITE)
	prompt_label.add_theme_color_override(
		"font_shadow_color", Color(0, 0, 0, 0.9)
	)
	prompt_label.add_theme_constant_override("shadow_offset_x", 2)
	prompt_label.add_theme_constant_override("shadow_offset_y", 2)
	screen_ui.add_child(prompt_label)


	sleep_dialog = ConfirmationDialog.new()
	sleep_dialog.title = "End This Week?"
	sleep_dialog.ok_button_text = "Sleep / Next Week"
	sleep_dialog.cancel_button_text = "Keep Exploring"
	sleep_dialog.min_size = Vector2i(620, 230)
	sleep_dialog.confirmed.connect(_confirm_sleep)
	canvas.add_child(sleep_dialog)

	_style_popup(sleep_dialog)

	message_dialog = AcceptDialog.new()
	message_dialog.title = "Cannot Sleep Yet"
	message_dialog.ok_button_text = "Continue Exploring"
	message_dialog.min_size = Vector2i(520, 170)
	canvas.add_child(message_dialog)

	_style_popup(message_dialog)


	_make_argument_ui()
	_make_invitation_ui()
	_make_week5_intro_ui()


	_update_brooke_visibility()

	call_deferred("check_starting_area")
	call_deferred("_check_week3_argument")
	call_deferred("_check_week4_invitation")
	call_deferred("_check_week5_introduction")


# ==================================================
# SHARED WEEK 4 STORY STATE
# ==================================================

func _week4_story() -> Dictionary:
	if not GameState.weekly_activities.has(4):
		GameState.weekly_activities[4] = []

	var activities: Array = GameState.weekly_activities[4]

	return {
		"invited": "week4_invited" in activities,
		"plan_dinner": "week4_plan_dinner" in activities,
		"plan_library": "week4_plan_library" in activities
	}


func _add_week4_marker(marker: String) -> void:
	if not GameState.weekly_activities.has(4):
		GameState.weekly_activities[4] = []

	var activities: Array = GameState.weekly_activities[4]

	if marker not in activities:
		activities.append(marker)


func _update_brooke_visibility() -> void:
	if brooke == null:
		return

	brooke.visible = GameState.current_week == 3


# ==================================================
# WEEK 3 ARGUMENT
# ==================================================

func _check_week3_argument() -> void:
	if GameState.can_start_week3_argument():
		_start_week3_argument()


func _start_week3_argument() -> void:
	if argument_active:
		return

	if invitation_active or week5_intro_active:
		return

	argument_active = true
	argument_choosing = false
	argument_finished_locally = false
	argument_line = 0

	argument_panel.show()
	_show_argument_line()
	update_prompt()



func _make_argument_ui() -> void:
	argument_canvas = CanvasLayer.new()
	argument_canvas.layer = 40
	add_child(argument_canvas)

	var ui := _create_story_dialogue(
		argument_canvas,
		"WEEK 3 - THE ARGUMENT"
	)

	argument_panel = ui[0]
	argument_label = ui[1]
	argument_hint = ui[2]



func _show_argument_line() -> void:
	if argument_line >= argument_lines.size():
		_show_argument_choices()
		return

	argument_label.text = argument_lines[argument_line]
	argument_hint.text = "Press SPACE or ENTER to continue"


func _advance_argument() -> void:
	if not argument_active or argument_choosing:
		return

	if argument_finished_locally:
		_finish_argument_scene()
		return

	argument_line += 1
	_show_argument_line()


func _show_argument_choices() -> void:
	argument_choosing = true

	argument_label.text = (
		"What do you say?\n\n"
		+ "[1] Yeah, it's funny. Most women can't drive.\n\n"
		+ "[2] Bro, that's sexist. Most women drive really safe and well.\n\n"
		+ "[3] I see both sides, guys. Leave me out of this."
	)

	argument_hint.text = "Press 1, 2, or 3 to choose"


func _choose_argument_response(choice: int) -> void:
	if not argument_active or not argument_choosing:
		return

	var choice_id := ""

	match choice:
		1:
			choice_id = "carl"
		2:
			choice_id = "brooke"
		3:
			choice_id = "neutral"
		_:
			return

	if not GameState.complete_week3_argument(choice_id):
		return

	argument_choosing = false
	argument_finished_locally = true

	match choice_id:
		"carl":
			argument_label.text = (
				"You: Yeah, it's funny. Most women can't drive.\n\n"
				+ "Carl: Exactly! See? Someone gets it.\n\n"
				+ "Brooke: Wow. Okay, that's disappointing.\n\n"
				+ "Brooke: Whatever. Agree to disagree. See you later."
			)

		"brooke":
			argument_label.text = (
				"You: Bro, that's sexist. Most women drive really safe and well.\n\n"
				+ "Brooke: Thank you. That's exactly what I'm saying.\n\n"
				+ "Carl: Seriously? You're siding with her over me?\n\n"
				+ "Brooke: Anyway, I'm gonna head out. See you later."
			)

		"neutral":
			argument_label.text = (
				"You: I see both sides, guys. Leave me out of this.\n\n"
				+ "Carl: Really? You can't even back me up?\n\n"
				+ "Brooke: You could've at least said something.\n\n"
				+ "Brooke: Whatever. Agree to disagree. See you later."
			)

	argument_hint.text = "Press SPACE or ENTER to continue"


func _finish_argument_scene() -> void:
	argument_active = false
	argument_choosing = false
	argument_finished_locally = false
	argument_panel.hide()

	_update_brooke_visibility()
	update_prompt()

	print("Week 3 argument scene finished.")
	print("Brooke will leave when Week 4 begins.")


# ==================================================
# WEEK 4 - CARL INVITATION
# ==================================================

func _check_week4_invitation() -> void:
	if GameState.current_week != 4:
		return

	if not GameState.week4_astronomy_completed:
		return

	if GameState.has_main_choice(4):
		return

	if _week4_story()["invited"]:
		return

	_start_week4_invitation()



func _make_invitation_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 45
	add_child(canvas)

	var ui := _create_story_dialogue(
		canvas,
		"WEEK 4 - CARL'S INVITATION"
	)

	invitation_panel = ui[0]
	invitation_label = ui[1]
	invitation_hint = ui[2]


func _start_week4_invitation() -> void:
	if invitation_active or argument_active:
		return

	if week5_intro_active:
		return

	invitation_active = true
	invitation_choosing = false
	invitation_finished = false
	invitation_line = 0

	player.velocity = Vector2.ZERO
	player.set_physics_process(false)

	invitation_panel.show()
	_show_invitation_line()
	update_prompt()


func _show_invitation_line() -> void:
	if invitation_line >= invitation_lines.size():
		_show_invitation_choices()
		return

	invitation_label.text = invitation_lines[invitation_line]
	invitation_hint.text = "Press SPACE or ENTER to continue"


func _advance_invitation() -> void:
	if not invitation_active or invitation_choosing:
		return

	if invitation_finished:
		_finish_invitation()
		return

	invitation_line += 1
	_show_invitation_line()


func _show_invitation_choices() -> void:
	invitation_choosing = true

	invitation_label.text = (
		"What do you want to do tonight?\n\n"
		+ "[1] Bet, let's go grab something.\n\n"
		+ "[2] Nah, I gotta work on my CS project."
	)

	invitation_hint.text = "Press 1 or 2 to choose"


func _choose_invitation(choice: int) -> void:
	if not invitation_active or not invitation_choosing:
		return

	if choice != 1 and choice != 2:
		return

	invitation_choosing = false
	invitation_finished = true

	_add_week4_marker("week4_invited")

	match choice:
		1:
			_add_week4_marker("week4_plan_dinner")
			invitation_label.text = (
				"You: Bet, let's go grab something.\n\n"
				+ "Carl: Say less. Meet me at the south campus exit.\n\n"
				+ "NEXT OBJECTIVE: Walk to the south campus exit."
			)

		2:
			_add_week4_marker("week4_plan_library")
			invitation_label.text = (
				"You: Nah, I gotta work on my CS project.\n\n"
				+ "Carl: Aight, respect. I'll catch you later.\n\n"
				+ "NEXT OBJECTIVE: Go to Lilly Library and study."
			)

	invitation_hint.text = "Press SPACE or ENTER to continue"


func _finish_invitation() -> void:
	invitation_active = false
	invitation_choosing = false
	invitation_finished = false

	invitation_panel.hide()

	player.velocity = Vector2.ZERO
	player.set_physics_process(true)

	update_prompt()
	print("Week 4 invitation completed.")


# ==================================================
# WEEK 5 - CARL INTRODUCTION UI
# ==================================================


func _make_week5_intro_ui() -> void:
	week5_intro_canvas = CanvasLayer.new()
	week5_intro_canvas.layer = 50
	add_child(week5_intro_canvas)

	var ui := _create_story_dialogue(
		week5_intro_canvas,
		"WEEK 5 - THE CAREER FAIR"
	)

	week5_intro_panel = ui[0]
	week5_intro_label = ui[1]
	week5_intro_hint = ui[2]


func _check_week5_introduction() -> void:
	if GameState.current_week != 5:
		return

	if GameState.week5_carl_introduction_completed:
		return

	if argument_active or invitation_active:
		return

	if week5_intro_active:
		return

	_start_week5_introduction()


func _start_week5_introduction() -> void:
	if GameState.current_week != 5:
		return

	if GameState.week5_carl_introduction_completed:
		return

	if week5_intro_active:
		return

	if argument_active or invitation_active:
		return

	week5_intro_active = true
	week5_intro_choosing = false
	week5_intro_finished = false
	week5_intro_line = 0

	player.velocity = Vector2.ZERO
	player.set_physics_process(false)

	week5_intro_panel.show()
	_show_week5_intro_line()
	update_prompt()


func _show_week5_intro_line() -> void:
	if week5_intro_line >= week5_intro_lines.size():
		_show_week5_intro_choices()
		return

	week5_intro_label.text = (
		week5_intro_lines[week5_intro_line]
	)

	week5_intro_hint.text = (
		"Press SPACE or ENTER to continue"
	)


func _advance_week5_intro() -> void:
	if not week5_intro_active:
		return

	if week5_intro_choosing:
		return

	if week5_intro_finished:
		_finish_week5_introduction()
		return

	week5_intro_line += 1
	_show_week5_intro_line()


func _show_week5_intro_choices() -> void:
	week5_intro_choosing = true

	week5_intro_label.text = (
		"How do you respond to Carl?\n\n"
		+ "[1] Yeah, I should probably start "
		+ "looking for a job.\n\n"
		+ "[2] I don't know, man. I'm not "
		+ "really ready for all that yet."
	)

	week5_intro_hint.text = (
		"Press 1 or 2 to choose"
	)


func _choose_week5_intro(choice: int) -> void:
	if not week5_intro_active:
		return

	if not week5_intro_choosing:
		return

	if choice != 1 and choice != 2:
		return

	if not GameState.complete_week5_carl_introduction(
		choice
	):
		return

	week5_intro_choosing = false
	week5_intro_finished = true

	match choice:
		1:
			week5_intro_label.text = (
				"You: Yeah, I should probably start "
				+ "looking for a job.\n\n"
				+ "Carl: Exactly, bro. You don't "
				+ "wanna be scrambling after graduation.\n\n"
				+ "Carl: Go talk to those recruiters. "
				+ "You never know what could happen.\n\n"
				+ "NEXT OBJECTIVE: Visit Career Services "
				+ "and attend the Career Fair."
			)

		2:
			week5_intro_label.text = (
				"You: I don't know, man. I'm not "
				+ "really ready for all that yet.\n\n"
				+ "Carl: I feel you. But that's "
				+ "kinda the point of going.\n\n"
				+ "Carl: You don't have to have "
				+ "everything figured out. Just "
				+ "talk to some people.\n\n"
				+ "NEXT OBJECTIVE: Visit Career Services "
				+ "and attend the Career Fair."
			)

	week5_intro_hint.text = (
		"Press SPACE or ENTER to continue"
	)


func _finish_week5_introduction() -> void:
	if not week5_intro_active:
		return

	week5_intro_active = false
	week5_intro_choosing = false
	week5_intro_finished = false

	week5_intro_panel.hide()

	player.velocity = Vector2.ZERO
	player.set_physics_process(true)

	update_prompt()

	print("Week 5 Carl introduction completed.")
	print(
		"Week 5 response: ",
		GameState.week5_carl_response
	)
	print(
		"Next objective: Attend Career Fair "
		+ "at Career Services."
	)


# ==================================================
# BED
# ==================================================

func check_starting_area() -> void:
	near_bed = bed_area.overlaps_body(player)
	update_prompt()


func _on_bed_entered(body: Node2D) -> void:
	if body == player:
		near_bed = true
		update_prompt()


func _on_bed_exited(body: Node2D) -> void:
	if body == player:
		near_bed = false
		update_prompt()


func update_prompt() -> void:
	if (
		argument_active
		or invitation_active
		or week5_intro_active
	):
		prompt_label.text = ""
		return

	if near_bed:
		prompt_label.text = (
			"Press E to sleep / end the week."
		)
	else:
		prompt_label.text = ""


# ==================================================
# INPUT
# ==================================================

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	# Week 3 argument takes priority.
	if argument_active:
		if argument_choosing:
			match event.keycode:
				KEY_1, KEY_KP_1:
					_choose_argument_response(1)
				KEY_2, KEY_KP_2:
					_choose_argument_response(2)
				KEY_3, KEY_KP_3:
					_choose_argument_response(3)

		elif event.keycode in [
			KEY_SPACE,
			KEY_ENTER,
			KEY_KP_ENTER
		]:
			_advance_argument()

		get_viewport().set_input_as_handled()
		return

	# Week 4 invitation.
	if invitation_active:
		if invitation_choosing:
			match event.keycode:
				KEY_1, KEY_KP_1:
					_choose_invitation(1)
				KEY_2, KEY_KP_2:
					_choose_invitation(2)

		elif event.keycode in [
			KEY_SPACE,
			KEY_ENTER,
			KEY_KP_ENTER
		]:
			_advance_invitation()

		get_viewport().set_input_as_handled()
		return

	# Week 5 Carl introduction.
	if week5_intro_active:
		if week5_intro_choosing:
			match event.keycode:
				KEY_1, KEY_KP_1:
					_choose_week5_intro(1)
				KEY_2, KEY_KP_2:
					_choose_week5_intro(2)

		elif event.keycode in [
			KEY_SPACE,
			KEY_ENTER,
			KEY_KP_ENTER
		]:
			_advance_week5_intro()

		get_viewport().set_input_as_handled()
		return

	# Normal bed interaction.
	if event.keycode != KEY_E:
		return

	if not near_bed:
		return

	if sleep_dialog.visible or message_dialog.visible:
		return

	get_viewport().set_input_as_handled()
	sleep()


# ==================================================
# SLEEP
# ==================================================

func sleep() -> void:
	if GameState.semester_finished:
		return

	if (
		argument_active
		or invitation_active
		or week5_intro_active
	):
		return

	# Preserve Week 4 requirements.
	if GameState.current_week == 4:
		if not GameState.week4_astronomy_completed:
			message_dialog.dialog_text = (
				"Complete your Astronomy lab first."
			)
			message_dialog.popup_centered()
			return

		if not GameState.has_main_choice(4):
			message_dialog.dialog_text = (
				"Complete your Week 4 main activity first."
			)
			message_dialog.popup_centered()
			return

	# Week 5 must have Carl's introduction,
	# both recruiter conversations, and
	# exactly one main activity.
	if GameState.current_week == 5:
		if not GameState.week5_carl_introduction_completed:
			message_dialog.dialog_text = (
				"Talk to Carl about the Career Fair "
				+ "before ending Week 5."
			)
			message_dialog.popup_centered()
			return

		if not GameState.week5_career_completed:
			message_dialog.dialog_text = (
				"Attend the Career Fair at Career "
				+ "Services and speak with both "
				+ "recruiters first."
			)
			message_dialog.popup_centered()
			return

		if not GameState.has_main_choice(5):
			message_dialog.dialog_text = (
				"Choose your ONE Week 5 main activity "
				+ "before sleeping.\n\n"
				+ "Option 1: Improve your portfolio "
				+ "at Career Services.\n\n"
				+ "Option 2: Work on your CS project "
				+ "at Lilly Library."
			)
			message_dialog.popup_centered()
			return

	var block_reason: String = (
		GameState.get_sleep_block_reason()
	)

	if block_reason != "":
		message_dialog.dialog_text = block_reason
		message_dialog.popup_centered()
		return

	sleep_dialog.dialog_text = _build_sleep_summary()
	sleep_dialog.popup_centered()


func _build_sleep_summary() -> String:
	if GameState.current_week == 0:
		return (
			"Orientation is complete.\n\n"
			+ "Sleep to begin Week 1?"
		)

	var text := (
		"Are you ready to end Week "
		+ str(GameState.current_week)
		+ "?\n\n"
	)

	var warnings: Array[String] = []

	if GameState.current_week == 1:
		if GameState.has_completed_main_event():
			text += "Week 1 story: Completed\n"
		else:
			warnings.append(
				"Your Week 1 story is incomplete."
			)

	elif GameState.has_main_choice():
		var activity := GameState.get_main_choice()

		match activity:
			"library":
				text += (
					"Main activity: Worked on CS project "
					+ "at Lilly Library\n"
				)

			"basketball":
				text += (
					"Main activity: Played basketball "
					+ "with Carl\n"
				)

			"gym":
				text += (
					"Main activity: Lifted with Carl "
					+ "at the Allen Center\n"
				)

			"carl_hangout":
				text += (
					"Main activity: Dinner with Carl\n"
				)

			"portfolio":
				text += (
					"Main activity: Improved career "
					+ "portfolio at Career Services\n"
				)

			_:
				text += (
					"Main activity: "
					+ activity.capitalize()
					+ "\n"
				)

	else:
		text += "Main activity: None\n"

		if not GameState.has_completed_main_event():
			warnings.append(
				"You have not completed this week's "
				+ "main activity or story event."
			)

	if GameState.current_week == 3:
		if GameState.week3_argument_completed:
			text += (
				"Carl and Brooke argument: Completed\n"
			)

	if GameState.current_week == 4:
		if GameState.week4_astronomy_completed:
			text += "Astronomy lab: Completed\n"

	# New Week 5 summary.
	if GameState.current_week == 5:
		if GameState.week5_carl_introduction_completed:
			text += (
				"Carl's Career Fair introduction: "
				+ "Completed\n"
			)

		if GameState.week5_summit_completed:
			text += (
				"Summit Technologies conversation: "
				+ "Completed\n"
			)

		if GameState.week5_harbor_completed:
			text += (
				"Harbor Solutions conversation: "
				+ "Completed\n"
			)

		if GameState.week5_career_completed:
			text += "Career Fair: Completed\n"

		if GameState.has_main_choice(5):
			text += (
				"Week 5 main decision: "
				+ GameState.get_main_choice(5).capitalize()
				+ "\n"
			)

	# Preserve project deadline warnings.
	if GameState.current_week == 7:
		if GameState.cs_project_progress < 35:
			warnings.append(
				"CS PROJECT DEADLINE: Need 35% progress."
			)


	elif GameState.current_week == 10:
		if GameState.cs_project_progress < 100:
			warnings.append(
				"FINAL PROJECT: You need 100% progress "
				+ "to graduate. Finishing below 100% "
				+ "will delay graduation."
			)


	text += (
		"CS Project: "
		+ str(GameState.cs_project_progress)
		+ "%\n\n"
	)

	if not warnings.is_empty():
		text += "WARNING:\n"

		for warning in warnings:
			text += "- " + warning + "\n"

		text += (
			"\nUnfinished activities and missed "
			+ "deadlines may affect your ending.\n\n"
		)

	text += (
		"Sleep and advance to the next week?"
	)

	return text


func _confirm_sleep() -> void:
	if GameState.semester_finished:
		return

	if (
		argument_active
		or invitation_active
		or week5_intro_active
	):
		return

	# Preserve Week 4 sleep checks.
	if GameState.current_week == 4:
		if not GameState.week4_astronomy_completed:
			return

		if not GameState.has_main_choice(4):
			return

	# Recheck Week 5 when the player actually
	# confirms sleeping, not just when opening
	# the sleep dialog.
	if GameState.current_week == 5:
		if not GameState.week5_carl_introduction_completed:
			return

		if not GameState.week5_career_completed:
			return

		if not GameState.has_main_choice(5):
			return

	if not GameState.can_advance_week():
		message_dialog.dialog_text = (
			GameState.get_sleep_block_reason()
		)
		message_dialog.popup_centered()
		return

	var previous_week: int = GameState.current_week

	GameState.advance_week()

	if GameState.semester_finished:
		return

	if GameState.current_week == previous_week:
		return

	_update_brooke_visibility()

	prompt_label.text = (
		"Good morning! "
		+ GameState.get_current_date()
	)

	print(
		"New week started: ",
		GameState.get_current_date()
	)

	# Preserve Week 4 event checks.
	call_deferred("_check_week4_invitation")

	# Trigger Carl's Week 5 introduction
	# when sleeping transitions from
	# Week 4 into Week 5.
	call_deferred("_check_week5_introduction")

func _create_story_dialogue(
	canvas: CanvasLayer,
	heading_text: String
) -> Array:

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(800, 265)
	panel.position = Vector2(176, 365)
	canvas.add_child(panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.09, 0.125, 0.98)
	style.border_color = Color("#D9BD80")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)

	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 8
	style.shadow_offset = Vector2(3, 5)

	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 12
	style.content_margin_bottom = 12

	panel.add_theme_stylebox_override("panel", style)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	panel.add_child(content)

	var heading := Label.new()
	heading.text = heading_text
	heading.add_theme_font_size_override("font_size", 19)
	heading.add_theme_color_override(
		"font_color", Color("#D9BD80")
	)
	content.add_child(heading)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(760, 1)
	divider.color = Color("#45434A")
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(divider)

	var body := Label.new()
	body.custom_minimum_size = Vector2(760, 0)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	body.add_theme_font_size_override("font_size", 17)
	body.add_theme_color_override(
		"font_color", Color("#F1EEE8")
	)
	body.add_theme_constant_override("line_spacing", 4)
	content.add_child(body)

	var hint := Label.new()
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override(
		"font_color", Color("#BCC2CC")
	)
	content.add_child(hint)

	panel.resized.connect(
		func():
			var viewport_size := get_viewport().get_visible_rect().size
			panel.position = Vector2(
				(viewport_size.x - panel.size.x) / 2.0,
				viewport_size.y - panel.size.y - 18.0
			)
	)

	panel.hide()

	return [panel, body, hint]

# ==================================================
# MODERN CONFIRMATION POPUP DESIGN
# ==================================================

func _style_popup(dialog: AcceptDialog) -> void:
	var popup_theme := Theme.new()

	popup_theme.default_font_size = 16

	var gold := Color("#D9BD80")
	var text_color := Color("#F1EEE8")

	# Main window appearance.
	var window_style := StyleBoxFlat.new()

	window_style.bg_color = Color("#131720")
	window_style.border_color = gold

	window_style.set_border_width_all(1)
	window_style.set_corner_radius_all(12)

	window_style.content_margin_left = 22
	window_style.content_margin_right = 22
	window_style.content_margin_top = 36
	window_style.content_margin_bottom = 18

	window_style.shadow_color = Color(0, 0, 0, 0.45)
	window_style.shadow_size = 10
	window_style.shadow_offset = Vector2(3, 5)

	popup_theme.set_stylebox(
		"embedded_border",
		"Window",
		window_style
	)

	popup_theme.set_stylebox(
		"embedded_unfocused_border",
		"Window",
		window_style
	)

	# Window title.
	popup_theme.set_color(
		"title_color",
		"Window",
		gold
	)

	popup_theme.set_font_size(
		"title_font_size",
		"Window",
		19
	)

	popup_theme.set_constant(
		"title_height",
		"Window",
		32
	)

	# Interior background.
	var content_style := StyleBoxFlat.new()

	content_style.bg_color = Color("#131720")
	content_style.set_corner_radius_all(10)

	content_style.content_margin_left = 20
	content_style.content_margin_right = 20
	content_style.content_margin_top = 16
	content_style.content_margin_bottom = 16

	popup_theme.set_stylebox(
		"panel",
		"AcceptDialog",
		content_style
	)

	popup_theme.set_constant(
		"buttons_separation",
		"AcceptDialog",
		16
	)

	popup_theme.set_color(
		"font_color",
		"Label",
		text_color
	)

	dialog.theme = popup_theme

	# Main message.
	var body := dialog.get_label()

	body.add_theme_font_size_override(
		"font_size",
		17
	)

	body.add_theme_color_override(
		"font_color",
		text_color
	)

	body.add_theme_constant_override(
		"line_spacing",
		5
	)

	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Primary confirmation button.
	_style_popup_button(
		dialog.get_ok_button(),
		Color("#A32939"),
		Color("#C33B4C")
	)

	# Secondary cancellation button.
	if dialog is ConfirmationDialog:
		var confirmation := dialog as ConfirmationDialog

		_style_popup_button(
			confirmation.get_cancel_button(),
			Color("#292F3A"),
			Color("#55515A")
		)


func _style_popup_button(
	button: Button,
	background: Color,
	border: Color
) -> void:

	button.custom_minimum_size = Vector2(200, 42)

	button.add_theme_font_size_override(
		"font_size",
		16
	)

	button.add_theme_color_override(
		"font_color",
		Color("#F1EEE8")
	)

	button.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)

	button.add_theme_color_override(
		"font_pressed_color",
		Color("#D9BD80")
	)

	button.add_theme_stylebox_override(
		"normal",
		_popup_button_style(background, border)
	)

	button.add_theme_stylebox_override(
		"hover",
		_popup_button_style(
			background.lightened(0.15),
			Color("#D9BD80")
		)
	)

	button.add_theme_stylebox_override(
		"pressed",
		_popup_button_style(
			background.darkened(0.15),
			Color("#D9BD80")
		)
	)

	var focus_style := StyleBoxFlat.new()

	focus_style.bg_color = Color.TRANSPARENT
	focus_style.border_color = Color("#D9BD80")
	focus_style.set_border_width_all(1)
	focus_style.set_corner_radius_all(8)

	button.add_theme_stylebox_override(
		"focus",
		focus_style
	)

	button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND
	)


func _popup_button_style(
	background: Color,
	border: Color
) -> StyleBoxFlat:

	var style := StyleBoxFlat.new()

	style.bg_color = background
	style.border_color = border

	style.set_border_width_all(1)
	style.set_corner_radius_all(8)

	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 8
	style.content_margin_bottom = 8

	return style
