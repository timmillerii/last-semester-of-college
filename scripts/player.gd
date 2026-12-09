
extends CharacterBody2D

const SPEED = 250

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
	var outline := Color("#28252C")
	var denim := Color("#35445B")
	var step: float = 0.0
	var bob: float = 0.0

	if walking:
		step = sin(animation_time) * 3.0
		bob = -absf(sin(animation_time)) * 1.5

	# Soft ground shadow
	draw_set_transform(Vector2(0, 16), 0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 14, Color(0, 0, 0, 0.16))
	draw_circle(Vector2.ZERO, 10, Color(0, 0, 0, 0.12))
	draw_set_transform(Vector2(0, bob))

	# Legs and sneakers
	for side in [-1, 1]:
		var lx: float = -8.0 if side == -1 else 2.0
		var ly: float = 4.0 + step * side

		draw_rect(Rect2(lx - 1, ly, 8, 12), outline)
		draw_rect(Rect2(lx, ly, 6, 11), denim)
		draw_rect(Rect2(lx, ly, 2, 10), denim.lightened(0.15))

		draw_rect(Rect2(lx - 2, ly + 10, 10, 5), outline)
		draw_rect(Rect2(lx - 1, ly + 10, 8, 3), Color("#454550"))
		draw_rect(Rect2(lx - 1, ly + 13, 8, 1), Color("#DDD9D0"))

	# Arms and sleeves
	for side in [-1, 1]:
		var ax: float = -14.0 if side == -1 else 9.0
		var ay: float = -6.0 - step * side * 0.5

		draw_rect(Rect2(ax, ay, 5, 14), skin.darkened(0.3))
		draw_rect(Rect2(ax + 1, ay, 3, 12), skin)
		draw_rect(Rect2(ax, ay - 1, 5, 6), outfit.darkened(0.15))
		draw_rect(Rect2(ax + 1, ay + 9, 3, 4), skin.lightened(0.1))

	# Torso silhouette
	draw_rect(Rect2(-8, -10, 16, 2), outline)
	draw_rect(Rect2(-10, -8, 20, 17), outline)
	draw_rect(Rect2(-9, -8, 18, 16), outfit)

	# Clothing highlights and shadows
	draw_rect(Rect2(-8, -7, 3, 14), outfit.lightened(0.17))
	draw_rect(Rect2(6, -7, 3, 14), outfit.darkened(0.22))
	draw_rect(Rect2(-8, 6, 16, 2), outfit.darkened(0.25))

	# Custom outfit details
	match GameState.player_outfit:
		0:
			# Casual T-shirt with chest pocket
			draw_rect(Rect2(3, -4, 4, 4), outfit.darkened(0.2))
			draw_rect(Rect2(3, -4, 4, 1), outfit.lightened(0.25))

		1:
			# Athletic jersey
			draw_rect(Rect2(-8, -7, 2, 13), Color("#F1EDE4"))
			draw_rect(Rect2(6, -7, 2, 13), Color("#F1EDE4"))
			draw_rect(Rect2(-2, -3, 4, 6), Color("#F1EDE4"))

		2:
			# Suit and tie
			draw_rect(Rect2(-4, -8, 8, 14), Color("#F0EEE8"))
			draw_rect(Rect2(-1, -7, 2, 10), Color("#9B2638"))
			draw_line(Vector2(-7, -7), Vector2(-3, 1), outline, 2)
			draw_line(Vector2(7, -7), Vector2(3, 1), outline, 2)
			draw_circle(Vector2(3, 4), 1, Color("#C5B38A"))

		3:
			# Hoodie
			draw_rect(Rect2(-6, 1, 12, 5), outfit.darkened(0.22))
			draw_line(Vector2(-3, -7), Vector2(-3, -1), Color.WHITE, 1)
			draw_line(Vector2(3, -7), Vector2(3, -1), Color.WHITE, 1)

	# Neck and collar
	draw_rect(Rect2(-4, -12, 8, 5), skin.darkened(0.2))
	draw_rect(Rect2(-3, -12, 6, 4), skin)

	# Long hair behind the head
	if hairstyle == 2:
		draw_rect(Rect2(-11, -24, 22, 23), hair.darkened(0.25))
		draw_rect(Rect2(-10, -23, 20, 21), hair)

	# Head silhouette
	draw_rect(Rect2(-7, -27, 14, 2), outline)
	draw_rect(Rect2(-10, -25, 20, 15), outline)
	draw_rect(Rect2(-8, -10, 16, 3), outline)

	# Ears
	draw_rect(Rect2(-12, -20, 3, 6), skin.darkened(0.15))
	draw_rect(Rect2(9, -20, 3, 6), skin.darkened(0.15))

	# Face
	draw_rect(Rect2(-9, -24, 18, 14), skin)
	draw_rect(Rect2(-7, -10, 14, 2), skin)
	draw_rect(Rect2(-8, -23, 3, 11), skin.lightened(0.12))
	draw_rect(Rect2(6, -22, 3, 12), skin.darkened(0.12))
	draw_rect(Rect2(-7, -11, 14, 2), skin.darkened(0.12))

	# Hair styles
	match hairstyle:
		0:
			# Short textured hair
			draw_rect(Rect2(-9, -28, 18, 7), hair)
			draw_rect(Rect2(-10, -25, 4, 7), hair)
			draw_rect(Rect2(5, -26, 5, 5), hair)
			draw_rect(Rect2(-6, -28, 10, 2), hair.lightened(0.22))
			draw_rect(Rect2(-3, -23, 5, 3), hair)

		1:
			# Medium swept hair
			draw_rect(Rect2(-10, -29, 20, 8), hair)
			draw_rect(Rect2(-11, -26, 5, 12), hair)
			draw_rect(Rect2(7, -25, 4, 10), hair)
			draw_rect(Rect2(-5, -27, 13, 3), hair.lightened(0.22))
			draw_rect(Rect2(-6, -22, 9, 3), hair)

		2:
			# Long layered hair
			draw_rect(Rect2(-10, -29, 20, 8), hair)
			draw_rect(Rect2(-11, -25, 4, 22), hair)
			draw_rect(Rect2(7, -25, 4, 22), hair)
			draw_rect(Rect2(-8, -27, 13, 2), hair.lightened(0.2))
			draw_rect(Rect2(-10, -20, 2, 15), hair.lightened(0.15))

		3:
			# Buzz cut
			draw_rect(Rect2(-9, -26, 18, 4), hair)
			draw_rect(Rect2(-8, -26, 14, 1), hair.lightened(0.2))

	# Facial direction
	if facing_direction.y < -0.3:
		# Back of head
		draw_rect(Rect2(-9, -25, 18, 14), hair)
		draw_rect(Rect2(-7, -24, 12, 3), hair.lightened(0.15))
		draw_rect(Rect2(6, -22, 3, 10), hair.darkened(0.15))

	else:
		var face_shift: float = 0.0

		if facing_direction.x > 0.3:
			face_shift = 2.0
		elif facing_direction.x < -0.3:
			face_shift = -2.0

		# Eyebrows
		draw_rect(Rect2(-6 + face_shift, -19, 4, 1), hair.darkened(0.1))
		draw_rect(Rect2(2 + face_shift, -19, 4, 1), hair.darkened(0.1))

		# Eyes
		draw_rect(Rect2(-6 + face_shift, -17, 4, 3), Color("#FFF8EF"))
		draw_rect(Rect2(2 + face_shift, -17, 4, 3), Color("#FFF8EF"))
		draw_rect(Rect2(-4 + face_shift, -17, 2, 3), outline)
		draw_rect(Rect2(3 + face_shift, -17, 2, 3), outline)

		# Nose and mouth
		draw_rect(Rect2(-1 + face_shift, -14, 2, 2), skin.darkened(0.2))
		draw_rect(Rect2(-2 + face_shift, -10, 4, 1), skin.darkened(0.35))

	# Reset drawing transform
	draw_set_transform(Vector2.ZERO)


func _on_area_2d_body_entered(
	_body: Node2D
) -> void:
	pass


func _on_area_2d_body_exited(
	_body: Node2D
) -> void:
	pass
