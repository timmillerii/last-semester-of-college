
extends Node2D

const SIZE := Vector2(3300, 2550)
const GRASS := Color("#71965C")
const PATH := Color("#D6C7AC")
const BRICK := Color("#A85A46")
const ROOF := Color("#493E42")
const CREAM := Color("#EEE3CC")
const RED := Color("#B72F36")

const SOUTH_EXIT_POSITION := Vector2(1550, 2480)

const BUILDINGS := [
	{"id":"dorm", "name":"Residence Hall", "pos":Vector2(650, 1770), "scene":"res://scenes/dorm.tscn"},
	{"id":"goodrich", "name":"Goodrich Hall", "pos":Vector2(1580, 1100), "scene":"res://scenes/goodrich_lobby.tscn"},
	{"id":"library", "name":"Lilly Library", "pos":Vector2(1180, 1100), "scene":"res://scenes/library.tscn"},
	{"id":"astronomy", "name":"Hays Hall / Science", "pos":Vector2(2450, 940), "scene":"res://scenes/astronomy_classroom.tscn"},
	{"id":"career_fair", "name":"Career Services", "pos":Vector2(2500, 1540), "scene":"res://scenes/Career_Fair.tscn"},
	{"id":"sigma_chi", "name":"Sigma Chi", "pos":Vector2(530, 920), "scene":"res://scenes/sigma_chi.tscn"},
	{"id":"chapel", "name":"Pioneer Chapel", "pos":Vector2(1590, 540), "scene":""},
	{"id":"baxter", "name":"Baxter Hall", "pos":Vector2(2050, 550), "scene":""},
	{"id":"center", "name":"Center Hall", "pos":Vector2(1100, 540), "scene":""},
	{"id":"allen", "name":"Allen Athletics Center", "pos":Vector2(2740, 2110), "scene":"week3_gym"},
	{"id":"trippet", "name":"Trippet Hall", "pos":Vector2(450, 520), "scene":""},
	{"id":"dining", "name":"Dining / Student Life", "pos":Vector2(1100, 1770), "scene":""}
]

@onready var player: CharacterBody2D = $Player


var map_open := false
var map_key_was_down := false
var map_surface: Control

var guide: CanvasLayer
var guide_label: Label
var notice: Label
var notice_time := 0.0
var transitioning := false

# Week 2 phone.
var phone_canvas: CanvasLayer
var phone_panel: PanelContainer
var phone_label: Label
var phone_open := false
var phone_step := 0
var phone_choice_made := false
var phone_key_was_down := false

# South campus exit.
var south_exit_area: Area2D
var near_south_exit := false
var south_exit_prompt: Label

# Dinner destination menu.
var dinner_menu_open := false
var dinner_canvas: CanvasLayer
var dinner_panel: PanelContainer
var dinner_label: Label


func _ready() -> void:
	var spawns := {
		"start": Vector2(1550, 2370),
		"dorm": Vector2(650, 1970),
		"goodrich": Vector2(1580, 1300),
		"classroom": Vector2(1580, 1300),
		"library": Vector2(1180, 1300),
		"astronomy": Vector2(2450, 1140),
		"career_fair": Vector2(2500, 1740),
		"sigma_chi": Vector2(530, 1120),
		"allen": Vector2(2740, 2310),
		"south_exit": Vector2(1550, 2370)
	}

	player.global_position = spawns.get(
		GameState.campus_spawn_location,
		spawns["start"]
	)

	for building in BUILDINGS:
		if building["scene"] != "":
			_make_entrance(building)

	_make_guide()
	_make_phone_ui()
	_make_south_exit()
	_make_dinner_ui()
	queue_redraw()


func _physics_process(_delta: float) -> void:
	player.global_position = player.global_position.clamp(
		Vector2(32, 35),
		SIZE - Vector2(32, 35)
	)



func _process(delta: float) -> void:
	var map_key_down := Input.is_key_pressed(KEY_M)

	if map_key_down and not map_key_was_down:
		if not phone_open and not dinner_menu_open and not week8_meeting_open:
			map_open = not map_open
			guide.visible = map_open

			if map_open:
				player.velocity = Vector2.ZERO
				player.set_physics_process(false)
				map_surface.queue_redraw()
			else:
				player.set_physics_process(true)

	map_key_was_down = map_key_down

	if notice_time > 0:
		notice_time -= delta
		if notice_time <= 0:
			notice.hide()

	var phone_key_down := Input.is_key_pressed(KEY_P)

	if phone_key_down and not phone_key_was_down:
		if not dinner_menu_open and not map_open:
			_toggle_phone()

	phone_key_was_down = phone_key_down

	if phone_open and GameState.current_week == 2:
		if Input.is_key_pressed(KEY_1):
			_choose_brooke_text(1)
		elif Input.is_key_pressed(KEY_2):
			_choose_brooke_text(2)



# ==================================================
# WEEK 4 STORY HELPERS
# ==================================================

func _week4_has_marker(marker: String) -> bool:
	if not GameState.weekly_activities.has(4):
		return false

	var activities: Array = GameState.weekly_activities[4]
	return marker in activities


# ==================================================
# WEEK 2 PHONE
# ==================================================

func _toggle_phone() -> void:

	# Week 6: Read Summit's technical challenge.
	if GameState.current_week == 6:
		_open_week6_phone()
		return

	# Week 8: Read Brooke's message.
	if GameState.current_week == 8:
		_open_week8_phone()
		return

	if phone_open:
		phone_open = false
		phone_panel.hide()
		return

	if GameState.current_week != 2:
		_show_notice("Your phone has no new messages right now.")
		return

	if not GameState.brooke_phone_number:
		_show_notice("You don't have Brooke's number.")
		return

	phone_open = true
	phone_panel.show()

	if GameState.brooke_text_sent:
		phone_step = 2
		_show_phone_result()
	else:
		phone_step = 1
		phone_label.text = (
			"PHONE - BROOKE\n\n"
			+ "You have Brooke's number from the Sigma Chi party.\n\n"
			+ "What do you want to text her?\n\n"
			+ "[1] Hey Brooke! Want to grab coffee sometime?\n\n"
			+ "[2] Hey, what's up? We should hang out eventually.\n\n"
			+ "Press 1 or 2 to send your message.\n"
			+ "Press P to close your phone."
		)


func _choose_brooke_text(choice: int) -> void:
	if not phone_open or phone_step != 1:
		return

	if GameState.brooke_text_sent:
		return

	GameState.complete_brooke_text(choice)
	phone_choice_made = true
	phone_step = 2
	_show_phone_result()


