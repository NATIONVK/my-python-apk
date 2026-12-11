extends CharacterBody3D
## Lightweight collision-aware HQ personnel patrol controller.

@export var patrol_points: Array[Vector3] = []
@export var move_speed: float = 1.15
@export var turn_speed: float = 5.0

var _target_index := 0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _visual_root: Node3D
var _idle_phase := 0.0
var _stuck_time := 0.0

func _ready() -> void:
	floor_snap_length = 0.25
	_visual_root = get_node_or_null("VisualRoot") as Node3D
	if patrol_points.size() > 1:
		global_position = patrol_points[0]

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0
	if patrol_points.size() < 2:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
		move_and_slide()
		return
	var target := patrol_points[_target_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() < 0.65:
		_target_index = (_target_index + 1) % patrol_points.size()
		_stuck_time = 0.0
		offset = patrol_points[_target_index] - global_position
		offset.y = 0.0
	var direction := offset.normalized()
	velocity.x = move_toward(velocity.x, direction.x * move_speed, 5.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * move_speed, 5.0 * delta)
	if direction.length_squared() > 0.01:
		var desired_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, desired_yaw, turn_speed * delta)
	move_and_slide()
	if get_slide_collision_count() > 0:
		_stuck_time += delta
		if _stuck_time > 1.0:
			_target_index = (_target_index + 1) % patrol_points.size()
			_stuck_time = 0.0
	else:
		_stuck_time = 0.0

func _process(_delta: float) -> void:
	if is_instance_valid(_visual_root):
		_idle_phase += _delta * (2.0 if Vector2(velocity.x, velocity.z).length() < 0.1 else 7.0)
		_visual_root.position.y = 0.025 * sin(_idle_phase)
