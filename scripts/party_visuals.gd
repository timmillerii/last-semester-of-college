
@tool
extends Node2D

const WALL = Color("#DED5C9")
const FLOOR = Color("#8C6552")
const FLOOR_LINE = Color("#694A3D")
const PURPLE = Color("#67548F")
const LAVENDER = Color("#B9A3E3")
const WOOD = Color("#664638")
const DARK = Color("#292A35")
const WINDOW = Color("#26344D")
const GOLD = Color("#E2BD69")


func _draw() -> void:
	# Wooden floor
	draw_rect(Rect2(0, 0, 1152, 648), FLOOR)

	for y in range(125, 648, 32):
		draw_line(
			Vector2(0, y),
			Vector2(1152, y),
			FLOOR_LINE,
			2
		)

	# Back wall
	draw_rect(Rect2(0, 0, 1152, 125), WALL)
	draw_rect(Rect2(0, 115, 1152, 12), WOOD)

	# Windows showing nighttime
	for x in [130, 890]:
		draw_rect(Rect2(x, 20, 125, 85), WOOD)
		draw_rect(Rect2(x + 8, 28, 109, 69), WINDOW)

		# Window dividers
		draw_line(
			Vector2(x + 62, 28),
			Vector2(x + 62, 97),
			WALL,
			4
		)

	# Sigma Chi banner
	draw_rect(Rect2(430, 20, 290, 85), PURPLE)
	draw_rect(Rect2(440, 30, 270, 65), LAVENDER)

	draw_string(
		ThemeDB.fallback_font,
		Vector2(465, 75),
		"SIGMA CHI",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		35,
		DARK
	)

	# Party lights
	for x in range(60, 1152, 100):
		var light_color = PURPLE

		if int(x / 100) % 2 == 0:
			light_color = GOLD

		draw_circle(Vector2(x, 135), 8, light_color)

	# Left lounge couch
	draw_rect(Rect2(65, 290, 220, 95), DARK)
	draw_rect(Rect2(80, 310, 190, 60), PURPLE)

	# Right lounge couch
	draw_rect(Rect2(870, 290, 220, 95), DARK)
	draw_rect(Rect2(885, 310, 190, 60), PURPLE)

	# Coffee tables
	draw_rect(Rect2(110, 410, 130, 45), WOOD)
	draw_rect(Rect2(915, 410, 130, 45), WOOD)

	# Dance floor
	draw_rect(Rect2(365, 275, 420, 245), DARK)

	for row in range(4):
		for col in range(7):
			var tile_color = PURPLE

			if (row + col) % 2 == 0:
				tile_color = LAVENDER

			draw_rect(
				Rect2(
					375 + col * 57,
					285 + row * 57,
					53,
					53
				),
				tile_color
			)

	# Speakers
	draw_rect(Rect2(315, 220, 45, 100), DARK)
	draw_circle(Vector2(337, 285), 15, PURPLE)
	draw_circle(Vector2(337, 245), 8, LAVENDER)

	draw_rect(Rect2(795, 220, 45, 100), DARK)
	draw_circle(Vector2(817, 285), 15, PURPLE)
	draw_circle(Vector2(817, 245), 8, LAVENDER)

	# Drink and snack counter
	draw_rect(Rect2(390, 160, 370, 50), WOOD)
	draw_rect(Rect2(400, 165, 350, 35), Color("#A87A5D"))

	# Cups
	for x in range(430, 730, 55):
		draw_rect(Rect2(x, 150, 12, 18), Color("#C74343"))

	# Entrance mat at bottom
	draw_rect(Rect2(480, 585, 190, 63), DARK)
	draw_rect(Rect2(490, 595, 170, 43), PURPLE)
