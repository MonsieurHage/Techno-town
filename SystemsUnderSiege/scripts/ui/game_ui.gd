class_name GameUI
extends Control
## All menus, HUD, learning panels and pause/results screens.
## Screens are built procedurally so no external scene or asset files are needed.

const HUDScript = preload("res://scripts/ui/hud.gd")
const ChallengeScript = preload("res://scripts/ui/challenge_panel.gd")
const BackdropScript = preload("res://scripts/ui/title_backdrop.gd")

var main: Node = null
var screen_root: Control = null
var hud: Control = null
var pause_overlay: Control = null
var challenge: Control = null
var current_screen: String = ""
var current_mission: Dictionary = {}

var _cloud_status_label: Label = null
var _account_status_label: Label = null
var _leaderboard_label: Label = null
var _confirmation_overlay: Control = null
var _message_overlay: Control = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_root = Control.new()
	screen_root.name = "ScreenRoot"
	screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(screen_root)


func set_main(node: Node) -> void:
	main = node


func _clear_screen() -> void:
	for child in screen_root.get_children():
		screen_root.remove_child(child)
		child.queue_free()
	_free_overlay(_confirmation_overlay)
	_free_overlay(_message_overlay)
	_confirmation_overlay = null
	_message_overlay = null
	hud = null
	pause_overlay = null
	challenge = null
	_cloud_status_label = null
	_account_status_label = null
	_leaderboard_label = null


func _button(text: String, kind: String, target: Callable, width: float = 230.0, height: float = 52.0) -> Button:
	var button := UITheme.big_button(text, kind, bool(Progress.settings.get("high_contrast", false)))
	button.custom_minimum_size = Vector2(width, height)
	var action := target
	button.pressed.connect(func() -> void:
		Audio.unlock()
		action.call()
	)
	return button


func _backdrop() -> Control:
	var backdrop := BackdropScript.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen_root.add_child(backdrop)
	return backdrop


func _centered_panel(width: float, height: float) -> PanelContainer:
	var panel := UITheme.panel(Color(0.02, 0.08, 0.14, 0.94), Color("#2c5d7c"), 16)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -width * 0.5
	panel.offset_right = width * 0.5
	panel.offset_top = -height * 0.5
	panel.offset_bottom = height * 0.5
	panel.custom_minimum_size = Vector2(width, height)
	screen_root.add_child(panel)
	return panel


func _scroller(parent: Control) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 420)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	return scroll


func _status_bar(message: String) -> Label:
	var label := UITheme.multiline(message, UITheme.scaled_size(14), Color("#9fb7cc"))
	label.custom_minimum_size.x = 680
	return label


func apply_accessibility() -> void:
	# Rebuild menus to apply contrast and text-size changes, but never while
	# the player is typing in settings or answering a challenge.
	if current_screen == "settings" or current_screen == "challenge" or current_screen == "mission":
		return
	match current_screen:
		"title":
			show_title()
		"missions":
			show_mission_select()
		"progress":
			show_progress()
		"accounts":
			show_accounts()
		"results":
			show_title()
		"howto":
			show_how_to_play()


