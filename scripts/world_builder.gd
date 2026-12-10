extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const HUD_SCRIPT := preload("res://scripts/hud.gd")

const CYAN := Color(0.0, 0.82, 1.0)
const MAGENTA := Color(1.0, 0.04, 0.48)
const PURPLE := Color(0.48, 0.16, 1.0)

func _ready() -> void:
	_build_environment()
	_build_map_ground()
	_build_roads()
	_build_city()
	_build_street_lighting()
	_build_landmarks()
	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	player.position = Vector3(0, 0.15, 17)
	add_child(player)
	var hud := CanvasLayer.new()
	hud.set_script(HUD_SCRIPT)
	add_child(hud)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.008, 0.012, 0.055)
	sky_material.sky_horizon_color = Color(0.10, 0.025, 0.16)
	sky_material.ground_bottom_color = Color(0.008, 0.01, 0.025)
	sky_material.ground_horizon_color = Color(0.035, 0.018, 0.07)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.28, 0.24, 0.48)
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = environment
	add_child(world_env)

	var moonlight := DirectionalLight3D.new()
	moonlight.rotation_degrees = Vector3(-52, -28, 0)
	moonlight.light_color = Color(0.42, 0.52, 1.0)
	moonlight.light_energy = 0.42
	add_child(moonlight)

func _build_map_ground() -> void:
	_add_box(Vector3(0, -0.55, 0), Vector3(120, 1, 120), Color(0.018, 0.022, 0.045), true)
	# Four broad pedestrian zones around the main roads.
	_add_box(Vector3(-18, 0.015, 0), Vector3(24, 0.08, 120), Color(0.045, 0.05, 0.085), false)
	_add_box(Vector3(18, 0.015, 0), Vector3(24, 0.08, 120), Color(0.045, 0.05, 0.085), false)
	_add_box(Vector3(0, 0.02, -18), Vector3(120, 0.08, 24), Color(0.045, 0.05, 0.085), false)
	_add_box(Vector3(0, 0.02, 18), Vector3(120, 0.08, 24), Color(0.045, 0.05, 0.085), false)

func _build_roads() -> void:
	_add_box(Vector3(0, 0.025, 0), Vector3(12, 0.06, 120), Color(0.025, 0.032, 0.055), false)
	_add_box(Vector3(0, 0.03, 0), Vector3(120, 0.06, 12), Color(0.025, 0.032, 0.055), false)
	# Dashed lane guides.
	for step in range(-5, 6):
		var offset := float(step) * 10.0
		_add_box(Vector3(-2.0, 0.07, offset), Vector3(0.16, 0.025, 4.0), Color(0.35, 0.42, 0.58), false)
		_add_box(Vector3(2.0, 0.07, offset), Vector3(0.16, 0.025, 4.0), Color(0.35, 0.42, 0.58), false)
		_add_box(Vector3(offset, 0.07, -2.0), Vector3(4.0, 0.025, 0.16), Color(0.35, 0.42, 0.58), false)
		_add_box(Vector3(offset, 0.07, 2.0), Vector3(4.0, 0.025, 0.16), Color(0.35, 0.42, 0.58), false)
	# Glowing road-edge strips.
	_add_glow_box(Vector3(-6.05, 0.10, 0), Vector3(0.12, 0.08, 120), CYAN)
	_add_glow_box(Vector3(6.05, 0.10, 0), Vector3(0.12, 0.08, 120), MAGENTA)
	_add_glow_box(Vector3(0, 0.10, -6.05), Vector3(120, 0.08, 0.12), PURPLE)
	_add_glow_box(Vector3(0, 0.10, 6.05), Vector3(120, 0.08, 0.12), CYAN)

