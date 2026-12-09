
@tool
extends Node2D

const SKIN = Color("#D5A47F")
const SKIN_SHADOW = Color("#AD795A")
const HAIR = Color("#202025")
const SHIRT = Color("#C5A77A")
const SHIRT_SHADOW = Color("#9D815B")
const PANTS = Color("#666970")
const SHOES = Color("#292B30")
const GLASSES = Color("#24242A")


func _draw() -> void:
	# Ground shadow
	draw_circle(Vector2(0, 23), 14, Color(0, 0, 0, 0.16))

	# Pants
	draw_rect(Rect2(-10, 2, 9, 19), PANTS)
	draw_rect(Rect2(2, 2, 9, 19), PANTS)

	# Shoes
	draw_rect(Rect2(-12, 20, 12, 5), SHOES)
	draw_rect(Rect2(2, 20, 12, 5), SHOES)

	# Arms
	draw_rect(Rect2(-15, -15, 6, 18), SKIN)
	draw_rect(Rect2(9, -15, 6, 18), SKIN)

	# Tan shirt
	draw_rect(Rect2(-12, -20, 24, 23), SHIRT)
	draw_rect(Rect2(-12, -20, 4, 23), SHIRT_SHADOW)
	draw_rect(Rect2(8, -20, 4, 23), SHIRT_SHADOW)

	# Collar
	draw_rect(Rect2(-5, -20, 10, 4), SKIN_SHADOW)

	# Neck
	draw_rect(Rect2(-4, -25, 8, 7), SKIN)

	# Head
	draw_rect(Rect2(-10, -41, 20, 19), SKIN)
	draw_rect(Rect2(-10, -31, 3, 9), SKIN_SHADOW)

	# Short black hair
	draw_rect(Rect2(-11, -45, 22, 8), HAIR)
	draw_rect(Rect2(-11, -40, 4, 7), HAIR)
	draw_rect(Rect2(8, -40, 3, 5), HAIR)

	# Eyes
	draw_rect(Rect2(-7, -32, 3, 3), Color.BLACK)
	draw_rect(Rect2(4, -32, 3, 3), Color.BLACK)

	# Black-framed glasses
	draw_rect(Rect2(-9, -35, 9, 8), GLASSES)
	draw_rect(Rect2(1, -35, 9, 8), GLASSES)

	# Lenses
	draw_rect(Rect2(-7, -33, 5, 4), Color("#A8D4E0"))
	draw_rect(Rect2(3, -33, 5, 4), Color("#A8D4E0"))

	# Glasses bridge
	draw_rect(Rect2(-1, -33, 3, 2), GLASSES)

	# Mouth
	draw_rect(Rect2(-2, -25, 5, 2), SKIN_SHADOW)
