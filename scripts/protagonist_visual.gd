extends Node3D
## Interim bone-driven protagonist blockout.
## Uses a real Skeleton3D hierarchy and BoneAttachment3D rigid segments.
## Production skinned topology, facial blendshapes and authored motion clips remain future asset work.

const IMPORTED_MODEL_PATHS := [
	"res://assets/characters/protagonist/generated/HP_Protagonist_LOD0.glb",
	"res://assets/characters/protagonist/generated/HP_Protagonist_LOD1.glb",
	"res://assets/characters/protagonist/generated/HP_Protagonist_LOD2.glb"
]
const LOD1_DISTANCE := 18.0
const LOD2_DISTANCE := 42.0
const FIRST_PERSON_ARMS_PATH := "res://assets/characters/protagonist/generated/HP_Protagonist_FP_Arms.glb"

var skeleton: Skeleton3D
var bone_ids: Dictionary = {}
var attachments: Dictionary = {}
var phase := 0.0
var crouched_visual := false
var landing_blend := 0.0
var imported_model: Node3D
var imported_animation_player: AnimationPlayer
var imported_model_active := false
var current_clip := ""
var landing_hold := 0.0
var active_lod := -1
var lod_check_timer := 0.0
var first_person_arms: Node3D
var first_person_animation_player: AnimationPlayer
var first_person_current_clip := ""

func _ready() -> void:
	if DisplayServer.get_name() != "headless" and ResourceLoader.exists(IMPORTED_MODEL_PATHS[0]):
		_switch_lod(0)
		if imported_model_active:
			return
	# Keep a procedural fallback for editor checkouts made before the GLB asset is generated.
	_build_skeleton()
	_build_attached_meshes()

func _process(delta: float) -> void:
	if not imported_model_active:
		return
	lod_check_timer += delta
	if lod_check_timer < 0.35:
		return
	lod_check_timer = 0.0
	var active_camera := get_viewport().get_camera_3d()
	if active_camera == null:
		return
	var distance := global_position.distance_to(active_camera.global_position)
	var wanted_lod := 0
	if distance >= LOD2_DISTANCE:
		wanted_lod = 2
	elif distance >= LOD1_DISTANCE:
		wanted_lod = 1
	if wanted_lod != active_lod:
		_switch_lod(wanted_lod)

func _switch_lod(lod_index: int) -> void:
	if lod_index < 0 or lod_index >= IMPORTED_MODEL_PATHS.size():
		return
	var path: String = IMPORTED_MODEL_PATHS[lod_index]
	if not ResourceLoader.exists(path):
		return
	var packed_model := load(path) as PackedScene
	if packed_model == null:
		return
	var next_model := packed_model.instantiate() as Node3D
	if next_model == null:
		return
	var next_player := _find_animation_player(next_model)
	if next_player == null:
		next_model.queue_free()
		return
	var previous_position := 0.0
	var previous_speed := 1.0
	if imported_animation_player:
		previous_position = imported_animation_player.get_current_animation_position()
		previous_speed = imported_animation_player.speed_scale
	var previous_model := imported_model
	add_child(next_model)
	imported_model = next_model
	imported_animation_player = next_player
	imported_model_active = true
	active_lod = lod_index
	_configure_imported_animations()
	var resume_clip := current_clip if not current_clip.is_empty() else "HP_Idle"
	current_clip = ""
	_play_imported_clip(resume_clip, previous_speed)
	if imported_animation_player.is_playing():
		imported_animation_player.seek(previous_position, true)
	if previous_model:
		previous_model.queue_free()

func create_first_person_arms() -> Node3D:
	if first_person_arms:
		return first_person_arms
	if not ResourceLoader.exists(FIRST_PERSON_ARMS_PATH):
		return null
	var packed_arms := load(FIRST_PERSON_ARMS_PATH) as PackedScene
	if packed_arms == null:
		return null
	first_person_arms = packed_arms.instantiate() as Node3D
	if first_person_arms == null:
		return null
	first_person_animation_player = _find_animation_player(first_person_arms)
	if first_person_animation_player:
		_configure_player_animations(first_person_animation_player)
		if not current_clip.is_empty():
			_play_first_person_clip(current_clip)
	return first_person_arms

func set_first_person(enabled: bool) -> void:
	if imported_model_active:
		if imported_model:
			imported_model.visible = not enabled
		if first_person_arms:
			first_person_arms.visible = enabled
	else:
		visible = not enabled

