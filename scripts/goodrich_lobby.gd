
extends Node2D

var player: CharacterBody2D
var transitioning := false

const ADVISOR_SCENE := "res://scenes/goodrich_advising.tscn"
const CLASSROOM_SCENE := "res://scenes/CSClassroom.tscn"
const CAMPUS_SCENE := "res://scenes/campus.tscn"

const SCARLET = Color("#A32939")
const SCARLET_DARK = Color("#70232E")
const GOLD = Color("#D9BD80")
const CREAM = Color("#F1E9DA")
const WOOD = Color("#A17B55")
const WOOD_LIGHT = Color("#C39B71")
const WOOD_DARK = Color("#654B38")
const NAVY = Color("#252D38")


func _ready() -> void:
	var player_scene = load("res://scenes/player.tscn")
	player = player_scene.instantiate()
	player.name = "Player"
	add_child(player)
	player.position = Vector2(575, 510)

	make_door("AdvisorDoor", Vector2(325, 205), ADVISOR_SCENE)
	make_door("ClassroomDoor", Vector2(825, 205), CLASSROOM_SCENE)
	make_door("ExitDoor", Vector2(575, 595), CAMPUS_SCENE)

	queue_redraw()


func make_door(
	door_name: String,
	pos: Vector2,
	destination: String
) -> void:
	var area := Area2D.new()
	area.name = door_name
	area.position = pos
	area.collision_layer = 0
	area.collision_mask = 1

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(110, 65)
	collision.shape = shape

	area.add_child(collision)
	add_child(area)

	area.body_entered.connect(func(body: Node2D):
		if body != player or transitioning:
			return

		if destination == CLASSROOM_SCENE and GameState.current_week == 0:
			return

		transitioning = true

		if destination == CAMPUS_SCENE:
			GameState.campus_spawn_location = "goodrich"

		get_tree().call_deferred(
			"change_scene_to_file",
			destination
		)
	)


# ==================================================
# GOODRICH HALL VISUALS
# ==================================================

func _draw() -> void:
	_draw_floor()
	_draw_walls()
	_draw_hall_sign()

	_draw_door(
		Vector2(260, 140),
		"ACADEMIC ADVISING"
	)

	_draw_door(
		Vector2(760, 140),
		"CS CLASSROOM"
	)

	_draw_banner(Vector2(65, 25))
	_draw_banner(Vector2(1007, 25))

	_draw_bulletin_board(Vector2(476, 155))

	_draw_bench(Vector2(35, 330))
	_draw_bench(Vector2(937, 330))

	_draw_plant(Vector2(65, 265))
	_draw_plant(Vector2(1087, 265))

	_draw_plant(Vector2(65, 540))
	_draw_plant(Vector2(1087, 540))

	_draw_floor_emblem()
	_draw_exit()


# ==================================================
# STONE FLOORING
# ==================================================

func _draw_floor() -> void:
	draw_rect(
		Rect2(0, 0, 1152, 648),
		Color("#B8AD9B")
	)

	for row in range(9):
		for col in range(18):
			var x := col * 64
			var y := 135 + row * 64

			var tile_color := Color("#C8BDAB")

			match (row * 7 + col * 3) % 4:
				0:
					tile_color = Color("#BDB29F")
				1:
					tile_color = Color("#C4B9A7")
				2:
					tile_color = Color("#CEC3B1")
				3:
					tile_color = Color("#C0B5A3")

			draw_rect(
				Rect2(x, y, 63, 63),
				tile_color
			)

			draw_line(
				Vector2(x, y),
				Vector2(x + 63, y),
				Color("#D8CEBC"),
				1
			)

			draw_line(
				Vector2(x, y),
				Vector2(x, y + 63),
				Color("#D8CEBC"),
				1
			)

			draw_line(
				Vector2(x, y + 63),
				Vector2(x + 63, y + 63),
				Color("#A89C89"),
				1
			)

	# Decorative perimeter flooring.
	draw_rect(
		Rect2(0, 135, 22, 513),
		WOOD_DARK
	)

	draw_rect(
		Rect2(1130, 135, 22, 513),
		WOOD_DARK
	)

	draw_rect(
		Rect2(22, 135, 5, 513),
		GOLD
	)

	draw_rect(
		Rect2(1125, 135, 5, 513),
		GOLD
	)


# ==================================================
# WALLS AND TRIM
# ==================================================