func show_title() -> void:
	current_screen = "title"
	_clear_screen()
	_backdrop()
	var panel := _centered_panel(760, 700)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var title := UITheme.label("IGCSE COMPUTING:", UITheme.scaled_size(43), Color("#39e6ff"), true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var subtitle := UITheme.label("SYSTEMS UNDER SIEGE", UITheme.scaled_size(35), Color("#ff4fd8"), true)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(subtitle)
	var strap := UITheme.label("Cambridge IGCSE Computer Science 0478  ·  2026–2028",
		UITheme.scaled_size(16), Color("#ffc857"))
	strap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(strap)
	box.add_child(UITheme.multiline(
		"Rogue maintenance programs have taken the facility. Restore each system with a non-lethal Logic Pulse,\n"
		+ "solve the consoles, and master all ten syllabus areas.",
		UITheme.scaled_size(17), Color("#eaf6ff")))

	box.add_child(_button("PLAY AS GUEST", "primary", func() -> void: show_mission_select(), 420, 56))
	box.add_child(_button("CLOUD ACCOUNT", "accent", func() -> void: show_accounts(), 420, 52))
	box.add_child(_button("PROGRESS & SYLLABUS MAP", "ghost", func() -> void: show_progress(), 420, 48))
	box.add_child(_button("SETTINGS & ACCESSIBILITY", "ghost", func() -> void: show_settings(), 420, 48))
	box.add_child(_button("HOW TO PLAY", "ghost", func() -> void: show_how_to_play(), 420, 48))
	box.add_child(_button("ENABLE AUDIO", "success", func() -> void: Audio.unlock(); Progress.notification.emit("Audio enabled.", 2.0), 420, 46))
	box.add_child(_button("QUIT GAME", "danger", func() -> void: _ask_quit_game(), 420, 46))

	_cloud_status_label = _status_bar(Cloud.last_message)
	box.add_child(_cloud_status_label)
	var mode := UITheme.label("Mode: guest demo — progress stays on this device", UITheme.scaled_size(13), Color("#ffc857"))
	mode.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(mode)


func show_mission_select() -> void:
	current_screen = "missions"
	_clear_screen()
	_backdrop()
	var panel := _centered_panel(1080, 720)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var heading := UITheme.label("MISSION MAP — TEN SYSTEMS UNDER SIEGE", UITheme.scaled_size(28), Color("#39e6ff"), true)
	box.add_child(heading)
	box.add_child(UITheme.multiline("Study the illustrated guide before playing. Each module has 12 questions across three consoles; answer all of them correctly to restore the system. Hints and retries are available. Complete a mission to unlock the next one.",
		UITheme.scaled_size(15), Color("#9fb7cc")))
	var scroll := _scroller(box)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)
	for mission in Content.missions:
		grid.add_child(_mission_card(mission))
	var footer := HBoxContainer.new()
	footer.add_child(_button("BACK TO TITLE", "ghost", func() -> void: show_title(), 200, 46))
	footer.add_child(_button("PROGRESS", "accent", func() -> void: show_progress(), 180, 46))
	box.add_child(footer)


func _mission_card(mission: Dictionary) -> Control:
	var id := String(mission.get("id", ""))
	var topic_id := String(mission.get("topic", ""))
	var unlocked := Progress.unlocked_missions.has(id)
	var completed := Progress.completed_missions.has(id)
	var colour := Content.topic_colour(topic_id)
	var topic_data := Content.topic(topic_id)
	var order := int(topic_data.get("number", int(mission.get("number", 0))))
	var card := UITheme.panel(Color("#0c2135"), colour if unlocked else Color("#2a4153"), 12)
	card.custom_minimum_size = Vector2(490, 205)
	var box := VBoxContainer.new()
	card.add_child(box)
	var heading := UITheme.label("MISSION %d — %s" % [order, String(mission.get("title", ""))],
		UITheme.scaled_size(19), colour if unlocked else Color("#7f95a5"), true)
	box.add_child(heading)
	var flags := ""
	if completed:
		flags += "  ✓ RESTORED"
	elif unlocked:
		flags += "  ◇ AVAILABLE"
	else:
		flags += "  ▣ LOCKED"
	var detail := UITheme.label("%d. %s %s · %s%s" % [order, Content.topic_symbol(topic_id),
		Content.topic_name(topic_id), String(mission.get("difficulty", "")), flags],
		UITheme.scaled_size(14), Color("#9fb7cc"))
	box.add_child(detail)
	var best := int(Progress.best_scores.get(id, 0))
	box.add_child(UITheme.label("Best score: %d" % best, UITheme.scaled_size(13), Color("#ffc857")))
	box.add_child(UITheme.label("12 module questions · Illustrated study guide", UITheme.scaled_size(13), Color("#9fb7cc")))
	var brief_lines: Array = mission.get("briefing", [])
	var brief := String(brief_lines[0]) if not brief_lines.is_empty() else ""
	box.add_child(UITheme.multiline(brief, UITheme.scaled_size(14), Color("#eaf6ff")))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	var study := _button("STUDY MODULE", "accent",
		func() -> void: show_study_guide(topic_id, id), 190, 42)
	actions.add_child(study)
	var button: Button
	if unlocked:
		button = _button("START MISSION" if not completed else "REPLAY MISSION", "primary",
			func() -> void: _start_mission(id), 240, 42)
	else:
		button = _button("LOCKED", "ghost", func() -> void:
			Progress.notification.emit("Restore earlier missions to unlock this system.", 2.5), 180, 42)
		button.disabled = true
	actions.add_child(button)
	box.add_child(actions)
	return card


func _start_mission(id: String) -> void:
	if main != null and main.has_method("start_mission"):
		main.start_mission(id)


