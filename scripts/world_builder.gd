extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const HUD_SCRIPT := preload("res://scripts/hud.gd")

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_city_block()
	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	player.position = Vector3(0, 0.15, 8)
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
	sky_material.sky_top_color = Color(0.015, 0.025, 0.09)
	sky_material.sky_horizon_color = Color(0.08, 0.025, 0.16)
	sky_material.ground_bottom_color = Color(0.012, 0.015, 0.035)
	sky_material.ground_horizon_color = Color(0.04, 0.025, 0.08)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.32, 0.28, 0.55)
	environment.ambient_light_energy = 0.65
	world_env.environment = environment
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_color = Color(0.48, 0.58, 1.0)
	sun.light_energy = 0.7
	add_child(sun)

func _build_ground() -> void:
	_add_box(Vector3(0, -0.5, 0), Vector3(90, 1, 90), Color(0.025, 0.03, 0.065), true)
	_add_box(Vector3(0, 0.015, 0), Vector3(8, 0.03, 90), Color(0.055, 0.065, 0.11), false)
	_add_box(Vector3(0, 0.02, 0), Vector3(90, 0.03, 8), Color(0.055, 0.065, 0.11), false)

func _build_city_block() -> void:
	var building_data := [
		[Vector3(-12, 4, -12), Vector3(8, 8, 8), Color(0.08, 0.07, 0.18)],
		[Vector3(12, 6, -13), Vector3(9, 12, 7), Color(0.055, 0.12, 0.2)],
		[Vector3(-13, 5, 12), Vector3(7, 10, 9), Color(0.12, 0.055, 0.18)],
		[Vector3(13, 3, 13), Vector3(9, 6, 8), Color(0.06, 0.1, 0.17)],
		[Vector3(-25, 7, -4), Vector3(8, 14, 10), Color(0.045, 0.08, 0.16)],
		[Vector3(25, 8, 5), Vector3(9, 16, 9), Color(0.1, 0.055, 0.17)]
	]
	for item in building_data:
		_add_box(item[0], item[1], item[2], true)
		_add_box(Vector3(item[0].x, item[1].y * 2.0 + 0.1, item[0].z), Vector3(item[1].x * 0.7, 0.18, 0.12), Color(0.0, 0.85, 1.0), false)
	_add_box(Vector3(0, 0.18, -18), Vector3(2.5, 0.35, 0.5), Color(0.0, 0.75, 1.0), false)
	_add_box(Vector3(0, 0.18, 18), Vector3(2.5, 0.35, 0.5), Color(1.0, 0.05, 0.45), false)

func _add_box(pos: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.35
	material.roughness = 0.55
	if color.r < 0.01 and color.g > 0.5:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.8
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
