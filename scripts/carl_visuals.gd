
extends Node2D

const SKIN = Color("#C99570")
const HAIR = Color("#543522")
const SHIRT = Color("#C62828")
const JEANS = Color("#292B35")
const SHOES = Color("#24262D")
const OUTLINE = Color("#28252C")


func _draw() -> void:
	# Ground shadow
	draw_set_transform(Vector2(0, 24), 0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 17, Color(0, 0, 0, 0.20))
	draw_set_transform(Vector2.ZERO)

	# Jeans and sneakers
	for side in [-1, 1]:
		var x: float = -12.0 if side == -1 else 2.0

		draw_rect(Rect2(x - 1, 2, 12, 20), OUTLINE)
		draw_rect(Rect2(x, 3, 10, 18), JEANS)
		draw_rect(Rect2(x + 1, 4, 3, 15), JEANS.lightened(0.15))

		draw_rect(Rect2(x - 2, 20, 14, 6), SHOES)
		draw_rect(Rect2(x - 1, 20, 12, 3), Color("#484951"))
		draw_rect(Rect2(x - 1, 24, 12, 2), Color("#DDD9D0"))

	# Muscular arms
	for side in [-1, 1]:
		var x: float = -19.0 if side == -1 else 11.0

		draw_rect(Rect2(x, -16, 8, 20), OUTLINE)
		draw_rect(Rect2(x + 1, -15, 6, 18), SKIN)
		draw_rect(Rect2(x + 1, -14, 2, 14), SKIN.lightened(0.15))
		draw_rect(Rect2(x + 5, -12, 2, 13), SKIN.darkened(0.18))

		# Shirt sleeves
		draw_rect(Rect2(x - 1, -19, 10, 10), SHIRT.darkened(0.25))
		draw_rect(Rect2(x, -19, 8, 7), SHIRT)

	# Broad shoulders and torso
	draw_rect(Rect2(-12, -23, 24, 4), OUTLINE)
	draw_rect(Rect2(-15, -20, 30, 25), OUTLINE)
	draw_rect(Rect2(-14, -20, 28, 23), SHIRT)

	# Shirt shading
	draw_rect(Rect2(-13, -19, 4, 20), SHIRT.lightened(0.15))
	draw_rect(Rect2(10, -19, 4, 20), SHIRT.darkened(0.25))
	draw_rect(Rect2(-12, 0, 24, 3), SHIRT.darkened(0.2))

	# Athletic shirt details
	draw_line(Vector2(-9, -14), Vector2(-4, -12), SHIRT.lightened(0.18), 2)
	draw_line(Vector2(4, -12), Vector2(9, -14), SHIRT.lightened(0.18), 2)

	# Small Wabash W
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-5, -5),
		"W",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		12,
		Color("#F4E9DB")
	)

	# Neck and collar
	draw_rect(Rect2(-6, -26, 12, 7), SKIN.darkened(0.22))
	draw_rect(Rect2(-4, -26, 8, 6), SKIN)
	draw_rect(Rect2(-7, -20, 14, 2), SHIRT.darkened(0.3))

	# Head silhouette
	draw_rect(Rect2(-9, -44, 18, 3), OUTLINE)
	draw_rect(Rect2(-12, -41, 24, 17), OUTLINE)
	draw_rect(Rect2(-9, -24, 18, 3), OUTLINE)

	# Ears
	draw_rect(Rect2(-14, -36, 3, 7), SKIN.darkened(0.12))
	draw_rect(Rect2(11, -36, 3, 7), SKIN.darkened(0.12))

	# Face
	draw_rect(Rect2(-11, -41, 22, 17), SKIN)
	draw_rect(Rect2(-8, -24, 16, 2), SKIN)
	draw_rect(Rect2(-10, -39, 4, 13), SKIN.lightened(0.13))
	draw_rect(Rect2(8, -38, 3, 14), SKIN.darkened(0.15))

	# Textured brown hair
	draw_rect(Rect2(-10, -46, 20, 9), HAIR)
	draw_rect(Rect2(-12, -43, 5, 10), HAIR)
	draw_rect(Rect2(8, -43, 4, 8), HAIR)
	draw_rect(Rect2(-7, -47, 13, 3), HAIR)
	draw_rect(Rect2(-7, -45, 13, 2), HAIR.lightened(0.25))
	draw_rect(Rect2(-5, -39, 9, 3), HAIR)

	# Eyebrows
	draw_rect(Rect2(-8, -35, 5, 2), HAIR)
	draw_rect(Rect2(3, -35, 5, 2), HAIR)

	# Eyes
	draw_rect(Rect2(-8, -32, 5, 4), Color("#FFF4E8"))
	draw_rect(Rect2(3, -32, 5, 4), Color("#FFF4E8"))
	draw_rect(Rect2(-6, -32, 3, 4), OUTLINE)
	draw_rect(Rect2(4, -32, 3, 4), OUTLINE)

	# Nose and smile
	draw_rect(Rect2(-1, -28, 3, 2), SKIN.darkened(0.2))
	draw_rect(Rect2(-4, -25, 8, 1), SKIN.darkened(0.4))
	draw_rect(Rect2(-2, -24, 4, 1), SKIN.lightened(0.2))
