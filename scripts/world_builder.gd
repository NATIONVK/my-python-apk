extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const HUD_SCRIPT := preload("res://scripts/hud.gd")
const MAP_SIZE := 500.0
const MAP_HALF := MAP_SIZE * 0.5
const ROAD_WIDTH := 14.0

const CYAN := Color(0.0, 0.82, 1.0)
const MAGENTA := Color(1.0, 0.04, 0.48)
const PURPLE := Color(0.48, 0.16, 1.0)

func _ready() -> void:
	_build_environment()
	_build_map_ground()
	_build_roads()
	_build_city()
	_build_street_lighting()
	_build_map_details()
	_build_landmarks()
	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	player.position = Vector3(0, 0.15, 24)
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
	_add_box(Vector3(0, -0.55, 0), Vector3(MAP_SIZE, 1, MAP_SIZE), Color(0.018, 0.022, 0.045), true)
	# A 500m x 500m district with a connected grid of pedestrian blocks.
	for road_offset in [-200.0, -100.0, 0.0, 100.0, 200.0]:
		var sidewalk_offset := road_offset + ROAD_WIDTH * 0.5 + 7.0
		_add_box(Vector3(-sidewalk_offset, 0.015, 0), Vector3(14, 0.08, MAP_SIZE), Color(0.045, 0.05, 0.085), false)
		_add_box(Vector3(sidewalk_offset, 0.015, 0), Vector3(14, 0.08, MAP_SIZE), Color(0.045, 0.05, 0.085), false)
		_add_box(Vector3(0, 0.015, -sidewalk_offset), Vector3(MAP_SIZE, 0.08, 14), Color(0.045, 0.05, 0.085), false)
		_add_box(Vector3(0, 0.015, sidewalk_offset), Vector3(MAP_SIZE, 0.08, 14), Color(0.045, 0.05, 0.085), false)

func _build_roads() -> void:
	# Five north-south and five east-west roads form a navigable city grid.
	for road_offset in [-200.0, -100.0, 0.0, 100.0, 200.0]:
		_add_box(Vector3(road_offset, 0.025, 0), Vector3(ROAD_WIDTH, 0.06, MAP_SIZE), Color(0.025, 0.032, 0.055), false)
		_add_box(Vector3(0, 0.03, road_offset), Vector3(MAP_SIZE, 0.06, ROAD_WIDTH), Color(0.025, 0.032, 0.055), false)
		for step in range(-24, 25):
			var distance := float(step) * 10.0
			_add_box(Vector3(road_offset - 2.5, 0.07, distance), Vector3(0.14, 0.025, 3.8), Color(0.35, 0.42, 0.58), false)
			_add_box(Vector3(road_offset + 2.5, 0.07, distance), Vector3(0.14, 0.025, 3.8), Color(0.35, 0.42, 0.58), false)
			_add_box(Vector3(distance, 0.07, road_offset - 2.5), Vector3(3.8, 0.025, 0.14), Color(0.35, 0.42, 0.58), false)
			_add_box(Vector3(distance, 0.07, road_offset + 2.5), Vector3(3.8, 0.025, 0.14), Color(0.35, 0.42, 0.58), false)
		_add_glow_box(Vector3(road_offset - 7.1, 0.10, 0), Vector3(0.12, 0.08, MAP_SIZE), CYAN)
		_add_glow_box(Vector3(road_offset + 7.1, 0.10, 0), Vector3(0.12, 0.08, MAP_SIZE), MAGENTA)
		_add_glow_box(Vector3(0, 0.10, road_offset - 7.1), Vector3(MAP_SIZE, 0.08, 0.12), PURPLE)
		_add_glow_box(Vector3(0, 0.10, road_offset + 7.1), Vector3(MAP_SIZE, 0.08, 0.12), CYAN)

