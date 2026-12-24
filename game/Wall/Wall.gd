extends PooledNode3D
class_name Wall

var despawn_z: float
var speed: float

@onready var _mesh := $WallMeshOrientation/WallMesh as MeshInstance3D
@onready var _classic_material := _mesh.material_override as ShaderMaterial

func _ready() -> void:
	_apply_look()
	@warning_ignore("return_value_discarded")
	Settings.changed.connect(func(key: StringName) -> void:
		if key == &"neon_hazards": _apply_look())

func _apply_look() -> void:
	_mesh.material_override = preload("res://game/Wall/neon_wall.tres") if Settings.neon_hazards else _classic_material

func _physics_process(delta: float) -> void:
	if Scoreboard.paused: return
	transform.origin.z += speed * delta
	
	# remove children that go to far
	if transform.origin.z > despawn_z:
		retire()

# puts the wall back into its pool. disabling the process mode also takes the
# area out of the physics space, so a head inside the wall gets area_exited
func retire() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	if not is_released():
		release()

func clear_from_track() -> void:
	retire()

func spawn(wall_info: ObstacleInfo, current_beat: float) -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = true
	
	var m := _mesh.mesh as BoxMesh
	var shape := ($WallMeshOrientation/WallArea/CollisionShape3D as CollisionShape3D).shape as BoxShape3D
	
	var x_size := wall_info.width * Constants.LANE_DISTANCE
	var y_size := wall_info.height * Constants.LANE_DISTANCE
	var z_size := wall_info.duration * Constants.BEAT_DISTANCE
	var depth := z_size * 0.5
	var size := Vector3(x_size, y_size, z_size)
	m.size = size
	shape.size = size
	despawn_z = Constants.MISS_Z + depth
	_classic_material.set_shader_parameter(&"size", size)
	
	transform.origin.x = (0.5 * wall_info.width + wall_info.line_index - 2) * Constants.LANE_DISTANCE
	transform.origin.y = (0.5 * wall_info.height + wall_info.line_layer) * Constants.LANE_DISTANCE
	transform.origin.z = (current_beat - wall_info.beat) * Constants.BEAT_DISTANCE - depth
	
	speed = Constants.BEAT_DISTANCE * Map.current_info.beats_per_minute / 60.0
	var anim := $AnimationPlayer as AnimationPlayer
	anim.stop()
	anim.play(&"Spawn")
