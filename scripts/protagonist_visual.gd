extends Node3D
## Lightweight articulated cyberpunk protagonist built from reusable primitive meshes.
## This is an in-engine prototype asset; replace with a sculpted/retopologized model later.

var arm_l: Node3D
var arm_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var head: Node3D
var jacket_mat: StandardMaterial3D
var neon_mat: StandardMaterial3D

func _ready() -> void:
	_build_character()

func _mat(color: Color, roughness := 0.72, metallic := 0.0, emission := Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	if emission != Color.BLACK:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = 1.4
	return m

func _capsule(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = material
	parent.add_child(mi)
	return mi

func _sphere(parent: Node3D, node_name: String, radius: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 10
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = material
	parent.add_child(mi)
	return mi

func _box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = material
	parent.add_child(mi)
	return mi

func _build_character() -> void:
	var skin := _mat(Color(0.72, 0.48, 0.35), 0.62)
	var hair_mat := _mat(Color(0.035, 0.025, 0.03), 0.82)
	jacket_mat = _mat(Color(0.025, 0.035, 0.055), 0.48, 0.12)
	var red := _mat(Color(0.72, 0.035, 0.07), 0.5, 0.08)
	var pants := _mat(Color(0.055, 0.065, 0.085), 0.82)
	var shoe := _mat(Color(0.025, 0.03, 0.045), 0.38, 0.18)
	var white := _mat(Color(0.78, 0.82, 0.88), 0.45)
	neon_mat = _mat(Color(0.02, 0.72, 1.0), 0.3, 0.25, Color(0.02, 0.42, 0.95))
	var dark_red := _mat(Color(0.24, 0.018, 0.035), 0.65)

	# Legs: separate hip pivots allow a simple walk/run cycle.
	leg_l = Node3D.new()
	leg_l.name = "LeftLeg"
	leg_l.position = Vector3(-0.16, 0.86, 0)
	add_child(leg_l)
	_capsule(leg_l, "LeftTrouser", 0.13, 0.72, Vector3(0, -0.34, 0), pants)
	_capsule(leg_l, "LeftShin", 0.105, 0.52, Vector3(0, -0.68, 0), pants)
	_box(leg_l, "LeftBoot", Vector3(0.22, 0.13, 0.36), Vector3(0, -0.79, -0.075), shoe)
	_box(leg_l, "LeftSole", Vector3(0.225, 0.035, 0.365), Vector3(0, -0.855, -0.075), white)

	leg_r = Node3D.new()
	leg_r.name = "RightLeg"
	leg_r.position = Vector3(0.16, 0.86, 0)
	add_child(leg_r)
	_capsule(leg_r, "RightTrouser", 0.13, 0.72, Vector3(0, -0.34, 0), pants)
	_capsule(leg_r, "RightShin", 0.105, 0.52, Vector3(0, -0.68, 0), pants)
	_box(leg_r, "RightBoot", Vector3(0.22, 0.13, 0.36), Vector3(0, -0.79, -0.075), shoe)
	_box(leg_r, "RightSole", Vector3(0.225, 0.035, 0.365), Vector3(0, -0.855, -0.075), white)

	# Torso, jacket panels and back insignia.
	_capsule(self, "JacketTorso", 0.31, 0.82, Vector3(0, 1.27, 0), jacket_mat)
	_capsule(self, "Hood", 0.22, 0.38, Vector3(0, 1.67, 0.13), dark_red)
	_box(self, "RedFrontZip", Vector3(0.018, 0.56, 0.018), Vector3(0, 1.28, -0.306), red)
	_box(self, "BackTechPanel", Vector3(0.34, 0.28, 0.025), Vector3(0, 1.28, 0.305), dark_red)
	_box(self, "BackNeonMark", Vector3(0.19, 0.025, 0.012), Vector3(0, 1.31, 0.323), neon_mat)
	_box(self, "LeftChestStripe", Vector3(0.055, 0.24, 0.018), Vector3(-0.22, 1.34, -0.27), red)
	_box(self, "RightChestStripe", Vector3(0.055, 0.24, 0.018), Vector3(0.22, 1.34, -0.27), red)

	# Neck and head.
	_capsule(self, "Neck", 0.085, 0.2, Vector3(0, 1.73, 0), skin)
	head = Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 1.91, -0.015)
	add_child(head)
	_sphere(head, "Face", 0.19, Vector3.ZERO, skin)
	_sphere(head, "HairCap", 0.195, Vector3(0, 0.105, 0.025), hair_mat)
	_sphere(head, "HairFringe", 0.12, Vector3(0, 0.105, -0.125), hair_mat)
	_sphere(head, "LeftEye", 0.022, Vector3(-0.073, 0.018, -0.178), white)
	_sphere(head, "RightEye", 0.022, Vector3(0.073, 0.018, -0.178), white)
	_sphere(head, "LeftPupil", 0.010, Vector3(-0.073, 0.018, -0.197), hair_mat)
	_sphere(head, "RightPupil", 0.010, Vector3(0.073, 0.018, -0.197), hair_mat)
	_sphere(head, "Nose", 0.028, Vector3(0, -0.035, -0.19), skin)

	# Articulated arms with forearms and hands.
	arm_l = _make_arm("LeftArm", -1, skin, jacket_mat, red)
	arm_r = _make_arm("RightArm", 1, skin, jacket_mat, red)

func _make_arm(node_name: String, side: float, skin: Material, jacket: Material, accent: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = Vector3(side * 0.34, 1.55, 0)
	add_child(pivot)
	_capsule(pivot, "Sleeve", 0.115, 0.62, Vector3(0, -0.29, 0), jacket)
	_capsule(pivot, "Forearm", 0.095, 0.43, Vector3(0, -0.72, 0), jacket)
	_capsule(pivot, "Cuff", 0.099, 0.12, Vector3(0, -0.86, 0), accent)
	_sphere(pivot, "Hand", 0.085, Vector3(0, -0.96, -0.005), skin)
	_box(pivot, "SleeveStripe", Vector3(0.025, 0.2, 0.14), Vector3(side * -0.075, -0.3, -0.04), accent)
	return pivot

func animate_locomotion(speed_ratio: float, moving: bool, sprinting: bool, delta: float) -> void:
	var t := Time.get_ticks_msec() * 0.001
	var intensity := clamp(speed_ratio, 0.0, 1.5) if moving else 0.0
	var frequency := 10.5 if sprinting else 7.0
	var swing := sin(t * frequency) * 0.62 * intensity
	leg_l.rotation.x = swing
	leg_r.rotation.x = -swing
	arm_l.rotation.x = -swing * 0.72
	arm_r.rotation.x = swing * 0.72
	rotation.y = rotation.y
	position.y = sin(t * (frequency * 2.0)) * 0.025 * intensity
	head.rotation.x = sin(t * 1.3) * 0.018