func _show_phone_result() -> void:
	var next_objective: String = GameState.get_objective()

	if GameState.last_weekly_activity_week == GameState.current_week:
		next_objective = (
			"Return to your dorm and sleep "
			+ "to begin the next week."
		)

	if GameState.brooke_date_planned:
		phone_label.text = (
			"PHONE - BROOKE\n\n"
			+ "You: Hey Brooke! Want to grab coffee sometime?\n\n"
			+ "Brooke: Hey! I'd love to. Let's figure out a day.\n\n"
			+ "You made plans to see Brooke again!\n\n"
			+ "NEXT STEP:\n"
			+ next_objective + "\n\n"
			+ "Press P to close your phone."
		)
	else:
		phone_label.text = (
			"PHONE - BROOKE\n\n"
			+ "You: Hey, what's up? We should hang out eventually.\n\n"
			+ "Brooke: Hey! I'm pretty busy right now, but maybe another time.\n\n"
			+ "Brooke doesn't seem ready to make plans yet.\n\n"
			+ "NEXT STEP:\n"
			+ next_objective + "\n\n"
			+ "Press P to close your phone."
		)



func _make_phone_ui() -> void:
	phone_canvas = CanvasLayer.new()
	phone_canvas.layer = 80
	add_child(phone_canvas)

	phone_panel = PanelContainer.new()
	phone_canvas.add_child(phone_panel)

	phone_panel.position = Vector2(366, 14)
	phone_panel.custom_minimum_size = Vector2(420, 620)

	# Smartphone exterior.
	var phone_frame := StyleBoxFlat.new()
	phone_frame.bg_color = Color("#101319")
	phone_frame.border_color = Color("#737983")
	phone_frame.set_border_width_all(4)
	phone_frame.set_corner_radius_all(32)
	phone_frame.shadow_color = Color(0, 0, 0, 0.65)
	phone_frame.shadow_size = 12
	phone_frame.content_margin_left = 22
	phone_frame.content_margin_right = 22
	phone_frame.content_margin_top = 14
	phone_frame.content_margin_bottom = 14

	phone_panel.add_theme_stylebox_override(
		"panel", phone_frame
	)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	phone_panel.add_child(content)

	# Status bar.
	var status := HBoxContainer.new()
	content.add_child(status)

	var network := Label.new()
	network.text = "WABASH"
	network.add_theme_font_size_override("font_size", 12)
	network.add_theme_color_override(
		"font_color", Color("#BCC2CC")
	)
	status.add_child(network)

	var spacer_left := Control.new()
	spacer_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.add_child(spacer_left)

	# Front camera and speaker.
	var camera := Panel.new()
	camera.custom_minimum_size = Vector2(80, 18)

	var camera_style := StyleBoxFlat.new()
	camera_style.bg_color = Color("#000000")
	camera_style.set_corner_radius_all(10)
	camera.add_theme_stylebox_override("panel", camera_style)
	status.add_child(camera)

	var spacer_right := Control.new()
	spacer_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.add_child(spacer_right)

	var battery := Label.new()
	battery.text = "100%"
	battery.add_theme_font_size_override("font_size", 12)
	battery.add_theme_color_override(
		"font_color", Color("#77B78B")
	)
	status.add_child(battery)

	# Messaging app heading.
	var app_header := Label.new()
	app_header.text = "Messages"
	app_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	app_header.add_theme_font_size_override("font_size", 26)
	app_header.add_theme_color_override(
		"font_color", Color("#F1EEE8")
	)
	content.add_child(app_header)

	var subtitle := Label.new()
	subtitle.text = "LAST SEMESTER OF COLLEGE"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 11)
	subtitle.add_theme_color_override(
		"font_color", Color("#D9BD80")
	)
	content.add_child(subtitle)

	content.add_child(HSeparator.new())

	# Scrollable message area.
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 440)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)

	var message_card := PanelContainer.new()
	message_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(message_card)

	var message_style := StyleBoxFlat.new()
	message_style.bg_color = Color("#222C39")
	message_style.border_color = Color("#394B60")
	message_style.set_border_width_all(1)
	message_style.set_corner_radius_all(16)
	message_style.content_margin_left = 16
	message_style.content_margin_right = 16
	message_style.content_margin_top = 16
	message_style.content_margin_bottom = 16

	message_card.add_theme_stylebox_override(
		"panel", message_style
	)

	# Preserve the original message label.
	# All Week 2, 6 and 8 messages still use this.
	phone_label = Label.new()
	phone_label.custom_minimum_size = Vector2(310, 0)
	phone_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	phone_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	phone_label.add_theme_font_size_override("font_size", 17)
	phone_label.add_theme_constant_override("line_spacing", 4)
	phone_label.add_theme_color_override(
		"font_color", Color("#EAF0F7")
	)

	message_card.add_child(phone_label)

	# Bottom navigation.
	content.add_child(HSeparator.new())

	var close_hint := Label.new()
	close_hint.text = "P  |  Close phone"
	close_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_hint.add_theme_font_size_override("font_size", 14)
	close_hint.add_theme_color_override(
		"font_color", Color("#D9BD80")
	)
	content.add_child(close_hint)

	# Smartphone home indicator.
	var home_indicator := Panel.new()
	home_indicator.custom_minimum_size = Vector2(110, 5)
	home_indicator.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var home_style := StyleBoxFlat.new()
	home_style.bg_color = Color("#D5D8DF")
	home_style.set_corner_radius_all(4)
	home_indicator.add_theme_stylebox_override(
		"panel", home_style
	)

	content.add_child(home_indicator)

	phone_panel.hide()

# ==================================================
# BUILDING ENTRANCES
# ==================================================

func _make_entrance(b: Dictionary) -> void:
	var area := Area2D.new()
	area.name = str(b["id"]) + "Entrance"
	area.position = b["pos"] + Vector2(0, 128)
	area.collision_layer = 0
	area.collision_mask = 1

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(115, 48)
	col.shape = shape

	area.add_child(col)
	add_child(area)

	area.body_entered.connect(
		func(body: Node2D):
			if body != player or transitioning:
				return

			if phone_open or dinner_menu_open:
				return

			if GameState.current_week == 0:
				if b["id"] == "dorm":
					pass
				elif (
					b["id"] == "goodrich"
					and GameState.week0_carl_met
				):
					pass
				else:
					_show_notice(
						"Week 0: Find Carl first, "
						+ "then meet your advisor "
						+ "in Goodrich Hall."
					)
					return

			if b["id"] == "allen":
				_handle_allen_center()
				return

			if b["id"] == "astronomy":
				if not GameState.is_enrolled("Astronomy"):
					_show_notice(
						"You aren't enrolled in "
						+ "Astronomy this semester."
					)
					return

			transitioning = true
			GameState.campus_spawn_location = b["id"]

			get_tree().call_deferred(
				"change_scene_to_file",
				str(b["scene"])
			)
	)


