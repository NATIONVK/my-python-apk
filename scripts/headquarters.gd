extends Node3D
## Underground headquarters module. The existing city remains the persistent outdoor world.

const CYAN := Color(0.08, 0.82, 1.0)
const BLUE := Color(0.025, 0.08, 0.18)
const PURPLE := Color(0.42, 0.12, 0.92)
const RED := Color(1.0, 0.08, 0.12)
const HQ_ORIGIN := Vector3(0.0, -18.0, 0.0)
const WORLD_RETURN := Vector3(0.0, 0.25, 24.0)

var player: CharacterBody3D
var hud_layer: CanvasLayer
var panel: PanelContainer
var panel_title: Label
var panel_body: Label
var status_label: Label
var nearest_id := ""
var active_loadout := "Standard"
var active_operation := "No operation selected"
var lighting_mode := "NORMAL"
var _stations: Array[Dictionary] = []
var _facility_buttons: VBoxContainer
var _world_entry_position := Vector3(0.0, 0.0, 18.0)

func _ready() -> void:
	_build_headquarters()
	_build_world_elevator_marker()
	_build_interface()

func register_player(value: CharacterBody3D) -> void:
	player = value

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and is_instance_valid(panel) and panel.visible:
		_close_panel()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	var best_id := ""
	var best_distance := 3.2
	for station in _stations:
		var distance := player.global_position.distance_to(station.position)
		if distance < best_distance:
			best_distance = distance
			best_id = station.id
	nearest_id = best_id
	if is_instance_valid(status_label):
		status_label.text = ("[E] " + _station_title(nearest_id)) if not nearest_id.is_empty() else "Explore the headquarters"
	if Input.is_action_just_pressed("interact") and not nearest_id.is_empty() and not panel.visible:
		_interact(nearest_id)

func _build_headquarters() -> void:
	# Main atrium and connected facility wings are below the city ground plane.
	_box(HQ_ORIGIN + Vector3(0, -0.35, 0), Vector3(54, 0.7, 42), Color(0.025, 0.035, 0.07), true)
	_box(HQ_ORIGIN + Vector3(0, 9.4, 0), Vector3(54, 0.6, 42), Color(0.018, 0.025, 0.052), true)
	_box(HQ_ORIGIN + Vector3(-27, 4.5, 0), Vector3(0.8, 9, 42), BLUE, true)
	_box(HQ_ORIGIN + Vector3(27, 4.5, 0), Vector3(0.8, 9, 42), BLUE, true)
	_box(HQ_ORIGIN + Vector3(0, 4.5, -21), Vector3(54, 9, 0.8), BLUE, true)
	# South wall is split around the main elevator entrance.
	_box(HQ_ORIGIN + Vector3(-20, 4.5, 21), Vector3(14, 9, 0.8), BLUE, true)
	_box(HQ_ORIGIN + Vector3(20, 4.5, 21), Vector3(14, 9, 0.8), BLUE, true)
	_box(HQ_ORIGIN + Vector3(0, 8.8, 21), Vector3(26, 0.4, 0.8), BLUE, true)

	# Main circulation spine and two side wings.
	_box(HQ_ORIGIN + Vector3(0, 0.06, 0), Vector3(5.5, 0.12, 35), Color(0.045, 0.075, 0.12), false)
	for x in [-24.0, 24.0]:
		_box(HQ_ORIGIN + Vector3(x, 4.2, 0), Vector3(0.16, 8.4, 36), CYAN, false, true)
	for z in [-16.0, -8.0, 0.0, 8.0, 16.0]:
		_box(HQ_ORIGIN + Vector3(0, 0.12, z), Vector3(48, 0.12, 0.12), PURPLE if int(z) % 2 == 0 else CYAN, false, true)

	_add_title(HQ_ORIGIN + Vector3(0, 7.2, -19.8), "HACKER PROTOCOL  //  COMMAND DECK", CYAN)
	_add_title(HQ_ORIGIN + Vector3(0, 5.8, 0), "HEADQUARTERS  //  OPERATIONS ONLINE", Color(0.55, 0.82, 1.0))

	_add_station("command", "COMMAND CENTER", "Mission preparation, campaign status and intelligence briefings.", Vector3(-16, -17.65, -12), CYAN)
	_add_station("map", "HOLOGRAPHIC MAP", "Select destinations in the existing 500m x 500m city district.", Vector3(16, -17.65, -12), PURPLE)
	_add_station("armory", "WEAPON ARMORY", "Review the current equipment loadout. Weapon assets are not yet connected.", Vector3(-16, -17.65, 0), Color(0.2, 0.55, 1.0))
	_add_station("garage", "VEHICLE GARAGE", "Vehicle bay interface. Vehicle spawning requires the vehicle system.", Vector3(16, -17.65, 0), Color(1.0, 0.52, 0.12))
	_add_station("hacking", "HACKING LAB", "Access the local terminal and a short interactive logic challenge.", Vector3(-16, -17.65, 12), CYAN)
	_add_station("training", "TRAINING ZONE", "Movement and control practice area.", Vector3(16, -17.65, 12), PURPLE)
	_add_station("world_exit", "CITY ELEVATOR", "Return to the existing open-world city without resetting the player.", Vector3(0, -17.65, 17), CYAN)

	# Consoles use simple low-cost meshes; their interaction logic is handled centrally.
	for station in _stations:
		_build_console(station.position, station.color)
	_add_light(HQ_ORIGIN + Vector3(0, 7.7, 0), CYAN, 2.0, 18.0)
	_add_light(HQ_ORIGIN + Vector3(-20, 6.8, -12), PURPLE, 1.2, 9.0)
	_add_light(HQ_ORIGIN + Vector3(20, 6.8, -12), CYAN, 1.2, 9.0)
	_add_light(HQ_ORIGIN + Vector3(-20, 6.8, 12), CYAN, 1.0, 9.0)
	_add_light(HQ_ORIGIN + Vector3(20, 6.8, 12), PURPLE, 1.0, 9.0)

