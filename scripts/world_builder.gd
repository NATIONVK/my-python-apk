extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const HUD_SCRIPT := preload("res://scripts/hud.gd")
const HEADQUARTERS_SCRIPT := preload("res://scripts/headquarters.gd")
const DYNAMIC_WORLD_SCRIPT := preload("res://scripts/dynamic_world.gd")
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
	_build_central_park()
	_build_metro_station()
	_build_waterfront()
	_build_city_gates()
	_build_neon_advertising()
	_build_landmarks()
	_build_city_life()
	var headquarters := Node3D.new()
	headquarters.name = "Headquarters"
	headquarters.set_script(HEADQUARTERS_SCRIPT)
	add_child(headquarters)
	var player := PLAYER_SCENE.instantiate() as CharacterBody3D
	player.name = "Player"
	player.position = Vector3(0, -17.8, 8)
	add_child(player)
	headquarters.call("register_player", player)
	var dynamic_world := Node.new()
	dynamic_world.name = "DynamicWorld"
	dynamic_world.set_script(DYNAMIC_WORLD_SCRIPT)
	add_child(dynamic_world)
	dynamic_world.call("configure", _world_environment, _sun, _moonlight, player, self)
	var hud := CanvasLayer.new()
	hud.set_script(HUD_SCRIPT)
	add_child(hud)

func _build_environment() -> void:
	_world_environment = WorldEnvironment.new()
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
	_world_environment.environment = environment
	add_child(_world_environment)

	_moonlight = DirectionalLight3D.new()
	_moonlight.rotation_degrees = Vector3(-52, -28, 0)
	_moonlight.light_color = Color(0.42, 0.52, 1.0)
	_moonlight.light_energy = 0.42
	add_child(_moonlight)

func _build_map_ground() -> void:
	_add_box(Vector3(0, -0.55, 0), Vector3(MAP_SIZE, 1, MAP_SIZE), Color(0.018, 0.022, 0.045), true)
	# A 500m x 500m district with a connected grid of pedestrian blocks.
	for road_offset in [-200.0, -100.0, 0.0, 100.0, 200.0]:
		var sidewalk_offset: float = float(road_offset) + ROAD_WIDTH * 0.5 + 7.0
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
			if building_index == 11:
				# Reserve the central-east block for the large public cyber park.
				continue
			if building_index == 1:
				_build_hacker_base(Vector3(x, 0, z), neon)
			else:
				_build_building(Vector3(x, 0, z), Vector3(16, height, 16), tint, neon)
				_add_architecture_details(Vector3(x, 0, z), Vector3(16, height, 16), neon, building_index)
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


func _build_central_park() -> void:
	# A landscaped 72m x 72m public park in the reserved central-east block.
	var center := Vector3(50, 0, 50)
	_add_box(center + Vector3(0, 0.06, 0), Vector3(70, 0.12, 70), Color(0.025, 0.10, 0.095), false)
	_add_box(center + Vector3(0, 0.14, 0), Vector3(5.5, 0.08, 56), Color(0.10, 0.16, 0.18), false)
	_add_box(center + Vector3(0, 0.15, 0), Vector3(56, 0.08, 5.5), Color(0.10, 0.16, 0.18), false)
	_add_box(center + Vector3(0, 0.18, 0), Vector3(16, 0.12, 16), Color(0.045, 0.06, 0.13), false)
	_add_glow_box(center + Vector3(0, 0.28, 0), Vector3(12, 0.08, 12), CYAN)
	_add_box(center + Vector3(0, 1.8, 0), Vector3(0.45, 3.0, 0.45), Color(0.12, 0.18, 0.25), false)
	_add_glow_box(center + Vector3(0, 3.35, 0), Vector3(2.4, 0.16, 2.4), MAGENTA)
	for x_offset in [-26.0, 26.0]:
		for z_offset in [-26.0, 26.0]:
			_add_planter(center + Vector3(x_offset, 0, z_offset))
	for x_offset in [-18.0, 18.0]:
		for z_offset in [-18.0, 18.0]:
			_add_bench(center + Vector3(x_offset, 0, z_offset), 45.0)
	_add_zone_sign(center + Vector3(0, 5.0, -32), "CENTRAL CYBER PARK", CYAN)
	# Reflecting pool with a luminous perimeter.
	_add_box(center + Vector3(0, 0.22, 22), Vector3(22, 0.08, 7), Color(0.015, 0.20, 0.27), false)
	_add_glow_box(center + Vector3(0, 0.29, 18.5), Vector3(22, 0.06, 0.12), CYAN)
	_add_glow_box(center + Vector3(0, 0.29, 25.5), Vector3(22, 0.06, 0.12), CYAN)

