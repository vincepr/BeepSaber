extends DefaultSaber

# The animations come from the default saber. They move "tip", and the glow
# follows it.

const HILT_PROFILE := [
	# height, radius, glows
	[-0.150, 0.000, 0], [-0.150, 0.013, 0], [-0.143, 0.017, 0], [-0.132, 0.017, 0], [-0.132, 0.0145, 1], [-0.127, 0.0145, 1],
	[-0.127, 0.016, 0], [-0.035, 0.0145, 0], [-0.035, 0.0125, 1], [-0.029, 0.0125, 1], [-0.029, 0.0155, 0], [0.012, 0.0165, 0],
	[0.012, 0.0140, 1], [0.018, 0.0140, 1], [0.018, 0.0195, 0], [0.034, 0.0225, 0], [0.046, 0.0190, 0], [0.050, 0.0130, 1], [0.050, 0.0, 1]]
const HILT_SIDES := 16

static var _hilt_shape: ArrayMesh = null

@onready var _glow := $Glow as MeshInstance3D
@onready var _glow_material := _glow.material_override as ShaderMaterial
@onready var _mirror_material := ($GlowMirrored as MeshInstance3D).material_override as ShaderMaterial
@onready var _hilt := $Hilt_Mesh as MeshInstance3D
@onready var _hilt_material := _hilt.material_override as ShaderMaterial

var _flash := 0.0
var _shown_length := -1.0

func _ready() -> void:
	super()
	if not _hilt_shape:
		_hilt_shape = _build_hilt()
	_hilt.mesh = _hilt_shape
	for strip: MeshInstance3D in [_glow, $GlowMirrored]:
		strip.mesh = SceneryBase._strip()
		strip.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))

func set_color(color: Color) -> void:
	super(color)
	for material: ShaderMaterial in [_glow_material, _mirror_material, _hilt_material]:
		material.set_shader_parameter(&"color", color)

func set_thickness(value: float) -> void:
	super(value)
	for material: ShaderMaterial in [_glow_material, _mirror_material]:
		material.set_shader_parameter(&"radius", 0.055 + 0.03 * value)

func hit(time_offset: float) -> void:
	_flash = 1.0
	super(time_offset)

func _process(delta: float) -> void:
	var blade_length := maxf(tip.position.y - 0.05, 0.0)
	if blade_length != _shown_length:
		_shown_length = blade_length
		_glow_material.set_shader_parameter(&"blade_length", blade_length)
		_mirror_material.set_shader_parameter(&"blade_length", blade_length)
	if _flash > 0.0:
		_flash = maxf(_flash - delta * 6.0, 0.0)
		_glow_material.set_shader_parameter(&"flash", _flash * _flash)

# turns the profile around the y axis
static func _build_hilt() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in HILT_PROFILE.size() - 1:
		var low: Array = HILT_PROFILE[i]
		var high: Array = HILT_PROFILE[i + 1]
		var glows := float(low[2] == 1 and high[2] == 1)
		var slope := Vector2(high[0] - low[0], low[1] - high[1]).normalized()
		for side in HILT_SIDES:
			var a := TAU * side / HILT_SIDES
			var b := TAU * (side + 1) / HILT_SIDES
			for corner: Array in [[low, a], [high, a], [high, b], [low, a], [high, b], [low, b]]:
				var angle: float = corner[1]
				var around := Vector3(cos(angle), 0, sin(angle))
				st.set_uv(Vector2(glows, inverse_lerp(-0.15, 0.05, corner[0][0])))
				st.set_normal(around * slope.x + Vector3.UP * slope.y)
				st.add_vertex(around * (corner[0][1] as float) + Vector3.UP * (corner[0][0] as float))
	return st.commit()
