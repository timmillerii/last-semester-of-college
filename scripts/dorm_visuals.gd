
extends Node2D

const ROOM_WIDTH: float = 1152.0
const ROOM_HEIGHT: float = 650.0

const WOOD_DARK = Color("#50382B")
const WOOD = Color("#936746")
const WOOD_LIGHT = Color("#BD9064")
const SHADOW = Color(0, 0, 0, 0.18)


func _draw() -> void:
	_draw_floor()
	_draw_wall()
	_draw_window()

	# Posters
	_draw_poster(Vector2(180, 20), Color("#A52A36"), "WABASH", "WALLIES")
	_draw_poster(Vector2(885, 20), Color("#354F64"), "CLASS OF", "2027")

	# Shared rug
	_draw_rug()

	# Desks
	_draw_desk(Vector2(45, 110), Color("#4386A5"))
	_draw_desk(Vector2(845, 110), Color("#547F70"))

	# Wardrobes
	_draw_wardrobe(Vector2(325, 110))
	_draw_wardrobe(Vector2(720, 110))

	# Player's bed
	_draw_bed(Vector2(65, 170), Color("#376D9C"))

	# Carl's bed
	_draw_bed(Vector2(865, 170), Color("#9D4545"))

	# Shared furniture
	_draw_coffee_table()
	_draw_plant()


func _draw_floor() -> void:
	draw_rect(
		Rect2(0, 0, ROOM_WIDTH, ROOM_HEIGHT),
		Color("#B58B64")
	)

	var rng := RandomNumberGenerator.new()
	rng.seed = 241

	# Staggered wooden floorboards
	for row in range(13):
		var y: float = 105.0 + row * 44.0
		var offset: float = 0.0 if row % 2 == 0 else 85.0

		for column in range(-1, 8):
			var x: float = column * 170.0 + offset
			var shade := Color("#B58B64").lightened(
				rng.randf_range(-0.07, 0.07)
			)

			var left: float = maxf(0.0, x)
			var right: float = minf(ROOM_WIDTH, x + 170.0)
			var bottom: float = minf(ROOM_HEIGHT, y + 44.0)

			if right <= left or bottom <= y:
				continue

			draw_rect(
				Rect2(left, y, right - left, bottom - y),
				shade
			)

			draw_line(
				Vector2(left, y),
				Vector2(right, y),
				Color("#96704F"),
				2
			)

			draw_line(
				Vector2(left, y),
				Vector2(left, bottom),
				Color("#96704F"),
				1
			)

			# Subtle wood grain
			for grain in range(3):
				var gx: float = left + rng.randf_range(5, 30)
				var gy: float = y + rng.randf_range(6, 35)
				var length: float = rng.randf_range(25, 95)

				if gy < bottom:
					draw_line(
						Vector2(gx, gy),
						Vector2(minf(gx + length, right), gy),
						Color(0.35, 0.22, 0.13, 0.10),
						1
					)

	# Subtle shadows around room edges
	draw_rect(Rect2(0, 105, 12, 545), Color(0, 0, 0, 0.08))
	draw_rect(Rect2(1140, 105, 12, 545), Color(0, 0, 0, 0.08))
	draw_rect(Rect2(0, 105, 1152, 12), Color(0, 0, 0, 0.10))


func _draw_wall() -> void:
	draw_rect(
		Rect2(0, 0, ROOM_WIDTH, 105),
		Color("#DDD0BB")
	)

	draw_rect(
		Rect2(0, 0, ROOM_WIDTH, 12),
		Color("#C8B9A2")
	)

	# Decorative wall trim
	draw_rect(Rect2(0, 91, ROOM_WIDTH, 7), Color("#B7A38B"))
	draw_rect(Rect2(0, 98, ROOM_WIDTH, 9), WOOD_DARK)
	draw_rect(Rect2(0, 98, ROOM_WIDTH, 3), WOOD_LIGHT)

	# Subtle vertical wall texture
	for x in range(0, 1152, 96):
		draw_line(
			Vector2(x, 12),
			Vector2(x, 91),
			Color(0.5, 0.4, 0.3, 0.04),
			1
		)


