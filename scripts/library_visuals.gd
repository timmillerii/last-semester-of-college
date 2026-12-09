
extends Node2D

# LILLY LIBRARY - ENHANCED INTERIOR
# Visuals only. No gameplay changes.

const ROOM_W := 1150.0
const ROOM_H := 650.0

const WALL := Color("#E4D9C5")
const WOOD := Color("#795238")
const WOOD_DARK := Color("#422C22")
const WOOD_LIGHT := Color("#B88B5D")
const GOLD := Color("#D9BD80")
const SCARLET := Color("#8C303D")
const PAPER := Color("#F0E4C8")
const GREEN := Color("#47785A")
const SHADOW := Color(0, 0, 0, 0.20)

const BOOK_COLORS := [
	Color("#A54C45"),
	Color("#426B60"),
	Color("#C3A15E"),
	Color("#506B91"),
	Color("#85627F"),
	Color("#8B573D"),
	Color("#344B62"),
	Color("#B3A48B")
]


func _ready() -> void:
	z_index = -1
	queue_redraw()


func _draw() -> void:
	draw_floor()
	draw_walls()
	draw_windows()
	draw_rugs()
	draw_bookshelves()
	draw_study_area()
	draw_reading_tables()
	draw_reception()
	draw_decorations()
	draw_exit()


# ==================================================
# FLOOR
# ==================================================

func draw_floor() -> void:
	draw_rect(
		Rect2(0, 0, ROOM_W, ROOM_H),
		Color("#B08B64")
	)

	var floor_colors := [
		Color("#B38D65"),
		Color("#BD976D"),
		Color("#AA825C"),
		Color("#B89269"),
		Color("#C19A72")
	]

	for row in range(22):
		var y := float(row * 30)
		var offset := float((row % 3) * 55)

		for col in range(-1, 9):
			var x := float(col * 165) + offset
			var plank := Rect2(x, y, 164, 29)

			draw_rect(
				plank,
				floor_colors[
					abs(row * 7 + col * 3)
					% floor_colors.size()
				]
			)

			draw_line(
				Vector2(x, y + 29),
				Vector2(x + 164, y + 29),
				Color("#92704F"),
				1
			)

			for grain in range(3):
				var gy := y + 6 + grain * 7
				var gx := x + 12 + grain * 18

				draw_line(
					Vector2(gx, gy),
					Vector2(gx + 70, gy),
					Color(0.32, 0.20, 0.12, 0.13),
					1
				)


# ==================================================
# WALLS
# ==================================================

func draw_walls() -> void:
	draw_rect(
		Rect2(0, 0, ROOM_W, 80),
		WALL
	)

	draw_rect(
		Rect2(0, 0, ROOM_W, 9),
		WOOD_DARK
	)

	draw_rect(
		Rect2(0, 62, ROOM_W, 18),
		WOOD
	)

	draw_rect(
		Rect2(0, 78, ROOM_W, 6),
		GOLD
	)

	draw_rect(
		Rect2(0, 0, 25, ROOM_H),
		WOOD_DARK
	)

	draw_rect(
		Rect2(1125, 0, 25, ROOM_H),
		WOOD_DARK
	)

	draw_rect(
		Rect2(25, 84, 7, 541),
		WOOD_LIGHT
	)

	draw_rect(
		Rect2(1118, 84, 7, 541),
		WOOD_LIGHT
	)

	draw_rect(
		Rect2(0, 625, 500, 25),
		WOOD_DARK
	)

	draw_rect(
		Rect2(650, 625, 500, 25),
		WOOD_DARK
	)


# ==================================================
# WINDOWS
# ==================================================

func draw_windows() -> void:
	for x in [400, 540, 680]:
		draw_window(Vector2(x, 12))


