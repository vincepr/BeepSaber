extends Node3D
class_name SceneryBase

# The parts that the sceneries are made of. A scenery builds itself in _ready()
# and moves in animate(). Nearly everything of one kind is a single draw call.

const BEAM_SHADER := preload("res://game/Scenery/beam.gdshader")
const RING_BODY_SHADER := preload("res://game/Scenery/ring_body.gdshader")
const RING_HALO_SHADER := preload("res://game/Scenery/ring_halo.gdshader")
const FLOOR_SHADER := preload("res://game/Scenery/floor.gdshader")
const DUST_SHADER := preload("res://game/Scenery/dust.gdshader")
const EQUALIZER_SHADER := preload("res://game/Scenery/equalizer.gdshader")

enum Light {BACK, RINGS, LEFT, RIGHT, CENTER}

# drawn first to last: what is mirrored in the floor, the floor, everything else
const PRIORITY_MIRRORED := -20
const PRIORITY_FLOOR := -10

const EVERYWHERE := AABB(Vector3(-200, -200, -200), Vector3(400, 400, 400))

var ring_center := Vector3(0, 3.2, 0)
var ring_first := 9.0
var ring_gap := 4.0
var ring_zoom_gap := 2.6
var ring_twist := 0.0

# the second one is the mirror image
var _rings: Array[MultiMesh] = []
var _ring_angles := PackedFloat32Array()
var _ring_goal := 0.0
var _ring_spread := 1.0
var _ring_spread_goal := 1.0

# lasers that swing: x is the rest angle, y how far it swings, z where in the swing it is
var _lasers: MultiMesh = null
var _laser_origins := PackedVector3Array()
var _laser_swings := PackedVector3Array()
var _laser_lengths := PackedFloat32Array()
var _laser_types := PackedInt32Array()
var _laser_radius := 0.25
var _laser_speeds := {Light.LEFT: 1.0, Light.RIGHT: 1.0}

var _equalizer: ShaderMaterial = null

func animate(delta: float, moving: bool, bands: PackedFloat32Array) -> void:
	if not _rings.is_empty():
		_animate_rings(delta)
	if _lasers and moving:
		_animate_lasers(delta)
	if _equalizer:
		_equalizer.set_shader_parameter(&"bands", bands)

# --- light show

func spin_rings() -> void:
	_ring_goal += PI * 0.5 * (1.0 if randf() < 0.5 else -1.0)
	ring_twist = randf_range(-0.12, 0.12)

func zoom_rings(zoomed_in: bool) -> void:
	_ring_spread_goal = 0.0 if zoomed_in else 1.0

func set_laser_speed(type: int, speed: float) -> void:
	_laser_speeds[type] = speed * 0.35
	# a new position, so that repeated events of the same speed can be seen
	for i in _laser_types.size():
		if _laser_types[i] == type and speed > 0.0:
			_laser_swings[i].z = randf() * TAU

# --- parts