func _draw_walls() -> void:
	draw_rect(
		Rect2(0, 0, 1152, 135),
		CREAM
	)

	# Scarlet upper trim.
	draw_rect(
		Rect2(0, 0, 1152, 12),
		SCARLET_DARK
	)

	draw_rect(
		Rect2(0, 12, 1152, 6),
		SCARLET
	)

	draw_rect(
		Rect2(0, 18, 1152, 3),
		GOLD
	)

	# Decorative wall panels.
	for i in range(12):
		var x := i * 100

		draw_line(
			Vector2(x, 24),
			Vector2(x, 120),
			Color("#DED4C4"),
			1
		)

	# Wooden baseboard.
	draw_rect(
		Rect2(0, 125, 1152, 18),
		WOOD_DARK
	)

	draw_rect(
		Rect2(0, 125, 1152, 4),
		WOOD_LIGHT
	)

	draw_rect(
		Rect2(0, 143, 1152, 7),
		Color(0, 0, 0, 0.14)
	)


# ==================================================
# GOODRICH HALL SIGN
# ==================================================

func _draw_hall_sign() -> void:
	var p := Vector2(395, 27)

	draw_rect(
		Rect2(p + Vector2(4, 5), Vector2(362, 55)),
		Color(0, 0, 0, 0.18)
	)

	var sign := StyleBoxFlat.new()
	sign.bg_color = NAVY
	sign.border_color = GOLD
	sign.set_border_width_all(2)
	sign.set_corner_radius_all(5)

	draw_style_box(
		sign,
		Rect2(p, Vector2(362, 55))
	)

	_center_text(
		"GOODRICH HALL",
		Vector2(576, 61),
		28,
		CREAM
	)

	_center_text(
		"WABASH COLLEGE",
		Vector2(576, 104),
		13,
		SCARLET_DARK
	)


# ==================================================
# DETAILED WOODEN DOORS
# ==================================================

func _draw_door(
	p: Vector2,
	room_name: String
) -> void:
	# Room sign.
	var sign := StyleBoxFlat.new()
	sign.bg_color = NAVY
	sign.border_color = GOLD
	sign.set_border_width_all(1)
	sign.set_corner_radius_all(4)

	draw_style_box(
		sign,
		Rect2(
			p.x - 58,
			p.y - 42,
			246,
			30
		)
	)

	_center_text(
		room_name,
		Vector2(p.x + 65, p.y - 21),
		17,
		CREAM
	)

	# Door shadow.
	draw_rect(
		Rect2(p + Vector2(7, 6), Vector2(130, 100)),
		Color(0, 0, 0, 0.22)
	)

	# Outer frame.
	draw_rect(
		Rect2(p, Vector2(130, 100)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(5, 4), Vector2(120, 96)),
		WOOD_LIGHT
	)

	# Main door.
	draw_rect(
		Rect2(p + Vector2(10, 10), Vector2(110, 90)),
		WOOD
	)

	# Vertical wood grain.
	for i in range(9):
		var x := p.x + 15 + i * 11

		draw_line(
			Vector2(x, p.y + 12),
			Vector2(x, p.y + 97),
			Color("#906B49"),
			1
		)

	# Upper glass window.
	draw_rect(
		Rect2(p + Vector2(34, 17), Vector2(62, 42)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(39, 22), Vector2(52, 32)),
		Color("#7D9EA9")
	)

	draw_rect(
		Rect2(p + Vector2(43, 25), Vector2(44, 26)),
		Color("#9BBCC8")
	)

	# Window reflections.
	draw_line(
		p + Vector2(45, 26),
		p + Vector2(60, 47),
		Color("#D3E3E7"),
		3
	)

	draw_line(
		p + Vector2(53, 26),
		p + Vector2(68, 47),
		Color("#BFD5DC"),
		2
	)

	# Lower wooden panel.
	draw_rect(
		Rect2(p + Vector2(23, 65), Vector2(84, 27)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(27, 69), Vector2(76, 19)),
		Color("#B48A62")
	)

	# Brass handle.
	draw_rect(
		Rect2(p + Vector2(101, 48), Vector2(9, 20)),
		Color("#80683D")
	)

	draw_circle(
		p + Vector2(105, 56),
		5,
		GOLD
	)

	draw_rect(
		Rect2(p + Vector2(96, 54), Vector2(13, 4)),
		GOLD
	)

	# Door threshold.
	draw_rect(
		Rect2(p + Vector2(0, 98), Vector2(130, 6)),
		Color("#77746D")
	)

	draw_rect(
		Rect2(p + Vector2(4, 99), Vector2(122, 2)),
		Color("#B9B6AD")
	)


