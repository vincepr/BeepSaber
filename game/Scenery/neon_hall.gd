extends SceneryBase

# A dark hall of turning light frames over a polished floor

func _ready() -> void:
	var fog := {&"fog_color": Vector3(0.010, 0.009, 0.028)}
	add_sky(preload("res://game/Scenery/neon_hall_sky.gdshader"))
	add_floor({&"fog_color": Vector3(0.011, 0.009, 0.028), &"fade_end": 85.0})
	add_equalizer(16, 7.5, 5.0, 3.0, 4.5, fog.duplicate())
	
	ring_first = 10.0
	# a square with cut corners
	var outline := PackedVector2Array()
	for corner in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
		var a := Vector2(corner.x * 6.0, corner.y * 4.2)
		var b := Vector2(corner.x * 4.2, corner.y * 6.0)
		outline.append_array([a, b] if corner.x * corner.y > 0.0 else [b, a])
	add_rings(outline, 14, 0.55, 0.5, fog)
	
	var beams := []
	for side: float in [-1.0, 1.0]:
		# edges of the track
		beams.append([Vector3(side * 3.0, 0.02, 1.5), Vector3(side * 3.0, 0.02, -70), 0.16, Light.CENTER, 1.0, 0.02, 0.25])
		# lines along the walls of the hall
		beams.append([Vector3(side * 13.0, 0.4, -2), Vector3(side * 13.0, 0.4, -80), 0.30, Light.RINGS, 0.7, 0.05, 0.4])
		beams.append([Vector3(side * 13.0, 11.0, -2), Vector3(side * 13.0, 11.0, -80), 0.30, Light.RINGS, 0.5, 0.05, 0.4])
		# a fan of light behind the end of the track
		for i in 5:
			var angle := side * (0.22 + i * 0.27)
			beams.append([Vector3(side * 1.5, 1.0, -78), Vector3(side * 1.5 + sin(angle) * 75, 1.0 + cos(angle) * 60, -84), 1.1, Light.BACK, 0.75, 0.0, 0.9])
	add_beams(beams)
	
	var lasers := []
	for i in 6:
		for type: int in [Light.LEFT, Light.RIGHT]:
			var side := -1.0 if type == Light.LEFT else 1.0
			lasers.append([Vector3(side * 10.0, 0.0, -14.0 - i * 6.0), -side * 0.15, 0.65, 34.0, type, 0.9])
	add_lasers(lasers, 0.34)
	add_dust(140)