func show_study_guide(topic_id: String, mission_id: String) -> void:
	current_screen = "lesson"
	_clear_screen()
	_backdrop()
	var lesson := Content.lesson(topic_id)
	var panel := _centered_panel(1120, 720)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	panel.add_child(box)
	box.add_child(UITheme.label("STUDY GUIDE — %s" % Content.topic_name(topic_id),
		UITheme.scaled_size(28), Content.topic_colour(topic_id), true))
	box.add_child(UITheme.multiline(String(lesson.get("subtitle", "Key ideas and a worked visual example")),
		UITheme.scaled_size(15), Color("#9fb7cc")))
	box.add_child(UITheme.multiline("Module check: answer all 12 questions across three consoles. You can use hints, review the explanations and retry before moving on.",
		UITheme.scaled_size(14), Color("#ffc857")))
	var scroll := _scroller(box)
	scroll.custom_minimum_size.y = 500
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)
	content.add_child(UITheme.label("VISUAL MODEL", UITheme.scaled_size(18), Color("#ffc857"), true))
	var diagram := HBoxContainer.new()
	diagram.add_theme_constant_override("separation", 7)
	content.add_child(diagram)
	var steps: Array = lesson.get("diagram", [])
	for i in steps.size():
		var step := UITheme.panel(Color("#0d2b43"), Content.topic_colour(topic_id), 9)
		step.custom_minimum_size = Vector2(140, 74)
		var label := UITheme.multiline(String(steps[i]), UITheme.scaled_size(15), Color("#eaf6ff"))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		step.add_child(label)
		diagram.add_child(step)
		if i < steps.size() - 1:
			var arrow := UITheme.label("→", UITheme.scaled_size(24), Color("#39e6ff"), true)
			arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			diagram.add_child(arrow)
	var caption := UITheme.multiline(String(lesson.get("caption", "Follow the information through each stage.")),
		UITheme.scaled_size(14), Color("#9fb7cc"))
	content.add_child(caption)
	content.add_child(UITheme.label("CORE IDEAS", UITheme.scaled_size(18), Color("#ffc857"), true))
	for idea in lesson.get("ideas", []):
		content.add_child(UITheme.multiline("• " + String(idea), UITheme.scaled_size(16), Color("#eaf6ff")))
	var example := UITheme.panel(Color("#10273b"), Color("#315d78"), 9)
	content.add_child(example)
	example.add_child(UITheme.multiline("WORKED EXAMPLE\n" + String(lesson.get("example", "Review the diagram, then explain each step in your own words.")),
		UITheme.scaled_size(15), Color("#eaf6ff")))
	var footer := HBoxContainer.new()
	footer.add_child(_button("BACK TO MISSION MAP", "ghost",
		func() -> void: show_mission_select(), 250, 44))
	if not mission_id.is_empty():
		footer.add_child(_button("START THIS MISSION", "primary",
			func() -> void: _start_mission(mission_id), 250, 44))
	box.add_child(footer)


