
extends Node

@onready var dialogue_ui = get_node("../DialogueUI")

var event_active = false
var waiting_for_choice = false
var selected_choice = 0
var response_shown = false

func _ready():
	dialogue_ui.choice_selected.connect(_on_choice_selected)

func start_event():
	if event_active:
		return

	event_active = true
	waiting_for_choice = true
	selected_choice = 0
	response_shown = false

	if GameState.brooke_date_planned:
		dialogue_ui.show_choices(
			"Friday evening. You're out to dinner with Brooke. The conversation is going well. What do you suggest afterward?",
			"Let's grab dessert and keep talking.",
			"Let's meet up with Carl and some friends."
		)
	else:
		dialogue_ui.show_choices(
			"Friday evening. Carl invites you out. Brooke isn't ready to date, but there's still plenty happening on campus.",
			"Go out with Carl and meet some people.",
			"Stay in and make progress on your CS project."
		)

func _on_choice_selected(choice: int):
	if not event_active or not waiting_for_choice:
		return

	waiting_for_choice = false
	selected_choice = choice

	if GameState.brooke_date_planned:
		if choice == 1:
			dialogue_ui.show_dialogue(
				"You: Want to grab dessert?\nBrooke: Yeah, I'd like that. I'm having a really good time. (Press Enter)"
			)
		else:
			dialogue_ui.show_dialogue(
				"You: My friends are hanging out nearby. Want to join them?\nBrooke: Sure! I'd love to meet them. (Press Enter)"
			)
	else:
		if choice == 1:
			dialogue_ui.show_dialogue(
				"Carl: That's what I'm talking about! Let's have a good night. (Press Enter)"
			)
		else:
			dialogue_ui.show_dialogue(
				"You: I'll catch you next time, bro. I need to get some work done. (Press Enter)"
			)

func _unhandled_key_input(event):
	if not event_active or waiting_for_choice:
		return

	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if event.keycode != KEY_ENTER and event.keycode != KEY_KP_ENTER:
		return

	get_viewport().set_input_as_handled()

	if not response_shown:
		response_shown = true

		if GameState.brooke_date_planned:
			if selected_choice == 1:
				GameState.brooke_relationship += 10
				GameState.money -= 35
				GameState.stress -= 5
			else:
				GameState.brooke_relationship += 5
				GameState.social_life += 10
				GameState.money -= 20
		else:
			if selected_choice == 1:
				GameState.social_life += 10
				GameState.stress -= 5
				GameState.money -= 20
				GameState.brooke_relationship += 2
			else:
				GameState.work_on_cs_project(10)
				GameState.stress += 5

		dialogue_ui.show_dialogue(
			"Friday night comes to an end. Another week of your final semester is ahead. (Press Enter)"
		)
	else:
		dialogue_ui.hide_dialogue()
		event_active = false
