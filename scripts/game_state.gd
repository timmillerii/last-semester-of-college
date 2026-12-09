
extends Node

# ==================================================
# PLAYER STATISTICS
# ==================================================


var stress: int = 30
var graduation_chance: int = 55
var career_chance: int = 40
var social_life: int = 45
var money: int = 120


# ==================================================
# CHARACTER CUSTOMIZATION
# ==================================================

var player_name: String = "Student"
var player_skin_tone: int = 0
var player_hairstyle: int = 0
var player_hair_color: int = 0
var player_outfit: int = 0

# ==================================================
# RELATIONSHIPS
# ==================================================

var carl_relationship: int = 50
var brooke_relationship: int = 0

var brooke_phone_number: bool = false
var brooke_text_sent: bool = false
var brooke_date_planned: bool = false
var brooke_temporarily_rejected: bool = false
var brooke_romance_closed: bool = false

var week3_party_completed: bool = false
var week3_argument_completed: bool = false
var week3_argument_choice: String = ""
var week3_brooke_left: bool = false
var carl_friendship_repair_needed: bool = false

var brooke_proposal_unlocked: bool = false
var brooke_proposal_completed: bool = false
var brooke_proposal_accepted: bool = false

# ==================================================
# IMPORTANT DECISIONS
# ==================================================

var heard_carl_job_offer: bool = false
var first_night_choice: String = ""
var first_night_completed: bool = false
var carl_invitation_answered: bool = false

var week1_professor_completed: bool = false
var week1_party_completed: bool = false
var week1_evening_completed: bool = false

# ==================================================
# CS PROJECT
# ==================================================

var cs_project_progress: int = 0
var cs_project_started: bool = false
var cs_project_passed: bool = false

var last_library_study_week: int = 0
var last_weekly_activity_week: int = 0

var week7_deadline_checked: bool = false
var week10_deadline_checked: bool = false
var week13_deadline_checked: bool = false

var week7_deadline_missed: bool = false
var week10_deadline_missed: bool = false
var week13_deadline_missed: bool = false

var missed_project_deadlines: int = 0

# ==================================================
# SEMESTER
# ==================================================

var current_week: int = 0
var current_day: int = 1
var semester_finished: bool = false

const TOTAL_WEEKS: int = 10
const ENDING_SCENE: String = "res://scenes/ending_screen.tscn"

var day_names := [
	"Monday",
	"Tuesday",
	"Wednesday",
	"Thursday",
	"Friday",
	"Saturday",
	"Sunday"
]

# ==================================================
# WEEKLY ACTIVITY SYSTEM
# ==================================================

var weekly_main_choices: Dictionary = {}
var weekly_activities: Dictionary = {}
var completed_main_events: Dictionary = {}

const OPTIONAL_ACTIVITY_IDS := [
	"library",
	"golf",
	"basketball",
	"movie",
	"drinking",
	"smoking",
	"carl_hangout",
	"gym",
	"portfolio"
]

# ==================================================
# CAMPUS
# ==================================================

var campus_spawn_location: String = "start"

# ==================================================
# ORIENTATION
# ==================================================

var week0_carl_met: bool = false
var week0_advising_complete: bool = false

const MIN_COURSES: int = 3

const REQUIRED_COURSES := [
	"Computer Science",
	"Astronomy"
]

const ELECTIVE_COURSES := [
	"Psychology",
	"Biology",
	"Economics",
	"Philosophy"
]

var selected_courses: Array[String] = []

# ==================================================
# WEEK 4
# ==================================================

var week4_astronomy_completed: bool = false
var week4_worked_with_brooke: bool = false

var week4_invitation_completed: bool = false
var week4_invitation_choice: String = ""

# ==================================================
# WEEK 5
# ==================================================

# Carl must introduce the Career Fair before
# the player can attend the event.

var week5_carl_introduction_completed: bool = false
var week5_carl_response: int = 0

# Career Fair story progress.

var week5_career_completed: bool = false
var week5_attended_fair: bool = false
var week5_portfolio_improved: bool = false

# Individual recruiter completion flags.
# These prevent rewards from being awarded twice.

var week5_summit_completed: bool = false
var week5_harbor_completed: bool = false

# Store the player's responses for future
# dialogue and career consequences.

var week5_summit_choice: int = 0
var week5_harbor_choice: int = 0

# Existing Summit variables used by Week 6.

var summit_recruiter_contact: bool = false
var summit_challenge_assigned: bool = false

# ==================================================
# WEEK 6
# ==================================================

var week6_challenge_completed: bool = false
var week6_challenge_passed: bool = false
var week6_career_completed: bool = false

var week6_attempted_challenge: bool = false
var week6_harbor_applied: bool = false
var week6_harbor_application_strong: bool = false

# ==================================================
# FUTURE CAREER EVENTS
# ==================================================

var alternate_employer_unlocked: bool = false

var week9_interview_completed: bool = false
var week12_hiring_decision_completed: bool = false

var job_offer_received: bool = false
var hired_company: String = ""
var hiring_interview_attended: bool = false

# ==================================================
# ENROLLMENT
# ==================================================

func enroll_in_courses(courses: Array[String]) -> bool:
	if courses.size() != MIN_COURSES:
		print("Enrollment requires exactly three courses.")
		return false

	for required_course in REQUIRED_COURSES:
		if required_course not in courses:
			print("Missing required course: ", required_course)
			return false

	var unique_courses: Array[String] = []

	for course in courses:
		if course in unique_courses:
			print("Duplicate course selected: ", course)
			return false

		unique_courses.append(course)

	var elective_count: int = 0

	for course in courses:
		if course in ELECTIVE_COURSES:
			elective_count += 1
		elif course not in REQUIRED_COURSES:
			print("Unknown course: ", course)
			return false

	if elective_count != 1:
		print("Select exactly one elective.")
		return false

	selected_courses = courses.duplicate()
	week0_advising_complete = true

	print("Wabash semester schedule confirmed:")

	for course in selected_courses:
		print(" - ", course)

	return true


func is_enrolled(course: String) -> bool:
	return course in selected_courses


# ==================================================
# WEEK 1 - CARL INVITATION
# ==================================================

func answer_carl_invitation(choice: String) -> void:
	if carl_invitation_answered:
		return

	if choice != "party" and choice != "study":
		return

	first_night_choice = choice
	carl_invitation_answered = true


func complete_first_night(choice: String) -> void:
	if first_night_completed:
		return

	if choice != "party" and choice != "study":
		return

	first_night_choice = choice
	carl_invitation_answered = true
	first_night_completed = true
	week1_evening_completed = true

	if choice == "party":
		week1_party_completed = true
		stress += 5
		social_life += 10
		money -= 20
		brooke_phone_number = true
	else:
		stress -= 5
		graduation_chance += 2
		career_chance += 2
		social_life -= 5

	mark_main_event_complete(1)


# ==================================================
# WEEK 2 - BROOKE TEXTING
# ==================================================

func complete_brooke_text(choice: int) -> void:
	if brooke_text_sent:
		return

	if not brooke_phone_number:
		return

	if choice == 1:
		brooke_relationship = 10
		brooke_date_planned = true
		brooke_temporarily_rejected = false
	elif choice == 2:
		brooke_relationship = 0
		brooke_date_planned = false
		brooke_temporarily_rejected = true
	else:
		return

	brooke_text_sent = true


# ==================================================
# RELATIONSHIP HELPERS
# ==================================================

func change_carl_relationship(amount: int) -> void:
	carl_relationship = clampi(
		carl_relationship + amount,
		0,
		100
	)


