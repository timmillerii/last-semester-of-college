
extends Node2D

@onready var dialogue_ui = $DialogueUI
@onready var player = $Player

var event_active: bool = false
var waiting_for_choice: bool = false
var dialogue_step: int = 0
var lab_choice: int = 0

const ROOM_SIZE = Vector2(1152, 648)

const FLOOR_COLOR = Color("#B8AE9C")
const WALL_COLOR = Color("#E8E1D3")
const WOOD = Color("#A17B55")
const WOOD_DARK = Color("#654B38")
const WOOD_LIGHT = Color("#C49A65")
const GOLD = Color("#D9BD80")
const SCARLET = Color("#A32939")
const PAPER = Color("#F1E7CB")
const NIGHT = Color("#182940")


func _ready() -> void:
	dialogue_ui.choice_selected.connect(_on_choice_selected)

	$Background.hide()

	queue_redraw()

	if GameState.current_week == 4 and not GameState.week4_astronomy_completed:
		start_event()


# ==================================================
# CLASSROOM VISUALS
# ==================================================

func _draw() -> void:
	_draw_lab_floor()
	_draw_lab_walls()

	_draw_night_window(Vector2(95, 12))
	_draw_night_window(Vector2(890, 12))

	_draw_astronomy_board()
	_draw_professor_desk()

	_draw_equipment_cabinet(Vector2(55, 225))

	# Student workstations.
	for row_index in range(2):
		for col_index in range(3):
			var x = 170 + col_index * 315
			var y = 245 + row_index * 175

			_draw_lab_desk(Vector2(x, y))

	# Telescope stations.
	_draw_telescope(Vector2(1030, 270))
	_draw_telescope(Vector2(1030, 440))

	# Classroom decorations.
	_draw_banner(Vector2(300, 12))
	_draw_banner(Vector2(800, 12))

	_draw_planet_display(Vector2(85, 125))
	_draw_star_chart(Vector2(925, 120))

	# Additional students.
	_draw_student(
		Vector2(385, 220),
		Color("#C89570"),
		Color("#38291F"),
		Color("#53765C"),
		false
	)

	_draw_student(
		Vector2(740, 385),
		Color("#E2B58D"),
		Color("#A17A43"),
		Color("#536A91"),
		false
	)

	# Carl stands above the exit.
	_draw_student(
		Vector2(576, 555),
		Color("#E1B18A"),
		Color("#65442E"),
		SCARLET,
		true
	)


# ==================================================
# FLOOR
# ==================================================

func _draw_lab_floor() -> void:
	draw_rect(
		Rect2(Vector2.ZERO, ROOM_SIZE),
		FLOOR_COLOR
	)

	for row in range(10):
		for col in range(12):
			var x = col * 100
			var y = 100 + row * 60

			var tile_color := Color("#C5BAA8")

			if (row + col) % 3 == 0:
				tile_color = Color("#BEB3A1")

			draw_rect(
				Rect2(x, y, 100, 60),
				tile_color
			)

			draw_rect(
				Rect2(x, y, 100, 60),
				Color("#A49A89"),
				false,
				1
			)

			draw_line(
				Vector2(x + 3, y + 3),
				Vector2(x + 97, y + 3),
				Color("#D1C7B7"),
				1
			)


# ==================================================
# WALLS
# ==================================================

func _draw_lab_walls() -> void:
	draw_rect(
		Rect2(0, 0, 1152, 100),
		WALL_COLOR
	)

	draw_rect(
		Rect2(0, 0, 1152, 10),
		Color("#49382D")
	)

	draw_rect(
		Rect2(0, 88, 1152, 12),
		WOOD_DARK
	)

	draw_rect(
		Rect2(0, 100, 1152, 5),
		GOLD
	)

	draw_rect(
		Rect2(0, 0, 35, 648),
		Color("#49382D")
	)

	draw_rect(
		Rect2(1117, 0, 35, 648),
		Color("#49382D")
	)

	draw_rect(
		Rect2(35, 625, 465, 23),
		Color("#49382D")
	)

	draw_rect(
		Rect2(650, 625, 467, 23),
		Color("#49382D")
	)

	# Exit threshold.
	draw_rect(
		Rect2(500, 615, 150, 12),
		WOOD
	)


# ==================================================
# NIGHT SKY WINDOWS
# ==================================================

