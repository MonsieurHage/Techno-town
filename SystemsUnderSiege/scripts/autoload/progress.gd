extends Node
## Player profile, local progress, topic mastery, badges and settings.
## Guest and account progress are stored in separate files and never mixed.

signal changed()
signal notification(text: String, duration: float)
signal badge_earned(badge_id: String)
signal mission_completed(mission_id: String, results: Dictionary)
signal settings_changed()
signal mode_changed(mode: String)

const GUEST_SAVE := "user://systems_under_siege_guest.json"
const ACCOUNT_CACHE := "user://systems_under_siege_account_cache.json"

var mode: String = "guest"
var display_name: String = "Guest Engineer"
var xp: int = 0
var level: int = 1
var score: int = 0
var unlocked_missions: Array[String] = ["m01_binary_gate"]
var completed_missions: Array[String] = []
var best_scores: Dictionary = {}
var badges: Array[String] = []
var topic_mastery: Dictionary = {}
var assessment_history: Array[Dictionary] = []
var answered_questions: Dictionary = {}
var settings: Dictionary = {
	"sensitivity": 0.0022,
	"invert_y": false,
	"master_volume": 0.9,
	"music_volume": 0.45,
	"sfx_volume": 0.9,
	"subtitles": true,
	"high_contrast": false,
	"large_text": false,
	"reduced_motion": false,
	"colour_patterns": true,
	"show_fps": false
}

var _dirty_for_cloud: bool = false


func _ready() -> void:
	setup_input()
	load_local()


func _process(_delta: float) -> void:
	if _dirty_for_cloud:
		_dirty_for_cloud = false
		var cloud := get_node_or_null("/root/Cloud")
		if cloud != null and cloud.has_method("queue_sync"):
			cloud.queue_sync()


func setup_input() -> void:
	_add_key("move_forward", KEY_W)
	_add_key("move_back", KEY_S)
	_add_key("move_left", KEY_A)
	_add_key("move_right", KEY_D)
	_add_key("sprint", KEY_SHIFT)
	_add_key("crouch", KEY_CTRL)
	_add_key("jump", KEY_SPACE)
	_add_key("interact", KEY_E)
	_add_key("pulse", MOUSE_BUTTON_LEFT, true)
	_add_key("flashlight", KEY_F)
	_add_key("pause", KEY_ESCAPE)
	_add_key("hint", KEY_H)
	_add_key("confirm", KEY_ENTER)


func _add_key(action: String, code: int, is_mouse: bool = false) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event: InputEvent = InputEventMouseButton.new() if is_mouse else InputEventKey.new()
	if is_mouse:
		(event as InputEventMouseButton).button_index = code
	else:
		(event as InputEventKey).physical_keycode = code
	InputMap.action_add_event(action, event)


func save_path() -> String:
	return ACCOUNT_CACHE if mode == "account" else GUEST_SAVE


func set_mode(new_mode: String) -> void:
	if new_mode == mode:
		return
	mode = "account" if new_mode == "account" else "guest"
	display_name = "" if mode == "account" else "Guest Engineer"
	load_local()
	mode_changed.emit(mode)
	changed.emit()


func load_local() -> void:
	var path := save_path()
	if not FileAccess.file_exists(path):
		_reset_progress_values()
		apply_settings()
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		push_warning("Could not parse local progress file: " + path)
		return
	if parser.data is Dictionary:
		_apply_data(parser.data)
	apply_settings()


func _reset_progress_values() -> void:
	xp = 0
	level = 1
	score = 0
	unlocked_missions = ["m01_binary_gate"]
	completed_missions.clear()
	best_scores.clear()
	badges.clear()
	topic_mastery.clear()
	assessment_history.clear()
	answered_questions.clear()


func save_local() -> void:
	var file := FileAccess.open(save_path(), FileAccess.WRITE)
	if file == null:
		push_warning("Could not write local progress file")
		return
	file.store_string(JSON.stringify(build_save_data(), "  "))
	changed.emit()


func build_save_data() -> Dictionary:
	return {
		"display_name": display_name,
		"xp": xp,
		"level": level,
		"score": score,
		"unlocked_missions": unlocked_missions,
		"completed_missions": completed_missions,
		"best_scores": best_scores,
		"badges": badges,
		"topic_mastery": topic_mastery,
		"assessment_history": assessment_history,
		"answered_questions": answered_questions,
		"settings": settings
	}


func _apply_data(data: Dictionary) -> void:
	xp = maxi(0, int(data.get("xp", xp)))
	level = maxi(1, int(data.get("level", level)))
	score = maxi(0, int(data.get("score", score)))
	var saved_name := String(data.get("display_name", ""))
	if not saved_name.is_empty():
		display_name = saved_name
	_load_string_array(data.get("unlocked_missions", []), unlocked_missions, ["m01_binary_gate"])
	_load_string_array(data.get("completed_missions", []), completed_missions, [])
	_load_string_array(data.get("badges", []), badges, [])
	if data.get("best_scores") is Dictionary:
		best_scores = (data["best_scores"] as Dictionary).duplicate(true)
	if data.get("topic_mastery") is Dictionary:
		topic_mastery = (data["topic_mastery"] as Dictionary).duplicate(true)
	if data.get("assessment_history") is Array:
		assessment_history.clear()
		for item in data["assessment_history"]:
			if item is Dictionary:
				assessment_history.append(item)
	if data.get("answered_questions") is Dictionary:
		answered_questions = (data["answered_questions"] as Dictionary).duplicate(true)
	if data.get("settings") is Dictionary:
		var incoming: Dictionary = data["settings"]
		for key in incoming.keys():
			if settings.has(key):
				settings[key] = incoming[key]


