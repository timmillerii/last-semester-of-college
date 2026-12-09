
extends Node2D

const FLOOR = Color("#B5AA98")
const FLOOR_LINE = Color("#9C9283")
const WALL = Color("#E8E1D3")
const WOOD = Color("#A17B55")
const WOOD_DARK = Color("#654B38")
const SCARLET = Color("#A32939")
const GOLD = Color("#D9BD80")
const MONITOR = Color("#252D38")
const SCREEN = Color("#263E50")
const CHAIR = Color("#414854")


func _draw() -> void:
	_draw_floor()
	_draw_walls()
	_draw_teaching_board()
	_draw_wall_decorations()
	_draw_professor_desk()

	for row in range(2):
		for col in range(4):
			var x := 110 + col * 245
			var y := 300 + row * 170

			draw_student_station(
				Vector2(x, y),
				row * 4 + col
			)

	_draw_entrance()


func _draw_floor() -> void:
	draw_rect(Rect2(0, 0, 1152, 648), FLOOR)

	for row in range(9):
		var y := 125 + row * 64

		for col in range(19):
			var x := col * 64

			var tile_color := Color("#BEB3A1")

			if (row + col) % 3 == 0:
				tile_color = Color("#B1A695")
			elif (row + col) % 3 == 1:
				tile_color = Color("#B8AD9B")

			draw_rect(
				Rect2(x, y, 63, 63),
				tile_color
			)

			draw_line(
				Vector2(x, y),
				Vector2(x + 64, y),
				FLOOR_LINE,
				1
			)

			draw_line(
				Vector2(x, y),
				Vector2(x, y + 64),
				FLOOR_LINE,
				1
			)

	# Side wall shadows.
	draw_rect(
		Rect2(0, 125, 15, 523),
		Color(0, 0, 0, 0.12)
	)

	draw_rect(
		Rect2(1137, 125, 15, 523),
		Color(0, 0, 0, 0.12)
	)


func _draw_walls() -> void:
	draw_rect(Rect2(0, 0, 1152, 125), WALL)

	draw_rect(
		Rect2(0, 0, 1152, 12),
		Color("#6E2632")
	)

	draw_rect(
		Rect2(0, 12, 1152, 6),
		SCARLET
	)

	draw_rect(
		Rect2(0, 110, 1152, 15),
		WOOD_DARK
	)

	draw_rect(
		Rect2(0, 110, 1152, 4),
		WOOD
	)

	draw_rect(
		Rect2(0, 125, 1152, 9),
		Color(0, 0, 0, 0.13)
	)

	_draw_window(Vector2(35, 29))
	_draw_window(Vector2(947, 29))


func _draw_window(p: Vector2) -> void:
	draw_rect(
		Rect2(p + Vector2(4, 5), Vector2(170, 75)),
		Color(0, 0, 0, 0.18)
	)

	draw_rect(
		Rect2(p, Vector2(170, 75)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(6, 6), Vector2(158, 63)),
		Color("#8EB8C8")
	)

	# Outdoor lawn.
	draw_rect(
		Rect2(p + Vector2(6, 46), Vector2(158, 23)),
		Color("#759653")
	)

	# Trees visible through glass.
	for i in range(3):
		var tree := p + Vector2(25 + i * 55, 42)

		draw_rect(
			Rect2(tree + Vector2(-3, 0), Vector2(6, 25)),
			Color("#765A3B")
		)

		draw_circle(tree, 15, Color("#527747"))
		draw_circle(
			tree + Vector2(-5, -5),
			10,
			Color("#719754")
		)

	# Window frame.
	draw_rect(
		Rect2(p + Vector2(81, 4), Vector2(8, 67)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(4, 34), Vector2(162, 6)),
		WOOD_DARK
	)

	draw_line(
		p + Vector2(12, 12),
		p + Vector2(42, 30),
		Color(1, 1, 1, 0.35),
		3
	)

	draw_rect(
		Rect2(p + Vector2(-5, 72), Vector2(180, 7)),
		WOOD
	)



func _draw_teaching_board() -> void:
	# Board shadow.
	draw_rect(
		Rect2(350, 27, 460, 86),
		Color(0, 0, 0, 0.2)
	)

	# Wooden frame.
	draw_rect(
		Rect2(345, 22, 460, 86),
		WOOD_DARK
	)

	# Clean whiteboard.
	draw_rect(
		Rect2(351, 28, 448, 74),
		Color("#F6F5ED")
	)

	# Marker tray.
	draw_rect(
		Rect2(365, 100, 420, 5),
		Color("#888B8D")
	)

	# Markers.
	draw_rect(Rect2(380, 96, 22, 4), SCARLET)
	draw_rect(Rect2(410, 96, 22, 4), MONITOR)
	draw_rect(Rect2(440, 96, 22, 4), Color("#356A93"))

	# Eraser.
	draw_rect(
		Rect2(755, 93, 26, 7),
		Color("#555B63")
	)