func _add_architecture_details(pos: Vector3, size: Vector3, neon: Color, seed: int) -> void:
	# Corner pilasters, facade bands, rooftop plant and side-facing windows.
	for x_side in [-1.0, 1.0]:
		for z_side in [-1.0, 1.0]:
			_add_box(pos + Vector3(x_side * (size.x * 0.5 - 0.45), size.y * 0.5, z_side * (size.z * 0.5 - 0.45)), Vector3(0.42, size.y + 0.3, 0.42), Color(0.10, 0.12, 0.21), false)
	for level in range(int(size.y / 4.0)):
		var y := 2.0 + float(level) * 4.0
		_add_glow_box(pos + Vector3(0, y, size.z * 0.5 + 0.12), Vector3(size.x * 0.88, 0.07, 0.08), neon)
		_add_glow_box(pos + Vector3(size.x * 0.5 + 0.12, y, 0), Vector3(0.08, 0.07, size.z * 0.88), neon)
	_add_box(pos + Vector3(0, size.y + 0.8, 0), Vector3(size.x * 0.55, 1.4, size.z * 0.55), Color(0.035, 0.045, 0.085), false)
	_add_glow_box(pos + Vector3(0, size.y + 1.55, 0), Vector3(size.x * 0.62, 0.10, size.z * 0.62), neon)
	if seed % 2 == 0:
		_add_box(pos + Vector3(0, size.y + 2.2, 0), Vector3(0.35, 1.3, 0.35), Color(0.12, 0.16, 0.25), false)

func _build_neon_advertising() -> void:
	var boards := [
		[Vector3(-150, 19, -139), "DARKNET ACCESS", PURPLE],
		[Vector3(-50, 17, -139), "NIGHT CITY LIVING", CYAN],
		[Vector3(150, 15, -139), "CYBER CAFE 24H", MAGENTA],
		[Vector3(150, 14, 61), "NEON MARKET", Color(1.0, 0.48, 0.12)],
		[Vector3(-150, 20, 61), "POLICE NETWORK", Color(0.18, 0.42, 1.0)]
	]
	for item in boards:
		var pos: Vector3 = item[0]
		var label_text: String = item[1]
		var neon: Color = item[2]
		_add_box(pos, Vector3(12, 4.2, 0.35), Color(0.012, 0.02, 0.055), false)
		_add_glow_box(pos + Vector3(0, 2.15, 0.22), Vector3(11.5, 0.08, 0.08), neon)
		var label := Label3D.new()
		label.text = label_text
		label.font_size = 42
		label.pixel_size = 0.012
		label.modulate = neon
		label.position = pos + Vector3(0, 0.2, 0.25)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(label)
		_advertisements.append(label)

func _build_metro_station() -> void:
	# Sunken metro entrance and a visible stairwell. Tunnel interior is a later gameplay phase.
	var pos := Vector3(-17, 0, -50)
	_add_box(pos + Vector3(0, 0.18, 0), Vector3(13, 0.36, 10), Color(0.025, 0.035, 0.075), true)
	_add_box(pos + Vector3(0, 0.55, -3.5), Vector3(13, 0.55, 2.2), Color(0.06, 0.08, 0.15), true)
	for step in range(6):
		_add_box(pos + Vector3(0, 0.12 + float(step) * 0.22, 2.5 - float(step) * 0.8), Vector3(5.5, 0.16, 0.9), Color(0.14, 0.17, 0.25), false)
	_add_glow_box(pos + Vector3(0, 2.1, -3.2), Vector3(8.5, 0.10, 0.12), MAGENTA)
	var sign := Label3D.new()
	sign.text = "METRO 01  |  UNDERGROUND"
	sign.font_size = 34
	sign.pixel_size = 0.01
	sign.modulate = CYAN
	sign.position = pos + Vector3(0, 2.45, -3.0)
	add_child(sign)