func _play_first_person_clip(requested: String, speed: float = 1.0) -> void:
	if not first_person_animation_player:
		return
	var clip_name := _resolve_clip_on(first_person_animation_player, requested)
	if clip_name.is_empty():
		return
	if first_person_current_clip != clip_name:
		first_person_animation_player.play(clip_name, 0.14)
		first_person_current_clip = clip_name
	first_person_animation_player.speed_scale = clampf(speed, 0.65, 1.5)

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found:
			return found
	return null

func _resolve_clip_on(player: AnimationPlayer, requested: String) -> String:
	if not player:
		return ""
	if player.has_animation(requested):
		return requested
	for clip_name in player.get_animation_list():
		if clip_name.ends_with(requested):
			return clip_name
	return ""

func _resolve_imported_clip(requested: String) -> String:
	return _resolve_clip_on(imported_animation_player, requested)

func _configure_player_animations(player: AnimationPlayer) -> void:
	var looping := ["HP_Idle", "HP_Walk", "HP_Run", "HP_Sprint", "HP_Crouch_Walk", "HP_Sneak", "HP_Move_Backward", "HP_Strafe_Left", "HP_Strafe_Right", "HP_Fall"]
	for requested in looping:
		var clip_name := _resolve_clip_on(player, requested)
		if not clip_name.is_empty():
			player.get_animation(clip_name).loop_mode = Animation.LOOP_LINEAR

func _configure_imported_animations() -> void:
	_configure_player_animations(imported_animation_player)

func _play_imported_clip(requested: String, speed: float = 1.0) -> bool:
	var clip_name := _resolve_imported_clip(requested)
	if clip_name.is_empty():
		return false
	if current_clip != clip_name:
		imported_animation_player.play(clip_name, 0.18)
		current_clip = clip_name
	imported_animation_player.speed_scale = clampf(speed, 0.65, 1.5)
	_play_first_person_clip(requested, speed)
	return true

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
		var sign: float = -1.0 if side == "L" else 1.0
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
	if imported_model_active:
		if landed:
			landing_hold = 0.34
		landing_hold = maxf(0.0, landing_hold - delta)
		var requested := "HP_Idle"
		if not grounded:
			requested = "HP_Jump" if vertical_speed > 0.15 else "HP_Fall"
		elif landing_hold > 0.0:
			requested = "HP_Landing"
		elif moving:
			if crouching:
				requested = "HP_Sneak"
			elif move_input.y > 0.25:
				requested = "HP_Move_Backward"
			elif absf(move_input.x) > 0.45 and absf(move_input.y) < 0.4:
				requested = "HP_Strafe_Left" if move_input.x < 0.0 else "HP_Strafe_Right"
			elif sprinting:
				requested = "HP_Sprint"
			elif speed_ratio > 0.68:
				requested = "HP_Run"
			else:
				requested = "HP_Walk"
		var playback_speed := 1.0 if requested in ["HP_Idle", "HP_Landing"] else clampf(speed_ratio * 1.15, 0.8, 1.35)
		if not _play_imported_clip(requested, playback_speed):
			_play_imported_clip("HP_Idle")
		return

	phase += delta * (10.5 if sprinting else 7.2)
	var blend: float = clampf(speed_ratio, 0.0, 1.25) if moving else 0.0
	var crouch_amount: float = 1.0 if crouching else 0.0
	var air_amount: float = 1.0 if not grounded else 0.0
	var backward_amount: float = 1.0 if move_input.y > 0.25 else 0.0
	var lateral_amount: float = clampf(absf(move_input.x), 0.0, 1.0)
	var lateral_sign: float = signf(move_input.x)
	var stride: float = sin(phase) * 0.58 * blend * (1.0 - backward_amount * 1.65)
	if landed:
		landing_blend = 1.0
	landing_blend = move_toward(landing_blend, 0.0, delta * 3.8)
	var jump_pose: float = clampf(vertical_speed / 5.0, 0.0, 1.0)
	var fall_pose: float = clampf(-vertical_speed / 8.0, 0.0, 1.0) * air_amount
	var landing_pose: float = landing_blend

	for side in ["L", "R"]:
		var sign := -1.0 if side == "L" else 1.0
		var leg_swing: float = stride * sign
		var side_step: float = cos(phase) * lateral_amount * lateral_sign * 0.20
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
