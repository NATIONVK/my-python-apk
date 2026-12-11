extends Node
## Runtime day/night and weather controller for the persistent city scene.
## Indoor HQ lighting is intentionally independent from this outdoor controller.

@export_range(0.01, 20.0, 0.01) var game_minutes_per_real_second: float = 0.25
@export_range(0.0, 24.0, 0.25) var starting_hour: float = 8.0
@export var weather: String = "Clear"

var _environment: Environment
var _sky: ProceduralSkyMaterial
var _sun: DirectionalLight3D
var _moon: DirectionalLight3D
var _follow_target: Node3D
var _world_root: Node3D
var _rain: GPUParticles3D
var _street_lights: Array[OmniLight3D] = []
var _clock_minutes: float = 480.0
var _lightning_timer: float = 0.0
var _lightning_flash: float = 0.0
var _weather_names := ["Clear", "Partly Cloudy", "Overcast", "Light Rain", "Heavy Rain", "Thunderstorm", "Fog", "Wind"]

func configure(world_environment: WorldEnvironment, sun: DirectionalLight3D, moon: DirectionalLight3D, follow_target: Node3D, world_root: Node3D) -> void:
	if world_environment == null or sun == null or moon == null or world_root == null:
		push_warning("DynamicWorld: required scene references are missing.")
		return
	_environment = world_environment.environment
	_sky = _environment.sky.sky_material as ProceduralSkyMaterial if _environment.sky != null else null
	_sun = sun
	_moon = moon
	_follow_target = follow_target
	_world_root = world_root
	_clock_minutes = fposmod(starting_hour, 24.0) * 60.0
	_build_weather_particles()
	_build_dynamic_street_lights()
	set_weather(weather)
	_update_world_state()

func _process(delta: float) -> void:
	if _environment == null:
		return
	_clock_minutes = fposmod(_clock_minutes + delta * game_minutes_per_real_second, 1440.0)
	_update_world_state()
	_update_weather(delta)
	if is_instance_valid(_rain) and is_instance_valid(_follow_target):
		_rain.global_position = _follow_target.global_position + Vector3(0.0, 9.0, 0.0)

func set_time(hour: int, minute: int = 0) -> void:
	_clock_minutes = fposmod(float(hour * 60 + minute), 1440.0)
	_update_world_state()

func set_time_speed(multiplier: float) -> void:
	game_minutes_per_real_second = clampf(multiplier, 0.01, 20.0)

func set_time_mode(mode: String, custom_multiplier: float = 0.25) -> void:
	match mode:
		"Realistic":
			set_time_speed(1.0 / 60.0)
		"Accelerated":
			set_time_speed(1.0)
		"Custom":
			set_time_speed(custom_multiplier)
		_:
			push_warning("DynamicWorld: unknown time mode: " + mode)

func set_weather(value: String) -> void:
	if not _weather_names.has(value):
		push_warning("DynamicWorld: unsupported weather: " + value)
		return
	weather = value
	if is_instance_valid(_rain):
		_rain.emitting = weather == "Light Rain" or weather == "Heavy Rain" or weather == "Thunderstorm"
		_rain.amount = 450 if weather == "Light Rain" else (1100 if weather == "Heavy Rain" or weather == "Thunderstorm" else 0)
	if _environment != null:
		_environment.fog_enabled = weather == "Fog" or weather == "Overcast" or weather == "Thunderstorm"
		_environment.fog_density = 0.018 if weather == "Fog" else (0.008 if weather == "Overcast" else (0.012 if weather == "Thunderstorm" else 0.0))
	_update_world_state()

func get_clock_text() -> String:
	var hour := int(_clock_minutes / 60.0)
	var minute := int(fmod(_clock_minutes, 60.0))
	return "%02d:%02d" % [hour, minute]

func get_period_name() -> String:
	var hour := _clock_minutes / 60.0
	if hour >= 5.0 and hour < 7.0:
		return "Early Morning"
	if hour >= 7.0 and hour < 10.0:
		return "Morning"
	if hour >= 10.0 and hour < 14.0:
		return "Midday"
	if hour >= 14.0 and hour < 16.5:
		return "Afternoon"
	if hour >= 16.5 and hour < 18.0:
		return "Golden Hour"
	if hour >= 18.0 and hour < 19.0:
		return "Sunset"
	if hour >= 19.0 and hour < 21.0:
		return "Evening"
	if hour >= 21.0 or hour < 3.0:
		return "Night"
	return "Late Night"