func _build_waterfront() -> void:
	# Narrow river corridor on the eastern edge, with a raised road bridge.
	_add_box(Vector3(226, -0.18, 0), Vector3(18, 0.18, 470), Color(0.008, 0.09, 0.16), false)
	_add_box(Vector3(214.5, 0.18, 0), Vector3(1.0, 0.36, 470), Color(0.07, 0.12, 0.18), false)
	_add_box(Vector3(237.5, 0.18, 0), Vector3(1.0, 0.36, 470), Color(0.07, 0.12, 0.18), false)
	for z in [-210.0, -150.0, -90.0, -30.0, 30.0, 90.0, 150.0, 210.0]:
		_add_glow_box(Vector3(226, 0.02, z), Vector3(16, 0.035, 0.08), CYAN)
	# Bridge deck crosses the river at the central road.
	_add_box(Vector3(226, 0.42, 0), Vector3(32, 0.55, 17), Color(0.045, 0.055, 0.09), true)
	_add_glow_box(Vector3(226, 0.74, -8.1), Vector3(32, 0.10, 0.12), MAGENTA)
	_add_glow_box(Vector3(226, 0.74, 8.1), Vector3(32, 0.10, 0.12), CYAN)
	for x_offset in [-13.0, 13.0]:
		_add_box(Vector3(226 + x_offset, 1.5, 0), Vector3(0.35, 2.0, 17), Color(0.12, 0.16, 0.24), false)
	_add_box(Vector3(208, 0.22, 0), Vector3(3, 0.22, 450), Color(0.08, 0.12, 0.16), false)
	_add_box(Vector3(244, 0.22, 0), Vector3(3, 0.22, 450), Color(0.08, 0.12, 0.16), false)
	_add_zone_sign(Vector3(226, 5.0, -14), "EASTERN WATERFRONT", CYAN)

func _build_city_gates() -> void:
	# Four illuminated gateway frames mark the main city approaches.
	for gate in [
		[Vector3(0, 0, -246), "NORTH GATE", CYAN],
		[Vector3(0, 0, 246), "SOUTH GATE", MAGENTA],
		[Vector3(-246, 0, 0), "WEST GATE", PURPLE],
		[Vector3(246, 0, 0), "EAST GATE", CYAN]
	]:
		var pos: Vector3 = gate[0]
		var gate_name: String = gate[1]
		var neon: Color = gate[2]
		var along_x := absf(pos.x) < 1.0
		var post_offset_a := Vector3(-7, 4.5, 0) if along_x else Vector3(0, 4.5, -7)
		var post_offset_b := Vector3(7, 4.5, 0) if along_x else Vector3(0, 4.5, 7)
		var beam_size := Vector3(16, 1.0, 2.0) if along_x else Vector3(2.0, 1.0, 16)
		var glow_size := Vector3(16, 0.12, 2.1) if along_x else Vector3(2.1, 0.12, 16)
		_add_box(pos + post_offset_a, Vector3(2.0, 9.0, 2.0), Color(0.045, 0.055, 0.11), true)
		_add_box(pos + post_offset_b, Vector3(2.0, 9.0, 2.0), Color(0.045, 0.055, 0.11), true)
		_add_box(pos + Vector3(0, 9.0, 0), beam_size, Color(0.045, 0.055, 0.11), true)
		_add_glow_box(pos + Vector3(0, 9.6, 0), glow_size, neon)
		var label := Label3D.new()
		label.text = gate_name
		label.font_size = 42
		label.pixel_size = 0.012
		label.modulate = neon
		label.position = pos + Vector3(0, 10.2, 0)
		add_child(label)