# ==================================================
# WEEK 3 GYM
# ==================================================

func _handle_allen_center() -> void:
	
	if GameState.current_week == 2:
		var activities: Array = GameState.weekly_activities.get(2, [])

		if GameState.get_main_choice(2) == "basketball":
			_show_notice(
				"You already played basketball with Carl. "
				+ "Return to your dorm."
			)
			return

		if "basketball_planned" not in activities:
			_show_notice(
				"Talk to Carl and make basketball plans first."
			)
			return

		if GameState.play_basketball_with_carl():
			_show_notice(
				"You and Carl shoot some hoops! "
				+ "Carl friendship +10, Social +10, "
				+ "Stress -5. Return to your dorm."
			)
		else:
			_show_notice(
				"Unable to complete basketball right now."
			)
		return

	if GameState.current_week != 3:
		_show_notice(
			"The Allen Center gym activity "
			+ "is not available this week."
		)
		return

	if GameState.has_main_choice(3):
		var choice := GameState.get_main_choice(3)

		if choice == "gym":
			_show_notice(
				"You already lifted with Carl "
				+ "this week. Return to your dorm."
			)
		else:
			_show_notice(
				"You already chose to work on "
				+ "your CS project at Lilly Library."
			)
		return

	if not GameState.can_lift_with_carl():
		_show_notice(
			"You cannot start the gym activity "
			+ "right now."
		)
		return

	if GameState.lift_with_carl():
		GameState.campus_spawn_location = "allen"

		_show_notice(
			"You and Carl finish a great workout! "
			+ "Carl friendship +5. "
			+ "Return to your dorm."
		)

		print("Week 3 gym activity completed.")
	else:
		_show_notice(
			"Unable to complete the gym activity."
		)


# ==================================================
# REUSABLE SOUTH CAMPUS EXIT
# ==================================================

func _make_south_exit() -> void:
	south_exit_area = Area2D.new()
	south_exit_area.name = "SouthCampusExit"
	south_exit_area.position = SOUTH_EXIT_POSITION
	south_exit_area.collision_layer = 0
	south_exit_area.collision_mask = 1

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(240, 65)
	collision.shape = shape
	south_exit_area.add_child(collision)
	add_child(south_exit_area)

	south_exit_area.body_entered.connect(
		_on_south_exit_entered
	)
	south_exit_area.body_exited.connect(
		_on_south_exit_exited
	)

	var canvas := CanvasLayer.new()
	canvas.layer = 15
	add_child(canvas)

	south_exit_prompt = Label.new()
	south_exit_prompt.position = Vector2(235, 535)
	south_exit_prompt.custom_minimum_size = Vector2(750, 45)
	south_exit_prompt.add_theme_font_size_override(
		"font_size", 21
	)
	south_exit_prompt.add_theme_color_override(
		"font_color", Color.WHITE
	)
	south_exit_prompt.add_theme_color_override(
		"font_shadow_color", Color.BLACK
	)
	canvas.add_child(south_exit_prompt)
	south_exit_prompt.hide()


func _on_south_exit_entered(body: Node2D) -> void:
	if body != player:
		return

	near_south_exit = true
	_update_south_exit_prompt()


func _on_south_exit_exited(body: Node2D) -> void:
	if body != player:
		return

	near_south_exit = false
	south_exit_prompt.hide()


func _update_south_exit_prompt() -> void:
	if not near_south_exit:

		south_exit_prompt.hide()
		return
	if GameState.current_week == 8:
		if GameState.has_late_event(8):
			south_exit_prompt.text = (
				"Week 8 complete. Return to your dorm."
			)
		elif not GameState.late_activity_done(
			"brooke_message"
		):
			south_exit_prompt.text = (
				"Press P to check your phone first."
			)
		else:
			south_exit_prompt.text = (
				"Press E to meet Brooke."
			)

		south_exit_prompt.show()
		return
	if GameState.current_week == 4:
		if not GameState.week4_astronomy_completed:
			south_exit_prompt.text = (
				"Complete Astronomy at Hays Hall first."
			)

		elif GameState.has_main_choice(4):
			south_exit_prompt.text = (
				"Week 4 main activity already completed."
			)

		elif not _week4_has_marker("week4_invited"):
			south_exit_prompt.text = (
				"Return to your dorm and talk to Carl first."
			)

		elif not _week4_has_marker("week4_plan_dinner"):
			south_exit_prompt.text = (
				"You planned to work at Lilly Library."
			)

		else:
			south_exit_prompt.text = (
				"Press E to leave campus "
				+ "and meet Carl for dinner."
			)
	else:
		south_exit_prompt.text = (
			"No off-campus event is available right now."
		)

	south_exit_prompt.show()


func _unhandled_key_input(event: InputEvent) -> void:
	if map_open:
		return
	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if week8_meeting_open:
		var date_choice: int = 0

		match event.keycode:
			KEY_1, KEY_KP_1:
				date_choice = 1
			KEY_2, KEY_KP_2:
				date_choice = 2
			KEY_3, KEY_KP_3:
				date_choice = 3

		if date_choice != 0:
			_finish_week8_meeting(date_choice)
			get_viewport().set_input_as_handled()
		return

	if dinner_menu_open:
		match event.keycode:
			KEY_1, KEY_KP_1:
				_complete_dinner("McDonald's")
			KEY_2, KEY_KP_2:
				_complete_dinner("Steak 'n Shake")
			KEY_ESCAPE:
				_close_dinner_menu()

		get_viewport().set_input_as_handled()
		return

	if event.keycode == KEY_E and near_south_exit:
		_try_south_exit()
		get_viewport().set_input_as_handled()


func _try_south_exit() -> void:
	if transitioning or phone_open:
		return

	# Week 8: Meet Brooke at the south exit.
	if GameState.current_week == 8:
		_start_week8_meeting()
		return

	if GameState.current_week == 4:
		if not GameState.week4_astronomy_completed:
			_show_notice(
				"Complete Astronomy at Hays Hall first."
			)
			return

		if GameState.has_main_choice(4):
			_show_notice(
				"You already completed your "
				+ "Week 4 main activity."
			)
			return

		if not _week4_has_marker("week4_invited"):
			_show_notice(
				"Return to your dorm and talk to Carl."
			)
			return

		if not _week4_has_marker("week4_plan_dinner"):
			_show_notice(
				"You chose to work at Lilly Library."
			)
			return

		_open_dinner_menu()
		return

	_show_notice(
		"There is no off-campus activity "
		+ "available right now."
	)


# ==================================================
# WEEK 4 DINNER
# ==================================================

