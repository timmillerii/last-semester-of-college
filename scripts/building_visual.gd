
@tool
extends Node2D

@export_enum("Computer Science", "Library", "Astronomy", "Career Center")
var building_type: int = 0:
	set(value):
		building_type = value
		queue_redraw()

const LAVENDER = Color("#B9A3E3")
const PALE = Color("#DDD1F3")
const PURPLE = Color("#67548F")
const WHITE = Color("#F0EEF5")
const GLASS = Color("#8CC9E0")
const DARK_GLASS = Color("#355C78")
const STEEL = Color("#414B5B")
const STONE = Color("#D2C8BB")


func _draw() -> void:
	match building_type:
		0:
			draw_cs()
		1:
			draw_library()
		2:
			draw_astronomy()
		3:
			draw_career()


func sign_text(label_text: String, y: float) -> void:
	draw_rect(Rect2(-120, y - 22, 240, 30), PURPLE)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-110, y),
		label_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		16,
		WHITE
	)


func draw_cs() -> void:
	draw_rect(Rect2(-155, -110, 310, 225), STEEL)
	draw_rect(Rect2(-170, -125, 340, 20), PURPLE)

	for i in range(5):
		var x = -135 + i * 55
		draw_rect(Rect2(x, -85, 45, 100), DARK_GLASS)
		draw_rect(Rect2(x + 5, -80, 35, 90), GLASS)

	draw_rect(Rect2(-155, 25, 310, 12), LAVENDER)
	draw_rect(Rect2(-45, 40, 90, 75), PURPLE)
	draw_rect(Rect2(-35, 48, 30, 67), DARK_GLASS)
	draw_rect(Rect2(5, 48, 30, 67), DARK_GLASS)

	sign_text("COMPUTER SCIENCE", -105)


func draw_library() -> void:
	draw_rect(Rect2(-170, -120, 340, 225), STONE)
	draw_rect(Rect2(-185, -145, 370, 25), PURPLE)

	for x in [-125, -45, 45, 125]:
		draw_rect(Rect2(x - 18, -90, 36, 95), DARK_GLASS)
		draw_rect(Rect2(x - 13, -85, 26, 85), GLASS)

	for x in [-150, -70, 70, 150]:
		draw_rect(Rect2(x - 10, -20, 20, 125), WHITE)

	draw_rect(Rect2(-40, 15, 80, 90), Color("#76543D"))
	draw_rect(Rect2(-90, 105, 180, 15), WHITE)
	draw_rect(Rect2(-110, 120, 220, 12), STONE)

	sign_text("UNIVERSITY LIBRARY", -125)


func draw_astronomy() -> void:
	draw_rect(Rect2(-125, -65, 250, 175), STEEL)
	draw_circle(Vector2(0, -75), 72, PURPLE)
	draw_circle(Vector2(0, -80), 58, PALE)

	draw_rect(Rect2(-22, -140, 44, 65), DARK_GLASS)
	draw_rect(Rect2(-16, -135, 32, 55), GLASS)

	draw_rect(Rect2(-90, -70, 180, 18), PURPLE)

	draw_rect(Rect2(-95, -20, 45, 60), GLASS)
	draw_rect(Rect2(50, -20, 45, 60), GLASS)

	draw_rect(Rect2(-35, 30, 70, 80), DARK_GLASS)

	sign_text("ASTRONOMY", 20)


func draw_career() -> void:
	draw_rect(Rect2(-195, -110, 390, 220), WHITE)
	draw_rect(Rect2(-210, -125, 420, 20), PURPLE)

	draw_rect(Rect2(-175, -75, 350, 130), STEEL)

	for i in range(7):
		var x = -168 + i * 49
		draw_rect(Rect2(x, -68, 42, 115), GLASS)

	draw_rect(Rect2(-60, 30, 120, 80), PURPLE)
	draw_rect(Rect2(-50, 38, 42, 72), DARK_GLASS)
	draw_rect(Rect2(8, 38, 42, 72), DARK_GLASS)

	draw_rect(Rect2(-185, 20, 35, 90), LAVENDER)
	draw_rect(Rect2(150, 20, 35, 90), LAVENDER)

	sign_text("CAREER CENTER", -105)