func change_brooke_relationship(amount: int) -> void:
	brooke_relationship = clampi(
		brooke_relationship + amount,
		0,
		100
	)


func can_romance_brooke() -> bool:
	return not brooke_romance_closed


# ==================================================
# MAIN WEEKLY CHOICES
# ==================================================

func has_main_choice(week: int = -1) -> bool:
	if week == -1:
		week = current_week

	return weekly_main_choices.has(week)


func get_main_choice(week: int = -1) -> String:
	if week == -1:
		week = current_week

	return str(weekly_main_choices.get(week, ""))


func can_choose_main_activity(activity_id: String) -> bool:
	if semester_finished:
		return false

	if current_week < 2 or current_week > TOTAL_WEEKS:
		return false

	if has_main_choice():
		return false

	if activity_id not in OPTIONAL_ACTIVITY_IDS:
		return false

	# Week 3: Gym or library.
	if current_week == 3:
		return (
			activity_id == "gym"
			or activity_id == "library"
		)

	# Week 4: Astronomy and Carl's dorm
	# invitation must happen first.
	if current_week == 4:
		if not week4_astronomy_completed:
			return false

		if not has_week4_invitation():
			return false

		return (
			activity_id == "library"
			or activity_id == "carl_hangout"
		)

	# Week 5: Career Fair is mandatory.
	# Only portfolio or CS project work
	# can consume the weekly main choice.
	if current_week == 5:
		if not week5_carl_introduction_completed:
			return false

		if not week5_career_completed:
			return false

		return (
			activity_id == "library"
			or activity_id == "portfolio"
		)

	# Portfolio is exclusive to Week 5.
	if activity_id == "portfolio":
		return false

	# Gym remains exclusive to Week 3.
	if activity_id == "gym":
		return false

	return true


func complete_main_activity(activity_id: String) -> bool:
	if not can_choose_main_activity(activity_id):
		return false

	weekly_main_choices[current_week] = activity_id
	completed_main_events[current_week] = true
	last_weekly_activity_week = current_week

	print(
		"Week ",
		current_week,
		" main activity: ",
		activity_id
	)

	return true


# ==================================================
# OPTIONAL ACTIVITY TRACKING
# ==================================================

func has_completed_activity(
	activity_id: String,
	week: int = -1
) -> bool:
	if week == -1:
		week = current_week

	if not weekly_activities.has(week):
		return false

	return activity_id in weekly_activities[week]


func complete_optional_activity(activity_id: String) -> bool:
	if semester_finished or current_week < 1:
		return false

	if activity_id not in OPTIONAL_ACTIVITY_IDS:
		return false

	if not weekly_activities.has(current_week):
		weekly_activities[current_week] = []

	var activities: Array = weekly_activities[current_week]

	if activity_id in activities:
		return false

	activities.append(activity_id)
	return true


func mark_main_event_complete(week: int = -1) -> void:
	if week == -1:
		week = current_week

	completed_main_events[week] = true


func has_completed_main_event(week: int = -1) -> bool:
	if week == -1:
		week = current_week

	match week:
		0:
			return (
				week0_carl_met
				and week0_advising_complete
			)

		1:
			return (
				week1_professor_completed
				and week1_evening_completed
			)

		2:
			return has_main_choice(2)

		3:
			return (
				has_main_choice(3)
				and week3_argument_completed
			)

		4:
			return (
				week4_astronomy_completed
				and has_main_choice(4)
			)

		5:
			return (
				week5_carl_introduction_completed
				and week5_career_completed
				and has_main_choice(5)
			)

		6:
			return week6_career_completed

		9:
			return week9_interview_completed

		12:
			return week12_hiring_decision_completed

	return bool(completed_main_events.get(week, false))


# ==================================================
# WEEK 2 - BASKETBALL
# ==================================================

func play_basketball_with_carl() -> bool:
	if current_week != 2:
		return false

	if not complete_main_activity("basketball"):
		return false

	change_carl_relationship(10)

	social_life = clampi(
		social_life + 10,
		0,
		100
	)

	stress = maxi(0, stress - 5)

	complete_optional_activity("basketball")

	print("Week 2: Played basketball with Carl.")
	return true


# ==================================================
# WEEK 3 - GYM OR LIBRARY
# ==================================================

func can_lift_with_carl() -> bool:
	if current_week != 3:
		return false

	return can_choose_main_activity("gym")


func lift_with_carl() -> bool:
	if not can_lift_with_carl():
		return false

	if not complete_main_activity("gym"):
		return false

	change_carl_relationship(5)
	complete_optional_activity("gym")

	print("Week 3: Lifted with Carl at the Allen Center.")
	print("Carl friendship: ", carl_relationship)

	return true


func can_work_on_week3_project() -> bool:
	if current_week != 3:
		return false

	return can_choose_main_activity("library")


func complete_week3_library_activity(
	amount: int = 10
) -> bool:
	if not can_work_on_week3_project():
		return false

	if not complete_main_activity("library"):
		return false

	work_on_cs_project(amount)
	last_library_study_week = current_week
	complete_optional_activity("library")

	print(
		"Week 3: Worked on CS project "
		+ "at Lilly Library."
	)

	return true


# ==================================================
# WEEK 3 - CARL AND BROOKE ARGUMENT
# ==================================================

func can_start_week3_argument() -> bool:
	return (
		current_week == 3
		and not week3_argument_completed
		and has_main_choice(3)
	)


func complete_week3_argument(choice: String) -> bool:
	if not can_start_week3_argument():
		return false

	if choice not in ["carl", "brooke", "neutral"]:
		return false

	week3_argument_choice = choice
	week3_argument_completed = true

	match choice:
		"carl":
			change_carl_relationship(5)
			change_brooke_relationship(-15)

			brooke_romance_closed = true
			brooke_date_planned = false

			stress = clampi(
				stress + 5,
				0,
				100
			)

			print("Week 3: Sided with Carl.")
			print("Brooke romance permanently closed.")

		"brooke":
			change_brooke_relationship(5)
			change_carl_relationship(-20)

			carl_friendship_repair_needed = true

			stress = clampi(
				stress + 5,
				0,
				100
			)

			if brooke_temporarily_rejected:
				brooke_temporarily_rejected = false

			print("Week 3: Sided with Brooke.")
			print("Carl friendship significantly damaged.")

		"neutral":
			change_carl_relationship(-5)
			change_brooke_relationship(-5)

			if not brooke_date_planned:
				brooke_romance_closed = true

			print("Week 3: Stayed neutral.")

	week3_brooke_left = true
	mark_main_event_complete(3)

	print("Week 3 argument completed.")
	print("Carl friendship: ", carl_relationship)
	print("Brooke relationship: ", brooke_relationship)
	print("Stress: ", stress)

	return true


func has_finished_week3() -> bool:
	return (
		has_main_choice(3)
		and week3_argument_completed
	)


# ==================================================
# WEEK 4 - CARL'S DORM INVITATION
# ==================================================

func has_week4_invitation() -> bool:
	return (
		week4_invitation_completed
		or has_completed_activity(
			"week4_invited",
			4
		)
	)


func record_week4_invitation(
	choice: String = ""
) -> bool:
	if current_week != 4:
		return false

	if not week4_astronomy_completed:
		return false

	if has_main_choice(4):
		return false

	if choice != "" and choice not in [
		"dinner",
		"library"
	]:
		return false

	if not weekly_activities.has(4):
		weekly_activities[4] = []

	var activities: Array = weekly_activities[4]

	if "week4_invited" not in activities:
		activities.append("week4_invited")

	if choice == "dinner":
		if "week4_plan_dinner" not in activities:
			activities.append("week4_plan_dinner")

	if choice == "library":
		if "week4_plan_library" not in activities:
			activities.append("week4_plan_library")

	week4_invitation_completed = true
	week4_invitation_choice = choice

	print(
		"Week 4: Carl's dorm invitation completed."
	)

	return true


