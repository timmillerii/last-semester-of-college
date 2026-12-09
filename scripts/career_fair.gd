
extends Node2D

# ==================================================
# WEEK 5 - CAREER FAIR
# ==================================================

@onready var player: CharacterBody2D = $Player

const ROOM_SIZE := Vector2(1200, 720)
const SUMMIT_POS := Vector2(330, 265)
const HARBOR_POS := Vector2(865, 265)
const COMPUTER_POS := Vector2(600, 465)
const EXIT_POS := Vector2(600, 655)

const INTERACTION_DISTANCE: float = 110.0

var ui_canvas: CanvasLayer
var info_label: Label
var dialogue_panel: PanelContainer
var dialogue_label: Label
var dialogue_hint: Label

var portfolio_confirmation: ConfirmationDialog

var dialogue_active: bool = false
var dialogue_stage: String = ""
var dialogue_finished: bool = false
var transitioning: bool = false

var current_message: String = ""


# ==================================================
# INITIALIZATION
# ==================================================

func _ready() -> void:
	# The room is drawn in code.
	# Hide the old white background if present.
	var background := get_node_or_null("Background")

	if background != null:
		background.hide()
	
	var old_exit_label := get_node_or_null("Label")

	if old_exit_label != null:
		old_exit_label.hide()

	# Place the player near the entrance.
	player.global_position = Vector2(600, 555)

	_create_ui()
	_create_portfolio_confirmation()

	queue_redraw()

	print("Week 5 Career Fair loaded.")
	if GameState.current_week == 9:
		print("Week 9: Career Services interview loaded.")
		_update_instructions()
		return
	if GameState.current_week != 5:
		_show_message(
			"The Career Fair is scheduled for Week 5."
		)
		return

	if not GameState.week5_carl_introduction_completed:
		_show_message(
			"Talk to Carl in your dorm before "
			+ "attending the Career Fair."
		)
		return

	_update_instructions()


# ==================================================
# DRAW CAREER FAIR ROOM
# ==================================================


func _draw() -> void:
	# Stone tile flooring.
	draw_rect(Rect2(0, 0, 1200, 720), Color("#BEB5A5"))

	for x in range(0, 1200, 80):
		draw_line(Vector2(x, 95), Vector2(x, 720), Color("#A79D8E"), 1)
		draw_line(Vector2(x + 1, 95), Vector2(x + 1, 720), Color("#D1C8B9"), 1)

	for y in range(95, 720, 80):
		draw_line(Vector2(0, y), Vector2(1200, y), Color("#A79D8E"), 1)

	# Walls and trim.
	draw_rect(Rect2(0, 0, 1200, 100), Color("#E8E1D3"))
	draw_rect(Rect2(0, 90, 1200, 12), Color("#654B38"))
	draw_rect(Rect2(0, 102, 1200, 4), Color("#D9BD80"))
	draw_rect(Rect2(0, 0, 24, 720), Color("#654B38"))
	draw_rect(Rect2(1176, 0, 24, 720), Color("#654B38"))
	draw_rect(Rect2(0, 624, 1200, 96), Color("#654B38"))

	# Career Services sign.
	draw_rect(Rect2(375, 16, 450, 64), Color("#654B38"))
	draw_rect(Rect2(381, 22, 438, 52), Color("#912B39"))
	draw_rect(Rect2(387, 28, 426, 40), Color("#D9BD80"), false, 1)
	_write("WABASH CAREER SERVICES", Vector2(423, 55), 22, Color("#F1EEE8"))

	_draw_banner(Vector2(315, 10))
	_draw_banner(Vector2(840, 10))

	# Recruiter booths.
	_draw_booth(
		Vector2(330, 265),
		"SUMMIT TECHNOLOGIES",
		"Software Development",
		Color("#24517B")
	)

	_draw_booth(
		Vector2(865, 265),
		"HARBOR SOLUTIONS",
		"IT & Data Services",
		Color("#327765")
	)

	# Portfolio workstation.
	_draw_portfolio_station()

	# Waiting area.
	_draw_chair(Vector2(225, 455))
	_draw_chair(Vector2(300, 455))
	_draw_chair(Vector2(900, 455))
	_draw_chair(Vector2(975, 455))

	_draw_plant(Vector2(85, 385))
	_draw_plant(Vector2(1100, 385))

	# Entrance rug.
	draw_rect(Rect2(485, 565, 230, 59), Color("#654B38"))
	draw_rect(Rect2(490, 570, 220, 54), Color("#852D3B"))
	draw_rect(Rect2(497, 577, 206, 40), Color("#D9BD80"), false, 2)
	_write("WABASH", Vector2(552, 606), 20, Color("#D9BD80"))

	# Exit doorway.
	draw_rect(Rect2(520, 624, 160, 96), Color("#3D3027"))
	draw_rect(Rect2(530, 624, 140, 96), Color("#B6A18A"))
	draw_rect(Rect2(530, 624, 140, 8), Color("#A17B55"))

	# Objective markers.
	if GameState.current_week == 5:
		if not GameState.week5_summit_completed:
			_draw_marker(SUMMIT_POS + Vector2(0, 38))

		elif not GameState.week5_harbor_completed:
			_draw_marker(HARBOR_POS + Vector2(0, 38))

		elif GameState.week5_career_completed and not GameState.has_main_choice(5):
			_draw_marker(COMPUTER_POS + Vector2(0, 45))

	elif GameState.current_week == 9:
		if not GameState.late_activity_done("career_interview"):
			_draw_marker(SUMMIT_POS + Vector2(0, 38))


