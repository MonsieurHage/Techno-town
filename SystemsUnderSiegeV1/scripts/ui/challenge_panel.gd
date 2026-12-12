class_name ChallengePanel
extends PanelContainer
## Learning challenge shown when a console is activated.
## Wrong answers never end the mission: they reveal a hint and allow a retry.
## Question content comes from data/questions.json through the Content autoload.
## Answer cards are real toggle buttons with a clear selected state. Decorative
## containers and labels ignore the mouse so they never cover an answer card.

signal finished(station: Dictionary, accepted: bool)

var main: Node = null
var station: Dictionary = {}
var questions: Array[Dictionary] = []
var facility: Node = null

var _index: int = 0
var _attempts: int = 0
var _current: Dictionary = {}
var _answer_controls: Dictionary = {}
var _answer_edits: Array[LineEdit] = []
var _answer_buttons: Array[Button] = []
var _focusables: Array[Control] = []
var _submit_button: Button = null
var _leave_button: Button = null
var _continue_button: Button = null
var _selected_mcq: String = ""

var question_box: VBoxContainer = null
var _feedback: Label = null
var _action_row: HBoxContainer = null
var _progress_label: Label = null


func setup(main_node: Node, station_data: Dictionary, facility_node: Node) -> void:
	main = main_node
	station = station_data.duplicate(true)
	facility = facility_node
	questions = Content.questions_for_station(station)

	# This panel is the modal layer; it blocks the world but lets its own
	# interactive children receive clicks.
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	custom_minimum_size = Vector2(900, 650)
	add_theme_stylebox_override("panel", UITheme.make_style(Color("#071b2b"), Color("#39e6ff"), 16, 3))
	offset_left = 60
	offset_top = 40
	offset_right = -60
	offset_bottom = -40

	var outer := VBoxContainer.new()
	_decorative(outer)
	outer.add_theme_constant_override("separation", 12)
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.offset_left = 18
	outer.offset_right = -18
	outer.offset_top = 16
	outer.offset_bottom = -16
	add_child(outer)

	var header := HBoxContainer.new()
	_decorative(header)
	outer.add_child(header)
	var topic_id := String(station.get("topic", station.get("mission_topic", "")))
	var title := UITheme.label("%s — %s" % [String(station.get("label", "Learning Console")), String(station.get("action", "Restore system"))],
		UITheme.scaled_size(26), Content.topic_colour(topic_id), true)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_decorative(title)
	header.add_child(title)
	_progress_label = UITheme.label("", UITheme.scaled_size(15), Color("#ffc857"))
	_decorative(_progress_label)
	header.add_child(_progress_label)

	question_box = VBoxContainer.new()
	_decorative(question_box)
	question_box.add_theme_constant_override("separation", 10)
	outer.add_child(question_box)

	_feedback = UITheme.multiline("", UITheme.scaled_size(17), Color("#5cffb1"))
	_decorative(_feedback)
	_feedback.custom_minimum_size.y = 64
	outer.add_child(_feedback)

	_action_row = HBoxContainer.new()
	_decorative(_action_row)
	_action_row.add_theme_constant_override("separation", 10)
	outer.add_child(_action_row)
	_leave_button = UITheme.big_button("Leave console", "ghost",
		bool(Progress.settings.get("high_contrast", false)))
	_leave_button.custom_minimum_size = Vector2(170, 46)
	_leave_button.pressed.connect(_leave)
	_action_row.add_child(_leave_button)

	if questions.is_empty():
		_feedback.text = "This console has no questions yet. The system is restored automatically."
		_leave()
		return
	_show_question()


func _decorative(control: Control) -> void:
	## Labels, panels and layout containers must never steal a click from a button.
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _interactive(control: Control) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_STOP
	control.focus_mode = Control.FOCUS_ALL


func _clear_question_area() -> void:
	# Remove immediately as well as queueing free, so stale cards cannot cover
	# the new question for the rest of the frame.
	for child in question_box.get_children():
		question_box.remove_child(child)
		child.queue_free()
	_answer_controls.clear()
	_answer_edits.clear()
	_answer_buttons.clear()
	_selected_mcq = ""
	_submit_button = null


