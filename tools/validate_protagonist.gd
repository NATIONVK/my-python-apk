extends SceneTree

const MODEL_PATHS := [
	"res://assets/characters/protagonist/generated/HP_Protagonist_LOD0.glb",
	"res://assets/characters/protagonist/generated/HP_Protagonist_LOD1.glb",
	"res://assets/characters/protagonist/generated/HP_Protagonist_LOD2.glb",
	"res://assets/characters/protagonist/generated/HP_Protagonist_FP_Arms.glb"
]

func _initialize() -> void:
	call_deferred("_validate")

func _inspect_model(model_path: String) -> bool:
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_error("Protagonist GLB did not import as a PackedScene: " + model_path)
		return false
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
	print("PROTAGONIST_IMPORT path=", model_path,
		" mesh_nodes=", mesh_count,
		" null_meshes=", null_mesh_count,
		" animations=", animation_names.size())
	var valid := mesh_count > 0 and null_mesh_count == 0 and animation_player != null and animation_names.size() >= 10
	instance.free()
	return valid

func _validate() -> void:
	for model_path in MODEL_PATHS:
		if not _inspect_model(model_path):
			push_error("Protagonist asset validation failed: " + model_path)
			quit(1)
			return
	print("All protagonist GLB variants and first-person arms passed resource-level validation.")
	quit(0)
