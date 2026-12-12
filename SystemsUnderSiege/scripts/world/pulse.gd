extends Node3D
## Non-lethal Logic Pulse projectile. It disables drones and can switch on a
## nearby learning console. It never causes damage or graphic effects.

var facility: Node = null
var direction: Vector3 = Vector3.FORWARD
var speed: float = 22.0
var life: float = 0.0
var max_life: float = 1.8
var travelled: float = 0.0

var _core: MeshInstance3D = null
var _trail: Array[MeshInstance3D] = []


func setup(facility_node: Node, dir: Vector3) -> void:
	facility = facility_node
	direction = dir.normalized()
	_build_mesh()


func _build_mesh() -> void:
	var material := StandardMaterial3D.new()
	material.emission_enabled = true
	material.emission = Color("#39e6ff")
	material.emission_energy = 3.2
	material.albedo_color = Color("#bff8ff")
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color.a = 0.9
	_core = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.16
	sphere.height = 0.32
	_core.mesh = sphere
	_core.material_override = material
	add_child(_core)
	for i in 4:
		var shard := MeshInstance3D.new()
		var small := SphereMesh.new()
		small.radius = 0.11 - float(i) * 0.018
		small.height = small.radius * 2
		shard.mesh = small
		shard.material_override = material
		shard.position = -direction * float(i + 1) * 0.28
		add_child(shard)
		_trail.append(shard)


func _process(delta: float) -> void:
	life += delta
	var step := direction * speed * delta
	position += step
	travelled += speed * delta
	_core.scale = Vector3.ONE * (1.0 + sin(life * 30.0) * 0.18)
	if _check_hits():
		return
	if life >= max_life or travelled > 30.0:
		queue_free()


func _check_hits() -> bool:
	if facility == null:
		return false
	var drones: Array = facility.get("drones") if facility.get("drones") is Array else []
	for drone in drones:
		if not is_instance_valid(drone) or bool(drone.get("disabled")):
			continue
		if global_position.distance_to(drone.global_position) < 0.85:
			drone.disable()
			_finish_hit(Color("#39e6ff"))
			return true
	var stations: Array = facility.get("stations") if facility.get("stations") is Array else []
	for station in stations:
		if not (station is Dictionary) or bool(station.get("completed", false)):
			continue
		var node: Node3D = station.get("node")
		if node != null and global_position.distance_to(node.global_position + Vector3(0, 1.5, 0)) < 1.0:
			facility.station_activated.emit(station)
			_finish_hit(Color("#ffc857"))
			return true
	return false


func _finish_hit(colour: Color) -> void:
	if facility != null and facility.has_method("burst"):
		facility.burst(global_position, colour, 10)
	queue_free()
