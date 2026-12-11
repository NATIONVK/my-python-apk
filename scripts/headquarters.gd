extends Node3D
## Underground headquarters module. The existing city remains the persistent outdoor world.

const CYAN := Color(0.08, 0.82, 1.0)
const BLUE := Color(0.025, 0.08, 0.18)
const PURPLE := Color(0.42, 0.12, 0.92)
const RED := Color(1.0, 0.08, 0.12)
const NPC_SCRIPT := preload("res://scripts/hq_npc.gd")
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
var _npc_nodes: Dictionary = {}
var _hq_lights: Array[Dictionary] = []
var _emissive_materials: Array[Dictionary] = []
var _facility_buttons: VBoxContainer
var _world_entry_position := Vector3(0.0, 0.0, 18.0)
var _elevator_doors: Array[Dictionary] = []

func _ready() -> void:
	_build_headquarters()
	_build_world_elevator_marker()
	_build_elevator_doors()
	_build_interface()

func register_player(value: CharacterBody3D) -> void:
	player = value

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and is_instance_valid(panel) and panel.visible:
		_close_panel()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	_update_elevator_doors()
	var best_id := ""
	var best_distance := 3.2
	for station in _stations:
		var target_position: Vector3 = station.position
		if _npc_nodes.has(station.id) and is_instance_valid(_npc_nodes[station.id]):
			target_position = _npc_nodes[station.id].global_position
		var distance := player.global_position.distance_to(target_position)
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
	_build_npcs()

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


func _build_elevator_doors() -> void:
	# Paired sliding doors at the underground exit and the city re-entry marker.
	_create_sliding_door(Vector3(0.0, -15.65, 20.55), "HQ EXIT DOOR")
	_create_sliding_door(Vector3(0.0, 2.225, 22.0), "SURFACE ENTRY DOOR")

func _create_sliding_door(center: Vector3, door_name: String) -> void:
	var door_root := Node3D.new()
	door_root.name = door_name.replace(" ", "_")
	door_root.position = center
	add_child(door_root)

	var left := _create_door_leaf("LeftLeaf")
	left.position = Vector3(-1.18, 0.0, 0.0)
	door_root.add_child(left)

	var right := _create_door_leaf("RightLeaf")
	right.position = Vector3(1.18, 0.0, 0.0)
	door_root.add_child(right)

	var header := MeshInstance3D.new()
	var header_mesh := BoxMesh.new()
	header_mesh.size = Vector3(5.2, 0.24, 0.55)
	header.mesh = header_mesh
	header.position = Vector3(0.0, 2.35, 0.0)
	var header_material := _npc_material(CYAN, true)
	header.material_override = header_material
	door_root.add_child(header)

	_elevator_doors.append({
		"root": door_root,
		"left": left,
		"right": right,
		"closed": true,
		"tween": null,
		"header_material": header_material
	})

func _create_door_leaf(leaf_name: String) -> AnimatableBody3D:
	var leaf := AnimatableBody3D.new()
	leaf.name = leaf_name
	leaf.sync_to_physics = true

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.36, 4.45, 0.28)
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.035, 0.075, 0.13)
	material.metallic = 0.72
	material.roughness = 0.28
	material.emission_enabled = true
	material.emission = CYAN
	material.emission_energy_multiplier = 0.22
	mesh_instance.material_override = material
	leaf.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.36, 4.45, 0.28)
	collision.shape = shape
	leaf.add_child(collision)
	return leaf

func _update_elevator_doors() -> void:
	var hq_distance := player.global_position.distance_to(Vector3(0.0, -17.8, 17.0))
	var surface_distance := player.global_position.distance_to(Vector3(0.0, 0.0, 22.0))
	_set_elevator_door_open(0, hq_distance < 5.2)
	_set_elevator_door_open(1, surface_distance < 5.2)

func _set_elevator_door_open(index: int, should_open: bool) -> void:
	if index < 0 or index >= _elevator_doors.size():
		return
	var door: Dictionary = _elevator_doors[index]
	if (not bool(door.closed)) == should_open:
		return

	var active_tween: Tween = door.tween
	if active_tween != null and active_tween.is_running():
		active_tween.kill()

	var left := door.left as AnimatableBody3D
	var right := door.right as AnimatableBody3D
	if not is_instance_valid(left) or not is_instance_valid(right):
		return

	var tween := create_tween()
	tween.set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	var slide := 2.72 if should_open else 1.18
	var left_target := -slide
	var right_target := slide
	tween.tween_property(left, "position:x", left_target, 0.42)
	tween.tween_property(right, "position:x", right_target, 0.42)
	var header_material := door.header_material as StandardMaterial3D
	if is_instance_valid(header_material):
		header_material.emission = Color(0.1, 1.0, 0.38) if should_open else CYAN
	door.closed = not should_open
	door.tween = tween
	_elevator_doors[index] = door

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
	if id.begins_with("npc_"):
		_open_npc_dialogue(id)
		return
	var station: Dictionary = {}
	for item in _stations:
		if item.id == id:
			station = item
			break
	if station.is_empty():
		return
	_open_panel(station)