# ==================================================
# WEEK 4 - DINNER WITH CARL
# ==================================================

func complete_week4_dinner() -> bool:
	if current_week != 4:
		return false

	if not week4_astronomy_completed:
		return false

	if not has_week4_invitation():
		return false

	if has_main_choice(4):
		return false

	if money < 25:
		print("Week 4: Not enough money for dinner.")
		return false



	if not spend_money(25):
		return false
	if not complete_main_activity("carl_hangout"):
		return false
	stress = maxi(0, stress - 5)
	change_carl_relationship(10)

	complete_optional_activity("carl_hangout")

	print("Week 4: Dinner with Carl completed.")
	print("Money: ", money)
	print("Stress: ", stress)
	print("Carl relationship: ", carl_relationship)

	return true


# ==================================================
# WEEK 5 - CARL'S INTRODUCTION
# ==================================================

func complete_week5_carl_introduction(
	choice: int
) -> bool:
	if current_week != 5:
		return false

	if week5_carl_introduction_completed:
		return false

	if choice != 1 and choice != 2:
		return false

	week5_carl_response = choice
	week5_carl_introduction_completed = true

	print("Week 5: Carl introduced the Career Fair.")
	print("Player response: ", choice)

	return true


# ==================================================
# WEEK 5 - RECRUITER CONVERSATIONS
# ==================================================

func complete_week5_summit(
	choice: int
) -> bool:
	if current_week != 5:
		return false

	if not week5_carl_introduction_completed:
		return false

	if week5_summit_completed:
		return false

	if choice < 1 or choice > 3:
		return false

	week5_summit_choice = choice
	week5_summit_completed = true

	match choice:
		1:
			career_chance = clampi(
				career_chance + 5,
				0,
				100
			)

		2:
			career_chance = clampi(
				career_chance + 3,
				0,
				100
			)

			stress = clampi(
				stress - 2,
				0,
				100
			)

		3:
			career_chance = clampi(
				career_chance - 2,
				0,
				100
			)

			stress = clampi(
				stress + 2,
				0,
				100
			)

	# Meeting Summit establishes contact.
	# The challenge remains a Week 6 event.
	summit_recruiter_contact = true

	print(
		"Week 5 Summit conversation completed."
	)

	return true


func complete_week5_harbor(
	choice: int
) -> bool:
	if current_week != 5:
		return false

	if not week5_carl_introduction_completed:
		return false

	if not week5_summit_completed:
		return false

	if week5_harbor_completed:
		return false

	if choice < 1 or choice > 3:
		return false

	week5_harbor_choice = choice
	week5_harbor_completed = true

	match choice:
		1:
			career_chance = clampi(
				career_chance + 5,
				0,
				100
			)

			social_life = clampi(
				social_life + 2,
				0,
				100
			)

		2:
			career_chance = clampi(
				career_chance + 4,
				0,
				100
			)

		3:
			career_chance = clampi(
				career_chance - 3,
				0,
				100
			)

	# Harbor remains a possible Week 6 employer.
	alternate_employer_unlocked = true

	print(
		"Week 5 Harbor conversation completed."
	)

	return true


func can_complete_week5_fair() -> bool:
	return (
		current_week == 5
		and week5_carl_introduction_completed
		and week5_summit_completed
		and week5_harbor_completed
		and not week5_career_completed
	)


func complete_week5_fair() -> bool:
	if not can_complete_week5_fair():
		return false

	week5_career_completed = true
	week5_attended_fair = true

	print(
		"Week 5 Career Fair completed. "
		+ "Player must now choose a main activity."
	)

	return true


# ==================================================
# WEEK 5 - PORTFOLIO MAIN ACTIVITY
# ==================================================

func complete_week5_portfolio() -> bool:
	if current_week != 5:
		return false

	if not week5_career_completed:
		return false

	if week5_portfolio_improved:
		return false

	if not complete_main_activity("portfolio"):
		return false

	week5_portfolio_improved = true

	career_chance = clampi(
		career_chance + 8,
		0,
		100
	)

	stress = clampi(
		stress + 5,
		0,
		100
	)

	print("Week 5 portfolio activity completed.")
	print("Career Chance +8, Stress +5.")

	return true


# ==================================================
# WEEK 5 - CS PROJECT MAIN ACTIVITY
# ==================================================

func complete_week5_project() -> bool:
	if current_week != 5:
		return false

	if not week5_career_completed:
		return false

	if cs_project_progress >= 100:
		return false

	if not complete_main_activity("library"):
		return false

	work_on_cs_project(10)

	last_library_study_week = current_week
	complete_optional_activity("library")

	stress = clampi(
		stress + 5,
		0,
		100
	)

	print("Week 5 CS project activity completed.")
	print("CS Project +10%, Stress +5.")

	return true


# ==================================================
# CS PROJECT
# ==================================================


func work_on_cs_project(amount: int) -> void:
	if semester_finished:
		return

	if amount <= 0:
		return

	cs_project_started = true

	var earned: int = amount

	# Balanced difficulty:
	# Normal stress does not penalize studying.
	# Severe stress makes studying slightly less efficient.
	if stress >= 80:
		earned = maxi(1, roundi(amount * 0.85))
	elif stress >= 60:
		earned = maxi(1, roundi(amount * 0.95))

	cs_project_progress = clampi(
		cs_project_progress + earned,
		0,
		100
	)

	cs_project_passed = (
		cs_project_progress >= 100
	)

	print(
		"CS Project: +", earned,
		"% (Stress: ", stress, ")"
	)
	print(
		"Total CS Project Progress: ",
		cs_project_progress, "%"
	)



func can_graduate() -> bool:
	return (
		final_project_submitted
		and cs_project_progress >= 100
		and graduation_chance >= 50
	)



# ==================================================
# PROJECT DEADLINES
# ==================================================

func check_project_deadlines() -> void:
	if current_week > 7 and not week7_deadline_checked:
		week7_deadline_checked = true

		if cs_project_progress < 35:
			week7_deadline_missed = true
			missed_project_deadlines += 1

			graduation_chance = maxi(
				0,
				graduation_chance - 5
			)

			stress += 5

			print(
				"MISSED WEEK 7 DEADLINE: Needed 35%."
			)
		else:
			print("PASSED WEEK 7 DEADLINE.")

	if current_week > 10 and not week10_deadline_checked:
		week10_deadline_checked = true

		if cs_project_progress < 65:
			week10_deadline_missed = true
			missed_project_deadlines += 1

			graduation_chance = maxi(
				0,
				graduation_chance - 15
			)

			stress += 10

			print("MISSED WEEK 10 DEADLINE.")
		else:
			print("PASSED WEEK 10 DEADLINE.")



# ==================================================
# DATE AND TIME
# ==================================================

func get_current_date() -> String:
	if semester_finished:
		return "Semester Complete"

	if current_week == 0:
		return "Week 0 - Orientation"

	var safe_day: int = clampi(
		current_day,
		1,
		7
	)

	return (
		"Week "
		+ str(current_week)
		+ " of "
		+ str(TOTAL_WEEKS)
		+ " - "
		+ day_names[safe_day - 1]
	)


func advance_day() -> void:
	if semester_finished:
		return

	if current_day < 7:
		current_day += 1
	else:
		print(
			"Return to your dorm to end the week."
		)


# ==================================================
# SLEEP REQUIREMENTS
# ==================================================