func _draw_booth(pos: Vector2, company: String, subtitle: String, color: Color) -> void:
	var x := pos.x - 165
	var y := pos.y - 150

	# Booth backdrop.
	draw_rect(Rect2(x + 7, y + 7, 330, 125), Color(0, 0, 0, 0.18))
	draw_rect(Rect2(x, y, 330, 125), color.darkened(0.35))
	draw_rect(Rect2(x + 7, y + 7, 316, 111), color)
	draw_rect(Rect2(x + 14, y + 14, 302, 42), Color("#F1EEE8"))

	_write(company, Vector2(x + 24, y + 41), 19, color.darkened(0.35))
	_write(subtitle, Vector2(x + 24, y + 78), 16, Color("#F1EEE8"))

	# Recruiter.
	_draw_recruiter(Vector2(pos.x, pos.y - 70), color)

	# Booth counter.
	draw_rect(Rect2(x - 5, pos.y - 35, 350, 53), Color(0, 0, 0, 0.2))
	draw_rect(Rect2(x - 10, pos.y - 42, 350, 53), Color("#654B38"))
	draw_rect(Rect2(x - 5, pos.y - 37, 340, 38), Color("#A17B55"))
	draw_rect(Rect2(x - 5, pos.y - 37, 340, 5), Color("#C5A47D"))

	# Branded tablecloth.
	draw_rect(Rect2(x + 90, pos.y - 13, 150, 24), color)
	draw_rect(Rect2(x + 95, pos.y - 10, 140, 18), Color("#D9BD80"), false, 1)

	# Recruitment brochures.
	for i in range(3):
		var bx := x + 20 + i * 24
		draw_rect(Rect2(bx, pos.y - 30, 18, 22), Color("#F1EEE8"))
		draw_rect(Rect2(bx + 3, pos.y - 27, 12, 4), color)
		draw_line(Vector2(bx + 3, pos.y - 19), Vector2(bx + 15, pos.y - 19), Color("#777777"), 1)

	# Recruiter's laptop.
	_draw_laptop(Vector2(x + 265, pos.y - 35))



