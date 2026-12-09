
extends CharacterBody2D

const SPEED = 700.0

const SKIN_COLORS = [
	Color("#f5c9a6"),
	Color("#d99a70"),
	Color("#ad7048"),
	Color("#70452f")
]

const HAIR_COLORS = [
	Color("#211b1a"),
	Color("#68452d"),
	Color("#e4bd62"),
	Color("#a84429")
]

const OUTFIT_COLORS = [
	Color("#327ac2"),
	Color("#d94b45"),
	Color("#30384b"),
	Color("#7255a5")
]

var facing_direction: Vector2 = Vector2.DOWN
var walking: bool = false
var animation_time: float = 0.0


func _ready() -> void:
	# Restore movement when entering a new scene.
	set_physics_process(true)
	velocity = Vector2.ZERO
	walking = false
	animation_time = 0.0
	queue_redraw()


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	velocity = direction * SPEED
	move_and_slide()

	walking = direction.length() > 0.01

	if walking:
		facing_direction = direction
		animation_time += delta * 12.0
	else:
		animation_time = 0.0

	queue_redraw()


func _draw() -> void:
	var skin: Color = SKIN_COLORS[
		clampi(GameState.player_skin_tone, 0, 3)
	]

	var hair: Color = HAIR_COLORS[
		clampi(GameState.player_hair_color, 0, 3)
	]

	var outfit: Color = OUTFIT_COLORS[
		clampi(GameState.player_outfit, 0, 3)
	]

	var hairstyle: int = GameState.player_hairstyle

	var step_offset: float = 0.0

	if walking:
		step_offset = sin(animation_time) * 2.0

	# Shadow
	draw_rect(
		Rect2(-12, 12, 24, 5),
		Color(0, 0, 0, 0.25)
	)

	# Pants
	draw_rect(
		Rect2(-8, 5 + step_offset, 6, 10),
		Color("#303040")
	)
	draw_rect(
		Rect2(2, 5 - step_offset, 6, 10),
		Color("#303040")
	)

	# Shoes
	draw_rect(
		Rect2(-8, 12 + step_offset, 7, 4),
		Color("#181818")
	)
	draw_rect(
		Rect2(2, 12 - step_offset, 7, 4),
		Color("#181818")
	)

	# Arms
	draw_rect(Rect2(-13, -5, 5, 14), skin)
	draw_rect(Rect2(8, -5, 5, 14), skin)

	# Shirt outline
	draw_rect(
		Rect2(-10, -8, 20, 18),
		Color("#20202b")
	)

	# Shirt
	draw_rect(Rect2(-9, -7, 18, 16), outfit)

	# Outfit details
	match GameState.player_outfit:
		0:
			# Casual T-shirt
			draw_rect(
				Rect2(-7, -5, 14, 3),
				outfit.lightened(0.2)
			)

		1:
			# Athletic jersey
			draw_rect(
				Rect2(-2, -7, 4, 16),
				Color("#f4f4f4")
			)
			draw_rect(
				Rect2(-7, -5, 3, 3),
				Color("#ffffff")
			)
			draw_rect(
				Rect2(4, -5, 3, 3),
				Color("#ffffff")
			)

		2:
			# Dark suit, white shirt, black tie
			draw_rect(
				Rect2(-4, -7, 8, 13),
				Color("#f0f0f0")
			)
			draw_rect(
				Rect2(-1, -6, 2, 10),
				Color("#202020")
			)

			# Suit lapels
			draw_rect(
				Rect2(-7, -6, 3, 11),
				Color("#202838")
			)
			draw_rect(
				Rect2(4, -6, 3, 11),
				Color("#202838")
			)

			# Jacket buttons
			draw_rect(
				Rect2(4, 5, 2, 2),
				Color("#d0c8a0")
			)

		3:
			# Hoodie
			draw_rect(
				Rect2(-6, 2, 12, 5),
				outfit.darkened(0.25)
			)
			draw_rect(
				Rect2(-4, -7, 2, 6),
				Color("#eeeeee")
			)
			draw_rect(
				Rect2(2, -7, 2, 6),
				Color("#eeeeee")
			)

	# Neck
	draw_rect(Rect2(-4, -9, 8, 4), skin)

	# Head outline
	draw_rect(
		Rect2(-10, -24, 20, 19),
		skin.darkened(0.25)
	)

	# Face
	draw_rect(Rect2(-9, -23, 18, 17), skin)

	# Face shading
	draw_rect(
		Rect2(-9, -9, 18, 3),
		skin.darkened(0.12)
	)

	# Hair
	match hairstyle:
		0:
			# Short
			draw_rect(Rect2(-9, -25, 18, 6), hair)
			draw_rect(Rect2(-9, -20, 3, 4), hair)

		1:
			# Medium
			draw_rect(Rect2(-10, -26, 20, 8), hair)
			draw_rect(Rect2(-10, -20, 3, 8), hair)
			draw_rect(Rect2(7, -20, 3, 8), hair)

		2:
			# Long
			draw_rect(Rect2(-10, -26, 20, 8), hair)
			draw_rect(Rect2(-11, -20, 4, 19), hair)
			draw_rect(Rect2(7, -20, 4, 19), hair)

		3:
			# Buzz cut
			draw_rect(Rect2(-9, -24, 18, 3), hair)

	# Eyes
	if facing_direction.y >= -0.3:
		draw_rect(
			Rect2(-5, -15, 2, 2),
			Color.BLACK
		)
		draw_rect(
			Rect2(3, -15, 2, 2),
			Color.BLACK
		)

	# Nose
	if facing_direction.y > 0.3:
		draw_rect(
			Rect2(-1, -11, 2, 2),
			skin.darkened(0.2)
		)


func _on_area_2d_body_entered(
	_body: Node2D
) -> void:
	pass


func _on_area_2d_body_exited(
	_body: Node2D
) -> void:
	pass