# ==================================================
# WABASH BANNERS
# ==================================================

func _draw_banner(p: Vector2) -> void:
	draw_rect(
		Rect2(p + Vector2(4, 5), Vector2(80, 95)),
		Color(0, 0, 0, 0.16)
	)

	draw_colored_polygon(
		PackedVector2Array([
			p,
			p + Vector2(80, 0),
			p + Vector2(80, 78),
			p + Vector2(40, 96),
			p + Vector2(0, 78)
		]),
		SCARLET
	)

	draw_line(
		p + Vector2(6, 4),
		p + Vector2(6, 76),
		GOLD,
		2
	)

	draw_line(
		p + Vector2(74, 4),
		p + Vector2(74, 76),
		GOLD,
		2
	)

	draw_rect(
		Rect2(p + Vector2(-5, -3), Vector2(90, 6)),
		WOOD_DARK
	)

	draw_circle(p + Vector2(-5, 0), 5, GOLD)
	draw_circle(p + Vector2(85, 0), 5, GOLD)

	_center_text(
		"W",
		p + Vector2(40, 52),
		42,
		CREAM
	)

	_center_text(
		"WABASH",
		p + Vector2(40, 72),
		11,
		CREAM
	)


# ==================================================
# BULLETIN BOARD
# ==================================================

func _draw_bulletin_board(p: Vector2) -> void:
	draw_rect(
		Rect2(p + Vector2(5, 6), Vector2(200, 110)),
		Color(0, 0, 0, 0.16)
	)

	draw_rect(
		Rect2(p, Vector2(200, 110)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(5, 5), Vector2(190, 100)),
		Color("#B49A72")
	)

	draw_rect(
		Rect2(p + Vector2(5, 5), Vector2(190, 22)),
		SCARLET_DARK
	)

	_center_text(
		"CAMPUS NOTICES",
		p + Vector2(100, 21),
		12,
		CREAM
	)

	var paper_colors := [
		Color("#F1EBDD"),
		Color("#E6D9B2"),
		Color("#D5E2E7")
	]

	for i in range(3):
		var note := p + Vector2(14 + i * 61, 37)

		draw_rect(
			Rect2(note + Vector2(2, 3), Vector2(49, 57)),
			Color(0, 0, 0, 0.15)
		)

		draw_rect(
			Rect2(note, Vector2(49, 57)),
			paper_colors[i]
		)

		draw_circle(
			note + Vector2(24, 4),
			2.5,
			SCARLET
		)

		draw_rect(
			Rect2(note + Vector2(7, 12), Vector2(35, 4)),
			NAVY
		)

		for line in range(5):
			draw_rect(
				Rect2(
					note + Vector2(7, 22 + line * 6),
					Vector2(34 - line % 2 * 8, 2)
				),
				Color("#AAA497")
			)


# ==================================================
# LOBBY BENCHES
# ==================================================

func _draw_bench(p: Vector2) -> void:
	# Shadow.
	draw_rect(
		Rect2(p + Vector2(6, 9), Vector2(180, 70)),
		Color(0, 0, 0, 0.18)
	)

	# Wooden legs.
	draw_rect(
		Rect2(p + Vector2(8, 48), Vector2(12, 22)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(160, 48), Vector2(12, 22)),
		WOOD_DARK
	)

	# Wooden frame.
	draw_rect(
		Rect2(p, Vector2(180, 58)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(4, 4), Vector2(172, 50)),
		WOOD
	)

	# Upholstered backrest.
	draw_rect(
		Rect2(p + Vector2(10, 5), Vector2(160, 17)),
		SCARLET_DARK
	)

	draw_rect(
		Rect2(p + Vector2(12, 6), Vector2(156, 4)),
		Color("#B74C56")
	)

	# Seat cushions.
	for i in range(3):
		var cushion := StyleBoxFlat.new()
		cushion.bg_color = SCARLET
		cushion.border_color = SCARLET_DARK
		cushion.set_border_width_all(1)
		cushion.set_corner_radius_all(4)

		draw_style_box(
			cushion,
			Rect2(
				p + Vector2(10 + i * 54, 25),
				Vector2(52, 26)
			)
		)

		draw_line(
			p + Vector2(15 + i * 54, 29),
			p + Vector2(56 + i * 54, 29),
			Color("#C45B65"),
			2
		)

	# Armrests.
	draw_rect(
		Rect2(p + Vector2(0, 14), Vector2(9, 40)),
		WOOD_DARK
	)

	draw_rect(
		Rect2(p + Vector2(171, 14), Vector2(9, 40)),
		WOOD_DARK
	)


