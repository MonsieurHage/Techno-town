extends Node3D
## Procedural science-fiction facility. Builds the whole mission environment,
## interactive consoles, non-lethal drones and the exit portal at runtime.

signal station_activated(station: Dictionary)
signal mission_completed(results: Dictionary)

const DroneScript = preload("res://scripts/world/drone.gd")
const PulseScript = preload("res://scripts/world/pulse.gd")

var showcase_mode: bool = false
var mission: Dictionary = {}
var stations: Array[Dictionary] = []
var drones: Array[Node] = []
var player: Node3D = null
var showcase_camera: Camera3D = null

var _materials: Dictionary = {}
var _portal_rings: Array[Node3D] = []
var _portal_area: Area3D = null
var _portal_light: OmniLight3D = null
var _portal_open: bool = false
var _start_time: float = 0.0
var _mission_stats: Dictionary = {
	"correct": 0,
	"wrong": 0,
	"first_try": 0,
	"recovered": false,
	"score": 0,
	"questions": 0
}
var _drones_disabled: int = 0


func setup(mission_data: Dictionary) -> void:
	mission = mission_data.duplicate(true)
	_build_shell(false)
	_build_zone_branding()
	_build_stations()
	_build_drones(int(mission.get("drone_count", 3)))
	_build_exit_portal()
	_start_time = Time.get_ticks_msec() / 1000.0


func setup_showcase() -> void:
	showcase_mode = true
	_build_shell(true)
	_build_zone_branding()
	_build_exit_portal()
	showcase_camera = Camera3D.new()
	showcase_camera.name = "ShowcaseCamera"
	showcase_camera.position = Vector3(0, 2.4, 13)
	showcase_camera.fov = 68
	add_child(showcase_camera)
	showcase_camera.make_current()


func set_player(node: Node3D) -> void:
	player = node


func _ready() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#030a14")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#91bad5")
	env.ambient_light_energy = 0.9
	env.fog_enabled = true
	env.fog_light_color = Color("#18344a")
	env.fog_density = 0.005
	environment.environment = env
	add_child(environment)
	var key_light := DirectionalLight3D.new()
	key_light.name = "FacilityKeyLight"
	key_light.rotation_degrees = Vector3(-48, -24, 0)
	key_light.light_color = Color("#c7e4f5")
	key_light.light_energy = 0.75
	key_light.shadow_enabled = false
	add_child(key_light)


func _process(delta: float) -> void:
	if showcase_mode and showcase_camera != null:
		var t := Time.get_ticks_msec() / 1000.0
		showcase_camera.position = Vector3(sin(t * 0.13) * 4.5, 2.3 + sin(t * 0.21) * 0.25, 12.0 + cos(t * 0.11) * 2.0)
		showcase_camera.look_at(Vector3(0, 1.8, -10))
		return
	for ring in _portal_rings:
		ring.rotation.z += delta * (0.7 if _portal_open else 0.2)
		ring.rotation.x += delta * 0.12
	if _portal_light != null:
		_portal_light.light_energy = 1.4 + sin(Time.get_ticks_msec() / 300.0) * 0.35
	_update_station_highlights()
	_check_drone_contact(delta)


func _mat(key: String, hex: String, emission_hex: String = "", emission_energy: float = 0.0, metallic: float = 0.25, roughness: float = 0.45, alpha: float = 1.0) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(hex)
	material.metallic = metallic
	material.roughness = roughness
	if alpha < 1.0:
		material.albedo_color.a = alpha
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if not emission_hex.is_empty():
		material.emission_enabled = true
		material.emission = Color(emission_hex)
		material.emission_energy = emission_energy
	_materials[key] = material
	return material


func _box(size: Vector3, position: Vector3, material: Material, solid: bool = false, parent: Node = null) -> Node3D:
	var holder: Node3D = StaticBody3D.new() if solid else Node3D.new()
	holder.name = "Box"
	holder.position = position
	if parent == null:
		parent = self
	parent.add_child(holder)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = material
	holder.add_child(mesh)
	if solid:
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		holder.add_child(shape)
	return holder


func _cylinder(radius: float, height: float, position: Vector3, material: Material, solid: bool = false) -> Node3D:
	var holder: Node3D = StaticBody3D.new() if solid else Node3D.new()
	holder.position = position
	add_child(holder)
	var mesh := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 16
	mesh.mesh = cylinder
	mesh.material_override = material
	holder.add_child(mesh)
	if solid:
		var shape := CollisionShape3D.new()
		var cylinder_shape := CylinderShape3D.new()
		cylinder_shape.radius = radius
		cylinder_shape.height = height
		shape.shape = cylinder_shape
		holder.add_child(shape)
	return holder


