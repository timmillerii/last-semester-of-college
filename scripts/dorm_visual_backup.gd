
extends Node2D

# Dorm interior dimensions
const ROOM_WIDTH: float = 1152.0
const ROOM_HEIGHT: float = 650.0


func _draw() -> void:
	# Floor
	draw_rect(Rect2(0, 0, ROOM_WIDTH, ROOM_HEIGHT), Color("#b78c65"))

	# Wooden floorboards
	for y in range(105, 650, 45):
		draw_line(Vector2(0, y), Vector2(ROOM_WIDTH, y), Color("#98704f"), 2)

	for x in range(0, 1152, 160):
		draw_line(Vector2(x, 105), Vector2(x, 650), Color("#a77c59"), 1)

	# Back wall
	draw_rect(Rect2(0, 0, ROOM_WIDTH, 105), Color("#d8c9b5"))
	draw_rect(Rect2(0, 98, ROOM_WIDTH, 9), Color("#6d5143"))

	# Window
	draw_rect(Rect2(480, 15, 190, 75), Color("#4b403e"))
	draw_rect(Rect2(488, 22, 174, 60), Color("#83bbdc"))
	draw_line(Vector2(575, 22), Vector2(575, 82), Color.WHITE, 5)
	draw_line(Vector2(488, 52), Vector2(662, 52), Color.WHITE, 4)

	# Left bed - player's bed
	draw_rect(Rect2(65, 170, 225, 300), Color("#574033"))
	draw_rect(Rect2(75, 180, 205, 280), Color("#e4e0d7"))
	draw_rect(Rect2(85, 265, 185, 185), Color("#376d9c"))
	draw_rect(Rect2(95, 190, 165, 65), Color("#f4f1e9"))
	draw_rect(Rect2(65, 455, 225, 20), Color("#493328"))

	# Right bed - Carl's bed
	draw_rect(Rect2(865, 170, 225, 300), Color("#574033"))
	draw_rect(Rect2(875, 180, 205, 280), Color("#e4e0d7"))
	draw_rect(Rect2(885, 265, 185, 185), Color("#9d4545"))
	draw_rect(Rect2(895, 190, 165, 65), Color("#f4f1e9"))
	draw_rect(Rect2(865, 455, 225, 20), Color("#493328"))

	# Shared rug
	draw_rect(Rect2(380, 330, 390, 220), Color("#584f75"))
	draw_rect(Rect2(395, 345, 360, 190), Color("#756b96"))
	draw_rect(Rect2(415, 365, 320, 150), Color("#584f75"))

	# Left desk
	draw_rect(Rect2(45, 110, 265, 55), Color("#76513b"))
	draw_rect(Rect2(60, 160, 18, 75), Color("#493328"))
	draw_rect(Rect2(275, 160, 18, 75), Color("#493328"))

	# Left computer
	draw_rect(Rect2(120, 115, 100, 38), Color("#292c36"))
	draw_rect(Rect2(127, 120, 86, 27), Color("#4e9fbd"))
	draw_rect(Rect2(165, 152, 12, 10), Color("#292c36"))

	# Right desk
	draw_rect(Rect2(845, 110, 265, 55), Color("#76513b"))
	draw_rect(Rect2(860, 160, 18, 75), Color("#493328"))
	draw_rect(Rect2(1075, 160, 18, 75), Color("#493328"))

	# Right computer
	draw_rect(Rect2(915, 115, 100, 38), Color("#292c36"))
	draw_rect(Rect2(922, 120, 86, 27), Color("#4e9fbd"))
	draw_rect(Rect2(960, 152, 12, 10), Color("#292c36"))

	# Wardrobes
	draw_rect(Rect2(325, 110, 110, 155), Color("#79543e"))
	draw_rect(Rect2(335, 120, 90, 135), Color("#9a7150"))
	draw_line(Vector2(380, 120), Vector2(380, 255), Color("#654530"), 3)
	draw_circle(Vector2(370, 190), 4, Color("#d7bc79"))
	draw_circle(Vector2(390, 190), 4, Color("#d7bc79"))

	draw_rect(Rect2(720, 110, 110, 155), Color("#79543e"))
	draw_rect(Rect2(730, 120, 90, 135), Color("#9a7150"))
	draw_line(Vector2(775, 120), Vector2(775, 255), Color("#654530"), 3)
	draw_circle(Vector2(765, 190), 4, Color("#d7bc79"))
	draw_circle(Vector2(785, 190), 4, Color("#d7bc79"))

	# Posters on back wall
	draw_rect(Rect2(180, 20, 90, 65), Color("#272b3a"))
	draw_rect(Rect2(188, 28, 74, 49), Color("#c86d42"))

	draw_rect(Rect2(885, 20, 90, 65), Color("#272b3a"))
	draw_rect(Rect2(893, 28, 74, 49), Color("#467b68"))

	# Center coffee table
	draw_rect(Rect2(505, 395, 140, 75), Color("#493328"))
	draw_rect(Rect2(515, 405, 120, 55), Color("#a77b55"))

	# Books on table
	draw_rect(Rect2(530, 420, 35, 22), Color("#d3c49d"))
	draw_rect(Rect2(570, 425, 35, 15), Color("#47728c"))

	# Small plant
	draw_rect(Rect2(690, 280, 40, 35), Color("#a36545"))
	draw_circle(Vector2(710, 275), 24, Color("#4c8051"))
	draw_circle(Vector2(695, 267), 15, Color("#659b61"))
	draw_circle(Vector2(722, 260), 14, Color("#659b61"))
