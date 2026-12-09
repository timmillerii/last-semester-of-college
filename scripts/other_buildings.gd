
extends Node2D

# School color palette
const LAVENDER = Color("#B9A3E3")
const PALE_PURPLE = Color("#DDD1F3")
const DARK_PURPLE = Color("#67548F")
const WHITE = Color("#F0EEF5")
const STONE = Color("#D2C8BB")
const DARK_STONE = Color("#817B78")
const GLASS = Color("#8CC9E0")
const DARK_GLASS = Color("#355C78")
const STEEL = Color("#414B5B")
const GREEN = Color("#588B70")


func _draw() -> void:
	pass
	# Adjust these positions to match campus entrances.
	draw_cs_building(Vector2(600, 150))
	draw_library(Vector2(1050, 100))
	draw_astronomy(Vector2(450, 600))
	draw_career_center(Vector2(850, 600))


# Shared utility: draw a centered building sign
func building_sign(center: Vector2, title: String, width: float = 210.0) -> void:
	draw_rect(
		Rect2(center.x - width / 2.0, center.y - 16, width, 32),
		DARK_PURPLE
	)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(center.x - width / 2.0 + 10, center.y + 6),
		title,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		16,
		WHITE
	)


# 1. COMPUTER SCIENCE - futuristic angular building
func draw_cs_building(center: Vector2) -> void:
	var x = center.x
	var y = center.y

	# Shadow
	draw_rect(Rect2(x - 155, y - 92, 310, 225), Color(0, 0, 0, 0.2))

	# Main dark building
	draw_rect(Rect2(x - 150, y - 115, 300, 225), STEEL)

	# Angular side wings
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(x - 180, y - 75),
			Vector2(x - 150, y - 115),
			Vector2(x - 150, y + 105),
			Vector2(x - 180, y + 75)
		]),
		DARK_PURPLE
	)
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(x + 150, y - 115),
			Vector2(x + 180, y - 75),
			Vector2(x + 180, y + 75),
			Vector2(x + 150, y + 105)
		]),
		DARK_PURPLE
	)

	# Glass curtain wall
	for i in range(5):
		var wx = x - 130 + i * 54
		draw_rect(Rect2(wx, y - 80, 44, 105), DARK_GLASS)
		draw_rect(Rect2(wx + 4, y - 76, 36, 97), GLASS)
		draw_rect(Rect2(wx + 7, y - 72, 7, 85), Color("#B7E6F0"))

	# Horizontal tech lighting
	draw_rect(Rect2(x - 150, y + 35, 300, 9), LAVENDER)

	# Flat roof
	draw_rect(Rect2(x - 160, y - 128, 320, 18), Color("#242C3A"))

	# Main entrance
	draw_rect(Rect2(x - 43, y + 47, 86, 63), DARK_PURPLE)
	draw_rect(Rect2(x - 36, y + 54, 33, 56), DARK_GLASS)
	draw_rect(Rect2(x + 3, y + 54, 33, 56), DARK_GLASS)

	# Entrance canopy
	draw_rect(Rect2(x - 65, y + 40, 130, 12), PALE_PURPLE)

	building_sign(Vector2(x, y - 112), "COMPUTER SCIENCE", 220)


# 2. LIBRARY - traditional academic architecture
func draw_library(center: Vector2) -> void:
	var x = center.x
	var y = center.y

	# Building shadow
	draw_rect(Rect2(x - 165, y - 85, 330, 230), Color(0, 0, 0, 0.2))

	# Stone exterior
	draw_rect(Rect2(x - 160, y - 120, 320, 225), STONE)

	# Decorative stone roof
	draw_rect(Rect2(x - 175, y - 145, 350, 25), DARK_STONE)
	draw_rect(Rect2(x - 170, y - 140, 340, 12), WHITE)

	# Tall arched-style windows
	for wx in [-120, -45, 45, 120]:
		draw_rect(Rect2(x + wx - 20, y - 85, 40, 100), DARK_STONE)
		draw_rect(Rect2(x + wx - 15, y - 78, 30, 88), GLASS)
		draw_circle(Vector2(x + wx, y - 78), 15, DARK_STONE)
		draw_circle(Vector2(x + wx, y - 76), 11, GLASS)

	# Stone columns
	for cx in [-145, -65, 65, 145]:
		draw_rect(Rect2(x + cx - 9, y - 25, 18, 130), WHITE)
		draw_rect(Rect2(x + cx - 14, y - 30, 28, 12), DARK_STONE)
		draw_rect(Rect2(x + cx - 14, y + 95, 28, 12), DARK_STONE)

	# Large wooden double doors
	draw_rect(Rect2(x - 40, y + 15, 80, 90), DARK_STONE)
	draw_rect(Rect2(x - 34, y + 21, 30, 84), Color("#76543D"))
	draw_rect(Rect2(x + 4, y + 21, 30, 84), Color("#76543D"))

	# Broad front steps
	draw_rect(Rect2(x - 75, y + 105, 150, 12), WHITE)
	draw_rect(Rect2(x - 95, y + 117, 190, 12), DARK_STONE)

	# Lavender banners
	draw_rect(Rect2(x - 155, y - 65, 22, 75), LAVENDER)
	draw_rect(Rect2(x + 133, y - 65, 22, 75), LAVENDER)

	building_sign(Vector2(x, y - 131), "UNIVERSITY LIBRARY", 220)


