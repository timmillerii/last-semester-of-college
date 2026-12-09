
extends CanvasLayer

# ==================================================
# DAILY ACTIVITY UI
# ==================================================
#
# NEW DESIGN:
#
# Week 0:
#   Orientation is handled by its own scripts.
#
# Week 1:
#   First CS class and professor introduction
#   remain handled by the existing Week 1 scripts.
#
# Weeks 2-15:
#   No classroom weekly activity menu.
#   Pressing N does nothing in this script.
#
# Project work happens at Lilly Library.
# Social activities begin through Carl or other
# location-specific interactions.
# Week advancement happens at the dorm bed.
#
# ==================================================

@onready var activity_panel: Control = $ActivityPanel
@onready var activity_label: Label = $ActivityPanel/ActivityLabel
@onready var work_button: Button = $ActivityPanel/WorkButton
@onready var social_button: Button = $ActivityPanel/SocialButton


func _ready() -> void:
	# Keep the existing scene nodes for compatibility.
	# The old weekly choice menu is disabled.
	activity_panel.hide()

	# Hide the old choices.
	work_button.hide()
	social_button.hide()

	# Disable interaction with the old panel.
	activity_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	work_button.disabled = true
	social_button.disabled = true

	print(
		"Classroom weekly activity menu disabled. ",
		"Activities are now location-based."
	)


# ==================================================
# STORY EVENT STATUS
# ==================================================

# Retained so other scripts can check whether a
# classroom story event is currently running.

func story_event_active() -> bool:
	for event_name in [
		"BrookeTextEvent",
		"BrookeFridayEvent",
		"Week3PartyEvent"
	]:
		var event_node = get_node_or_null(
			"../" + event_name
		)

		if event_node != null:
			if event_node.get("event_active") == true:
				return true

	return false


# ==================================================
# STORY EVENTS
# ==================================================

# The old script automatically launched Brooke's
# texting event and the Week 3 party in the classroom.
#
# These are no longer launched here.
#
# Brooke texting is handled through the campus phone.
# The Week 3 party will be handled at its own location.

func start_weekly_story_event() -> void:
	return


# ==================================================
# EXISTING HELPER FUNCTIONS
# ==================================================

# These are retained for compatibility with other
# scripts that might call them.

func required_event_incomplete() -> bool:
	if GameState.current_week == 2:
		if (
			GameState.brooke_phone_number
			and not GameState.brooke_text_sent
		):
			return true

	if GameState.current_week == 3:
		return not GameState.week3_party_completed

	if GameState.current_week == 4:
		return not GameState.week4_astronomy_completed

	if GameState.current_week == 5:
		return not GameState.week5_career_completed

	if GameState.current_week == 6:
		return not GameState.week6_career_completed

	return false


func activity_already_completed() -> bool:
	return (
		GameState.last_weekly_activity_week
		== GameState.current_week
	)


func get_company_name() -> String:
	if GameState.week5_attended_fair:
		return "Summit Technologies"

	return "Harbor Interactive"


func get_project_gain() -> int:
	var base_gain: int = 10

	if GameState.current_week >= 7:
		base_gain = 15

	if GameState.current_week >= 14:
		base_gain = 20

	if GameState.stress >= 70:
		return maxi(5, base_gain - 5)

	return base_gain


func can_invite_brooke() -> bool:
	return (
		GameState.brooke_phone_number
		and not GameState.brooke_romance_closed
	)


# ==================================================
# DISABLED CLASSROOM ACTIVITY MENU
# ==================================================

func update_activity_choices() -> void:
	# No weekly activities are chosen in class.
	return


func show_activity() -> void:
	# Intentionally disabled.
	# The player must travel to an activity location.
	return


func _on_work_pressed() -> void:
	# CS project work now happens at Lilly Library.
	return


func _on_social_pressed() -> void:
	# Social activities now happen at their locations.
	return


func finish_activity() -> void:
	# Kept for compatibility, but no longer records
	# classroom activity completion.
	activity_panel.hide()


# ==================================================
# KEYBOARD INPUT
# ==================================================

func _unhandled_key_input(event: InputEvent) -> void:
	# This script no longer responds to N.
	#
	# Week 1 professor interactions are controlled
	# by their own existing scripts.
	#
	# Do not consume the input here.
	return