func _draw_recruiter(pos: Vector2, accent: Color) -> void:
	var is_summit: bool = accent == Color("#24517B")

	var skin := Color("#D5A27B") if is_summit else Color("#A97650")
	var skin_shadow := skin.darkened(0.22)
	var skin_light := skin.lightened(0.18)
	var hair := Color("#503829") if is_summit else Color("#292321")
	var suit := Color("#354354") if is_summit else Color("#444A43")
	var outline := Color("#25262B")
	var shirt := Color("#F1EEE8")

	# Ground shadow.
	draw_set_transform(pos, 0, Vector2(0.85, 0.85))

	draw_circle(Vector2(0, 39), 19, Color(0, 0, 0, 0.12))

	# Trouser outlines.
	draw_rect(Rect2(-13, 14, 26, 26), outline)
	draw_rect(Rect2(-11, 15, 10, 23), suit.darkened(0.18))
	draw_rect(Rect2(2, 15, 9, 23), suit.darkened(0.18))

	# Shoes.
	draw_rect(Rect2(-13, 37, 12, 6), outline)
	draw_rect(Rect2(2, 37, 12, 6), outline)
	draw_rect(Rect2(-11, 37, 8, 2), Color("#65656A"))
	draw_rect(Rect2(4, 37, 8, 2), Color("#65656A"))

	# Jacket outline.
	draw_rect(Rect2(-19, -10, 38, 31), outline)
	draw_rect(Rect2(-16, -8, 32, 27), suit)

	# Jacket shading.
	draw_rect(Rect2(-16, -8, 5, 25), suit.lightened(0.15))
	draw_rect(Rect2(11, -8, 5, 25), suit.darkened(0.2))
	draw_rect(Rect2(-15, 16, 30, 3), suit.darkened(0.25))

	# White dress shirt.
	draw_rect(Rect2(-7, -8, 14, 23), shirt)

	# Shirt collar.
	draw_rect(Rect2(-8, -9, 6, 5), Color.WHITE)
	draw_rect(Rect2(2, -9, 6, 5), Color.WHITE)

	# Tie.
	draw_rect(Rect2(-3, -5, 6, 5), accent)
	draw_rect(Rect2(-2, 0, 4, 12), accent)
	draw_rect(Rect2(-1, 12, 2, 3), accent)

	# Jacket lapels.
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-15, -8),
			Vector2(-7, -8),
			Vector2(-3, 9),
			Vector2(-11, 3)
		]),
		suit.lightened(0.2)
	)

	draw_colored_polygon(
		PackedVector2Array([
			Vector2(15, -8),
			Vector2(7, -8),
			Vector2(3, 9),
			Vector2(11, 3)
		]),
		suit.lightened(0.2)
	)

	# Arms and sleeves.
	draw_rect(Rect2(-24, -7, 8, 27), outline)
	draw_rect(Rect2(16, -7, 8, 27), outline)
	draw_rect(Rect2(-22, -5, 6, 20), suit)
	draw_rect(Rect2(16, -5, 6, 20), suit)

	# Shirt cuffs.
	draw_rect(Rect2(-22, 13, 6, 4), shirt)
	draw_rect(Rect2(16, 13, 6, 4), shirt)

	# Hands.
	draw_rect(Rect2(-22, 17, 6, 7), skin_shadow)
	draw_rect(Rect2(16, 17, 6, 7), skin_shadow)
	draw_rect(Rect2(-21, 17, 4, 5), skin)
	draw_rect(Rect2(17, 17, 4, 5), skin)

	# Name badge.
	draw_rect(Rect2(8, 1, 7, 5), Color("#D9BD80"))
	draw_rect(Rect2(9, 2, 5, 1), Color("#F1EEE8"))

	# Neck.
	draw_rect(Rect2(-5, -15, 10, 8), skin_shadow)

	# Head outline.
	draw_rect(Rect2(-15, -39, 30, 29), outline)

	# Ears.
	draw_rect(Rect2(-17, -28, 4, 9), skin_shadow)
	draw_rect(Rect2(13, -28, 4, 9), skin_shadow)

	# Face.
	draw_rect(Rect2(-13, -36, 26, 24), skin)
	draw_rect(Rect2(-11, -34, 5, 19), skin_light)
	draw_rect(Rect2(10, -34, 3, 22), skin_shadow)
	draw_rect(Rect2(-10, -14, 20, 2), skin_shadow)

	# Detailed hair.
	draw_rect(Rect2(-15, -41, 30, 9), hair)
	draw_rect(Rect2(-12, -44, 24, 5), hair)
	draw_rect(Rect2(-15, -35, 5, 12), hair)
	draw_rect(Rect2(10, -35, 5, 10), hair)

	draw_rect(Rect2(-10, -42, 17, 3), hair.lightened(0.18))
	draw_rect(Rect2(-8, -33, 12, 3), hair)

	# Eyebrows.
	draw_rect(Rect2(-9, -29, 6, 2), hair)
	draw_rect(Rect2(3, -29, 6, 2), hair)

	# Eyes.
	draw_rect(Rect2(-8, -25, 5, 4), shirt)
	draw_rect(Rect2(3, -25, 5, 4), shirt)
	draw_rect(Rect2(-6, -25, 3, 4), outline)
	draw_rect(Rect2(4, -25, 3, 4), outline)

	# Nose and mouth.
	draw_rect(Rect2(-1, -23, 3, 5), skin_shadow)
	draw_rect(Rect2(-4, -16, 8, 2), skin_shadow)

	# Harbor recruiter wears glasses.
	if not is_summit:
		draw_rect(Rect2(-10, -27, 10, 8), outline, false, 2)
		draw_rect(Rect2(1, -27, 10, 8), outline, false, 2)
		draw_line(Vector2(-1, -24), Vector2(2, -24), outline, 2)

	# Reset drawing transform.
	draw_set_transform(Vector2.ZERO)

func _draw_portfolio_station() -> void:
	draw_rect(Rect2(466, 411, 280, 100), Color(0, 0, 0, 0.18))
	draw_rect(Rect2(460, 405, 280, 100), Color("#654B38"))
	draw_rect(Rect2(468, 413, 264, 84), Color("#A17B55"))
	draw_rect(Rect2(473, 418, 254, 74), Color("#B99369"))

	# Wood grain.
	for i in range(5):
		draw_line(
			Vector2(480, 425 + i * 13),
			Vector2(720, 425 + i * 13),
			Color("#A17B55"),
			1
		)

	_draw_laptop(Vector2(566, 425))

	# Notebook.
	draw_rect(Rect2(485, 432, 48, 35), Color("#654B38"))
	draw_rect(Rect2(488, 435, 42, 29), Color("#F1EEE8"))

	for i in range(4):
		draw_line(Vector2(493, 440 + i * 6), Vector2(525, 440 + i * 6), Color("#B0A99B"), 1)

	# Coffee mug.
	draw_circle(Vector2(690, 447), 10, Color("#F1EEE8"))
	draw_circle(Vector2(690, 447), 7, Color("#594838"))
	draw_arc(Vector2(701, 447), 5, -PI / 2, PI / 2, 10, Color("#F1EEE8"), 3)

	# Station nameplate.
	draw_rect(Rect2(510, 382, 180, 24), Color("#202A35"))
	draw_rect(Rect2(513, 385, 174, 18), Color("#D9BD80"), false, 1)
	_write("PORTFOLIO STATION", Vector2(524, 399), 14, Color("#D9BD80"))

	_draw_chair(Vector2(600, 530))