func _make_dinner_ui() -> void:
	dinner_canvas = CanvasLayer.new()
	dinner_canvas.layer = 40
	add_child(dinner_canvas)

	dinner_panel = PanelContainer.new()
	dinner_panel.position = Vector2(176, 205)
	dinner_panel.custom_minimum_size = Vector2(800, 0)
	dinner_canvas.add_child(dinner_panel)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#181C24")
	panel_style.border_color = Color("#D9BD80")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(12)
	panel_style.shadow_color = Color(0, 0, 0, 0.55)
	panel_style.shadow_size = 8
	panel_style.content_margin_left = 20
	panel_style.content_margin_right = 20
	panel_style.content_margin_top = 16
	panel_style.content_margin_bottom = 16

	dinner_panel.add_theme_stylebox_override("panel", panel_style)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	dinner_panel.add_child(content)

	var heading := Label.new()
	heading.text = "OFF CAMPUS | DINNER WITH CARL"
	heading.add_theme_font_size_override("font_size", 21)
	heading.add_theme_color_override("font_color", Color("#D9BD80"))
	content.add_child(heading)

	content.add_child(HSeparator.new())

	dinner_label = Label.new()
	dinner_label.custom_minimum_size = Vector2(740, 0)
	dinner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dinner_label.add_theme_font_size_override("font_size", 18)
	dinner_label.add_theme_color_override("font_color", Color("#F1EEE8"))
	content.add_child(dinner_label)

	var restaurants := ["McDonald's", "Steak 'n Shake"]

	for i in range(restaurants.size()):
		var restaurant: String = restaurants[i]

		var option := Button.new()
		option.text = "0" + str(i + 1) + "   " + restaurant
		option.custom_minimum_size = Vector2(0, 44)
		option.alignment = HORIZONTAL_ALIGNMENT_LEFT
		option.focus_mode = Control.FOCUS_NONE
		option.add_theme_font_size_override("font_size", 18)
		option.add_theme_color_override("font_color", Color("#F1EEE8"))

		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("#292E38")
		normal.border_color = Color("#55515A")
		normal.set_border_width_all(1)
		normal.set_corner_radius_all(7)
		normal.content_margin_left = 14
		normal.content_margin_right = 14
		normal.content_margin_top = 8
		normal.content_margin_bottom = 8

		var hover := normal.duplicate() as StyleBoxFlat
		hover.bg_color = Color("#39414D")
		hover.border_color = Color("#D9BD80")

		var pressed := normal.duplicate() as StyleBoxFlat
		pressed.bg_color = Color("#454D59")

		option.add_theme_stylebox_override("normal", normal)
		option.add_theme_stylebox_override("hover", hover)
		option.add_theme_stylebox_override("pressed", pressed)

		option.pressed.connect(_complete_dinner.bind(restaurant))
		content.add_child(option)

	var effects := Label.new()
	effects.text = "Cost: $25     |     Stress -5     |     Carl friendship +10"
	effects.add_theme_font_size_override("font_size", 16)
	effects.add_theme_color_override("font_color", Color("#77B78B"))
	content.add_child(effects)

	content.add_child(HSeparator.new())

	var footer := Label.new()
	footer.text = "Press 1 or 2 to select a restaurant  |  ESC to cancel"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	footer.add_theme_font_size_override("font_size", 13)
	footer.add_theme_color_override("font_color", Color("#BCC2CC"))
	content.add_child(footer)

	dinner_panel.hide()



func _open_dinner_menu() -> void:
	if dinner_menu_open:
		return

	if not _week4_has_marker("week4_plan_dinner"):
		return

	if not GameState.can_choose_main_activity("carl_hangout"):
		_show_notice(
			"Dinner with Carl is not available."
		)
		return

	dinner_menu_open = true
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)

	dinner_label.text = (
		"You meet Carl at the south campus exit.\n\n"
		+ "Carl: Aight, where we eating?"
	)

	dinner_panel.show()
	south_exit_prompt.hide()


func _complete_dinner(restaurant: String) -> void:
	if not dinner_menu_open:
		return

	if not _week4_has_marker("week4_plan_dinner"):
		_close_dinner_menu()
		return


	if not GameState.can_afford(25):
		var activities: Array = (
			GameState.weekly_activities.get(4, [])
		)

		activities.erase("week4_plan_dinner")

		if "week4_plan_library" not in activities:
			activities.append("week4_plan_library")

		GameState.weekly_activities[4] = activities
		GameState.week4_invitation_choice = "library"

		_close_dinner_menu()

		_show_notice(
			"Not enough money for dinner. "
			+ "Your plan has changed to "
			+ "CS project work at Lilly Library."
		)
		return


	if not GameState.complete_week4_dinner():
		_close_dinner_menu()
		_show_notice(
			"Unable to complete dinner. "
			+ "Check your weekly activity."
		)
		return

	_close_dinner_menu()

	_show_notice(
		"You and Carl grab food at "
		+ restaurant
		+ "! Money -$25, Stress -5, Carl +10."
	)

	print("Week 4 dinner restaurant: ", restaurant)
	print("Week 4 main choice: ", GameState.get_main_choice(4))


func _close_dinner_menu() -> void:
	dinner_menu_open = false
	dinner_panel.hide()

	player.velocity = Vector2.ZERO
	player.set_physics_process(true)

	_update_south_exit_prompt()


# ==================================================
# CAMPUS GUIDE
# ==================================================

func _make_guide() -> void:
	guide = CanvasLayer.new()
	guide.layer = 70
	add_child(guide)

	# Darkened background.
	var backdrop := ColorRect.new()
	guide.add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
	backdrop.color = Color(0.02, 0.03, 0.05, 0.82)

	# Centered map surface.
	map_surface = Control.new()
	guide.add_child(map_surface)

	map_surface.set_anchors_and_offsets_preset(
		Control.PRESET_CENTER
	)

	map_surface.offset_left = -535
	map_surface.offset_right = 535
	map_surface.offset_top = -305
	map_surface.offset_bottom = 305

	map_surface.draw.connect(_draw_campus_map)

	guide.visible = false

	# Preserve the original notification system.
	var hud := CanvasLayer.new()
	hud.layer = 12
	add_child(hud)

	notice = Label.new()
	notice.position = Vector2(170, 570)

	notice.add_theme_font_size_override(
		"font_size", 20
	)

	notice.add_theme_color_override(
		"font_color", Color.WHITE
	)

	notice.add_theme_color_override(
		"font_shadow_color", Color.BLACK
	)

	hud.add_child(notice)
	notice.hide()


# ==================================================
# GRAPHICAL CAMPUS MAP
# ==================================================

