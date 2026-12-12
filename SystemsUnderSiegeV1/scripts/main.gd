extends Node
## Root coordinator: owns the 3D world and switches between UI screens.

const FacilityScript = preload("res://scripts/world/facility.gd")
const PlayerScript = preload("res://scripts/world/player.gd")
const GameUIScript = preload("res://scripts/ui/game_ui.gd")

var world_root: Node3D
var ui: Control
var facility: Node = null
var player: Node = null
var active_mission: Dictionary = {}
var showcase: bool = false


func _ready() -> void:
	randomize()
	world_root = Node3D.new()
	world_root.name = "WorldRoot"
	add_child(world_root)
	ui = GameUIScript.new()
	ui.name = "GameUI"
	add_child(ui)
	if ui.has_method("set_main"):
		ui.set_main(self)
	if ui.has_method("show_title"):
		ui.show_title()
	show_title_world()
	Progress.notification.connect(_on_notification)
	Cloud.status_changed.connect(_on_cloud_status)


func apply_accessibility() -> void:
	if ui != null and ui.has_method("apply_accessibility"):
		ui.apply_accessibility()


func set_player_controls(enabled: bool) -> void:
	if player != null and player.has_method("set_controls_enabled"):
		player.set_controls_enabled(enabled)


func _on_notification(text: String, duration: float) -> void:
	if ui != null and ui.has_method("notify"):
		ui.notify(text, duration)


func _on_cloud_status(message: String, is_error: bool) -> void:
	if ui != null and ui.has_method("set_cloud_status"):
		ui.set_cloud_status(message, is_error)


func show_title_world() -> void:
	_clear_world()
	showcase = true
	facility = FacilityScript.new()
	facility.name = "ShowcaseFacility"
	(facility as Node).set("showcase_mode", true)
	world_root.add_child(facility)
	if facility.has_method("setup_showcase"):
		facility.setup_showcase()


func start_mission(mission_id: String) -> void:
	var mission := Content.mission(mission_id)
	if mission.is_empty():
		return
	_clear_world()
	showcase = false
	active_mission = mission
	facility = FacilityScript.new()
	facility.name = "MissionFacility"
	world_root.add_child(facility)
	if facility.has_method("setup"):
		facility.setup(mission)
	player = PlayerScript.new()
	player.name = "Player"
	world_root.add_child(player)
	if player.has_method("setup"):
		player.setup(facility, Vector3(0, 1.0, 8.0))
	if facility.has_method("set_player"):
		facility.set_player(player)
	# Signals are not methods, so connect through has_signal instead of has_method.
	if facility.has_signal("mission_completed"):
		facility.mission_completed.connect(_on_mission_completed)
	if facility.has_signal("station_activated"):
		facility.station_activated.connect(_on_station_activated)
	Audio.start_ambient()
	if ui != null and ui.has_method("start_mission_ui"):
		ui.start_mission_ui(mission)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func restart_mission() -> void:
	if not active_mission.is_empty():
		start_mission(String(active_mission.get("id", "")))


func _on_station_activated(station: Dictionary) -> void:
	if player != null and player.has_method("set_controls_enabled"):
		player.set_controls_enabled(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if ui != null and ui.has_method("open_challenge"):
		ui.open_challenge(station)


func challenge_finished(station: Dictionary, accepted: bool) -> void:
	if facility != null and accepted and facility.has_method("complete_station"):
		facility.complete_station(station)
	if player != null and player.has_method("set_controls_enabled"):
		player.set_controls_enabled(true)
	if ui != null and ui.has_method("request_mouse_recapture"):
		ui.request_mouse_recapture()


func _on_mission_completed(results: Dictionary) -> void:
	if player != null and player.has_method("set_controls_enabled"):
		player.set_controls_enabled(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var mission_id := String(active_mission.get("id", ""))
	var new_badges := Progress.complete_mission(mission_id, results)
	Audio.play("mission")
	Audio.stop_ambient()
	if ui != null and ui.has_method("show_results"):
		ui.show_results(results, new_badges)


func return_to_missions() -> void:
	Audio.stop_ambient()
	_clear_world()
	show_title_world()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if ui != null and ui.has_method("show_mission_select"):
		ui.show_mission_select()


func return_to_title() -> void:
	Audio.stop_ambient()
	_clear_world()
	show_title_world()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if ui != null and ui.has_method("show_title"):
		ui.show_title()


func _clear_world() -> void:
	if world_root == null:
		return
	for child in world_root.get_children():
		child.queue_free()
	facility = null
	player = null