func _build_landmarks() -> void:
	# Main hacker plaza and perimeter boundary.
	_add_box(Vector3(0, 0.11, 0), Vector3(5.2, 0.16, 5.2), Color(0.055, 0.045, 0.12), false)
	_add_glow_box(Vector3(0, 0.23, 0), Vector3(4.2, 0.08, 4.2), PURPLE)
	_add_box(Vector3(0, 2.1, 0), Vector3(0.28, 3.8, 0.28), Color(0.08, 0.12, 0.2), false)
	_add_glow_box(Vector3(0, 4.05, 0), Vector3(1.6, 0.16, 1.6), MAGENTA)
	# Perimeter walls are split to leave four open, framed city entrances.
	for side in [-1.0, 1.0]:
		_add_box(Vector3(-135, 3, side * 248.5), Vector3(230, 6, 1), Color(0.035, 0.045, 0.09), true)
		_add_box(Vector3(135, 3, side * 248.5), Vector3(230, 6, 1), Color(0.035, 0.045, 0.09), true)
		_add_glow_box(Vector3(0, 6.1, side * 247.9), Vector3(460, 0.12, 0.12), CYAN if side < 0 else MAGENTA)
		_add_box(Vector3(side * 248.5, 3, -135), Vector3(1, 6, 230), Color(0.035, 0.045, 0.09), true)
		_add_box(Vector3(side * 248.5, 3, 135), Vector3(1, 6, 230), Color(0.035, 0.045, 0.09), true)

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


var _city_clock := 0.0
var _world_environment: WorldEnvironment
var _moonlight: DirectionalLight3D
var _cars: Array[Node3D] = []
var _people: Array[Node3D] = []
var _signals: Array[MeshInstance3D] = []
var _metro: Node3D
var _sun: DirectionalLight3D
var _advertisements: Array[Label3D] = []
var _pedestrian_arms: Array[MeshInstance3D] = []

func _build_city_life() -> void:
	for i in range(6):
		var person := Node3D.new()
		add_child(person)
		var capsule := MeshInstance3D.new()
		var shape := CapsuleMesh.new()
		shape.radius = 0.3
		shape.height = 1.8
		capsule.mesh = shape
		capsule.position.y = 0.95
		var mat := StandardMaterial3D.new()
		mat.albedo_color = [CYAN, MAGENTA, PURPLE, Color.ORANGE, Color.GREEN, Color.DEEP_SKY_BLUE][i]
		mat.emission_enabled = true
		mat.emission = mat.albedo_color * 0.2
		capsule.material_override = mat
		person.add_child(capsule)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.22
		head_mesh.height = 0.44
		head.mesh = head_mesh
		head.position.y = 1.95
		head.material_override = mat
		person.add_child(head)
		var arm := MeshInstance3D.new()
		var arm_mesh := BoxMesh.new()
		arm_mesh.size = Vector3(0.16, 0.78, 0.18)
		arm.mesh = arm_mesh
		arm.position = Vector3(0.38, 1.05, 0)
		arm.material_override = mat
		person.add_child(arm)
		_pedestrian_arms.append(arm)
		person.set_meta("origin", Vector3(-18 + (i % 3) * 18, 0, -30 + i * 12))
		person.set_meta("phase", float(i) * 1.1)
		_people.append(person)
	for i in range(6):
		var car := Node3D.new()
		add_child(car)
		var color: Color = [CYAN, MAGENTA, PURPLE, Color.ORANGE, Color.GREEN, Color.DEEP_SKY_BLUE][i]
		_add_box_to(car, Vector3(0, 0.7, 0), Vector3(2.2, 0.8, 4.0), Color(0.025, 0.035, 0.075))
		_add_box_to(car, Vector3(0, 1.25, 0), Vector3(1.6, 0.5, 1.8), Color(0.06, 0.16, 0.24))
		_add_box_to(car, Vector3(-0.7, 0.7, -2), Vector3(0.3, 0.15, 0.08), color)
		_add_box_to(car, Vector3(0.7, 0.7, -2), Vector3(0.3, 0.15, 0.08), color)
		car.set_meta("route", [Vector3(-50, 0, -3.5), Vector3(3.5, 0, -50), Vector3(50, 0, 3.5), Vector3(-3.5, 0, 50), Vector3(-50, 0, -3.5)])
		car.set_meta("phase", float(i) * 72.0)
		_cars.append(car)
	for point in [Vector3(0,0,0), Vector3(100,0,100), Vector3(-100,0,-100), Vector3(100,0,-100)]:
		for offset in [Vector3(-9,0,-9), Vector3(9,0,9)]:
			var p: Vector3 = point + offset
			_add_box(p + Vector3(0,2,0), Vector3(0.14,4,0.14), Color(0.12,0.15,0.22), false)
			var lamp := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.3
			lamp.mesh = sphere
			var material := StandardMaterial3D.new()
			material.emission_enabled = true
			material.albedo_color = Color.RED
			material.emission = Color.RED
			lamp.material_override = material
			lamp.position = p + Vector3(0,4.2,0)
			add_child(lamp)
			_signals.append(lamp)
	_metro = Node3D.new()
	add_child(_metro)
	_add_box_to(_metro, Vector3(0,1.1,0), Vector3(4.5,2.0,8.0), Color(0.035,0.08,0.15))
	_add_box_to(_metro, Vector3(0,1.2,-4.05), Vector3(4.1,1.0,0.08), CYAN)
	_add_box_to(_metro, Vector3(0,1.2,4.05), Vector3(4.1,1.0,0.08), MAGENTA)
	_add_box(Vector3(-17,-0.15,-50), Vector3(7.5,0.3,34), Color(0.018,0.025,0.055), false)
	for x in [-2.0, 2.0]:
		_add_glow_box(Vector3(-17+x,0.04,-50), Vector3(0.12,0.08,34), CYAN)
	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-48,-25,0)
	_sun.light_energy = 0.4
	_sun.light_color = Color(0.42,0.55,1.0)
	add_child(_sun)
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(17,465)
	water.mesh = plane
	water.position = Vector3(226,-0.07,0)
	var shader := Shader.new()
	shader.code = "shader_type spatial;\nrender_mode cull_disabled;\nvoid fragment(){float w=sin(UV.y*90.0+TIME*1.5)*0.5+0.5; float r=smoothstep(0.7,0.98,sin(UV.x*100.0+UV.y*22.0+TIME*2.0)); ALBEDO=mix(vec3(0.005,0.04,0.1),vec3(0.0,0.32,0.48),r*0.5+w*0.08); ROUGHNESS=0.22; METALLIC=0.3; EMISSION=vec3(0.0,0.12,0.2)*r;}"
	var sm := ShaderMaterial.new()
	sm.shader = shader
	water.material_override = sm
	add_child(water)

