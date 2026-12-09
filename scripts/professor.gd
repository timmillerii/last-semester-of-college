
extends StaticBody2D

var player_nearby: bool = false
var conversation_active: bool = false
var dialogue_step: int = 0
var waiting_for_choice: bool = false
var choice_response_active: bool = false

var late_conversation_active: bool = false
var late_response_active: bool = false

@onready var dialogue_ui = get_node("../DialogueUI")
@onready var daily_activity_ui = get_node("../DailyActivityUI")

const SKIN = Color("#D9B18B")
const SKIN_LIGHT = Color("#E8C39F")
const SKIN_SHADOW = Color("#B88D6B")

const HAIR = Color("#202125")
const HAIR_LIGHT = Color("#41434A")

const SHIRT = Color("#C5B69A")
const SHIRT_LIGHT = Color("#DED0B4")
const SHIRT_DARK = Color("#9D9078")

const PANTS = Color("#42454C")
const PANTS_DARK = Color("#2D3036")
const SHOES = Color("#292624")


func _ready() -> void:
	dialogue_ui.choice_selected.connect(_on_choice_selected)

	_hide_old_visuals(self)
	queue_redraw()


func _hide_old_visuals(node: Node) -> void:
	for child in node.get_children():
		if (
			child is Sprite2D
			or child is AnimatedSprite2D
			or child is Polygon2D
			or child is ColorRect
			or child is TextureRect
		):
			child.hide()

		_hide_old_visuals(child)


# ==================================================
# PROFESSOR VISUALS
# ==================================================

func _draw() -> void:
	# Ground shadow.
	draw_set_transform(
		Vector2(0, 23),
		0,
		Vector2(0.75, 0.30)
	)

	draw_circle(
		Vector2.ZERO,
		24,
		Color(0, 0, 0, 0.22)
	)

	# Match the player's proportions.
	draw_set_transform(
		Vector2.ZERO,
		0,
		Vector2(0.75, 0.75)
	)

	# Shoes.
	draw_rect(Rect2(-16, 25, 14, 9), SHOES)
	draw_rect(Rect2(2, 25, 14, 9), SHOES)

	draw_rect(
		Rect2(-15, 26, 12, 3),
		Color("#55504B")
	)

	draw_rect(
		Rect2(3, 26, 12, 3),
		Color("#55504B")
	)

	# Dark trousers.
	draw_rect(
		Rect2(-15, 4, 13, 23),
		PANTS_DARK
	)

	draw_rect(
		Rect2(2, 4, 13, 23),
		PANTS_DARK
	)

	draw_rect(
		Rect2(-13, 5, 9, 19),
		PANTS
	)

	draw_rect(
		Rect2(4, 5, 9, 19),
		PANTS
	)

	# Belt.
	draw_rect(
		Rect2(-16, 1, 32, 5),
		Color("#514235")
	)

	draw_rect(
		Rect2(-3, 1, 6, 4),
		Color("#B8A88B")
	)

	# Tan button-up shirt.
	draw_rect(
		Rect2(-19, -25, 38, 28),
		SHIRT_DARK
	)

	draw_rect(
		Rect2(-16, -24, 32, 25),
		SHIRT
	)

	draw_rect(
		Rect2(-15, -23, 5, 23),
		SHIRT_LIGHT
	)

	# Shirt center seam.
	draw_line(
		Vector2(0, -20),
		Vector2(0, 1),
		SHIRT_DARK,
		2
	)

	# Shirt buttons.
	for i in range(4):
		draw_circle(
			Vector2(2, -17 + i * 5),
			1.3,
			Color("#F2E9D7")
		)

	# Collar.
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-10, -26),
			Vector2(-1, -22),
			Vector2(-7, -15)
		]),
		SHIRT_LIGHT
	)

	draw_colored_polygon(
		PackedVector2Array([
			Vector2(10, -26),
			Vector2(1, -22),
			Vector2(7, -15)
		]),
		SHIRT_LIGHT
	)

	# Shirt pocket.
	draw_rect(
		Rect2(7, -15, 8, 10),
		SHIRT_DARK
	)

	draw_rect(
		Rect2(8, -14, 6, 8),
		SHIRT
	)

	# Pen in pocket.
	draw_rect(
		Rect2(11, -18, 2, 7),
		Color("#344A60")
	)

	# Sleeves.
	draw_rect(
		Rect2(-25, -23, 9, 27),
		SHIRT_DARK
	)

	draw_rect(
		Rect2(16, -23, 9, 27),
		SHIRT_DARK
	)

	draw_rect(
		Rect2(-23, -21, 6, 23),
		SHIRT
	)

	draw_rect(
		Rect2(17, -21, 6, 23),
		SHIRT
	)

	# Hands.
	draw_rect(
		Rect2(-24, 4, 8, 9),
		SKIN
	)

	draw_rect(
		Rect2(16, 4, 8, 9),
		SKIN
	)

	draw_rect(
		Rect2(-23, 4, 3, 7),
		SKIN_LIGHT
	)

	draw_rect(
		Rect2(17, 4, 3, 7),
		SKIN_LIGHT
	)

	# Neck.
	draw_rect(
		Rect2(-6, -31, 12, 9),
		SKIN_SHADOW
	)

	# Head outline.
	draw_rect(
		Rect2(-16, -57, 32, 31),
		HAIR
	)

	# Face.
	draw_rect(
		Rect2(-13, -53, 26, 27),
		SKIN
	)

	draw_rect(
		Rect2(-11, -51, 22, 23),
		SKIN_LIGHT
	)

	# Ears.
	draw_rect(
		Rect2(-18, -43, 5, 10),
		SKIN
	)

	draw_rect(
		Rect2(13, -43, 5, 10),
		SKIN
	)

	# Neat black hair.
	draw_rect(
		Rect2(-16, -59, 32, 11),
		HAIR
	)

	draw_rect(
		Rect2(-16, -53, 5, 14),
		HAIR
	)

	draw_rect(
		Rect2(11, -53, 5, 14),
		HAIR
	)

	draw_rect(
		Rect2(-12, -59, 24, 3),
		HAIR_LIGHT
	)

	draw_rect(
		Rect2(-12, -55, 19, 3),
		Color("#34363B")
	)

	# Side part.
	draw_line(
		Vector2(-7, -57),
		Vector2(-11, -49),
		HAIR_LIGHT,
		2
	)

	# Eyebrows.
	draw_rect(
		Rect2(-11, -46, 8, 2),
		HAIR
	)

	draw_rect(
		Rect2(3, -46, 8, 2),
		HAIR
	)

	# Rectangular black glasses.
	draw_rect(
		Rect2(-13, -43, 12, 9),
		HAIR,
		false,
		2
	)

	draw_rect(
		Rect2(1, -43, 12, 9),
		HAIR,
		false,
		2
	)

	draw_line(
		Vector2(-1, -40),
		Vector2(1, -40),
		HAIR,
		2
	)

	# Eyes.
	draw_rect(
		Rect2(-9, -40, 5, 2),
		Color("#302C29")
	)

	draw_rect(
		Rect2(4, -40, 5, 2),
		Color("#302C29")
	)

	# Glasses reflections.
	draw_rect(
		Rect2(-11, -42, 3, 2),
		Color("#D9E6E8")
	)

	draw_rect(
		Rect2(3, -42, 3, 2),
		Color("#D9E6E8")
	)

	# Nose.
	draw_rect(
		Rect2(-1, -35, 3, 4),
		SKIN_SHADOW
	)

	# Mouth.
	draw_line(
		Vector2(-4, -29),
		Vector2(4, -29),
		Color("#956B54"),
		1.5
	)

	# Restore normal drawing scale.
	draw_set_transform(Vector2.ZERO)

	# Interaction prompt.
	if player_nearby and not conversation_active:
		if not late_conversation_active:
			_draw_interaction_prompt()


