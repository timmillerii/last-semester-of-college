
extends Node2D

# Modern university dorm exterior
# School colors: lavender, white, and dark purple

const LAVENDER = Color("#B9A3E3")
const LIGHT_LAVENDER = Color("#DDD1F3")
const DARK_PURPLE = Color("#67548F")
const WHITE = Color("#F0EEF5")
const CONCRETE = Color("#C7C5CF")
const GLASS = Color("#82BED7")
const DARK_GLASS = Color("#467A9A")


func _draw() -> void:
	# Building shadow
	draw_rect(Rect2(-175, -115, 350, 245), Color(0, 0, 0, 0.2))

	# Main modern building
	draw_rect(Rect2(-165, -145, 330, 250), WHITE)

	# Lavender side panels
	draw_rect(Rect2(-165, -145, 45, 250), LAVENDER)
	draw_rect(Rect2(120, -145, 45, 250), LAVENDER)

	# Decorative vertical accents
	draw_rect(Rect2(-125, -145, 6, 250), DARK_PURPLE)
	draw_rect(Rect2(119, -145, 6, 250), DARK_PURPLE)

	# Flat modern roof
	draw_rect(Rect2(-180, -160, 360, 20), DARK_PURPLE)
	draw_rect(Rect2(-180, -160, 360, 5), LIGHT_LAVENDER)

	# Upper glass windows
	for x in [-105, -30, 45]:
		draw_rect(Rect2(x, -110, 60, 65), DARK_PURPLE)
		draw_rect(Rect2(x + 5, -105, 50, 55), GLASS)

		# Window reflections
		draw_rect(Rect2(x + 10, -100, 8, 45), Color("#B7E0ED"))
		draw_line(
			Vector2(x + 30, -105),
			Vector2(x + 30, -50),
			WHITE,
			3
		)

	# Lavender horizontal accent
	draw_rect(Rect2(-165, -25, 330, 18), LAVENDER)

	# Lower glass panels
	draw_rect(Rect2(-105, 5, 65, 65), DARK_PURPLE)
	draw_rect(Rect2(-100, 10, 55, 55), GLASS)

	draw_rect(Rect2(40, 5, 65, 65), DARK_PURPLE)
	draw_rect(Rect2(45, 10, 55, 55), GLASS)

	# Main entrance frame
	draw_rect(Rect2(-42, 0, 84, 105), DARK_PURPLE)

	# Glass double doors
	draw_rect(Rect2(-35, 8, 32, 97), DARK_GLASS)
	draw_rect(Rect2(3, 8, 32, 97), DARK_GLASS)

	# Door reflections
	draw_rect(Rect2(-30, 15, 8, 65), GLASS)
	draw_rect(Rect2(8, 15, 8, 65), GLASS)

	# Door handles
	draw_rect(Rect2(-8, 55, 3, 20), WHITE)
	draw_rect(Rect2(5, 55, 3, 20), WHITE)

	# School name sign
	draw_rect(Rect2(-110, -150, 220, 35), DARK_PURPLE)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-94, -126),
		"RESIDENCE HALL",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		19,
		WHITE
	)

	# Modern entrance awning
	draw_rect(Rect2(-65, -5, 130, 12), LAVENDER)
	draw_rect(Rect2(-65, 5, 130, 4), DARK_PURPLE)

	# Concrete entrance steps
	draw_rect(Rect2(-55, 105, 110, 12), CONCRETE)
	draw_rect(Rect2(-65, 117, 130, 12), Color("#A8A6B0"))

	# Small lavender landscaping planters
	draw_rect(Rect2(-155, 88, 65, 22), DARK_PURPLE)
	draw_rect(Rect2(90, 88, 65, 22), DARK_PURPLE)

	for x in [-140, -115, 105, 130]:
		draw_circle(Vector2(x, 83), 14, Color("#5B9870"))
		draw_circle(Vector2(x - 4, 77), 9, Color("#78B28A"))
