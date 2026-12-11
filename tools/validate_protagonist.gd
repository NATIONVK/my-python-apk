extends SceneTree

const MODEL_PATH := "res://assets/characters/protagonist/generated/HP_Protagonist_LOD0.glb"

func _initialize() -> void:
	call_deferred("_validate")

func _validate() -> void:
	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		push_error("Protagonist GLB did not import as a PackedScene: " + MODEL_PATH)
		quit(1)
		return

	var instance := packed.instantiate()
	var mesh_count := 0
	var null_mesh_count := 0
	var animation_player: AnimationPlayer
	var stack: Array[Node] = [instance]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is MeshInstance3D:
			mesh_count += 1
			if (node as MeshInstance3D).mesh == null:
				null_mesh_count += 1
		if node is AnimationPlayer:
			animation_player = node as AnimationPlayer
		for child in node.get_children():
			stack.append(child)

	var animation_names: PackedStringArray = []
	if animation_player:
		animation_names = animation_player.get_animation_list()
	print("PROTAGONIST_IMPORT mesh_nodes=", mesh_count,
		" null_meshes=", null_mesh_count,
		" animations=", animation_names.size(),
		" clips=", animation_names)

	if mesh_count < 1 or null_mesh_count > 0 or animation_player == null or animation_names.size() < 10:
		push_error("Protagonist import validation failed.")
		quit(1)
		return
	print("Protagonist GLB import validation passed (resource-level, no renderer attachment).")
	instance.free()
	quit(0)