func _draw_interaction_prompt() -> void:
	var available := false

	if GameState.current_week == 1:
		available = not GameState.week1_professor_completed

	elif GameState.current_week in [6, 7, 10]:
		available = not GameState.has_late_event(
			GameState.current_week
		)

	if not available:
		return

	var style := StyleBoxFlat.new()

	style.bg_color = Color("#181C24")
	style.border_color = Color("#D9BD80")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)

	draw_style_box(
		style,
		Rect2(-69, -76, 138, 23)
	)

	draw_string(
		ThemeDB.fallback_font,
		Vector2(-59, -60),
		"ENTER - Talk",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		14,
		Color("#F1EEE8")
	)


# ==================================================
# INTERACTION
# ==================================================

func _on_area_2d_body_entered(body) -> void:
	if body.name == "Player":
		player_nearby = true
		queue_redraw()


func _on_area_2d_body_exited(body) -> void:
	if body.name == "Player":
		player_nearby = false
		queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()

	if not player_nearby:
		return

	if not Input.is_action_just_pressed("ui_accept"):
		return

	if waiting_for_choice:
		return

	if daily_activity_ui.story_event_active():
		return

	if GameState.current_week in [6, 7, 10]:
		handle_late_interaction()
		return

	if GameState.current_week != 1:
		return

	if (
		GameState.week1_professor_completed
		and not conversation_active
	):
		return

	if not conversation_active:
		start_conversation()
	else:
		advance_conversation()


# ==================================================
# ORIGINAL WEEK 1
# ==================================================

func start_conversation() -> void:
	conversation_active = true
	dialogue_step = 0
	choice_response_active = false
	show_current_dialogue()


func advance_conversation() -> void:
	if choice_response_active:
		choice_response_active = false
		dialogue_step = 6

		dialogue_ui.show_dialogue(
			"Professor: Good luck, everyone. I'll see you next class."
		)

		return

	dialogue_step += 1

	if dialogue_step > 6:
		dialogue_ui.hide_dialogue()
		conversation_active = false
		GameState.week1_professor_completed = true
		daily_activity_ui.show_activity()
		return

	show_current_dialogue()