func _build_city() -> void:
	var building_index := 0
	for x in [-150.0, -50.0, 50.0, 150.0]:
		for z in [-150.0, -50.0, 50.0, 150.0]:
			building_index += 1
			var height := 10.0 + float((building_index * 7) % 5) * 3.0
			var tint := Color(0.045 + float(building_index % 3) * 0.012, 0.05, 0.13 + float(building_index % 4) * 0.012)
			var neon := CYAN if building_index % 3 == 0 else (MAGENTA if building_index % 3 == 1 else PURPLE)
			var zone_name := ""
			match building_index:
				1:
					zone_name = "HACKER BASE"
					neon = PURPLE
					height = 24.0
				2:
					zone_name = "RESIDENTIAL AREA"
					neon = CYAN
				3:
					zone_name = "POLICE STATION"
					neon = Color(0.18, 0.42, 1.0)
					height = 20.0
				9:
					zone_name = "CYBER CAFE"
					neon = MAGENTA
				10:
					zone_name = "SHOPPING ZONE"
					neon = Color(1.0, 0.48, 0.12)
					height = 18.0
			if building_index == 1:
				_build_hacker_base(Vector3(x, 0, z), neon)
			else:
				_build_building(Vector3(x, 0, z), Vector3(16, height, 16), tint, neon)
			if not zone_name.is_empty():
				_add_zone_sign(Vector3(x, 3.0, z + 8.25), zone_name, neon)

func _build_hacker_base(pos: Vector3, neon: Color) -> void:
	# Open-front headquarters: the player can walk through the doorway.
	_add_box(pos + Vector3(0, 0.12, 0), Vector3(15.8, 0.24, 15.8), Color(0.025, 0.03, 0.075), true)
	_add_box(pos + Vector3(-7.6, 5.0, 0), Vector3(0.8, 10.0, 16.0), Color(0.045, 0.04, 0.11), true)
	_add_box(pos + Vector3(7.6, 5.0, 0), Vector3(0.8, 10.0, 16.0), Color(0.045, 0.04, 0.11), true)
	_add_box(pos + Vector3(0, 5.0, -7.6), Vector3(16.0, 10.0, 0.8), Color(0.045, 0.04, 0.11), true)
	_add_box(pos + Vector3(-5.4, 5.0, 7.6), Vector3(5.2, 10.0, 0.8), Color(0.045, 0.04, 0.11), true)
	_add_box(pos + Vector3(5.4, 5.0, 7.6), Vector3(5.2, 10.0, 0.8), Color(0.045, 0.04, 0.11), true)
	_add_box(pos + Vector3(0, 9.2, 7.6), Vector3(5.6, 1.6, 0.8), Color(0.045, 0.04, 0.11), true)
	_add_box(pos + Vector3(0, 10.0, 0), Vector3(16.0, 0.6, 16.0), Color(0.035, 0.035, 0.09), true)
	# Interior workstation and wall displays.
	_add_box(pos + Vector3(0, 1.05, -3.8), Vector3(5.0, 0.25, 1.8), Color(0.07, 0.08, 0.15), true)
	_add_box(pos + Vector3(0, 2.0, -4.35), Vector3(3.8, 1.5, 0.16), Color(0.015, 0.035, 0.08), false)
	_add_glow_box(pos + Vector3(0, 2.0, -4.24), Vector3(3.3, 1.05, 0.06), neon)
	_add_glow_box(pos + Vector3(-5.8, 5.0, 0), Vector3(0.08, 5.5, 0.08), neon)
	_add_glow_box(pos + Vector3(5.8, 5.0, 0), Vector3(0.08, 5.5, 0.08), neon)
	_add_glow_box(pos + Vector3(0, 0.28, 0), Vector3(8.0, 0.06, 8.0), neon)

func _add_zone_sign(pos: Vector3, zone_name: String, neon: Color) -> void:
	var sign := Label3D.new()
	sign.text = zone_name
	sign.font_size = 48
	sign.pixel_size = 0.012
	sign.modulate = neon
	sign.outline_size = 10
	sign.outline_modulate = Color(0.008, 0.01, 0.025, 1.0)
	sign.position = pos
	sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	add_child(sign)
	_add_glow_box(pos + Vector3(0, -0.45, -0.08), Vector3(12.0, 0.08, 0.12), neon)