# 3. ASTRONOMY - science observatory
func draw_astronomy(center: Vector2) -> void:
	var x = center.x
	var y = center.y

	# Building shadow
	draw_rect(Rect2(x - 125, y - 65, 250, 190), Color(0, 0, 0, 0.2))

	# Main observatory body
	draw_rect(Rect2(x - 120, y - 65, 240, 170), Color("#687384"))

	# Side walls
	draw_rect(Rect2(x - 120, y - 65, 25, 170), STEEL)
	draw_rect(Rect2(x + 95, y - 65, 25, 170), STEEL)

	# Circular dome on roof
	draw_circle(Vector2(x, y - 75), 75, DARK_PURPLE)
	draw_circle(Vector2(x, y - 80), 62, PALE_PURPLE)

	# Dome observation opening
	draw_rect(Rect2(x - 23, y - 142, 46, 72), DARK_GLASS)
	draw_rect(Rect2(x - 16, y - 137, 32, 63), GLASS)

	# Dome base
	draw_rect(Rect2(x - 90, y - 70, 180, 20), DARK_PURPLE)

	# Observatory side windows
	draw_rect(Rect2(x - 95, y - 20, 45, 65), DARK_GLASS)
	draw_rect(Rect2(x - 89, y - 14, 33, 53), GLASS)

	draw_rect(Rect2(x + 50, y - 20, 45, 65), DARK_GLASS)
	draw_rect(Rect2(x + 56, y - 14, 33, 53), GLASS)

	# Entrance
	draw_rect(Rect2(x - 35, y + 25, 70, 80), STEEL)
	draw_rect(Rect2(x - 28, y + 32, 56, 73), DARK_GLASS)

	# Small telescope silhouette
	draw_line(
		Vector2(x + 105, y - 130),
		Vector2(x + 150, y - 165),
		STEEL,
		12
	)
	draw_line(
		Vector2(x + 128, y - 148),
		Vector2(x + 128, y - 95),
		STEEL,
		5
	)

	building_sign(Vector2(x, y + 5), "ASTRONOMY", 145)


# 4. CAREER CENTER - wide event hall
func draw_career_center(center: Vector2) -> void:
	var x = center.x
	var y = center.y

	# Shadow
	draw_rect(Rect2(x - 195, y - 85, 390, 215), Color(0, 0, 0, 0.2))

	# Wide building
	draw_rect(Rect2(x - 190, y - 110, 380, 215), WHITE)

	# Roof
	draw_rect(Rect2(x - 205, y - 125, 410, 20), DARK_PURPLE)

	# Glass-fronted facade
	draw_rect(Rect2(x - 170, y - 75, 340, 130), STEEL)

	for i in range(7):
		var wx = x - 163 + i * 48
		draw_rect(Rect2(wx, y - 68, 40, 116), GLASS)
		draw_rect(Rect2(wx + 6, y - 62, 8, 100), Color("#BCE8F2"))

	# Main entrance
	draw_rect(Rect2(x - 55, y + 30, 110, 75), DARK_PURPLE)
	draw_rect(Rect2(x - 48, y + 37, 43, 68), DARK_GLASS)
	draw_rect(Rect2(x + 5, y + 37, 43, 68), DARK_GLASS)

	# Wide entrance awning
	draw_rect(Rect2(x - 95, y + 22, 190, 15), LAVENDER)

	# Event banners
	draw_rect(Rect2(x - 180, y + 20, 40, 85), DARK_PURPLE)
	draw_rect(Rect2(x + 140, y + 20, 40, 85), DARK_PURPLE)

	draw_string(
		ThemeDB.fallback_font,
		Vector2(x - 175, y + 48),
		"JOBS",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		13,
		WHITE
	)

	draw_string(
		ThemeDB.fallback_font,
		Vector2(x + 145, y + 48),
		"FAIR",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		13,
		WHITE
	)

	# Entrance walkway
	draw_rect(Rect2(x - 65, y + 105, 130, 25), Color("#B5B1BB"))

	building_sign(Vector2(x, y - 109), "STUDENT CAREER CENTER", 260)
