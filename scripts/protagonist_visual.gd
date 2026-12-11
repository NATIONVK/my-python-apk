extends Node3D
## Interim bone-driven protagonist blockout.
## Uses a real Skeleton3D hierarchy and BoneAttachment3D rigid segments.
## Production skinned topology, facial blendshapes and authored motion clips remain future asset work.

var skeleton: Skeleton3D
var bone_ids: Dictionary = {}
var attachments: Dictionary = {}
var phase := 0.0
var crouched_visual := false
var landing_blend := 0.0

func _ready() -> void:
	_build_skeleton()
	_build_attached_meshes()

func _material(color: Color, roughness: float = 0.72, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _add_bone(bone_name: String, parent_name: String, local_position: Vector3) -> void:
	var index := skeleton.add_bone(bone_name)
	bone_ids[bone_name] = index
	if not parent_name.is_empty():
		skeleton.set_bone_parent(index, int(bone_ids[parent_name]))
	skeleton.set_bone_rest(index, Transform3D(Basis.IDENTITY, local_position))

func _build_skeleton() -> void:
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	add_child(skeleton)
	_add_bone("Root", "", Vector3.ZERO)
	_add_bone("Pelvis", "Root", Vector3(0, 0.91, 0))
	_add_bone("Spine", "Pelvis", Vector3(0, 0.16, 0))
	_add_bone("Chest", "Spine", Vector3(0, 0.24, 0))
	_add_bone("Neck", "Chest", Vector3(0, 0.25, 0))
	_add_bone("Head", "Neck", Vector3(0, 0.13, 0))
	for side in ["L", "R"]:
		var sign := -1.0 if side == "L" else 1.0
		_add_bone("Clavicle_" + side, "Chest", Vector3(sign * 0.17, 0.13, 0))
		_add_bone("UpperArm_" + side, "Clavicle_" + side, Vector3(sign * 0.10, 0, 0))
		_add_bone("LowerArm_" + side, "UpperArm_" + side, Vector3(0, -0.30, 0))
		_add_bone("Hand_" + side, "LowerArm_" + side, Vector3(0, -0.27, 0))
		for finger in ["Thumb", "Index", "Middle", "Ring", "Pinky"]:
			var x := 0.0
			match finger:
				"Thumb": x = sign * 0.075
				"Index": x = sign * 0.045
				"Middle": x = sign * 0.015
				"Ring": x = -sign * 0.015
				"Pinky": x = -sign * 0.045
			_add_bone(finger + "_" + side, "Hand_" + side, Vector3(x, -0.065, -0.005))
		_add_bone("Thigh_" + side, "Pelvis", Vector3(sign * 0.13, -0.08, 0))
		_add_bone("Calf_" + side, "Thigh_" + side, Vector3(0, -0.40, 0))
		_add_bone("Foot_" + side, "Calf_" + side, Vector3(0, -0.39, -0.015))

func _attachment(bone_name: String) -> BoneAttachment3D:
	var node := BoneAttachment3D.new()
	node.name = "Attach_" + bone_name
	node.bone_name = bone_name
	skeleton.add_child(node)
	attachments[bone_name] = node
	return node

func _capsule(parent: Node3D, node_name: String, radius: float, height: float, local_pos: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 6
	instance.mesh = mesh
	instance.position = local_pos
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _box(parent: Node3D, node_name: String, size: Vector3, local_pos: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = local_pos
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _sphere(parent: Node3D, node_name: String, radius: float, local_pos: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 10
	instance.mesh = mesh
	instance.position = local_pos
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _build_attached_meshes() -> void:
	var skin := _material(Color(0.48, 0.29, 0.20), 0.66)
	var hair := _material(Color(0.018, 0.014, 0.02), 0.9)
	var jacket := _material(Color(0.018, 0.025, 0.038), 0.78)
	var shirt := _material(Color(0.11, 0.12, 0.15), 0.88)
	var pants := _material(Color(0.035, 0.043, 0.055), 0.9)
	var rubber := _material(Color(0.012, 0.016, 0.022), 0.62)
	var red := _material(Color(0.48, 0.018, 0.035), 0.58)
	var metal := _material(Color(0.18, 0.21, 0.25), 0.35, 0.72)
	var eye_white := _material(Color(0.78, 0.82, 0.84), 0.28)
	var iris := _material(Color(0.12, 0.34, 0.42), 0.25, 0.05)

	var pelvis := _attachment("Pelvis")
	_capsule(pelvis, "CargoWaist", 0.22, 0.30, Vector3(0, -0.015, 0), pants)
	_box(pelvis, "UtilityBelt", Vector3(0.43, 0.055, 0.27), Vector3(0, 0.08, -0.01), rubber)
	_box(pelvis, "BeltBuckle", Vector3(0.075, 0.06, 0.035), Vector3(0, 0.08, -0.15), metal)

	var spine := _attachment("Spine")
	_capsule(spine, "InnerShirt", 0.245, 0.55, Vector3(0, 0.16, 0), shirt)
	_capsule(spine, "JacketBody", 0.285, 0.58, Vector3(0, 0.16, 0.015), jacket)
	_box(spine, "FrontZip", Vector3(0.014, 0.43, 0.018), Vector3(0, 0.15, -0.282), red)
	_box(spine, "ChestUtilityPocket", Vector3(0.12, 0.13, 0.025), Vector3(-0.16, 0.22, -0.25), rubber)
	_box(spine, "PocketFlap", Vector3(0.13, 0.025, 0.03), Vector3(-0.16, 0.29, -0.26), red)

	var chest := _attachment("Chest")
	_capsule(chest, "UpperJacket", 0.26, 0.34, Vector3(0, 0.05, 0), jacket)
	_box(chest, "BackpackMain", Vector3(0.34, 0.38, 0.16), Vector3(0, 0.04, 0.22), rubber)
	_box(chest, "BackpackTop", Vector3(0.28, 0.10, 0.17), Vector3(0, 0.25, 0.22), jacket)
	_box(chest, "BackpackAccent", Vector3(0.20, 0.018, 0.012), Vector3(0, 0.05, 0.31), red)

	var neck := _attachment("Neck")
	_capsule(neck, "NeckMesh", 0.075, 0.19, Vector3(0, 0.02, 0), skin)

	var head := _attachment("Head")
	_sphere(head, "FaceMesh", 0.145, Vector3(0, 0.025, 0), skin)
	_sphere(head, "HairCap", 0.151, Vector3(0, 0.105, 0.025), hair)
	_sphere(head, "HairFringe", 0.105, Vector3(0, 0.085, -0.095), hair)
	_sphere(head, "Ear_L", 0.032, Vector3(-0.145, 0.015, 0), skin)
	_sphere(head, "Ear_R", 0.032, Vector3(0.145, 0.015, 0), skin)
	for side in [-1.0, 1.0]:
		_sphere(head, "EyeWhite_" + str(side), 0.018, Vector3(side * 0.052, 0.035, -0.132), eye_white)
		_sphere(head, "Iris_" + str(side), 0.009, Vector3(side * 0.052, 0.035, -0.148), iris)
		_box(head, "Brow_" + str(side), Vector3(0.045, 0.009, 0.012), Vector3(side * 0.052, 0.065, -0.132), hair)
	_sphere(head, "Nose", 0.022, Vector3(0, -0.005, -0.14), skin)
	_box(head, "Earpiece", Vector3(0.035, 0.045, 0.04), Vector3(-0.16, 0.015, 0.01), metal)

	for side in ["L", "R"]:
		var sign := -1.0 if side == "L" else 1.0
		var thigh := _attachment("Thigh_" + side)
		_capsule(thigh, "CargoThigh_" + side, 0.115, 0.44, Vector3(0, -0.20, 0), pants)
		_box(thigh, "CargoPocket_" + side, Vector3(0.17, 0.13, 0.035), Vector3(sign * 0.045, -0.18, -0.10), rubber)
		var calf := _attachment("Calf_" + side)
		_capsule(calf, "LowerLeg_" + side, 0.09, 0.43, Vector3(0, -0.20, 0), pants)
		_box(calf, "KneePad_" + side, Vector3(0.16, 0.14, 0.045), Vector3(0, -0.045, -0.085), rubber)
		var foot := _attachment("Foot_" + side)
		_box(foot, "TacticalBoot_" + side, Vector3(0.16, 0.13, 0.29), Vector3(0, -0.035, -0.075), rubber)
		_box(foot, "BootSole_" + side, Vector3(0.165, 0.025, 0.30), Vector3(0, -0.105, -0.075), metal)

		var upper := _attachment("UpperArm_" + side)
		_capsule(upper, "JacketSleeve_" + side, 0.092, 0.36, Vector3(0, -0.16, 0), jacket)
		_box(upper, "SleevePatch_" + side, Vector3(0.09, 0.07, 0.025), Vector3(sign * -0.075, -0.14, -0.06), red)
		var lower := _attachment("LowerArm_" + side)
		_capsule(lower, "ForearmSleeve_" + side, 0.078, 0.34, Vector3(0, -0.15, 0), jacket)
		_box(lower, "WristWatch_" + side, Vector3(0.075, 0.045, 0.09), Vector3(0, -0.29, -0.005), metal)
		var hand := _attachment("Hand_" + side)
		_sphere(hand, "TacticalGlove_" + side, 0.065, Vector3(0, -0.025, -0.01), rubber)
		for finger in ["Thumb", "Index", "Middle", "Ring", "Pinky"]:
			var finger_attach := _attachment(finger + "_" + side)
			_capsule(finger_attach, finger + "Glove_" + side, 0.014, 0.075, Vector3(0, -0.035, 0), rubber)

func _set_rotation(bone_name: String, axis: Vector3, angle: float) -> void:
	skeleton.set_bone_pose_rotation(int(bone_ids[bone_name]), Quaternion(axis, angle))

func animate_locomotion(speed_ratio: float, moving: bool, sprinting: bool, delta: float, vertical_speed: float = 0.0, grounded: bool = true, crouching: bool = false, move_input: Vector2 = Vector2.ZERO, landed: bool = false) -> void:
	phase += delta * (10.5 if sprinting else 7.2)
	var blend := clamp(speed_ratio, 0.0, 1.25) if moving else 0.0
	var crouch_amount := 1.0 if crouching else 0.0
	var air_amount := 1.0 if not grounded else 0.0
	var backward_amount := 1.0 if move_input.y > 0.25 else 0.0
	var lateral_amount := clampf(absf(move_input.x), 0.0, 1.0)
	var lateral_sign := signf(move_input.x)
	var stride := sin(phase) * 0.58 * blend * (1.0 - backward_amount * 1.65)
	if landed:
		landing_blend = 1.0
	landing_blend = move_toward(landing_blend, 0.0, delta * 3.8)
	var jump_pose := clampf(vertical_speed / 5.0, 0.0, 1.0)
	var fall_pose := clampf(-vertical_speed / 8.0, 0.0, 1.0) * air_amount
	var landing_pose := landing_blend

	for side in ["L", "R"]:
		var sign := -1.0 if side == "L" else 1.0
		var leg_swing := stride * sign
		var side_step := cos(phase) * lateral_amount * lateral_sign * 0.20
		skeleton.set_bone_pose_rotation(int(bone_ids["Thigh_" + side]), Quaternion.from_euler(Vector3(leg_swing - crouch_amount * 0.62 + backward_amount * 0.12, side_step, 0.0)))
		_set_rotation("Calf_" + side, Vector3.RIGHT, maxf(0.0, -leg_swing) * 0.75 + crouch_amount * 1.05 + landing_pose * 0.35)
		_set_rotation("Foot_" + side, Vector3.RIGHT, -crouch_amount * 0.35 - air_amount * 0.12)
		_set_rotation("UpperArm_" + side, Vector3.RIGHT, -stride * sign * 0.78 - crouch_amount * 0.18 - jump_pose * 0.72 - fall_pose * 0.45)
		_set_rotation("LowerArm_" + side, Vector3.RIGHT, -0.12 - crouch_amount * 0.45 - jump_pose * 0.35 - fall_pose * 0.18)
		_set_rotation("Hand_" + side, Vector3.RIGHT, 0.05 * sin(phase + sign))

	skeleton.set_bone_pose_rotation(int(bone_ids["Spine"]), Quaternion.from_euler(Vector3(-0.10 * blend - crouch_amount * 0.12 + air_amount * 0.10 + landing_pose * 0.24 + backward_amount * 0.08, -move_input.x * 0.10, 0.0)))
	_set_rotation("Chest", Vector3.RIGHT, 0.04 * sin(phase * 2.0) * blend + jump_pose * 0.12)
	_set_rotation("Head", Vector3.RIGHT, 0.018 * sin(phase * 0.5) - fall_pose * 0.08)
	_set_rotation("Neck", Vector3.RIGHT, 0.015 * sin(phase * 0.7))
	position.y = -0.22 * crouch_amount + (0.018 * sin(phase * 2.0) * blend)