func show_progress() -> void:
	current_screen = "progress"
	_clear_screen()
	_backdrop()
	var panel := _centered_panel(1080, 720)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(UITheme.label("PROGRESS & SYLLABUS MAP", UITheme.scaled_size(28), Color("#39e6ff"), true))
	var summary := UITheme.label("LEVEL %d  ·  %d XP  ·  %d SCORE  ·  %d/%d MISSIONS" % [
		Progress.level, Progress.xp, Progress.score, Progress.completed_missions.size(), Content.missions.size()],
		UITheme.scaled_size(20), Color("#ffc857"), true)
	box.add_child(summary)
	var scroll := _scroller(box)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 18)
	scroll.add_child(columns)

	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 500
	columns.add_child(left)
	left.add_child(UITheme.label("TOPIC MASTERY", UITheme.scaled_size(19), Color("#39e6ff"), true))
	for topic in Content.topics:
		var topic_id := String(topic.get("id", ""))
		var percent := Progress.mastery_percent(topic_id)
		var row := HBoxContainer.new()
		row.add_child(UITheme.label("%s %s" % [String(topic.get("symbol", "◆")), String(topic.get("short", ""))],
			UITheme.scaled_size(15), Content.topic_colour(topic_id)))
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(170, 18)
		bar.max_value = 100
		bar.value = percent
		bar.show_percentage = true
		row.add_child(bar)
		left.add_child(row)

	left.add_child(UITheme.label("BADGES", UITheme.scaled_size(19), Color("#ff4fd8"), true))
	for badge in Content.all_badges():
		var badge_id := String(badge.get("id", ""))
		var earned := Progress.badges.has(badge_id)
		left.add_child(UITheme.label("%s %s — %s" % ["✓" if earned else "◇", String(badge.get("name", "")),
			String(badge.get("description", ""))], UITheme.scaled_size(13),
			Color("#5cffb1") if earned else Color("#8298a9")))

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 500
	columns.add_child(right)
	right.add_child(UITheme.label("RECENT ASSESSMENTS", UITheme.scaled_size(19), Color("#39e6ff"), true))
	if Progress.assessment_history.is_empty():
		right.add_child(UITheme.multiline("No answers recorded yet. Complete a console to see your history here.",
			UITheme.scaled_size(14), Color("#9fb7cc")))
	else:
		var recent: Array = Progress.assessment_history.slice(-12)
		for i in range(recent.size() - 1, -1, -1):
			var item: Dictionary = recent[i]
			var mark := "✓" if bool(item.get("correct", false)) else "✗"
			var colour := Color("#5cffb1") if bool(item.get("correct", false)) else Color("#ff8fb1")
			right.add_child(UITheme.label("%s %s — %s (attempt %d)" % [mark, Content.topic_name(String(item.get("topic", ""))),
				String(item.get("objective", "")), int(item.get("attempts", 1))], UITheme.scaled_size(12), colour))
	box.add_child(_button("BACK", "ghost", func() -> void: show_title(), 180, 44))


func show_settings() -> void:
	current_screen = "settings"
	_clear_screen()
	_backdrop()
	var panel := _centered_panel(800, 700)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(UITheme.label("SETTINGS & ACCESSIBILITY", UITheme.scaled_size(27), Color("#39e6ff"), true))
	var scroll := _scroller(box)
	scroll.custom_minimum_size.y = 500
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 7)
	scroll.add_child(inner)

	_add_slider(inner, "Mouse sensitivity", "sensitivity", 0.0008, 0.0060, 0.0002, "%.4f")
	_add_slider(inner, "Master volume", "master_volume", 0.0, 1.0, 0.05, "%.2f")
	_add_slider(inner, "Music volume", "music_volume", 0.0, 1.0, 0.05, "%.2f")
	_add_slider(inner, "Sound effects", "sfx_volume", 0.0, 1.0, 0.05, "%.2f")
	_add_check(inner, "Invert vertical look", "invert_y")
	_add_check(inner, "Subtitles", "subtitles")
	_add_check(inner, "High contrast", "high_contrast")
	_add_check(inner, "Large text", "large_text")
	_add_check(inner, "Reduced motion", "reduced_motion")
	_add_check(inner, "Shape symbols on every option", "colour_patterns")
	inner.add_child(UITheme.multiline("Shape symbols are always shown as well as colour. Nothing important is signalled by colour alone.",
		UITheme.scaled_size(14), Color("#9fb7cc")))
	box.add_child(_button("BACK", "ghost", func() -> void: show_title(), 180, 44))


func _add_slider(parent: Control, text: String, key: String, min_value: float, max_value: float, step: float, format: String) -> void:
	var row := VBoxContainer.new()
	parent.add_child(row)
	var value_label := UITheme.label("%s: %s" % [text, format % float(Progress.settings.get(key, min_value))],
		UITheme.scaled_size(15), Color("#eaf6ff"))
	row.add_child(value_label)
	var slider := HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = step
	slider.value = float(Progress.settings.get(key, min_value))
	slider.custom_minimum_size = Vector2(0, 30)
	slider.value_changed.connect(func(value: float) -> void:
		value_label.text = "%s: %s" % [text, format % value]
		Progress.set_setting(key, value)
	)
	row.add_child(slider)


func _add_check(parent: Control, text: String, key: String) -> void:
	var check := CheckButton.new()
	check.text = text
	check.button_pressed = bool(Progress.settings.get(key, false))
	check.add_theme_color_override("font_color", Color("#eaf6ff"))
	check.add_theme_font_size_override("font_size", UITheme.scaled_size(16))
	check.toggled.connect(func(value: bool) -> void: Progress.set_setting(key, value))
	parent.add_child(check)