func _build_shell(is_showcase: bool) -> void:
	var floor_dark := _mat("floor_dark", "#12283a", "", 0.0, 0.48, 0.42)
	var floor_light := _mat("floor_light", "#1b3a52", "", 0.0, 0.5, 0.4)
	var wall := _mat("wall", "#1a3a52", "", 0.0, 0.4, 0.58)
	var wall_panel := _mat("wall_panel", "#244a65", "", 0.0, 0.45, 0.5)
	var ceiling := _mat("ceiling", "#142b3d", "", 0.0, 0.3, 0.7)
	var trim := _mat("trim", "#1b5f80", "#39e6ff", 1.6, 0.6, 0.3)
	var magenta := _mat("magenta", "#5c245c", "#ff4fd8", 1.4, 0.4, 0.35)

	_box(Vector3(30, 0.4, 44), Vector3(0, -0.2, -1), floor_dark, true)
	for x in range(-7, 7):
		for z in range(-11, 11):
			var material := floor_dark if (x + z) % 2 == 0 else floor_light
			_box(Vector3(1.94, 0.03, 1.94), Vector3(x * 2 + 1, 0.02, z * 2 - 1), material)

	_box(Vector3(0.5, 6, 44), Vector3(-15, 3, -1), wall, true)
	_box(Vector3(0.5, 6, 44), Vector3(15, 3, -1), wall, true)
	_box(Vector3(30, 6, 0.5), Vector3(0, 3, -23), wall, true)
	_box(Vector3(30, 6, 0.5), Vector3(0, 3, 21), wall, true)
	_box(Vector3(30, 0.3, 44), Vector3(0, 6, -1), ceiling)

	for z in range(-20, 21, 4):
		_box(Vector3(0.12, 2.8, 1.6), Vector3(-14.65, 3.1, z), wall_panel)
		_box(Vector3(0.12, 2.8, 1.6), Vector3(14.65, 3.1, z), wall_panel)
		_box(Vector3(0.1, 0.08, 3.4), Vector3(-14.58, 4.7, z), trim if z % 8 == 0 else magenta)
		_box(Vector3(0.1, 0.08, 3.4), Vector3(14.58, 4.7, z), trim if z % 8 == 0 else magenta)
	# Soft ceiling lights lift the corridor without flattening its sci-fi palette.
	for z in range(-17, 18, 8):
		var ceiling_light := OmniLight3D.new()
		ceiling_light.name = "CeilingLight_%d" % z
		ceiling_light.position = Vector3(0, 5.2, z)
		ceiling_light.light_color = Color("#a9e4ff")
		ceiling_light.light_energy = 1.15
		ceiling_light.omni_range = 11.0
		ceiling_light.shadow_enabled = false
		add_child(ceiling_light)
	for x in range(-12, 13, 4):
		_box(Vector3(2.6, 0.08, 0.1), Vector3(x, 5.78, -6), trim)
		_box(Vector3(2.6, 0.08, 0.1), Vector3(x, 5.78, 8), magenta)

	for z in [4, -3, -10, -17]:
		_build_arch(z, trim)
	_build_pipes()
	if not is_showcase:
		_build_props()


func _build_arch(z: float, trim: Material) -> void:
	var frame := _mat("frame", "#173a54", "", 0.0, 0.6, 0.4)
	_box(Vector3(0.8, 5.2, 0.8), Vector3(-13.4, 2.6, z), frame, true)
	_box(Vector3(0.8, 5.2, 0.8), Vector3(13.4, 2.6, z), frame, true)
	_box(Vector3(27, 0.7, 0.8), Vector3(0, 5.2, z), frame)
	_box(Vector3(25, 0.06, 0.14), Vector3(0, 4.78, z - 0.42), trim)
	_box(Vector3(25, 0.06, 0.14), Vector3(0, 4.78, z + 0.42), trim)


func _build_pipes() -> void:
	var pipe_mat := _mat("pipe", "#2a4c63", "", 0.0, 0.7, 0.32)
	var joint_mat := _mat("joint", "#3b7896", "#39e6ff", 0.8, 0.65, 0.3)
	for side in [-1, 1]:
		var pipe := _cylinder(0.22, 40.0, Vector3(side * 14.2, 4.3, -1), pipe_mat)
		pipe.rotation.x = PI / 2.0
		for z in range(-18, 19, 6):
			_box(Vector3(0.7, 0.7, 0.7), Vector3(side * 14.2, 4.3, z), joint_mat)