func get_sleep_block_reason() -> String:
	if semester_finished:
		return "The semester is already complete."

	if current_week == 0:
		if not week0_carl_met:
			return (
				"Meet Carl before finishing orientation."
			)

		if not week0_advising_complete:
			return "Complete academic advising first."

		if not is_enrolled("Computer Science"):
			return (
				"Computer Science enrollment is required."
			)

		if not is_enrolled("Astronomy"):
			return (
				"Astronomy enrollment is required."
			)

		if selected_courses.size() != MIN_COURSES:
			return (
				"Complete your three-course schedule."
			)

	if current_week == 1:
		if not week1_professor_completed:
			return (
				"Meet your CS professor in Goodrich Hall."
			)

		if not week1_evening_completed:
			return (
				"Complete your Week 1 evening event."
			)

	if current_week == 3:
		if not has_main_choice(3):
			return (
				"Choose your Week 3 activity first: "
				+ "lift with Carl at the Allen Center "
				+ "or work at Lilly Library."
			)

		if not week3_argument_completed:
			return (
				"Return to your dorm and finish "
				+ "the conversation with Carl and Brooke."
			)

	# Week 4 cannot be skipped.
	if current_week == 4:
		if not week4_astronomy_completed:
			return (
				"Complete your Astronomy lab "
				+ "at Hays Hall first."
			)

		if not has_week4_invitation():
			return (
				"Return to your dorm and "
				+ "talk to Carl first."
			)

		if not has_main_choice(4):
			return (
				"Complete your Week 4 activity: "
				+ "dinner with Carl or CS project work."
			)

	# Week 5 requires the complete story event
	# AND one of the two main activities.
	if current_week == 5:
		if not week5_carl_introduction_completed:
			return (
				"Talk to Carl in your dorm about "
				+ "the Career Fair first."
			)

		if not week5_career_completed:
			return (
				"Visit Career Services and speak "
				+ "with both recruiters."
			)

		if not has_main_choice(5):
			return (
				"Choose your ONE Week 5 main activity: "
				+ "portfolio work at Career Services "
				+ "or CS project work at Lilly Library."
			)

		if get_main_choice(5) not in [
			"portfolio",
			"library"
		]:
			return (
				"Complete a valid Week 5 main activity."
			)


	if current_week >= 6 and current_week <= 10:
		if not late_week_requirements_met(current_week):
			return (
				"Complete your required Week %d "
				+ "campus activities before sleeping."
			) % current_week

		if not has_late_event(current_week):
			return (
				"Finish your Week %d story decision "
				+ "before sleeping."
			) % current_week


	return ""


func can_advance_week() -> bool:
	return get_sleep_block_reason() == ""


func advance_week() -> void:
	if semester_finished:
		return

	var reason: String = get_sleep_block_reason()

	if reason != "":
		print(reason)
		return

	if current_week == 0:
		current_week = 1
		current_day = 1
		return

	current_week += 1
	current_day = 1

	check_project_deadlines()
	check_semester_end()

	print("Current date: ", get_current_date())


func check_semester_end() -> void:
	if current_week > TOTAL_WEEKS:
		current_week = TOTAL_WEEKS
		current_day = 7
		semester_finished = true

		if can_graduate():
			print("Ending: Graduated successfully!")
		else:
			print("Ending: Failed to graduate.")

		get_tree().call_deferred(
			"change_scene_to_file",
			ENDING_SCENE
		)


# ==================================================
# FREE TIME OBJECTIVES
# ==================================================

func get_free_time_objective() -> String:
	if has_main_choice():
		var choice: String = get_main_choice()

		if choice == "library":
			return (
				"Main choice complete: CS project work. "
				+ "Return to your dorm and sleep "
				+ "when ready."
			)

		if choice == "portfolio":
			return (
				"Main choice complete: Portfolio work. "
				+ "Return to your dorm and sleep "
				+ "when ready."
			)

		if choice == "basketball":
			return (
				"Main choice complete: Basketball with Carl. "
				+ "Return to your dorm and sleep "
				+ "when ready."
			)

		if choice == "gym":
			return (
				"Main choice complete: Gym with Carl. "
				+ "Return to your dorm."
			)

		return (
			"Main activity complete. Return to "
			+ "your dorm and sleep when ready."
		)

	return (
		"Choose your main activity: Work on your "
		+ "CS project at Lilly Library, or talk "
		+ "to Carl in your dorm."
	)


# ==================================================
# MAIN OBJECTIVES
# ==================================================