func show_accounts() -> void:
	current_screen = "accounts"
	_clear_screen()
	_backdrop()
	var panel := _centered_panel(780, 700)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)
	box.add_child(UITheme.label("CLOUD ACCOUNT", UITheme.scaled_size(28), Color("#39e6ff"), true))
	if not Cloud.configured:
		box.add_child(UITheme.multiline(Cloud.setup_instructions(), UITheme.scaled_size(16), Color("#ffc857")))
		box.add_child(UITheme.multiline("Configuration file: data/supabase_config.json\n"
			+ "Only a project URL and the public anon key belong in the client. Never add a service-role key.",
			UITheme.scaled_size(14), Color("#9fb7cc")))
		box.add_child(_button("RELOAD CONFIGURATION", "accent", func() -> void:
			Cloud.reload_config(); show_accounts(), 320, 46))
		box.add_child(_button("CONTINUE AS GUEST", "primary", func() -> void: show_title(), 320, 46))
		_account_status_label = _status_bar(Cloud.last_message)
		box.add_child(_account_status_label)
		return

	if Cloud.signed_in:
		box.add_child(UITheme.multiline("Signed in as %s (%s)" % [Cloud.display_name, Cloud.email],
			UITheme.scaled_size(17), Color("#5cffb1")))
		box.add_child(UITheme.multiline("Your profile, XP, topic mastery, badges and settings are saved to your own private cloud row.",
			UITheme.scaled_size(15), Color("#9fb7cc")))
		box.add_child(_button("SYNC NOW", "success", func() -> void: Cloud.save_progress(), 300, 44))
		box.add_child(_button("MISSION MAP", "primary", func() -> void: show_mission_select(), 300, 44))
		box.add_child(UITheme.multiline("Optional public leaderboard: off by default. Only a pseudonym and score are shared.",
			UITheme.scaled_size(13), Color("#9fb7cc")))
		var leaderboard_row := HBoxContainer.new()
		var opt_in := CheckButton.new()
		opt_in.text = "Show pseudonym"
		opt_in.add_theme_font_size_override("font_size", UITheme.scaled_size(14))
		leaderboard_row.add_child(opt_in)
		var pseudonym := _line_edit("Pseudonym (no email or real name)", false)
		pseudonym.custom_minimum_size.x = 270
		leaderboard_row.add_child(pseudonym)
		box.add_child(leaderboard_row)
		box.add_child(_button("SAVE LEADERBOARD CHOICE", "accent", func() -> void:
			await Cloud.set_leaderboard(opt_in.button_pressed, pseudonym.text); show_accounts(), 320, 42))
		box.add_child(_button("VIEW LEADERBOARD", "ghost", func() -> void: _show_leaderboard(), 320, 42))
		_leaderboard_label = UITheme.multiline("", UITheme.scaled_size(13), Color("#ffc857"))
		box.add_child(_leaderboard_label)
		box.add_child(_button("SIGN OUT", "danger", func() -> void: Cloud.sign_out(); show_title(), 300, 42))
	else:
		var email := _line_edit("Email address", false)
		var name_edit := _line_edit("Display name (2–30 characters)", false)
		var password := _line_edit("Password (at least 8 characters)", true)
		box.add_child(email)
		box.add_child(name_edit)
		box.add_child(password)
		box.add_child(_button("CREATE ACCOUNT", "primary", func() -> void:
			_authenticate("signup", email.text, password.text, name_edit.text), 320, 48))
		box.add_child(_button("SIGN IN", "accent", func() -> void:
			_authenticate("signin", email.text, password.text, ""), 320, 48))
		box.add_child(_button("CONTINUE AS GUEST", "ghost", func() -> void: Progress.set_mode("guest"); show_title(), 320, 46))
	_account_status_label = _status_bar(Cloud.last_message)
	box.add_child(_account_status_label)
	box.add_child(_button("BACK", "ghost", func() -> void: show_title(), 180, 44))


func _show_leaderboard() -> void:
	if _leaderboard_label == null or not is_instance_valid(_leaderboard_label):
		return
	_leaderboard_label.text = "Loading leaderboard..."
	var rows := await Cloud.fetch_leaderboard()
	if not is_instance_valid(_leaderboard_label):
		return
	if rows.is_empty():
		_leaderboard_label.text = "No pseudonyms have been shared yet."
		return
	var lines := ""
	for i in rows.size():
		var row: Dictionary = rows[i]
		lines += "%d. %s — %d score, level %d\n" % [i + 1, String(row.get("display_name", "Player")),
			int(row.get("score", 0)), int(row.get("level", 1))]
	_leaderboard_label.text = "PUBLIC LEADERBOARD (OPT-IN ONLY)\n" + lines


