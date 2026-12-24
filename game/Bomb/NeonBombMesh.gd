extends MeshInstance3D

# A mine with a glowing core. One mesh is shared by all bombs.

const CORE_RADIUS := 0.135
const SPIKE_LENGTH := 0.115
const SPIKE_RADIUS := 0.085
const SPIKE_SIDES := 5

static var _shared: ArrayMesh = null

func _ready() -> void:
	if not _shared:
		_shared = _build()
	mesh = _shared

static func _build() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var core := SphereMesh.new()
	core.radius = CORE_RADIUS
	core.height = CORE_RADIUS * 2.0
	core.radial_segments = 16
	core.rings = 8
	var arrays := core.get_mesh_arrays()
	var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	for index: int in arrays[Mesh.ARRAY_INDEX]:
		st.set_uv(Vector2.ZERO)
		st.set_normal(vertices[index].normalized())
		st.add_vertex(vertices[index])
	# one spike on every corner of an icosahedron
	var golden := (1.0 + sqrt(5.0)) * 0.5
	for a: float in [-1.0, 1.0]:
		for b: float in [-golden, golden]:
			for direction: Vector3 in [Vector3(0, a, b), Vector3(a, b, 0), Vector3(b, 0, a)]:
				_add_spike(st, direction.normalized())
	var result := st.commit()
	var material := ShaderMaterial.new()
	material.shader = preload("res://game/Bomb/neon_bomb.gdshader")
	result.surface_set_material(0, material)
	return result

static func _add_spike(st: SurfaceTool, direction: Vector3) -> void:
	var side := direction.cross(Vector3(0.3, 1.0, 0.2)).normalized()
	var other := direction.cross(side)
	var tip := direction * (CORE_RADIUS + SPIKE_LENGTH)
	var foot := direction * CORE_RADIUS * 0.80
	for i in SPIKE_SIDES:
		var a := TAU * i / SPIKE_SIDES
		var b := TAU * (i + 1) / SPIKE_SIDES
		var low_a := foot + (side * cos(a) + other * sin(a)) * SPIKE_RADIUS
		var low_b := foot + (side * cos(b) + other * sin(b)) * SPIKE_RADIUS
		var normal := (low_b - low_a).cross(tip - low_a).normalized()
		var points := [[low_a, 0.12], [tip, 1.0], [low_b, 0.12]]
		if normal.dot(low_a - foot) < 0.0:
			normal = -normal
			points.reverse()
		for point: Array in points:
			st.set_uv(Vector2(point[1], 0))
			st.set_normal(normal)
			st.add_vertex(point[0])