func get_objective() -> String:
	if semester_finished:
		return "Semester complete!"


	if current_week >= 6 and current_week <= 10:
		if has_late_event(current_week):
			if current_week == 10:
				return (
					"Week 10 complete! Your final project "
					+ "has been submitted. Return to your "
					+ "dorm and sleep to see your ending."
				)

			return (
				"Week %d complete! Return to "
				+ "your dorm and sleep."
			) % current_week

		match current_week:
			6:
				if not late_activity_done("summit_message"):
					return (
						"WEEK 6 - SUMMIT FOLLOW-UP\n"
						+ "Go to campus and press P to "
						+ "read your Summit message."
					)

				return (
					"WEEK 6 - TECHNICAL CHALLENGE\n"
					+ "Visit Goodrich Hall and speak "
					+ "with your CS professor."
				)

			7:
				if not late_activity_done("project_study"):
					return (
						"WEEK 7 - CS PROJECT\n"
						+ "Visit Lilly Library and press E "
						+ "at a study desk to prepare."
					)

				return (
					"WEEK 7 - PROJECT CHECKPOINT\n"
					+ "Visit your professor in "
					+ "Goodrich Hall."
				)

			8:
				if not late_activity_done("brooke_message"):
					return (
						"WEEK 8 - BROOKE\n"
						+ "Go to campus and press P "
						+ "to check your phone."
					)

				return (
					"WEEK 8 - MEET BROOKE\n"
					+ "Go to the south campus exit "
					+ "to meet Brooke."
				)

			9:
				if not late_activity_done(
					"interview_preparation"
				):
					return (
						"WEEK 9 - CAREER PREPARATION\n"
						+ "Visit Lilly Library and press E "
						+ "to prepare for your interview."
					)

				return (
					"WEEK 9 - CAREER INTERVIEW\n"
					+ "Visit Career Services and speak "
					+ "with Summit Technologies."
				)

			10:
				if not late_activity_done(
					"final_project_work"
				):
					return (
						"WEEK 10 - FINAL PROJECT\n"
						+ "Visit Lilly Library and press E "
						+ "to finish your project."
					)

				return (
					"WEEK 10 - FINAL SUBMISSION\n"
					+ "Visit Goodrich Hall and submit "
					+ "your project to your professor."
				)


	# ------------------------------------------
	# WEEK 0
	# ------------------------------------------

	if current_week == 0:
		if not week0_carl_met:
			return (
				"Week 0: Find your dorm and meet Carl."
			)

		if not week0_advising_complete:
			return (
				"Week 0: Visit your advisor "
				+ "inside Goodrich Hall."
			)

		return (
			"Week 0: Return to your dorm and sleep."
		)

	# ------------------------------------------
	# WEEK 1
	# ------------------------------------------

	if current_week == 1:
		if not carl_invitation_answered:
			return (
				"Objective: Talk to Carl in your dorm."
			)

		if not week1_professor_completed:
			return (
				"Objective: Meet your CS professor "
				+ "in Goodrich Hall."
			)

		if not week1_evening_completed:
			if first_night_choice == "party":
				return "Objective: Go to Sigma Chi."

			return (
				"Objective: Visit Lilly Library "
				+ "for your evening study session."
			)

		return (
			"Week 1 complete! Return to your dorm."
		)


	# ------------------------------------------
	# WEEK 2
	# ------------------------------------------

	if current_week == 2:
		if brooke_phone_number and not brooke_text_sent:
			return "Press P on campus to text Brooke."

		if has_main_choice(2):
			return (
				"Week 2 complete! Return to your "
				+ "dorm and sleep to begin Week 3."
			)

		var activities: Array = weekly_activities.get(2, [])

		if "basketball_planned" in activities:
			return (
				"Go to the Allen Center to "
				+ "shoot some hoops with Carl."
			)

		return get_free_time_objective()

	# ------------------------------------------
	# WEEK 3
	# ------------------------------------------

	if current_week == 3:
		if not has_main_choice(3):
			return (
				"Week 3: Choose your main activity. "
				+ "Lift with Carl at the Allen Center "
				+ "or work on your CS project "
				+ "at Lilly Library."
			)

		if not week3_argument_completed:
			return (
				"Week 3: Return to your dorm. "
				+ "Carl and Brooke are waiting."
			)

		return (
			"Week 3 complete! Brooke has left. "
			+ "Sleep in your dorm to begin Week 4."
		)

	# ------------------------------------------
	# WEEK 4
	# ------------------------------------------

	if current_week == 4:
		if not week4_astronomy_completed:
			return (
				"Week 4: Attend your Astronomy "
				+ "night lab at Hays Hall."
			)

		if not has_week4_invitation():
			return (
				"Week 4: Return to your dorm "
				+ "and talk to Carl about dinner."
			)

		if has_main_choice(4):
			if get_main_choice(4) == "library":
				return (
					"Week 4 complete! You worked "
					+ "on your CS project. Return "
					+ "to your dorm and sleep."
				)

			if get_main_choice(4) == "carl_hangout":
				return (
					"Week 4 complete! You went "
					+ "to dinner with Carl. Return "
					+ "to your dorm and sleep."
				)

		return (
			"Week 4: Choose your activity. "
			+ "Go to Lilly Library for CS project "
			+ "work or meet Carl at the south "
			+ "campus exit for dinner."
		)

	# ------------------------------------------
	# WEEK 5
	# ------------------------------------------

	if current_week == 5:
		if not week5_carl_introduction_completed:
			return (
				"WEEK 5 - CAREER FAIR\n"
				+ "Return to your dorm and talk "
				+ "to Carl about the Career Fair."
			)

		if not week5_career_completed:
			return (
				"WEEK 5 - CAREER FAIR\n"
				+ "Visit Career Services and "
				+ "speak with both recruiters."
			)

		if not has_main_choice(5):
			return (
				"WEEK 5 - MAIN DECISION\n"
				+ "Choose ONE activity:\n"
				+ "Portfolio at Career Services "
				+ "(Career +8, Stress +5)\n"
				+ "OR CS project at Lilly Library "
				+ "(Project +10%, Stress +5).\n"
				+ "The other activity will be locked."
			)

		if get_main_choice(5) == "portfolio":
			return (
				"WEEK 5 COMPLETE\n"
				+ "You improved your portfolio. "
				+ "CS project work is locked. "
				+ "Return to your dorm and sleep."
			)

		if get_main_choice(5) == "library":
			return (
				"WEEK 5 COMPLETE\n"
				+ "You worked on your CS project. "
				+ "Portfolio work is locked. "
				+ "Return to your dorm and sleep."
			)

		return (
			"Week 5: Complete your main activity."
		)

	# ------------------------------------------
	# WEEK 6
	# ------------------------------------------

	if current_week == 6:
		if not week6_career_completed:
			return (
				"Objective: Pursue your "
				+ "career opportunity."
			)

		return get_free_time_objective()

	# ------------------------------------------
	# WEEK 7
	# ------------------------------------------

	if current_week == 7:
		if has_main_choice():
			return get_free_time_objective()

		return (
			"Week 7: CS project checkpoint at 35%. "
			+ "Choose how to spend your week."
		)

	# ------------------------------------------
	# WEEK 8
	# ------------------------------------------

	if current_week == 8:
		return get_free_time_objective()

	# ------------------------------------------
	# WEEK 9
	# ------------------------------------------

	if current_week == 9:
		if not week9_interview_completed:
			return (
				"Objective: Pursue your "
				+ "career interview."
			)

		return get_free_time_objective()

	# ------------------------------------------
	# WEEK 10
	# ------------------------------------------

	if current_week == 10:
		if has_main_choice():
			return get_free_time_objective()

		return (
			"Week 10: CS project checkpoint at 65%. "
			+ "Choose how to spend your week."
		)

	# ------------------------------------------
	# WEEK 11
	# ------------------------------------------

	if current_week == 11:
		return get_free_time_objective()

	# ------------------------------------------
	# WEEK 12
	# ------------------------------------------

	if current_week == 12:
		if not week12_hiring_decision_completed:
			return (
				"Objective: Follow up on "
				+ "hiring opportunities."
			)

		return get_free_time_objective()

	# ------------------------------------------
	# WEEK 13
	# ------------------------------------------

	if current_week == 13:
		if has_main_choice():
			return get_free_time_objective()

		return (
			"Week 13: CS project checkpoint at 90%. "
			+ "Choose how to spend your week."
		)

	# ------------------------------------------
	# WEEK 14
	# ------------------------------------------

	if current_week == 14:
		return get_free_time_objective()

	# ------------------------------------------
	# WEEK 15
	# ------------------------------------------

	if current_week == 15:
		if has_main_choice():
			return get_free_time_objective()

		return (
			"Final week: Finish your project or "
			+ "choose another activity "
			+ "before graduation."
		)

	return get_free_time_objective()


# ==================================================
# DEVELOPER TESTING
# ==================================================

const DEV_TESTING_ENABLED: bool = false
const DEV_START_WEEK: int = 0

var dev_startup_completed: bool = false


func _ready() -> void:
	if not DEV_TESTING_ENABLED:
		return

	if dev_startup_completed:
		return

	dev_startup_completed = true

	dev_prepare_week(DEV_START_WEEK)

	call_deferred("_dev_open_campus")


func _dev_open_campus() -> void:
	if not DEV_TESTING_ENABLED:
		return

	get_tree().paused = false

	var result: Error = (
		get_tree().change_scene_to_file(
			"res://scenes/campus.tscn"
		)
	)

	if result != OK:
		push_error(
			"Developer startup: Failed to load campus."
		)


