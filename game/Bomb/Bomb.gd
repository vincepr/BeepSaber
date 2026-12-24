extends Cuttable
class_name Bomb

@export var min_speed := 0.5
@onready var collision_shape := $Area3D/CollisionShape3D as CollisionShape3D

func _ready() -> void:
	_apply_look()
	@warning_ignore("return_value_discarded")
	Settings.changed.connect(func(key: StringName) -> void:
		if key == &"neon_hazards": _apply_look())

func _apply_look() -> void:
	($BombAnimation/Mesh as Node3D).visible = not Settings.neon_hazards
	($BombAnimation/NeonMesh as Node3D).visible = Settings.neon_hazards

func set_collision_disabled(value: bool) -> void:
	if collision_shape.disabled != value:
		collision_shape.disabled = value

@warning_ignore("unused_parameter")
func cut(saber_type: int, cut_speed: Vector3, cut_plane: Plane, controller: BeepSaberController) -> void:
	# several saber raycasts can hit the same bomb in one physics frame
	if is_released(): return
	Scoreboard.bad_cut(transform.origin)
	if Settings.cut_effects:
		GlobalReferences.cut_effects.show_explosion(global_position)
	retire()

func on_miss() -> void:
	retire()

# puts the bomb back into its pool
func retire() -> void:
	set_collision_disabled(true)
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	if not is_released():
		release()

func clear_from_track() -> void:
	retire()

func spawn(info: BombInfo, current_beat: float) -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = true
	speed = Constants.BEAT_DISTANCE * Map.current_info.beats_per_minute / 60.0
	beat = info.beat
	
	var distance: float = info.beat - current_beat
	
	transform.origin.x = Constants.LANE_DISTANCE * float(info.line_index) + Constants.LANE_ZERO_X
	transform.origin.y = Constants.LANE_DISTANCE * float(info.line_layer) + Constants.LAYER_ZERO_Y
	transform.origin.z = -distance * Constants.BEAT_DISTANCE
	
	var anim := $AnimationPlayer as AnimationPlayer
	var anim_speed := Map.current_difficulty.note_jump_movement_speed / 9.0
	anim.speed_scale = maxf(min_speed, anim_speed)
	anim.stop()
	anim.play(&"Spawn")
