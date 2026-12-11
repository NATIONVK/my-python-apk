extends CanvasLayer

var _ui_scale := 1.0

func _ready() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	_ui_scale = clampf(minf(viewport_size.x / 1280.0, viewport_size.y / 720.0), 0.82, 1.15)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_add_hud_backplate(root)

	var title := Label.new()
	title.text = "HACKER PROTOCOL  //  SECTOR 01: NEON DISTRICT"
	title.position = Vector2(24, 17) * _ui_scale
	title.add_theme_color_override("font_color", Color(0.25, 0.9, 1.0))
	title.add_theme_font_size_override("font_size", int(18 * _ui_scale))
	root.add_child(title)

	var hint := Label.new()
	hint.text = "WASD: Move   SHIFT: Sprint   SPACE: Jump   CTRL: Crouch   V: Camera   MOUSE: Look"
	hint.position = Vector2(24, 45) * _ui_scale
	hint.add_theme_color_override("font_color", Color(0.78, 0.82, 0.95))
	hint.add_theme_font_size_override("font_size", int(14 * _ui_scale))
	root.add_child(hint)

	var touch_hint := Label.new()
	touch_hint.text = "LEFT: MOVE                         RIGHT: LOOK"
	touch_hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	touch_hint.position = Vector2(0, -30 * _ui_scale)
	touch_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	touch_hint.add_theme_color_override("font_color", Color(0.25, 0.9, 1.0, 0.75))
	touch_hint.add_theme_font_size_override("font_size", int(13 * _ui_scale))
	root.add_child(touch_hint)

	var mobile_controls := OS.has_feature("mobile")
	_add_action_button(root, "↑", Vector2(100, -176), "move_forward", mobile_controls)
	_add_action_button(root, "↓", Vector2(100, -88), "move_backward", mobile_controls)
	_add_action_button(root, "←", Vector2(12, -88), "move_left", mobile_controls)
	_add_action_button(root, "→", Vector2(188, -88), "move_right", mobile_controls)
	_add_action_button(root, "JUMP", Vector2(-210, -104), "jump", mobile_controls)
	_add_action_button(root, "RUN", Vector2(-210, -192), "sprint", mobile_controls)
	_add_action_button(root, "CROUCH", Vector2(-210, -280), "crouch", mobile_controls)

	var camera_button := Button.new()
	camera_button.text = "CAM"
	camera_button.size = Vector2(88, 48) * _ui_scale
	camera_button.custom_minimum_size = camera_button.size
	_style_button(camera_button, Color(0.12, 0.78, 1.0))
	camera_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	camera_button.position = Vector2(-112, -66)
	camera_button.visible = mobile_controls
	camera_button.pressed.connect(_toggle_camera)
	root.add_child(camera_button)

func _add_hud_backplate(parent: Control) -> void:
	var panel := Panel.new()
	panel.position = Vector2(12, 10) * _ui_scale
	panel.size = Vector2(660, 76) * _ui_scale
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.025, 0.055, 0.88)
	style.border_color = Color(0.12, 0.72, 0.92, 0.62)
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.28)
	style.shadow_size = 8
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)

func _style_button(button: Button, accent: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.015, 0.035, 0.075, 0.88)
	normal.border_color = accent.darkened(0.18)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(12)
	normal.shadow_color = Color(0.0, 0.0, 0.0, 0.32)
	normal.shadow_size = 5
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.035, 0.095, 0.14, 0.96)
	hover.border_color = accent
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.04, 0.18, 0.24, 0.98)
	pressed.border_color = accent.lightened(0.12)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color(0.82, 0.94, 1.0))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_font_size_override("font_size", int(14 * _ui_scale))

func _add_action_button(parent: Control, caption: String, offset: Vector2, action: String, visible_on_mobile: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(76, 76) * _ui_scale
	button.custom_minimum_size = button.size
	_style_button(button, Color(0.12, 0.78, 1.0))
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT if offset.x >= 0 else Control.PRESET_BOTTOM_RIGHT)
	button.position = offset * _ui_scale
	button.visible = visible_on_mobile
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
