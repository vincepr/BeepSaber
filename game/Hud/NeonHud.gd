extends Node3D
class_name NeonHud

# The score display of Settings.neon_hud. The classic labels keep deciding when
# a display is visible at all, they are only taken off every camera layer.

const GRADES := [[0.98, "S"], [0.90, "A"], [0.80, "B"], [0.70, "C"], [0.60, "D"], [0.50, "E"], [0.0, "F"]]
const DIM := Color(0.62, 0.68, 0.80)

@export var classic_displays: Array[GeometryInstance3D]
@export var song_player: AudioStreamPlayer

var _combo: Label3D
var _multiplier: Label3D
var _score: Label3D
var _accuracy: Label3D
var _multiplier_ring: ShaderMaterial
var _accuracy_ring: ShaderMaterial
var _bar: ShaderMaterial
var _full_combo: Label3D

var _shown_ring := 0.0
var _shown_accuracy := 1.0
var _last_combo := 0
var _last_multiplier := 1
var _last_progress := -1.0

func _ready() -> void:
	var left := _add_group(Vector3(-2.2, 1.5, -2.6), 0.35)
	_add_label(left, "COMBO", Vector3(0, 0.30, 0), 64, DIM)
	_combo = _add_label(left, "0", Vector3(0, 0.07, 0), 230, Color.WHITE)
	_full_combo = _add_label(left, "FULL COMBO", Vector3(0, -0.17, 0), 52, DIM)
	_multiplier_ring = _add_ring(left, Vector3(0, -0.47, 0), 0.40, 10)
	_multiplier = _add_label(left, "x1", Vector3(0, -0.47, 0), 96, Color.WHITE)
	
	var right := _add_group(Vector3(2.2, 1.5, -2.6), -0.35)
	_add_label(right, "SCORE", Vector3(0, 0.30, 0), 64, DIM)
	_score = _add_label(right, "0", Vector3(0, 0.12, 0), 150, Color.WHITE)
	_accuracy_ring = _add_ring(right, Vector3(0, -0.34, 0), 0.60, 0)
	_accuracy = _add_label(right, "S", Vector3(0, -0.34, 0), 130, Color.WHITE)
	
	var bar := QuadMesh.new()
	bar.size = Vector2(1.0, 0.05)
	_bar = SceneryBase.make_material(preload("res://game/Hud/hud_bar.gdshader"))
	_add_visual(right, bar, _bar, Vector3(0, -0.02, 0))
	
	@warning_ignore("return_value_discarded")
	Scoreboard.score_changed.connect(_on_score_changed)
	@warning_ignore("return_value_discarded")
	Settings.changed.connect(_on_settings_changed)
	@warning_ignore("return_value_discarded")
	classic_displays[0].visibility_changed.connect(_update_visibility)
	_apply_look()

func _on_settings_changed(key: StringName) -> void:
	if key == &"neon_hud":
		_apply_look()

func _apply_look() -> void:
	for display in classic_displays:
		display.layers = 0 if Settings.neon_hud else 1
		for child in display.find_children("*", "Label3D"):
			(child as Label3D).layers = display.layers
	_update_visibility()

func _update_visibility() -> void:
	visible = Settings.neon_hud and classic_displays[0].visible
	set_process(visible)
	if visible:
		_on_score_changed()

func set_colors(left: Color, right: Color) -> void:
	# dark colors would be hard to read
	_multiplier_ring.set_shader_parameter(&"color", left.lerp(Color.WHITE, 0.25))
	_accuracy_ring.set_shader_parameter(&"color", right.lerp(Color.WHITE, 0.25))
	_bar.set_shader_parameter(&"color", right.lerp(Color.WHITE, 0.4))

func _on_score_changed() -> void:
	if not visible: return
	if Scoreboard.combo != _last_combo:
		_combo.text = str(Scoreboard.combo)
		_combo.scale = Vector3.ONE * (1.22 if Scoreboard.combo > _last_combo else 0.8)
		_last_combo = Scoreboard.combo
	if Scoreboard.multiplier != _last_multiplier:
		_multiplier.text = "x%d" % Scoreboard.multiplier
		if Scoreboard.multiplier > _last_multiplier:
			_multiplier.scale = Vector3.ONE * 1.6
			_shown_ring = 0.0
		_last_multiplier = Scoreboard.multiplier
	_full_combo.visible = Scoreboard.full_combo
	_score.text = _with_gaps(Scoreboard.points)
	for grade: Array in GRADES:
		if _get_accuracy() >= grade[0]:
			_accuracy.text = grade[1]
			break

func _get_accuracy() -> float:
	var notes := Scoreboard.right_notes + Scoreboard.wrong_notes
	return Scoreboard.right_notes / notes if notes > 0.0 else 1.0

static func _with_gaps(number: int) -> String:
	var digits := str(number)
	for i in range(digits.length() - 3, 0, -3):
		digits = digits.insert(i, " ")
	return digits

func _process(delta: float) -> void:
	var weight := 1.0 - exp(-delta * 10.0)
	_combo.scale = _combo.scale.lerp(Vector3.ONE, weight)
	_multiplier.scale = _multiplier.scale.lerp(Vector3.ONE, weight)
	# the highest multiplier has nothing left to fill
	var ring := 1.0 if Scoreboard.multiplier >= 8 else (Scoreboard.combo % 10) / 10.0
	if absf(ring - _shown_ring) > 0.001:
		_shown_ring = lerpf(_shown_ring, ring, weight)
		_multiplier_ring.set_shader_parameter(&"value", _shown_ring)
	var accuracy := _get_accuracy()
	if absf(accuracy - _shown_accuracy) > 0.0005:
		_shown_accuracy = lerpf(_shown_accuracy, accuracy, weight * 0.5)
	_accuracy_ring.set_shader_parameter(&"value", _shown_accuracy)
	if song_player.playing and song_player.stream:
		var progress := song_player.get_playback_position() / maxf(song_player.stream.get_length(), 1.0)
		if absf(progress - _last_progress) > 0.0005:
			_last_progress = progress
			_bar.set_shader_parameter(&"value", progress)

# --- building

func _add_group(at: Vector3, turn: float) -> Node3D:
	var group := Node3D.new()
	group.position = at
	group.rotation.y = turn
	add_child(group)
	# a soft shadow, so that the numbers can be read in front of everything
	var shadow := QuadMesh.new()
	shadow.size = Vector2(1.35, 1.5)
	_add_visual(group, shadow, SceneryBase.make_material(preload("res://game/Hud/hud_shadow.gdshader"), {}, -1), Vector3(0, -0.12, -0.02))
	return group

func _add_label(group: Node3D, text: String, at: Vector3, font_size: int, color: Color) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.position = at + Vector3(0, 0, 0.01)
	label.pixel_size = 0.0014
	label.font_size = font_size
	label.outline_size = 0
	label.modulate = color
	label.render_priority = 1
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	group.add_child(label)
	return label

func _add_ring(group: Node3D, at: Vector3, size: float, segments: int) -> ShaderMaterial:
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var material := SceneryBase.make_material(preload("res://game/Hud/hud_ring.gdshader"), {&"segments": segments})
	_add_visual(group, quad, material, at)
	return material

func _add_visual(group: Node3D, shape: Mesh, material: ShaderMaterial, at: Vector3) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = shape
	instance.material_override = material
	instance.position = at
	group.add_child(instance)
