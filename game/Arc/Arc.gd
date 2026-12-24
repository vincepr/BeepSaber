extends PooledNode3D
class_name Arc

static var left_color := Color.RED
static var right_color := Color.BLUE

@onready var visual := $Visual as MeshInstance3D

@export var arc_angle_force := 2.0
@export var mid_points := 3

var arc_info: ArcInfo
var activator_cube: BeepCube

var speed: float
var despawn_z: float

const RING_DISTANCE := 0.13
# has to match MAX_RINGS in Arc.gdshader
const MAX_RINGS := 128
const SIDES := 4
# all arcs share one straight tube, the shader bends it along the curve
static var _tube: ArrayMesh

var _curve := Curve3D.new()
@onready var _material := visual.material_override.duplicate() as ShaderMaterial

func _ready() -> void:
	if not _tube:
		_tube = _build_tube()
	visual.mesh = _tube
	visual.material_override = _material

func spawn(info: ArcInfo, current_beat: float, _activator_cube: BeepCube = null) -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = true
	transform.origin = Vector3.ZERO
	arc_info = info
	speed = Constants.BEAT_DISTANCE * Map.current_info.beats_per_minute * 0.016666666666666667
	_material.set_shader_parameter(&"color", right_color if arc_info.color == 1 else left_color)
	_material.set_shader_parameter(&"saber_magnet", 0)
	activator_cube = _activator_cube
	if activator_cube:
		activator_cube.cutted.connect(_on_activator_cube_cutted)
	else:
		start_magnet()
	
	var head_pos := Vector3(
		Constants.LANE_DISTANCE * float(info.head_line_index) + Constants.LANE_ZERO_X,
		Constants.LANE_DISTANCE * float(info.head_line_layer) + Constants.LAYER_ZERO_Y,
		-(info.head_beat - current_beat) * Constants.BEAT_DISTANCE
	)
	var tail_pos := Vector3(
		Constants.LANE_DISTANCE * float(info.tail_line_index) + Constants.LANE_ZERO_X,
		Constants.LANE_DISTANCE * float(info.tail_line_layer) + Constants.LAYER_ZERO_Y,
		-(info.tail_beat - current_beat) * Constants.BEAT_DISTANCE
	)
	despawn_z = Constants.MISS_Z - tail_pos.z
	
	var head_rotation: Vector2
	var tail_rotation: Vector2
	if info.head_cut_direction == 8:
		head_rotation = Vector2.ZERO
	else:
		head_rotation = Constants.ROTATION_UNIT_VECTORS[info.head_cut_direction] * info.head_control_point_length_multiplier
	if info.tail_cut_direction == 8:
		tail_rotation = Vector2.ZERO
	else:
		tail_rotation = -Constants.ROTATION_UNIT_VECTORS[info.tail_cut_direction] * info.tail_control_point_length_multiplier
	
	var curve := _curve
	curve.clear_points()
	
	# sets the origin of the tail at the tail point to use in the shader for a fade out effect
	visual.position = tail_pos
	
	curve.add_point(head_pos - tail_pos, Vector3.ZERO, Vector3(head_rotation.x, head_rotation.y, 0.0) * arc_angle_force)
	
	var mid_point_count := mid_points if info.mid_anchor_mode > 0 else 0
	if mid_point_count > 0:
		for midpoint_id in range(mid_points):
			var range : float = (float(midpoint_id+1) / (mid_points+1))
			var head_rot := Constants.CUBE_ROTATIONS[info.head_cut_direction]
			
			var point_pos :=  head_pos.lerp(tail_pos, range)
			point_pos += Vector3(head_rotation.x, head_rotation.y, 0.0).rotated(Vector3(0,0,1), 
					(
						(PI if info.head_cut_direction == info.tail_cut_direction else TAU)
						*(-range if info.mid_anchor_mode == 1 else range)
					)
				) * arc_angle_force
			
			curve.add_point(point_pos - tail_pos, Vector3.ZERO, Vector3.ZERO)
	
	curve.add_point(tail_pos - tail_pos, Vector3(tail_rotation.x, tail_rotation.y, 0.0) * arc_angle_force, Vector3.ZERO)
	
	# calculate smooth in out directions after all points have been set
	for smoothpoint_id in range(mid_point_count):
		var prev_point_pos := curve.get_point_position(smoothpoint_id)
		var current_point_pos := curve.get_point_position(smoothpoint_id + 1)
		var next_point_pos := curve.get_point_position(smoothpoint_id + 2)
		# Calculate vectors to previous and next points and the average direction
		var to_prev := (prev_point_pos - current_point_pos).normalized()
		var to_next := (next_point_pos - current_point_pos).normalized()
		var smooth_dir := (to_next - to_prev).normalized()
		var distance := (prev_point_pos.distance_to(current_point_pos) + 
						current_point_pos.distance_to(next_point_pos)) * 0.25
		curve.set_point_in(smoothpoint_id + 1, smooth_dir * -distance)
		curve.set_point_out(smoothpoint_id + 1, smooth_dir * distance)
	
	_update_path()