func _line_edit(placeholder: String, secret: bool) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.custom_minimum_size = Vector2(0, 46)
	edit.secret = secret
	edit.add_theme_font_size_override("font_size", UITheme.scaled_size(16))
	return edit


func _authenticate(kind: String, email: String, password: String, name: String) -> void:
	_account_status_label.text = "Contacting the cloud service..."
	var response: Dictionary = {}
	if kind == "signup":
		response = await Cloud.sign_up(email, password, name)
	else:
		response = await Cloud.sign_in(email, password)
	if bool(response.get("ok", false)) and bool(response.get("need_confirmation", false)):
		_account_status_label.text = "Account created. Check your email to confirm it, then sign in."
	elif bool(response.get("ok", false)):
		show_accounts()


func show_how_to_play() -> void:
	current_screen = "howto"
	_clear_screen()
	_backdrop()
	var panel := _centered_panel(820, 660)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	panel.add_child(box)
	box.add_child(UITheme.label("HOW TO PLAY", UITheme.scaled_size(28), Color("#39e6ff"), true))
	box.add_child(UITheme.multiline(
		"CONTROLS\nWASD — move    ·    Mouse — look    ·    Shift — sprint    ·    Ctrl — crouch\n"
		+ "Space — jump    ·    F — torch    ·    E or left click — use Logic Pulse on a console\n"
		+ "Left click — disable a rogue unit    ·    H — hint    ·    Esc — pause",
		UITheme.scaled_size(16), Color("#eaf6ff")))
	box.add_child(UITheme.multiline(
		"THE LEARNING LOOP\nEach of the ten missions covers one IGCSE 0478 topic. Disable the drifting maintenance units\n"
		+ "with the Logic Pulse, then approach a glowing console and press E. Answer the checkpoint\n"
		+ "questions. A wrong answer gives a hint and lets you try again — understanding earns XP,\n"
		+ "accuracy earns score, and improvement is rewarded even after a mistake.",
		UITheme.scaled_size(16), Color("#eaf6ff")))
	box.add_child(UITheme.multiline(
		"SAFETY\nThe Logic Pulse is non-lethal. There is no blood, damage or injury. Rogue units simply switch off.\n"
		+ "If a unit drains your stability field, you return to the entry checkpoint with the field restored.",
		UITheme.scaled_size(16), Color("#ffc857")))
	box.add_child(UITheme.multiline(
		"EXAM NOTE\nThe 0478 Paper 2 expects pseudocode. Python snippets in this game practise the same logic,\n"
		+ "but Python syntax is only required in the 15-mark scenario question.",
		UITheme.scaled_size(15), Color("#9fb7cc")))
	box.add_child(_button("BACK", "ghost", func() -> void: show_title(), 180, 44))


func start_mission_ui(mission_data: Dictionary) -> void:
	current_screen = "mission"
	current_mission = mission_data
	_clear_screen()
	var facility_node: Node = null
	if main != null:
		facility_node = main.get("facility")
	hud = HUDScript.new()
	hud.name = "MissionHUD"
	screen_root.add_child(hud)
	if hud.has_method("setup"):
		hud.setup(main, mission_data, facility_node)


func open_challenge(station: Dictionary) -> void:
	if challenge != null and is_instance_valid(challenge):
		return
	current_screen = "challenge"
	var facility_node: Node = null
	if main != null:
		facility_node = main.get("facility")
	challenge = ChallengeScript.new()
	challenge.name = "Challenge"
	screen_root.add_child(challenge)
	challenge.finished.connect(_on_challenge_finished)
	challenge.setup(main, station, facility_node)


func _on_challenge_finished(station: Dictionary, accepted: bool) -> void:
	current_screen = "mission"
	challenge = null
	if main != null and main.has_method("challenge_finished"):
		main.challenge_finished(station, accepted)
	if hud != null and accepted and hud.has_method("announce"):
		hud.announce("Console restored: %s" % String(station.get("action", "system online")), 2.5)


