
@tool
extends Node2D

const SKIN_LIGHT = Color("#E7B99C")
const SKIN_MEDIUM = Color("#BA8668")
const HAIR_BROWN = Color("#68402C")
const HAIR_BLACK = Color("#25232A")
const SHIRT_BLACK = Color("#202026")
const SHIRT_RED = Color("#C62828")
const PANTS_GRAY = Color("#777982")
const PANTS_DARK = Color("#292B35")
const SHOES = Color("#202027")

const GOLD = Color("#D9BD80")
const TEXT_COLOR = Color("#F1EEE8")
const MUTED = Color("#BCC2CC")
const BORDER_COLOR = Color("#55515A")

const TALK_DISTANCE := 75.0

const PEOPLE := [
	{
		"id": "brooke",
		"name": "Brooke",
		"pos": Vector2(925, 260),
		"skin": SKIN_LIGHT,
		"hair": HAIR_BROWN,
		"shirt": SHIRT_BLACK,
		"pants": PANTS_GRAY,
		"long_hair": true
	},
	{
		"id": "carl",
		"name": "Carl",
		"pos": Vector2(230, 260),
		"skin": SKIN_MEDIUM,
		"hair": HAIR_BROWN,
		"shirt": SHIRT_RED,
		"pants": PANTS_DARK,
		"long_hair": false
	},
	{
		"id": "mason",
		"name": "Mason",
		"pos": Vector2(340, 400),
		"skin": SKIN_LIGHT,
		"hair": HAIR_BLACK,
		"shirt": Color("#4874A5"),
		"pants": PANTS_DARK,
		"long_hair": false
	},
	{
		"id": "jordan",
		"name": "Jordan",
		"pos": Vector2(810, 400),
		"skin": SKIN_MEDIUM,
		"hair": HAIR_BROWN,
		"shirt": Color("#E1B65B"),
		"pants": PANTS_DARK,
		"long_hair": false
	},
	{
		"id": "alex",
		"name": "Alex",
		"pos": Vector2(370, 545),
		"skin": SKIN_LIGHT,
		"hair": HAIR_BROWN,
		"shirt": Color("#8D5DA6"),
		"pants": PANTS_GRAY,
		"long_hair": true
	},
	{
		"id": "devon",
		"name": "Devon",
		"pos": Vector2(790, 545),
		"skin": SKIN_MEDIUM,
		"hair": HAIR_BLACK,
		"shirt": Color("#4D9B83"),
		"pants": PANTS_DARK,
		"long_hair": false
	},
	{
		"id": "sam",
		"name": "Sam",
		"pos": Vector2(300, 190),
		"skin": SKIN_LIGHT,
		"hair": HAIR_BLACK,
		"shirt": Color("#D66B78"),
		"pants": PANTS_GRAY,
		"long_hair": true
	},
	{
		"id": "tyler",
		"name": "Tyler",
		"pos": Vector2(850, 190),
		"skin": SKIN_MEDIUM,
		"hair": HAIR_BROWN,
		"shirt": Color("#627AC2"),
		"pants": PANTS_DARK,
		"long_hair": false
	}
]

var player: CharacterBody2D
var met_people: Dictionary = {}
var talking := false
var active_person := ""
var dialogue_lines: Array[String] = []
var dialogue_index := 0
var brooke_met := false

var canvas: CanvasLayer
var objective_label: Label
var prompt_label: Label
var dialogue_panel: PanelContainer
var dialogue_label: Label
var speaker_label: Label
var dialogue_hint: Label


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	player = get_parent().get_node_or_null("Player") as CharacterBody2D

	brooke_met = GameState.week1_party_completed

	_create_ui()
	_update_objective()

	call_deferred("_hide_general_objective")