func _draw_wall_decorations() -> void:
	# Wabash pennant.
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(225, 32),
			Vector2(330, 62),
			Vector2(225, 92)
		]),
		SCARLET
	)

	_write(
		"W",
		Vector2(236, 72),
		32,
		Color("#FFF1DC")
	)

	# Computer science poster.
	draw_rect(
		Rect2(833, 28, 88, 77),
		WOOD_DARK
	)

	draw_rect(
		Rect2(838, 33, 78, 67),
		Color("#F4EBDD")
	)

	_write("THINK", Vector2(850, 52), 12, SCARLET)
	_write("CODE", Vector2(852, 70), 12, MONITOR)
	_write("CREATE", Vector2(844, 88), 12, MONITOR)


func _draw_professor_desk() -> void:
	var p := Vector2(450, 155)

	# Chair behind desk.
	_draw_chair(Vector2(540, 125))

	# Desk shadow.
	draw_rect(
		Rect2(p + Vector2(7, 9), Vector2(255, 70)),
		Color(0, 0, 0, 0.2)
	)

	# Desk front.
	draw_rect(Rect2(p, Vector2(255, 70)), WOOD_DARK)

	draw_rect(
		Rect2(p + Vector2(5, 4), Vector2(245, 53)),
		WOOD
	)

	draw_rect(
		Rect2(p + Vector2(5, 4), Vector2(245, 4)),
		Color("#C19A71")
	)

	_draw_wood_grain(p + Vector2(8, 10), 239, 43)

	# Laptop.
	draw_rect(
		Rect2(540, 162, 74, 35),
		MONITOR
	)

	draw_rect(
		Rect2(545, 167, 64, 25),
		SCREEN
	)

	for i in range(3):
		draw_rect(
			Rect2(551, 172 + i * 6, 28 + i * 7, 2),
			Color("#8DCBB1")
		)

	draw_rect(
		Rect2(537, 197, 80, 13),
		Color("#8C949C")
	)

	draw_rect(
		Rect2(544, 199, 66, 5),
		Color("#343C46")
	)

	# Notebook and papers.
	draw_rect(
		Rect2(470, 167, 43, 34),
		Color("#F3EEE2")
	)

	for i in range(5):
		draw_line(
			Vector2(476, 173 + i * 5),
			Vector2(506, 173 + i * 5),
			Color("#B3B6B5"),
			1
		)

	draw_line(
		Vector2(512, 169),
		Vector2(518, 196),
		SCARLET,
		3
	)

	# Coffee mug.
	draw_circle(Vector2(670, 180), 11, Color("#E5DFD2"))
	draw_circle(Vector2(670, 180), 7, Color("#65442E"))
	draw_arc(
		Vector2(681, 180),
		6,
		-1.5,
		1.5,
		12,
		Color("#E5DFD2"),
		3
	)

	# Professor nameplate.
	draw_rect(
		Rect2(630, 205, 62, 13),
		Color("#2C3038")
	)

	_write(
		"PROFESSOR",
		Vector2(633, 215),
		9,
		GOLD
	)