func _draw_campus_map() -> void:
	var gold := Color("#D9BD80")
	var cream := Color("#F1EEE8")
	var muted := Color("#BCC2CC")

	# Main panel.
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("#181C24")
	frame.border_color = Color("#70634E")
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(14)
	frame.shadow_color = Color(0, 0, 0, 0.5)
	frame.shadow_size = 8

	map_surface.draw_style_box(
		frame,
		Rect2(0, 0, 1070, 610)
	)

	_map_text(
		"LAST SEMESTER OF COLLEGE",
		Vector2(25, 28), 13, gold
	)

	_map_text(
		"Wabash College",
		Vector2(25, 61), 29, cream
	)

	_map_text(
		"CAMPUS DIRECTORY",
		Vector2(270, 60), 15, muted
	)

	# Close instruction.
	map_surface.draw_rect(
		Rect2(920, 20, 125, 38),
		Color("#303640")
	)

	_map_text(
		"M  |  Close",
		Vector2(938, 45), 16, gold
	)

	map_surface.draw_line(
		Vector2(25, 75),
		Vector2(1045, 75),
		Color("#55515A"),
		1
	)

	# Map area.
	var map_area := Rect2(25, 90, 790, 460)

	map_surface.draw_rect(
		map_area,
		Color("#344D38")
	)

	map_surface.draw_rect(
		map_area,
		Color("#8D9975"),
		false,
		2
	)

	var map_scale := Vector2(
		790.0 / SIZE.x,
		460.0 / SIZE.y
	)

	var origin := map_area.position

	# Decorative greenery.
	var rng := RandomNumberGenerator.new()
	rng.seed = 241

	for i in range(180):
		var p := Vector2(
			rng.randf_range(35, 805),
			rng.randf_range(100, 540)
		)

		map_surface.draw_circle(
			p, 4, Color("#426448")
		)

		map_surface.draw_circle(
			p + Vector2(-1, -2),
			3,
			Color("#527B50")
		)

	# Actual campus pathways.
	_map_path(
		Rect2(1500, 210, 160, 2340),
		origin,
		map_scale
	)

	for y in [620, 1170, 1830, 2250]:
		_map_path(
			Rect2(250, y, 2790, 110),
			origin,
			map_scale
		)

	for x in [650, 1100, 2050, 2500]:
		_map_path(
			Rect2(x - 40, 620, 80, 1230),
			origin,
			map_scale
		)

	# Buildings use their real gameplay coordinates.
	for building in BUILDINGS:
		var world_pos: Vector2 = building["pos"]
		var p: Vector2 = origin + world_pos * map_scale

		var active: bool = building["scene"] != ""

		var building_color := Color("#A55347")

		if not active:
			building_color = Color("#858A7B")

		# Building shadow.
		map_surface.draw_rect(
			Rect2(p.x - 31, p.y - 15, 68, 38),
			Color(0, 0, 0, 0.25)
		)

		# Main building.
		map_surface.draw_rect(
			Rect2(p.x - 34, p.y - 19, 68, 38),
			building_color
		)

		map_surface.draw_rect(
			Rect2(p.x - 34, p.y - 19, 68, 38),
			Color("#D4C5A7"),
			false,
			1
		)

		# Roof.
		map_surface.draw_rect(
			Rect2(p.x - 37, p.y - 22, 74, 10),
			Color("#45434A")
		)

		# Windows.
		for j in range(3):
			map_surface.draw_rect(
				Rect2(
					p.x - 25 + j * 20,
					p.y - 7,
					10,
					10
				),
				Color("#A9C6CF")
			)

		# Entrance.
		if active:
			map_surface.draw_rect(
				Rect2(p.x - 6, p.y + 8, 12, 11),
				Color("#E7D5A6")
			)

		var building_name: String = str(building["name"])

		# Shorten long names for readability.
		match str(building["id"]):
			"allen":
				building_name = "Allen Center"
			"astronomy":
				building_name = "Hays Hall"
			"dining":
				building_name = "Dining"
			"dorm":
				building_name = "Residence Hall"

		var text_width := ThemeDB.fallback_font.get_string_size(
			building_name,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			12
		).x

		map_surface.draw_rect(
			Rect2(
				p.x - text_width / 2 - 5,
				p.y - 41,
				text_width + 10,
				18
			),
			Color("#192C23")
		)

		_map_text(
			building_name,
			Vector2(
				p.x - text_width / 2,
				p.y - 28
			),
			12,
			cream
		)

	# South campus exit.
	var exit_pos: Vector2 = (
		origin + SOUTH_EXIT_POSITION * map_scale
	)

	map_surface.draw_rect(
		Rect2(exit_pos.x - 32, exit_pos.y - 8, 64, 12),
		gold
	)

	_map_text(
		"SOUTH EXIT",
		exit_pos + Vector2(40, 3),
		12,
		cream
	)

	# Current player location.
	var player_pos: Vector2 = (
		origin + player.global_position * map_scale
	)

	map_surface.draw_circle(
		player_pos,
		12,
		Color(0.35, 0.8, 1.0, 0.3)
	)

	map_surface.draw_circle(
		player_pos,
		7,
		Color.WHITE
	)

	map_surface.draw_circle(
		player_pos,
		5,
		Color("#65C9F1")
	)

	# Compass.
	_map_text(
		"N",
		Vector2(780, 112),
		17,
		gold
	)

	map_surface.draw_colored_polygon(
		PackedVector2Array([
			Vector2(785, 118),
			Vector2(775, 142),
			Vector2(785, 136),
			Vector2(795, 142)
		]),
		gold
	)

	# Sidebar.
	map_surface.draw_rect(
		Rect2(830, 90, 215, 460),
		Color("#222832")
	)

	_map_text(
		"MAP LEGEND",
		Vector2(845, 120),
		15,
		gold
	)

	map_surface.draw_circle(
		Vector2(854, 150),
		6,
		Color("#65C9F1")
	)

	_map_text(
		"You are here",
		Vector2(870, 155),
		15,
		cream
	)

	map_surface.draw_rect(
		Rect2(847, 176, 14, 14),
		Color("#A55347")
	)

	_map_text(
		"Activity building",
		Vector2(870, 188),
		14,
		cream
	)

	map_surface.draw_rect(
		Rect2(847, 210, 14, 14),
		Color("#858A7B")
	)

	_map_text(
		"Campus landmark",
		Vector2(870, 222),
		14,
		cream
	)

	map_surface.draw_line(
		Vector2(845, 245),
		Vector2(1030, 245),
		Color("#55515A"),
		1
	)

	_map_text(
		"KEY LOCATIONS",
		Vector2(845, 273),
		15,
		gold
	)

	_map_text("Residence Hall", Vector2(845, 302), 15, cream)
	_map_text("Dorm and Carl", Vector2(845, 320), 12, muted)

	_map_text("Goodrich Hall", Vector2(845, 349), 15, cream)
	_map_text("Advising and CS", Vector2(845, 367), 12, muted)

	_map_text("Lilly Library", Vector2(845, 396), 15, cream)
	_map_text("CS project work", Vector2(845, 414), 12, muted)

	_map_text("Career Services", Vector2(845, 443), 15, cream)
	_map_text("Career preparation", Vector2(845, 461), 12, muted)

	_map_text("South Exit", Vector2(845, 490), 15, cream)
	_map_text("Off-campus events", Vector2(845, 508), 12, muted)

	# Footer.
	_map_text(
		"Walk onto a building's front doorstep to enter.",
		Vector2(25, 575),
		15,
		cream
	)

	_map_text(
		"Campus layout adapted for gameplay.",
		Vector2(25, 596),
		12,
		muted
	)

	_map_text(
		"Press M to return",
		Vector2(885, 586),
		16,
		gold
	)


