extends SceneryBase

# A glass track through a field of crystals, past a ringed planet

const CRYSTALS := 44
const FIELD_LENGTH := 96.0

var _crystals: MultiMesh
# x, y, z and the size
var _places := PackedVector4Array()
var _axes := PackedVector3Array()
var _travel := 0.0
var _time := 0.0

func _ready() -> void:
	var sky := add_sky(preload("res://game/Scenery/space_sky.gdshader"))
	_bake_nebula(sky)
	
	var planet := Node3D.new()
	planet.position = Vector3(-52, 27, -72)
	planet.rotation = Vector3(0.32, 0.0, 0.42)
	add_child(planet)
	var ball := SphereMesh.new()
	ball.radius = 15.0
	ball.height = 30.0
	add_mesh(ball, make_material(preload("res://game/Scenery/planet.gdshader"))).reparent(planet, false)
	var disc := PlaneMesh.new()
	disc.size = Vector2(66, 66)
	add_mesh(disc, make_material(preload("res://game/Scenery/planet_ring.gdshader"), {}, PRIORITY_MIRRORED - 5)).reparent(planet, false)
	
	add_floor({
		&"only_track": 1.0, &"base_color": Vector3(0.005, 0.009, 0.020), &"cover": 0.86, &"cover_flat": 0.62,
		&"fade_end": 78.0}, 3.0)
	
	ring_center = Vector3(0, 2.6, 0)
	ring_first = 11.0
	ring_gap = 5.0
	ring_zoom_gap = 3.0
	add_rings(polygon(6, 7.0), 11, 0.32, 0.6, {&"body_color": Vector3(0.012, 0.018, 0.035), &"fog_color": Vector3(0.004, 0.005, 0.014)}, false)
	
	var beams := []
	for side: float in [-1.0, 1.0]:
		beams.append([Vector3(side * 3.0, 0.0, 1.5), Vector3(side * 3.0, 0.0, -78), 0.17, Light.CENTER, 1.0, 0.02, 0.3])
	# rays of the star at the end of the track
	for i in 10:
		var angle := TAU * (i + 0.5) / 10.0
		beams.append([Vector3(sin(angle) * 6.0, 3.0 + cos(angle) * 6.0, -92), Vector3(sin(angle) * 80, 3.0 + cos(angle) * 80, -94), 1.2, Light.BACK, 0.5, 0.05, 0.95])
	add_beams(beams, false)
	
	var random := RandomNumberGenerator.new()
	random.seed = 7
	_crystals = make_multimesh(_build_crystal(), CRYSTALS)
	for i in CRYSTALS:
		var side := -1.0 if i % 2 == 0 else 1.0
		_places.append(Vector4(side * random.randf_range(8.5, 26.0), random.randf_range(-7.0, 10.0), i * FIELD_LENGTH / CRYSTALS, random.randf_range(0.7, 2.6)))
		_axes.append(Vector3(random.randf_range(-0.5, 0.5), 1, random.randf_range(-0.5, 0.5)).normalized())
		_crystals.set_instance_custom_data(i, Color(float(side > 0.0), 0, 0, 0))
	add_multimesh(_crystals, make_material(preload("res://game/Scenery/crystal.gdshader")))
	_place_crystals()
	
	var lasers := []
	for i in 5:
		for type: int in [Light.LEFT, Light.RIGHT]:
			var side := -1.0 if type == Light.LEFT else 1.0
			lasers.append([Vector3(side * 13.0, -9.0, -16.0 - i * 8.0), -side * 0.1, 0.6, 50.0, type, 0.8])
	add_lasers(lasers, 0.4, false)
	add_dust(180, {&"color": Vector3(0.4, 0.5, 0.8), &"streak": 0.35, &"area": Vector3(44, 26, 70), &"size": 0.018})

func animate(delta: float, moving: bool, bands: PackedFloat32Array) -> void:
	super(delta, moving, bands)
	if moving and not Scoreboard.paused:
		_travel = fposmod(_travel + delta * SceneryDriver.TRAVEL_SPEED * 0.6, FIELD_LENGTH)
		_time += delta
		_place_crystals()

func _place_crystals() -> void:
	for i in CRYSTALS:
		var place := _places[i]
		var z := fposmod(place.z + _travel, FIELD_LENGTH)
		# they grow out of nothing at the far end instead of popping up
		var size := place.w * smoothstep(0.0, 12.0, z)
		var turned := Basis(_axes[i], _time * (0.1 + 0.05 * (i % 5)) + i)
		_crystals.set_instance_transform(i, Transform3D(turned.scaled(Vector3.ONE * maxf(size, 0.001)), Vector3(place.x, place.y + sin(_time * 0.4 + i) * 0.4, z - FIELD_LENGTH + 8.0)))

# The clouds are too expensive to compute in every frame
func _bake_nebula(sky: ShaderMaterial) -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1024, 512)
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	var rect := ColorRect.new()
	rect.size = viewport.size
	rect.material = make_material(preload("res://game/Scenery/nebula_bake.gdshader"))
	viewport.add_child(rect)
	add_child(viewport)
	sky.set_shader_parameter(&"nebula", viewport.get_texture())

# A long six sided gem with flat facets
static func _build_crystal() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var levels := [Vector2(0.0, -1.5), Vector2(0.42, -0.9), Vector2(0.5, 0.7), Vector2(0.0, 1.7)]
	for level in 3:
		var low: Vector2 = levels[level]
		var high: Vector2 = levels[level + 1]
		for i in 6:
			var a := TAU * i / 6.0
			var b := TAU * (i + 1) / 6.0
			var corners := [
				Vector3(sin(a) * low.x, low.y, cos(a) * low.x), Vector3(sin(b) * low.x, low.y, cos(b) * low.x),
				Vector3(sin(b) * high.x, high.y, cos(b) * high.x), Vector3(sin(a) * high.x, high.y, cos(a) * high.x)]
			var middle := (a + b) * 0.5
			var slope := (low.x - high.x) / (high.y - low.y)
			var normal := Vector3(sin(middle), slope, cos(middle)).normalized()
			# each facet has a middle point, so that UV2.x can hold the distance to its edges
			var center: Vector3 = (corners[0] + corners[1] + corners[2] + corners[3]) * 0.25
			var width := maxf(low.x, high.x) * 0.5
			for side in 4:
				var from: Vector3 = corners[side]
				var to: Vector3 = corners[(side + 1) % 4]
				if from.is_equal_approx(to): continue
				var points := [from, center, to]
				if ((points[1] - points[0]) as Vector3).cross(points[2] - points[0]).dot(normal) > 0.0:
					points = [from, to, center]
				for point: Vector3 in points:
					st.set_normal(normal)
					st.set_uv2(Vector2(width if point == center else 0.0, inverse_lerp(-1.5, 1.7, point.y)))
					st.add_vertex(point)
	return st.commit()
