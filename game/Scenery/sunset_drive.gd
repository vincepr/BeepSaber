extends SceneryBase

# An endless drive through a neon landscape into the setting sun

const ROWS := 24
const COLUMNS := 9
const POSTS := 8
const POST_GAP := 10.0

var _posts: MultiMesh
var _travel := 0.0

func _ready() -> void:
	add_sky(preload("res://game/Scenery/sunset_sky.gdshader"))
	add_floor({
		&"base_color": Vector3(0.012, 0.003, 0.022), &"grid_size": 2.0, &"grid_color": Vector3(0.42, 0.04, 0.42),
		&"cover": 0.95, &"cover_flat": 0.55, &"fog_color": Vector3(0.20, 0.035, 0.09), &"fade_end": 95.0})
	
	var mesh := _build_grid()
	for side: float in [-1.0, 1.0]:
		add_mesh(mesh, make_material(preload("res://game/Scenery/sunset_mountains.gdshader"), {&"side": side}))
	
	ring_center = Vector3(0, 3.6, 0)
	ring_first = 14.0
	ring_gap = 5.0
	ring_zoom_gap = 3.0
	add_rings(polygon(3, 9.5), 9, 0.45, 0.35, {&"body_color": Vector3(0.02, 0.005, 0.03), &"fog_color": Vector3(0.16, 0.03, 0.09)})
	
	var beams := []
	for side: float in [-1.0, 1.0]:
		beams.append([Vector3(side * 3.0, 0.02, 1.5), Vector3(side * 3.0, 0.02, -80), 0.16, Light.CENTER, 1.0, 0.02, 0.2])
		for i in 4:
			var angle := side * (0.5 + i * 0.27)
			beams.append([Vector3(side * 6.0, 2.0, -88), Vector3(side * 6.0 + sin(angle) * 80, 2.0 + cos(angle) * 60, -90), 1.0, Light.BACK, 0.55, 0.0, 0.9])
	add_beams(beams)
	
	var lasers := []
	for i in 4:
		for type: int in [Light.LEFT, Light.RIGHT]:
			var side := -1.0 if type == Light.LEFT else 1.0
			lasers.append([Vector3(side * 16.0, 0.0, -26.0 - i * 9.0), side * 0.1, 0.55, 44.0, type, 0.8])
	add_lasers(lasers, 0.45)
	
	# lamps along the road that drive by
	_posts = make_multimesh(_strip(), POSTS * 4)
	for i in POSTS * 4:
		_posts.set_instance_custom_data(i, Color(Light.LEFT if i % 2 == 0 else Light.RIGHT, 0.9, 0, 0))
	add_mirror_image(add_multimesh(_posts, make_material(BEAM_SHADER)))
	_place_posts()
	add_dust(90, {&"color": Vector3(0.5, 0.2, 0.35)})

func animate(delta: float, moving: bool, bands: PackedFloat32Array) -> void:
	super(delta, moving, bands)
	if moving and not Scoreboard.paused:
		_travel = fposmod(_travel + delta * SceneryDriver.TRAVEL_SPEED, POST_GAP)
		_place_posts()

func _place_posts() -> void:
	for i in POSTS:
		var z := _travel - i * POST_GAP
		for s in 2:
			var side := -1.0 if s == 0 else 1.0
			var foot := Vector3(side * 6.5, 0, z)
			_posts.set_instance_transform(i * 4 + s, _beam_transform(foot, Vector3(0, 4.2, 0), 0.11))
			_posts.set_instance_transform(i * 4 + 2 + s, _beam_transform(foot + Vector3(0, 4.2, 0), Vector3(-side * 1.5, 0.5, 0), 0.11))

static func _build_grid() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in ROWS:
		for column in COLUMNS:
			for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				st.set_uv(Vector2(column + corner.x, row + corner.y))
				st.add_vertex(Vector3(column + corner.x, 0, 1 - row - corner.y))
	return st.commit()