func _draw_window() -> void:
	# Window frame shadow
	draw_rect(Rect2(485, 20, 190, 75), SHADOW)

	# Wooden frame
	draw_rect(Rect2(480, 15, 190, 75), WOOD_DARK)
	draw_rect(Rect2(484, 19, 182, 67), WOOD_LIGHT)

	# Sky
	draw_rect(Rect2(490, 24, 170, 56), Color("#83BBDC"))
	draw_rect(Rect2(490, 24, 170, 20), Color("#A9D4E9"))

	# Distant trees outside
	draw_circle(Vector2(510, 70), 10, Color("#668A57"))
	draw_circle(Vector2(532, 69), 11, Color("#75965D"))
	draw_circle(Vector2(610, 70), 10, Color("#668A57"))
	draw_circle(Vector2(635, 69), 11, Color("#75965D"))

	# Window reflections
	draw_line(
		Vector2(500, 30),
		Vector2(540, 70),
		Color(1, 1, 1, 0.20),
		4
	)

	draw_line(
		Vector2(585, 30),
		Vector2(625, 70),
		Color(1, 1, 1, 0.20),
		4
	)

	# Window dividers
	draw_rect(Rect2(572, 22, 6, 60), Color("#F3E9D7"))
	draw_rect(Rect2(488, 49, 174, 6), Color("#F3E9D7"))

	# Windowsill
	draw_rect(Rect2(475, 84, 200, 8), WOOD_DARK)
	draw_rect(Rect2(475, 84, 200, 3), WOOD_LIGHT)


func _draw_bed(p: Vector2, blanket: Color) -> void:
	# Furniture shadow
	draw_rect(
		Rect2(p + Vector2(9, 9), Vector2(225, 300)),
		SHADOW
	)

	# Wooden bed frame
	draw_rect(Rect2(p, Vector2(225, 300)), WOOD_DARK)

	draw_rect(
		Rect2(p + Vector2(4, 4), Vector2(217, 292)),
		WOOD
	)

	# Mattress
	draw_rect(
		Rect2(p + Vector2(10, 10), Vector2(205, 280)),
		Color("#D6D0C5")
	)

	draw_rect(
		Rect2(p + Vector2(14, 14), Vector2(197, 270)),
		Color("#F0EDE5")
	)

	# Pillow shadow
	draw_rect(
		Rect2(p + Vector2(32, 24), Vector2(165, 65)),
		Color("#C9C4BB")
	)

	# Pillow
	draw_rect(
		Rect2(p + Vector2(30, 20), Vector2(165, 65)),
		Color("#F9F5EC")
	)

	draw_rect(
		Rect2(p + Vector2(37, 27), Vector2(151, 51)),
		Color("#F1EDE4")
	)

	# Pillow stitching
	draw_rect(
		Rect2(p + Vector2(37, 27), Vector2(151, 51)),
		Color("#DDD6CA"),
		false,
		2
	)

	# Blanket shadow
	draw_rect(
		Rect2(p + Vector2(23, 99), Vector2(185, 185)),
		blanket.darkened(0.4)
	)

	# Main blanket
	draw_rect(
		Rect2(p + Vector2(20, 95), Vector2(185, 185)),
		blanket
	)

	# Blanket side shading
	draw_rect(
		Rect2(p + Vector2(20, 95), Vector2(9, 185)),
		blanket.lightened(0.15)
	)

	draw_rect(
		Rect2(p + Vector2(192, 95), Vector2(13, 185)),
		blanket.darkened(0.22)
	)

	# Quilted stitching
	for x in range(40, 200, 32):
		draw_line(
			p + Vector2(x, 108),
			p + Vector2(x, 275),
			blanket.darkened(0.10),
			1
		)

	for y in range(120, 275, 32):
		draw_line(
			p + Vector2(25, y),
			p + Vector2(200, y),
			blanket.darkened(0.10),
			1
		)

	# Folded blanket top
	draw_rect(
		Rect2(p + Vector2(20, 95), Vector2(185, 20)),
		blanket.lightened(0.22)
	)

	draw_rect(
		Rect2(p + Vector2(20, 112), Vector2(185, 3)),
		blanket.darkened(0.18)
	)

	# Wooden footboard
	draw_rect(
		Rect2(p + Vector2(0, 285), Vector2(225, 20)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(4, 285), Vector2(217, 5)),
		WOOD_LIGHT
	)


