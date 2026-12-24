extends SceneryBase

# A frozen lake at night between standing stones, under northern lights

const STONES_PER_SIDE := 9

func _ready() -> void:
	add_sky(preload("res://game/Scenery/aurora_sky.gdshader"))
	add_floor({
		&"base_color": Vector3(0.003, 0.012, 0.022), &"cover": 0.88, &"cover_flat": 0.42,
		&"fog_color": Vector3(0.010, 0.030, 0.054), &"fade_end": 130.0})
	
	var curtain := _build_curtain()
	for i in 3:
		var instance := add_mesh(curtain, make_material(preload("res://game/Scenery/aurora.gdshader"), {
			&"seed": i * 31.0, &"show_light": [Light.BACK, Light.LEFT, Light.RIGHT][i], &"brightness": [1.0, 0.7, 0.7][i]}))
		instance.position = [Vector3(0, 17, -78), Vector3(-34, 20, -52), Vector3(36, 19, -56)][i]
		instance.rotation.y = [0.0, 0.75, -0.7][i]
		add_mirror_image(instance)
		get_child(-1).position.y *= -1.0
	
	var stone := BoxMesh.new()
	stone.size = Vector3.ONE
	stone.subdivide_height = 3
	var random := RandomNumberGenerator.new()
	random.seed = 3
	var stones := make_multimesh(raised(stone), STONES_PER_SIDE * 2)
	for i in STONES_PER_SIDE * 2:
		var side := -1.0 if i % 2 == 0 else 1.0
		@warning_ignore("integer_division")
		var row := i / 2
		var size := Vector3(1.5, random.randf_range(3.8, 6.2), 0.9)
		var turned := Basis(Vector3.UP, -side * 0.45 + random.randf_range(-0.12, 0.12)) * Basis(Vector3.BACK, random.randf_range(-0.05, 0.05))
		stones.set_instance_transform(i, Transform3D(turned * Basis.from_scale(size), Vector3(side * random.randf_range(6.6, 8.4), -0.02, -5.5 - row * 6.5)))
		stones.set_instance_custom_data(i, Color(float(side > 0.0), 0, 0, 0))
	add_mirror_image(add_multimesh(stones, make_material(preload("res://game/Scenery/monolith.gdshader"))))
	
	ring_center = Vector3(0, 3.4, 0)
	ring_first = 12.0
	ring_gap = 7.0
	ring_zoom_gap = 4.0
	add_rings(polygon(24, 5.6), 7, 0.22, 0.25, {&"body_color": Vector3(0.012, 0.024, 0.036), &"fog_color": Vector3(0.010, 0.030, 0.054)})
	
	var beams := []
	for side: float in [-1.0, 1.0]:
		beams.append([Vector3(side * 3.0, 0.02, 1.5), Vector3(side * 3.0, 0.02, -75), 0.14, Light.CENTER, 0.9, 0.02, 0.3])
	# pillars of light on the far shore
	for i in 9:
		var x := (i - 4) * 13.0
		beams.append([Vector3(x, 0, -82 + absf(x) * 0.2), Vector3(x, 46, -82 + absf(x) * 0.2), 0.8, Light.BACK, 0.55, 0.0, 0.95])
	add_beams(beams)
	
	var lasers := []
	for i in 4:
		for type: int in [Light.LEFT, Light.RIGHT]:
			var side := -1.0 if type == Light.LEFT else 1.0
			lasers.append([Vector3(side * 13.0, 0.0, -20.0 - i * 9.0), 0.0, 0.4, 42.0, type, 0.7])
	add_lasers(lasers, 0.4)
	add_dust(220, {&"color": Vector3(0.45, 0.55, 0.65), &"fall_speed": 0.55, &"size": 0.022, &"show_amount": 0.2, &"area": Vector3(34, 12, 40)})

static func _build_curtain() -> ArrayMesh:
	var plane := PlaneMesh.new()
	plane.orientation = PlaneMesh.FACE_Z
	plane.size = Vector2(120, 34)
	plane.subdivide_width = 70
	plane.subdivide_depth = 4
	var arrays := plane.get_mesh_arrays()
	var uvs := arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array
	for i in uvs.size():
		uvs[i].y = 1.0 - uvs[i].y
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