func _map_path(
	world_rect: Rect2,
	origin: Vector2,
	map_scale: Vector2
) -> void:
	var r := Rect2(
		origin + world_rect.position * map_scale,
		world_rect.size * map_scale
	)

	map_surface.draw_rect(
		r.grow(1),
		Color("#8D8A70")
	)

	map_surface.draw_rect(
		r,
		Color("#CFC3A8")
	)


func _map_text(
	message: String,
	pos: Vector2,
	font_size: int,
	color: Color
) -> void:
	map_surface.draw_string(
		ThemeDB.fallback_font,
		pos,
		message,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)

func _show_notice(message: String) -> void:
	notice.text = message
	notice.show()
	notice_time = 3.0


# ==================================================
# CAMPUS DRAWING
# ==================================================


func _draw() -> void:
	# Campus lawn
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("#729653"))

	var rng := RandomNumberGenerator.new()
	rng.seed = 241

	# Grass texture
	for i in range(4200):
		var p := Vector2(
			rng.randf_range(0, SIZE.x),
			rng.randf_range(0, SIZE.y)
		)
		var shade := Color("#66894B")
		if i % 3 == 0:
			shade = Color("#83A65E")
		draw_line(p, p + Vector2(3, -5), shade, 2)

	# Original sidewalk layout
	_draw_walkway(Rect2(1500, 210, 160, 2340))

	for y in [620, 1170, 1830, 2250]:
		_draw_walkway(Rect2(250, y, 2790, 110))

	for x in [650, 1100, 2050, 2500]:
		_draw_walkway(Rect2(x - 40, 620, 80, 1230))

	# Detailed trees
	for i in range(100):
		var x := float(105 + (i * 379) % 3070)
		var y := float(115 + (i * 227) % 2290)
		var p := Vector2(x, y)
		var near_building := false

		for b in BUILDINGS:
			if p.distance_to(b["pos"]) < 230:
				near_building = true
				break

		if near_building:
			continue

		if Rect2(1460, 210, 240, 2340).has_point(p):
			continue

		var near_path := false

		for path_y in [620, 1170, 1830, 2250]:
			if abs(y - path_y - 55) < 90:
				near_path = true

		for path_x in [650, 1100, 2050, 2500]:
			if y > 580 and y < 1890:
				if abs(x - path_x) < 75:
					near_path = true

		if not near_path:
			_draw_campus_tree(p)

	# Wabash entrance sign
	draw_rect(Rect2(1378, 2338, 430, 80), Color(0, 0, 0, 0.22))
	draw_rect(Rect2(1370, 2330, 430, 80), Color("#761D29"))
	draw_rect(Rect2(1376, 2336, 418, 68), Color("#A92335"))
	draw_rect(Rect2(1382, 2342, 406, 56), Color("#D4B77D"), false, 2)

	_write(
		"WELCOME TO WABASH",
		Vector2(1400, 2380),
		26,
		Color("#FFF4DF")
	)

	# Off-campus exit
	draw_rect(Rect2(1405, 2450, 300, 70), Color(0, 0, 0, 0.2))
	draw_rect(Rect2(1400, 2445, 300, 70), Color("#253B43"))
	draw_rect(Rect2(1407, 2452, 286, 56), Color("#47666C"))
	draw_rect(Rect2(1412, 2457, 276, 46), Color("#91AAA7"), false, 2)

	_write(
		"OFF CAMPUS - EXIT",
		Vector2(1430, 2486),
		23,
		Color.WHITE
	)

	for b in BUILDINGS:
		_draw_building(b)


func _draw_walkway(r: Rect2) -> void:
	# Stone border and pavement
	draw_rect(r.grow(5), Color("#9C967B"))
	draw_rect(r, Color("#D8CCB4"))

	for x in range(int(r.position.x), int(r.end.x), 48):
		draw_line(
			Vector2(x, r.position.y),
			Vector2(x, r.end.y),
			Color("#C4B69E"),
			1
		)

	for y in range(int(r.position.y), int(r.end.y), 36):
		draw_line(
			Vector2(r.position.x, y),
			Vector2(r.end.x, y),
			Color("#C4B69E"),
			1
		)


func _draw_campus_tree(p: Vector2) -> void:
	# Tree shadow
	draw_set_transform(p + Vector2(12, 15), 0, Vector2(1.2, 0.65))
	draw_circle(Vector2.ZERO, 31, Color(0, 0, 0, 0.18))
	draw_set_transform(Vector2.ZERO)

	# Trunk
	draw_rect(Rect2(p + Vector2(-6, 5), Vector2(12, 32)), Color("#674B32"))
	draw_rect(Rect2(p + Vector2(-6, 5), Vector2(4, 32)), Color("#92704A"))

	# Layered foliage
	draw_circle(p, 32, Color("#304E32"))
	draw_circle(p + Vector2(7, -3), 28, Color("#426B3B"))
	draw_circle(p + Vector2(-12, -9), 24, Color("#527E43"))
	draw_circle(p + Vector2(4, -17), 23, Color("#638F4C"))
	draw_circle(p + Vector2(-12, -20), 13, Color("#79A35A"))
	draw_circle(p + Vector2(15, -12), 10, Color("#709A53"))


