extends MultiMeshInstance3D
class_name CutEffects

# Sparks and shock waves (Settings.cut_effects). Everything moves in the shader,
# so an effect costs a single write when it starts and all of them one draw call.

enum Kind {CUT, EXPLOSION, CLASH}

const MAX_EFFECTS := 24
const SPARKS := 26
const LIFETIME := 0.55
# how close two sabers have to be to throw sparks
const CLASH_DISTANCE := 0.05

@export var left_saber: LightSaber
@export var right_saber: LightSaber

@onready var _material := material_override as ShaderMaterial

var _next := 0
var _time := 0.0
var _busy_until := 0.0
var _next_clash := 0.0

func _ready() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = _build_mesh()
	multimesh.instance_count = MAX_EFFECTS
	for i in MAX_EFFECTS:
		multimesh.set_instance_custom_data(i, Color(-100, 0, 0, 0))
	custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))
	# one effect far below the ground, so that the shader is ready for the first cut
	_start(Vector3(0, -40, -5), Vector3.RIGHT, Color.BLACK, 0.01, Kind.CUT)

static func _build_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part in 3 + SPARKS:
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_uv(corner)
			st.set_uv2(Vector2(part, 0))
			st.add_vertex(Vector3.ZERO)
	return st.commit()

func show_cut(at: Vector3, cut_speed: Vector3, color: Color, good: bool, size := 1.0) -> void:
	var direction := Vector3(cut_speed.x, cut_speed.y, 0.0)
	direction = direction.normalized() if direction.length_squared() > 0.0001 else Vector3.DOWN
	_start(at, direction, color if good else Color(0.5, 0.5, 0.5), size if good else size * 0.6, Kind.CUT)

func show_explosion(at: Vector3) -> void:
	_start(at, Vector3.UP, Color(1.0, 0.18, 0.08), 1.25, Kind.EXPLOSION)

func _start(at: Vector3, direction: Vector3, color: Color, size: float, kind: Kind) -> void:
	var across := direction.cross(Vector3.BACK).normalized()
	multimesh.set_instance_transform(_next, Transform3D(direction, across, Vector3.BACK, at))
	multimesh.set_instance_color(_next, color.srgb_to_linear())
	multimesh.set_instance_custom_data(_next, Color(_time, randf(), size, float(kind)))
	_next = (_next + 1) % MAX_EFFECTS
	_busy_until = _time + LIFETIME
	visible = true

func _process(delta: float) -> void:
	_time += delta
	if Settings.cut_effects:
		_check_clash()
	if not visible: return
	if _time > _busy_until:
		visible = false
		# small numbers stay exact in the shader
		_time = 0.0
		_next_clash = 0.0
		return
	_material.set_shader_parameter(&"now", _time)

func _check_clash() -> void:
	if _time < _next_clash or not left_saber.is_extended() or not right_saber.is_extended(): return
	var points := Geometry3D.get_closest_points_between_segments(
		left_saber.global_position, left_saber.saber_end,
		right_saber.global_position, right_saber.saber_end)
	if points[0].distance_squared_to(points[1]) > CLASH_DISTANCE * CLASH_DISTANCE: return
	_next_clash = _time + 0.07
	_start((points[0] + points[1]) * 0.5, Vector3(randf() - 0.5, randf() - 0.5, 0).normalized(), Color(1.0, 0.85, 0.6), 0.35, Kind.CLASH)
