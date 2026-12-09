
extends StaticBody2D

var player_nearby: bool = false
var conversation_active: bool = false
var dialogue_step: int = 0
var waiting_for_choice: bool = false
var conversation_day: int = 1
var choice_response_active: bool = false

# Tracks which kind of conversation is running.
var conversation_type: String = ""

@onready var dialogue_ui = get_node("../DialogueUI")


func _ready() -> void:
	dialogue_ui.choice_selected.connect(
		_on_choice_selected
	)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_nearby = true


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_nearby = false


func _process(_delta: float) -> void:
	if not player_nearby:
		return

	if not Input.is_action_just_pressed("ui_accept"):
		return

	if waiting_for_choice:
		return

	if not conversation_active:
		start_conversation()
	else:
		advance_conversation()


func start_conversation() -> void:
	conversation_active = true
	dialogue_step = 0
	waiting_for_choice = false
	choice_response_active = false
	conversation_day = GameState.current_day
	conversation_type = ""

	# Orientation.
	if GameState.current_week == 0:
		conversation_type = "orientation"

		if not GameState.week0_carl_met:
			GameState.week0_carl_met = true
			dialogue_ui.show_dialogue(
				"Carl: Welcome back, bro! Last semester "
				+ "at Wabash. Find your advisor in "
				+ "Goodrich Hall and pick your classes. "
				+ "Then we'll catch up."
			)
		else:
			dialogue_ui.show_dialogue(
				"Carl: Goodrich Hall is where you "
				+ "need to go for advising. "
				+ "See you around!"
			)

		choice_response_active = true
		return

	# Week 1 original storyline.
	if GameState.current_week == 1:
		conversation_type = "week1"

		if GameState.carl_invitation_answered:
			if GameState.first_night_choice == "party":
				dialogue_ui.show_dialogue(
					"Carl: Don't forget about Sigma Chi "
					+ "tonight, bro."
				)
			else:
				dialogue_ui.show_dialogue(
					"Carl: I get it, bro. You want to "
					+ "focus on school tonight."
				)

			choice_response_active = true
			return

		show_current_dialogue()
		return

	# Week 2 basketball choice.
	if GameState.current_week == 2:
		start_week2_conversation()
		return

	# Future weeks get separate dialogue.
	start_later_week_conversation()


func advance_conversation() -> void:
	if choice_response_active:
		end_conversation()
		return

	if conversation_type == "week2_basketball_result":
		dialogue_step += 1
		show_week2_basketball_result()
		return

	if conversation_type != "week1":
		end_conversation()
		return

	dialogue_step += 1

	if conversation_day == 1 and dialogue_step > 8:
		end_conversation()
		return

	if conversation_day == 2 and dialogue_step > 2:
		end_conversation()
		return

	if conversation_day > 2:
		end_conversation()
		return

	show_current_dialogue()


func end_conversation() -> void:
	dialogue_ui.hide_dialogue()
	conversation_active = false
	waiting_for_choice = false
	choice_response_active = false
	conversation_type = ""


func show_current_dialogue() -> void:
	if conversation_day == 1:
		show_monday_dialogue()
	elif conversation_day == 2:
		show_tuesday_dialogue()
	else:
		dialogue_ui.show_dialogue(
			"Carl: What's good, bro?"
		)
		choice_response_active = true


func show_monday_dialogue() -> void:
	match dialogue_step:
		0:
			dialogue_ui.show_dialogue(
				"Carl: Yo, good to see you, bro. "
				+ "You ready for our last semester?"
			)

		1:
			dialogue_ui.show_dialogue(
				"You: Yeah. I met with my advisor "
				+ "and picked my classes. Now I've "
				+ "got to finish strong."
			)

		2:
			dialogue_ui.show_dialogue(
				"Carl: Last semester can still get "
				+ "busy. Let's make it count."
			)

		3:
			dialogue_ui.show_dialogue(
				"You: Yeah, hopefully. What about you?"
			)

		4:
			dialogue_ui.show_dialogue(
				"Carl: Pretty good, actually. I got "
				+ "a job offer over break, so I already "
				+ "have something lined up for "
				+ "after graduation."
			)

			if not GameState.heard_carl_job_offer:
				GameState.stress += 5
				GameState.heard_carl_job_offer = true

		5:
			dialogue_ui.show_dialogue(
				"You: Damn, that's awesome bro. "
				+ "I'm happy for you."
			)

		6:
			dialogue_ui.show_dialogue(
				"Carl: Appreciate it, bro. It "
				+ "definitely feels good knowing "
				+ "I've got something figured out already."
			)

		7:
			dialogue_ui.show_dialogue(
				"You: Yeah, for sure."
			)

		8:
			waiting_for_choice = true
			dialogue_ui.show_choices(
				"Carl: Yo, there's a party at "
				+ "Sigma Chi tonight. You trying to go?",
				"Yeah, let's go. It's our last semester!",
				"Nah, I think I'll skip this one."
			)