func _draw_building(b: Dictionary) -> void:
	var p: Vector2 = b["pos"]
	var r := Rect2(p - Vector2(145, 100), Vector2(290, 210))

	var wall := Color("#A65C48")
	var mortar := Color("#BC7962")
	var roof := Color("#45434A")

	if b["id"] == "chapel":
		wall = Color("#DDD0B6")
		mortar = Color("#C4B69C")
	elif b["id"] == "library":
		wall = Color("#96604D")
	elif b["id"] == "allen":
		wall = Color("#A28E73")
		mortar = Color("#B6A38B")
	elif b["id"] == "dorm":
		wall = Color("#A66B50")

	# Building shadow and foundation
	draw_rect(Rect2(r.position + Vector2(13, 15), r.size), Color(0, 0, 0, 0.24))
	draw_rect(r.grow(3), Color("#665345"))
	draw_rect(r, wall)

	# Brickwork
	for row in range(10):
		var yy := r.position.y + row * 21

		draw_line(
			Vector2(r.position.x, yy),
			Vector2(r.end.x, yy),
			mortar,
			1
		)

		var offset := 0
		if row % 2 == 1:
			offset = 18

		for col in range(9):
			var xx := r.position.x + col * 36 + offset

			if xx < r.end.x:
				draw_line(
					Vector2(xx, yy),
					Vector2(xx, yy + 21),
					mortar,
					1
				)

	# Architectural trim
	draw_rect(Rect2(p.x - 145, p.y - 88, 290, 8), Color("#E0CCAC"))
	draw_rect(Rect2(p.x - 145, p.y + 98, 290, 12), Color("#776554"))

	# Layered roof
	draw_rect(Rect2(p.x - 157, p.y - 119, 314, 34), Color("#302F36"))
	draw_rect(Rect2(p.x - 152, p.y - 116, 304, 24), roof)
	draw_rect(Rect2(p.x - 152, p.y - 116, 304, 5), Color("#6D6870"))

	for i in range(12):
		var xx := p.x - 145 + i * 25
		draw_line(
			Vector2(xx, p.y - 110),
			Vector2(xx, p.y - 93),
			Color("#57545D"),
			1
		)

	# Detailed windows
	for j in range(4):
		var wx := p.x - 110 + j * 65
		var wy := p.y - 58

		draw_rect(Rect2(wx - 4, wy - 4, 45, 56), Color("#E3D0AD"))
		draw_rect(Rect2(wx, wy, 37, 48), Color("#344B5C"))
		draw_rect(Rect2(wx + 3, wy + 3, 14, 20), Color("#7FA8B8"))
		draw_rect(Rect2(wx + 20, wy + 3, 14, 20), Color("#618C9F"))
		draw_rect(Rect2(wx + 3, wy + 26, 14, 19), Color("#52758A"))
		draw_rect(Rect2(wx + 20, wy + 26, 14, 19), Color("#456779"))

		draw_line(
			Vector2(wx + 18, wy),
			Vector2(wx + 18, wy + 48),
			Color("#DDD2BA"),
			3
		)

		draw_line(
			Vector2(wx, wy + 24),
			Vector2(wx + 37, wy + 24),
			Color("#DDD2BA"),
			3
		)

		draw_rect(Rect2(wx - 7, wy + 48, 51, 5), Color("#E3D0AD"))

	# Entrance doorway
	draw_rect(Rect2(p.x - 42, p.y + 34, 84, 78), Color("#D8C5A6"))
	draw_rect(Rect2(p.x - 35, p.y + 42, 70, 70), Color("#493B34"))
	draw_rect(Rect2(p.x - 28, p.y + 49, 56, 62), Color("#805B3F"))
	draw_rect(Rect2(p.x - 23, p.y + 54, 20, 24), Color("#52798B"))
	draw_rect(Rect2(p.x + 3, p.y + 54, 20, 24), Color("#52798B"))

	draw_line(
		Vector2(p.x, p.y + 49),
		Vector2(p.x, p.y + 111),
		Color("#493B34"),
		3
	)

	draw_circle(p + Vector2(-7, 88), 3, Color("#D9B66B"))
	draw_circle(p + Vector2(7, 88), 3, Color("#D9B66B"))

	# Decorative shrubs
	for side in [-1, 1]:
		var shrub := p + Vector2(side * 105, 96)
		draw_circle(shrub + Vector2(3, 5), 20, Color("#425B36"))
		draw_circle(shrub, 18, Color("#527C40"))
		draw_circle(shrub + Vector2(-5, -6), 11, Color("#71954F"))

	# Building nameplate
	var building_name := str(b["name"])
	var text_width := ThemeDB.fallback_font.get_string_size(
		building_name,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		21
	).x

	var sign_width := maxf(160.0, text_width + 28.0)

	draw_rect(
		Rect2(p.x - sign_width / 2, p.y - 165, sign_width, 34),
		Color("#702633")
	)

	draw_rect(
		Rect2(p.x - sign_width / 2 + 3, p.y - 162, sign_width - 6, 28),
		Color("#A52B39")
	)

	_write(
		building_name,
		Vector2(p.x - text_width / 2, p.y - 141),
		21,
		Color("#FFF4DF")
	)

	# Preserve original entrance position
	if b["scene"] != "":
		draw_rect(Rect2(p.x - 52, p.y + 116, 104, 15), Color("#E5D4A6"))

		_write(
			"ENTER",
			Vector2(p.x - 28, p.y + 132),
			16,
			Color("#26392A")
		)

func _write(
	t: String,
	pos: Vector2,
	size: int,
	color: Color
) -> void:
	draw_string(
		ThemeDB.fallback_font,
		pos,
		t,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		size,
		color
	)

# ==================================================
# WEEKS 6 AND 8 - CAMPUS STORY EVENTS
# ==================================================

var week8_meeting_open: bool = false
var week8_meeting_panel: PanelContainer


func _open_week6_phone() -> void:
	if phone_open:
		phone_open = false
		phone_panel.hide()
		return

	phone_open = true
	phone_panel.show()

	if not GameState.late_activity_done(
		"summit_message"
	):
		GameState.complete_late_activity(
			"summit_message"
		)

	var message: String = (
		"PHONE - SUMMIT TECHNOLOGIES\n\n"
		+ "Subject: Technical Challenge\n\n"
	)

	if (
		GameState.summit_recruiter_contact
		or GameState.week5_summit_completed
	):
		message += (
			"Thank you for meeting with us "
			+ "at the Career Fair.\n\n"
			+ "We would like you to complete "
			+ "a technical programming challenge "
			+ "to continue your application.\n\n"
		)
	else:
		message += (
			"You review an opportunity to "
			+ "complete a technical challenge, "
			+ "but you haven't established "
			+ "a recruiter connection.\n\n"
		)

	message += (
		"NEXT OBJECTIVE:\n"
		+ "Visit Goodrich Hall and speak "
		+ "with your CS professor.\n\n"
		+ "Press P to close your phone."
	)

	phone_label.text = message