func _draw_laptop(pos: Vector2) -> void:
	draw_rect(Rect2(pos, Vector2(68, 40)), Color("#202A35"))
	draw_rect(Rect2(pos + Vector2(4, 4), Vector2(60, 31)), Color("#29485B"))

	for i in range(4):
		draw_line(
			pos + Vector2(9, 9 + i * 6),
			pos + Vector2(49 - i * 3, 9 + i * 6),
			Color("#86B5C9"),
			1
		)

	draw_rect(Rect2(pos + Vector2(-4, 40), Vector2(76, 16)), Color("#84919D"))

	for row in range(2):
		for col in range(10):
			draw_rect(
				Rect2(pos + Vector2(3 + col * 6, 43 + row * 5), Vector2(4, 3)),
				Color("#303945")
			)


func _draw_chair(pos: Vector2) -> void:
	draw_rect(Rect2(pos - Vector2(24, 18), Vector2(48, 44)), Color(0, 0, 0, 0.15))
	draw_rect(Rect2(pos - Vector2(24, 22), Vector2(44, 42)), Color("#654B38"))
	draw_rect(Rect2(pos - Vector2(20, 18), Vector2(36, 30)), Color("#536574"))
	draw_rect(Rect2(pos - Vector2(16, 14), Vector2(28, 22)), Color("#718392"))
	draw_rect(Rect2(pos - Vector2(24, 25), Vector2(44, 9)), Color("#303945"))


func _draw_banner(pos: Vector2) -> void:
	draw_rect(Rect2(pos, Vector2(48, 58)), Color("#A32939"))

	draw_colored_polygon(
		PackedVector2Array([
			pos + Vector2(0, 58),
			pos + Vector2(48, 58),
			pos + Vector2(24, 72)
		]),
		Color("#A32939")
	)

	draw_rect(Rect2(pos - Vector2(4, 3), Vector2(56, 4)), Color("#D9BD80"))
	_write("W", pos + Vector2(11, 39), 30, Color("#F1EEE8"))


func _draw_plant(pos: Vector2) -> void:
	draw_rect(Rect2(pos - Vector2(17, 0), Vector2(34, 34)), Color("#93694D"))
	draw_rect(Rect2(pos - Vector2(20, 3), Vector2(40, 8)), Color("#B48B69"))

	draw_circle(pos + Vector2(0, -23), 24, Color("#416C4B"))
	draw_circle(pos + Vector2(-15, -27), 15, Color("#648C5B"))
	draw_circle(pos + Vector2(12, -34), 17, Color("#769B65"))
	draw_circle(pos + Vector2(0, -43), 13, Color("#8CAA73"))


func _draw_marker(pos: Vector2) -> void:
	draw_circle(pos, 14, Color(0, 0, 0, 0.18))
	draw_circle(pos, 10, Color("#D9BD80"))
	draw_circle(pos, 5, Color("#FFF0B3"))


func _write(message: String, pos: Vector2, font_size: int, color: Color) -> void:
	draw_string(
		ThemeDB.fallback_font,
		pos,
		message,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		color
	)





# ==================================================
# UI
# ==================================================