func draw_student_station(
	pos: Vector2,
	station_number: int
) -> void:
	var x := pos.x
	var y := pos.y

	# Chair stays in its original position.
	_draw_chair(pos + Vector2(65, 70))

	# Desk shadow.
	draw_rect(
		Rect2(x + 6, y + 8, 195, 58),
		Color(0, 0, 0, 0.18)
	)

	# Desk base and surface.
	draw_rect(Rect2(x, y, 195, 58), WOOD_DARK)

	draw_rect(
		Rect2(x + 5, y + 4, 185, 45),
		WOOD
	)

	draw_rect(
		Rect2(x + 5, y + 4, 185, 3),
		Color("#C29C72")
	)

	_draw_wood_grain(pos + Vector2(7, 9), 180, 36)

	# Monitor shadow.
	draw_rect(
		Rect2(x + 65, y + 11, 76, 36),
		Color(0, 0, 0, 0.2)
	)

	# Monitor frame.
	draw_rect(
		Rect2(x + 59, y + 5, 76, 38),
		MONITOR
	)

	draw_rect(
		Rect2(x + 64, y + 9, 66, 28),
		SCREEN
	)

	# Code editor sidebar.
	draw_rect(
		Rect2(x + 64, y + 9, 9, 28),
		Color("#35495C")
	)

	# Syntax highlighted code.
	var colors := [
		Color("#A6D7A8"),
		Color("#E2C28D"),
		Color("#B9A7DF"),
		Color("#8CC6E3")
	]

	for i in range(5):
		var line_width := 18 + ((station_number + i * 7) % 29)

		draw_rect(
			Rect2(
				x + 77 + (i % 2) * 4,
				y + 12 + i * 4,
				line_width,
				2
			),
			colors[(station_number + i) % 4]
		)

	# Monitor power indicator.
	draw_circle(
		Vector2(x + 128, y + 40),
		1.5,
		Color("#79D69B")
	)

	# Monitor stand.
	draw_rect(
		Rect2(x + 93, y + 43, 9, 6),
		MONITOR
	)

	draw_rect(
		Rect2(x + 83, y + 47, 29, 4),
		MONITOR
	)

	# Keyboard.
	draw_rect(
		Rect2(x + 67, y + 50, 60, 8),
		Color("#303741")
	)

	for row in range(2):
		for col in range(12):
			draw_rect(
				Rect2(
					x + 70 + col * 4.5,
					y + 51 + row * 3,
					3,
					2
				),
				Color("#818A96")
			)

	# Mouse.
	draw_rect(
		Rect2(x + 140, y + 43, 19, 14),
		Color("#555D68")
	)

	draw_circle(
		Vector2(x + 149, y + 48),
		6,
		Color("#252D38")
	)

	draw_line(
		Vector2(x + 149, y + 43),
		Vector2(x + 149, y + 48),
		Color("#89919B"),
		1
	)

	# Notebook.
	draw_rect(
		Rect2(x + 12, y + 12, 29, 34),
		Color("#E5DCCA")
	)

	draw_rect(
		Rect2(x + 12, y + 12, 4, 34),
		SCARLET
	)

	for i in range(5):
		draw_line(
			Vector2(x + 19, y + 17 + i * 5),
			Vector2(x + 36, y + 17 + i * 5),
			Color("#B5AD9E"),
			1
		)

	# Computer tower.
	draw_rect(
		Rect2(x + 169, y + 8, 17, 35),
		MONITOR
	)

	draw_rect(
		Rect2(x + 173, y + 12, 9, 5),
		Color("#535D69")
	)

	draw_circle(
		Vector2(x + 177, y + 35),
		2,
		Color("#78CE99")
	)


func _draw_chair(p: Vector2) -> void:
	# Chair shadow.
	draw_rect(
		Rect2(p + Vector2(5, 6), Vector2(65, 40)),
		Color(0, 0, 0, 0.18)
	)

	# Chair frame.
	draw_rect(
		Rect2(p, Vector2(65, 40)),
		Color("#30343D")
	)

	# Upholstery.
	draw_rect(
		Rect2(p + Vector2(5, 4), Vector2(55, 30)),
		CHAIR
	)

	draw_rect(
		Rect2(p + Vector2(8, 6), Vector2(49, 4)),
		Color("#626C7A")
	)

	# Backrest.
	draw_rect(
		Rect2(p + Vector2(3, 31), Vector2(59, 10)),
		Color("#303741")
	)

	draw_rect(
		Rect2(p + Vector2(8, 33), Vector2(49, 4)),
		Color("#535D6B")
	)

	# Armrests.
	draw_rect(
		Rect2(p + Vector2(-3, 8), Vector2(7, 20)),
		MONITOR
	)

	draw_rect(
		Rect2(p + Vector2(61, 8), Vector2(7, 20)),
		MONITOR
	)


func _draw_wood_grain(
	p: Vector2,
	width: int,
	height: int
) -> void:
	for i in range(5):
		var yy := p.y + 4 + i * height / 5.0

		draw_line(
			Vector2(p.x, yy),
			Vector2(p.x + width, yy),
			Color("#906B49"),
			1
		)


func _draw_entrance() -> void:
	draw_rect(
		Rect2(486, 601, 183, 47),
		Color("#5B2630")
	)

	draw_rect(
		Rect2(492, 607, 171, 35),
		SCARLET
	)

	draw_rect(
		Rect2(497, 612, 161, 25),
		GOLD,
		false,
		1
	)

	_write(
		"WABASH COLLEGE",
		Vector2(512, 629),
		13,
		Color("#FFF0D5")
	)


func _write(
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
