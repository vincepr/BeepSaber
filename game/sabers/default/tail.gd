extends Node3D
class_name SaberTail

# has to match SAMPLES in tail.gdshader
const SAMPLES := 32
# keeps the trail at full length when the game runs faster than any headset
const MIN_SAMPLE_TIME := 0.15 / (SAMPLES - 2)

static var _strip: ArrayMesh

@onready var mesh := $Mesh as MeshInstance3D
@onready var material := mesh.material_override as ShaderMaterial

@export var size := 1.0

var _base_positions := PackedVector3Array()
var _tip_positions := PackedVector3Array()
var _sample_times := PackedFloat32Array()
var _travel := PackedFloat32Array()
var _time := 0.0

func _ready() -> void:
	if not _strip:
		_strip = _build_strip()
	mesh.mesh = _strip
	# the shader places the vertices in world space
	mesh.top_level = true
	mesh.global_transform = Transform3D.IDENTITY
	mesh.custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))
	mesh.visible = false
	_base_positions.resize(SAMPLES)
	_tip_positions.resize(SAMPLES)
	_sample_times.resize(SAMPLES)
	_travel.resize(SAMPLES)
	_apply_style()
	Settings.changed.connect(_on_setting_changed)

func _on_setting_changed(key: StringName) -> void:
	if key == &"trail_style":
		_apply_style()

func _apply_style() -> void:
	material.set_shader_parameter(&"style", Settings.trail_style)

static func _build_strip() -> ArrayMesh:
	var vertices := PackedVector3Array()
	for i in SAMPLES:
		vertices.append(Vector3(i, 0, 0))
		vertices.append(Vector3(i, 1, 0))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var strip := ArrayMesh.new()
	strip.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, arrays)
	return strip

func set_color(color: Color) -> void:
	material.set_shader_parameter(&"color", color)

func _process(delta: float) -> void:
	if not visible or size <= 0:
		mesh.visible = false
		return
	
	_time += delta
	var base := global_position
	var tip := to_global(position + Vector3(0, size, 0))
	if not mesh.visible:
		# starting again: forget where the saber was before
		mesh.visible = true
		_time = 0.0
		_base_positions.fill(base)
		_tip_positions.fill(tip)
		_sample_times.fill(-1.0)
		_travel.fill(0.0)
	elif _time - _sample_times[1] >= MIN_SAMPLE_TIME:
		_base_positions.insert(0, base)
		_tip_positions.insert(0, tip)
		_sample_times.insert(0, _time)
		_travel.insert(0, 0.0)
		_base_positions.resize(SAMPLES)
		_tip_positions.resize(SAMPLES)
		_sample_times.resize(SAMPLES)
		_travel.resize(SAMPLES)
	_base_positions[0] = base
	_tip_positions[0] = tip
	_sample_times[0] = _time
	_travel[0] = _travel[1] + tip.distance_to(_tip_positions[1])
	
	material.set_shader_parameter(&"base_positions", _base_positions)
	material.set_shader_parameter(&"tip_positions", _tip_positions)
	material.set_shader_parameter(&"sample_times", _sample_times)
	material.set_shader_parameter(&"sample_travel", _travel)
	material.set_shader_parameter(&"now", _time)
