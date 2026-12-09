
extends Node

@onready var dialogue_ui = get_node("../DialogueUI")

var event_active = false
var waiting_for_choice = false
var selected_choice = 0
var response_shown = false
var getting_number = false
var number_received = false

func _ready():
	dialogue_ui.choice_selected.connect(_on_choice_selected)

func start_event():
	if event_active or GameState.brooke_text_sent:
		return

	event_active = true
	waiting_for_choice = false
	selected_choice = 0
	response_shown = false
	getting_number = false
	number_received = false

	if GameState.brooke_phone_number:
		show_text_choices()
	else:
		getting_number = true
		dialogue_ui.show_dialogue(
			"You: I should talk to Brooke. I saw her outside the dining hall earlier. Maybe I'll go say what's up. (Press Enter)"
		)

func show_text_choices():
	waiting_for_choice = true
	dialogue_ui.show_choices(
		"You: I've got Brooke's number. What should I text her?",
		"Had a good time at the party. If you're free, let's grab dinner on Friday.",
		"It was really nice talking to you at the party. You looked amazing, I was wondering if you were single."
	)

func _on_choice_selected(choice: int):
	if not event_active or not waiting_for_choice:
		return

	waiting_for_choice = false
	selected_choice = choice

	if choice == 1:
		dialogue_ui.show_dialogue(
			"You: Had a good time at the party. If you're free, let's grab dinner on Friday. (Press Enter)"
		)
	else:
		dialogue_ui.show_dialogue(
			"You: It was really nice talking to you at the party. You looked amazing, I was wondering if you were single. (Press Enter)"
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

	if getting_number:
		getting_number = false
		number_received = true
		GameState.brooke_phone_number = true
		dialogue_ui.show_dialogue(
			"You: Hey Brooke! Good seeing you. We should hang out sometime.\nBrooke: Yeah, for sure! Here, let me give you my number. (Press Enter)"
		)
		return

	if number_received:
		number_received = false
		show_text_choices()
		return

	if selected_choice == 0:
		show_text_choices()
		return

	if not response_shown:
		response_shown = true

		if selected_choice == 1:
			dialogue_ui.show_dialogue(
				"Brooke: I had fun too! Friday sounds good :) (Press Enter)"
			)
		else:
			dialogue_ui.show_dialogue(
				"Brooke: Aw thank you, that's really sweet! I'm not really looking for anything right now though. (Press Enter)"
			)
		return

	GameState.complete_brooke_text(selected_choice)
	dialogue_ui.hide_dialogue()
	event_active = false
	get_node("../BrookeFridayEvent").start_event()