func _create_ui() -> void:
	ui_canvas = CanvasLayer.new()
	ui_canvas.layer = 30
	add_child(ui_canvas)

	var viewport_size := get_viewport().get_visible_rect().size

	# Modern instruction panel.
	var info_panel := PanelContainer.new()
	info_panel.position = Vector2(20, viewport_size.y - 125)
	info_panel.custom_minimum_size = Vector2(500, 0)
	info_panel.add_theme_stylebox_override(
		"panel",
		_career_panel_style()
	)
	ui_canvas.add_child(info_panel)

	info_label = Label.new()
	info_label.custom_minimum_size = Vector2(465, 0)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.add_theme_font_size_override("font_size", 16)
	info_label.add_theme_color_override(
		"font_color",
		Color("#F1EEE8")
	)
	info_panel.add_child(info_label)

	info_label.resized.connect(
		func():
			info_panel.visible = not info_label.text.is_empty()
	)

	# Main recruiter dialogue panel.
	dialogue_panel = PanelContainer.new()
	dialogue_panel.custom_minimum_size = Vector2(800, 0)
	dialogue_panel.add_theme_stylebox_override(
		"panel",
		_career_panel_style()
	)
	ui_canvas.add_child(dialogue_panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	dialogue_panel.add_child(content)

	var heading := Label.new()
	heading.text = "CAREER SERVICES"
	heading.add_theme_font_size_override("font_size", 19)
	heading.add_theme_color_override(
		"font_color",
		Color("#D9BD80")
	)
	content.add_child(heading)

	content.add_child(HSeparator.new())

	dialogue_label = Label.new()
	dialogue_label.custom_minimum_size = Vector2(760, 0)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_font_size_override("font_size", 17)
	dialogue_label.add_theme_color_override(
		"font_color",
		Color("#F1EEE8")
	)
	dialogue_label.add_theme_constant_override("line_spacing", 4)
	content.add_child(dialogue_label)

	content.add_child(HSeparator.new())

	dialogue_hint = Label.new()
	dialogue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dialogue_hint.add_theme_font_size_override("font_size", 13)
	dialogue_hint.add_theme_color_override(
		"font_color",
		Color("#BCC2CC")
	)
	content.add_child(dialogue_hint)

	dialogue_panel.resized.connect(_position_career_dialogue)

	dialogue_panel.hide()


func _position_career_dialogue() -> void:
	var viewport_size := get_viewport().get_visible_rect().size

	dialogue_panel.position = Vector2(
		(viewport_size.x - dialogue_panel.size.x) / 2.0,
		maxf(
			12.0,
			viewport_size.y - dialogue_panel.size.y - 18.0
		)
	)


func _career_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()

	style.bg_color = Color("#181C24")
	style.border_color = Color("#D9BD80")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)

	style.shadow_color = Color(0, 0, 0, 0.4)
	style.shadow_size = 8
	style.shadow_offset = Vector2(3, 5)

	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 14

	return style


func _career_button_style(
	background: Color,
	border: Color
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()

	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)

	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10

	return style


func _create_portfolio_confirmation() -> void:
	portfolio_confirmation = ConfirmationDialog.new()

	portfolio_confirmation.title = "WEEK 5 | MAIN DECISION"
	portfolio_confirmation.ok_button_text = "Improve Portfolio"
	portfolio_confirmation.cancel_button_text = "Not Yet"

	portfolio_confirmation.min_size = Vector2i(680, 340)

	portfolio_confirmation.dialog_text = (
		"Improve your portfolio at Career Services?\n\n"
		+ "Career Chance: +8\n"
		+ "Stress: +5\n\n"
		+ "IMPORTANT: This is your ONE main "
		+ "activity for Week 5.\n\n"
		+ "Choosing portfolio work LOCKS "
		+ "CS project work at Lilly Library "
		+ "for the rest of this week.\n\n"
		+ "Choose Not Yet to keep both "
		+ "options available."
	)

	var popup_theme := Theme.new()

	popup_theme.default_font_size = 17

	popup_theme.set_stylebox(
		"panel",
		"AcceptDialog",
		_career_panel_style()
	)

	popup_theme.set_stylebox(
		"embedded_border",
		"Window",
		_career_panel_style()
	)

	popup_theme.set_color(
		"title_color",
		"Window",
		Color("#D9BD80")
	)

	popup_theme.set_color(
		"font_color",
		"Label",
		Color("#F1EEE8")
	)

	popup_theme.set_color(
		"font_color",
		"Button",
		Color("#F1EEE8")
	)

	popup_theme.set_stylebox(
		"normal",
		"Button",
		_career_button_style(
			Color("#292F3A"),
			Color("#55515A")
		)
	)

	popup_theme.set_stylebox(
		"hover",
		"Button",
		_career_button_style(
			Color("#3B4350"),
			Color("#D9BD80")
		)
	)

	popup_theme.set_stylebox(
		"pressed",
		"Button",
		_career_button_style(
			Color("#454D59"),
			Color("#D9BD80")
		)
	)

	portfolio_confirmation.theme = popup_theme

	portfolio_confirmation.confirmed.connect(
		_confirm_portfolio
	)

	ui_canvas.add_child(portfolio_confirmation)

func _show_message(message: String) -> void:
	info_label.text = message


func _open_dialogue(
	stage: String,
	message: String,
	hint: String
) -> void:
	dialogue_active = true
	dialogue_finished = false
	dialogue_stage = stage

	player.velocity = Vector2.ZERO
	player.set_physics_process(false)

	dialogue_label.text = message
	dialogue_hint.text = hint

	dialogue_panel.show()

	dialogue_panel.reset_size()
	_position_career_dialogue()

	info_label.text = ""


func _close_dialogue() -> void:
	dialogue_active = false
	dialogue_finished = false
	dialogue_stage = ""

	dialogue_panel.hide()

	player.velocity = Vector2.ZERO
	player.set_physics_process(true)

	_update_instructions()


