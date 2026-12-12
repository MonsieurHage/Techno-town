class_name HUD
extends Control

class Crosshair extends Control:
	func _draw() -> void:
		var centre := get_rect().size * 0.5
		var colour := Color("#39e6ff")
		draw_line(centre + Vector2(-10, 0), centre + Vector2(-4, 0), colour, 2.0)
		draw_line(centre + Vector2(4, 0), centre + Vector2(10, 0), colour, 2.0)
		draw_line(centre + Vector2(0, -10), centre + Vector2(0, -4), colour, 2.0)
		draw_line(centre + Vector2(0, 4), centre + Vector2(0, 10), colour, 2.0)
		draw_circle(centre, 1.5, Color("#ff4fd8"))

class Radar extends Control:
	var facility: Node = null
	func _draw() -> void:
		var rect := get_rect()
		draw_rect(rect, Color("#061626"), true)
		draw_rect(rect, Color("#2c5d7c"), false, 1.0)
		var centre := Vector2(rect.size.x * 0.5, rect.size.y * 0.5)
		draw_line(Vector2(centre.x, 0), Vector2(centre.x, rect.size.y), Color("#1d4c68"), 1.0)
		draw_line(Vector2(0, centre.y), Vector2(rect.size.x, centre.y), Color("#1d4c68"), 1.0)
		if facility == null:
			return
		var stations: Array = facility.get("stations") if facility.get("stations") is Array else []
		for station in stations:
			if not (station is Dictionary):
				continue
			var node: Node3D = station.get("node")
			if node == null:
				continue
			var point := _map(node.global_position)
			var colour := Color("#5cffb1") if bool(station.get("completed", false)) else Color("#39e6ff")
			draw_circle(point, 4.0, colour)
			draw_arc(point, 6.0, 0, TAU, 12, colour, 1.0)
		var drones: Array = facility.get("drones") if facility.get("drones") is Array else []
		for drone in drones:
			if not is_instance_valid(drone) or bool(drone.get("disabled")):
				continue
			draw_circle(_map(drone.global_position), 2.5, Color("#ff4fd8"))
		var player_node: Node3D = facility.get("player")
		if player_node != null:
			var player_point := _map(player_node.global_position)
			draw_circle(player_point, 3.5, Color("#ffc857"))
			draw_arc(player_point, 7.0, 0, TAU, 16, Color("#ffc857"), 1.0)

	func _map(world: Vector3) -> Vector2:
		var rect := get_rect()
		var x := clampf((world.x + 15.0) / 30.0, 0.0, 1.0)
		var z := clampf((world.z + 22.0) / 34.0, 0.0, 1.0)
		return Vector2(x * rect.size.x, rect.size.y - z * rect.size.y)

var main: Node = null
var facility: Node = null
var mission: Dictionary = {}
var objective_label: Label = null
var station_box: VBoxContainer = null
var level_label: Label = null
var xp_bar: ProgressBar = null
var score_label: Label = null
var stability_bar: ProgressBar = null
var mode_label: Label = null
var prompt_label: Label = null
var subtitle_label: Label = null
var notification_label: Label = null
var radar: Radar = null
var _notification_timer: float = 0.0
var _subtitle_timer: float = 0.0


func setup(main_node: Node, mission_data: Dictionary, facility_node: Node) -> void:
	main = main_node
	mission = mission_data
	facility = facility_node
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_mission_panel()
	_build_stats_panel()
	_build_radar()
	_build_crosshair()
	_build_bottom_panels()
	Progress.notification.connect(announce)
	announce("Logic Pulse online. Disable drones and restore the consoles.", 4.0)
	if bool(Progress.settings.get("subtitles", true)):
		set_subtitle("Control: rogue units are active. Disable them with the Logic Pulse, then solve each console.", 7.0)


func _panel(position: Vector2, size: Vector2) -> PanelContainer:
	var result := UITheme.panel(Color(0.02, 0.07, 0.13, 0.88), Color("#2c5d7c"), 10)
	result.position = position
	result.custom_minimum_size = size
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(result)
	return result


func _small(text: String, colour: Color = Color("#9fb7cc"), size: int = 14) -> Label:
	var result := UITheme.label(text, UITheme.scaled_size(size), colour)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


func _build_mission_panel() -> void:
	var panel := _panel(Vector2(20, 18), Vector2(360, 190))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var topic_id := String(mission.get("topic", ""))
	var heading := UITheme.label("MISSION %d — %s" % [int(mission.get("number", 1)), String(mission.get("title", ""))],
		UITheme.scaled_size(19), Content.topic_colour(topic_id), true)
	box.add_child(heading)
	box.add_child(_small("%s %s" % [Content.topic_symbol(topic_id), Content.topic_name(topic_id)], Color("#9fb7cc"), 13))
	objective_label = UITheme.multiline("", UITheme.scaled_size(15), Color("#eaf6ff"))
	box.add_child(objective_label)
	box.add_child(_small("CONSOLE STATUS", Color("#39e6ff"), 12))
	station_box = VBoxContainer.new()
	station_box.add_theme_constant_override("separation", 2)
	box.add_child(station_box)
	_refresh_stations()