func _load_string_array(source: Variant, target: Array[String], fallback: Array[String]) -> void:
	target.clear()
	if source is Array and not source.is_empty():
		for value in source:
			target.append(String(value))
	else:
		for value in fallback:
			target.append(value)


func apply_cloud_profile(profile: Dictionary) -> void:
	var data: Dictionary = {}
	if profile.get("save_data") is Dictionary:
		data = (profile["save_data"] as Dictionary).duplicate(true)
	data["display_name"] = String(profile.get("display_name", display_name))
	data["xp"] = int(profile.get("xp", xp))
	data["level"] = int(profile.get("level", level))
	data["score"] = int(profile.get("score", score))
	_apply_data(data)
	save_local()
	changed.emit()


func xp_for_level(current_level: int) -> int:
	return 120 + (current_level - 1) * 90


func add_xp(amount: int, reason: String = "") -> void:
	if amount <= 0:
		return
	xp += amount
	while xp >= xp_for_level(level):
		xp -= xp_for_level(level)
		level += 1
		notification.emit("Level %d reached — %s" % [level, reason], 3.0)
	changed.emit()
	save_local()
	_dirty_for_cloud = true


func add_score(amount: int) -> void:
	score = maxi(0, score + amount)
	changed.emit()
	save_local()
	_dirty_for_cloud = true


func record_answer(q: Dictionary, correct: bool, attempts: int) -> Dictionary:
	var question_id := String(q.get("id", ""))
	var topic_id := String(q.get("topic", "unknown"))
	var prior := int(answered_questions.get(question_id, 0))
	var quality := 0
	if correct:
		quality = 2 if attempts <= 1 else 1
	var improved := quality > prior
	if improved:
		answered_questions[question_id] = quality
	var base_xp := int(q.get("xp", 20))
	var base_score := int(q.get("score", 25))
	var award_xp := 0
	var award_score := 0
	if improved and quality > 0:
		award_xp = base_xp if quality == 2 else int(round(float(base_xp) * 0.6))
		award_score = base_score if quality == 2 else int(round(float(base_score) * 0.6))
		add_xp(award_xp, "steady improvement")
		add_score(award_score)
	if not topic_mastery.has(topic_id):
		topic_mastery[topic_id] = {"attempts": 0, "correct": 0, "first_try": 0}
	var mastery: Dictionary = topic_mastery[topic_id]
	mastery["attempts"] = int(mastery.get("attempts", 0)) + 1
	if correct:
		mastery["correct"] = int(mastery.get("correct", 0)) + 1
		if attempts <= 1:
			mastery["first_try"] = int(mastery.get("first_try", 0)) + 1
	topic_mastery[topic_id] = mastery
	assessment_history.append({
		"question_id": question_id,
		"topic": topic_id,
		"objective": String(q.get("objective", "")),
		"correct": correct,
		"attempts": attempts,
		"at": Time.get_datetime_string_from_system()
	})
	if assessment_history.size() > 500:
		assessment_history = assessment_history.slice(-500)
	save_local()
	_dirty_for_cloud = true
	return {"xp": award_xp, "score": award_score, "quality": quality}


func mastery_percent(topic_id: String) -> int:
	if not topic_mastery.has(topic_id):
		return 0
	var data: Dictionary = topic_mastery[topic_id]
	var attempts := int(data.get("attempts", 0))
	if attempts <= 0:
		return 0
	return int(round(100.0 * float(int(data.get("correct", 0))) / float(attempts)))


func complete_mission(mission_id: String, results: Dictionary) -> Array[String]:
	var new_badges: Array[String] = []
	if not completed_missions.has(mission_id):
		completed_missions.append(mission_id)
	var next_id := Content.next_mission_id(mission_id)
	if not next_id.is_empty() and not unlocked_missions.has(next_id):
		unlocked_missions.append(next_id)
	var mission_score := int(results.get("score", 0))
	if mission_score > int(best_scores.get(mission_id, 0)):
		best_scores[mission_id] = mission_score

	_try_badge("first_contact", completed_missions.size() >= 1, new_badges)
	_try_badge("complete_" + mission_id, true, new_badges)
	_try_badge("quick_thinker", int(results.get("first_try", 0)) >= 5, new_badges)
	_try_badge("second_chance", bool(results.get("recovered", false)), new_badges)
	_try_badge("clean_sweep", bool(results.get("all_drones_disabled", false)) and int(results.get("stability", 100)) > 0, new_badges)
	_try_badge("systems_engineer", completed_missions.size() >= 5, new_badges)
	_try_badge("code_repairer", mission_id == "m08_python_lab", new_badges)
	_try_badge("query_master", mission_id == "m09_record_vault", new_badges)
	_try_badge("logic_guardian", mission_id == "m10_logic_shield", new_badges)
	_try_badge("full_systems", completed_missions.size() >= Content.missions.size(), new_badges)

	save_local()
	_dirty_for_cloud = true
	mission_completed.emit(mission_id, results)
	return new_badges


func _try_badge(badge_id: String, condition: bool, collected: Array[String]) -> void:
	if not condition or badges.has(badge_id) or Content.badge(badge_id).is_empty():
		return
	badges.append(badge_id)
	collected.append(badge_id)
	badge_earned.emit(badge_id)


func set_setting(key: String, value: Variant) -> void:
	if not settings.has(key):
		return
	settings[key] = value
	apply_settings()
	save_local()
	settings_changed.emit()


func apply_settings() -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("apply_volumes"):
		audio.apply_volumes()
	var main := get_node_or_null("/root/Main")
	if main != null and main.has_method("apply_accessibility"):
		main.apply_accessibility()
