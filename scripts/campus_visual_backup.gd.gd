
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
	if Input.is_key_pressed(KEY_M) and not map_open:
		map_open = true
		guide.visible = true
	elif not Input.is_key_pressed(KEY_M) and map_open:
		map_open = false
		guide.visible = false

	if notice_time > 0:
		notice_time -= delta
		if notice_time <= 0:
			notice.hide()

	var phone_key_down := Input.is_key_pressed(KEY_P)

	if phone_key_down and not phone_key_was_down:
		if not dinner_menu_open:
			_toggle_phone()

	phone_key_was_down = phone_key_down

	# Week 2 is the only week with
	# interactive phone text choices.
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
	phone_canvas.layer = 35
	add_child(phone_canvas)

	phone_panel = PanelContainer.new()
	phone_panel.position = Vector2(230, 95)
	phone_panel.custom_minimum_size = Vector2(680, 475)
	phone_canvas.add_child(phone_panel)

	phone_label = Label.new()
	phone_label.custom_minimum_size = Vector2(650, 450)
	phone_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	phone_label.add_theme_font_size_override("font_size", 20)
	phone_panel.add_child(phone_label)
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
	dinner_panel.position = Vector2(175, 185)
	dinner_panel.custom_minimum_size = Vector2(800, 280)
	dinner_canvas.add_child(dinner_panel)

	dinner_label = Label.new()
	dinner_label.custom_minimum_size = Vector2(770, 250)
	dinner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dinner_label.add_theme_font_size_override(
		"font_size", 21
	)
	dinner_panel.add_child(dinner_label)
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
		"OFF CAMPUS - DINNER WITH CARL\n\n"
		+ "You meet Carl at the south campus exit.\n\n"
		+ "Carl: Aight, where we eating?\n\n"
		+ "[1] McDonald's\n\n"
		+ "[2] Steak 'n Shake\n\n"
		+ "Both cost $25. Stress -5. Carl friendship +10.\n\n"
		+ "Press 1 or 2 to go, or ESC to stay on campus."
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
	guide.layer = 20
	add_child(guide)

	var panel := PanelContainer.new()
	panel.position = Vector2(160, 80)
	panel.custom_minimum_size = Vector2(830, 510)
	guide.add_child(panel)

	guide_label = Label.new()
	guide_label.add_theme_font_size_override("font_size", 18)
	guide_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	guide_label.text = (
		"WABASH CAMPUS GUIDE (hold M)\n\n"
		+ "SOUTH: Main entrance, Residence Hall, Dining\n"
		+ "CENTER: Goodrich Hall (Advisor + CS Classroom), Lilly Library\n"
		+ "NORTH: Pioneer Chapel, Center Hall, Baxter Hall, Trippet Hall\n"
		+ "WEST: Sigma Chi\n"
		+ "EAST: Hays Hall, Career Services\n"
		+ "SOUTHEAST: Allen Athletics Center (Week 3 gym)\n"
		+ "SOUTH EXIT: Off-campus events (press E)\n\n"
		+ "Walk onto each building's front doorstep to enter automatically.\n"
		+ "Inside Goodrich Hall, choose Academic Advising or CS Classroom.\n"
		+ "This map is adapted for gameplay, not geographically exact."
	)

	panel.add_child(guide_label)
	guide.visible = false

	var hud := CanvasLayer.new()
	hud.layer = 12
	add_child(hud)

	notice = Label.new()
	notice.position = Vector2(170, 570)
	notice.add_theme_font_size_override("font_size", 20)
	notice.add_theme_color_override(
		"font_color", Color.WHITE
	)
	notice.add_theme_color_override(
		"font_shadow_color", Color.BLACK
	)
	hud.add_child(notice)
	notice.hide()


func _show_notice(message: String) -> void:
	notice.text = message
	notice.show()
	notice_time = 3.0


# ==================================================
# CAMPUS DRAWING
# ==================================================

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), GRASS)

	draw_rect(Rect2(1500, 210, 160, 2340), PATH)

	for y in [620, 1170, 1830, 2250]:
		draw_rect(Rect2(250, y, 2790, 110), PATH)

	for x in [650, 1100, 2050, 2500]:
		draw_rect(Rect2(x - 40, 620, 80, 1230), PATH)

	for i in range(100):
		var x := float(105 + (i * 379) % 3070)
		var y := float(115 + (i * 227) % 2290)
		var near_building := false

		for b in BUILDINGS:
			if Vector2(x, y).distance_to(b["pos"]) < 230:
				near_building = true
				break

		if not near_building:
			draw_circle(
				Vector2(x, y),
				27,
				Color("#416B39")
			)
			draw_circle(
				Vector2(x - 6, y - 7),
				20,
				Color("#588446")
			)

	draw_rect(Rect2(1370, 2330, 430, 80), RED)

	_write(
		"WELCOME TO WABASH",
		Vector2(1400, 2380),
		26,
		Color.WHITE
	)

	draw_rect(
		Rect2(1400, 2445, 300, 70),
		Color("#263B50")
	)

	draw_rect(
		Rect2(1410, 2455, 280, 50),
		Color("#405F76")
	)

	_write(
		"OFF CAMPUS - EXIT",
		Vector2(1430, 2486),
		23,
		Color.WHITE
	)

	for b in BUILDINGS:
		_draw_building(b)