func _draw_desk(p: Vector2, screen: Color) -> void:
	# Desk shadow
	draw_rect(
		Rect2(p + Vector2(6, 7), Vector2(265, 55)),
		SHADOW
	)

	# Desk legs
	draw_rect(
		Rect2(p + Vector2(15, 50), Vector2(18, 75)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(230, 50), Vector2(18, 75)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(17, 50), Vector2(5, 75)),
		WOOD
	)

	draw_rect(
		Rect2(p + Vector2(232, 50), Vector2(5, 75)),
		WOOD
	)

	# Desktop
	draw_rect(Rect2(p, Vector2(265, 55)), WOOD_DARK)

	draw_rect(
		Rect2(p + Vector2(3, 3), Vector2(259, 46)),
		WOOD
	)

	draw_rect(
		Rect2(p + Vector2(3, 3), Vector2(259, 3)),
		WOOD_LIGHT
	)

	# Wood grain
	for y in range(12, 45, 10):
		draw_line(
			p + Vector2(7, y),
			p + Vector2(258, y),
			WOOD.darkened(0.1),
			1
		)

	# Computer monitor
	draw_rect(
		Rect2(p + Vector2(75, 4), Vector2(100, 35)),
		Color("#222631")
	)

	draw_rect(
		Rect2(p + Vector2(80, 8), Vector2(90, 25)),
		screen.darkened(0.3)
	)

	# Computer display details
	draw_rect(
		Rect2(p + Vector2(84, 11), Vector2(82, 4)),
		screen.lightened(0.3)
	)

	for y in range(18, 30, 4):
		draw_rect(
			Rect2(p + Vector2(86, y), Vector2(48, 2)),
			Color("#B7D6D4")
		)

	# Monitor stand
	draw_rect(
		Rect2(p + Vector2(120, 37), Vector2(12, 7)),
		Color("#30343D")
	)

	draw_rect(
		Rect2(p + Vector2(110, 43), Vector2(32, 4)),
		Color("#30343D")
	)

	# Keyboard
	draw_rect(
		Rect2(p + Vector2(80, 48), Vector2(85, 10)),
		Color("#292C34")
	)

	for x in range(84, 160, 7):
		draw_rect(
			Rect2(p + Vector2(x, 50), Vector2(4, 2)),
			Color("#626773")
		)

		draw_rect(
			Rect2(p + Vector2(x, 54), Vector2(4, 2)),
			Color("#626773")
		)

	# Mouse
	draw_rect(
		Rect2(p + Vector2(180, 44), Vector2(12, 15)),
		Color("#30343D")
	)

	draw_line(
		p + Vector2(186, 45),
		p + Vector2(186, 51),
		Color("#777B83"),
		1
	)

	# Notebook
	draw_rect(
		Rect2(p + Vector2(15, 12), Vector2(35, 28)),
		Color("#384F69")
	)

	draw_rect(
		Rect2(p + Vector2(19, 14), Vector2(28, 23)),
		Color("#E5DDC8")
	)

	for y in range(19, 35, 5):
		draw_line(
			p + Vector2(23, y),
			p + Vector2(43, y),
			Color("#A8A59C"),
			1
		)

	# Coffee mug
	draw_circle(p + Vector2(225, 25), 10, Color("#E7DED0"))
	draw_circle(p + Vector2(225, 25), 7, Color("#62412B"))
	draw_arc(
		p + Vector2(235, 25),
		5,
		-PI / 2,
		PI / 2,
		12,
		Color("#E7DED0"),
		3
	)


