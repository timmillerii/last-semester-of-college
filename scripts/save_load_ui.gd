extends CanvasLayer

var menu_panel: PanelContainer
var status_label: Label
var load_button: Button
var load_confirmation: ConfirmationDialog
var save_confirmation: ConfirmationDialog
var message_timer: Timer


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

	_build_ui()
	_build_confirmations()

	message_timer = Timer.new()
	message_timer.wait_time = 4.0
	message_timer.one_shot = true
	message_timer.timeout.connect(_clear_status)
	add_child(message_timer)


func _build_ui() -> void:
	menu_panel = PanelContainer.new()
	menu_panel.custom_minimum_size = Vector2(205, 0)

	add_child(menu_panel)

	menu_panel.set_anchors_and_offsets_preset(
		Control.PRESET_BOTTOM_RIGHT
	)

	menu_panel.offset_left = -225
	menu_panel.offset_right = -15
	menu_panel.offset_top = -155
	menu_panel.offset_bottom = -15

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#181C24")
	panel_style.border_color = Color("#D9BD80")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(9)

	panel_style.content_margin_left = 12
	panel_style.content_margin_right = 12
	panel_style.content_margin_top = 10
	panel_style.content_margin_bottom = 10

	menu_panel.add_theme_stylebox_override(
		"panel", panel_style
	)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 7)
	menu_panel.add_child(content)

	var heading := Label.new()
	heading.text = "GAME PROGRESS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 13)
	heading.add_theme_color_override(
		"font_color", Color("#D9BD80")
	)
	content.add_child(heading)

	var save_button := Button.new()
	save_button.text = "Save Game   [F5]"
	_style_button(save_button)
	save_button.pressed.connect(_request_save)
	content.add_child(save_button)

	load_button = Button.new()
	load_button.text = "Load Game   [F9]"
	_style_button(load_button)
	load_button.pressed.connect(_request_load)
	content.add_child(load_button)

	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(status_label)


func _style_button(button: Button) -> void:
	button.custom_minimum_size = Vector2(0, 32)
	button.focus_mode = Control.FOCUS_NONE

	button.add_theme_font_size_override("font_size", 14)

	button.add_theme_color_override(
		"font_color", Color("#F1EEE8")
	)

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#292E38")
	normal.border_color = Color("#55515A")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#39414D")
	hover.border_color = Color("#D9BD80")

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#454D59")

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)


func _build_confirmations() -> void:
	save_confirmation = ConfirmationDialog.new()
	save_confirmation.title = "Overwrite Save?"
	save_confirmation.dialog_text = (
		"Saving will replace your previous saved game.\n\n"
		+ "Do you want to continue?"
	)

	save_confirmation.ok_button_text = "Save Game"
	save_confirmation.cancel_button_text = "Cancel"
	save_confirmation.min_size = Vector2i(450, 180)
	save_confirmation.confirmed.connect(_save_game)
	add_child(save_confirmation)

	load_confirmation = ConfirmationDialog.new()
	load_confirmation.title = "Load Saved Game?"
	load_confirmation.dialog_text = (
		"Your current unsaved progress will be lost.\n\n"
		+ "You will resume from your saved semester progress."
	)

	load_confirmation.ok_button_text = "Load Game"
	load_confirmation.cancel_button_text = "Cancel"
	load_confirmation.min_size = Vector2i(450, 180)
	load_confirmation.confirmed.connect(_load_game)
	add_child(load_confirmation)


func _process(_delta: float) -> void:
	var scene := get_tree().current_scene

	if scene == null:
		menu_panel.hide()
		return

	var scene_path := scene.scene_file_path

	# Only allow checkpoint saving on campus
	# or after completing the semester.
	var allowed := (
		scene_path == "res://scenes/campus.tscn"
		or scene_path == "res://scenes/ending_screen.tscn"
	)

	menu_panel.visible = allowed
	load_button.disabled = not GameState.has_saved_game()


func _input(event: InputEvent) -> void:
	if not is_instance_valid(menu_panel):
		return

	if not menu_panel.visible:
		return

	if save_confirmation.visible or load_confirmation.visible:
		return

	if event is InputEventKey:
		if not event.pressed or event.echo:
			return

		if event.keycode == KEY_F5:
			_request_save()
			get_viewport().set_input_as_handled()

		elif event.keycode == KEY_F9:
			_request_load()
			get_viewport().set_input_as_handled()


func _request_save() -> void:
	if GameState.has_saved_game():
		save_confirmation.popup_centered()
	else:
		_save_game()


func _request_load() -> void:
	if not GameState.has_saved_game():
		_show_status("No saved game found.", false)
		return

	load_confirmation.popup_centered()


func _save_game() -> void:
	if GameState.save_game():
		_show_status("Game saved!", true)
	else:
		_show_status("Save failed.", false)


func _load_game() -> void:
	if GameState.load_game():
		_show_status("Game loaded!", true)
	else:
		_show_status("Load failed.", false)


func _show_status(message: String, success: bool) -> void:
	status_label.text = message

	if success:
		status_label.add_theme_color_override(
			"font_color", Color("#77B78B")
		)
	else:
		status_label.add_theme_color_override(
			"font_color", Color("#D76B6B")
		)

	message_timer.start()


func _clear_status() -> void:
	status_label.text = ""
