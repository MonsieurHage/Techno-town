extends Node3D
## Rogue maintenance drone. It never attacks with force; it only drains the
## player's stability field until it is disabled by a Logic Pulse.

var facility: Node = null
var disabled: bool = false
var patrol_origin: Vector3 = Vector3.ZERO
var phase: float = 0.0
var speed: float = 1.2

var _body: MeshInstance3D = null
var _eye: MeshInstance3D = null
var _ring: MeshInstance3D = null


func setup(facility_node: Node, origin: Vector3, index: int) -> void:
	facility = facility_node
	patrol_origin = origin
	phase = float(index) * 1.7
	speed = 1.0 + float(index % 3) * 0.22
	_build_mesh(index)


func _build_mesh(index: int) -> void:
	var shell := StandardMaterial3D.new()
	shell.albedo_color = Color("#29455c")
	shell.metallic = 0.7
	shell.roughness = 0.28
	var glow := StandardMaterial3D.new()
	glow.emission_enabled = true
	glow.emission = Color("#ff4fd8") if index % 2 == 0 else Color("#ffc857")
	glow.emission_energy = 2.2
	glow.albedo_color = Color("#402040")

	_body = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.42
	sphere.height = 0.84
	_body.mesh = sphere
	_body.material_override = shell
	add_child(_body)

	_eye = MeshInstance3D.new()
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.13
	eye_mesh.height = 0.26
	_eye.mesh = eye_mesh
	_eye.material_override = glow
	_eye.position = Vector3(0, 0, -0.4)
	add_child(_eye)

	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.52
	torus.outer_radius = 0.6
	_ring.mesh = torus
	_ring.material_override = glow
	_ring.rotation_degrees.x = 90
	add_child(_ring)

	var light := OmniLight3D.new()
	light.light_color = glow.emission
	light.light_energy = 0.8
	light.omni_range = 3.2
	add_child(light)


func _process(delta: float) -> void:
	if disabled:
		return
	phase += delta * speed
	position.x = patrol_origin.x + sin(phase) * 2.4
	position.z = patrol_origin.z + cos(phase * 0.7) * 1.8
	position.y = patrol_origin.y + sin(phase * 2.0) * 0.22
	_ring.rotation.z += delta * 2.4
	if _eye != null:
		_eye.scale = Vector3.ONE * (1.0 + sin(phase * 4.0) * 0.08)


func disable() -> void:
	if disabled:
		return
	disabled = true
	Audio.play("disable")
	if facility != null:
		if facility.has_method("burst"):
			facility.burst(global_position, Color("#39e6ff"), 14)
		if facility.has_method("on_drone_disabled"):
			facility.on_drone_disabled()
	var glow_mat := StandardMaterial3D.new()
	glow_mat.emission_enabled = true
	glow_mat.emission = Color("#5cffb1")
	glow_mat.emission_energy = 1.2
	glow_mat.albedo_color = Color("#2b6a55")
	_body.material_override = glow_mat
	_progress_shutdown()


func _progress_shutdown() -> void:
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector3(0.01, 0.01, 0.01), 0.45)
	tween.tween_property(self, "rotation", rotation + Vector3(0, TAU, 0), 0.45)
	tween.chain().tween_callback(queue_free)