# ==================================================
# MAIN INPUT
# ==================================================

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	if transitioning:
		return

	if portfolio_confirmation.visible:
		return

	if dialogue_active:
		if dialogue_finished:
			if event.keycode in [
				KEY_SPACE,
				KEY_ENTER,
				KEY_KP_ENTER
			]:
				_close_dialogue()
				get_viewport().set_input_as_handled()
			return

		if event.keycode in [
			KEY_1,
			KEY_KP_1,
			KEY_2,
			KEY_KP_2,
			KEY_3,
			KEY_KP_3
		]:
			var choice: int = 0

			match event.keycode:
				KEY_1, KEY_KP_1:
					choice = 1
				KEY_2, KEY_KP_2:
					choice = 2
				KEY_3, KEY_KP_3:
					choice = 3

			_handle_dialogue_choice(choice)
			get_viewport().set_input_as_handled()

		return

	if event.keycode != KEY_E:
		return

	get_viewport().set_input_as_handled()

	if _near_exit():
		_exit_career_fair()
		return
	# Week 9 uses this room for the career interview.
	if GameState.current_week == 9:
		_interact_week9_interview()
		return
	if GameState.current_week != 5:
		_show_message(
			"The Career Fair is only available "
			+ "during Week 5."
		)
		return

	if not GameState.week5_carl_introduction_completed:
		_show_message(
			"Talk to Carl in your dorm first."
		)
		return

	# Summit must happen first.
	if _near_summit():
		_interact_summit()
		return

	# Harbor must happen second.
	if _near_harbor():
		_interact_harbor()
		return

	# Portfolio is available after the fair.
	if _near_computer():
		_interact_portfolio()
		return


# ==================================================
# POSITION HELPERS
# ==================================================

func _near_position(
	target: Vector2
) -> bool:
	return (
		player.global_position.distance_to(target)
		<= INTERACTION_DISTANCE
	)


func _near_summit() -> bool:
	return _near_position(SUMMIT_POS)


func _near_harbor() -> bool:
	return _near_position(HARBOR_POS)


func _near_computer() -> bool:
	return _near_position(COMPUTER_POS)


func _near_exit() -> bool:
	return _near_position(EXIT_POS)


# ==================================================
# SUMMIT TECHNOLOGIES
# ==================================================

func _interact_summit() -> void:
	if GameState.week5_summit_completed:
		_show_message(
			"You already spoke with the "
			+ "Summit Technologies recruiter."
		)
		return

	_open_dialogue(
		"summit",
		"SUMMIT TECHNOLOGIES\n\n"
		+ "Recruiter: Hey! We're looking for "
		+ "students interested in software "
		+ "development.\n\n"
		+ "Recruiter: Tell me a little about "
		+ "yourself.\n\n"
		+ "[1] Talk about your CS project.\n"
		+ "[2] Emphasize your willingness to learn.\n"
		+ "[3] Admit you haven't prepared much.",
		"Press 1, 2, or 3"
	)


func _complete_summit(choice: int) -> void:
	if not GameState.complete_week5_summit(choice):
		_close_dialogue()
		return

	match choice:
		1:
			dialogue_label.text = (
				"You explain your semester-long "
				+ "CS project and the programming "
				+ "challenges you've been solving.\n\n"
				+ "Recruiter: That's exactly the "
				+ "kind of experience we like "
				+ "hearing about.\n\n"
				+ "Career Chance +5."
			)

		2:
			dialogue_label.text = (
				"You explain that you're eager "
				+ "to learn new technologies "
				+ "and grow as a developer.\n\n"
				+ "Recruiter: That's a great attitude. "
				+ "We value people who keep learning.\n\n"
				+ "Career Chance +3. Stress -2."
			)

		3:
			dialogue_label.text = (
				"You admit that you haven't "
				+ "prepared much for the fair.\n\n"
				+ "Recruiter: I appreciate the "
				+ "honesty. Preparation really "
				+ "matters in this industry.\n\n"
				+ "Career Chance -2. Stress +2."
			)

	dialogue_finished = true
	dialogue_hint.text = (
		"Press SPACE or ENTER to continue"
	)

	queue_redraw()


# ==================================================
# HARBOR SOLUTIONS
# ==================================================

func _interact_harbor() -> void:
	if not GameState.week5_summit_completed:
		_show_message(
			"Speak with Summit Technologies first."
		)
		return

	if GameState.week5_harbor_completed:
		_show_message(
			"You already spoke with the "
			+ "Harbor Solutions recruiter."
		)
		return

	_open_dialogue(
		"harbor",
		"HARBOR SOLUTIONS\n\n"
		+ "Recruiter: Welcome! We work with "
		+ "IT systems, data, and business clients.\n\n"
		+ "Recruiter: What would make you "
		+ "a good fit for our team?\n\n"
		+ "[1] Describe teamwork and communication.\n"
		+ "[2] Emphasize technical problem-solving.\n"
		+ "[3] Say you're mainly interested in salary.",
		"Press 1, 2, or 3"
	)


