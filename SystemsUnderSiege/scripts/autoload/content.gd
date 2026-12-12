extends Node
## Loads all editable syllabus content from res://data.
## Teachers can change JSON files without touching game code.

const TOPICS_PATH := "res://data/topics.json"
const MISSIONS_PATH := "res://data/missions.json"
const QUESTIONS_PATH := "res://data/questions.json"
const BADGES_PATH := "res://data/badges.json"
const LESSONS_PATH := "res://data/lessons.json"

var topics: Array[Dictionary] = []
var missions: Array[Dictionary] = []
var questions: Array[Dictionary] = []
var badges: Array[Dictionary] = []
var lessons: Array[Dictionary] = []

var _topics_by_id: Dictionary = {}
var _missions_by_id: Dictionary = {}
var _questions_by_id: Dictionary = {}
var _badges_by_id: Dictionary = {}
var _lessons_by_id: Dictionary = {}


func _ready() -> void:
	topics = _load_array(TOPICS_PATH)
	missions = _load_array(MISSIONS_PATH)
	questions = _load_array(QUESTIONS_PATH)
	badges = _load_array(BADGES_PATH)
	lessons = _load_array(LESSONS_PATH)
	_sort_topics()
	_sort_missions()
	for item in topics:
		_topics_by_id[String(item.get("id", ""))] = item
	for item in missions:
		_missions_by_id[String(item.get("id", ""))] = item
	for item in questions:
		_questions_by_id[String(item.get("id", ""))] = item
	for item in badges:
		_badges_by_id[String(item.get("id", ""))] = item
	for item in lessons:
		_lessons_by_id[String(item.get("topic", ""))] = item
	if topics.is_empty() or missions.is_empty() or questions.is_empty() or lessons.is_empty():
		push_error("Content data did not load. Check the JSON files in res://data.")


func _sort_topics() -> void:
	## Topic 1 to 10 always matches the published Cambridge 0478 order.
	topics.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("number", 0)) < int(b.get("number", 0))
	)


func _sort_missions() -> void:
	## The campaign order follows the ten syllabus areas, whatever the JSON order.
	missions.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("number", 0)) < int(b.get("number", 0))
	)


func _load_array(path: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not FileAccess.file_exists(path):
		push_error("Missing content file: " + path)
		return result
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Cannot open: " + path)
		return result
	var parser := JSON.new()
	var error := parser.parse(file.get_as_text())
	if error != OK:
		push_error("Invalid JSON in %s: %s" % [path, parser.get_error_message()])
		return result
	if not (parser.data is Array):
		push_error("Expected an array in: " + path)
		return result
	for item in parser.data:
		if item is Dictionary:
			result.append(item)
	return result


func topic(topic_id: String) -> Dictionary:
	return _topics_by_id.get(topic_id, {})


func topic_name(topic_id: String) -> String:
	var data := topic(topic_id)
	return String(data.get("name", "Unknown topic"))


func topic_colour(topic_id: String) -> Color:
	var data := topic(topic_id)
	return Color(String(data.get("colour", "#35d7ff")))


func topic_symbol(topic_id: String) -> String:
	var data := topic(topic_id)
	return String(data.get("symbol", "◆"))


func mission(mission_id: String) -> Dictionary:
	return _missions_by_id.get(mission_id, {})


func next_mission_id(mission_id: String) -> String:
	for i in missions.size():
		if String(missions[i].get("id", "")) == mission_id:
			if i + 1 < missions.size():
				return String(missions[i + 1].get("id", ""))
			break
	return ""


func question(question_id: String) -> Dictionary:
	return _questions_by_id.get(question_id, {})


func questions_for_station(station: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for qid in station.get("questions", []):
		var q := question(String(qid))
		if not q.is_empty():
			result.append(q)
	return result


func badge(badge_id: String) -> Dictionary:
	return _badges_by_id.get(badge_id, {})


func lesson(topic_id: String) -> Dictionary:
	return _lessons_by_id.get(topic_id, {})


func questions_for_topic(topic_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in questions:
		if String(item.get("topic", "")) == topic_id:
			result.append(item)
	return result


func all_badges() -> Array[Dictionary]:
	return badges


func normalise(value: String) -> String:
	var text := value.strip_edges().to_lower()
	text = text.replace("\r", " ")
	text = text.replace("\n", " ")
	text = text.replace("\t", " ")
	text = text.replace("’", "'")
	text = text.replace("‘", "'")
	text = text.trim_suffix(";").strip_edges()
	while text.contains("  "):
		text = text.replace("  ", " ")
	return text


func check_answer(q: Dictionary, submission: Variant) -> bool:
	var kind := String(q.get("type", "mcq"))
	match kind:
		"mcq":
			return String(submission) == String(q.get("answer", ""))
		"input", "code", "sql":
			var player_text := normalise(String(submission))
			for accepted in q.get("answers", []):
				if normalise(String(accepted)) == player_text:
					return true
			return false
		"match":
			if not (submission is Dictionary):
				return false
			var answers: Dictionary = submission
			for pair in q.get("pairs", []):
				var left := String(pair.get("left", ""))
				if String(answers.get(left, "")) != String(pair.get("right", "")):
					return false
			return true
		"truth":
			if not (submission is Dictionary):
				return false
			var outputs: Dictionary = submission
			var rows: Array = q.get("rows", [])
			for i in rows.size():
				var row: Dictionary = rows[i]
				if String(outputs.get(str(i), "")) != String(row.get("answer", "")):
					return false
			return true
	return false