func _build_stats_panel() -> void:
	var panel := _panel(Vector2(900, 18), Vector2(360, 170))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	panel.add_child(box)
	level_label = UITheme.label("LEVEL 1", UITheme.scaled_size(20), Color("#ffc857"), true)
	box.add_child(level_label)
	var xp_row := HBoxContainer.new()
	xp_bar = ProgressBar.new()
	xp_bar.custom_minimum_size = Vector2(0, 16)
	xp_bar.max_value = maxi(1, Progress.xp_for_level(Progress.level))
	xp_bar.value = Progress.xp
	xp_bar.show_percentage = false
	xp_bar.add_theme_stylebox_override("fill", UITheme.make_style(Color("#39e6ff"), Color("#39e6ff"), 3, 0))
	xp_row.add_child(xp_bar)
	box.add_child(xp_row)
	score_label = _small("SCORE 0", Color("#eaf6ff"), 16)
	box.add_child(score_label)
	box.add_child(_small("STABILITY FIELD", Color("#39e6ff"), 12))
	stability_bar = ProgressBar.new()
	stability_bar.custom_minimum_size = Vector2(0, 16)
	stability_bar.max_value = 100
	stability_bar.value = 100
	stability_bar.show_percentage = false
	stability_bar.add_theme_stylebox_override("fill", UITheme.make_style(Color("#5cffb1"), Color("#5cffb1"), 3, 0))
	box.add_child(stability_bar)
	mode_label = _small("DEMO PROGRESS — saved on this device only", Color("#ffc857"), 12)
	box.add_child(mode_label)


func _build_radar() -> void:
	var panel := _panel(Vector2(900, 202), Vector2(180, 150))
	var title := _small("FACILITY RADAR", Color("#39e6ff"), 12)
	panel.add_child(title)
	radar = Radar.new()
	radar.custom_minimum_size = Vector2(150, 112)
	radar.facility = facility
	panel.add_child(radar)


func _build_crosshair() -> void:
	var crosshair := Crosshair.new()
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.custom_minimum_size = Vector2(24, 24)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(crosshair)


func _build_bottom_panels() -> void:
	var prompt_panel := UITheme.panel(Color(0.02, 0.07, 0.13, 0.82), Color("#39e6ff"), 8)
	prompt_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_panel.position.y -= 150
	prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(prompt_panel)
	prompt_label = UITheme.label("WASD move  ·  Mouse look  ·  E interact  ·  Left click Logic Pulse  ·  Esc pause",
		UITheme.scaled_size(14), Color("#eaf6ff"))
	prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_panel.add_child(prompt_label)
	subtitle_label = UITheme.multiline("", UITheme.scaled_size(17), Color("#ffc857"))
	subtitle_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	subtitle_label.position.y -= 88
	subtitle_label.custom_minimum_size.x = 760
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(subtitle_label)
	notification_label = UITheme.label("", UITheme.scaled_size(17), Color("#5cffb1"))
	notification_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	notification_label.position.y += 118
	notification_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notification_label.custom_minimum_size.x = 760
	notification_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(notification_label)


func _process(delta: float) -> void:
	if facility == null:
		return
	_refresh_stations()
	objective_label.text = facility.get_objective_text()
	level_label.text = "LEVEL %d" % Progress.level
	xp_bar.max_value = maxi(1, Progress.xp_for_level(Progress.level))
	xp_bar.value = Progress.xp
	score_label.text = "SCORE %d" % Progress.score
	if facility.get("player") != null and facility.get("player").has_method("get_stability"):
		stability_bar.value = facility.get("player").get_stability()
	mode_label.text = "CLOUD PROFILE — %s" % Progress.display_name if Progress.mode == "account" else "DEMO PROGRESS — saved on this device only"
	mode_label.add_theme_color_override("font_color", Color("#5cffb1") if Progress.mode == "account" else Color("#ffc857"))
	if radar != null:
		radar.queue_redraw()
	if _notification_timer > 0.0:
		_notification_timer -= delta
		if _notification_timer <= 0.0:
			notification_label.text = ""
	if _subtitle_timer > 0.0:
		_subtitle_timer -= delta
		if _subtitle_timer <= 0.0:
			subtitle_label.text = ""


func _refresh_stations() -> void:
	if station_box == null or facility == null:
		return
	for child in station_box.get_children():
		child.queue_free()
	for state in facility.get_station_states():
		var colour := Color("#5cffb1") if bool(state.get("completed", false)) else Color("#eaf6ff")
		station_box.add_child(_small("%s %s" % [String(state.get("symbol", "◇")), String(state.get("label", ""))], colour, 13))


func announce(text: String, duration: float = 2.5) -> void:
	notification_label.text = text
	_notification_timer = duration


func set_subtitle(text: String, duration: float = 4.0) -> void:
	if not bool(Progress.settings.get("subtitles", true)):
		return
	subtitle_label.text = text
	_subtitle_timer = duration
