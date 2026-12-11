extends RefCounted
class_name WorldGraphicsOverhaul

# Mobile-conscious procedural visual detail pass.
# All geometry is decorative: no map coordinates, collision, roads or gameplay nodes are moved.

const WINDOW_DARK := Color(0.018, 0.065, 0.095)
const WINDOW_WARM := Color(1.0, 0.58, 0.25)
const WINDOW_COOL := Color(0.18, 0.72, 0.92)
const METAL_DARK := Color(0.045, 0.065, 0.105)
const CONCRETE_LIGHT := Color(0.16, 0.18, 0.23)

static func apply(world: Node3D) -> void:
	_add_city_facade_pass(world)
	_add_rooftop_equipment(world)
	_add_park_ground_cover(world)
	_add_waterfront_edge_detail(world)
	print("[Graphics] Realistic procedural detail pass attached")

static func _add_city_facade_pass(world: Node3D) -> void:
	var window_mesh := BoxMesh.new()
	window_mesh.size = Vector3(1.35, 1.48, 0.10)
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = WINDOW_DARK
	window_material.metallic = 0.22
	window_material.roughness = 0.24
	window_material.emission_enabled = true
	window_material.emission = Color(0.015, 0.045, 0.065)
	window_material.emission_energy_multiplier = 0.32
	var window_batch := MultiMesh.new()
	window_batch.transform_format = MultiMesh.TRANSFORM_3D
	window_batch.use_colors = true
	window_batch.mesh = window_mesh
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	var building_index := 0
	for x in [-150.0, -50.0, 50.0, 150.0]:
		for z in [-150.0, -50.0, 50.0, 150.0]:
			building_index += 1
			if building_index == 1 or building_index == 11:
				continue
			var height := 10.0 + float((building_index * 7) % 5) * 3.0
			if building_index == 3:
				height = 20.0
			elif building_index == 10:
				height = 18.0
			var floors := int(height / 3.2)
			for floor_index in range(floors):
				var y := 2.0 + float(floor_index) * 2.8
				for column in range(3):
					var lateral := (float(column) - 1.0) * 4.0
					var lit := ((building_index * 13 + floor_index * 7 + column * 3) % 9) < 3
					var tint := WINDOW_WARM if lit else WINDOW_COOL
					_add_window_instance(transforms, colors, Vector3(x + lateral, y, z + 8.18), tint)
					_add_window_instance(transforms, colors, Vector3(x + lateral, y, z - 8.18), tint)
					_add_window_instance(transforms, colors, Vector3(x + 8.18, y, z + lateral), tint, PI * 0.5)
					_add_window_instance(transforms, colors, Vector3(x - 8.18, y, z + lateral), tint, PI * 0.5)
	if transforms.is_empty():
		return
	window_batch.instance_count = transforms.size()
	for i in range(transforms.size()):
		window_batch.set_instance_transform(i, transforms[i])
		window_batch.set_instance_color(i, colors[i])
	window_material.vertex_color_use_as_albedo = true
	var windows := MultiMeshInstance3D.new()
	windows.name = "Batched_Architectural_Window_Detail"
	windows.multimesh = window_batch
	windows.material_override = window_material
	windows.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(windows)

static func _add_window_instance(transforms: Array[Transform3D], colors: Array[Color], position: Vector3, tint: Color, rotation_y: float = 0.0) -> void:
	transforms.append(Transform3D(Basis(Vector3.UP, rotation_y), position))
	colors.append(tint)