func _show_question() -> void:
	_clear_question_area()
	_focusables.clear()
	_continue_button = null
	_attempts = 0
	_current = questions[_index]
	_progress_label.text = "Question %d of %d" % [_index + 1, questions.size()]
	_feedback.text = "Choose or type your answer. You can retry as many times as you need."
	_feedback.add_theme_color_override("font_color", Color("#9fb7cc"))

	var objective := UITheme.label("Learning objective: " + String(_current.get("objective", "")),
		UITheme.scaled_size(14), Color("#ffc857"))
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_decorative(objective)
	question_box.add_child(objective)

	var prompt := UITheme.multiline(String(_current.get("prompt", "")), UITheme.scaled_size(21), Color("#eaf6ff"))
	_decorative(prompt)
	question_box.add_child(prompt)
	var context := String(_current.get("context", ""))
	if not context.is_empty():
		var context_label := UITheme.multiline("Context: " + context, UITheme.scaled_size(16), Color("#9fb7cc"))
		_decorative(context_label)
		question_box.add_child(context_label)

	var kind := String(_current.get("type", "mcq"))
	match kind:
		"mcq":
			_build_mcq()
		"match":
			_build_match()
		"truth":
			_build_truth()
		"input", "code", "sql":
			_build_text_answer(kind)
		_:
			_build_text_answer("input")

	_submit_button = UITheme.big_button("Check answer", "primary",
		bool(Progress.settings.get("high_contrast", false)))
	_submit_button.custom_minimum_size = Vector2(210, 48)
	_submit_button.pressed.connect(_submit)
	question_box.add_child(_submit_button)

	_refresh_focusables()
	_grab_initial_focus()


func _build_mcq() -> void:
	var grid := GridContainer.new()
	_decorative(grid)
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	question_box.add_child(grid)
	var options: Array = _current.get("options", [])
	for option in options:
		if not (option is Dictionary):
			continue
		var data: Dictionary = option
		var button := Button.new()
		var base_text := "%s  %s" % [String(data.get("symbol", "◇")), String(data.get("text", ""))]
		button.text = base_text
		button.set_meta("base_text", base_text)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(390, 56)
		button.toggle_mode = true
		UITheme.apply_button(button, "ghost", bool(Progress.settings.get("high_contrast", false)))
		# Selected cards keep the same sci-fi style but gain a green fill and tick.
		button.add_theme_stylebox_override("pressed",
			UITheme.make_style(Color("#124b57"), Color("#5cffb1"), 8, 2))
		button.add_theme_color_override("font_pressed_color", Color("#ffffff"))
		_interactive(button)
		var choice := String(data.get("id", ""))
		button.pressed.connect(_select_mcq.bind(choice, button))
		grid.add_child(button)
		_answer_buttons.append(button)


func _select_mcq(choice: String, selected: Button) -> void:
	## Called by every answer card's pressed signal. Only one card stays selected.
	_answer_controls["mcq"] = choice
	_selected_mcq = choice
	for button in _answer_buttons:
		if not is_instance_valid(button):
			continue
		button.button_pressed = button == selected
		var base := String(button.get_meta("base_text", button.text))
		button.text = ("✓ " if button == selected else "") + base
	var label_text := String(selected.get_meta("base_text", selected.text))
	_feedback.add_theme_color_override("font_color", Color("#5cffb1"))
	_feedback.text = "Selected: %s — press Check answer or Enter." % label_text
	Audio.play("ui_hover", 0.4)


func _build_match() -> void:
	var pairs: Array = _current.get("pairs", [])
	var rights: Array[String] = []
	for pair in pairs:
		if pair is Dictionary:
			rights.append(String((pair as Dictionary).get("right", "")))
	for pair in pairs:
		if not (pair is Dictionary):
			continue
		var data: Dictionary = pair
		var row := HBoxContainer.new()
		_decorative(row)
		row.custom_minimum_size.y = 48
		row.add_theme_constant_override("separation", 12)
		var left := UITheme.multiline(String(data.get("left", "")), UITheme.scaled_size(17), Color("#39e6ff"))
		_decorative(left)
		left.custom_minimum_size = Vector2(235, 44)
		row.add_child(left)
		var dropdown := OptionButton.new()
		dropdown.custom_minimum_size = Vector2(485, 44)
		dropdown.add_theme_font_size_override("font_size", UITheme.scaled_size(16))
		for i in rights.size():
			dropdown.add_item("%s  %s" % [_symbol_for(i), rights[i]], i)
		dropdown.selected = -1
		_interactive(dropdown)
		var key := String(data.get("left", ""))
		var choices := rights.duplicate()
		dropdown.item_selected.connect(func(index: int) -> void:
			if index >= 0 and index < choices.size():
				_answer_controls[key] = String(choices[index])
		)
		row.add_child(dropdown)
		question_box.add_child(row)


