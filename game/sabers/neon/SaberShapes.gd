class_name SaberShapes

# The meshes of the solid blades and of all handles. The blade runs along +y and
# is as wide as a sword along z, the cutting edge of the katana looks to -z:
# that is down when the controller points forward.
#
# Blades: UV is the position on the face in meters, UV2 what the shader of the
# blade needs to find the edges of the face.
# Handles: UV.x glows, UV.y runs along the handle, UV2.x around it.

const LENGTH := 1.2

const ROUND_HILT := [
	# height, radius, glows
	[-0.150, 0.000, 0], [-0.150, 0.013, 0], [-0.143, 0.017, 0], [-0.132, 0.017, 0], [-0.132, 0.0145, 1], [-0.127, 0.0145, 1],
	[-0.127, 0.016, 0], [-0.035, 0.0145, 0], [-0.035, 0.0125, 1], [-0.029, 0.0125, 1], [-0.029, 0.0155, 0], [0.012, 0.0165, 0],
	[0.012, 0.0140, 1], [0.018, 0.0140, 1], [0.018, 0.0195, 0], [0.034, 0.0225, 0], [0.046, 0.0190, 0], [0.050, 0.0130, 1], [0.050, 0.0, 1]]
const OBSIDIAN_HILT := [
	[-0.172, 0.000, 0], [-0.160, 0.016, 0], [-0.146, 0.020, 0], [-0.132, 0.013, 0], [-0.132, 0.012, 1], [-0.126, 0.012, 1],
	[-0.126, 0.014, 0], [-0.060, 0.0165, 0], [0.012, 0.0135, 0], [0.012, 0.0125, 1], [0.018, 0.0125, 1],
	[0.018, 0.018, 0], [0.034, 0.024, 0], [0.056, 0.016, 0], [0.060, 0.0, 0]]
const CRYSTAL_HILT := [
	[-0.178, 0.000, 1], [-0.150, 0.013, 1], [-0.140, 0.011, 1], [-0.140, 0.017, 0], [-0.128, 0.018, 0], [-0.124, 0.014, 0],
	[-0.040, 0.0155, 0], [0.004, 0.0145, 0], [0.010, 0.020, 0], [0.030, 0.025, 0], [0.040, 0.023, 0], [0.044, 0.015, 1], [0.050, 0.0, 1]]
const KATANA_HILT := [
	[-0.205, 0.000, 0], [-0.205, 0.013, 0], [-0.200, 0.0165, 0], [-0.186, 0.0165, 0], [-0.186, 0.0150, 1], [-0.182, 0.0150, 1],
	[-0.182, 0.0155, 0], [-0.080, 0.0140, 0], [0.024, 0.0155, 0], [0.024, 0.0170, 0], [0.036, 0.0170, 0],
	[0.036, 0.0370, 0], [0.038, 0.0395, 0], [0.038, 0.0395, 1], [0.041, 0.0395, 1], [0.041, 0.0395, 0], [0.043, 0.0370, 0],
	[0.043, 0.0135, 0], [0.066, 0.0120, 0], [0.066, 0.0, 0]]

static var _cache := {}

static func hilt(blade: StringName) -> ArrayMesh:
	var key := "hilt_" + blade
	if not _cache.has(key):
		match blade:
			&"obsidian":
				# a guard of two blades of stone
				_cache[key] = _build_hilt(OBSIDIAN_HILT, 6, true, [
					[Vector3(0, 0.032, 0.012), Vector3(0, 0.062, 0.088), 0.0115, 0.7], [Vector3(0, 0.032, -0.012), Vector3(0, 0.062, -0.088), 0.0115, 0.7]])
			&"crystal":
				# shards that grew out of the handle
				_cache[key] = _build_hilt(CRYSTAL_HILT, 6, true, [
					[Vector3(0, 0.030, 0.012), Vector3(0.006, 0.108, 0.050), 0.0105, 1.0], [Vector3(0, 0.030, -0.012), Vector3(-0.006, 0.098, -0.054), 0.0110, 1.0],
					[Vector3(0.012, 0.030, 0.004), Vector3(0.040, 0.082, 0.014), 0.0085, 1.0], [Vector3(-0.012, 0.030, -0.004), Vector3(-0.042, 0.088, -0.010), 0.0090, 1.0],
					[Vector3(0.010, 0.030, -0.008), Vector3(0.026, 0.072, -0.034), 0.0070, 1.0], [Vector3(-0.010, 0.030, 0.008), Vector3(-0.024, 0.068, 0.036), 0.0070, 1.0]])
			&"katana":
				_cache[key] = _build_hilt(KATANA_HILT, 20, false, [])
			_:
				_cache[key] = _build_hilt(ROUND_HILT, 16, false, [])
	return _cache[key]

static func blade(blade_name: StringName) -> ArrayMesh:
	if not _cache.has(blade_name):
		match blade_name:
			&"obsidian":
				_cache[blade_name] = _build_obsidian()
			&"crystal":
				_cache[blade_name] = _build_crystal()
			&"katana":
				_cache[blade_name] = _build_katana()
	return _cache[blade_name]