func _draw_building(b: Dictionary) -> void:
	var p: Vector2 = b["pos"]

	var r := Rect2(
		p - Vector2(145, 100),
		Vector2(290, 210)
	)

	draw_rect(
		Rect2(r.position + Vector2(8, 10), r.size),
		Color(0, 0, 0, 0.20)
	)

	draw_rect(
		r,
		BRICK if b["id"] != "chapel" else CREAM
	)

	draw_rect(
		Rect2(
			r.position - Vector2(10, 17),
			Vector2(310, 29)
		),
		ROOF
	)

	for j in range(4):
		draw_rect(
			Rect2(
				p.x - 110 + j * 65,
				p.y - 58,
				37,
				48
			),
			Color("#4B6574")
		)

		draw_line(
			Vector2(p.x - 91 + j * 65, p.y - 58),
			Vector2(p.x - 91 + j * 65, p.y - 10),
			CREAM,
			3
		)

	draw_rect(
		Rect2(p.x - 35, p.y + 42, 70, 70),
		ROOF
	)

	draw_rect(
		Rect2(p.x - 28, p.y + 49, 56, 62),
		Color("#987452")
	)

	draw_rect(
		Rect2(p.x - 55, p.y - 125, 110, 29),
		RED
	)

	_write(
		str(b["name"]),
		Vector2(p.x - 142, p.y - 142),
		21,
		Color.WHITE
	)

	if b["scene"] != "":
		draw_rect(
			Rect2(p.x - 52, p.y + 116, 104, 15),
			Color("#F5E3A6")
		)

		_write(
			"ENTER",
			Vector2(p.x - 36, p.y + 132),
			16,
			Color("#172A17")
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
			"Your Week 8 storyline is complete. "
			+ "Return to your dorm."
		)
		return

	if not GameState.late_activity_done(
		"brooke_message"
	):
		_show_notice(
			"Press P to check your phone first."
		)
		return

	if week8_meeting_open:
		return

	week8_meeting_open = true

	var canvas := CanvasLayer.new()
	canvas.layer = 90
	add_child(canvas)

	week8_meeting_panel = PanelContainer.new()
	week8_meeting_panel.position = Vector2(145, 175)
	week8_meeting_panel.custom_minimum_size = (
		Vector2(850, 410)
	)
	canvas.add_child(week8_meeting_panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override(
		"separation", 16
	)
	week8_meeting_panel.add_child(content)

	var heading := Label.new()
	heading.text = "WEEK 8 - BROOKE"
	heading.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)
	heading.add_theme_font_size_override(
		"font_size", 25
	)
	content.add_child(heading)

	var story := Label.new()
	story.name = "Story"
	story.custom_minimum_size = Vector2(810, 320)
	story.autowrap_mode = (
		TextServer.AUTOWRAP_WORD_SMART
	)
	story.add_theme_font_size_override(
		"font_size", 21
	)
	content.add_child(story)

	if (
		GameState.brooke_romance_closed
		or not GameState.brooke_date_planned
	):
		story.text = (
			"You reflect on your history "
			+ "with Brooke and what your "
			+ "earlier choices have meant.\n\n"
			+ "[1] Send a thoughtful message "
			+ "and give her space.\n\n"
			+ "[2] Check in casually and "
			+ "focus on friendship.\n\n"
			+ "[3] Accept the distance "
			+ "and work on your CS project.\n\n"
			+ "Press 1, 2, or 3."
		)
	else:
		story.text = (
			"Brooke: I can't believe "
			+ "graduation is getting so close. "
			+ "I've really enjoyed spending "
			+ "time with you.\n\n"
			+ "How do you want to spend "
			+ "your evening together?\n\n"
			+ "[1] Plan a romantic evening "
			+ "(-$60, Brooke +15).\n\n"
			+ "[2] Keep it simple and meaningful "
			+ "(-$20, Brooke +8).\n\n"
			+ "[3] Cancel and focus on coding "
			+ "(Project +15%, Brooke -15).\n\n"
			+ "Press 1, 2, or 3."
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