func _build_truth() -> void:
	var columns: Array = _current.get("columns", [])
	var rows: Array = _current.get("rows", [])
	var grid := GridContainer.new()
	_decorative(grid)
	grid.columns = columns.size()
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 5)
	question_box.add_child(grid)
	for column in columns:
		var heading := UITheme.label(String(column), UITheme.scaled_size(15), Color("#39e6ff"), true)
		_decorative(heading)
		heading.custom_minimum_size = Vector2(150, 30)
		grid.add_child(heading)
	for i in rows.size():
		var row: Dictionary = rows[i]
		var inputs: Array = row.get("inputs", [])
		for value in inputs:
			var cell := UITheme.label(String(value), UITheme.scaled_size(18), Color("#eaf6ff"))
			_decorative(cell)
			cell.custom_minimum_size = Vector2(150, 38)
			grid.add_child(cell)
		var edit := LineEdit.new()
		edit.custom_minimum_size = Vector2(150, 38)
		edit.placeholder_text = "0 or 1"
		edit.add_theme_font_size_override("font_size", UITheme.scaled_size(16))
		_interactive(edit)
		edit.text_changed.connect(_on_truth_text.bind(i))
		grid.add_child(edit)
		_answer_edits.append(edit)


func _on_truth_text(value: String, row_index: int) -> void:
	_answer_controls[str(row_index)] = value


func _build_text_answer(kind: String) -> void:
	var starter := String(_current.get("starter", ""))
	if not starter.is_empty():
		var starter_label := UITheme.multiline("Starting point: " + starter.replace("\n", "   /   "),
			UITheme.scaled_size(15), Color("#9fb7cc"))
		_decorative(starter_label)
		question_box.add_child(starter_label)
	if kind == "input":
		var line := LineEdit.new()
		line.custom_minimum_size = Vector2(0, 48)
		line.placeholder_text = "Type your answer here"
		line.add_theme_font_size_override("font_size", UITheme.scaled_size(16))
		_interactive(line)
		line.text_changed.connect(_on_text_changed)
		question_box.add_child(line)
		return
	var text_edit := TextEdit.new()
	text_edit.custom_minimum_size = Vector2(0, 120)
	text_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	text_edit.add_theme_font_size_override("font_size", UITheme.scaled_size(16))
	_interactive(text_edit)
	text_edit.text_changed.connect(func() -> void: _answer_controls["text"] = text_edit.get_text())
	question_box.add_child(text_edit)


func _on_text_changed(value: String) -> void:
	_answer_controls["text"] = value


func _symbol_for(index: int) -> String:
	var symbols := ["◇", "□", "△", "○", "✦", "▣"]
	return symbols[index % symbols.size()]


func _refresh_focusables() -> void:
	_focusables.clear()
	_collect_focusables(self)