func _build_props() -> void:
	var crate := _mat("crate", "#1b3448", "", 0.0, 0.4, 0.6)
	var stripe := _mat("stripe", "#4b3a1e", "#ffc857", 0.7, 0.3, 0.5)
	var positions := [Vector3(-11, 0.45, 13), Vector3(11, 0.45, 6), Vector3(-12, 0.45, -7), Vector3(12, 0.45, -14)]
	for position in positions:
		_box(Vector3(1.8, 0.9, 1.8), position, crate, true)
		_box(Vector3(1.9, 0.08, 0.16), position + Vector3(0, 0.46, 0), stripe)
	var glass := _mat("glass", "#2a6c8a", "#39e6ff", 0.25, 0.8, 0.15, 0.24)
	for z in [9, -1, -11]:
		_box(Vector3(0.08, 2.8, 4.2), Vector3(-14.2, 2.6, z), glass)
		_box(Vector3(0.08, 2.8, 4.2), Vector3(14.2, 2.6, z), glass)


func _build_zone_branding() -> void:
	var topic := Content.topic(String(mission.get("topic", "")))
	var colour := Color(String(topic.get("colour", "#39e6ff")))
	var label_text := "ZONE %d — %s" % [int(mission.get("number", 1)), String(mission.get("zone", "Research Facility")).to_upper()]
	_add_label(label_text, Vector3(0, 4.25, 6.5), 0.055, colour)
	var subtitle := _add_label("LOGIC PULSE SYSTEM ONLINE", Vector3(0, 3.6, -18.5), 0.032, Color("#ff4fd8"))
	subtitle.rotation_degrees.y = 180


func _add_label(text: String, position: Vector3, pixel_size: float, colour: Color, parent: Node = null) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.position = position
	label.pixel_size = pixel_size
	label.font_size = 48
	label.modulate = colour
	label.outline_size = 6
	label.outline_modulate = Color("#02060c")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	if parent == null:
		parent = self
	parent.add_child(label)
	return label


func _build_stations() -> void:
	var station_positions := [Vector3(-5.5, 0, 2.0), Vector3(5.5, 0, -5.0), Vector3(-4.5, 0, -12.0)]
	var station_list: Array = mission.get("stations", [])
	for i in station_list.size():
		var source: Dictionary = station_list[i]
		var data := source.duplicate(true)
		var position: Vector3 = station_positions[i % station_positions.size()]
		data["position"] = position
		data["completed"] = false
		data["index"] = i
		var node := _build_station_mesh(data, i)
		data["node"] = node
		stations.append(data)


func _build_station_mesh(station: Dictionary, index: int) -> Node3D:
	var root := Node3D.new()
	root.name = "Station_" + String(station.get("id", str(index)))
	root.position = station["position"]
	add_child(root)
	var topic_colour := Content.topic_colour(String(mission.get("topic", "")))
	var base := _mat("station_base", "#142f45", "", 0.0, 0.6, 0.35)
	var screen := _mat("station_screen_" + str(index), "#0b3a52", "#39e6ff", 1.2, 0.3, 0.3)
	_box(Vector3(1.9, 0.25, 1.3), Vector3(0, 0.12, 0), base, true, root)
	_box(Vector3(0.35, 1.5, 0.35), Vector3(0, 0.9, 0), base, true, root)
	var console_box := _box(Vector3(1.5, 0.9, 0.22), Vector3(0, 1.55, -0.1), base, true, root)
	console_box.rotation_degrees.x = -12
	var screen_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.25, 0.62)
	screen_mesh.mesh = plane
	screen_mesh.material_override = screen
	screen_mesh.position = Vector3(0, 1.58, 0.02)
	screen_mesh.rotation_degrees.x = -12
	root.add_child(screen_mesh)
	var ring_mesh := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.72
	torus.outer_radius = 0.82
	ring_mesh.mesh = torus
	ring_mesh.material_override = _mat("station_ring", "#2c596f", "#ff4fd8", 0.8, 0.4, 0.3)
	ring_mesh.position = Vector3(0, 2.25, 0)
	ring_mesh.rotation_degrees.x = 90
	root.add_child(ring_mesh)
	station["ring"] = ring_mesh
	station["screen_material"] = screen
	_add_label(String(station.get("label", "Console")), Vector3(0, 2.85, 0), 0.028, topic_colour, root)
	var light := OmniLight3D.new()
	light.light_color = topic_colour
	light.light_energy = 1.1
	light.omni_range = 4.5
	light.position = Vector3(0, 2.0, 0)
	root.add_child(light)
	return root


