extends CharacterBody3D
## First-person explorer. Movement, mouse look, Logic Pulse and stability field.
## The stability field is a non-lethal shield; running out resets position only.

const WALK_SPEED := 5.2
const SPRINT_SPEED := 8.0
const CROUCH_SPEED := 2.8
const JUMP_VELOCITY := 5.0
const GRAVITY := 16.0

var facility: Node = null
var camera: Camera3D = null
var flashlight: SpotLight3D = null
var tool_root: Node3D = null
var stability: float = 100.0
var control_enabled: bool = true
var spawn_point: Vector3 = Vector3.ZERO

var _bob_time: float = 0.0
var _pulse_cooldown: float = 0.0
var _camera_base_y: float = 1.55
var _flashlight_on: bool = true


func setup(facility_node: Node, spawn: Vector3) -> void:
	facility = facility_node
	spawn_point = spawn
	position = spawn
	_build_body()
	_build_camera()
	_build_tool()
	camera.make_current()


func _build_body() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "FirstPersonCamera"
	camera.position = Vector3(0, _camera_base_y, 0)
	camera.fov = 74
	camera.near = 0.05
	camera.far = 200
	add_child(camera)
	flashlight = SpotLight3D.new()
	flashlight.position = Vector3(0.12, -0.12, -0.1)
	flashlight.light_color = Color("#d9f6ff")
	flashlight.light_energy = 2.2
	flashlight.spot_range = 22
	flashlight.spot_angle = 0.55
	flashlight.spot_angle_attenuation = 0.35
	camera.add_child(flashlight)


func _build_tool() -> void:
	tool_root = Node3D.new()
	tool_root.name = "LogicPulseTool"
	tool_root.position = Vector3(0.42, -0.34, -0.78)
	camera.add_child(tool_root)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("#1d3b52")
	metal.metallic = 0.75
	metal.roughness = 0.25
	var glow := StandardMaterial3D.new()
	glow.emission_enabled = true
	glow.emission = Color("#39e6ff")
	glow.emission_energy = 3.0
	glow.albedo_color = Color("#bff8ff")
	var barrel := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.05
	cylinder.bottom_radius = 0.08
	cylinder.height = 0.5
	barrel.mesh = cylinder
	barrel.rotation_degrees.x = 90
	barrel.position.z = -0.2
	barrel.material_override = metal
	tool_root.add_child(barrel)
	var tip := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.055
	torus.outer_radius = 0.085
	tip.mesh = torus
	tip.position.z = -0.47
	tip.material_override = glow
	tool_root.add_child(tip)
	var grip := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.12, 0.22, 0.14)
	grip.mesh = box
	grip.position = Vector3(0, -0.14, 0.08)
	grip.rotation_degrees.x = -18
	grip.material_override = metal
	tool_root.add_child(grip)


func _physics_process(delta: float) -> void:
	_pulse_cooldown = maxf(0.0, _pulse_cooldown - delta)
	if not control_enabled:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var crouching := Input.is_action_pressed("crouch")
	var sprinting := Input.is_action_pressed("sprint") and not crouching
	var target_speed := WALK_SPEED
	if sprinting:
		target_speed = SPRINT_SPEED
	elif crouching:
		target_speed = CROUCH_SPEED
	if direction.length() > 0.0:
		velocity.x = direction.x * target_speed
		velocity.z = direction.z * target_speed
		_bob_time += delta * (10.0 if sprinting else 7.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, target_speed * delta * 4.0)
		velocity.z = move_toward(velocity.z, 0.0, target_speed * delta * 4.0)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	if Input.is_action_just_pressed("jump") and is_on_floor() and not crouching:
		velocity.y = JUMP_VELOCITY
	move_and_slide()

	var target_y := _camera_base_y - 0.4 if crouching else _camera_base_y
	camera.position.y = lerpf(camera.position.y, target_y, delta * 10.0)
	var moving := direction.length() > 0.0 and is_on_floor()
	var bob_amount := 0.035 if moving else 0.008
	var reduced := bool(Progress.settings.get("reduced_motion", false))
	camera.position.y += sin(_bob_time) * bob_amount * (0.3 if reduced else 1.0)
	if tool_root != null:
		tool_root.position.y = -0.34 + sin(_bob_time * 0.5) * (0.008 if reduced else 0.018)
	stability = minf(100.0, stability + delta * 2.5)


func _unhandled_input(event: InputEvent) -> void:
	if not control_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sensitivity := float(Progress.settings.get("sensitivity", 0.0022))
		var invert := -1.0 if bool(Progress.settings.get("invert_y", false)) else 1.0
		rotate_y(-event.relative.x * sensitivity)
		camera.rotation.x = clampf(camera.rotation.x - event.relative.y * sensitivity * invert, -1.25, 1.25)
	if event.is_action_pressed("pulse"):
		fire_pulse()
	if event.is_action_pressed("interact"):
		if facility != null and facility.has_method("try_interact"):
			facility.try_interact()
	if event.is_action_pressed("flashlight"):
		_flashlight_on = not _flashlight_on
		flashlight.visible = _flashlight_on
		Audio.play("ui_hover", 0.5)
	if event.is_action_pressed("hint"):
		Progress.notification.emit("Console: walk up to a glowing terminal and press E, or fire the Logic Pulse at it.", 3.0)


func fire_pulse() -> void:
	if _pulse_cooldown > 0.0 or facility == null:
		return
	_pulse_cooldown = 0.32
	var origin := camera.global_position + (-camera.global_transform.basis.z * 0.6)
	var direction := -camera.global_transform.basis.z
	facility.spawn_pulse(origin, direction)
	if tool_root != null:
		var tween := create_tween()
		tween.tween_property(tool_root, "position", Vector3(0.42, -0.34, -0.92), 0.08)
		tween.tween_property(tool_root, "position", Vector3(0.42, -0.34, -0.78), 0.16)


func drain_stability(amount: float) -> void:
	if not control_enabled:
		return
	stability -= amount
	if stability <= 0.0:
		stability = 55.0
		position = spawn_point
		velocity = Vector3.ZERO
		Progress.notification.emit("Stability restored at the entry checkpoint. Reposition and continue.", 3.0)
		Audio.play("ui_error", 0.6)


func get_stability() -> float:
	return stability


func set_controls_enabled(enabled: bool) -> void:
	control_enabled = enabled
	if not enabled:
		velocity = Vector3.ZERO