static func _add_rooftop_equipment(world: Node3D) -> void:
	var equipment_material := _make_material(METAL_DARK, 0.68, 0.42)
	var vent_material := _make_material(CONCRETE_LIGHT, 0.04, 0.86)
	var building_index := 0
	for x in [-150.0, -50.0, 50.0, 150.0]:
		for z in [-150.0, -50.0, 50.0, 150.0]:
			building_index += 1
			if building_index == 1 or building_index == 11:
				continue
			var height := 10.0 + float((building_index * 7) % 5) * 3.0
			if building_index == 3:
				height = 20.0
			elif building_index == 10:
				height = 18.0
			var roof_y := height + 0.18
			_add_box(world, Vector3(x - 4.6, roof_y + 0.32, z - 4.5), Vector3(2.4, 0.64, 2.0), equipment_material, false)
			_add_box(world, Vector3(x + 4.5, roof_y + 0.24, z + 4.4), Vector3(2.0, 0.48, 2.2), vent_material, false)
			for vent_index in range(3):
				var vent_pos := Vector3(x - 5.2 + float(vent_index) * 0.55, roof_y + 0.70, z - 4.5)
				_add_box(world, vent_pos, Vector3(0.12, 0.18, 1.5), equipment_material, false)
			_add_roof_antenna(world, Vector3(x + 4.2, roof_y + 0.45, z - 4.2), equipment_material)

static func _add_roof_antenna(world: Node3D, base: Vector3, material: StandardMaterial3D) -> void:
	_add_box(world, base + Vector3(0, 0.8, 0), Vector3(0.10, 1.6, 0.10), material, false)
	_add_box(world, base + Vector3(0, 1.35, 0), Vector3(0.75, 0.08, 0.08), material, false)

static func _add_park_ground_cover(world: Node3D) -> void:
	# A compact batched grass-blade layer. Existing park paths and collision remain untouched.
	var blade := BoxMesh.new()
	blade.size = Vector3(0.045, 0.22, 0.045)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = blade
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	for ix in range(18):
		for iz in range(18):
			var px := -31.0 + float(ix) * 3.65
			var pz := -31.0 + float(iz) * 3.65
			# Keep the existing central cross paths and reflecting pool clear.
			if absf(px) < 4.0 or absf(pz) < 4.0 or (absf(px) < 12.0 and pz > 17.0 and pz < 27.0):
				continue
			var seed := ix * 37 + iz * 19
			var local := Vector3(50.0 + px, 0.30, 50.0 + pz)
			var rotation := Basis(Vector3.UP, float(seed % 360) * PI / 180.0)
			var scale := Vector3(1.0, 0.65 + float(seed % 7) * 0.09, 1.0)
			transforms.append(Transform3D(rotation.scaled(scale), local))
			colors.append(Color(0.30 + float(seed % 5) * 0.035, 0.58 + float(seed % 4) * 0.055, 0.30))
	var grass_material := StandardMaterial3D.new()
	grass_material.albedo_color = Color.WHITE
	grass_material.vertex_color_use_as_albedo = true
	grass_material.roughness = 0.98
	grass_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var grass_batch := MultiMeshInstance3D.new()
	grass_batch.name = "Batched_Park_Grass_Detail"
	batch.instance_count = transforms.size()
	for i in range(transforms.size()):
		batch.set_instance_transform(i, transforms[i])
		batch.set_instance_color(i, colors[i])
	grass_batch.multimesh = batch
	grass_batch.material_override = grass_material
	grass_batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(grass_batch)

static func _add_waterfront_edge_detail(world: Node3D) -> void:
	var stone := _make_material(Color(0.095, 0.12, 0.16), 0.12, 0.82)
	var trim := _make_material(Color(0.10, 0.30, 0.36), 0.42, 0.32)
	for side in [-1.0, 1.0]:
		var x := 214.5 if side < 0.0 else 237.5
		for segment in range(24):
			var z := -225.0 + float(segment) * 19.5
			_add_box(world, Vector3(x, 0.42, z), Vector3(1.25, 0.18, 0.45), stone, false)
			if segment % 3 == 0:
				_add_box(world, Vector3(x + side * 0.62, 0.58, z), Vector3(0.10, 0.16, 0.42), trim, false)

static func _make_material(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material

static func _add_box(world: Node3D, position: Vector3, size: Vector3, material: Material, cast_shadow: bool) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(instance)