func _draw_wardrobe(p: Vector2) -> void:
	# Shadow
	draw_rect(
		Rect2(p + Vector2(7, 7), Vector2(110, 155)),
		SHADOW
	)

	# Main wooden cabinet
	draw_rect(Rect2(p, Vector2(110, 155)), WOOD_DARK)

	draw_rect(
		Rect2(p + Vector2(5, 5), Vector2(100, 145)),
		WOOD
	)

	# Two paneled doors
	for side in range(2):
		var x: float = 9.0 + side * 47.0

		draw_rect(
			Rect2(p + Vector2(x, 10), Vector2(45, 135)),
			WOOD_DARK
		)

		draw_rect(
			Rect2(p + Vector2(x + 3, 13), Vector2(39, 129)),
			WOOD_LIGHT
		)

		draw_rect(
			Rect2(p + Vector2(x + 7, 18), Vector2(31, 119)),
			WOOD
		)

		draw_rect(
			Rect2(p + Vector2(x + 8, 19), Vector2(29, 117)),
			WOOD.lightened(0.08),
			false,
			2
		)

		# Vertical wood grain
		for grain in range(3):
			var gx: float = x + 12 + grain * 9

			draw_line(
				p + Vector2(gx, 23),
				p + Vector2(gx, 132),
				WOOD.darkened(0.08),
				1
			)

	# Brass handles
	draw_circle(p + Vector2(45, 80), 5, WOOD_DARK)
	draw_circle(p + Vector2(65, 80), 5, WOOD_DARK)
	draw_circle(p + Vector2(45, 79), 3, Color("#D7BC79"))
	draw_circle(p + Vector2(65, 79), 3, Color("#D7BC79"))

	# Top and bottom trim
	draw_rect(
		Rect2(p, Vector2(110, 6)),
		WOOD_LIGHT
	)

	draw_rect(
		Rect2(p + Vector2(0, 149), Vector2(110, 6)),
		WOOD_DARK
	)


func _draw_poster(
	p: Vector2,
	color: Color,
	line_one: String,
	line_two: String
) -> void:
	# Frame shadow
	draw_rect(
		Rect2(p + Vector2(4, 4), Vector2(90, 65)),
		SHADOW
	)

	# Frame
	draw_rect(
		Rect2(p, Vector2(90, 65)),
		Color("#302D30")
	)

	draw_rect(
		Rect2(p + Vector2(5, 5), Vector2(80, 55)),
		color
	)

	draw_rect(
		Rect2(p + Vector2(9, 9), Vector2(72, 47)),
		color.lightened(0.3),
		false,
		1
	)

	draw_string(
		ThemeDB.fallback_font,
		p + Vector2(10, 29),
		line_one,
		HORIZONTAL_ALIGNMENT_CENTER,
		70,
		13,
		Color("#F6EBDC")
	)

	draw_string(
		ThemeDB.fallback_font,
		p + Vector2(10, 45),
		line_two,
		HORIZONTAL_ALIGNMENT_CENTER,
		70,
		13,
		Color("#F6EBDC")
	)


func _draw_rug() -> void:
	var p := Vector2(380, 330)

	# Rug shadow
	draw_rect(
		Rect2(p + Vector2(5, 5), Vector2(390, 220)),
		Color(0, 0, 0, 0.12)
	)

	# Main rug
	draw_rect(
		Rect2(p, Vector2(390, 220)),
		Color("#514966")
	)

	draw_rect(
		Rect2(p + Vector2(8, 8), Vector2(374, 204)),
		Color("#84768F")
	)

	draw_rect(
		Rect2(p + Vector2(16, 16), Vector2(358, 188)),
		Color("#655A7C")
	)

	draw_rect(
		Rect2(p + Vector2(26, 26), Vector2(338, 168)),
		Color("#A194AD"),
		false,
		2
	)

	# Woven texture
	for y in range(30, 190, 6):
		draw_line(
			p + Vector2(30, y),
			p + Vector2(360, y),
			Color(1, 1, 1, 0.035),
			1
		)

	# Decorative geometric pattern
	for x in range(65, 350, 65):
		var center := p + Vector2(x, 110)

		var diamond := PackedVector2Array([
			center + Vector2(0, -35),
			center + Vector2(25, 0),
			center + Vector2(0, 35),
			center + Vector2(-25, 0),
			center + Vector2(0, -35)
		])

		draw_polyline(
			diamond,
			Color("#897C9F"),
			2
		)

	# Rug fringe
	for x in range(8, 385, 8):
		draw_line(
			p + Vector2(x, 0),
			p + Vector2(x, -6),
			Color("#B1A4BA"),
			2
		)

		draw_line(
			p + Vector2(x, 220),
			p + Vector2(x, 226),
			Color("#B1A4BA"),
			2
		)