func dev_prepare_week(week: int) -> void:
	if not DEV_TESTING_ENABLED:
		return

	if week < 0 or week > TOTAL_WEEKS:
		push_error(
			"Invalid developer starting week."
		)
		return

	semester_finished = false
	current_week = week
	current_day = 1

	# Orientation
	week0_carl_met = true
	week0_advising_complete = true

	selected_courses = [
		"Computer Science",
		"Astronomy",
		"Psychology"
	]

	# Week 1
	carl_invitation_answered = true
	first_night_choice = "party"
	first_night_completed = true
	week1_professor_completed = true
	week1_party_completed = true
	week1_evening_completed = true

	# Week 2
	brooke_phone_number = true
	brooke_text_sent = true
	brooke_date_planned = true
	brooke_temporarily_rejected = false

	# Week 3
	week3_argument_completed = true
	week3_argument_choice = "brooke"
	week3_brooke_left = true
	brooke_romance_closed = false
	carl_friendship_repair_needed = true

	# Weekly activity history
	weekly_main_choices.clear()
	weekly_activities.clear()
	completed_main_events.clear()

	if week >= 1:
		completed_main_events[0] = true

	if week >= 2:
		completed_main_events[1] = true

	if week >= 3:
		weekly_main_choices[2] = "basketball"
		completed_main_events[2] = true

	if week >= 4:
		weekly_main_choices[3] = "gym"
		completed_main_events[3] = true

	# Player statistics

	stress = 30
	graduation_chance = 55
	career_chance = 40
	social_life = 45
	money = 120

	carl_relationship = 50
	brooke_relationship = 15


	# CS project
	cs_project_started = true

	cs_project_progress = clampi(
		(week - 1) * 7,
		0,
		95
	)

	cs_project_passed = false

	last_library_study_week = maxi(
		0,
		week - 1
	)

	last_weekly_activity_week = maxi(
		0,
		week - 1
	)

	# Reset Week 4
	week4_astronomy_completed = false
	week4_worked_with_brooke = false
	week4_invitation_completed = false
	week4_invitation_choice = ""

	# Week 5 reset
	week5_carl_introduction_completed = false
	week5_carl_response = 0

	week5_career_completed = false
	week5_attended_fair = false
	week5_portfolio_improved = false

	week5_summit_completed = false
	week5_harbor_completed = false

	week5_summit_choice = 0
	week5_harbor_choice = 0

	summit_recruiter_contact = false
	summit_challenge_assigned = false

	alternate_employer_unlocked = false

	# Week 6 reset
	week6_challenge_completed = false
	week6_challenge_passed = false
	week6_career_completed = false

	week6_attempted_challenge = false
	week6_harbor_applied = false
	week6_harbor_application_strong = false

	# Future career events
	week9_interview_completed = false
	week12_hiring_decision_completed = false

	job_offer_received = false
	hired_company = ""
	hiring_interview_attended = false

	# Reset project deadlines
	week7_deadline_checked = false
	week10_deadline_checked = false
	week13_deadline_checked = false

	week7_deadline_missed = false
	week10_deadline_missed = false
	week13_deadline_missed = false

	missed_project_deadlines = 0

	# Campus
	campus_spawn_location = "start"

	print(
		"DEV MODE: Starting automatically at Week ",
		week
	)
	
	# Reset late-semester story progress.
	late_week_choices.clear()
	late_activity_progress.clear()
	week8_date_choice = 0
	week8_date_success = false
	final_project_submitted = false
	finals_completed = false

	brooke_proposal_unlocked = false
	brooke_proposal_completed = false
	brooke_proposal_accepted = false


# ==================================================
# WEEKS 6-10 - FINAL SEMESTER STORY SYSTEM
# ==================================================

var late_week_choices: Dictionary = {}
var week8_date_choice: int = 0
var week8_date_success: bool = false
var final_project_submitted: bool = false
var finals_completed: bool = false


func has_late_event(week: int) -> bool:
	if week < 6 or week > 10:
		return false

	return late_week_choices.has(week)


func complete_late_event(choice: int) -> bool:
	if semester_finished:
		return false

	if current_week < 6 or current_week > 10:
		return false

	if choice < 1 or choice > 3:
		return false

	if has_late_event(current_week):
		return false

	# Require the player to complete the
	# location-based activities first.
	if not late_week_requirements_met(current_week):
		print(
			"Week ", current_week,
			": Required campus activities incomplete."
		)
		return false

	var week: int = current_week

	# Prevent unaffordable Week 8 dates.
	if week == 8:
		if not brooke_romance_closed and brooke_date_planned:
			var date_cost: int = 0

			if choice == 1:
				date_cost = 60
			elif choice == 2:
				date_cost = 20

			if not can_afford(date_cost):
				print(
					"Cannot afford Week 8 date: $",
					date_cost
				)
				return false

	match week:
		6:
			_complete_week6_late(choice)
		7:
			_complete_week7_late(choice)
		8:
			_complete_week8_late(choice)
		9:
			_complete_week9_late(choice)
		10:
			_complete_week10_late(choice)

	late_week_choices[week] = choice
	mark_main_event_complete(week)

	stress = clampi(stress, 0, 100)
	graduation_chance = clampi(
		graduation_chance, 0, 100
	)
	career_chance = clampi(career_chance, 0, 100)
	social_life = clampi(social_life, 0, 100)
	brooke_relationship = clampi(
		brooke_relationship, 0, 100
	)

	print(
		"Week ", week,
		" story completed. Choice: ", choice
	)

	return true


# ==================================================
# WEEK 6 - SUMMIT TECHNOLOGIES
# ==================================================

func _complete_week6_late(choice: int) -> void:
	week6_career_completed = true
	week6_challenge_completed = true

	# Summit follows up on the Career Fair.
	# Earlier recruiter choices still matter.

	var has_summit_contact: bool = (
		summit_recruiter_contact
		or week5_summit_completed
	)

	summit_challenge_assigned = has_summit_contact

	match choice:
		1:
			# Full effort on the technical challenge.
			week6_attempted_challenge = true
			career_chance += 10
			stress += 8

			week6_challenge_passed = (
				has_summit_contact
				and career_chance >= 58
			)

		2:
			# Balance the challenge with school.
			week6_attempted_challenge = true
			career_chance += 5
			work_on_cs_project(15)
			stress += 3

			week6_challenge_passed = (
				has_summit_contact
				and career_chance >= 62
			)

		3:
			# Decline the challenge.
			week6_attempted_challenge = false
			week6_challenge_passed = false
			career_chance -= 5
			stress -= 5

	week6_harbor_applied = false
	week6_harbor_application_strong = false


# ==================================================
# WEEK 7 - CS PROJECT CHECKPOINT
# ==================================================

func _complete_week7_late(choice: int) -> void:
	match choice:
		1:
			# Intense coding sprint.
			work_on_cs_project(25)
			stress += 12

		2:
			# Steady work and professor guidance.
			work_on_cs_project(15)
			graduation_chance += 3
			stress += 4

		3:
			# Request flexibility.
			work_on_cs_project(5)
			stress -= 8

	# The actual deadline is checked when
	# the player advances into Week 8.


# ==================================================
# WEEK 8 - BROOKE RELATIONSHIP
# ==================================================

func _complete_week8_late(choice: int) -> void:
	week8_date_choice = choice

	var romance_available: bool = (
		not brooke_romance_closed
		and brooke_date_planned
	)

	if not romance_available:
		week8_date_success = false

		match choice:
			1:
				# Respectful message, no romance reset.
				stress -= 3

			2:
				# Casual check-in.
				social_life += 3

			3:
				# Focus on the CS project.
				work_on_cs_project(15)
				stress += 3

		return

	match choice:
		1:
			# Thoughtful romantic evening.
			money -= 60
			change_brooke_relationship(15)
			stress -= 5
			week8_date_success = true

		2:
			# Simple meaningful evening.
			money -= 20
			change_brooke_relationship(8)
			week8_date_success = true

		3:
			# Cancel the date for project work.
			work_on_cs_project(15)
			change_brooke_relationship(-15)
			stress += 5
			week8_date_success = false

	# Engagement is possible only when
	# earlier choices and Week 8 support it.
	brooke_proposal_unlocked = (
		week8_date_success
		and not brooke_romance_closed
		and brooke_relationship >= 25
	)

	brooke_proposal_completed = false
	brooke_proposal_accepted = false


# ==================================================
# WEEK 9 - FINAL JOB INTERVIEW
# ==================================================