func _draw_night_window(pos: Vector2) -> void:
	draw_rect(
		Rect2(
			pos + Vector2(4, 5),
			Vector2(170, 74)
		),
		Color(0, 0, 0, 0.2)
	)

	draw_rect(
		Rect2(pos, Vector2(170, 74)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(
			pos + Vector2(6, 6),
			Vector2(158, 62)
		),
		NIGHT
	)

	# Distant stars.
	for i in range(15):
		var star_x = 12 + ((i * 37) % 145)
		var star_y = 10 + ((i * 23) % 48)

		draw_circle(
			pos + Vector2(star_x, star_y),
			1.3,
			Color("#F4E8BE")
		)

	# Crescent moon.
	draw_circle(
		pos + Vector2(130, 22),
		10,
		Color("#E9E0BD")
	)

	draw_circle(
		pos + Vector2(135, 18),
		9,
		NIGHT
	)

	# Window frame.
	draw_rect(
		Rect2(
			pos + Vector2(82, 6),
			Vector2(6, 62)
		),
		WOOD_DARK
	)

	draw_rect(
		Rect2(
			pos + Vector2(6, 35),
			Vector2(158, 5)
		),
		WOOD_DARK
	)

	draw_rect(
		Rect2(
			pos + Vector2(-4, 70),
			Vector2(178, 7)
		),
		WOOD
	)


# ==================================================
# ASTRONOMY BOARD
# ==================================================

func _draw_astronomy_board() -> void:
	draw_rect(
		Rect2(370, 18, 420, 72),
		Color(0, 0, 0, 0.2)
	)

	draw_rect(
		Rect2(365, 12, 420, 72),
		WOOD_DARK
	)

	draw_rect(
		Rect2(372, 19, 406, 58),
		Color("#263F38")
	)

	_write_lab(
		"ASTRONOMY LAB",
		Vector2(474, 48),
		19,
		Color("#F1EEE8")
	)

	# Planetary diagrams.
	draw_circle(
		Vector2(405, 51),
		12,
		GOLD
	)

	draw_circle(
		Vector2(439, 51),
		6,
		Color("#719DD5")
	)

	draw_circle(
		Vector2(458, 51),
		4,
		Color("#D76B6B")
	)

	# Saturn.
	draw_circle(
		Vector2(735, 49),
		10,
		GOLD
	)

	draw_line(
		Vector2(717, 55),
		Vector2(753, 43),
		Color("#E8D5A6"),
		3
	)

	# Chalk tray.
	draw_rect(
		Rect2(385, 78, 380, 5),
		WOOD
	)

	draw_rect(
		Rect2(690, 75, 18, 4),
		Color("#F1EEE8")
	)


# ==================================================
# PROFESSOR DESK
# ==================================================

func _draw_professor_desk() -> void:
	_draw_wood_table(
		Vector2(475, 120),
		Vector2(200, 58)
	)

	_draw_notebook(Vector2(492, 132))
	_draw_laptop(Vector2(555, 130))
	_draw_book_stack(Vector2(630, 139))


# ==================================================
# STUDENT LAB DESKS
# ==================================================

func _draw_lab_desk(pos: Vector2) -> void:
	_draw_wood_table(
		pos,
		Vector2(145, 60)
	)

	_draw_notebook(
		pos + Vector2(12, 12)
	)

	_draw_laptop(
		pos + Vector2(80, 10)
	)

	_draw_lab_chair(
		pos + Vector2(52, 70)
	)


func _draw_wood_table(
	pos: Vector2,
	size: Vector2
) -> void:
	# Shadow.
	draw_rect(
		Rect2(
			pos + Vector2(6, 7),
			size
		),
		Color(0, 0, 0, 0.22)
	)

	# Outer frame.
	draw_rect(
		Rect2(pos, size),
		WOOD_DARK
	)

	# Inner frame.
	draw_rect(
		Rect2(
			pos + Vector2(5, 5),
			size - Vector2(10, 12)
		),
		WOOD
	)

	# Desktop.
	draw_rect(
		Rect2(
			pos + Vector2(8, 8),
			size - Vector2(16, 18)
		),
		WOOD_LIGHT
	)

	# Wood grain.
	for i in range(3):
		draw_line(
			pos + Vector2(12, 12 + i * 10),
			pos + Vector2(
				size.x - 12,
				12 + i * 10
			),
			Color("#B58B60"),
			1
		)

	# Front edge.
	draw_rect(
		Rect2(
			pos + Vector2(0, size.y - 7),
			Vector2(size.x, 7)
		),
		Color("#765035")
	)


func _draw_lab_chair(pos: Vector2) -> void:
	draw_rect(
		Rect2(
			pos + Vector2(3, 4),
			Vector2(40, 32)
		),
		Color(0, 0, 0, 0.2)
	)

	draw_rect(
		Rect2(pos, Vector2(40, 32)),
		Color("#49382D")
	)

	draw_rect(
		Rect2(
			pos + Vector2(5, 5),
			Vector2(30, 22)
		),
		Color("#536477")
	)

	draw_rect(
		Rect2(
			pos + Vector2(8, 8),
			Vector2(24, 16)
		),
		Color("#718293")
	)

	draw_rect(
		Rect2(
			pos + Vector2(0, 28),
			Vector2(40, 5)
		),
		WOOD
	)


# ==================================================
# NOTEBOOKS
# ==================================================

func _draw_notebook(pos: Vector2) -> void:
	draw_rect(
		Rect2(pos, Vector2(42, 29)),
		Color("#765035")
	)

	draw_rect(
		Rect2(
			pos + Vector2(2, 2),
			Vector2(38, 25)
		),
		PAPER
	)

	draw_line(
		pos + Vector2(21, 2),
		pos + Vector2(21, 27),
		Color("#A99A7D"),
		1
	)

	for i in range(4):
		draw_line(
			pos + Vector2(5, 7 + i * 5),
			pos + Vector2(17, 7 + i * 5),
			Color("#A99A7D"),
			1
		)

		draw_line(
			pos + Vector2(25, 7 + i * 5),
			pos + Vector2(36, 7 + i * 5),
			Color("#A99A7D"),
			1
		)


# ==================================================
# LAPTOPS
# ==================================================

func _draw_laptop(pos: Vector2) -> void:
	draw_rect(
		Rect2(pos, Vector2(43, 25)),
		Color("#252D38")
	)

	draw_rect(
		Rect2(
			pos + Vector2(3, 3),
			Vector2(37, 19)
		),
		Color("#263E50")
	)

	for i in range(3):
		draw_line(
			pos + Vector2(7, 7 + i * 4),
			pos + Vector2(
				28 + i * 3,
				7 + i * 4
			),
			Color("#8BAEB4"),
			1
		)

	# Keyboard.
	draw_rect(
		Rect2(
			pos + Vector2(-2, 25),
			Vector2(47, 12)
		),
		Color("#929CA5")
	)

	for row in range(2):
		for col in range(8):
			draw_rect(
				Rect2(
					pos + Vector2(
						3 + col * 5,
						27 + row * 4
					),
					Vector2(3, 2)
				),
				Color("#3C4650")
			)


# ==================================================
# BOOK STACK
# ==================================================

func _draw_book_stack(pos: Vector2) -> void:
	var colors := [
		SCARLET,
		Color("#47785A"),
		Color("#536A91")
	]

	for i in range(3):
		var book_pos = pos + Vector2(
			i * 2,
			-i * 6
		)

		draw_rect(
			Rect2(
				book_pos,
				Vector2(27, 8)
			),
			colors[i]
		)

		draw_rect(
			Rect2(
				book_pos + Vector2(3, 2),
				Vector2(22, 4)
			),
			Color("#E8D5A6")
		)


# ==================================================
# TELESCOPE STATIONS
# ==================================================

func _draw_telescope(pos: Vector2) -> void:
	draw_set_transform(pos)

	# Ground shadow.
	draw_circle(
		Vector2(0, 65),
		30,
		Color(0, 0, 0, 0.09)
	)

	# Tripod legs.
	for endpoint in [
		Vector2(-30, 68),
		Vector2(30, 68),
		Vector2(0, 68)
	]:
		draw_line(
			Vector2.ZERO,
			endpoint,
			Color("#343C46"),
			7
		)

		draw_line(
			Vector2.ZERO,
			endpoint,
			Color("#77818A"),
			2
		)

	# Tripod mount.
	draw_circle(
		Vector2.ZERO,
		10,
		Color("#252D38")
	)

	draw_circle(
		Vector2.ZERO,
		5,
		Color("#A5ADB5")
	)

	# Telescope body.
	draw_line(
		Vector2(-38, -15),
		Vector2(38, -45),
		Color("#343C46"),
		22
	)

	draw_line(
		Vector2(-35, -15),
		Vector2(35, -43),
		Color("#D8DEE3"),
		17
	)

	draw_line(
		Vector2(-30, -20),
		Vector2(30, -44),
		Color("#F1F3F4"),
		4
	)

	# Front lens.
	draw_circle(
		Vector2(38, -45),
		12,
		Color("#252D38")
	)

	draw_circle(
		Vector2(38, -45),
		8,
		Color("#405E79")
	)

	draw_circle(
		Vector2(40, -48),
		3,
		Color("#719DD5")
	)

	# Eyepiece.
	draw_line(
		Vector2(-38, -15),
		Vector2(-49, -10),
		Color("#252D38"),
		10
	)

	draw_set_transform(Vector2.ZERO)


# ==================================================
# SCIENTIFIC EQUIPMENT CABINET
# ==================================================

func _draw_equipment_cabinet(pos: Vector2) -> void:
	draw_rect(
		Rect2(
			pos + Vector2(5, 6),
			Vector2(70, 130)
		),
		Color(0, 0, 0, 0.2)
	)

	draw_rect(
		Rect2(pos, Vector2(70, 130)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(
			pos + Vector2(5, 5),
			Vector2(60, 120)
		),
		Color("#8494A6")
	)

	for i in range(3):
		var y = 10 + i * 39

		draw_rect(
			Rect2(
				pos + Vector2(9, y),
				Vector2(52, 34)
			),
			Color("#596575")
		)

		draw_rect(
			Rect2(
				pos + Vector2(13, y + 4),
				Vector2(44, 26)
			),
			Color("#A3AFB9")
		)

		draw_rect(
			Rect2(
				pos + Vector2(27, y + 14),
				Vector2(16, 4)
			),
			Color("#343C46")
		)


# ==================================================
# WABASH BANNERS
# ==================================================

func _draw_banner(pos: Vector2) -> void:
	draw_line(
		pos + Vector2(-4, 0),
		pos + Vector2(46, 0),
		GOLD,
		4
	)

	draw_colored_polygon(
		PackedVector2Array([
			pos,
			pos + Vector2(42, 0),
			pos + Vector2(42, 45),
			pos + Vector2(21, 58),
			pos + Vector2(0, 45)
		]),
		SCARLET
	)

	_write_lab(
		"W",
		pos + Vector2(9, 32),
		27,
		Color("#F1EEE8")
	)


# ==================================================
# PLANET DISPLAY
# ==================================================

func _draw_planet_display(pos: Vector2) -> void:
	draw_rect(
		Rect2(pos, Vector2(140, 78)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(
			pos + Vector2(5, 5),
			Vector2(130, 68)
		),
		NIGHT
	)

	# Sun.
	draw_circle(
		pos + Vector2(20, 39),
		12,
		GOLD
	)

	# Planets.
	draw_circle(
		pos + Vector2(45, 39),
		4,
		Color("#A49A89")
	)

	draw_circle(
		pos + Vector2(63, 39),
		6,
		Color("#719DD5")
	)

	draw_circle(
		pos + Vector2(82, 39),
		5,
		Color("#D76B6B")
	)

	draw_circle(
		pos + Vector2(110, 39),
		10,
		WOOD_LIGHT
	)

	draw_line(
		pos + Vector2(96, 45),
		pos + Vector2(124, 33),
		Color("#E8D5A6"),
		2
	)


# ==================================================
# STAR CHART
# ==================================================

func _draw_star_chart(pos: Vector2) -> void:
	draw_rect(
		Rect2(pos, Vector2(130, 78)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(
			pos + Vector2(5, 5),
			Vector2(120, 68)
		),
		NIGHT
	)

	var stars := [
		Vector2(15, 22),
		Vector2(38, 15),
		Vector2(52, 38),
		Vector2(76, 29),
		Vector2(101, 50),
		Vector2(110, 20)
	]

	for i in range(stars.size() - 1):
		draw_line(
			pos + stars[i],
			pos + stars[i + 1],
			Color("#719DD5"),
			1
		)

	for star in stars:
		draw_circle(
			pos + star,
			2.5,
			Color("#F1EEE8")
		)


# ==================================================
# STUDENT CHARACTERS
# ==================================================

func _draw_student(
	pos: Vector2,
	skin: Color,
	hair: Color,
	shirt: Color,
	is_carl: bool
) -> void:
	draw_set_transform(
		pos,
		0.0,
		Vector2(0.9, 0.9)
	)

	# Ground shadow.
	draw_rect(
		Rect2(-17, 28, 34, 6),
		Color(0, 0, 0, 0.18)
	)

	# Pants.
	draw_rect(
		Rect2(-12, 8, 24, 21),
		Color("#252D38")
	)

	draw_rect(
		Rect2(-10, 10, 8, 18),
		Color("#414854")
	)

	draw_rect(
		Rect2(2, 10, 8, 18),
		Color("#414854")
	)

	# Shoes.
	draw_rect(
		Rect2(-13, 26, 12, 6),
		Color("#1D2026")
	)

	draw_rect(
		Rect2(1, 26, 12, 6),
		Color("#1D2026")
	)

	draw_rect(
		Rect2(-12, 30, 10, 2),
		Color("#B9B8B3")
	)

	draw_rect(
		Rect2(2, 30, 10, 2),
		Color("#B9B8B3")
	)

	# Shirt.
	draw_rect(
		Rect2(-14, -15, 28, 25),
		shirt.darkened(0.35)
	)

	draw_rect(
		Rect2(-11, -13, 22, 21),
		shirt
	)

	draw_rect(
		Rect2(-9, -11, 3, 16),
		shirt.lightened(0.15)
	)

	# Arms.
	draw_rect(
		Rect2(-19, -12, 6, 13),
		shirt.darkened(0.15)
	)

	draw_rect(
		Rect2(13, -12, 6, 13),
		shirt.darkened(0.15)
	)

	draw_rect(
		Rect2(-18, 1, 5, 9),
		skin
	)

	draw_rect(
		Rect2(13, 1, 5, 9),
		skin
	)

	# Neck.
	draw_rect(
		Rect2(-5, -19, 10, 7),
		skin.darkened(0.15)
	)

	# Head.
	draw_rect(
		Rect2(-12, -41, 24, 24),
		skin.darkened(0.25)
	)

	draw_rect(
		Rect2(-10, -39, 20, 20),
		skin
	)

	# Hair.
	draw_rect(
		Rect2(-13, -43, 26, 9),
		hair
	)

	draw_rect(
		Rect2(-10, -46, 20, 6),
		hair
	)

	draw_rect(
		Rect2(-12, -37, 4, 8),
		hair
	)

	draw_rect(
		Rect2(8, -37, 4, 5),
		hair
	)

	draw_rect(
		Rect2(-8, -44, 13, 3),
		hair.lightened(0.15)
	)

	# Eyes.
	draw_rect(
		Rect2(-7, -31, 3, 4),
		Color("#252D38")
	)

	draw_rect(
		Rect2(4, -31, 3, 4),
		Color("#252D38")
	)

	# Nose.
	draw_rect(
		Rect2(-1, -27, 3, 3),
		skin.darkened(0.12)
	)

	# Mouth.
	draw_rect(
		Rect2(-4, -22, 8, 2),
		skin.darkened(0.3)
	)

	# Carl's Wabash shirt.
	if is_carl:
		_write_lab(
			"W",
			Vector2(-8, 3),
			17,
			Color.WHITE
		)

	draw_set_transform(Vector2.ZERO)


# ==================================================
# TEXT HELPER
# ==================================================

func _write_lab(
	message: String,
	pos: Vector2,
	font_size: int,
	color: Color
) -> void:
	draw_string(
		ThemeDB.fallback_font,
		pos,
		message,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)


# ==================================================
# WEEK 4 ASTRONOMY EVENT
# ==================================================

func start_event() -> void:
	event_active = true
	waiting_for_choice = false
	dialogue_step = 0
	lab_choice = 0

	player.set_physics_process(false)
	player.velocity = Vector2.ZERO

	show_dialogue()


func show_dialogue() -> void:
	if not event_active or waiting_for_choice:
		return

	match dialogue_step:
		0:
			dialogue_ui.show_dialogue(
				"Professor: Welcome to tonight's Astronomy lab at Hays Hall. You'll observe the night sky and record the positions of several celestial objects."
			)

		1:
			dialogue_ui.show_dialogue(
				"Professor: Your observations are due tomorrow. Accuracy matters, but how you manage your time is up to you."
			)

		2:
			dialogue_ui.show_dialogue(
				"Carl walks over while everyone prepares their equipment."
			)

		3:
			dialogue_ui.show_dialogue(
				"Carl: You got a plan? We could work together and knock this out."
			)

		4:
			waiting_for_choice = true

			dialogue_ui.show_choices(
				"How will you approach the Astronomy lab?",
				"Complete the observations carefully.",
				"Rush through the assignment.",
				"Work with Carl."
			)

		_:
			show_choice_dialogue()


# ==================================================
# CHOICE PATHS
# ==================================================

func show_choice_dialogue() -> void:
	match lab_choice:
		1:
			show_careful_path()

		2:
			show_rushed_path()

		3:
			show_carl_path()

		_:
			finish_event()


func show_careful_path() -> void:
	match dialogue_step:
		5:
			dialogue_ui.show_dialogue(
				"You decide to take your time and focus on getting accurate observations."
			)

		6:
			dialogue_ui.show_dialogue(
				"You double-check your measurements and complete a detailed report."
			)

		7:
			dialogue_ui.show_dialogue(
				"You finish late, but you're confident in your work."
			)

		8:
			dialogue_ui.show_dialogue(
				"Graduation +3%. Stress -3."
			)

		_:
			finish_event()


func show_rushed_path() -> void:
	match dialogue_step:
		5:
			dialogue_ui.show_dialogue(
				"You decide to finish the lab as quickly as possible."
			)

		6:
			dialogue_ui.show_dialogue(
				"You record the minimum observations and skip double-checking your measurements."
			)

		7:
			dialogue_ui.show_dialogue(
				"You leave early, but your results may be inaccurate."
			)

		8:
			dialogue_ui.show_dialogue(
				"Graduation -3%. Stress -5."
			)

		_:
			finish_event()


func show_carl_path() -> void:
	match dialogue_step:
		5:
			dialogue_ui.show_dialogue(
				"You: Sure, let's work together."
			)

		6:
			dialogue_ui.show_dialogue(
				"Carl: Perfect. Let's get this telescope set up."
			)

		7:
			dialogue_ui.show_dialogue(
				"You and Carl compare observations, help each other, and finish the assignment."
			)

		8:
			dialogue_ui.show_dialogue(
				"Carl: That actually wasn't too bad. We should do this again."
			)

		9:
			dialogue_ui.show_dialogue(
				"Graduation +1%. Carl relationship +5. Stress -2."
			)

		_:
			finish_event()


# ==================================================
# PLAYER CHOICE HANDLING
# ==================================================

func _on_choice_selected(choice: int) -> void:
	if not event_active or not waiting_for_choice:
		return

	if choice < 1 or choice > 3:
		return

	waiting_for_choice = false
	lab_choice = choice
	dialogue_step = 5

	show_dialogue()


# ==================================================
# DIALOGUE INPUT
# ==================================================

func _unhandled_key_input(event: InputEvent) -> void:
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


# ==================================================
# COMPLETE ASTRONOMY LAB
# ==================================================

func finish_event() -> void:
	if not event_active:
		return

	event_active = false
	waiting_for_choice = false

	dialogue_ui.hide_dialogue()

	GameState.week4_astronomy_completed = true
	GameState.week4_worked_with_brooke = false

	match lab_choice:
		1:
			GameState.graduation_chance = clampi(
				GameState.graduation_chance + 3,
				0,
				100
			)

			GameState.stress = clampi(
				GameState.stress - 3,
				0,
				100
			)

		2:
			GameState.graduation_chance = clampi(
				GameState.graduation_chance - 3,
				0,
				100
			)

			GameState.stress = clampi(
				GameState.stress - 5,
				0,
				100
			)

		3:
			GameState.graduation_chance = clampi(
				GameState.graduation_chance + 1,
				0,
				100
			)

			GameState.change_carl_relationship(5)

			GameState.stress = clampi(
				GameState.stress - 2,
				0,
				100
			)

	player.velocity = Vector2.ZERO
	player.set_physics_process(true)

	print("Week 4 Astronomy lab completed.")
	print("Lab choice: ", lab_choice)
	print("Graduation: ", GameState.graduation_chance)
	print("Stress: ", GameState.stress)
	print("Carl relationship: ", GameState.carl_relationship)