func add_mesh(mesh: Mesh, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	return _add_visual(instance) as MeshInstance3D

func _add_visual(instance: GeometryInstance3D) -> GeometryInstance3D:
	# visible to both spectator and player
	instance.layers = 3
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = EVERYWHERE
	add_child(instance)
	return instance

static func make_material(shader: Shader, parameters := {}, priority := 0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.render_priority = priority
	for key: StringName in parameters:
		material.set_shader_parameter(key, parameters[key])
	return material

func make_multimesh(mesh: Mesh, count: int) -> MultiMesh:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = mesh
	multimesh.instance_count = count
	return multimesh

func add_multimesh(multimesh: MultiMesh, material: ShaderMaterial = null) -> MultiMeshInstance3D:
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multimesh
	instance.material_override = material
	return _add_visual(instance) as MultiMeshInstance3D

# The same things once more, upside down below the floor
func add_mirror_image(original: GeometryInstance3D) -> void:
	var mirrored := original.duplicate() as GeometryInstance3D
	mirrored.scale.y = -1.0
	if original.material_override:
		mirrored.material_override = original.material_override.duplicate()
		mirrored.material_override.render_priority = PRIORITY_MIRRORED
	add_child(mirrored)

func add_sky(shader: Shader, parameters := {}) -> ShaderMaterial:
	var sphere := SphereMesh.new()
	sphere.radius = 100.0
	sphere.height = 200.0
	sphere.radial_segments = 32
	sphere.rings = 16
	sphere.flip_faces = true
	# the last of the opaque things, so hidden parts cost nothing
	var material := make_material(shader, parameters, 100)
	add_mesh(sphere, material)
	return material

func add_floor(parameters := {}, half_width := 90.0) -> ShaderMaterial:
	var plane := PlaneMesh.new()
	plane.size = Vector2(half_width * 2.0, 100.0)
	plane.center_offset = Vector3(0, -0.012, -40.0)
	var material := make_material(FLOOR_SHADER, parameters, PRIORITY_FLOOR)
	add_mesh(plane, material)
	return material

func add_dust(count: int, parameters := {}) -> void:
	add_multimesh(make_multimesh(_quad(), count), make_material(DUST_SHADER, parameters))

# Beams that do not move. Each one is [from, to, radius, light, brightness, fade in, fade out]
func add_beams(beams: Array, mirrored := true) -> void:
	var multimesh := make_multimesh(_strip(), beams.size())
	for i in beams.size():
		var beam: Array = beams[i]
		multimesh.set_instance_transform(i, _beam_transform(beam[0], beam[1] - beam[0], beam[2]))
		multimesh.set_instance_custom_data(i, Color(beam[3], beam[4], beam[5], beam[6]))
	var instance := add_multimesh(multimesh, make_material(BEAM_SHADER))
	if mirrored:
		add_mirror_image(instance)

# Lasers that swing left and right. Each one is [origin, rest angle, swing, length, light, brightness]
func add_lasers(lasers: Array, radius: float, mirrored := true) -> void:
	_laser_radius = radius
	_lasers = make_multimesh(_strip(), lasers.size())
	for i in lasers.size():
		var laser: Array = lasers[i]
		_laser_origins.append(laser[0])
		_laser_swings.append(Vector3(laser[1], laser[2], i * 0.9))
		_laser_lengths.append(laser[3])
		_laser_types.append(laser[4])
		_lasers.set_instance_custom_data(i, Color(laser[4], laser[5], 0.0, 0.9))
	var instance := add_multimesh(_lasers, make_material(BEAM_SHADER))
	if mirrored:
		add_mirror_image(instance)
	_animate_lasers(0.0)

func _animate_lasers(delta: float) -> void:
	for i in _laser_origins.size():
		var swing := _laser_swings[i]
		swing.z = fposmod(swing.z + delta * (_laser_speeds.get(_laser_types[i], 0.3) as float), TAU)
		_laser_swings[i] = swing
		var angle := swing.x + sin(swing.z) * swing.y
		var along := Vector3(sin(angle), cos(angle), sin(swing.z * 2.0) * 0.12) * _laser_lengths[i]
		_lasers.set_instance_transform(i, _beam_transform(_laser_origins[i], along, _laser_radius))

static func _beam_transform(origin: Vector3, along: Vector3, radius: float) -> Transform3D:
	var side := along.cross(Vector3.FORWARD if absf(along.normalized().z) < 0.9 else Vector3.UP).normalized()
	return Transform3D(side * radius, along, side.cross(along).normalized() * radius, origin)

# A row of frames around the track. The outline has its corners in order.
func add_rings(outline: PackedVector2Array, count: int, width: float, depth: float, parameters := {}, mirrored := true) -> void:
	_ring_angles.resize(count)
	for mirror_image: bool in ([false, true] if mirrored else [false]):
		var mesh := _build_frame(outline, width, depth)
		parameters[&"above_floor"] = -1.0 if mirror_image else float(mirrored)
		mesh.surface_set_material(0, make_material(RING_BODY_SHADER, parameters))
		mesh.surface_set_material(1, make_material(RING_HALO_SHADER, {&"above_floor": parameters[&"above_floor"]}, PRIORITY_MIRRORED if mirror_image else 0))
		var multimesh := make_multimesh(mesh, count)
		_rings.append(multimesh)
		add_multimesh(multimesh).scale.y = -1.0 if mirror_image else 1.0
	_animate_rings(0.0)

func _animate_rings(delta: float) -> void:
	_ring_spread = lerpf(_ring_spread, _ring_spread_goal, 1.0 - exp(-delta * 3.0))
	var gap := lerpf(ring_zoom_gap, ring_gap, _ring_spread)
	for i in _ring_angles.size():
		# the rings further away follow later, so the turn runs through the row
		var speed := 5.0 / (1.0 + i * 0.35)
		_ring_angles[i] = lerpf(_ring_angles[i], _ring_goal + ring_twist * i, 1.0 - exp(-delta * speed))
		var place := Transform3D(Basis(Vector3.BACK, _ring_angles[i]), ring_center + Vector3(0, 0, -ring_first - i * gap))
		for multimesh in _rings:
			multimesh.set_instance_transform(i, place)

# Columns that show the frequency bands, in two rows beside the track
func add_equalizer(per_side: int, x: float, first_z: float, gap: float, height: float, parameters := {}) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(0.5, 1.0, 0.5)
	var multimesh := make_multimesh(raised(box), per_side * 2)
	for i in per_side * 2:
		var right := i >= per_side
		var step := i % per_side
		multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(x if right else -x, 0.0, -first_z - step * gap)))
		multimesh.set_instance_custom_data(i, Color(step * SceneryDriver.BANDS / per_side, float(right), 0, 0))
	parameters[&"height"] = height
	_equalizer = make_material(EQUALIZER_SHADER, parameters)
	var instance := add_multimesh(multimesh, _equalizer)
	# shares the material, so that the mirror image follows the music as well
	var mirrored := instance.duplicate() as MultiMeshInstance3D
	mirrored.scale.y = -1.0
	add_child(mirrored)