func _complete_week9_late(choice: int) -> void:
	week9_interview_completed = true

	var interview_available: bool = (
		week6_challenge_passed
		and career_chance >= 58
	)

	if not interview_available:
		hiring_interview_attended = false

		match choice:
			1:
				work_on_cs_project(15)
				career_chance += 3

			2:
				work_on_cs_project(15)
				career_chance += 2
				stress -= 3

			3:
				work_on_cs_project(15)
				stress += 3

		return

	match choice:
		1:
			# Thorough interview preparation.
			hiring_interview_attended = true
			career_chance += 10
			stress += 5

		2:
			# Relaxed interview approach.
			hiring_interview_attended = true
			career_chance += 4

		3:
			# Skip the interview.
			hiring_interview_attended = false
			work_on_cs_project(15)
			stress += 3

	if hiring_interview_attended:
		var interview_score: int = career_chance

		# Reward the earlier Career Fair response.
		if week5_summit_choice == 1:
			interview_score += 5
		elif week5_summit_choice == 3:
			interview_score -= 5

		# A stronger portfolio helps.
		if week5_portfolio_improved:
			interview_score += 5

		# The player must actually perform
		# well enough to receive an offer.
		
		# High stress can hurt interview performance.
		# The penalty is small enough to recover from.
		if stress >= 80:
			interview_score -= 8
		elif stress >= 60:
			interview_score -= 4

		if interview_score >= 75:
			job_offer_received = true
			hired_company = "Summit Technologies"
		else:
			job_offer_received = false
			hired_company = ""


# ==================================================
# WEEK 10 - FINALS AND PROJECT SUBMISSION
# ==================================================

func _complete_week10_late(choice: int) -> void:
	match choice:
		1:
			# All-night final push.
			work_on_cs_project(30)
			graduation_chance += 5
			stress += 15

		2:
			# Balanced finals preparation.
			work_on_cs_project(20)
			graduation_chance += 8
			stress += 5

		3:
			# Submit existing work.
			work_on_cs_project(10)
			stress -= 10
			graduation_chance -= 5

	finals_completed = true
	final_project_submitted = true

	cs_project_passed = (
		cs_project_progress >= 100
	)

	# Graduation eligibility continues to
	# use the existing can_graduate() function.


# ==================================================
# BROOKE - GRADUATION ENDING
# ==================================================

func get_brooke_ending() -> String:
	if brooke_romance_closed:
		return (
			"Your relationship with Brooke ended "
			+ "earlier in the semester. You both "
			+ "moved forward on separate paths."
		)

	if not brooke_date_planned:
		return (
			"You and Brooke never developed "
			+ "a lasting romantic relationship."
		)

	if week8_date_choice == 3:
		return (
			"Canceling your important date "
			+ "hurt your relationship with Brooke. "
			+ "By graduation, the two of you "
			+ "had grown apart."
		)

	if brooke_relationship < 15:
		return (
			"You and Brooke shared some good "
			+ "memories, but the relationship "
			+ "did not survive the semester."
		)

	if brooke_proposal_unlocked:
		brooke_proposal_completed = true
		brooke_proposal_accepted = true

		if can_graduate():
			return (
				"Brooke stood beside you at "
				+ "graduation. After everything "
				+ "you experienced together, "
				+ "you proposed, and she said yes. "
				+ "You finished college engaged "
				+ "and ready for your future."
			)

		return (
			"Although graduation was delayed, "
			+ "Brooke stayed by your side. "
			+ "Your relationship remained strong "
			+ "as you planned your future together."
		)

	if week8_date_success:
		return (
			"You and Brooke were still together "
			+ "at the end of the semester. "
			+ "Your relationship had challenges, "
			+ "but you were excited to see "
			+ "where life would take you."
		)

	return (
		"You and Brooke gradually drifted "
		+ "apart as the semester came to an end."
	)

# ==================================================
# WEEKS 6-10 - LOCATION-BASED PROGRESSION
# ==================================================

var late_activity_progress: Dictionary = {}


func late_activity_done(
	activity_id: String,
	week: int = -1
) -> bool:
	if week == -1:
		week = current_week

	if not late_activity_progress.has(week):
		return false

	return activity_id in late_activity_progress[week]


func can_complete_late_activity(
	activity_id: String
) -> bool:
	if semester_finished:
		return false

	if current_week < 6 or current_week > 10:
		return false

	if has_late_event(current_week):
		return false

	if late_activity_done(activity_id):
		return false

	match current_week:
		6:
			if activity_id == "summit_message":
				return true

			if activity_id == "technical_challenge":
				return late_activity_done(
					"summit_message"
				)

		7:
			if activity_id == "project_study":
				return true

			if activity_id == "project_checkpoint":
				return late_activity_done(
					"project_study"
				)

		8:
			if activity_id == "brooke_message":
				return true

			if activity_id == "brooke_meeting":
				return late_activity_done(
					"brooke_message"
				)

		9:
			if activity_id == "interview_preparation":
				return true

			if activity_id == "career_interview":
				return late_activity_done(
					"interview_preparation"
				)

		10:
			if activity_id == "final_project_work":
				return true

			if activity_id == "final_submission":
				return late_activity_done(
					"final_project_work"
				)

	return false


func complete_late_activity(
	activity_id: String
) -> bool:
	if not can_complete_late_activity(activity_id):
		return false

	if not late_activity_progress.has(current_week):
		late_activity_progress[current_week] = []

	var activities: Array = late_activity_progress[
		current_week
	]

	activities.append(activity_id)

	print(
		"Week ", current_week,
		" activity completed: ", activity_id
	)

	return true


func late_week_requirements_met(
	week: int = -1
) -> bool:
	if week == -1:
		week = current_week

	match week:
		6:
			return (
				late_activity_done("summit_message", 6)
				and late_activity_done(
					"technical_challenge", 6
				)
			)

		7:
			return (
				late_activity_done("project_study", 7)
				and late_activity_done(
					"project_checkpoint", 7
				)
			)

		8:
			return (
				late_activity_done("brooke_message", 8)
				and late_activity_done(
					"brooke_meeting", 8
				)
			)

		9:
			return (
				late_activity_done(
					"interview_preparation", 9
				)
				and late_activity_done(
					"career_interview", 9
				)
			)

		10:
			return (
				late_activity_done(
					"final_project_work", 10
				)
				and late_activity_done(
					"final_submission", 10
				)
			)

	return false

# ==================================================
# BALANCED DIFFICULTY - RELATIONSHIP DISPLAY
# ==================================================

func get_carl_relationship_status() -> String:
	if carl_relationship >= 80:
		return "Best Friends"
	elif carl_relationship >= 60:
		return "Close Friends"
	elif carl_relationship >= 40:
		return "Friends"
	elif carl_relationship >= 20:
		return "Strained"
	else:
		return "Broken Friendship"


func get_carl_relationship_display() -> String:
	return (
		"Carl: %d/100 (%s)"
		% [
			carl_relationship,
			get_carl_relationship_status()
		]
	)

# ==================================================
# BALANCED DIFFICULTY - MONEY MANAGEMENT
# ==================================================

func can_afford(amount: int) -> bool:
	return money >= amount


func spend_money(amount: int) -> bool:
	if amount < 0:
		return false

	if not can_afford(amount):
		print(
			"Not enough money. Need $",
			amount,
			", have $",
			money
		)
		return false

	money -= amount
	return true


# ==================================================
# SAVE AND LOAD SYSTEM
# ==================================================

const SAVE_PATH: String = "user://semester_save.dat"
const SAVE_VERSION: int = 1