func _build_building(pos: Vector3, size: Vector3, tint: Color, neon: Color) -> void:
	_add_box(pos + Vector3(0, size.y * 0.5, 0), size, tint, true)
	_add_glow_box(pos + Vector3(0, size.y + 0.16, 0), Vector3(size.x * 0.82, 0.22, size.z * 0.82), neon)
	_add_glow_box(pos + Vector3(0, 0.35, size.z * 0.5 + 0.08), Vector3(size.x * 0.78, 0.12, 0.12), neon)
	var rows := int(size.y / 3.2)
	for row in range(rows):
		for column in range(3):
			var x_offset := (float(column) - 1.0) * size.x * 0.25
			var y_offset := 1.8 + float(row) * 2.8
			_add_glow_box(pos + Vector3(x_offset, y_offset, size.z * 0.5 + 0.09), Vector3(1.15, 1.35, 0.08), Color(0.08, 0.55, 0.85))

func _build_street_lighting() -> void:
	for road_offset in [-200.0, -100.0, 0.0, 100.0, 200.0]:
		for step in range(-5, 6):
			var distance := float(step) * 45.0
			_add_street_lamp(Vector3(road_offset - 10.0, 0, distance))
			_add_street_lamp(Vector3(road_offset + 10.0, 0, distance))
			_add_street_lamp(Vector3(distance, 0, road_offset - 10.0))
			_add_street_lamp(Vector3(distance, 0, road_offset + 10.0))

func _add_street_lamp(pos: Vector3) -> void:
	_add_box(pos + Vector3(0, 2.2, 0), Vector3(0.16, 4.4, 0.16), Color(0.12, 0.15, 0.24), false)
	_add_glow_box(pos + Vector3(0, 4.45, 0), Vector3(0.75, 0.14, 0.75), CYAN)


func _build_map_details() -> void:
	# Pedestrian crossings at every road intersection.
	for road_x in [-200.0, -100.0, 0.0, 100.0, 200.0]:
		for road_z in [-200.0, -100.0, 0.0, 100.0, 200.0]:
			for side in [-1.0, 1.0]:
				for stripe in range(3):
					var stripe_offset := float(stripe - 1) * 1.8
					_add_box(Vector3(road_x + stripe_offset, 0.105, road_z + side * 9.0), Vector3(1.05, 0.035, 13.0), Color(0.62, 0.72, 0.88), false)
					_add_box(Vector3(road_x + side * 9.0, 0.105, road_z + stripe_offset), Vector3(13.0, 0.035, 1.05), Color(0.62, 0.72, 0.88), false)

	# Small green pockets and street furniture make the sidewalks feel inhabited.
	for point in [
		Vector3(-14, 0, -150), Vector3(14, 0, -150),
		Vector3(-14, 0, -50), Vector3(14, 0, -50),
		Vector3(-14, 0, 50), Vector3(14, 0, 50),
		Vector3(-14, 0, 150), Vector3(14, 0, 150),
		Vector3(-150, 0, 14), Vector3(150, 0, 14)
	]:
		_add_planter(point)

	_add_bus_stop(Vector3(-18, 0, 78), CYAN, "RESIDENTIAL TRANSIT")
	_add_bus_stop(Vector3(18, 0, -78), MAGENTA, "NIGHTLINE TRANSIT")
	_add_bench(Vector3(-18, 0, -22), 0.0)
	_add_bench(Vector3(18, 0, 22), 180.0)
	_add_bench(Vector3(-118, 0, 22), 90.0)
	_add_bench(Vector3(118, 0, -22), -90.0)