func show_tuesday_dialogue() -> void:
	dialogue_ui.show_dialogue(
		"Carl: What's good, bro?"
	)
	choice_response_active = true


# ==================================================
# WEEK 2 - BASKETBALL WITH CARL
# ==================================================

func start_week2_conversation() -> void:
	conversation_type = "week2"

	var activities: Array = GameState.weekly_activities.get(2, [])

	if "basketball_planned" in activities and not GameState.has_main_choice(2):
		dialogue_ui.show_dialogue(
			"Carl: Bet, I'll see you at the Allen Center. "
			+ "Let's get those shots up!"
		)
		choice_response_active = true
		return

	if GameState.has_main_choice():
		var chosen := GameState.get_main_choice()

		if chosen == "basketball":
			dialogue_ui.show_dialogue(
				"Carl: That basketball run was fun, bro. "
				+ "We definitely need to run it back."
			)
		else:
			dialogue_ui.show_dialogue(
				"Carl: I see you putting in work on "
				+ "that CS project. Respect, bro. "
				+ "We'll hoop another time."
			)

		choice_response_active = true
		return

	dialogue_ui.show_dialogue(
		"Carl: Yo, you trying to get some shots "
		+ "up at the gym this week? "
		+ "We can run some basketball."
	)

	waiting_for_choice = true
	dialogue_ui.show_choices(
		"Carl: What do you say?",
		"Yeah, let's go play basketball.",
		"Nah, I need to work on my CS project."
	)


func show_week2_basketball_result() -> void:
	match dialogue_step:
		1:
			dialogue_ui.show_dialogue(
				"You: I'm not gonna lie, I needed "
				+ "that break from school."
			)

		2:
			dialogue_ui.show_dialogue(
				"Carl: That's what I'm saying, bro. "
				+ "We can't spend our whole last "
				+ "semester stressing about classes."
			)

		3:
			dialogue_ui.show_dialogue(
				"You: For sure. That was a good run."
			)

		_:
			end_conversation()


# ==================================================
# LATER WEEKS
# ==================================================

func start_later_week_conversation() -> void:
	conversation_type = "later_week"

	if GameState.has_main_choice():
		dialogue_ui.show_dialogue(
			"Carl: What's good, bro? Hope you're "
			+ "making the most of this semester."
		)
	else:
		dialogue_ui.show_dialogue(
			"Carl: What's good, bro? We should "
			+ "find something to do this week."
		)

	choice_response_active = true


# ==================================================
# CHOICE HANDLING
# ==================================================

func _on_choice_selected(choice: int) -> void:
	if not waiting_for_choice:
		return

	waiting_for_choice = false

	if conversation_type == "week2":
		handle_week2_choice(choice)
		return

	if conversation_type == "week1":
		handle_week1_choice(choice)
		return


func handle_week1_choice(choice: int) -> void:
	if choice == 1:
		GameState.answer_carl_invitation("party")

		dialogue_ui.show_dialogue(
			"You: Yeah, let's go. It's our last "
			+ "semester, might as well enjoy it."
		)

	elif choice == 2:
		GameState.answer_carl_invitation("study")

		dialogue_ui.show_dialogue(
			"You: Nah, I think I'll sit this one out."
		)

	choice_response_active = true



func handle_week2_choice(choice: int) -> void:
	if choice == 1:
		if GameState.has_main_choice(2):
			dialogue_ui.show_dialogue(
				"Carl: Looks like you've already "
				+ "made your plans for this week."
			)
			choice_response_active = true
			return

		if not GameState.weekly_activities.has(2):
			GameState.weekly_activities[2] = []

		var activities: Array = GameState.weekly_activities[2]

		if "basketball_planned" not in activities:
			activities.append("basketball_planned")

		dialogue_ui.show_dialogue(
			"You: Yeah, let's go. I've been "
			+ "wanting to get some shots up.\n\n"
			+ "Carl: Bet, meet me at the Allen Center!\n\n"
			+ "NEXT OBJECTIVE: Go to the Allen Center "
			+ "to shoot some hoops with Carl."
		)

		choice_response_active = true
		return

	if choice == 2:
		dialogue_ui.show_dialogue(
			"You: I think I'm gonna focus on "
			+ "my CS project this week. "
			+ "I'll catch you another time."
		)
		choice_response_active = true