func _update_world_state() -> void:
	if _environment == null or _sun == null or _moon == null:
		return
	var hour := _clock_minutes / 60.0
	var daylight := clampf(sin((hour - 6.0) / 12.0 * PI), 0.0, 1.0)
	var warm := 1.0 - clampf(absf(hour - 17.25) / 2.25, 0.0, 1.0)
	var weather_dim := 0.62 if weather == "Overcast" or weather == "Heavy Rain" or weather == "Thunderstorm" else (0.82 if weather == "Partly Cloudy" or weather == "Fog" else 1.0)
	var sun_energy := (0.08 + daylight * 1.15) * weather_dim
	_sun.light_energy = sun_energy
	_sun.light_color = Color(1.0, 0.58, 0.34).lerp(Color(1.0, 0.91, 0.78), daylight)
	_sun.rotation_degrees.x = -((hour - 6.0) / 12.0) * 180.0
	_sun.visible = daylight > 0.015
	_moon.visible = daylight < 0.32
	_moon.light_energy = (0.12 + (1.0 - daylight) * 0.28) * (0.55 if weather == "Overcast" or weather == "Heavy Rain" else 1.0)
	_moon.rotation_degrees = Vector3(-((hour + 6.0) / 12.0) * 180.0, -28.0, 0.0)
	_environment.ambient_light_energy = (0.22 + daylight * 0.62) * weather_dim
	if _sky != null:
		var top := Color(0.008, 0.012, 0.045)
		var horizon := Color(0.025, 0.018, 0.075)
		if hour >= 5.0 and hour < 7.0:
			top = Color(0.12, 0.10, 0.25).lerp(Color(0.28, 0.32, 0.48), daylight)
			horizon = Color(0.95, 0.36, 0.22).lerp(Color(0.78, 0.58, 0.42), daylight)
		elif hour >= 7.0 and hour < 16.5:
			top = Color(0.12, 0.32, 0.62).lerp(Color(0.24, 0.48, 0.78), daylight)
			horizon = Color(0.56, 0.68, 0.78)
		elif hour >= 16.5 and hour < 19.0:
			top = Color(0.12, 0.10, 0.28).lerp(Color(0.30, 0.24, 0.42), warm)
			horizon = Color(0.95, 0.28, 0.12).lerp(Color(0.98, 0.62, 0.30), warm)
		else:
			top = Color(0.006, 0.009, 0.035)
			horizon = Color(0.035, 0.018, 0.075)
		if weather == "Overcast" or weather == "Heavy Rain" or weather == "Thunderstorm":
			top = top.lerp(Color(0.12, 0.14, 0.19), 0.62)
			horizon = horizon.lerp(Color(0.22, 0.24, 0.28), 0.58)
		_sky.sky_top_color = top
		_sky.sky_horizon_color = horizon
		_sky.ground_horizon_color = horizon.darkened(0.58)
		_sky.ground_bottom_color = Color(0.008, 0.01, 0.02)
	for lamp in _street_lights:
		if is_instance_valid(lamp):
			lamp.visible = daylight < 0.30
			lamp.light_energy = 0.75 if daylight < 0.30 else 0.0

func _build_dynamic_street_lights() -> void:
	var positions := [
		Vector3(-10.0, 4.0, -190.0), Vector3(10.0, 4.0, -90.0),
		Vector3(-10.0, 4.0, 10.0), Vector3(10.0, 4.0, 110.0),
		Vector3(-10.0, 4.0, 190.0), Vector3(-190.0, 4.0, -10.0),
		Vector3(-90.0, 4.0, 10.0), Vector3(10.0, 4.0, -10.0),
		Vector3(110.0, 4.0, 10.0), Vector3(190.0, 4.0, -10.0)
	]
	for position in positions:
		var lamp := OmniLight3D.new()
		lamp.position = position
		lamp.light_color = Color(0.52, 0.72, 1.0)
		lamp.light_energy = 0.75
		lamp.omni_range = 13.0
		lamp.visible = false
		_world_root.add_child(lamp)
		_street_lights.append(lamp)

func _build_weather_particles() -> void:
	_rain = GPUParticles3D.new()
	_rain.name = "DynamicRain"
	_rain.amount = 450
	_rain.lifetime = 1.6
	_rain.emitting = false
	_rain.visibility_aabb = AABB(Vector3(-18, -12, -18), Vector3(36, 24, 36))
	var process_material := ParticleProcessMaterial.new()
	process_material.direction = Vector3(0.0, -1.0, 0.0)
	process_material.gravity = Vector3(0.0, -18.0, 0.0)
	process_material.initial_velocity_min = 15.0
	process_material.initial_velocity_max = 20.0
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = Vector3(16.0, 8.0, 16.0)
	_rain.process_material = process_material
	var drop_mesh := BoxMesh.new()
	drop_mesh.size = Vector3(0.025, 0.32, 0.025)
	var drop_material := StandardMaterial3D.new()
	drop_material.albedo_color = Color(0.45, 0.72, 0.92, 0.72)
	drop_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop_mesh.material = drop_material
	_rain.draw_pass_1 = drop_mesh
	_world_root.add_child(_rain)

func _update_weather(delta: float) -> void:
	if weather == "Thunderstorm":
		_lightning_timer -= delta
		if _lightning_timer <= 0.0:
			_lightning_timer = randf_range(5.0, 13.0)
			_lightning_flash = 0.18
		if _lightning_flash > 0.0:
			_lightning_flash -= delta
			_sun.light_energy = maxf(_sun.light_energy, 2.2)
	elif weather == "Wind":
		_lightning_flash = 0.0