func _add_station(id: String, title: String, description: String, position: Vector3, color: Color) -> void:
	_stations.append({"id": id, "title": title, "description": description, "position": position, "color": color})

func _build_console(pos: Vector3, color: Color) -> void:
	_box(pos + Vector3(0, 0.65, 0), Vector3(2.4, 1.3, 1.1), Color(0.035, 0.055, 0.095), true)
	_box(pos + Vector3(0, 1.55, -0.18), Vector3(2.15, 0.72, 0.12), Color(0.008, 0.025, 0.055), false)
	_box(pos + Vector3(0, 1.55, -0.105), Vector3(1.9, 0.5, 0.035), color, false, true)
	_box(pos + Vector3(0, 0.08, 0.65), Vector3(2.8, 0.08, 0.08), color, false, true)

func _build_world_elevator_marker() -> void:
	# A visible surface access point makes the underground HQ re-enterable.
	_box(_world_entry_position + Vector3(0, 0.08, 0), Vector3(5.5, 0.16, 5.5), Color(0.025, 0.045, 0.09), false)
	_box(_world_entry_position + Vector3(0, 2.6, -2.5), Vector3(5.5, 5.2, 0.25), Color(0.025, 0.05, 0.1), false)
	_box(_world_entry_position + Vector3(0, 5.25, -2.5), Vector3(5.5, 0.12, 0.3), CYAN, false, true)
	_add_title(_world_entry_position + Vector3(0, 4.3, -2.25), "HQ ELEVATOR  //  ENTER", CYAN)
	_add_station("world_entry", "HEADQUARTERS ELEVATOR", "Enter the underground headquarters.", Vector3(0, 0.0, 22.0), CYAN)

func _build_interface() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 20
	add_child(hud_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)

	status_label = Label.new()
	status_label.position = Vector2(18, 82)
	status_label.add_theme_color_override("font_color", CYAN)
	status_label.add_theme_font_size_override("font_size", 17)
	root.add_child(status_label)

	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-230, -190)
	panel.size = Vector2(460, 380)
	panel.visible = false
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)
	panel_title = Label.new()
	panel_title.add_theme_font_size_override("font_size", 24)
	panel_title.add_theme_color_override("font_color", CYAN)
	layout.add_child(panel_title)
	panel_body = Label.new()
	panel_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_body.custom_minimum_size = Vector2(420, 130)
	panel_body.add_theme_color_override("font_color", Color(0.82, 0.88, 1.0))
	layout.add_child(panel_body)
	_facility_buttons = VBoxContainer.new()
	layout.add_child(_facility_buttons)
	var close_button := Button.new()
	close_button.text = "CLOSE  [ESC]"
	close_button.custom_minimum_size = Vector2(0, 46)
	close_button.pressed.connect(_close_panel)
	layout.add_child(close_button)

func _interact(id: String) -> void:
	if id == "world_exit":
		_move_player(WORLD_RETURN)
		return
	if id == "world_entry":
		_move_player(HQ_ORIGIN + Vector3(0, 0.2, 8))
		return
	var station: Dictionary = {}
	for item in _stations:
		if item.id == id:
			station = item
			break
	if station.is_empty():
		return
	_open_panel(station)