# hands the curve to the shader. building a mesh per arc (it was a
# CSGPolygon3D) took longer than a whole frame.
func _update_path() -> void:
	# the distance along the control points is never shorter than the curve
	var length := 0.0
	for i in range(1, _curve.point_count):
		var from := _curve.get_point_position(i - 1)
		var to := _curve.get_point_position(i)
		var from_out := from + _curve.get_point_out(i - 1)
		var to_in := to + _curve.get_point_in(i)
		length += from.distance_to(from_out) + from_out.distance_to(to_in) + to_in.distance_to(to)
	var ring_distance := maxf(RING_DISTANCE, length / (MAX_RINGS - 2))
	_curve.bake_interval = ring_distance
	var path := _curve.get_baked_points()
	var last_ring := mini(path.size(), MAX_RINGS) - 1
	path.resize(MAX_RINGS)
	_material.set_shader_parameter(&"path", path)
	_material.set_shader_parameter(&"last_ring", last_ring)
	_material.set_shader_parameter(&"ring_distance", ring_distance)
	
	# a bezier curve never leaves the box around its control points
	var bounds := AABB(_curve.get_point_position(0), Vector3.ZERO)
	for i in _curve.point_count:
		var point := _curve.get_point_position(i)
		bounds = bounds.expand(point + _curve.get_point_in(i)).expand(point + _curve.get_point_out(i))
	visual.custom_aabb = bounds.grow(0.5)

# VERTEX.x is the ring, VERTEX.y the corner of the diamond shaped profile
static func _build_tube() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	var stride := SIDES + 1 # the first corner is there twice, for the texture seam
	for ring in MAX_RINGS:
		for side in stride:
			vertices.append(Vector3(ring, side, 0))
			if ring < MAX_RINGS - 1 and side < SIDES:
				var a := ring * stride + side
				var b := a + stride
				indices.append_array(PackedInt32Array([a, b, a + 1, a + 1, b, b + 1]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	var tube := ArrayMesh.new()
	tube.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return tube

func _on_activator_cube_cutted(correct_saber: bool) -> void:
	if activator_cube and activator_cube.cutted.is_connected(_on_activator_cube_cutted):
		activator_cube.cutted.disconnect(_on_activator_cube_cutted)
	if correct_saber:
		start_magnet()

func start_magnet() -> void:
	_material.set_shader_parameter(&"saber_magnet", arc_info.color + 1)

func _process(delta: float) -> void:
	if Scoreboard.paused or not is_visible_in_tree() or not Map.current_info: return
	transform.origin.z += speed * delta
	if transform.origin.z >= despawn_z:
		retire()

# puts the arc back into its pool
func retire() -> void:
	if activator_cube and activator_cube.cutted.is_connected(_on_activator_cube_cutted):
		activator_cube.cutted.disconnect(_on_activator_cube_cutted)
	activator_cube = null
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	if not is_released():
		release()

func clear_from_track() -> void:
	retire()
