extends CanvasLayer

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var title := Label.new()
	title.text = "HACKER PROTOCOL  //  SECTOR 01: NEON DISTRICT"
	title.position = Vector2(18, 16)
	title.add_theme_color_override("font_color", Color(0.25, 0.9, 1.0))
	title.add_theme_font_size_override("font_size", 18)
	root.add_child(title)
	var hint := Label.new()
	hint.text = "WASD: Move   SHIFT: Sprint   SPACE: Jump   V: Camera"
	hint.position = Vector2(18, 44)
	hint.add_theme_color_override("font_color", Color(0.78, 0.82, 0.95))
	hint.add_theme_font_size_override("font_size", 14)
	root.add_child(hint)
	_add_action_button(root, "↑", Vector2(100, -176), "move_forward")
	_add_action_button(root, "↓", Vector2(100, -88), "move_backward")
	_add_action_button(root, "←", Vector2(12, -88), "move_left")
	_add_action_button(root, "→", Vector2(188, -88), "move_right")
	_add_action_button(root, "JUMP", Vector2(-210, -104), "jump")
	_add_action_button(root, "RUN", Vector2(-210, -192), "sprint")
	var camera_button := Button.new()
	camera_button.text = "CAM"
	camera_button.position = Vector2(-112, 18)
	camera_button.size = Vector2(88, 48)
	camera_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	camera_button.pressed.connect(_toggle_camera)
	root.add_child(camera_button)

func _add_action_button(parent: Control, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(76, 76)
	button.position = offset
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT if offset.x >= 0 else Control.PRESET_BOTTOM_RIGHT)
	button.button_down.connect(_press_action.bind(action))
	button.button_up.connect(_release_action.bind(action))
	parent.add_child(button)

func _press_action(action: String) -> void:
	Input.action_press(action)

func _release_action(action: String) -> void:
	Input.action_release(action)

func _toggle_camera() -> void:
	var player := get_parent().get_node_or_null("Player")
	if player and player.has_method("toggle_camera"):
		player.toggle_camera()
