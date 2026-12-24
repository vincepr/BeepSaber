extends RefCounted
class_name NeonBlocks

# Meshes and materials of all block styles but the classic one (Settings.block_style).
# Whole blocks of one color and symbol share a material. Only cut halves need
# their own, because each has its own cut.

enum Symbol {ARROW, DOT, LINK}

const NOTE_SIZE := Vector3(0.5, 0.5, 0.5)
const LINK_SIZE := Vector3(0.5, 0.1, 0.5)

static var shader := preload("res://game/NeonBlocks/neon_block.gdshader")
static var cut_shader := preload("res://game/NeonBlocks/neon_block_cut.gdshader")
static var mirror_shader := preload("res://game/NeonBlocks/block_mirror.gdshader")
static var note_mesh := _build_rounded_box(NOTE_SIZE, 0.045, 3)
static var link_mesh := _build_rounded_box(LINK_SIZE, 0.02, 2)

static var _materials := {}

static func get_material(symbol: Symbol, color: Color, saber: int, is_chain_head := false) -> ShaderMaterial:
	var key := Vector3i(symbol, saber, int(is_chain_head))
	var material: ShaderMaterial = _materials.get(key)
	if not material:
		material = ShaderMaterial.new()
		material.shader = cut_shader if is_chain_head else shader
		material.set_shader_parameter(&"symbol", symbol)
		if is_chain_head:
			material.set_shader_parameter(&"is_chain_head", true)
		material.next_pass = ShaderMaterial.new()
		(material.next_pass as ShaderMaterial).shader = mirror_shader
		_materials[key] = material
	if material.get_shader_parameter(&"color") != color:
		material.set_shader_parameter(&"color", color)
		(material.next_pass as ShaderMaterial).set_shader_parameter(&"color", color)
	if material.get_shader_parameter(&"style") != Settings.block_style:
		material.set_shader_parameter(&"style", Settings.block_style)
		(material.next_pass as ShaderMaterial).set_shader_parameter(&"style", Settings.block_style)
	return material

# a box whose edges and corners are quarter circles
static func _build_rounded_box(size: Vector3, radius: float, segments: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inner := size * 0.5 - Vector3.ONE * radius
	# positions along one side of a face: the first bevel, then the second one
	var steps := (segments + 1) * 2
	var vertex_count := 0
	for axis in 3:
		for side: float in [-1.0, 1.0]:
			var normal := Vector3.ZERO
			normal[axis] = side
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = 1.0
			var v := normal.cross(u)
			for y in steps:
				for x in steps:
					# each face covers the bevels up to 45 degrees
					var direction := (normal + u * _bevel(x, segments) + v * _bevel(y, segments)).normalized()
					var corner := u * inner * (-1.0 if x <= segments else 1.0) + v * inner * (-1.0 if y <= segments else 1.0) + normal * inner
					st.set_normal(direction)
					st.add_vertex(corner + direction * radius)
			for y in steps - 1:
				for x in steps - 1:
					var a := vertex_count + y * steps + x
					for i: int in [a, a + steps, a + 1, a + 1, a + steps, a + steps + 1]:
						st.add_index(i)
			vertex_count += steps * steps
	return st.commit()

static func _bevel(step: int, segments: int) -> float:
	if step <= segments:
		return -tan(PI * 0.25 * (1.0 - float(step) / segments))
	return tan(PI * 0.25 * float(step - segments - 1) / segments)