func _hide_general_objective() -> void:
	var stats_ui = get_parent().get_node_or_null("StatsUI")

	if stats_ui == null:
		return

	var general_objective = stats_ui.get("objective_label")

	if general_objective is Label:
		general_objective.hide()


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return

	if player == null:
		return

	if talking:
		prompt_label.text = "ENTER: Continue conversation"

		if Input.is_action_just_pressed("ui_accept"):
			_advance_dialogue()

		return

	var person := _nearest_person()

	if person.is_empty():
		prompt_label.text = "Walk near a guest to talk"
	else:
		var person_name: String = person["name"]
		prompt_label.text = "ENTER: Talk to " + person_name

		if Input.is_action_just_pressed("ui_accept"):
			_start_conversation(person)


func _nearest_person() -> Dictionary:
	var nearest: Dictionary = {}
	var nearest_distance := TALK_DISTANCE

	for person in PEOPLE:
		var world_pos: Vector2 = to_global(person["pos"])
		var distance := player.global_position.distance_to(world_pos)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest = person

	return nearest


func _start_conversation(person: Dictionary) -> void:
	var person_id: String = person["id"]

	if person_id == "brooke" and met_people.size() < 3 and not brooke_met:
		_show_message(
			"You notice Brooke talking nearby. Maybe meet a few people first."
		)
		return

	active_person = person_id
	talking = true
	dialogue_index = 0
	dialogue_lines = _get_dialogue(person_id)

	dialogue_panel.show()
	_show_dialogue()


# ==================================================
# GUEST CONVERSATIONS
# ==================================================

func _get_dialogue(person_id: String) -> Array[String]:
	match person_id:
		"carl":
			return [
				"Carl: You made it! I knew you wouldn't miss this.",
				"You: This place is packed.",
				"Carl: That's Sigma Chi for you. Go meet some people!",
				"Carl: I think you'll have a good time tonight."
			]

		"mason":
			return [
				"Mason: Hey, what's up? I'm Mason.",
				"You: I'm " + GameState.player_name + ".",
				"Mason: Nice! I'm studying economics.",
				"Mason: You should check out the career fair later this semester."
			]

		"jordan":
			return [
				"Jordan: What's good? I'm Jordan.",
				"You: Nice to meet you.",
				"Jordan: This semester is already looking busy.",
				"Jordan: I'm trying to balance classes and having a social life."
			]

		"alex":
			return [
				"Alex: Hey! I'm Alex. I'm visiting friends tonight.",
				"You: Nice to meet you. I'm " + GameState.player_name + ".",
				"Alex: I've heard a lot about Wabash.",
				"Alex: The party's been pretty fun so far."
			]

		"devon":
			return [
				"Devon: Hey, I'm Devon. You a senior?",
				"You: Yeah, final semester.",
				"Devon: Same here. Graduation's getting real.",
				"Devon: Make the most of this semester."
			]

		"sam":
			return [
				"Sam: Hey! I'm Sam. I'm visiting tonight.",
				"You: Nice to meet you.",
				"Sam: I came with some friends.",
				"Sam: There's a girl named Brooke hanging out near the right lounge."
			]

		"tyler":
			return [
				"Tyler: What's up? I'm Tyler.",
				"You: I'm " + GameState.player_name + ".",
				"Tyler: I'm taking computer science this semester.",
				"Tyler: Hopefully the projects aren't too brutal."
			]

		"brooke":
			return [
				"Brooke: Hey! I don't think we've officially met. I'm Brooke.",
				"You: Hey, I'm " + GameState.player_name + ". Nice to meet you.",
				"Brooke: Nice to meet you too! Are you having a good time?",
				"You: Yeah, I've been meeting people. How about you?",
				"Brooke: Definitely! I came with some friends tonight.",
				"Brooke: We should hang out sometime.",
				"You: I'd like that. Could I get your number?",
				"Brooke: Of course! Here, I'll put it in your phone."
			]

	return ["You have a short conversation."]


func _advance_dialogue() -> void:
	dialogue_index += 1

	if dialogue_index >= dialogue_lines.size():
		_finish_conversation()
	else:
		_show_dialogue()


