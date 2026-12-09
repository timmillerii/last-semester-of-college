
extends Node2D

@onready var dialogue_ui = $DialogueUI
@onready var player = $Player

var event_active: bool = false
var waiting_for_choice: bool = false
var dialogue_step: int = 0
var story_path: String = ""
var challenge_attempted: bool = false
var challenge_correct: bool = false

func _ready():
	dialogue_ui.choice_selected.connect(_on_choice_selected)

	if GameState.current_week == 6 and not GameState.week6_career_completed:
		start_event()

func start_event():
	event_active = true
	waiting_for_choice = false
	dialogue_step = 0
	player.set_physics_process(false)

	if GameState.week5_attended_fair:
		story_path = "summit"
	else:
		story_path = "harbor"

	show_dialogue()

func show_dialogue():
	if waiting_for_choice:
		return

	if story_path == "summit":
		show_summit_dialogue()
	else:
		show_harbor_dialogue()

func show_summit_dialogue():
	match dialogue_step:
		0:
			dialogue_ui.show_dialogue("You receive an email from Summit Technologies reminding you about the programming challenge.")
		1:
			dialogue_ui.show_dialogue("Recruiter: We're excited to see what you can do. Remember, the deadline is approaching.")
		2:
			waiting_for_choice = true
			dialogue_ui.show_choices(
				"What will you prioritize?",
				"Complete the technical challenge.",
				"Focus on your CS project."
			)
		3:
			if challenge_attempted:
				dialogue_ui.show_dialogue("You open the programming challenge and begin reviewing the code.")
			else:
				dialogue_ui.show_dialogue("You decide your graduation project needs attention more than the recruiting challenge.")
		4:
			if challenge_attempted:
				dialogue_ui.show_dialogue("C code: int x = 0; for (int i = 0; i < 3; i++) { x += 2; } printf(\"%d\", x);")
			else:
				dialogue_ui.show_dialogue("You spend the afternoon working on your CS project and make significant progress.")
		5:
			if challenge_attempted:
				waiting_for_choice = true
				dialogue_ui.show_choices(
					"What does the C code print?",
					"6",
					"8"
				)
			else:
				finish_event()
		6:
			if challenge_correct:
				dialogue_ui.show_dialogue("Your solution passes the test cases. Summit Technologies is impressed.")
			else:
				dialogue_ui.show_dialogue("Your solution doesn't pass the test cases, but you gained experience from the attempt.")
		7:
			dialogue_ui.show_dialogue("You submit your work and wait to hear whether Summit will invite you to interview.")
		_:
			finish_event()

func show_harbor_dialogue():
	match dialogue_step:
		0:
			dialogue_ui.show_dialogue("You open your laptop and revisit Harbor Interactive's careers page.")
		1:
			dialogue_ui.show_dialogue("Their junior developer position is still accepting applications.")
		2:
			dialogue_ui.show_dialogue("Your improved portfolio gives you something meaningful to show potential employers.")
		3:
			waiting_for_choice = true
			dialogue_ui.show_choices(
				"How will you approach your application?",
				"Customize your resume and cover letter.",
				"Submit a quick application."
			)
		4:
			if GameState.week6_harbor_application_strong:
				dialogue_ui.show_dialogue("You spend several hours tailoring your application and explaining your programming projects.")
			else:
				dialogue_ui.show_dialogue("You submit your existing resume to Harbor Interactive and return to your other responsibilities.")
		5:
			dialogue_ui.show_dialogue("Application submitted. You'll have to wait to see whether Harbor Interactive responds.")
		_:
			finish_event()

func _on_choice_selected(choice: int):
	if not waiting_for_choice:
		return

	waiting_for_choice = false

	if story_path == "summit":
		if dialogue_step == 2:
			challenge_attempted = choice == 1
			dialogue_step = 3
		elif dialogue_step == 5:
			challenge_correct = choice == 1
			dialogue_step = 6
	else:
		if dialogue_step == 3:
			GameState.week6_harbor_application_strong = choice == 1
			dialogue_step = 4

	show_dialogue()

func _unhandled_key_input(event):
	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if not event_active or waiting_for_choice:
		return

	if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
		dialogue_step += 1
		show_dialogue()
		get_viewport().set_input_as_handled()

func finish_event():
	if not event_active:
		return

	event_active = false
	dialogue_ui.hide_dialogue()

	GameState.week6_career_completed = true

	if story_path == "summit":
		GameState.week6_challenge_completed = true
		GameState.week6_attempted_challenge = challenge_attempted
		GameState.week6_challenge_passed = challenge_correct

		if challenge_attempted:
			GameState.stress += 10

			if challenge_correct:
				GameState.career_chance += 12
			else:
				GameState.career_chance += 2
		else:
			GameState.work_on_cs_project(15)
			GameState.career_chance -= 3
	else:
		GameState.week6_harbor_applied = true

		if GameState.week6_harbor_application_strong:
			GameState.career_chance += 8
			GameState.stress += 8
		else:
			GameState.career_chance += 3
			GameState.stress += 2

	player.set_physics_process(true)
	print("Week 6 career event completed.")