# how far the katana leans towards its cutting edge, has to match blade_glow.gdshader
static func bow(y: float, amount: float) -> float:
	return -amount * sin(PI * clampf(y / LENGTH, 0.0, 1.0))

# Turns the profile around the y axis. Every spike is [from, to, radius, glow at the end].
static func _build_hilt(profile: Array, sides: int, faceted: bool, spikes: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bottom: float = profile[0][0]
	var top: float = profile[-1][0]
	for i in profile.size() - 1:
		var low: Array = profile[i]
		var high: Array = profile[i + 1]
		var glows := float(low[2] == 1 and high[2] == 1)
		var slope := Vector2(high[0] - low[0], low[1] - high[1]).normalized()
		for side in sides:
			var a := TAU * side / sides
			var b := TAU * (side + 1) / sides
			for corner: Array in [[low, a, 0.0], [high, b, 1.0], [high, a, 0.0], [low, a, 0.0], [low, b, 1.0], [high, b, 1.0]]:
				var angle: float = corner[1]
				var normal_angle := (a + b) * 0.5 if faceted else angle
				st.set_uv(Vector2(glows, inverse_lerp(bottom, top, corner[0][0])))
				st.set_uv2(Vector2((side + corner[2]) / sides, corner[0][0]))
				st.set_normal(Vector3(cos(normal_angle), 0, sin(normal_angle)) * slope.x + Vector3.UP * slope.y)
				st.add_vertex(Vector3(cos(angle), 0, sin(angle)) * (corner[0][1] as float) + Vector3.UP * (corner[0][0] as float))
	for spike: Array in spikes:
		_add_spike(st, spike[0], spike[1], spike[2], spike[3])
	return st.commit()

static func _add_spike(st: SurfaceTool, from: Vector3, to: Vector3, radius: float, glow: float) -> void:
	var axis := (to - from).normalized()
	var across := axis.cross(Vector3.RIGHT if absf(axis.x) < 0.7 else Vector3.BACK).normalized()
	var up := axis.cross(across)
	var middle := from.lerp(to, 0.3)
	for side in 5:
		var a := TAU * side / 5.0
		var b := TAU * (side + 1) / 5.0
		var out_a := across * cos(a) + up * sin(a)
		var out_b := across * cos(b) + up * sin(b)
		var low_a := from + out_a * radius * 0.6
		var low_b := from + out_b * radius * 0.6
		var wide_a := middle + out_a * radius
		var wide_b := middle + out_b * radius
		for face: Array in [[low_a, wide_a, wide_b], [low_a, wide_b, low_b], [wide_a, to, wide_b]]:
			var normal := ((face[1] as Vector3) - (face[0] as Vector3)).cross((face[2] as Vector3) - (face[0] as Vector3)).normalized()
			var flip := normal.dot(out_a + out_b) < 0.0
			if flip:
				normal = -normal
				face = [face[0], face[2], face[1]]
			# the winding of Godot is clockwise
			for point: Vector3 in [face[0], face[2], face[1]]:
				st.set_uv(Vector2(glow * smoothstep(0.0, 1.0, (point - from).dot(axis) / from.distance_to(to)), 0.7))
				st.set_uv2(Vector2(-1.0, 0.0))
				st.set_normal(normal)
				st.add_vertex(point)

# one flat face, the corners run around it
static func _add_face(st: SurfaceTool, points: PackedVector3Array, uvs: PackedVector2Array, uvs2: PackedVector2Array, outwards: Vector3) -> void:
	var normal := (points[2] - points[0]).cross(points[-1] - points[1]).normalized()
	if normal.dot(outwards) < 0.0:
		normal = -normal
	for i in points.size() - 2:
		var order: Array[int] = [0, i + 1, i + 2]
		if (points[i + 1] - points[0]).cross(points[i + 2] - points[0]).dot(normal) > 0.0:
			order = [0, i + 2, i + 1]
		for corner in order:
			st.set_normal(normal)
			st.set_uv(uvs[corner])
			st.set_uv2(uvs2[corner])
			st.add_vertex(points[corner])

# Two edges and a ridge in the middle of each side.
# UV.x is the distance from the ridge, UV2.x the distance of the edge from it.
static func _build_obsidian() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# height, half width, half thickness
	var rings := [[0.0, 0.019, 0.0085], [0.05, 0.0245, 0.0095], [0.60, 0.0215, 0.0085], [1.05, 0.0245, 0.0080], [LENGTH, 0.0, 0.0]]
	for i in rings.size() - 1:
		var low: Array = rings[i]
		var high: Array = rings[i + 1]
		for side: float in [-1.0, 1.0]:
			for edge: float in [-1.0, 1.0]:
				var points := PackedVector3Array([Vector3(side * low[2], low[0], 0), Vector3(0, low[0], edge * low[1]), Vector3(0, high[0], edge * high[1])])
				var uvs := PackedVector2Array([Vector2(0, low[0]), Vector2(edge * low[1], low[0]), Vector2(edge * high[1], high[0])])
				var uvs2 := PackedVector2Array([Vector2(low[1], 0), Vector2(low[1], 0), Vector2(high[1], 0)])
				if high[1] > 0.0:
					points.append(Vector3(side * high[2], high[0], 0))
					uvs.append(Vector2(0, high[0]))
					uvs2.append(Vector2(high[1], 0))
				_add_face(st, points, uvs, uvs2, Vector3(side, 0, edge * 0.3))
	return st.commit()

# Six sides that are all a bit different, grown in four pieces.
# UV.x runs across the face in meters, UV2 is its width there and a number for the face.
static func _build_crystal() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var random := RandomNumberGenerator.new()
	random.seed = 11
	var heights: Array[float] = [0.0, 0.10, 0.44, 0.76, 1.04]
	var sizes: Array[float] = [0.013, 0.0215, 0.0185, 0.0205, 0.0155]
	var rings: Array[PackedVector3Array] = []
	for i in heights.size():
		var ring := PackedVector3Array()
		for side in 6:
			var angle := TAU * (side + random.randf_range(-0.16, 0.16)) / 6.0
			var radius := sizes[i] * random.randf_range(0.86, 1.14)
			# the rings are tilted, so the pieces meet at slanted edges
			var tilt := 0.0 if i == 0 else random.randf_range(-0.035, 0.035)
			ring.append(Vector3(cos(angle) * radius * 0.86, heights[i] + tilt, sin(angle) * radius * 1.12))
		rings.append(ring)
	var peak := Vector3(0.002, LENGTH, -0.004)
	for i in rings.size():
		for side in 6:
			var next := (side + 1) % 6
			var a := rings[i][side]
			var b := rings[i][next]
			var number := i * 6 + side
			var points := PackedVector3Array([a, b, peak])
			var tops := PackedFloat32Array([0.0, a.distance_to(b), 0.0])
			var widths := PackedFloat32Array([a.distance_to(b), a.distance_to(b), 0.0])
			if i < rings.size() - 1:
				var c := rings[i + 1][next]
				var d := rings[i + 1][side]
				points = PackedVector3Array([a, b, c, d])
				tops = PackedFloat32Array([0.0, a.distance_to(b), c.distance_to(d), 0.0])
				widths = PackedFloat32Array([a.distance_to(b), a.distance_to(b), c.distance_to(d), c.distance_to(d)])
			var uvs := PackedVector2Array()
			var uvs2 := PackedVector2Array()
			for corner in points.size():
				uvs.append(Vector2(tops[corner], points[corner].y))
				uvs2.append(Vector2(widths[corner], number))
			_add_face(st, points, uvs, uvs2, Vector3(a.x + b.x, 0, a.z + b.z))
	return st.commit()

# One cutting edge, a ridge on each side and a flat back.
# UV.x is the distance from the cutting edge, UV2.x the distance of the ridge from it.
static func _build_katana() -> ArrayMesh:
	const STEPS := 14
	const TIP := 0.075
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[Array] = []
	for i in STEPS + 5:
		var y := (LENGTH - TIP) * i / STEPS if i <= STEPS else LENGTH - TIP + TIP * (i - STEPS) / 4.0
		var width := lerpf(0.031, 0.023, y / LENGTH)
		var center := bow(y, 0.030)
		var back := center + width * 0.5
		# the edge curves up to the back at the tip
		var in_tip := clampf((y - LENGTH + TIP) / TIP, 0.0, 1.0)
		var edge := lerpf(center - width * 0.5, back, in_tip * in_tip)
		var ridge := lerpf(edge, back, 0.66)
		var thick := 0.0052 * (1.0 - in_tip * 0.9)
		rings.append([y, edge, ridge, back, thick])
	for i in rings.size() - 1:
		var low: Array = rings[i]
		var high: Array = rings[i + 1]
		for side: float in [-1.0, 1.0]:
			for part in 2:
				var points := PackedVector3Array()
				var uvs := PackedVector2Array()
				var uvs2 := PackedVector2Array()
				for corner: Array in [[low, part], [low, part + 1], [high, part + 1], [high, part]]:
					var ring: Array = corner[0]
					var thickness: float = [0.0, ring[4], ring[4] * 0.62][corner[1]]
					points.append(Vector3(side * thickness, ring[0], ring[1 + corner[1]]))
					uvs.append(Vector2(ring[1 + corner[1]] - ring[1], ring[0]))
					uvs2.append(Vector2(ring[2] - ring[1], part))
				_add_face(st, points, uvs, uvs2, Vector3(side, 0, -0.2 if part == 0 else 0.2))
		var ends := PackedVector3Array([Vector3(-low[4] * 0.62, low[0], low[3]), Vector3(low[4] * 0.62, low[0], low[3]), Vector3(high[4] * 0.62, high[0], high[3]), Vector3(-high[4] * 0.62, high[0], high[3])])
		var back_uvs := PackedVector2Array([Vector2(1, low[0]), Vector2(1, low[0]), Vector2(1, high[0]), Vector2(1, high[0])])
		_add_face(st, ends, back_uvs, PackedVector2Array([Vector2(0.01, 1), Vector2(0.01, 1), Vector2(0.01, 1), Vector2(0.01, 1)]), Vector3.BACK)
	return st.commit()