func request_mouse_recapture() -> void:
	if current_screen == "mission" and pause_overlay == null and challenge == null:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func show_results(results: Dictionary, new_badges: Array[String]) -> void:
	current_screen = "results"
	_clear_screen()
	_backdrop()
	var panel := _centered_panel(820, 680)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	panel.add_child(box)
	box.add_child(UITheme.label("SYSTEM RESTORED", UITheme.scaled_size(32), Color("#5cffb1"), true))
	box.add_child(UITheme.label(String(results.get("mission_title", "Mission complete")),
		UITheme.scaled_size(24), Color("#ffc857"), true))
	box.add_child(UITheme.multiline(("Accuracy: %d%%   ·   Correct: %d/%d   ·   First attempts: %d\n"
		+ "Rogue units disabled: %d/%d   ·   Stability: %d%%   ·   Time: %ds\n"
		+ "Mission score: %d   ·   Total score: %d   ·   Level: %d") % [
		int(results.get("accuracy", 0)), int(results.get("correct", 0)), int(results.get("questions", 0)),
		int(results.get("first_try", 0)), int(results.get("drones_disabled", 0)), int(results.get("drones_total", 0)),
		int(results.get("stability", 0)), int(results.get("elapsed", 0)), int(results.get("score", 0)),
		Progress.score, Progress.level], UITheme.scaled_size(18), Color("#eaf6ff")))
	if not new_badges.is_empty():
		var badge_text := "NEW BADGES: "
		for badge_id in new_badges:
			var badge := Content.badge(badge_id)
			badge_text += "%s %s   " % [String(badge.get("symbol", "★")), String(badge.get("name", badge_id))]
		box.add_child(UITheme.multiline(badge_text, UITheme.scaled_size(16), Color("#ff4fd8")))
	else:
		box.add_child(UITheme.multiline("No new badge this time — try a first-attempt run for Quick Thinker.",
			UITheme.scaled_size(15), Color("#9fb7cc")))
	box.add_child(UITheme.multiline("Progress saved locally%s." % (" and queued for cloud sync" if Progress.mode == "account" else ""),
		UITheme.scaled_size(14), Color("#9fb7cc")))
	var next_id := Content.next_mission_id(String(results.get("mission_id", "")))
	if not next_id.is_empty() and Progress.unlocked_missions.has(next_id):
		box.add_child(_button("NEXT MISSION", "primary", func() -> void: _start_mission(next_id), 300, 50))
	box.add_child(_button("REPLAY MISSION", "accent", func() -> void:
		_start_mission(String(results.get("mission_id", ""))), 300, 48))
	box.add_child(_button("MISSION MAP", "ghost", func() -> void:
		if main != null and main.has_method("return_to_missions"):
			main.return_to_missions(), 300, 46))
	box.add_child(_button("TITLE", "ghost", func() -> void:
		if main != null and main.has_method("return_to_title"):
			main.return_to_title(), 300, 46))


func announce(text: String, duration: float = 2.5) -> void:
	if hud != null and hud.has_method("announce"):
		hud.announce(text, duration)


func notify(text: String, duration: float) -> void:
	announce(text, duration)


func set_cloud_status(message: String, is_error: bool) -> void:
	var colour := Color("#ff8fb1") if is_error else Color("#9fb7cc")
	if _cloud_status_label != null and is_instance_valid(_cloud_status_label):
		_cloud_status_label.text = "Cloud: " + message
		_cloud_status_label.add_theme_color_override("font_color", colour)
	if _account_status_label != null and is_instance_valid(_account_status_label):
		_account_status_label.text = message
		_account_status_label.add_theme_color_override("font_color", colour)


func _free_overlay(overlay: Control) -> void:
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_free()


func _overlay_root(overlay_name: String) -> Control:
	var overlay := Control.new()
	overlay.name = overlay_name
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)
	return overlay


func _show_confirmation(title: String, message: String, confirm_text: String,
		on_confirm: Callable, danger: bool = false) -> void:
	_close_confirmation()
	var overlay := _overlay_root("ConfirmationOverlay")
	var accent := Color("#ffc857") if danger else Color("#39e6ff")
	var panel := UITheme.panel(Color("#071b2b"), accent, 16)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -300
	panel.offset_right = 300
	panel.offset_top = -150
	panel.offset_bottom = 150
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(UITheme.label(title, UITheme.scaled_size(24), accent, true))
	box.add_child(UITheme.multiline(message, UITheme.scaled_size(16), Color("#eaf6ff")))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(_button("CANCEL", "ghost", func() -> void: _close_confirmation(), 180, 46))
	row.add_child(_button(confirm_text, "danger" if danger else "primary",
		func() -> void: on_confirm.call(), 230, 46))
	box.add_child(row)
	_confirmation_overlay = overlay
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _close_confirmation() -> void:
	_free_overlay(_confirmation_overlay)
	_confirmation_overlay = null


