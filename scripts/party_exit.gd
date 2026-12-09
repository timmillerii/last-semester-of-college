
extends Area2D

var exiting: bool = false
var notice_canvas: CanvasLayer
var notice_label: Label
var notice_timer: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)

	notice_canvas = CanvasLayer.new()
	notice_canvas.layer = 40
	add_child(notice_canvas)

	notice_label = Label.new()
	notice_label.position = Vector2(210, 390)
	notice_label.add_theme_font_size_override("font_size", 22)
	notice_label.add_theme_color_override(
		"font_color",
		Color.WHITE
	)
	notice_label.add_theme_color_override(
		"font_shadow_color",
		Color.BLACK
	)
	notice_canvas.add_child(notice_label)
	notice_label.hide()


func _process(delta: float) -> void:
	if notice_timer > 0:
		notice_timer -= delta

		if notice_timer <= 0:
			notice_label.hide()


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player" or exiting:
		return

	if not GameState.week1_party_completed:
		_show_notice(
			"You're not finished yet! Talk to guests and meet Brooke."
		)
		return

	exiting = true
	GameState.campus_spawn_location = "sigma_chi"

	get_tree().call_deferred(
		"change_scene_to_file",
		"res://scenes/campus.tscn"
	)


func _show_notice(message: String) -> void:
	notice_label.text = message
	notice_label.show()
	notice_timer = 3.0