func _complete_harbor(choice: int) -> void:
	if not GameState.complete_week5_harbor(choice):
		_close_dialogue()
		return

	match choice:
		1:
			dialogue_label.text = (
				"You explain how you've worked "
				+ "with classmates and communicated "
				+ "through difficult projects.\n\n"
				+ "Recruiter: Communication is huge "
				+ "in our work. Good answer.\n\n"
				+ "Career Chance +5. Social Life +2."
			)

		2:
			dialogue_label.text = (
				"You discuss your programming "
				+ "experience and how you approach "
				+ "technical problems.\n\n"
				+ "Recruiter: We need people who "
				+ "can think through problems "
				+ "like that.\n\n"
				+ "Career Chance +4."
			)

		3:
			dialogue_label.text = (
				"You explain that the salary "
				+ "is your biggest interest.\n\n"
				+ "Recruiter: Compensation matters, "
				+ "but we'd also like to hear "
				+ "what motivates you about the work.\n\n"
				+ "Career Chance -3."
			)

	# Both conversations are now complete.
	if (
		GameState.week5_summit_completed
		and GameState.week5_harbor_completed
	):
		GameState.complete_week5_fair()

	dialogue_finished = true
	dialogue_hint.text = (
		"Press SPACE or ENTER to continue"
	)

	queue_redraw()


# ==================================================
# DIALOGUE CHOICE HANDLING
# ==================================================

func _handle_dialogue_choice(choice: int) -> void:
	if choice < 1 or choice > 3:
		return

	if dialogue_finished:
		return

	match dialogue_stage:
		"summit":
			_complete_summit(choice)

		"harbor":
			_complete_harbor(choice)
		"week9_interview":
			_complete_week9_interview(choice)

# ==================================================
# PORTFOLIO MAIN ACTIVITY
# ==================================================

func _interact_portfolio() -> void:
	if not GameState.week5_career_completed:
		_show_message(
			"Finish speaking with both "
			+ "recruiters before using "
			+ "the portfolio computer."
		)
		return

	if GameState.has_main_choice(5):
		var choice: String = (
			GameState.get_main_choice(5)
		)

		if choice == "portfolio":
			_show_message(
				"You already improved your "
				+ "portfolio this week. "
				+ "Return to your dorm."
			)
		else:
			_show_message(
				"You chose CS project work "
				+ "at Lilly Library. "
				+ "Portfolio work is locked "
				+ "for Week 5."
			)
		return

	if not GameState.can_choose_main_activity(
		"portfolio"
	):
		_show_message(
			"Portfolio work is not available."
		)
		return

	portfolio_confirmation.popup_centered()


func _confirm_portfolio() -> void:
	if GameState.current_week != 5:
		return

	if not GameState.week5_career_completed:
		return

	if GameState.has_main_choice(5):
		_update_instructions()
		return

	if not GameState.complete_week5_portfolio():
		_show_message(
			"Unable to complete portfolio work."
		)
		return

	_show_message(
		"WEEK 5 MAIN ACTIVITY COMPLETE!\n\n"
		+ "Career Chance +8. Stress +5.\n"
		+ "CS project work is now locked "
		+ "for Week 5.\n\n"
		+ "Return to your dorm and sleep "
		+ "to begin Week 6."
	)

	queue_redraw()


# ==================================================
# INSTRUCTIONS
# ==================================================

func _process(_delta: float) -> void:
	if dialogue_active:
		return

	if portfolio_confirmation.visible:
		return

	_update_instructions()


func _update_instructions() -> void:
	if transitioning:
		return

	if _near_exit():
		_show_message(
			"Press E to exit Career Services."
		)
		return
	if GameState.current_week == 9:
		_show_week9_interview_instructions()
		return
	if GameState.current_week != 5:
		_show_message(
			"The Career Fair is scheduled for Week 5."
		)
		return

	if not GameState.week5_carl_introduction_completed:
		_show_message(
			"Talk to Carl in your dorm before "
			+ "attending the Career Fair."
		)
		return

	if not GameState.week5_summit_completed:
		if _near_summit():
			_show_message(
				"SUMMIT TECHNOLOGIES\n"
				+ "Press E to speak with the recruiter."
			)
		else:
			_show_message(
				"CAREER FAIR\n"
				+ "Find the Summit Technologies booth "
				+ "and speak with its recruiter first."
			)
		return

	if not GameState.week5_harbor_completed:
		if _near_harbor():
			_show_message(
				"HARBOR SOLUTIONS\n"
				+ "Press E to speak with the recruiter."
			)
		else:
			_show_message(
				"Summit conversation complete.\n"
				+ "Now find the Harbor Solutions booth."
			)
		return

	if not GameState.week5_career_completed:
		_show_message(
			"Finish the Career Fair conversations."
		)
		return

	if not GameState.has_main_choice(5):
		if _near_computer():
			_show_message(
				"WEEK 5 MAIN DECISION\n"
				+ "Press E to improve your portfolio "
				+ "(Career +8, Stress +5).\n"
				+ "This locks CS project work. "
				+ "You can cancel before confirming."
			)
		else:
			_show_message(
				"CAREER FAIR COMPLETE!\n"
				+ "Choose ONE Week 5 main activity:\n"
				+ "Portfolio at this room's computer "
				+ "OR CS project work at Lilly Library."
			)
		return

	if GameState.get_main_choice(5) == "portfolio":
		_show_message(
			"WEEK 5 COMPLETE\n"
			+ "Portfolio improved. "
			+ "Library project work is locked.\n"
			+ "Return to your dorm and sleep."
		)
	else:
		_show_message(
			"WEEK 5 COMPLETE\n"
			+ "CS project work completed. "
			+ "Portfolio work is locked.\n"
			+ "Return to your dorm and sleep."
		)