const SAVE_FIELDS := [
	"stress",
	"graduation_chance",
	"career_chance",
	"social_life",
	"money",

	"player_name",
	"player_skin_tone",
	"player_hairstyle",
	"player_hair_color",
	"player_outfit",

	"carl_relationship",
	"brooke_relationship",
	"brooke_phone_number",
	"brooke_text_sent",
	"brooke_date_planned",
	"brooke_temporarily_rejected",
	"brooke_romance_closed",

	"week3_party_completed",
	"week3_argument_completed",
	"week3_argument_choice",
	"week3_brooke_left",
	"carl_friendship_repair_needed",

	"brooke_proposal_unlocked",
	"brooke_proposal_completed",
	"brooke_proposal_accepted",

	"heard_carl_job_offer",
	"first_night_choice",
	"first_night_completed",
	"carl_invitation_answered",

	"week1_professor_completed",
	"week1_party_completed",
	"week1_evening_completed",

	"cs_project_progress",
	"cs_project_started",
	"cs_project_passed",
	"last_library_study_week",
	"last_weekly_activity_week",

	"week7_deadline_checked",
	"week10_deadline_checked",
	"week13_deadline_checked",

	"week7_deadline_missed",
	"week10_deadline_missed",
	"week13_deadline_missed",
	"missed_project_deadlines",

	"current_week",
	"current_day",
	"semester_finished",

	"weekly_main_choices",
	"weekly_activities",
	"completed_main_events",

	"campus_spawn_location",

	"week0_carl_met",
	"week0_advising_complete",
	"selected_courses",

	"week4_astronomy_completed",
	"week4_worked_with_brooke",
	"week4_invitation_completed",
	"week4_invitation_choice",

	"week5_carl_introduction_completed",
	"week5_carl_response",
	"week5_career_completed",
	"week5_attended_fair",
	"week5_portfolio_improved",
	"week5_summit_completed",
	"week5_harbor_completed",
	"week5_summit_choice",
	"week5_harbor_choice",

	"summit_recruiter_contact",
	"summit_challenge_assigned",

	"week6_challenge_completed",
	"week6_challenge_passed",
	"week6_career_completed",
	"week6_attempted_challenge",
	"week6_harbor_applied",
	"week6_harbor_application_strong",

	"alternate_employer_unlocked",
	"week9_interview_completed",
	"week12_hiring_decision_completed",

	"job_offer_received",
	"hired_company",
	"hiring_interview_attended",

	"late_week_choices",
	"late_activity_progress",
	"week8_date_choice",
	"week8_date_success",
	"final_project_submitted",
	"finals_completed"
]


func has_saved_game() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> bool:
	var save_data: Dictionary = {}

	save_data["version"] = SAVE_VERSION

	var player_data: Dictionary = {}

	for field in SAVE_FIELDS:
		player_data[field] = get(field)

	save_data["player_data"] = player_data

	var file := FileAccess.open(
		SAVE_PATH,
		FileAccess.WRITE
	)

	if file == null:
		push_error("Unable to create save file.")
		return false

	file.store_var(save_data, false)
	file.flush()

	var write_error := file.get_error()
	file.close()

	if write_error != OK:
		push_error("Unable to write save file.")
		return false

	print("==============================")
	print("GAME SAVED SUCCESSFULLY")
	print("Player: ", player_name)
	print("Week: ", current_week)
	print("CS Project: ", cs_project_progress, "%")
	print("==============================")

	return true


func load_game() -> bool:
	if not has_saved_game():
		print("No saved game found.")
		return false

	var file := FileAccess.open(
		SAVE_PATH,
		FileAccess.READ
	)

	if file == null:
		push_error("Unable to open save file.")
		return false

	var loaded_data: Variant = file.get_var(false)
	file.close()

	if not loaded_data is Dictionary:
		push_error("Invalid save file.")
		return false

	var save_data: Dictionary = loaded_data

	if save_data.get("version", -1) != SAVE_VERSION:
		push_error("Incompatible save version.")
		return false

	if not save_data.has("player_data"):
		push_error("Save file is missing player data.")
		return false

	if not save_data["player_data"] is Dictionary:
		push_error("Invalid player data.")
		return false

	var player_data: Dictionary = save_data["player_data"]

	# Validate all saved fields before restoring progress.
	for field in SAVE_FIELDS:
		if not player_data.has(field):
			push_error("Missing save field: " + field)
			return false

		if typeof(player_data[field]) != typeof(get(field)):
			push_error("Invalid save field: " + field)
			return false

	var saved_week: int = player_data["current_week"]

	if saved_week < 0 or saved_week > TOTAL_WEEKS:
		push_error("Invalid saved week.")
		return false

	# Restore the player's complete semester state.
	for field in SAVE_FIELDS:
		if field == "selected_courses":
			selected_courses.assign(player_data[field])
		else:
			set(field, player_data[field])

	print("==============================")
	print("GAME LOADED SUCCESSFULLY")
	print("Player: ", player_name)
	print("Week: ", current_week)
	print("CS Project: ", cs_project_progress, "%")
	print("==============================")

	get_tree().paused = false

	if semester_finished:
		get_tree().call_deferred(
			"change_scene_to_file",
			ENDING_SCENE
		)
	else:
		campus_spawn_location = "start"

		get_tree().call_deferred(
			"change_scene_to_file",
			"res://scenes/campus.tscn"
		)

	return true


func get_save_file_location() -> String:
	return ProjectSettings.globalize_path(SAVE_PATH)

# ==================================================
# DEVELOPER ENDING DEMONSTRATION
# ==================================================

const ENDING_DEMO_ENABLED: bool = true


func _input(event: InputEvent) -> void:
	if not ENDING_DEMO_ENABLED:
		return

	if not OS.is_debug_build():
		return

	if event is InputEventKey:
		if not event.pressed or event.echo:
			return

		if not event.ctrl_pressed:
			return

		match event.keycode:
			KEY_1:
				dev_show_ending(1)

			KEY_2:
				dev_show_ending(2)

			KEY_3:
				dev_show_ending(3)

			_:
				return

		get_viewport().set_input_as_handled()


func dev_show_ending(preset: int) -> void:
	if not ENDING_DEMO_ENABLED:
		return

	if not OS.is_debug_build():
		return

	if preset < 1 or preset > 3:
		return

	# Shared final semester state.
	current_week = TOTAL_WEEKS + 1
	current_day = 7
	semester_finished = false

	cs_project_started = true
	final_project_submitted = true
	finals_completed = true

	job_offer_received = false
	hired_company = ""

	brooke_relationship = 0
	brooke_date_planned = false
	brooke_romance_closed = false
	brooke_proposal_unlocked = false
	brooke_proposal_completed = false
	brooke_proposal_accepted = false
	week8_date_choice = 0
	week8_date_success = false

	match preset:

		1:
			# Graduate with a job offer.
			cs_project_progress = 100
			cs_project_passed = true
			graduation_chance = 85
			career_chance = 95
			social_life = 80
			stress = 25

			job_offer_received = true
			hired_company = "Summit Technologies"

			carl_relationship = 85
			brooke_relationship = 90
			brooke_date_planned = true
			brooke_proposal_unlocked = true
			week8_date_choice = 1
			week8_date_success = true

			print("DEMO: A New Beginning")

		2:
			# Graduate without a job offer.
			cs_project_progress = 100
			cs_project_passed = true
			graduation_chance = 75
			career_chance = 45
			social_life = 50
			stress = 45

			carl_relationship = 60

			print("DEMO: The Uncertain Future")

		3:
			# Fail to meet graduation requirements.
			cs_project_progress = 95
			cs_project_passed = false
			graduation_chance = 60
			career_chance = 35
			social_life = 30
			stress = 85

			carl_relationship = 25
			brooke_romance_closed = true

			print("DEMO: Graduation Delayed")

	# Use the game's existing semester ending logic.
	get_tree().paused = false
	check_semester_end()