func _build_npcs() -> void:
	_spawn_npc("SECURITY OFFICER", Vector3(-5.0, -17.8, 5.0), [
		Vector3(-5.0, -17.8, 5.0), Vector3(5.0, -17.8, 5.0),
		Vector3(5.0, -17.8, 13.0), Vector3(-5.0, -17.8, 13.0)
	], Color(0.22, 0.42, 0.72), "npc_security")
	_spawn_npc("MISSION COORDINATOR", Vector3(-20.0, -17.8, -7.0), [Vector3(-20.0, -17.8, -7.0)], Color(0.12, 0.68, 0.78), "npc_coordinator")
	_spawn_npc("SYSTEMS ENGINEER", Vector3(20.0, -17.8, 5.0), [Vector3(20.0, -17.8, 5.0)], Color(0.82, 0.42, 0.16), "npc_engineer")
	_spawn_npc("NETWORK OPERATOR", Vector3(-20.0, -17.8, 15.0), [Vector3(-20.0, -17.8, 15.0)], Color(0.42, 0.3, 0.82), "npc_operator")

func _spawn_npc(label: String, start: Vector3, patrol: Array[Vector3], uniform_color: Color, station_id: String) -> void:
	var npc := CharacterBody3D.new()
	npc.name = label.replace(" ", "")
	npc.set_script(NPC_SCRIPT)
	npc.set("patrol_points", patrol)
	npc.set("move_speed", 1.05 if station_id == "npc_security" else 0.0)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	npc.add_child(collision)
	var visual := Node3D.new()
	visual.name = "VisualRoot"
	npc.add_child(visual)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.32
	body_mesh.height = 1.35
	body.mesh = body_mesh
	body.position.y = 0.98
	body.material_override = _npc_material(uniform_color)
	visual.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position.y = 1.82
	head.material_override = _npc_material(Color(0.55, 0.39, 0.3))
	visual.add_child(head)
	var visor := MeshInstance3D.new()
	var visor_mesh := BoxMesh.new()
	visor_mesh.size = Vector3(0.34, 0.09, 0.12)
	visor.mesh = visor_mesh
	visor.position = Vector3(0, 1.86, -0.19)
	visor.material_override = _npc_material(CYAN, true)
	visual.add_child(visor)
	npc.position = start
	add_child(npc)
	_npc_nodes[station_id] = npc
	_add_station(station_id, label, _npc_description(station_id), start, uniform_color)

func _npc_material(color: Color, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.68
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.8
	return material

func _npc_description(id: String) -> String:
	match id:
		"npc_security":
			return "Security patrol. The officer monitors the elevator corridor and can explain headquarters access protocols."
		"npc_coordinator":
			return "Mission coordinator. Ask about operation readiness and current intelligence."
		"npc_engineer":
			return "Systems engineer. Ask about vehicle bay maintenance and facility power."
		"npc_operator":
			return "Network operator. Ask about terminal access and cyber operations."
	return "Headquarters personnel."

func _open_npc_dialogue(id: String) -> void:
	var station := {}
	for item in _stations:
		if item.id == id:
			station = item
			break
	if station.is_empty():
		return
	_open_panel(station)
	match id:
		"npc_security":
			panel_body.text = "OFFICER: Elevator access is restricted during active alerts. Keep your mission credentials ready."
		"npc_coordinator":
			panel_body.text = "COORDINATOR: Review the Command Center briefings before deploying. Current operation: " + active_operation
		"npc_engineer":
			panel_body.text = "ENGINEER: The vehicle bay interface is online, but vehicle deployment hardware is not connected yet."
		"npc_operator":
			panel_body.text = "OPERATOR: Training terminals are available. Complete the local logic exercise before attempting advanced simulations."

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
			_add_panel_action("Emergency red lighting", "lighting_emergency")
			_add_panel_action("Low-power lighting", "lighting_low")
			_add_panel_action("Restore normal lighting", "lighting_normal")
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
		"lighting_emergency":
			_apply_lighting_mode("EMERGENCY")
			panel_body.text = "Emergency lighting enabled. Headquarters interior is now in red alert mode."
		"lighting_low":
			_apply_lighting_mode("LOW_POWER")
			panel_body.text = "Low-power mode enabled. Interior lights and emissive strips are dimmed."
		"lighting_normal":
			_apply_lighting_mode("NORMAL")
			panel_body.text = "Normal blue-cyan headquarters lighting restored."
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

func _apply_lighting_mode(mode: String) -> void:
	lighting_mode = mode
	for entry in _hq_lights:
		var light := entry.node as OmniLight3D
		if not is_instance_valid(light):
			continue
		var base_color: Color = entry.color
		var base_energy: float = entry.energy
		match mode:
			"EMERGENCY":
				light.light_color = RED
				light.light_energy = base_energy * 0.72
			"LOW_POWER":
				light.light_color = base_color
				light.light_energy = base_energy * 0.22
			_:
				light.light_color = base_color
				light.light_energy = base_energy
	for entry in _emissive_materials:
		var material := entry.material as StandardMaterial3D
		if not is_instance_valid(material):
			continue
		var base_color: Color = entry.color
		match mode:
			"EMERGENCY":
				material.emission = RED
				material.emission_energy_multiplier = 0.85
			"LOW_POWER":
				material.emission = base_color
				material.emission_energy_multiplier = 0.2
			_:
				material.emission = base_color
				material.emission_energy_multiplier = 1.25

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
	_hq_lights.append({"node": light, "color": color, "energy": energy})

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
		_emissive_materials.append({"material": material, "color": color})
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