func draw_window(pos: Vector2) -> void:
	draw_rect(
		Rect2(pos + Vector2(5, 5), Vector2(90, 90)),
		SHADOW
	)

	draw_rect(
		Rect2(pos, Vector2(90, 90)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(pos + Vector2(7, 7), Vector2(76, 76)),
		Color("#A8C9D3")
	)

	# Outdoor grass.
	draw_rect(
		Rect2(pos + Vector2(7, 57), Vector2(76, 26)),
		Color("#77965E")
	)

	# Outdoor trees.
	for tx in [22, 60]:
		draw_rect(
			Rect2(pos + Vector2(tx, 40), Vector2(5, 36)),
			WOOD
		)

		draw_circle(
			pos + Vector2(tx + 2, 36),
			17,
			Color("#557D52")
		)

		draw_circle(
			pos + Vector2(tx - 3, 29),
			12,
			Color("#759B60")
		)

	# Window frame.
	draw_rect(
		Rect2(pos + Vector2(42, 7), Vector2(6, 76)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(pos + Vector2(7, 42), Vector2(76, 6)),
		WOOD_DARK
	)

	draw_line(
		pos + Vector2(13, 14),
		pos + Vector2(28, 35),
		Color(1, 1, 1, 0.55),
		3
	)

	# Windowsill.
	draw_rect(
		Rect2(pos + Vector2(-5, 85), Vector2(100, 9)),
		WOOD_LIGHT
	)


# ==================================================
# RUGS
# ==================================================

func draw_rugs() -> void:
	draw_rug(
		Rect2(350, 150, 500, 320),
		Color("#71343F")
	)

	draw_rug(
		Rect2(55, 160, 240, 180),
		Color("#394D57")
	)


func draw_rug(rect: Rect2, color: Color) -> void:
	draw_rect(
		Rect2(rect.position + Vector2(4, 5), rect.size),
		SHADOW
	)

	draw_rect(rect, WOOD_DARK)

	draw_rect(rect.grow(-4), GOLD)
	draw_rect(rect.grow(-9), color)

	draw_rect(
		rect.grow(-15),
		Color("#B89A69"),
		false,
		2
	)

	draw_rect(
		rect.grow(-22),
		Color("#B89A69"),
		false,
		1
	)

	# Decorative corner patterns.
	for corner in [
		rect.position + Vector2(28, 28),
		rect.position + Vector2(rect.size.x - 28, 28),
		rect.position + Vector2(28, rect.size.y - 28),
		rect.end - Vector2(28, 28)
	]:
		draw_colored_polygon(
			PackedVector2Array([
				corner + Vector2(0, -10),
				corner + Vector2(10, 0),
				corner + Vector2(0, 10),
				corner + Vector2(-10, 0)
			]),
			GOLD
		)

	# Subtle carpet texture.
	for y in range(
		int(rect.position.y + 25),
		int(rect.end.y - 25),
		8
	):
		draw_line(
			Vector2(rect.position.x + 25, y),
			Vector2(rect.end.x - 25, y),
			Color(1, 1, 1, 0.025),
			1
		)


# ==================================================
# BOOKSHELVES
# ==================================================

func draw_bookshelves() -> void:
	draw_bookshelf(Vector2(45, 85), 240, 75)
	draw_bookshelf(Vector2(45, 365), 180, 75)
	draw_bookshelf(Vector2(880, 85), 220, 75)
	draw_bookshelf(Vector2(430, 190), 320, 75)
	draw_bookshelf(Vector2(925, 365), 160, 75)


func draw_bookshelf(
	pos: Vector2,
	width: float,
	height: float
) -> void:
	draw_rect(
		Rect2(
			pos + Vector2(6, 8),
			Vector2(width, height)
		),
		SHADOW
	)

	draw_rect(
		Rect2(pos, Vector2(width, height)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(
			pos + Vector2(6, 6),
			Vector2(width - 12, height - 12)
		),
		Color("#52382A")
	)

	# Two rows of books.
	for shelf in range(2):
		var book_x := pos.x + 12
		var index := shelf * 3
		var bottom := pos.y + 33 + shelf * 30

		while book_x < pos.x + width - 22:
			var bw := float(7 + index % 5)
			var bh := float(17 + (index * 3) % 9)

			var color: Color = BOOK_COLORS[
				index % BOOK_COLORS.size()
			]

			draw_rect(
				Rect2(book_x, bottom - bh, bw, bh),
				color
			)

			draw_rect(
				Rect2(book_x, bottom - bh, 2, bh),
				color.darkened(0.25)
			)

			# Gold spine details.
			draw_line(
				Vector2(book_x + 2, bottom - bh + 5),
				Vector2(book_x + bw - 2, bottom - bh + 5),
				GOLD,
				1
			)

			draw_line(
				Vector2(book_x + 2, bottom - 4),
				Vector2(book_x + bw - 2, bottom - 4),
				color.lightened(0.3),
				1
			)

			book_x += bw + 3
			index += 1

		draw_rect(
			Rect2(pos.x + 5, bottom, width - 10, 5),
			WOOD_LIGHT
		)

	# Cabinet frame.
	draw_rect(
		Rect2(pos.x, pos.y, width, 6),
		WOOD
	)

	draw_rect(
		Rect2(pos.x, pos.y + height - 6, width, 6),
		WOOD_DARK
	)

	draw_rect(
		Rect2(pos.x + 2, pos.y + 6, 4, height - 12),
		WOOD_LIGHT
	)


# ==================================================
# STUDY AREA
# ==================================================

func draw_study_area() -> void:
	# Keep the existing interactive desk location.
	draw_table(Vector2(110, 225), Vector2(140, 70))
	draw_chair(Vector2(160, 310))

	# Study station sign.
	draw_rect(
		Rect2(78, 181, 194, 30),
		WOOD_DARK
	)

	draw_rect(
		Rect2(81, 184, 188, 24),
		Color("#27383D")
	)

	write_text(
		"CS PROJECT STATION",
		Vector2(91, 201),
		14,
		GOLD
	)

	draw_laptop(Vector2(122, 235))
	draw_open_book(Vector2(179, 252))
	draw_lamp(Vector2(230, 243))

	# Pencil.
	draw_line(
		Vector2(185, 280),
		Vector2(208, 276),
		Color("#D8AD52"),
		3
	)


# ==================================================
# READING TABLES
# ==================================================

func draw_reading_tables() -> void:
	draw_table(Vector2(470, 325), Vector2(240, 85))

	draw_chair(Vector2(510, 425))
	draw_chair(Vector2(640, 425))

	draw_open_book(Vector2(490, 347))
	draw_laptop(Vector2(558, 340))
	draw_book_stack(Vector2(635, 352))
	draw_lamp(Vector2(690, 345))

	# Side reading desk.
	draw_table(Vector2(900, 240), Vector2(130, 70))
	draw_chair(Vector2(940, 325))

	draw_open_book(Vector2(915, 257))
	draw_lamp(Vector2(1007, 255))

	# Quiet reading corner.
	draw_armchair(Vector2(100, 465))
	draw_armchair(Vector2(210, 465))

	draw_table(Vector2(155, 480), Vector2(45, 45))
	draw_book_stack(Vector2(165, 490))


func draw_table(pos: Vector2, size: Vector2) -> void:
	draw_rect(
		Rect2(pos + Vector2(7, 9), size),
		SHADOW
	)

	draw_rect(Rect2(pos, size), WOOD_DARK)

	draw_rect(
		Rect2(pos + Vector2(5, 5), size - Vector2(10, 10)),
		WOOD
	)

	draw_rect(
		Rect2(pos + Vector2(9, 9), size - Vector2(18, 18)),
		WOOD_LIGHT
	)

	# Wood grain.
	for y in range(15, int(size.y - 8), 9):
		draw_line(
			pos + Vector2(12, y),
			pos + Vector2(size.x - 12, y),
			Color(0.35, 0.20, 0.10, 0.13),
			1
		)

	draw_line(
		pos + Vector2(10, 10),
		pos + Vector2(size.x - 10, 10),
		Color("#D6AF7B"),
		2
	)

	draw_rect(
		Rect2(
			pos + Vector2(0, size.y - 6),
			Vector2(size.x, 6)
		),
		WOOD_DARK
	)


func draw_chair(pos: Vector2) -> void:
	draw_rect(
		Rect2(pos + Vector2(4, 5), Vector2(35, 32)),
		SHADOW
	)

	draw_rect(
		Rect2(pos, Vector2(35, 32)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(pos + Vector2(5, 4), Vector2(25, 22)),
		Color("#59636A")
	)

	draw_rect(
		Rect2(pos + Vector2(8, 7), Vector2(19, 15)),
		Color("#747F85")
	)

	draw_rect(
		Rect2(pos + Vector2(0, 25), Vector2(35, 7)),
		WOOD
	)


func draw_armchair(pos: Vector2) -> void:
	draw_rect(
		Rect2(pos + Vector2(5, 6), Vector2(48, 55)),
		SHADOW
	)

	draw_rect(
		Rect2(pos, Vector2(48, 55)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(pos + Vector2(3, 3), Vector2(42, 49)),
		SCARLET
	)

	draw_rect(
		Rect2(pos + Vector2(10, 16), Vector2(28, 29)),
		Color("#AC5058")
	)

	draw_rect(
		Rect2(pos + Vector2(5, 7), Vector2(38, 10)),
		Color("#A0454D")
	)

	draw_rect(
		Rect2(pos + Vector2(3, 15), Vector2(8, 32)),
		Color("#79313C")
	)

	draw_rect(
		Rect2(pos + Vector2(37, 15), Vector2(8, 32)),
		Color("#79313C")
	)


# ==================================================
# DESK OBJECTS
# ==================================================

func draw_laptop(pos: Vector2) -> void:
	draw_rect(
		Rect2(pos + Vector2(2, 3), Vector2(42, 34)),
		SHADOW
	)

	draw_rect(
		Rect2(pos, Vector2(42, 25)),
		Color("#252C35")
	)

	draw_rect(
		Rect2(pos + Vector2(4, 3), Vector2(34, 19)),
		Color("#38596B")
	)

	# Code on the screen.
	for i in range(4):
		draw_line(
			pos + Vector2(8, 7 + i * 4),
			pos + Vector2(23 + (i % 2) * 7, 7 + i * 4),
			Color("#8CC8AC"),
			1
		)

	draw_rect(
		Rect2(pos + Vector2(-2, 25), Vector2(46, 13)),
		Color("#818990")
	)

	for row in range(2):
		for col in range(8):
			draw_rect(
				Rect2(
					pos + Vector2(3 + col * 5, 27 + row * 4),
					Vector2(3, 2)
				),
				Color("#343A42")
			)

	draw_rect(
		Rect2(pos + Vector2(16, 35), Vector2(12, 2)),
		Color("#B1B7BC")
	)


func draw_open_book(pos: Vector2) -> void:
	draw_rect(
		Rect2(pos + Vector2(2, 3), Vector2(36, 25)),
		SHADOW
	)

	draw_rect(
		Rect2(pos - Vector2(2, 2), Vector2(40, 29)),
		Color("#76503A")
	)

	draw_rect(
		Rect2(pos, Vector2(17, 25)),
		PAPER
	)

	draw_rect(
		Rect2(pos + Vector2(19, 0), Vector2(17, 25)),
		Color("#FFF0D1")
	)

	draw_line(
		pos + Vector2(18, 0),
		pos + Vector2(18, 25),
		Color("#A99779"),
		2
	)

	for y in range(5, 23, 4):
		draw_line(
			pos + Vector2(3, y),
			pos + Vector2(14, y),
			Color("#B2A38A"),
			1
		)

		draw_line(
			pos + Vector2(22, y),
			pos + Vector2(33, y),
			Color("#B2A38A"),
			1
		)


func draw_book_stack(pos: Vector2) -> void:
	for i in range(3):
		var p := pos + Vector2(i * 2, -i * 5)

		draw_rect(
			Rect2(p, Vector2(28, 16)),
			BOOK_COLORS[i]
		)

		draw_rect(
			Rect2(p + Vector2(3, 11), Vector2(23, 3)),
			PAPER
		)

		draw_line(
			p + Vector2(4, 3),
			p + Vector2(24, 3),
			GOLD,
			1
		)


func draw_lamp(pos: Vector2) -> void:
	# Warm light.
	draw_circle(
		pos + Vector2(0, 5),
		24,
		Color(1.0, 0.83, 0.43, 0.10)
	)

	draw_circle(
		pos + Vector2(0, 5),
		17,
		Color(1.0, 0.83, 0.43, 0.12)
	)

	# Base and stand.
	draw_circle(
		pos + Vector2(0, 13),
		7,
		WOOD_DARK
	)

	draw_line(
		pos + Vector2(0, 13),
		pos + Vector2(0, -7),
		GOLD,
		3
	)

	# Green library lamp shade.
	draw_rect(
		Rect2(pos + Vector2(-11, -12), Vector2(22, 11)),
		Color("#35644F")
	)

	draw_rect(
		Rect2(pos + Vector2(-8, -12), Vector2(16, 3)),
		Color("#64917A")
	)

	draw_rect(
		Rect2(pos + Vector2(-11, -2), Vector2(22, 3)),
		GOLD
	)


# ==================================================
# RECEPTION
# ==================================================

func draw_reception() -> void:
	draw_table(Vector2(870, 490), Vector2(200, 75))

	draw_open_book(Vector2(885, 507))
	draw_laptop(Vector2(990, 502))
	draw_book_stack(Vector2(1040, 510))

	draw_rect(
		Rect2(915, 535, 95, 20),
		WOOD_DARK
	)


	draw_chair(Vector2(950, 575))


# ==================================================
# DECORATIONS
# ==================================================

func draw_decorations() -> void:
	draw_clock(Vector2(830, 75))

	draw_plant(Vector2(70, 550))
	draw_plant(Vector2(1070, 195))
	draw_plant(Vector2(300, 115))
	draw_plant(Vector2(800, 540))

	draw_banner(Vector2(315, 15))
	draw_banner(Vector2(785, 15))

	# Quiet study sign.
	draw_rect(
		Rect2(875, 172, 170, 27),
		WOOD_DARK
	)

	draw_rect(
		Rect2(878, 175, 164, 21),
		PAPER
	)





func draw_banner(pos: Vector2) -> void:
	draw_line(
		pos + Vector2(-5, 0),
		pos + Vector2(50, 0),
		GOLD,
		4
	)

	draw_colored_polygon(
		PackedVector2Array([
			pos,
			pos + Vector2(45, 0),
			pos + Vector2(45, 43),
			pos + Vector2(22, 57),
			pos + Vector2(0, 43)
		]),
		SCARLET
	)

	write_text(
		"W",
		pos + Vector2(10, 33),
		30,
		PAPER
	)


func draw_clock(pos: Vector2) -> void:
	draw_circle(pos + Vector2(3, 4), 23, SHADOW)
	draw_circle(pos, 23, WOOD_DARK)
	draw_circle(pos, 19, GOLD)
	draw_circle(pos, 16, PAPER)

	for i in range(12):
		var angle := float(i) * TAU / 12.0
		var direction := Vector2(cos(angle), sin(angle))

		draw_line(
			pos + direction * 12,
			pos + direction * 15,
			WOOD_DARK,
			1
		)

	draw_line(pos, pos + Vector2(0, -10), WOOD_DARK, 2)
	draw_line(pos, pos + Vector2(9, 4), WOOD_DARK, 2)
	draw_circle(pos, 2, WOOD_DARK)


func draw_plant(pos: Vector2) -> void:
	draw_circle(
		pos + Vector2(3, 17),
		17,
		SHADOW
	)

	draw_rect(
		Rect2(pos + Vector2(-13, 0), Vector2(26, 23)),
		Color("#9C6245")
	)

	draw_rect(
		Rect2(pos + Vector2(-15, -2), Vector2(30, 6)),
		Color("#B47B59")
	)

	for i in range(7):
		var angle := -PI + float(i) * PI / 6.0
		var leaf := pos + Vector2(
			cos(angle) * 16,
			sin(angle) * 24 - 6
		)

		draw_line(
			pos,
			leaf,
			Color("#345B3E"),
			2
		)

		draw_circle(
			leaf,
			10,
			GREEN.lightened(float(i % 3) * 0.10)
		)


# ==================================================
# EXIT
# ==================================================

func draw_exit() -> void:
	draw_rect(
		Rect2(500, 615, 150, 35),
		WOOD_DARK
	)

	draw_rect(
		Rect2(515, 620, 120, 18),
		WOOD_LIGHT
	)

	draw_rect(
		Rect2(515, 560, 120, 55),
		Color("#343E40")
	)

	draw_rect(
		Rect2(520, 565, 110, 45),
		Color("#535E5D")
	)

	draw_rect(
		Rect2(525, 570, 100, 35),
		GOLD,
		false,
		1
	)

	write_text(
		"EXIT",
		Vector2(554, 593),
		18,
		PAPER
	)

	draw_rect(
		Rect2(495, 560, 12, 90),
		WOOD_DARK
	)

	draw_rect(
		Rect2(643, 560, 12, 90),
		WOOD_DARK
	)


# ==================================================
# TEXT HELPER
# ==================================================

func write_text(
	value: String,
	pos: Vector2,
	font_size: int,
	color: Color
) -> void:
	draw_string(
		ThemeDB.fallback_font,
		pos,
		value,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)
