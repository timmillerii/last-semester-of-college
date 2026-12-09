
extends Node

# Add as a child of Dorm via dorm.gd. No new scene or building required.
var canvas: CanvasLayer
var panel: PanelContainer
var story: Label
var hint: Label
var active: bool = false
var shown_week: int = -1
var result_mode: bool = false

func _ready() -> void:
	canvas = CanvasLayer.new()
	canvas.layer = 80
	add_child(canvas)
	panel = PanelContainer.new()
	panel.position = Vector2(145, 265)
	panel.custom_minimum_size = Vector2(860, 360)
	canvas.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	panel.add_child(content)
	var title := Label.new()
	title.text = "LAST SEMESTER OF COLLEGE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	content.add_child(title)
	story = Label.new()
	story.custom_minimum_size = Vector2(815, 245)
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.add_theme_font_size_override("font_size", 20)
	content.add_child(story)
	hint = Label.new()
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 17)
	content.add_child(hint)
	panel.hide()
	call_deferred("_maybe_show")

func _process(_delta: float) -> void:
	if not active:
		_maybe_show()

func _maybe_show() -> void:
	var w: int = GameState.current_week
	if w < 6 or w > 10 or shown_week == w or GameState.has_late_event(w):
		return
	# The dorm can also be entered midway through a week.
	shown_week = w
	active = true
	result_mode = false
	var player := get_parent().get_node_or_null("Player") as CharacterBody2D
	if player != null:
		player.velocity = Vector2.ZERO
		player.set_physics_process(false)
	story.text = _event_text(w)
	hint.text = "Press 1, 2, or 3 to choose"
	panel.show()

func _event_text(w: int) -> String:
	match w:
		6:
			return "WEEK 6 - SUMMIT FOLLOW-UP\n\nAn email arrives from Summit Technologies. They remember meeting you at the Career Fair and invite you to complete a technical challenge.\n\n[1] Give the challenge your full attention (Career +10, Stress +8).\n[2] Balance the challenge with your CS project (Career +5, Project +15%).\n[3] Decline and recover from a stressful week (Career -5, Stress -5)."
		7:
			return "WEEK 7 - FIRST PROJECT CHECKPOINT\n\nYour professor expects at least 35% progress by the end of the week. Falling short has consequences, but you can still recover.\n\n[1] Pull a late-night coding sprint (Project +25%, Stress +12).\n[2] Work steadily and meet your professor (Project +15%, Graduation +3).\n[3] Request flexibility and rest (Project +5%, Stress -8)."
		8:
			if GameState.brooke_romance_closed or not GameState.brooke_date_planned:
				return "WEEK 8 - BROOKE\n\nYou think about your history with Brooke. Your earlier decisions mean a romantic date isn't currently possible.\n\n[1] Send a thoughtful message and give her space.\n[2] Check in casually.\n[3] Accept the distance and work on your CS project (+15%)."
			return "WEEK 8 - AN IMPORTANT DATE\n\nBrooke wants to talk about what life might look like after graduation. Tonight could shape your future together.\n\n[1] Plan a thoughtful romantic evening (Money -$60, Brooke +15, Stress -5).\n[2] Keep it simple and meaningful (Money -$20, Brooke +8).\n[3] Cancel to finish coding (Project +15%, Brooke -15, Stress +5)."
		9:
			if GameState.career_chance >= 65 and GameState.week6_challenge_passed:
				return "WEEK 9 - SUMMIT INTERVIEW\n\nYour Week 6 technical challenge paid off: Summit offers you a final interview.\n\n[1] Prepare thoroughly and emphasize your experience (Career +10).\n[2] Take a more relaxed approach (Career +4).\n[3] Skip the interview and focus on your CS project (+15%)."
			return "WEEK 9 - THE OPPORTUNITY THAT DIDN'T COME\n\nSummit hasn't invited you to interview. You still have time to strengthen your portfolio and graduate.\n\n[1] Review your applications and work on the CS project (+15%).\n[2] Seek advice and work on the CS project (+15%).\n[3] Focus completely on the CS project (+15%)."
		10:
			return "WEEK 10 - FINALS\n\nThe final CS project is due, along with your last exams. You must reach 100% project progress to graduate. Current project: %d%%.\n\n[1] All-night push (Project +30%, Graduation +5, Stress +15).\n[2] Balanced final preparation (Project +20%, Graduation +8).\n[3] Take it easy and submit what you have (Project +5%, Stress -10)." % GameState.cs_project_progress
	return ""

func _input(event: InputEvent) -> void:
	if not active or not event is InputEventKey or not event.pressed or event.echo:
		return
	if result_mode:
		if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_close()
			get_viewport().set_input_as_handled()
		return
	var choice := 0
	match event.keycode:
		KEY_1, KEY_KP_1: choice = 1
		KEY_2, KEY_KP_2: choice = 2
		KEY_3, KEY_KP_3: choice = 3
	if choice == 0:
		return
	if GameState.complete_late_event(choice):
		result_mode = true
		story.text = _result_text(GameState.current_week)
		hint.text = "Press ENTER to continue"
	get_viewport().set_input_as_handled()

func _result_text(w: int) -> String:
	match w:
		6: return "Summit's follow-up is complete. Your response will affect whether you earn an interview in Week 9.\n\nReturn to your bed when you're ready to continue."
		7: return "Your checkpoint preparation is complete. When you advance to Week 8, the professor will evaluate whether your project reached 35%.\n\nCurrent progress: %d%%." % GameState.cs_project_progress
		8:
			if GameState.week8_date_success:
				return "The evening with Brooke is over. You talked about graduation, future plans, and what comes next. Your earlier choices and tonight's date will matter at the ending."
			return "Week 8 is over. Your relationship with Brooke remains uncertain, and the choices you made will influence the ending."
		9:
			if GameState.job_offer_received:
				return "Congratulations! Summit Technologies has offered you a job after graduation."
			if GameState.hiring_interview_attended:
				return "You finished the interview, but Summit hasn't made you an offer."
			return "You focused on other priorities this week. You do not have a job offer yet."
		10:
			if GameState.cs_project_progress >= 100:
				return "Your final project reached 100% and was submitted. Finals are complete. Sleep to see your graduation results."
			return "You submitted the project at %d%%. Finals are complete, but your unfinished CS project may prevent graduation. Sleep to see the outcome." % GameState.cs_project_progress
	return ""

func _close() -> void:
	active = false
	panel.hide()
	var player := get_parent().get_node_or_null("Player") as CharacterBody2D
	if player != null:
		player.velocity = Vector2.ZERO
		player.set_physics_process(true)
