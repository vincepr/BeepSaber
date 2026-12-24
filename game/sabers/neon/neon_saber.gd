extends DefaultSaber

# The animations come from the default saber. They move "tip", and the blade and
# its glow follow it.

const BLADE_START := 0.05
# radius of the glow, its strength, how far the blade is bent
const GLOWS := {
	&"round": [0.055, 1.0, 0.0],
	&"obsidian": [0.060, 0.85, 0.0],
	&"crystal": [0.060, 0.90, 0.0],
	&"katana": [0.050, 0.90, 0.030],
}

# "round" is the energy blade of the default saber, the others have a mesh in SaberShapes
@export_enum("round", "obsidian", "crystal", "katana") var blade: String = "round"

var _flash := 0.0
var _shown_length := -1.0

@onready var _glow := $Glow as MeshInstance3D
@onready var _glow_material := _glow.material_override as ShaderMaterial
@onready var _mirror_material := ($GlowMirrored as MeshInstance3D).material_override as ShaderMaterial
@onready var _hilt := $Hilt_Mesh as MeshInstance3D
@onready var _hilt_material := _hilt.material_override as ShaderMaterial
@onready var _blade := get_node_or_null(^"Blade") as MeshInstance3D
@onready var _blade_material := _blade.material_override as ShaderMaterial if _blade else null

func _ready() -> void:
	super()
	_hilt.mesh = SaberShapes.hilt(blade)
	if _blade:
		_blade.mesh = SaberShapes.blade(blade)
		_blade.position.y = BLADE_START
		light_mesh.visible = false
	for strip: MeshInstance3D in [_glow, $GlowMirrored]:
		strip.mesh = SceneryBase._strip()
		strip.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	for material: ShaderMaterial in [_glow_material, _mirror_material]:
		material.set_shader_parameter(&"strength", GLOWS[StringName(blade)][1])
		material.set_shader_parameter(&"bow", GLOWS[StringName(blade)][2])

func set_color(color: Color) -> void:
	super(color)
	for material: ShaderMaterial in [_glow_material, _mirror_material, _hilt_material, _blade_material]:
		if material:
			material.set_shader_parameter(&"color", color)

func set_thickness(value: float) -> void:
	super(value)
	if _blade:
		_blade.scale.x = value
		_blade.scale.z = value
	for material: ShaderMaterial in [_glow_material, _mirror_material]:
		material.set_shader_parameter(&"radius", GLOWS[StringName(blade)][0] + 0.03 * value)
		material.set_shader_parameter(&"bow", GLOWS[StringName(blade)][2] * value)

func hit(time_offset: float) -> void:
	_flash = 1.0
	super(time_offset)

func _process(delta: float) -> void:
	var blade_length := maxf(tip.position.y - BLADE_START, 0.0)
	if blade_length != _shown_length:
		_shown_length = blade_length
		_glow_material.set_shader_parameter(&"blade_length", blade_length)
		_mirror_material.set_shader_parameter(&"blade_length", blade_length)
		if _blade:
			_blade.visible = blade_length > 0.01
			_blade.scale.y = maxf(blade_length, 0.01) / SaberShapes.LENGTH
	if _flash > 0.0:
		_flash = maxf(_flash - delta * 6.0, 0.0)
		_glow_material.set_shader_parameter(&"flash", _flash * _flash)
		if _blade_material:
			_blade_material.set_shader_parameter(&"flash", _flash * _flash)