func _build_city() -> void:
	var buildings := [
		[Vector3(-22, 7, -23), Vector3(15, 14, 15), Color(0.055, 0.07, 0.15), CYAN],
		[Vector3(-43, 11, -39), Vector3(13, 22, 13), Color(0.075, 0.045, 0.15), MAGENTA],
		[Vector3(-43, 5, -17), Vector3(12, 10, 13), Color(0.04, 0.09, 0.15), CYAN],
		[Vector3(22, 10, -23), Vector3(15, 20, 15), Color(0.045, 0.075, 0.16), MAGENTA],
		[Vector3(43, 6, -40), Vector3(13, 12, 13), Color(0.09, 0.045, 0.14), CYAN],
		[Vector3(43, 8, -17), Vector3(12, 16, 13), Color(0.04, 0.08, 0.16), PURPLE],
		[Vector3(-22, 9, 23), Vector3(15, 18, 15), Color(0.07, 0.045, 0.15), MAGENTA],
		[Vector3(-43, 6, 17), Vector3(12, 12, 13), Color(0.045, 0.08, 0.15), CYAN],
		[Vector3(-43, 10, 40), Vector3(13, 20, 13), Color(0.07, 0.04, 0.13), PURPLE],
		[Vector3(22, 7, 23), Vector3(15, 14, 15), Color(0.045, 0.08, 0.15), CYAN],
		[Vector3(43, 10, 17), Vector3(12, 20, 13), Color(0.08, 0.04, 0.14), MAGENTA],
		[Vector3(43, 5, 40), Vector3(13, 10, 13), Color(0.04, 0.075, 0.14), CYAN]
	]
	for data in buildings:
		_build_building(data[0], data[1], data[2], data[3])

func _build_building(pos: Vector3, size: Vector3, tint: Color, neon: Color) -> void:
	_add_box(pos + Vector3(0, size.y * 0.5, 0), size, tint, true)
	_add_glow_box(pos + Vector3(0, size.y + 0.16, 0), Vector3(size.x * 0.82, 0.22, size.z * 0.82), neon)
	_add_glow_box(pos + Vector3(0, 0.35, size.z * 0.5 + 0.08), Vector3(size.x * 0.78, 0.12, 0.12), neon)
	# Repeated lit windows on the street-facing wall.
	var rows := int(size.y / 3.2)
	for row in range(rows):
		for column in range(3):
			var x_offset := (float(column) - 1.0) * size.x * 0.25
			var y_offset := 1.8 + float(row) * 2.8
			_add_glow_box(pos + Vector3(x_offset, y_offset, size.z * 0.5 + 0.09), Vector3(1.15, 1.35, 0.08), Color(0.08, 0.55, 0.85))

func _build_street_lighting() -> void:
	for lane in [-1.0, 1.0]:
		for step in range(-4, 5):
			var distance := float(step) * 12.0
			_add_street_lamp(Vector3(lane * 8.2, 0, distance))
			_add_street_lamp(Vector3(distance, 0, lane * 8.2))

func _add_street_lamp(pos: Vector3) -> void:
	_add_box(pos + Vector3(0, 2.2, 0), Vector3(0.16, 4.4, 0.16), Color(0.12, 0.15, 0.24), false)
	_add_glow_box(pos + Vector3(0, 4.45, 0), Vector3(0.75, 0.14, 0.75), CYAN)

func _build_landmarks() -> void:
	# Central holographic plaza at the main intersection.
	_add_box(Vector3(0, 0.11, 0), Vector3(4.2, 0.16, 4.2), Color(0.055, 0.045, 0.12), false)
	_add_glow_box(Vector3(0, 0.23, 0), Vector3(3.4, 0.08, 3.4), PURPLE)
	_add_box(Vector3(0, 2.1, 0), Vector3(0.28, 3.8, 0.28), Color(0.08, 0.12, 0.2), false)
	_add_glow_box(Vector3(0, 4.05, 0), Vector3(1.6, 0.16, 1.6), MAGENTA)
	# Outer perimeter walls make the prototype map boundary readable.
	_add_box(Vector3(0, 2, -59), Vector3(120, 4, 1), Color(0.035, 0.045, 0.09), true)
	_add_box(Vector3(0, 2, 59), Vector3(120, 4, 1), Color(0.035, 0.045, 0.09), true)
	_add_box(Vector3(-59, 2, 0), Vector3(1, 4, 120), Color(0.035, 0.045, 0.09), true)
	_add_box(Vector3(59, 2, 0), Vector3(1, 4, 120), Color(0.035, 0.045, 0.09), true)
	_add_glow_box(Vector3(0, 4.1, -58.4), Vector3(120, 0.12, 0.12), CYAN)
	_add_glow_box(Vector3(0, 4.1, 58.4), Vector3(120, 0.12, 0.12), MAGENTA)

func _add_glow_box(pos: Vector3, size: Vector3, color: Color) -> void:
	_add_box(pos, size, color, false, true)

func _add_box(pos: Vector3, size: Vector3, color: Color, solid: bool, glowing: bool = false) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.32
	material.roughness = 0.48
	if glowing:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.7
	mesh_instance.material_override = material
	mesh_instance.position = pos
	add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.position = pos
		body.add_child(collision)
		add_child(body)