func _show_message(title: String, message: String, action_text: String = "",
		action: Callable = Callable()) -> void:
	_free_overlay(_message_overlay)
	var overlay := _overlay_root("MessageOverlay")
	var panel := UITheme.panel(Color("#071b2b"), Color("#5cffb1"), 16)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -300
	panel.offset_right = 300
	panel.offset_top = -130
	panel.offset_bottom = 130
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(UITheme.label(title, UITheme.scaled_size(24), Color("#5cffb1"), true))
	box.add_child(UITheme.multiline(message, UITheme.scaled_size(16), Color("#eaf6ff")))
	if not action_text.is_empty() and action.is_valid():
		box.add_child(_button(action_text, "primary", func() -> void: action.call(), 260, 46))
	_message_overlay = overlay
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _save_progress_now() -> void:
	Progress.save_local()
	if Progress.mode == "account" and Cloud.signed_in:
		Cloud.save_progress()


func _ask_quit_to_title() -> void:
	_show_confirmation("QUIT TO MAIN MENU",
		"Your progress will be saved before returning to the main menu. Do you want to continue?",
		"SAVE AND RETURN", func() -> void:
			_close_confirmation()
			_save_progress_now()
			if main != null and main.has_method("return_to_title"):
				main.return_to_title()
			else:
				show_title())


func _ask_quit_game() -> void:
	_show_confirmation("QUIT GAME",
		"Your progress will be saved. In a browser the game cannot close the tab for you; you can close it after this confirmation.",
		"SAVE AND QUIT", func() -> void:
			_close_confirmation()
			_quit_game(), true)


func _quit_game() -> void:
	_save_progress_now()
	var web_build := OS.has_feature("web") or OS.get_name() == "Web"
	var detail := ("You can now close the browser tab. Your progress was saved and will be here when you return."
		if web_build else
		"You can now close the game. Your progress was saved and will be here when you return.")
	_show_message("PROGRESS SAVED", detail, "RETURN TO MAIN MENU", func() -> void: show_title())
	if not web_build:
		await get_tree().create_timer(1.6).timeout
		get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if _confirmation_overlay != null or _message_overlay != null:
		return
	if event.is_action_pressed("pause") and current_screen == "mission" and challenge == null:
		_toggle_pause()


func _toggle_pause() -> void:
	if pause_overlay != null and is_instance_valid(pause_overlay):
		pause_overlay.queue_free()
		pause_overlay = null
		if main != null and main.has_method("set_player_controls"):
			main.set_player_controls(true)
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		return
	pause_overlay = Control.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_root.add_child(pause_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(dim)
	var panel := UITheme.panel(Color("#071b2b"), Color("#39e6ff"), 16)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -280
	panel.offset_right = 280
	panel.offset_top = -340
	panel.offset_bottom = 340
	pause_overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(UITheme.label("PAUSED", UITheme.scaled_size(32), Color("#39e6ff"), true))
	box.add_child(UITheme.multiline("Quick accessibility options — full settings are on the title screen.",
		UITheme.scaled_size(14), Color("#9fb7cc")))
	_add_check(box, "Subtitles", "subtitles")
	_add_check(box, "High contrast", "high_contrast")
	_add_check(box, "Large text", "large_text")
	_add_check(box, "Reduced motion", "reduced_motion")
	box.add_child(_button("RESUME", "primary", func() -> void: _toggle_pause(), 300, 48))
	box.add_child(_button("RESTART MISSION", "accent", func() -> void:
		if main != null and main.has_method("restart_mission"):
			main.restart_mission(), 300, 46))
	box.add_child(_button("MISSION MAP", "ghost", func() -> void:
		if main != null and main.has_method("return_to_missions"):
			main.return_to_missions(), 300, 46))
	box.add_child(_button("TITLE", "ghost", func() -> void:
		if main != null and main.has_method("return_to_title"):
			main.return_to_title(), 300, 46))
	box.add_child(_button("QUIT TO MAIN MENU", "danger", func() -> void: _ask_quit_to_title(), 300, 46))
	if main != null and main.has_method("set_player_controls"):
		main.set_player_controls(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
