extends CanvasLayer

const VIRTUAL_JOYSTICK_SCRIPT := preload("res://scripts/virtual_joystick.gd")

var _world_status: Label
var _dynamic_world: Node
var _status_refresh := 0.0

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
	hint.text = "WASD: Move   SHIFT: Sprint   SPACE: Jump   CTRL: Crouch   V: Camera   MOUSE: Look"
	hint.position = Vector2(18, 44)
	hint.add_theme_color_override("font_color", Color(0.78, 0.82, 0.95))
	hint.add_theme_font_size_override("font_size", 14)
	root.add_child(hint)

	var touch_hint := Label.new()
	touch_hint.text = "LEFT: MOVE                         RIGHT: LOOK"
	touch_hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	touch_hint.position = Vector2(0, -30)
	touch_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	touch_hint.add_theme_color_override("font_color", Color(0.25, 0.9, 1.0, 0.75))
	touch_hint.add_theme_font_size_override("font_size", 13)
	root.add_child(touch_hint)

	_world_status = Label.new()
	_world_status.name = "WorldStatus"
	_world_status.text = "WORLD  --:--  |  INITIALIZING"
	_world_status.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_world_status.position = Vector2(-300, 22)
	_world_status.size = Vector2(280, 52)
	_world_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_world_status.add_theme_color_override("font_color", Color(0.45, 0.94, 1.0))
	_world_status.add_theme_font_size_override("font_size", 15)
	root.add_child(_world_status)
	_dynamic_world = get_parent().get_node_or_null("DynamicWorld")
	var mobile_controls := OS.has_feature("mobile")
	if mobile_controls:
		_add_virtual_joystick(root, false)
		_add_virtual_joystick(root, true)
	_add_action_button(root, "JUMP", Vector2(-94, 88), "jump", mobile_controls, Control.PRESET_TOP_RIGHT)
	_add_action_button(root, "RUN", Vector2(-94, 174), "sprint", mobile_controls, Control.PRESET_TOP_RIGHT)
	_add_action_button(root, "CROUCH", Vector2(-94, 260), "crouch", mobile_controls, Control.PRESET_TOP_RIGHT)
	_add_action_button(root, "USE", Vector2(-94, 346), "interact", mobile_controls, Control.PRESET_TOP_RIGHT)

	var camera_button := Button.new()
	camera_button.text = "CAM"
	camera_button.size = Vector2(88, 48)
	camera_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	camera_button.position = Vector2(-112, -66)
	camera_button.visible = mobile_controls
	camera_button.pressed.connect(_toggle_camera)
	root.add_child(camera_button)

func _add_virtual_joystick(parent: Control, camera_mode: bool) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var joystick_size := clampf(minf(viewport_size.x, viewport_size.y) * 0.22, 120.0, 168.0)
	var joystick := Control.new()
	joystick.name = "CameraJoystick" if camera_mode else "MovementJoystick"
	joystick.set_script(VIRTUAL_JOYSTICK_SCRIPT)
	joystick.set("camera_mode", camera_mode)
	joystick.set("joystick_size", joystick_size)
	joystick.custom_minimum_size = Vector2(joystick_size, joystick_size)
	joystick.size = Vector2(joystick_size, joystick_size)
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if camera_mode else Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(-joystick_size - 22.0, -joystick_size - 24.0) if camera_mode else Vector2(22.0, -joystick_size - 24.0)
	if camera_mode:
		joystick.connect("value_changed", _on_camera_joystick_changed)
	else:
		joystick.connect("value_changed", _on_movement_joystick_changed)
	parent.add_child(joystick)

func _on_movement_joystick_changed(value: Vector2) -> void:
	_set_action_strength("move_left", maxf(-value.x, 0.0))
	_set_action_strength("move_right", maxf(value.x, 0.0))
	_set_action_strength("move_forward", maxf(-value.y, 0.0))
	_set_action_strength("move_backward", maxf(value.y, 0.0))

func _on_camera_joystick_changed(value: Vector2) -> void:
	var player := get_parent().get_node_or_null("Player")
	if player and player.has_method("set_camera_stick"):
		player.call("set_camera_stick", value)

func _set_action_strength(action: String, strength: float) -> void:
	if strength > 0.001:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)

func _add_action_button(parent: Control, caption: String, offset: Vector2, action: String, visible_on_mobile: bool, anchor: int = Control.PRESET_BOTTOM_RIGHT) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(72, 72)
	button.custom_minimum_size = Vector2(72, 72)
	button.set_anchors_preset(anchor)
	button.position = offset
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

func _process(delta: float) -> void:
	_status_refresh -= delta
	if _status_refresh > 0.0 or not is_instance_valid(_world_status):
		return
	_status_refresh = 0.5
	if is_instance_valid(_dynamic_world):
		var clock: String = _dynamic_world.call("get_clock_text")
		var period: String = _dynamic_world.call("get_period_name")
		var weather: String = str(_dynamic_world.get("weather"))
		_world_status.text = "WORLD  %s  |  %s\n%s" % [clock, period.to_upper(), weather.to_upper()]
	else:
		_world_status.text = "WORLD  --:--  |  STATUS UNAVAILABLE"
