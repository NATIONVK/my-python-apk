extends Control
## Reusable multi-touch virtual joystick. Emits a normalized vector in [-1, 1].

signal value_changed(value: Vector2)

@export_range(0.0, 0.45, 0.01) var dead_zone: float = 0.14
@export var camera_mode: bool = false
@export_range(104.0, 190.0, 2.0) var joystick_size: float = 148.0

var _touch_index: int = -1
var _value := Vector2.ZERO
var _knob_offset := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(joystick_size, joystick_size)
	size = custom_minimum_size
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_update_value(event.position)
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_release_touch()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_value(event.position)
		accept_event()

func _update_value(screen_position: Vector2) -> void:
	var center := size * 0.5
	var local_position: Vector2 = get_global_transform_with_canvas().affine_inverse() * screen_position
	var radius := minf(size.x, size.y) * 0.42
	var offset := local_position - center
	if offset.length() > radius:
		offset = offset.normalized() * radius
	_knob_offset = offset
	var raw := offset / maxf(radius, 1.0)
	var strength := raw.length()
	if strength <= dead_zone:
		_value = Vector2.ZERO
	else:
		var adjusted_strength := (strength - dead_zone) / (1.0 - dead_zone)
		_value = raw.normalized() * clampf(adjusted_strength, 0.0, 1.0)
	value_changed.emit(_value)
	queue_redraw()

func _release_touch() -> void:
	_touch_index = -1
	_value = Vector2.ZERO
	_knob_offset = Vector2.ZERO
	value_changed.emit(_value)
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_release_touch()

func _exit_tree() -> void:
	if _touch_index != -1:
		_release_touch()

func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.42
	draw_circle(center, radius, Color(0.015, 0.035, 0.075, 0.54))
	draw_arc(center, radius, 0.0, TAU, 64, Color(0.12, 0.82, 1.0, 0.72), 2.0, true)
	draw_arc(center, radius * dead_zone, 0.0, TAU, 48, Color(0.65, 0.78, 0.92, 0.24), 1.0, true)
	draw_circle(center + _knob_offset, radius * 0.34, Color(0.08, 0.72, 0.96, 0.72))
	draw_arc(center + _knob_offset, radius * 0.34, 0.0, TAU, 48, Color(0.72, 0.96, 1.0, 0.92), 2.0, true)