# ==================================================
# MODERN DIALOGUE DISPLAY
# ==================================================

func _show_dialogue() -> void:
	var text: String = dialogue_lines[dialogue_index]

	speaker_label.text = "CONVERSATION"
	dialogue_label.text = text

	var colon_position: int = text.find(":")

	if colon_position > 0 and colon_position <= 30:
		var possible_speaker: String = (
			text.substr(0, colon_position).strip_edges()
		)

		var known_speakers: Array[String] = [
			"Carl",
			"Brooke",
			"Mason",
			"Jordan",
			"Alex",
			"Devon",
			"Sam",
			"Tyler",
			"You"
		]

		if possible_speaker in known_speakers:
			speaker_label.text = possible_speaker

			dialogue_label.text = (
				text.substr(colon_position + 1).strip_edges()
			)

	dialogue_hint.text = "Press Enter to continue"

	dialogue_panel.reset_size()

	call_deferred("_position_dialogue")


func _position_dialogue() -> void:
	if not is_instance_valid(dialogue_panel):
		return

	var viewport_size := get_viewport().get_visible_rect().size

	dialogue_panel.position = Vector2(
		(viewport_size.x - dialogue_panel.size.x) / 2.0,
		maxf(
			12.0,
			viewport_size.y - dialogue_panel.size.y - 18.0
		)
	)


func _finish_conversation() -> void:
	talking = false
	dialogue_panel.hide()

	if active_person == "brooke":
		if not brooke_met:
			brooke_met = true
			GameState.complete_first_night("party")

	elif active_person != "" and not met_people.has(active_person):
		met_people[active_person] = true

		# Small social reward for meeting new people.
		GameState.social_life = mini(
			GameState.social_life + 1,
			100
		)

	active_person = ""
	_update_objective()


func _update_objective() -> void:
	if brooke_met:
		objective_label.text = (
			"PARTY COMPLETE!\n"
			+ "Leave Sigma Chi and return to your dorm."
		)

	elif met_people.size() < 3:
		objective_label.text = (
			"MEET THE GUESTS\n"
			+ str(met_people.size())
			+ "/3 conversations completed"
		)

	else:
		objective_label.text = (
			"FIND BROOKE\n"
			+ "Talk to her near the right lounge."
		)


func _show_message(message: String) -> void:
	talking = true
	active_person = ""
	dialogue_lines = [message]
	dialogue_index = 0
	dialogue_panel.show()
	_show_dialogue()


# ==================================================
# MODERN PARTY UI
# ==================================================