# --- meshes

static func _quad() -> ArrayMesh:
	return _grid(1)

# a strip with several steps, because long beams need to turn along the way
static func _strip() -> ArrayMesh:
	return _grid(8)

static func _grid(steps: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in steps + 1:
		for x in 2:
			var uv := Vector2(x, float(i) / steps)
			st.set_uv(uv)
			st.add_vertex(Vector3(uv.x - 0.5, uv.y, 0))
	return st.commit()

# Surface 0 is the frame itself, surface 1 the glow around its inner edge
static func _build_frame(outline: PackedVector2Array, width: float, depth: float) -> ArrayMesh:
	var body := SurfaceTool.new()
	var halo := SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	halo.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := outline.size()
	var miters := PackedVector2Array()
	for i in count:
		var before := (outline[i] - outline[i - 1]).normalized().orthogonal()
		var after := (outline[(i + 1) % count] - outline[i]).normalized().orthogonal()
		var miter := (before + after).normalized()
		miter /= miter.dot(before)
		# always pointing outwards
		miters.append(miter if miter.dot(outline[i]) > 0.0 else -miter)
	for i in count:
		var j := (i + 1) % count
		var inner_a := outline[i]
		var inner_b := outline[j]
		var outer_a := inner_a + miters[i] * width
		var outer_b := inner_b + miters[j] * width
		# front
		_add_quad(body, [_at(inner_a, 0), _at(outer_a, 0), _at(outer_b, 0), _at(inner_b, 0)], [0.0, 1.0, 1.0, 0.0], 0.0, Vector3.BACK)
		# inside, which is what one sees of a frame while passing through
		var inwards := -(miters[i] + miters[j]).normalized()
		_add_quad(body, [_at(inner_a, 0), _at(inner_b, 0), _at(inner_b, -depth), _at(inner_a, -depth)], [0.0, 0.0, 1.0, 1.0], 1.0, Vector3(inwards.x, inwards.y, 0))
		var glow := width * 1.6
		_add_quad(halo, [_at(inner_a - miters[i] * glow, 0.02), _at(inner_a + miters[i] * glow, 0.02), _at(inner_b + miters[j] * glow, 0.02), _at(inner_b - miters[j] * glow, 0.02)], [0.0, 1.0, 1.0, 0.0], 0.0, Vector3.BACK)
	return halo.commit(body.commit())

static func _at(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)

static func _add_quad(st: SurfaceTool, corners: Array, across: Array, inside: float, normal: Vector3) -> void:
	# front faces are clockwise when seen from the side the normal points to
	var turn := ((corners[1] - corners[0]) as Vector3).cross(corners[2] - corners[0]).dot(normal)
	for i: int in ([0, 2, 1, 0, 3, 2] if turn > 0.0 else [0, 1, 2, 0, 2, 3]):
		st.set_uv(Vector2(across[i], 0))
		st.set_uv2(Vector2(inside, 0))
		st.set_normal(normal)
		st.add_vertex(corners[i])

# moves the origin of a mesh of height 1 to its foot
static func raised(source: PrimitiveMesh) -> ArrayMesh:
	var arrays := source.get_mesh_arrays()
	var vertices := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
	for i in vertices.size():
		vertices[i].y += 0.5
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

# corners of a regular polygon, the first one on top
static func polygon(corners: int, radius: float, turn := 0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in corners:
		points.append(Vector2.UP.rotated(turn + TAU * i / corners) * -radius)
	return points