func _build_drones(count: int) -> void:
	for i in count:
		var drone := DroneScript.new()
		drone.name = "Drone_%d" % i
		var x := -9.0 + float(i % 4) * 6.0
		var z := 9.0 - float(i) * 3.2
		drone.position = Vector3(x, 1.4, z)
		drone.setup(self, Vector3(x, 1.4, z), i)
		add_child(drone)
		drones.append(drone)


func _build_exit_portal() -> void:
	var root := Node3D.new()
	root.name = "ExitPortal"
	root.position = Vector3(0, 1.9, -20.5)
	add_child(root)
	var frame := _mat("portal_frame", "#1a3d55", "", 0.0, 0.7, 0.3)
	var glow := _mat("portal_glow", "#401e56", "#ff4fd8", 1.8, 0.35, 0.3)
	for i in 3:
		var ring_mesh := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 1.1 + float(i) * 0.18
		torus.outer_radius = 1.23 + float(i) * 0.18
		ring_mesh.mesh = torus
		ring_mesh.material_override = glow if i == 1 else frame
		root.add_child(ring_mesh)
		_portal_rings.append(ring_mesh)
	var core := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.68
	sphere.height = 1.36
	core.mesh = sphere
	core.material_override = glow
	root.add_child(core)
	_portal_light = OmniLight3D.new()
	_portal_light.light_color = Color("#ff4fd8")
	_portal_light.light_energy = 1.5
	_portal_light.omni_range = 8
	root.add_child(_portal_light)
	_add_label("DEBRIEF PORTAL — COMPLETE ALL CONSOLES", Vector3(0, 3.6, -20.5), 0.024, Color("#ffc857"))
	_portal_area = Area3D.new()
	_portal_area.position = Vector3(0, 1.6, -20.5)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.2, 3.2, 1.0)
	shape.shape = box
	_portal_area.add_child(shape)
	add_child(_portal_area)
	_portal_area.body_entered.connect(_on_portal_body_entered)


func _on_portal_body_entered(body: Node) -> void:
	if showcase_mode or body == null or body.name != "Player":
		return
	if not _portal_open:
		Progress.notification.emit("The debrief portal is locked. Complete all three consoles first.", 2.5)
		return
	_finish_mission()


func _update_station_highlights() -> void:
	if player == null:
		return
	for station in stations:
		if not station.has("ring"):
			continue
		var ring: MeshInstance3D = station["ring"]
		var node: Node3D = station["node"]
		var distance := node.global_position.distance_to(player.global_position)
		var ring_mat := ring.material_override as StandardMaterial3D
		if ring_mat == null:
			continue
		if bool(station.get("completed", false)):
			ring_mat.emission = Color("#5cffb1")
			ring_mat.emission_energy = 1.8
		elif distance < 3.4:
			ring_mat.emission = Color("#ffc857")
			ring_mat.emission_energy = 2.6
		else:
			ring_mat.emission = Color("#ff4fd8")
			ring_mat.emission_energy = 0.8


func _check_drone_contact(delta: float) -> void:
	if player == null or not player.has_method("drain_stability"):
		return
	for drone in drones:
		if not is_instance_valid(drone) or bool(drone.get("disabled")):
			continue
		if drone.global_position.distance_to(player.global_position) < 1.35:
			player.drain_stability(16.0 * delta)


func try_interact() -> void:
	if player == null or stations.is_empty():
		return
	var forward := -player.global_transform.basis.z
	var nearest: Dictionary = {}
	var best_score := 99.0
	for station in stations:
		if bool(station.get("completed", false)):
			continue
		var node: Node3D = station["node"]
		var to_station := node.global_position - player.global_position
		var distance := to_station.length()
		if distance > 3.3:
			continue
		var facing := 0.0 if distance < 0.01 else forward.dot(to_station.normalized())
		var score := distance - facing * 0.8
		if score < best_score:
			best_score = score
			nearest = station
	if nearest.is_empty():
		Progress.notification.emit("Move closer to a glowing console and look at it.", 1.8)
		return
	Audio.play("station")
	station_activated.emit(nearest)


func complete_station(station: Dictionary) -> void:
	for current in stations:
		if String(current.get("id", "")) == String(station.get("id", "")):
			current["completed"] = true
			if current.has("ring"):
				var ring := current["ring"] as MeshInstance3D
				var material := ring.material_override as StandardMaterial3D
				if material != null:
					material.emission = Color("#5cffb1")
			var screen_mat: StandardMaterial3D = current.get("screen_material")
			if screen_mat != null:
				screen_mat.emission = Color("#5cffb1")
			var node: Node3D = current["node"]
			_add_label("ONLINE", Vector3(0, 3.15, 0), 0.024, Color("#5cffb1"), node)
			break
	Audio.play("correct")
	Progress.notification.emit("Console restored: %s" % String(station.get("action", "System online")), 2.4)
	if _all_stations_complete():
		_open_portal()