func _collect_focusables(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			var control := child as Control
			if _is_focusable(control):
				_focusables.append(control)
		_collect_focusables(child)


func _is_focusable(control: Control) -> bool:
	if control.focus_mode == Control.FOCUS_NONE or not is_instance_valid(control):
		return false
	if control is Button and (control as Button).disabled:
		return false
	if control is OptionButton and (control as OptionButton).disabled:
		return false
	return true


func _grab_initial_focus() -> void:
	for control in _focusables:
		if _is_focusable(control):
			control.grab_focus()
			return


func _move_focus(forward: bool) -> void:
	if _focusables.is_empty():
		return
	var current := get_viewport().gui_get_focus_owner()
	var start := 0 if forward else _focusables.size() - 1
	for i in _focusables.size():
		if _focusables[i] == current:
			start = i
			break
	var step := 1 if forward else -1
	for offset in range(1, _focusables.size() + 1):
		var index := wrapi(start + step * offset, 0, _focusables.size())
		if _is_focusable(_focusables[index]):
			_focusables[index].grab_focus()
			return


func _input(event: InputEvent) -> void:
	## Keyboard input is handled before GUI controls consume Enter as ui_accept:
	## Tab/arrows move focus, Space selects, and Enter always checks the answer.
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed:
		return
	var focus := get_viewport().gui_get_focus_owner()
	var key := key_event.keycode
	if key == KEY_TAB:
		_move_focus(not key_event.shift_pressed)
		get_viewport().set_input_as_handled()
		return
	if key in [KEY_UP, KEY_LEFT, KEY_DOWN, KEY_RIGHT]:
		# Let text fields and dropdowns use arrows for their own content.
		if focus is LineEdit or focus is TextEdit or focus is OptionButton:
			return
		_move_focus(key == KEY_DOWN or key == KEY_RIGHT)
		get_viewport().set_input_as_handled()
		return
	if key == KEY_SPACE:
		# Space activates the focused answer card or button. Text fields keep
		# their normal space key, and dropdowns keep their popup behaviour.
		if focus is LineEdit or focus is TextEdit or focus is OptionButton:
			return
		if focus is Button and not (focus as Button).disabled:
			(focus as Button).pressed.emit()
			get_viewport().set_input_as_handled()
		return
	if key == KEY_ENTER or key == KEY_KP_ENTER:
		if focus is TextEdit:
			return  # Enter inserts a new line in code answers.
		if focus == _continue_button:
			_advance()
		elif focus == _leave_button:
			_leave()
		else:
			_submit()
		get_viewport().set_input_as_handled()


func _collect_submission() -> Variant:
	var kind := String(_current.get("type", "mcq"))
	match kind:
		"mcq":
			return String(_answer_controls.get("mcq", ""))
		"input", "code", "sql":
			return String(_answer_controls.get("text", ""))
		"match", "truth":
			return _answer_controls.duplicate(true)
	return ""


func _has_answer() -> bool:
	var kind := String(_current.get("type", "mcq"))
	match kind:
		"mcq":
			return not String(_answer_controls.get("mcq", "")).is_empty()
		"match":
			for pair in _current.get("pairs", []):
				if not (pair is Dictionary):
					continue
				var key := String((pair as Dictionary).get("left", ""))
				if String(_answer_controls.get(key, "")).is_empty():
					return false
			return true
		"truth":
			var rows: Array = _current.get("rows", [])
			for i in rows.size():
				if String(_answer_controls.get(str(i), "")).is_empty():
					return false
			return true
		_:
			return not String(_answer_controls.get("text", "")).strip_edges().is_empty()


func _missing_answer_message() -> String:
	var kind := String(_current.get("type", "mcq"))
	match kind:
		"mcq":
			return "Select an answer card first, then press Check answer or Enter."
		"match":
			return "Choose a right-hand answer for every row before checking."
		"truth":
			return "Fill in every output cell before checking."
		_:
			return "Type an answer first, then press Check answer or Enter."


func _submit() -> void:
	if not _has_answer():
		_feedback.add_theme_color_override("font_color", Color("#ffc857"))
		_feedback.text = _missing_answer_message()
		Audio.play("ui_error", 0.5)
		return
	_attempts += 1
	var correct := Content.check_answer(_current, _collect_submission())
	var question_id := String(_current.get("id", ""))
	if correct:
		var award: Dictionary = Progress.record_answer(_current, true, _attempts)
		if facility != null and facility.has_method("record_answer_result"):
			facility.record_answer_result(_current, true, _attempts, int(award.get("score", 0)))
		Audio.play("correct")
		_feedback.add_theme_color_override("font_color", Color("#5cffb1"))
		_feedback.text = "Correct! " + String(_current.get("explanation", "Well done."))
		_show_next_button()
	else:
		Audio.play("wrong")
		_feedback.add_theme_color_override("font_color", Color("#ffc857"))
		var hint := String(_current.get("hint", "Review the context and try again."))
		var extra := ""
		if _attempts >= 2:
			extra = " Teaching note: " + String(_current.get("explanation", ""))
		_feedback.text = "Not quite — try again. Hint: %s%s" % [hint, extra]
		Progress.notification.emit("Question %s needs another attempt. Read the hint." % question_id, 2.0)


func _show_next_button() -> void:
	for child in _action_row.get_children():
		if child is Button and (child as Button).text == "Continue":
			return
	_continue_button = UITheme.big_button("Continue", "success",
		bool(Progress.settings.get("high_contrast", false)))
	_continue_button.custom_minimum_size = Vector2(210, 48)
	_continue_button.pressed.connect(_advance)
	_action_row.add_child(_continue_button)
	_refresh_focusables()


func _advance() -> void:
	_index += 1
	if _index >= questions.size():
		_finish(true)
		return
	_show_question()


func _leave() -> void:
	_finish(false)


func _finish(accepted: bool) -> void:
	finished.emit(station, accepted)
	queue_free()
