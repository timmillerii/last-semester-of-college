
extends Node

@onready var dialogue_ui = get_node("../DialogueUI")
@onready var professor = get_node("../Professor")

var event_active = false
var waiting_for_choice = false
var dialogue_step = 0

func _ready():
	dialogue_ui.choice_selected.connect(_on_choice_selected)

func start_event():
	if event_active or GameState.week3_party_completed:
		return

	event_active = true
	waiting_for_choice = false
	dialogue_step = 0

	professor.set_process(false)

	dialogue_ui.show_dialogue(
		"Carl: Bro, there's a party Friday night. You coming? It's supposed to be a good one."
	)

func _unhandled_key_input(event):
	if not event_active or waiting_for_choice:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			dialogue_step += 1
			show_next_dialogue()
			get_viewport().set_input_as_handled()

func show_next_dialogue():
	match dialogue_step:
		1:
			dialogue_ui.show_dialogue(
				"You: Yeah, I'm down. It's our last semester, we gotta enjoy it."
			)

		2:
			dialogue_ui.show_dialogue(
				"You arrive at the party with Carl. Music is playing, people are hanging out, and you spot Brooke across the room."
			)

		3:
			if GameState.brooke_temporarily_rejected:
				waiting_for_choice = true
				dialogue_ui.show_choices(
					"Brooke notices you nearby. This is your final chance. What do you say?",
					"Hey Brooke, good seeing you again. You having a good night?",
					"Hey Brooke, I know things were awkward after my text, but I really like you. Would you give me a chance?"
				)

			elif GameState.brooke_date_planned:
				waiting_for_choice = true
				dialogue_ui.show_choices(
					"Brooke smiles when she sees you. How do you spend the party?",
					"Spend some one-on-one time talking with Brooke.",
					"Bring Brooke over to hang out with Carl and your friends."
				)

			else:
				dialogue_ui.show_dialogue(
					"You enjoy the party with Carl and some classmates."
				)

		4:
			dialogue_ui.show_dialogue(
				"The party winds down. You head back to the dorm after a memorable night."
			)

		5:
			finish_event()

func _on_choice_selected(choice: int):
	if not event_active or not waiting_for_choice:
		return

	waiting_for_choice = false

	if GameState.brooke_temporarily_rejected:
		if choice == 1:
			GameState.brooke_temporarily_rejected = false
			GameState.brooke_date_planned = true
			GameState.brooke_relationship = 10

			dialogue_ui.show_dialogue(
				"Brooke: Hey! Yeah, it's been a good night. I'm glad you came over. We should hang out sometime."
			)

		else:
			GameState.brooke_temporarily_rejected = false
			GameState.brooke_romance_closed = true
			GameState.brooke_relationship = 0

			dialogue_ui.show_dialogue(
				"Brooke: You're really sweet, but I just don't feel that way about you. I'm sorry."
			)

	elif GameState.brooke_date_planned:
		if choice == 1:
			GameState.brooke_relationship += 10
			GameState.social_life += 5

			dialogue_ui.show_dialogue(
				"Brooke: I'm really glad we got to spend some time together tonight."
			)

		else:
			GameState.brooke_relationship += 5
			GameState.social_life += 10
			GameState.carl_relationship += 5

			dialogue_ui.show_dialogue(
				"Brooke: Your friends are fun! We should all hang out again."
			)

	dialogue_step = 3

func finish_event():
	dialogue_ui.hide_dialogue()
	event_active = false
	GameState.week3_party_completed = true
	GameState.social_life += 5

	professor.set_process(true)

	print("Week 3 party completed.")
