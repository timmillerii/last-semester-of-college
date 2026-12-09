
@tool
extends Node2D

const BRICK = Color("#A65C58")
const DARK_BRICK = Color("#75413F")
const ROOF = Color("#3A3B4A")
const TRIM = Color("#F0E8DE")
const GLASS = Color("#8DBFD5")
const DOOR = Color("#593E35")
const GOLD = Color("#E2BD69")


func _draw() -> void:
	# Main fraternity house
	draw_rect(Rect2(-180, -115, 360, 230), BRICK)

	# Roof
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-205, -115),
			Vector2(0, -195),
			Vector2(205, -115)
		]),
		ROOF
	)

	# Brick details
	for y in range(-95, 105, 24):
		draw_line(
			Vector2(-175, y),
			Vector2(175, y),
			DARK_BRICK,
			2
		)

	# Windows
	for x in [-125, -45, 45, 125]:
		draw_rect(Rect2(x - 20, -75, 40, 65), TRIM)
		draw_rect(Rect2(x - 15, -70, 30, 55), GLASS)

	# Front entrance
	draw_rect(Rect2(-48, 30, 96, 85), TRIM)
	draw_rect(Rect2(-40, 38, 80, 77), DOOR)

	# Door handles
	draw_circle(Vector2(-8, 80), 3, GOLD)
	draw_circle(Vector2(8, 80), 3, GOLD)

	# Front steps
	draw_rect(Rect2(-70, 115, 140, 12), TRIM)
	draw_rect(Rect2(-85, 127, 170, 12), DARK_BRICK)

	# Sigma Chi sign
	draw_rect(Rect2(-95, -105, 190, 40), DARK_BRICK)

	draw_string(
		ThemeDB.fallback_font,
		Vector2(-70, -78),
		"SIGMA CHI",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		23,
		GOLD
	)

	# Porch lights
	draw_circle(Vector2(-65, 45), 7, GOLD)
	draw_circle(Vector2(65, 45), 7, GOLD)