func _add_planter(pos: Vector3) -> void:
	_add_box(pos + Vector3(0, 0.32, 0), Vector3(2.8, 0.64, 2.8), Color(0.035, 0.12, 0.11), true)
	_add_box(pos + Vector3(0, 0.68, 0), Vector3(2.35, 0.12, 2.35), Color(0.12, 0.22, 0.16), false)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.18
	trunk_mesh.height = 1.5
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 1.45, 0)
	var trunk_material := StandardMaterial3D.new()
	trunk_material.albedo_color = Color(0.18, 0.12, 0.10)
	trunk.material_override = trunk_material
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 0.85
	crown_mesh.height = 1.7
	crown.mesh = crown_mesh
	crown.position = pos + Vector3(0, 2.55, 0)
	var crown_material := StandardMaterial3D.new()
	crown_material.albedo_color = Color(0.035, 0.28, 0.20)
	crown_material.emission_enabled = true
	crown_material.emission = Color(0.015, 0.12, 0.09)
	crown_material.emission_energy_multiplier = 0.6
	crown.material_override = crown_material
	add_child(crown)

func _add_bus_stop(pos: Vector3, neon: Color, stop_name: String) -> void:
	_add_box(pos + Vector3(0, 1.45, 0), Vector3(5.2, 0.12, 2.2), Color(0.035, 0.045, 0.09), true)
	for x_offset in [-2.35, 2.35]:
		for z_offset in [-0.9, 0.9]:
			_add_box(pos + Vector3(x_offset, 0.8, z_offset), Vector3(0.12, 1.6, 0.12), Color(0.12, 0.16, 0.24), true)
	_add_box(pos + Vector3(0, 0.95, -0.92), Vector3(4.5, 1.1, 0.08), Color(0.035, 0.09, 0.14), false)
	_add_glow_box(pos + Vector3(0, 2.0, 0), Vector3(4.8, 0.08, 1.8), neon)
	var sign := Label3D.new()
	sign.text = stop_name
	sign.font_size = 28
	sign.pixel_size = 0.009
	sign.modulate = neon
	sign.position = pos + Vector3(0, 2.45, -1.05)
	add_child(sign)

func _add_bench(pos: Vector3, rotation_y: float) -> void:
	var bench := Node3D.new()
	bench.position = pos
	bench.rotation_degrees.y = rotation_y
	add_child(bench)
	_add_box_to(bench, Vector3(0, 0.58, 0), Vector3(2.4, 0.16, 0.65), Color(0.12, 0.16, 0.23))
	_add_box_to(bench, Vector3(0, 1.05, -0.25), Vector3(2.4, 0.8, 0.14), Color(0.08, 0.12, 0.2))
	for x_offset in [-0.9, 0.9]:
		_add_box_to(bench, Vector3(x_offset, 0.28, 0), Vector3(0.12, 0.56, 0.5), Color(0.18, 0.2, 0.28))

func _add_box_to(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.25
	material.roughness = 0.55
	mesh_instance.material_override = material
	mesh_instance.position = pos
	parent.add_child(mesh_instance)

func _build_landmarks() -> void:
	# Main hacker plaza and perimeter boundary.
	_add_box(Vector3(0, 0.11, 0), Vector3(5.2, 0.16, 5.2), Color(0.055, 0.045, 0.12), false)
	_add_glow_box(Vector3(0, 0.23, 0), Vector3(4.2, 0.08, 4.2), PURPLE)
	_add_box(Vector3(0, 2.1, 0), Vector3(0.28, 3.8, 0.28), Color(0.08, 0.12, 0.2), false)
	_add_glow_box(Vector3(0, 4.05, 0), Vector3(1.6, 0.16, 1.6), MAGENTA)
	_add_box(Vector3(0, 3, -248.5), Vector3(MAP_SIZE, 6, 1), Color(0.035, 0.045, 0.09), true)
	_add_box(Vector3(0, 3, 248.5), Vector3(MAP_SIZE, 6, 1), Color(0.035, 0.045, 0.09), true)
	_add_box(Vector3(-248.5, 3, 0), Vector3(1, 6, MAP_SIZE), Color(0.035, 0.045, 0.09), true)
	_add_box(Vector3(248.5, 3, 0), Vector3(1, 6, MAP_SIZE), Color(0.035, 0.045, 0.09), true)
	_add_glow_box(Vector3(0, 6.1, -247.9), Vector3(MAP_SIZE, 0.12, 0.12), CYAN)
	_add_glow_box(Vector3(0, 6.1, 247.9), Vector3(MAP_SIZE, 0.12, 0.12), MAGENTA)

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