func _create_ui() -> void:
	canvas = CanvasLayer.new()
	canvas.layer = 30
	add_child(canvas)

	# ----------------------------------------------
	# CURRENT OBJECTIVE PANEL
	# ----------------------------------------------

	var objective_bg := PanelContainer.new()

	objective_bg.position = Vector2(710, 12)
	objective_bg.custom_minimum_size = Vector2(430, 90)

	canvas.add_child(objective_bg)

	var objective_style := StyleBoxFlat.new()

	objective_style.bg_color = Color("#181C24")
	objective_style.border_color = BORDER_COLOR

	objective_style.set_border_width_all(1)
	objective_style.set_corner_radius_all(10)

	objective_style.content_margin_left = 12
	objective_style.content_margin_right = 12
	objective_style.content_margin_top = 10
	objective_style.content_margin_bottom = 10

	objective_style.shadow_size = 5
	objective_style.shadow_color = Color(0, 0, 0, 0.35)

	objective_bg.add_theme_stylebox_override(
		"panel",
		objective_style
	)

	var objective_content := VBoxContainer.new()

	objective_content.add_theme_constant_override(
		"separation",
		8
	)

	objective_bg.add_child(objective_content)

	var objective_heading := Label.new()

	objective_heading.text = "CURRENT OBJECTIVE"

	objective_heading.add_theme_font_size_override(
		"font_size",
		12
	)

	objective_heading.add_theme_color_override(
		"font_color",
		GOLD
	)

	objective_content.add_child(objective_heading)

	var objective_divider := ColorRect.new()

	objective_divider.custom_minimum_size = Vector2(405, 1)
	objective_divider.color = Color("#45434A")

	objective_divider.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	objective_content.add_child(objective_divider)

	objective_label = Label.new()

	objective_label.custom_minimum_size = Vector2(405, 0)

	objective_label.add_theme_font_size_override(
		"font_size",
		16
	)

	objective_label.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	objective_label.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	objective_content.add_child(objective_label)

	# ----------------------------------------------
	# INTERACTION PROMPT
	# ----------------------------------------------

	prompt_label = Label.new()

	prompt_label.position = Vector2(710, 125)
	prompt_label.custom_minimum_size = Vector2(430, 32)

	prompt_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	prompt_label.add_theme_font_size_override(
		"font_size",
		15
	)

	prompt_label.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	prompt_label.add_theme_color_override(
		"font_shadow_color",
		Color.BLACK
	)

	prompt_label.add_theme_constant_override(
		"shadow_offset_x",
		2
	)

	prompt_label.add_theme_constant_override(
		"shadow_offset_y",
		2
	)

	canvas.add_child(prompt_label)

	# Keep the prompt below the objective panel.
	objective_bg.resized.connect(
		func():
			prompt_label.position.y = (
				objective_bg.position.y
				+ objective_bg.size.y
				+ 8.0
			)
	)

	# ----------------------------------------------
	# MODERN CONVERSATION PANEL
	# ----------------------------------------------

	dialogue_panel = PanelContainer.new()

	dialogue_panel.position = Vector2(176, 460)
	dialogue_panel.custom_minimum_size = Vector2(800, 150)

	canvas.add_child(dialogue_panel)

	var dialogue_style := StyleBoxFlat.new()

	dialogue_style.bg_color = Color(
		0.075, 0.09, 0.125, 0.98
	)

	dialogue_style.border_color = GOLD

	dialogue_style.set_border_width_all(1)
	dialogue_style.set_corner_radius_all(10)

	dialogue_style.shadow_color = Color(
		0, 0, 0, 0.35
	)

	dialogue_style.shadow_size = 8
	dialogue_style.shadow_offset = Vector2(3, 5)

	dialogue_style.content_margin_left = 20
	dialogue_style.content_margin_right = 20
	dialogue_style.content_margin_top = 10
	dialogue_style.content_margin_bottom = 12

	dialogue_panel.add_theme_stylebox_override(
		"panel",
		dialogue_style
	)

	var dialogue_content := VBoxContainer.new()

	dialogue_content.add_theme_constant_override(
		"separation",
		10
	)

	dialogue_panel.add_child(dialogue_content)

	# Speaker name.
	speaker_label = Label.new()

	speaker_label.text = "CONVERSATION"

	speaker_label.add_theme_font_size_override(
		"font_size",
		19
	)

	speaker_label.add_theme_color_override(
		"font_color",
		GOLD
	)

	speaker_label.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	dialogue_content.add_child(speaker_label)

	# Decorative divider.
	var divider := ColorRect.new()

	divider.custom_minimum_size = Vector2(760, 1)
	divider.color = Color("#45434A")

	divider.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	dialogue_content.add_child(divider)

	# Main dialogue text.
	dialogue_label = Label.new()

	dialogue_label.custom_minimum_size = Vector2(760, 45)

	dialogue_label.size_flags_vertical = (
		Control.SIZE_EXPAND_FILL
	)

	dialogue_label.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)

	dialogue_label.vertical_alignment = (
		VERTICAL_ALIGNMENT_TOP
	)

	dialogue_label.add_theme_font_size_override(
		"font_size",
		17
	)

	dialogue_label.add_theme_color_override(
		"font_color",
		TEXT_COLOR
	)

	dialogue_label.add_theme_constant_override(
		"line_spacing",
		4
	)

	dialogue_label.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	dialogue_content.add_child(dialogue_label)

	# Continue instruction.
	dialogue_hint = Label.new()

	dialogue_hint.text = "Press Enter to continue"

	dialogue_hint.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_RIGHT
	)

	dialogue_hint.add_theme_font_size_override(
		"font_size",
		12
	)

	dialogue_hint.add_theme_color_override(
		"font_color",
		MUTED
	)

	dialogue_hint.mouse_filter = (
		Control.MOUSE_FILTER_IGNORE
	)

	dialogue_content.add_child(dialogue_hint)

	# Keep dialogue centered near the bottom.
	dialogue_panel.resized.connect(
		_position_dialogue
	)

	dialogue_panel.hide()