# ==================================================
# EXIT
# ==================================================

func _exit_career_fair() -> void:
	if transitioning:
		return

	# Allow returning to campus after both
	# recruiter conversations, even if the
	# player has not yet chosen an activity.
	#
	# This is necessary because the library
	# is the alternative main activity.

	if GameState.current_week == 5:
		if not GameState.week5_career_completed:
			_show_message(
				"Speak with both recruiters "
				+ "before leaving the Career Fair."
			)
			return

	transitioning = true

	GameState.campus_spawn_location = "career_fair"

	get_tree().call_deferred(
		"change_scene_to_file",
		"res://scenes/campus.tscn"
	)

# ==================================================
# WEEK 9 - SUMMIT TECHNOLOGIES INTERVIEW
# ==================================================

func _interact_week9_interview() -> void:
	if GameState.late_activity_done(
		"career_interview"
	):
		_show_message(
			"Your Week 9 career interview "
			+ "is already complete."
		)
		return

	if not GameState.late_activity_done(
		"interview_preparation"
	):
		_show_message(
			"Prepare for your interview at "
			+ "Lilly Library before coming here."
		)
		return

	if not _near_summit():
		_show_message(
			"Find the Summit Technologies booth "
			+ "and press E to begin your interview."
		)
		return

	_open_dialogue(
		"week9_interview",
		"SUMMIT TECHNOLOGIES - FINAL INTERVIEW\n\n"
		+ "Interviewer: We've reviewed your "
		+ "technical challenge and your "
		+ "application.\n\n"
		+ "Interviewer: How would you approach "
		+ "joining our development team?\n\n"
		+ "[1] Confidently explain your skills "
		+ "and technical experience.\n"
		+ "[2] Emphasize teamwork, adaptability, "
		+ "and your willingness to learn.\n"
		+ "[3] Prioritize your college project "
		+ "and withdraw from the interview.",
		"Press 1, 2, or 3"
	)


func _complete_week9_interview(choice: int) -> void:
	if not GameState.complete_late_activity(
		"career_interview"
	):
		_close_dialogue()
		return

	if not GameState.complete_late_event(choice):
		dialogue_label.text = (
			"Your interview could not be completed. "
			+ "Check your remaining objectives."
		)
		dialogue_finished = true
		dialogue_hint.text = (
			"Press SPACE or ENTER to continue"
		)
		return

	match choice:
		1:
			dialogue_label.text = (
				"You confidently explain your "
				+ "technical challenge, CS project, "
				+ "and problem-solving experience.\n\n"
				+ "Career Chance +10. Stress +5."
			)

		2:
			dialogue_label.text = (
				"You discuss how you collaborate "
				+ "with others and adapt when "
				+ "learning unfamiliar technology.\n\n"
				+ "Career Chance +4."
			)

		3:
			dialogue_label.text = (
				"You explain that finishing "
				+ "your college project is "
				+ "your immediate priority.\n\n"
				+ "CS Project +15%. Stress +3."
			)

	if GameState.job_offer_received:
		dialogue_label.text += (
			"\n\nCongratulations! Summit Technologies "
			+ "has offered you a position."
		)
	elif GameState.hiring_interview_attended:
		dialogue_label.text += (
			"\n\nSummit will follow up with "
			+ "its hiring decision."
		)

	dialogue_finished = true
	dialogue_hint.text = (
		"Press SPACE or ENTER to continue"
	)

	queue_redraw()


func _show_week9_interview_instructions() -> void:
	if GameState.late_activity_done(
		"career_interview"
	):
		_show_message(
			"WEEK 9 COMPLETE\n"
			+ "Your career interview is finished.\n"
			+ "Return to your dorm and sleep."
		)
		return

	if not GameState.late_activity_done(
		"interview_preparation"
	):
		_show_message(
			"WEEK 9 - INTERVIEW PREPARATION\n"
			+ "Visit Lilly Library and prepare "
			+ "for your interview first."
		)
		return

	if _near_summit():
		_show_message(
			"WEEK 9 - SUMMIT INTERVIEW\n"
			+ "Press E to begin your interview.\n"
			+ "Your choices will affect "
			+ "your career outcome."
		)
	else:
		_show_message(
			"WEEK 9 - CAREER INTERVIEW\n"
			+ "Walk to the Summit Technologies "
			+ "booth and press E."
		)