func _process(delta: float) -> void:
	_city_clock = fmod(_city_clock + delta * 0.018, TAU)
	for car in _cars:
		var route: Array = car.get_meta("route")
		var distance := fposmod(float(car.get_meta("phase")) + _city_clock * 28.0, 400.0)
		var segment := int(distance / 100.0)
		var blend := fposmod(distance, 100.0) / 100.0
		var from_point: Vector3 = route[segment]
		var to_point: Vector3 = route[segment + 1]
		car.position = from_point.lerp(to_point, blend)
		var heading := to_point - from_point
		car.rotation.y = atan2(-heading.x, -heading.z)
	for i in range(_people.size()):
		var person := _people[i]
		var origin: Vector3 = person.get_meta("origin")
		var phase := float(person.get_meta("phase"))
		person.position = origin + Vector3(sin(_city_clock * 1.4 + phase) * 5.0, absf(sin(_city_clock * 7.0 + phase)) * 0.06, cos(_city_clock * 1.4 + phase) * 3.0)
		person.rotation.y = atan2(cos(_city_clock * 1.4 + phase) * 3.0, sin(_city_clock * 1.4 + phase) * 5.0)
		_pedestrian_arms[i].rotation.z = sin(_city_clock * 7.0 + phase) * 0.65
	for i in range(_advertisements.size()):
		var pulse := 0.72 + 0.28 * sin(_city_clock * 5.0 + float(i))
		_advertisements[i].modulate.a = pulse
		_advertisements[i].scale = Vector3.ONE * (0.98 + pulse * 0.025)
	for i in range(_signals.size()):
		var green := fposmod(_city_clock * 2.0 + float(i) * 0.8, TAU) > PI
		var c := Color(0.1,1.0,0.35) if green else Color(1.0,0.08,0.06)
		var m := _signals[i].material_override as StandardMaterial3D
		m.albedo_color = c
		m.emission = c
	if is_instance_valid(_metro):
		_metro.position = Vector3(-17,0,-65.0 + fposmod(_city_clock * 8.0,30.0))