func _draw_coffee_table() -> void:
	var p := Vector2(505, 395)

	# Table shadow
	draw_rect(
		Rect2(p + Vector2(7, 7), Vector2(140, 75)),
		SHADOW
	)

	# Wooden frame
	draw_rect(
		Rect2(p, Vector2(140, 75)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(5, 5), Vector2(130, 65)),
		WOOD
	)

	draw_rect(
		Rect2(p + Vector2(8, 8), Vector2(124, 59)),
		WOOD_LIGHT
	)

	# Wood grain
	for y in range(14, 65, 9):
		draw_line(
			p + Vector2(10, y),
			p + Vector2(130, y),
			WOOD,
			1
		)

	# First book
	draw_rect(
		Rect2(p + Vector2(25, 25), Vector2(35, 22)),
		Color("#554235")
	)

	draw_rect(
		Rect2(p + Vector2(26, 24), Vector2(33, 19)),
		Color("#D3C49D")
	)

	draw_rect(
		Rect2(p + Vector2(30, 28), Vector2(24, 3)),
		Color("#99865D")
	)

	# Second book
	draw_rect(
		Rect2(p + Vector2(65, 30), Vector2(35, 17)),
		Color("#304F65")
	)

	draw_rect(
		Rect2(p + Vector2(66, 29), Vector2(33, 14)),
		Color("#47728C")
	)

	draw_rect(
		Rect2(p + Vector2(70, 33), Vector2(24, 2)),
		Color("#B8CDD3")
	)

	# Small remote control
	draw_rect(
		Rect2(p + Vector2(112, 17), Vector2(10, 27)),
		Color("#292B31")
	)

	for y in range(22, 39, 5):
		draw_circle(
			p + Vector2(117, y),
			1.5,
			Color("#85878D")
		)


func _draw_plant() -> void:
	var p := Vector2(710, 280)

	# Plant shadow
	draw_set_transform(
		p + Vector2(5, 35),
		0,
		Vector2(1.0, 0.4)
	)

	draw_circle(Vector2.ZERO, 23, SHADOW)
	draw_set_transform(Vector2.ZERO)

	# Terracotta pot
	draw_rect(
		Rect2(p + Vector2(-20, 0), Vector2(40, 35)),
		Color("#80513B")
	)

	draw_rect(
		Rect2(p + Vector2(-17, 3), Vector2(34, 29)),
		Color("#B87954")
	)

	draw_rect(
		Rect2(p + Vector2(-22, -2), Vector2(44, 8)),
		Color("#CD936B")
	)

	# Soil
	draw_rect(
		Rect2(p + Vector2(-17, -2), Vector2(34, 4)),
		Color("#594131")
	)

	# Plant stems
	draw_line(
		p + Vector2(0, 4),
		p + Vector2(-12, -20),
		Color("#355A35"),
		3
	)

	draw_line(
		p + Vector2(0, 4),
		p + Vector2(14, -23),
		Color("#355A35"),
		3
	)

	# Layered leaves
	draw_circle(p + Vector2(0, -9), 22, Color("#365B3C"))
	draw_circle(p + Vector2(-13, -16), 15, Color("#527F49"))
	draw_circle(p + Vector2(13, -20), 15, Color("#5E8B50"))
	draw_circle(p + Vector2(-5, -28), 14, Color("#719B5B"))
	draw_circle(p + Vector2(5, -10), 13, Color("#4C7844"))
	draw_circle(p + Vector2(-10, -30), 7, Color("#86AC6B"))
	draw_circle(p + Vector2(17, -24), 6, Color("#86AC6B"))
