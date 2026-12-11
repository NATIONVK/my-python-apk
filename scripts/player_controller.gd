extends CharacterBody3D

@export var walk_speed: float = 5.5
@export var sprint_speed: float = 8.5
@export var crouch_speed: float = 2.4
@export var jump_velocity: float = 5.0
@export var mouse_sensitivity: float = 0.0025
@export var touch_sensitivity: float = 0.004
@export var camera_joystick_sensitivity: float = 2.4
@export var standing_capsule_height: float = 1.8
@export var crouched_capsule_height: float = 1.15

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pivot: Node3D
var camera: Camera3D
var character_visual: Node3D
var collision_shape: CollisionShape3D
var first_person := false
var is_crouching := false
var was_grounded := true
var first_person_arms: Node3D
var _camera_stick := Vector2.ZERO

func _ready() -> void:
	camera_pivot = $CameraPivot
	camera = $CameraPivot/Camera3D
	character_visual = $CharacterVisual
	collision_shape = $CollisionShape3D
	if character_visual.has_method("create_first_person_arms"):
		first_person_arms = character_visual.call("create_first_person_arms") as Node3D
		if first_person_arms:
			camera.add_child(first_person_arms)
			first_person_arms.position = Vector3(0.0, -1.42, -0.34)
			first_person_arms.visible = false
			_set_viewmodel_shadow(first_person_arms)
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(48.0)
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative, mouse_sensitivity)
	elif event is InputEventScreenDrag:
		var screen_width := get_viewport().get_visible_rect().size.x
		if event.position.x > screen_width * 0.38:
			_rotate_view(event.relative, touch_sensitivity)

	if event.is_action_pressed("toggle_camera"):
		toggle_camera()
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _rotate_view(relative: Vector2, sensitivity: float) -> void:
	rotate_y(-relative.x * sensitivity)
	camera_pivot.rotate_x(-relative.y * sensitivity)
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-65), deg_to_rad(65))

func set_camera_stick(value: Vector2) -> void:
	_camera_stick = value.clamp(Vector2(-1.0, -1.0), Vector2(1.0, 1.0))

func _process(delta: float) -> void:
	if _camera_stick.length_squared() > 0.0025:
		_rotate_view(_camera_stick, camera_joystick_sensitivity * delta)

func _physics_process(delta: float) -> void:
	var grounded_before := is_on_floor()
	is_crouching = Input.is_action_pressed("crouch")
	var capsule := collision_shape.shape as CapsuleShape3D
	var target_height := crouched_capsule_height if is_crouching else standing_capsule_height
	capsule.height = move_toward(capsule.height, target_height, 4.5 * delta)
	collision_shape.position.y = capsule.height * 0.5
	camera_pivot.position.y = lerpf(camera_pivot.position.y, 1.05 if is_crouching else (1.62 if first_person else 1.55), 8.0 * delta)

	if not grounded_before:
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and grounded_before and not is_crouching:
		velocity.y = jump_velocity

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var camera_forward := -global_transform.basis.z
	var camera_right := global_transform.basis.x
	var direction := (camera_right * input_vector.x + camera_forward * -input_vector.y).normalized()
	var sprinting := Input.is_action_pressed("sprint") and not is_crouching
	var speed := crouch_speed if is_crouching else (sprint_speed if sprinting else walk_speed)
	if direction.length_squared() > 0.001:
		velocity.x = move_toward(velocity.x, direction.x * speed, 22.0 * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, 22.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * 7.0 * delta)

	move_and_slide()
	var grounded_after := is_on_floor()
	var planar_speed := Vector2(velocity.x, velocity.z).length()
	var landed := not was_grounded and grounded_after
	if character_visual.has_method("animate_locomotion"):
		character_visual.call("animate_locomotion", planar_speed / sprint_speed, planar_speed > 0.15, sprinting, delta, velocity.y, grounded_after, is_crouching, input_vector, landed)
	was_grounded = grounded_after

func _set_viewmodel_shadow(node: Node) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_set_viewmodel_shadow(child)

func toggle_camera() -> void:
	first_person = not first_person
	camera.position = Vector3(0, 0, 0.08) if first_person else Vector3(0, 0, 4.5)
	camera_pivot.position.y = 1.62 if first_person else 1.55
	if character_visual.has_method("set_first_person"):
		character_visual.call("set_first_person", first_person)
	else:
		character_visual.visible = not first_person