func _open_panel(station: Dictionary) -> void:
	panel_title.text = str(station.title)
	panel_body.text = str(station.description)
	for child in _facility_buttons.get_children():
		child.queue_free()
	match str(station.id):
		"command":
			_add_panel_action("Operation: Blackout Protocol", "mission_blackout")
			_add_panel_action("Operation: Ghost Signal", "mission_ghost")
			_add_panel_action("Review campaign status", "campaign")
		"map":
			_add_panel_action("Central Plaza", "map_center")
			_add_panel_action("Hacker Base District", "map_base")
			_add_panel_action("Central Cyber Park", "map_park")
			_add_panel_action("Metro 01", "map_metro")
		"armory":
			_add_panel_action("Equip Standard Loadout", "loadout_standard")
			_add_panel_action("Equip Recon Loadout", "loadout_recon")
			_add_panel_action("Equip Heavy Loadout", "loadout_heavy")
		"garage":
			_add_panel_action("Vehicle system status", "garage_status")
		"hacking":
			_add_panel_action("Start terminal logic challenge", "hack_start")
		"training":
			_add_panel_action("Movement training briefing", "training_brief")
			_add_panel_action("Camera controls briefing", "camera_brief")
	panel.visible = true
	if is_instance_valid(player):
		player.set_physics_process(false)

func _add_panel_action(caption: String, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 42)
	button.pressed.connect(_on_panel_action.bind(action))
	_facility_buttons.add_child(button)

func _on_panel_action(action: String) -> void:
	match action:
		"mission_blackout":
			active_operation = "Blackout Protocol"
			panel_body.text = "Operation prepared: Blackout Protocol. Mission execution and objectives remain a future gameplay integration."
		"mission_ghost":
			active_operation = "Ghost Signal"
			panel_body.text = "Operation prepared: Ghost Signal. Mission execution and objectives remain a future gameplay integration."
		"campaign":
			panel_body.text = "Campaign status: prototype hub. Active operation: " + active_operation
		"map_center":
			_move_player(Vector3(0, 0.25, 24))
		"map_base":
			_move_player(Vector3(-150, 0.25, -130))
		"map_park":
			_move_player(Vector3(50, 0.25, 50))
		"map_metro":
			_move_player(Vector3(-17, 0.25, -35))
		"loadout_standard":
			active_loadout = "Standard"
			panel_body.text = "Selected loadout: Standard. Weapon meshes and combat inventory are not yet connected."
		"loadout_recon":
			active_loadout = "Recon"
			panel_body.text = "Selected loadout: Recon. Weapon meshes and combat inventory are not yet connected."
		"loadout_heavy":
			active_loadout = "Heavy"
			panel_body.text = "Selected loadout: Heavy. Weapon meshes and combat inventory are not yet connected."
		"garage_status":
			panel_body.text = "Vehicle garage interface is available. No vehicle spawning is exposed by the current project yet."
		"hack_start":
			panel_body.text = "LOGIC CHALLENGE: choose the next number in the sequence 2, 4, 8, 16, __. Correct answer: 32. This is a local tutorial challenge, not a network intrusion simulator."
			_add_panel_action("Submit answer: 32", "hack_correct")
			_add_panel_action("Submit answer: 24", "hack_wrong")
		"hack_correct":
			panel_body.text = "ACCESS GRANTED. Tutorial challenge completed."
		"hack_wrong":
			panel_body.text = "ACCESS DENIED. Hint: each number is multiplied by two."
		"training_brief":
			panel_body.text = "Training: use the left movement controls, drag the right side to look, hold RUN to sprint and use JUMP where supported."
		"camera_brief":
			panel_body.text = "Camera: use CAM or the V key to switch first-person and third-person views. Drag on the right side of the screen to rotate the view."
	if action.begins_with("map_"):
		_close_panel()

func _close_panel() -> void:
	if is_instance_valid(panel):
		panel.visible = false
	if is_instance_valid(player):
		player.set_physics_process(true)

func _move_player(destination: Vector3) -> void:
	if is_instance_valid(player):
		player.global_position = destination
		player.velocity = Vector3.ZERO
	_close_panel()

func _station_title(id: String) -> String:
	for station in _stations:
		if station.id == id:
			return str(station.title)
	return ""

func _add_title(pos: Vector3, value: String, color: Color) -> void:
	var label := Label3D.new()
	label.text = value
	label.font_size = 34
	label.pixel_size = 0.012
	label.modulate = color
	label.position = pos
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func _add_light(pos: Vector3, color: Color, energy: float, radius: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = radius
	light.shadow_enabled = false
	add_child(light)

func _box(pos: Vector3, size: Vector3, color: Color, solid: bool, glowing: bool = false) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.48
	material.roughness = 0.42
	if glowing:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.25
	mesh_instance.material_override = material
	mesh_instance.position = pos
	add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.position = pos
		body.add_child(collision)
		add_child(body)
