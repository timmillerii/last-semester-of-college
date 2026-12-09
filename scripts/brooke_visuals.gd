
extends Node2D

const SKIN = Color("#E7B99C")
const HAIR = Color("#68402C")
const SHIRT = Color("#202026")
const PANTS = Color("#777982")
const SHOES = Color("#202027")
const OUTLINE = Color("#28252C")


func _draw() -> void:
	# Ground shadow
	draw_set_transform(Vector2(0, 24), 0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 15, Color(0, 0, 0, 0.20))
	draw_set_transform(Vector2.ZERO)

	# Pants and sneakers
	for side in [-1, 1]:
		var x: float = -9.0 if side == -1 else 2.0

		draw_rect(Rect2(x - 1, 2, 10, 20), OUTLINE)
		draw_rect(Rect2(x, 3, 8, 18), PANTS)
		draw_rect(Rect2(x, 4, 3, 15), PANTS.lightened(0.18))

		draw_rect(Rect2(x - 2, 20, 12, 6), SHOES)
		draw_rect(Rect2(x - 1, 20, 10, 3), Color("#484951"))
		draw_rect(Rect2(x - 1, 24, 10, 2), Color("#DDD9D0"))

	# Long brown hair behind shoulders
	draw_rect(Rect2(-13, -42, 26, 39), HAIR.darkened(0.2))
	draw_rect(Rect2(-12, -41, 24, 36), HAIR)

	# Arms and sleeves
	for side in [-1, 1]:
		var x: float = -16.0 if side == -1 else 10.0

		draw_rect(Rect2(x, -16, 6, 20), OUTLINE)
		draw_rect(Rect2(x + 1, -15, 4, 18), SKIN)
		draw_rect(Rect2(x + 1, -14, 2, 14), SKIN.lightened(0.12))
		draw_rect(Rect2(x - 1, -18, 8, 8), SHIRT.darkened(0.18))

	# Torso
	draw_rect(Rect2(-9, -23, 18, 4), OUTLINE)
	draw_rect(Rect2(-12, -20, 24, 25), OUTLINE)
	draw_rect(Rect2(-11, -20, 22, 23), SHIRT)

	# Clothing shading
	draw_rect(Rect2(-10, -19, 3, 20), SHIRT.lightened(0.2))
	draw_rect(Rect2(8, -19, 3, 20), SHIRT.darkened(0.25))
	draw_rect(Rect2(-10, 0, 20, 3), SHIRT.darkened(0.18))

	# Shirt collar and necklace
	draw_line(
		Vector2(-5, -18),
		Vector2(0, -13),
		SHIRT.lightened(0.3),
		2
	)

	draw_line(
		Vector2(5, -18),
		Vector2(0, -13),
		SHIRT.lightened(0.3),
		2
	)

	draw_circle(Vector2(0, -11), 2, Color("#D9BD80"))

	# Neck
	draw_rect(Rect2(-5, -26, 10, 7), SKIN.darkened(0.2))
	draw_rect(Rect2(-4, -26, 8, 6), SKIN)

	# Head silhouette
	draw_rect(Rect2(-8, -44, 16, 3), OUTLINE)
	draw_rect(Rect2(-11, -41, 22, 17), OUTLINE)
	draw_rect(Rect2(-8, -24, 16, 3), OUTLINE)

	# Ears
	draw_rect(Rect2(-13, -36, 3, 6), SKIN.darkened(0.15))
	draw_rect(Rect2(10, -36, 3, 6), SKIN.darkened(0.15))

	# Face
	draw_rect(Rect2(-10, -41, 20, 17), SKIN)
	draw_rect(Rect2(-7, -24, 14, 2), SKIN)

	# Facial shading
	draw_rect(Rect2(-9, -39, 3, 13), SKIN.lightened(0.12))
	draw_rect(Rect2(7, -38, 3, 14), SKIN.darkened(0.15))

	# Long layered brown hair
	draw_rect(Rect2(-11, -46, 22, 9), HAIR)
	draw_rect(Rect2(-13, -42, 5, 36), HAIR)
	draw_rect(Rect2(8, -42, 5, 36), HAIR)

	# Hair highlights and shadows
	draw_rect(Rect2(-9, -45, 15, 3), HAIR.lightened(0.22))
	draw_rect(Rect2(-12, -35, 2, 25), HAIR.lightened(0.15))
	draw_rect(Rect2(10, -34, 2, 24), HAIR.darkened(0.15))
	draw_rect(Rect2(-7, -40, 9, 4), HAIR)

	# Eyebrows
	draw_rect(Rect2(-7, -35, 5, 1), HAIR)
	draw_rect(Rect2(2, -35, 5, 1), HAIR)

	# Eyes
	draw_rect(Rect2(-7, -32, 5, 4), Color("#FFF4E8"))
	draw_rect(Rect2(2, -32, 5, 4), Color("#FFF4E8"))
	draw_rect(Rect2(-5, -32, 3, 4), OUTLINE)
	draw_rect(Rect2(3, -32, 3, 4), OUTLINE)

	# Nose and mouth
	draw_rect(Rect2(-1, -28, 2, 2), SKIN.darkened(0.2))
	draw_rect(Rect2(-3, -24, 6, 1), SKIN.darkened(0.35))

	# Cheek details
	draw_rect(
		Rect2(-7, -27, 3, 1),
		SKIN.lerp(Color("#D97878"), 0.4)
	)

	draw_rect(
		Rect2(4, -27, 3, 1),
		SKIN.lerp(Color("#D97878"), 0.4)
	)

	# Name label shadow
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-29, -54),
		"Brooke",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		17,
		Color("#28252C")
	)

	# Name label
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-30, -55),
		"Brooke",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		17,
		Color.WHITE
	)