# ==================================================
# PARTY CHARACTER VISUALS
# ==================================================

func _draw() -> void:
	for person in PEOPLE:
		draw_person(
			person["pos"],
			person["skin"],
			person["hair"],
			person["shirt"],
			person["pants"],
			person["long_hair"]
		)

		var name_color := Color.WHITE
		var name_pos: Vector2 = person["pos"] + Vector2(-30, -55)

		draw_string(
			ThemeDB.fallback_font,
			name_pos,
			person["name"],
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			17,
			name_color
		)


func draw_person(
	pos: Vector2,
	skin: Color,
	hair: Color,
	shirt: Color,
	pants: Color,
	long_hair: bool
) -> void:
	var outline := Color("#28252C")

	# Ground shadow.
	draw_set_transform(
		pos + Vector2(0, 24),
		0,
		Vector2(1.0, 0.35)
	)

	draw_circle(
		Vector2.ZERO,
		15,
		Color(0, 0, 0, 0.20)
	)

	draw_set_transform(pos)

	# Pants and sneakers.
	for side in [-1, 1]:
		var x: float = -9.0 if side == -1 else 2.0

		draw_rect(Rect2(x - 1, 2, 10, 20), outline)
		draw_rect(Rect2(x, 3, 8, 18), pants)
		draw_rect(Rect2(x, 4, 3, 15), pants.lightened(0.18))

		draw_rect(Rect2(x - 2, 20, 12, 6), SHOES)
		draw_rect(Rect2(x - 1, 20, 10, 3), Color("#484951"))
		draw_rect(Rect2(x - 1, 24, 10, 2), Color("#DDD9D0"))

	# Long hair behind shoulders.
	if long_hair:
		draw_rect(
			Rect2(-13, -42, 26, 39),
			hair.darkened(0.2)
		)

		draw_rect(
			Rect2(-12, -41, 24, 36),
			hair
		)

	# Arms and sleeves.
	for side in [-1, 1]:
		var x: float = -16.0 if side == -1 else 10.0

		draw_rect(Rect2(x, -16, 6, 20), outline)
		draw_rect(Rect2(x + 1, -15, 4, 18), skin)

		draw_rect(
			Rect2(x + 1, -14, 2, 14),
			skin.lightened(0.12)
		)

		draw_rect(
			Rect2(x - 1, -18, 8, 8),
			shirt.darkened(0.18)
		)

	# Torso.
	draw_rect(Rect2(-9, -23, 18, 4), outline)
	draw_rect(Rect2(-12, -20, 24, 25), outline)
	draw_rect(Rect2(-11, -20, 22, 23), shirt)

	# Clothing shading.
	draw_rect(
		Rect2(-10, -19, 3, 20),
		shirt.lightened(0.2)
	)

	draw_rect(
		Rect2(8, -19, 3, 20),
		shirt.darkened(0.25)
	)

	draw_rect(
		Rect2(-10, 0, 20, 3),
		shirt.darkened(0.18)
	)

	# Clothing details.
	if long_hair:
		draw_line(
			Vector2(-5, -18),
			Vector2(0, -13),
			shirt.lightened(0.3),
			2
		)

		draw_line(
			Vector2(5, -18),
			Vector2(0, -13),
			shirt.lightened(0.3),
			2
		)

		draw_circle(
			Vector2(0, -11),
			2,
			GOLD
		)

	else:
		draw_rect(
			Rect2(3, -13, 5, 5),
			shirt.darkened(0.2)
		)

		draw_rect(
			Rect2(3, -13, 5, 1),
			shirt.lightened(0.3)
		)

	# Neck.
	draw_rect(
		Rect2(-5, -26, 10, 7),
		skin.darkened(0.2)
	)

	draw_rect(
		Rect2(-4, -26, 8, 6),
		skin
	)

	# Head silhouette.
	draw_rect(Rect2(-8, -44, 16, 3), outline)
	draw_rect(Rect2(-11, -41, 22, 17), outline)
	draw_rect(Rect2(-8, -24, 16, 3), outline)

	# Ears.
	draw_rect(
		Rect2(-13, -36, 3, 6),
		skin.darkened(0.15)
	)

	draw_rect(
		Rect2(10, -36, 3, 6),
		skin.darkened(0.15)
	)

	# Face.
	draw_rect(Rect2(-10, -41, 20, 17), skin)
	draw_rect(Rect2(-7, -24, 14, 2), skin)

	draw_rect(
		Rect2(-9, -39, 3, 13),
		skin.lightened(0.12)
	)

	draw_rect(
		Rect2(7, -38, 3, 14),
		skin.darkened(0.15)
	)

	# Hair.
	if long_hair:
		draw_rect(Rect2(-11, -46, 22, 9), hair)
		draw_rect(Rect2(-13, -42, 5, 36), hair)
		draw_rect(Rect2(8, -42, 5, 36), hair)

		draw_rect(
			Rect2(-9, -45, 15, 3),
			hair.lightened(0.22)
		)

		draw_rect(
			Rect2(-12, -35, 2, 25),
			hair.lightened(0.15)
		)

		draw_rect(
			Rect2(10, -34, 2, 24),
			hair.darkened(0.15)
		)

		draw_rect(Rect2(-7, -40, 9, 4), hair)

	else:
		draw_rect(Rect2(-10, -46, 20, 9), hair)
		draw_rect(Rect2(-11, -42, 4, 9), hair)
		draw_rect(Rect2(7, -42, 4, 7), hair)
		draw_rect(Rect2(-6, -47, 12, 3), hair)

		draw_rect(
			Rect2(-7, -45, 13, 2),
			hair.lightened(0.22)
		)

		draw_rect(Rect2(-4, -39, 8, 3), hair)

	# Eyebrows.
	draw_rect(Rect2(-7, -35, 5, 1), hair)
	draw_rect(Rect2(2, -35, 5, 1), hair)

	# Eyes.
	draw_rect(
		Rect2(-7, -32, 5, 4),
		Color("#FFF4E8")
	)

	draw_rect(
		Rect2(2, -32, 5, 4),
		Color("#FFF4E8")
	)

	draw_rect(Rect2(-5, -32, 3, 4), outline)
	draw_rect(Rect2(3, -32, 3, 4), outline)

	# Nose and mouth.
	draw_rect(
		Rect2(-1, -28, 2, 2),
		skin.darkened(0.2)
	)

	draw_rect(
		Rect2(-3, -24, 6, 1),
		skin.darkened(0.35)
	)

	# Cheek details.
	if long_hair:
		draw_rect(
			Rect2(-7, -27, 3, 1),
			skin.lerp(Color("#D97878"), 0.4)
		)

		draw_rect(
			Rect2(4, -27, 3, 1),
			skin.lerp(Color("#D97878"), 0.4)
		)

	# Restore coordinates for name labels.
	draw_set_transform(Vector2.ZERO)
