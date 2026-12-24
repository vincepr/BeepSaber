extends Node3D
class_name SceneryDriver

# Shows the scenery from Settings.scenery and feeds the shaders of all sceneries:
# the light show of the map, the beat and the loudness of the music.

const BANDS := 16
# must be a multiple of every distance that repeats in the shaders and sceneries
const TRAVEL_REPEAT := 960.0
const TRAVEL_SPEED := 4.0
const LIGHT_NAMES: Array[StringName] = [&"show_back", &"show_rings", &"show_left", &"show_right", &"show_center"]

@export var event_driver: EventDriver
@export var song_player: AudioStreamPlayer

var current: SceneryBase = null

var _bands := PackedFloat32Array()
var _travel := 0.0
var _analyzer: AudioEffectSpectrumAnalyzerInstance = null

func _ready() -> void:
	_bands.resize(BANDS)
	@warning_ignore("return_value_discarded")
	event_driver.light_changed.connect(_on_light_changed)
	@warning_ignore("return_value_discarded")
	event_driver.rings_spun.connect(func() -> void:
		if current and Settings.scenery_motion: current.spin_rings())
	@warning_ignore("return_value_discarded")
	event_driver.rings_zoomed.connect(func(zoomed_in: bool) -> void:
		if current and Settings.scenery_motion: current.zoom_rings(zoomed_in))
	@warning_ignore("return_value_discarded")
	event_driver.laser_speed_changed.connect(func(type: int, speed: float) -> void:
		if current: current.set_laser_speed(type, speed))
	@warning_ignore("return_value_discarded")
	Settings.changed.connect(func(key: StringName) -> void:
		if key == &"scenery": _load_scenery())
	_load_scenery()

func _load_scenery() -> void:
	if current:
		current.queue_free()
		current = null
	var path := Settings.SCENERIES[Settings.scenery][1]
	var classic := path.is_empty()
	event_driver.set_level_enabled(classic)
	set_process(not classic)
	_set_analyzer_enabled(not classic)
	# blocks and sabers only draw their mirror image when there is a floor for it
	RenderingServer.global_shader_parameter_set(&"floor_mirror", 0.0 if classic else 1.0)
	if classic: return
	current = (load(path) as GDScript).new() as SceneryBase
	add_child(current)

func _on_light_changed(type: int, color: Color) -> void:
	if type < 0 or type >= LIGHT_NAMES.size(): return
	RenderingServer.global_shader_parameter_set(LIGHT_NAMES[type], to_light(color))

# flashes are brighter than 1.0, which must not go through the color curve
static func to_light(color: Color) -> Vector3:
	var brightness := maxf(color.v, 1.0)
	var linear := (color / brightness).srgb_to_linear() * brightness
	return Vector3(linear.r, linear.g, linear.b)

func _set_analyzer_enabled(enabled: bool) -> void:
	var bus := AudioServer.get_bus_index(&"Music")
	if enabled and not _analyzer:
		var effect := AudioEffectSpectrumAnalyzer.new()
		effect.fft_size = AudioEffectSpectrumAnalyzer.FFT_SIZE_1024
		effect.buffer_length = 0.1
		AudioServer.add_bus_effect(bus, effect, 0)
		_analyzer = AudioServer.get_bus_effect_instance(bus, 0) as AudioEffectSpectrumAnalyzerInstance
	elif not enabled and _analyzer:
		AudioServer.remove_bus_effect(bus, 0)
		_analyzer = null

func _process(delta: float) -> void:
	var moving := Settings.scenery_motion
	var pulse := 0.0
	if moving:
		if not Scoreboard.paused:
			_travel = fposmod(_travel + delta * TRAVEL_SPEED, TRAVEL_REPEAT)
		if song_player.playing and Map.current_info:
			var time := song_player.get_playback_position() + AudioServer.get_time_since_last_mix()
			pulse = exp(-4.0 * fposmod(time * Map.current_info.beats_per_minute / 60.0, 1.0))
	_update_bands(delta, moving)
	RenderingServer.global_shader_parameter_set(&"beat_pulse", pulse)
	RenderingServer.global_shader_parameter_set(&"track_travel", _travel)
	RenderingServer.global_shader_parameter_set(&"music", Vector4(
		(_bands[1] + _bands[2] + _bands[3]) / 3.0,
		(_bands[6] + _bands[7] + _bands[8]) / 3.0,
		(_bands[12] + _bands[13] + _bands[14]) / 3.0,
		(_bands[2] + _bands[5] + _bands[8] + _bands[12]) / 4.0))
	current.animate(delta, moving, _bands)

func _update_bands(delta: float, moving: bool) -> void:
	for i in BANDS:
		var target := 0.25 + 0.15 * sin(float(i) * 1.3)
		if moving:
			# every band covers the same part of an octave, from 40 Hz to 10 kHz
			var low := 40.0 * pow(250.0, float(i) / BANDS)
			var high := 40.0 * pow(250.0, float(i + 1) / BANDS)
			var loudness := _analyzer.get_magnitude_for_frequency_range(low, high).length()
			# high notes are quieter in almost all music
			target = clampf((linear_to_db(loudness + 0.00001) + 62.0 + i * 1.2) / 55.0, 0.0, 1.0)
			target *= target
		# up at once, down slowly
		_bands[i] = maxf(target, lerpf(_bands[i], target, minf(delta * 7.0, 1.0)))