func _all_stations_complete() -> bool:
	for station in stations:
		if not bool(station.get("completed", false)):
			return false
	return true


func _open_portal() -> void:
	if _portal_open:
		return
	_portal_open = true
	var glow := _mat("portal_glow", "#401e56", "#5cffb1", 2.4, 0.35, 0.3)
	for ring in _portal_rings:
		if ring.material_override == _mat("portal_glow", "#401e56", "#ff4fd8", 1.8, 0.35, 0.3):
			ring.material_override = glow
	if _portal_light != null:
		_portal_light.light_color = Color("#5cffb1")
	Progress.notification.emit("All consoles restored. The debrief portal is open.", 3.5)
	Audio.play("badge")


func on_drone_disabled() -> void:
	_drones_disabled += 1


func record_answer_result(q: Dictionary, correct: bool, attempts: int, award_score: int) -> void:
	_mission_stats["questions"] = int(_mission_stats.get("questions", 0)) + 1
	if correct:
		_mission_stats["correct"] = int(_mission_stats.get("correct", 0)) + 1
		if attempts <= 1:
			_mission_stats["first_try"] = int(_mission_stats.get("first_try", 0)) + 1
		if attempts > 1:
			_mission_stats["recovered"] = true
	else:
		_mission_stats["wrong"] = int(_mission_stats.get("wrong", 0)) + 1
	_mission_stats["score"] = int(_mission_stats.get("score", 0)) + award_score


func _finish_mission() -> void:
	if not _portal_open:
		return
	var total_questions := maxi(1, int(_mission_stats.get("questions", 1)))
	var correct := int(_mission_stats.get("correct", 0))
	var elapsed := maxi(1, int(Time.get_ticks_msec() / 1000.0 - _start_time))
	var stability := 0
	if player != null and player.has_method("get_stability"):
		stability = int(player.get_stability())
	var results := {
		"mission_id": String(mission.get("id", "")),
		"mission_title": String(mission.get("title", "")),
		"stations": _completed_station_count(),
		"stations_total": stations.size(),
		"questions": total_questions,
		"correct": correct,
		"first_try": int(_mission_stats.get("first_try", 0)),
		"wrong": int(_mission_stats.get("wrong", 0)),
		"accuracy": int(round(100.0 * float(correct) / float(total_questions))),
		"drones_disabled": _drones_disabled,
		"drones_total": drones.size(),
		"all_drones_disabled": _drones_disabled >= drones.size(),
		"stability": stability,
		"elapsed": elapsed,
		"score": int(_mission_stats.get("score", 0)),
		"recovered": bool(_mission_stats.get("recovered", false))
	}
	mission_completed.emit(results)


func _completed_station_count() -> int:
	var count := 0
	for station in stations:
		if bool(station.get("completed", false)):
			count += 1
	return count


func get_objective_text() -> String:
	var done := _completed_station_count()
	if not _portal_open:
		var objectives: Array = mission.get("objectives", [])
		if done < objectives.size():
			return String(objectives[done])
		return "Complete the remaining consoles."
	return "Enter the debrief portal to finish the mission."


func get_station_states() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for station in stations:
		result.append({
			"label": String(station.get("label", "Console")),
			"completed": bool(station.get("completed", false)),
			"symbol": "✓" if bool(station.get("completed", false)) else "◇"
		})
	return result


func spawn_pulse(origin: Vector3, direction: Vector3) -> void:
	var pulse := PulseScript.new()
	pulse.position = origin
	pulse.setup(self, direction)
	add_child(pulse)
	Audio.play("pulse", 0.7)


func burst(position: Vector3, colour: Color, count: int = 12) -> void:
	var shard_mat := _mat("burst_" + colour.to_html(), "#ffffff", colour.to_html(true), 2.2, 0.0, 0.4)
	for i in count:
		var shard := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.055
		mesh.height = 0.11
		shard.mesh = mesh
		shard.material_override = shard_mat
		shard.position = position
		add_child(shard)
		var angle := TAU * float(i) / float(count)
		var speed := 1.6 + randf() * 1.4
		var offset := Vector3(cos(angle) * speed, 1.0 + randf() * 1.8, sin(angle) * speed)
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(shard, "position", position + offset, 0.45)
		tween.tween_property(shard, "scale", Vector3.ZERO, 0.45)
		tween.chain().tween_callback(shard.queue_free)