func _open_week8_phone() -> void:
	if phone_open:
		phone_open = false
		phone_panel.hide()
		return

	phone_open = true
	phone_panel.show()

	if not GameState.late_activity_done(
		"brooke_message"
	):
		GameState.complete_late_activity(
			"brooke_message"
		)

	if (
		GameState.brooke_romance_closed
		or not GameState.brooke_date_planned
	):
		phone_label.text = (
			"PHONE - BROOKE\n\n"
			+ "You think about how things "
			+ "have changed between you "
			+ "and Brooke this semester.\n\n"
			+ "There's still an opportunity "
			+ "to talk, but a romantic date "
			+ "isn't currently possible.\n\n"
			+ "NEXT OBJECTIVE:\n"
			+ "Go to the south campus exit "
			+ "and decide how to move forward.\n\n"
			+ "Press P to close your phone."
		)
	else:
		phone_label.text = (
			"PHONE - BROOKE\n\n"
			+ "Brooke: Hey! We should talk "
			+ "about what happens after "
			+ "graduation. Are you free "
			+ "to meet tonight?\n\n"
			+ "You: Yeah, let's meet up.\n\n"
			+ "NEXT OBJECTIVE:\n"
			+ "Meet Brooke at the south "
			+ "campus exit.\n\n"
			+ "Press P to close your phone."
		)



func _start_week8_meeting() -> void:
	if GameState.has_late_event(8):
		_show_notice(
			"Your Week 8 storyline is complete. Return to your dorm."
		)
		return

	if not GameState.late_activity_done("brooke_message"):
		_show_notice("Press P to check your phone first.")
		return

	if week8_meeting_open:
		return

	week8_meeting_open = true

	var canvas := CanvasLayer.new()
	canvas.layer = 90
	add_child(canvas)

	week8_meeting_panel = PanelContainer.new()
	week8_meeting_panel.custom_minimum_size = Vector2(900, 0)
	canvas.add_child(week8_meeting_panel)

	# Modern dialogue panel.
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#181C24")
	panel_style.border_color = Color("#D9BD80")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(12)
	panel_style.shadow_color = Color(0, 0, 0, 0.55)
	panel_style.shadow_size = 10
	panel_style.content_margin_left = 22
	panel_style.content_margin_right = 22
	panel_style.content_margin_top = 18
	panel_style.content_margin_bottom = 18

	week8_meeting_panel.add_theme_stylebox_override(
		"panel", panel_style
	)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	week8_meeting_panel.add_child(content)

	# Story heading.
	var heading := Label.new()
	heading.text = "WEEK 8 | BROOKE"
	heading.add_theme_font_size_override("font_size", 21)
	heading.add_theme_color_override(
		"font_color", Color("#D9BD80")
	)
	content.add_child(heading)

	content.add_child(HSeparator.new())

	# Story dialogue.
	var story := Label.new()
	story.name = "Story"
	story.custom_minimum_size = Vector2(850, 0)
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.add_theme_font_size_override("font_size", 19)
	story.add_theme_color_override(
		"font_color", Color("#F1EEE8")
	)
	content.add_child(story)

	var options: Array[String] = []

	if (
		GameState.brooke_romance_closed
		or not GameState.brooke_date_planned
	):
		story.text = (
			"You reflect on your history with Brooke "
			+ "and what your earlier choices have meant."
		)

		options = [
			"Send a thoughtful message and give her space.",
			"Check in casually and focus on friendship.",
			"Accept the distance and work on your CS project."
		]

	else:
		story.text = (
			"Brooke: I can't believe graduation is getting so close. "
			+ "I've really enjoyed spending time with you.\n\n"
			+ "How do you want to spend your evening together?"
		)

		options = [
			"Plan a romantic evening  |  -$60, Brooke +15",
			"Keep it simple and meaningful  |  -$20, Brooke +8",
			"Cancel and focus on coding  |  Project +15%, Brooke -15"
		]

	# Individual decision buttons.
	for i in range(options.size()):
		var option := Button.new()
		option.text = "0" + str(i + 1) + "   " + options[i]
		option.custom_minimum_size = Vector2(0, 48)
		option.alignment = HORIZONTAL_ALIGNMENT_LEFT
		option.focus_mode = Control.FOCUS_NONE

		option.add_theme_font_size_override("font_size", 18)
		option.add_theme_color_override(
			"font_color", Color("#F1EEE8")
		)

		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("#292E38")
		normal.border_color = Color("#55515A")
		normal.set_border_width_all(1)
		normal.set_corner_radius_all(7)
		normal.content_margin_left = 16
		normal.content_margin_right = 16
		normal.content_margin_top = 10
		normal.content_margin_bottom = 10

		var hover := normal.duplicate() as StyleBoxFlat
		hover.bg_color = Color("#39414D")
		hover.border_color = Color("#D9BD80")

		var pressed := normal.duplicate() as StyleBoxFlat
		pressed.bg_color = Color("#454D59")

		option.add_theme_stylebox_override("normal", normal)
		option.add_theme_stylebox_override("hover", hover)
		option.add_theme_stylebox_override("pressed", pressed)

		option.pressed.connect(
			_finish_week8_meeting.bind(i + 1)
		)

		content.add_child(option)

	content.add_child(HSeparator.new())

	# Keyboard instructions.
	var footer := Label.new()
	footer.text = "Press 1, 2, or 3 to choose your response"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	footer.add_theme_font_size_override("font_size", 14)
	footer.add_theme_color_override(
		"font_color", Color("#BCC2CC")
	)
	content.add_child(footer)

	# Automatically position the panel near the bottom.
	week8_meeting_panel.reset_size()

	var viewport_size := get_viewport_rect().size

	week8_meeting_panel.position = Vector2(
		(viewport_size.x - week8_meeting_panel.size.x) / 2.0,
		viewport_size.y - week8_meeting_panel.size.y - 25
	)


func _finish_week8_meeting(choice: int) -> void:
	if not week8_meeting_open:
		return

	# Check affordability before recording the activity.
	if (
		not GameState.brooke_romance_closed
		and GameState.brooke_date_planned
	):
		var date_cost: int = 0

		if choice == 1:
			date_cost = 60
		elif choice == 2:
			date_cost = 20

		if not GameState.can_afford(date_cost):
			_show_notice(
				"Not enough money for that date. "
				+ "Choose a cheaper option."
			)
			return

	if not GameState.complete_late_activity(
		"brooke_meeting"
	):
		return


	if not GameState.complete_late_event(choice):
		# Undo the meeting completion if the
		# final story decision was rejected.
		var activities: Array = (
			GameState.late_activity_progress.get(8, [])
		)

		activities.erase("brooke_meeting")

		_show_notice(
			"That decision could not be completed. "
			+ "Choose another option."
		)
		return


	week8_meeting_open = false

	if is_instance_valid(week8_meeting_panel):
		week8_meeting_panel.get_parent().queue_free()

	_show_notice(
		"Week 8 complete! Return to your "
		+ "dorm and sleep to begin Week 9."
	)

	print(
		"Week 8 Brooke event complete. Choice: ",
		choice
	)