func show_current_dialogue() -> void:
	match dialogue_step:
		0:
			dialogue_ui.show_dialogue(
				"Professor: Welcome to your final semester. This course will be challenging, so I expect everyone to stay on top of their work."
			)

		1:
			dialogue_ui.show_dialogue(
				"Professor: Your biggest assignment is a semester-long programming project."
			)

		2:
			dialogue_ui.show_dialogue(
				"Professor: You must successfully complete and pass this project to pass the course."
			)

		3:
			dialogue_ui.show_dialogue(
				"Professor: And for those of you who need this course to graduate, failing the project means you won't graduate this semester."
			)

		4:
			dialogue_ui.show_dialogue(
				"You: Damn, so this project is basically going to determine whether I graduate."
			)

		5:
			waiting_for_choice = true

			dialogue_ui.show_choices(
				"Professor: My advice is to start early. How are you planning to approach the project?",
				"I'm starting this project right away.",
				"I've got plenty of time. I'll worry about it later."
			)

		6:
			dialogue_ui.show_dialogue(
				"Professor: Good luck, everyone. I'll see you next class."
			)


# ==================================================
# WEEKS 6, 7, AND 10
# ==================================================

func handle_late_interaction() -> void:
	if late_response_active:
		late_response_active = false
		late_conversation_active = false
		dialogue_ui.hide_dialogue()
		return

	if GameState.has_late_event(GameState.current_week):
		return

	if late_conversation_active:
		return

	var week: int = GameState.current_week

	match week:
		6:
			if not GameState.late_activity_done(
				"summit_message"
			):
				dialogue_ui.show_dialogue(
					"Professor: Check your Summit "
					+ "message before attempting "
					+ "the technical challenge."
				)

				late_response_active = true
				return

			start_late_choices(
				"Professor: How will you approach "
				+ "Summit's technical challenge?",
				"Put maximum effort into the challenge.",
				"Balance the challenge with CS project work."
			)

		7:
			if not GameState.late_activity_done(
				"project_study"
			):
				dialogue_ui.show_dialogue(
					"Professor: Complete your project "
					+ "study session at Lilly Library "
					+ "before your checkpoint."
				)

				late_response_active = true
				return

			start_late_choices(
				"Professor: Your project checkpoint "
				+ "is here. How did you prepare?",
				"Push through an intense coding sprint.",
				"Take a steady approach with guidance."
			)

		10:
			if not GameState.late_activity_done(
				"final_project_work"
			):
				dialogue_ui.show_dialogue(
					"Professor: Finish your final "
					+ "project work at Lilly Library "
					+ "before submitting."
				)

				late_response_active = true
				return

			start_late_choices(
				"Professor: This is your final "
				+ "project submission. What's "
				+ "your final approach?",
				"Make one last intense push.",
				"Submit with balanced preparation."
			)


func start_late_choices(
	prompt: String,
	option_one: String,
	option_two: String
) -> void:
	late_conversation_active = true
	waiting_for_choice = true

	dialogue_ui.show_choices(
		prompt,
		option_one,
		option_two
	)


func finish_late_choice(choice: int) -> void:
	var week: int = GameState.current_week
	var activity_id: String = ""

	match week:
		6:
			activity_id = "technical_challenge"

		7:
			activity_id = "project_checkpoint"

		10:
			activity_id = "final_submission"

	if activity_id == "":
		return

	if not GameState.complete_late_activity(activity_id):
		dialogue_ui.show_dialogue(
			"Professor: This activity could not "
			+ "be completed yet."
		)

		late_response_active = true
		return

	if not GameState.complete_late_event(choice):
		dialogue_ui.show_dialogue(
			"Professor: Your activity was recorded, "
			+ "but the weekly story could not "
			+ "be completed."
		)

		late_response_active = true
		return

	match week:
		6:
			dialogue_ui.show_dialogue(
				"Professor: Your technical challenge "
				+ "has been submitted to Summit. "
				+ "Now you must wait for their response."
			)

		7:
			dialogue_ui.show_dialogue(
				"Professor: Your checkpoint is complete. "
				+ "Keep making progress toward graduation."
			)

		10:
			dialogue_ui.show_dialogue(
				"Professor: Your final project has "
				+ "been submitted. Your semester "
				+ "is coming to an end."
			)

	late_response_active = true


# ==================================================
# CHOICE HANDLING
# ==================================================

func _on_choice_selected(choice: int) -> void:
	if not waiting_for_choice:
		return

	waiting_for_choice = false

	if late_conversation_active:
		finish_late_choice(choice)
		return

	# Original Week 1 choices.
	if choice == 1:
		GameState.stress += 5
		GameState.graduation_chance += 3
		GameState.work_on_cs_project(10)

		dialogue_ui.show_dialogue(
			"You: I'm not risking graduation. I'm getting started as soon as possible."
		)

	elif choice == 2:
		GameState.stress -= 5
		GameState.graduation_chance -= 3

		dialogue_ui.show_dialogue(
			"You: It's only the first week. I've got time to figure everything out."
		)

	choice_response_active = true