# ==================================================
# INDOOR PLANTS
# ==================================================

func _draw_plant(p: Vector2) -> void:
	# Ground shadow.
	draw_set_transform(
		p + Vector2(4, 23),
		0,
		Vector2(1.0, 0.4)
	)

	draw_circle(
		Vector2.ZERO,
		27,
		Color(0, 0, 0, 0.18)
	)

	draw_set_transform(Vector2.ZERO)

	# Ceramic pot.
	draw_colored_polygon(
		PackedVector2Array([
			p + Vector2(-23, 0),
			p + Vector2(23, 0),
			p + Vector2(17, 32),
			p + Vector2(-17, 32)
		]),
		Color("#9A6048")
	)

	draw_rect(
		Rect2(p + Vector2(-17, 5), Vector2(6, 23)),
		Color("#C18467")
	)

	draw_rect(
		Rect2(p + Vector2(-25, -4), Vector2(50, 10)),
		Color("#B7795B")
	)

	draw_rect(
		Rect2(p + Vector2(-20, -2), Vector2(40, 5)),
		Color("#594A38")
	)

	# Plant stems.
	for i in range(7):
		var angle := -2.8 + i * 0.45
		var leaf_pos := p + Vector2(
			cos(angle) * 27,
			sin(angle) * 34 - 12
		)

		draw_line(
			p,
			leaf_pos,
			Color("#3E633D"),
			3
		)

		draw_circle(
			leaf_pos,
			12,
			Color("#416B42")
		)

		draw_circle(
			leaf_pos + Vector2(-3, -3),
			8,
			Color("#6D9255")
		)

	draw_circle(
		p + Vector2(0, -18),
		15,
		Color("#527B47")
	)

	draw_circle(
		p + Vector2(-4, -23),
		9,
		Color("#80A363")
	)


# ==================================================
# DECORATIVE FLOOR EMBLEM
# ==================================================

func _draw_floor_emblem() -> void:
	var center := Vector2(576, 370)

	draw_circle(
		center,
		75,
		Color("#A89C89")
	)

	draw_circle(
		center,
		72,
		Color("#D6C8B1")
	)

	draw_circle(
		center,
		66,
		Color("#BBA98D")
	)

	draw_circle(
		center,
		63,
		Color("#D6C8B1")
	)

	draw_arc(
		center,
		57,
		0,
		TAU,
		64,
		Color("#A28E72"),
		2,
		true
	)

	_center_text(
		"W",
		center + Vector2(0, 20),
		70,
		Color("#9B5960")
	)

	_center_text(
		"EST. 1832",
		center + Vector2(0, 43),
		12,
		Color("#806C53")
	)


# ==================================================
# CAMPUS EXIT
# ==================================================

func _draw_exit() -> void:
	# Entrance mat shadow.
	draw_rect(
		Rect2(475, 579, 202, 69),
		Color(0, 0, 0, 0.18)
	)

	draw_rect(
		Rect2(480, 575, 190, 73),
		SCARLET_DARK
	)

	draw_rect(
		Rect2(486, 581, 178, 67),
		SCARLET
	)

	draw_rect(
		Rect2(492, 587, 166, 53),
		GOLD,
		false,
		2
	)

	_center_text(
		"WABASH",
		Vector2(575, 613),
		22,
		CREAM
	)

	_center_text(
		"COLLEGE",
		Vector2(575, 631),
		12,
		CREAM
	)

	# Exit sign.
	var sign := StyleBoxFlat.new()
	sign.bg_color = NAVY
	sign.border_color = GOLD
	sign.set_border_width_all(1)
	sign.set_corner_radius_all(4)

	draw_style_box(
		sign,
		Rect2(485, 540, 180, 28)
	)

	_center_text(
		"EXIT TO CAMPUS",
		Vector2(575, 559),
		15,
		CREAM
	)


# ==================================================
# CENTERED TEXT HELPER
# ==================================================

func _center_text(
	message: String,
	pos: Vector2,
	font_size: int,
	color: Color
) -> void:
	var font := ThemeDB.fallback_font

	var text_width := font.get_string_size(
		message,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size
	).x

	draw_string(
		font,
		Vector2(pos.x - text_width / 2.0, pos.y),
		message,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)
