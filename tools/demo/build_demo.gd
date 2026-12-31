extends Node
## Generates the framework's AI prefab and the neutral demonstration scenes with placeholder geometry.
## Re-run after changing it:
##   godot --headless --path . res://tools/demo/build_demo.tscn
##   python3 tools/demo/clean_instance_overrides.py   (drops redundant instance overrides)
## The generated .tscn files are normal scenes: edit them in the editor afterwards if you like
## (re-running this script overwrites them).

const MAT_DARK := "res://assets/Materials/Prototype_DarkGrey.tres"
const MAT_GREEN := "res://assets/Materials/Prototype_Green.tres"
const MAT_ORANGE := "res://assets/Materials/Prototype_Orange.tres"

const PLAYER := "res://framework/player/player.tscn"
const HUD := "res://framework/ui/hud/player_hud.tscn"
const PAUSE := "res://framework/ui/menus/Scenes/PauseMenu.tscn"
const MAIN_MENU := "res://framework/ui/menus/Scenes/main_menu.tscn"
const HEALTH := "res://framework/attributes/HealthAttribute.tscn"
const STAMINA := "res://framework/attributes/StaminaAttribute.tscn"
const BOX := "res://framework/objects/prefabs/carriable_box.tscn"
const LAMP := "res://framework/objects/prefabs/lamp_standing.tscn"
const DOOR := "res://framework/objects/prefabs/door_basic.tscn"
const BUTTON := "res://framework/objects/prefabs/generic_button.tscn"
const LADDER := "res://framework/objects/prefabs/ladder.tscn"
const READABLE := "res://framework/interaction/components/ReadableComponent.tscn"

const WORLD_PATH := "res://demo/demo_world.tscn"
const INTERIOR_PATH := "res://demo/demo_interior.tscn"
const MENU_PATH := "res://demo/demo_main_menu.tscn"
const AI_PATH := "res://framework/ai/ai_agent.tscn"
const BALL_PATH := "res://demo/props/pooled_ball.tscn"

var mat_dark : Material
var mat_green : Material
var mat_orange : Material
var mat_neutral : StandardMaterial3D
var mat_ai : StandardMaterial3D


func _ready() -> void:
	mat_dark = load(MAT_DARK)
	mat_green = load(MAT_GREEN)
	mat_orange = load(MAT_ORANGE)
	mat_neutral = StandardMaterial3D.new()
	mat_neutral.albedo_color = Color(0.72, 0.72, 0.7)
	mat_ai = StandardMaterial3D.new()
	mat_ai.albedo_color = Color(0.35, 0.5, 0.75)
	DirAccess.make_dir_recursive_absolute("res://demo/sections")
	DirAccess.make_dir_recursive_absolute("res://demo/props")
	DirAccess.make_dir_recursive_absolute("res://demo/presets")

	_save(_build_ai_agent(), AI_PATH)
	_save(_build_ball(), BALL_PATH)
	_build_presets()
	var settings := PlayerMovementSettings.new()
	settings.headbob = 3
	settings.fall_damage = 10
	settings.fall_damage_threshold = -9.0
	ResourceSaver.save(settings, "res://demo/presets/demo_movement_settings.tres")
	_save(_build_section_north(), "res://demo/sections/section_north.tscn")
	_save(_build_section_east(), "res://demo/sections/section_east.tscn")
	_save(_build_section_west(), "res://demo/sections/section_west.tscn")
	_save(_build_world(), WORLD_PATH)
	_save(_build_interior(), INTERIOR_PATH)
	_save(_build_menu(), MENU_PATH)
	print("DEMO BUILD OK")
	get_tree().quit()


# ---------------------------------------------------------------- helpers

func _save(root: Node, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	assert(err == OK, "pack failed for " + path)
	err = ResourceSaver.save(packed, path)
	assert(err == OK, "save failed for " + path)
	print("saved ", path)
	root.free()


func add(parent: Node, node: Node, root: Node) -> Node:
	parent.add_child(node)
	node.owner = root
	return node


func inst(parent: Node, path: String, root: Node, node_name: String = "", pos := Vector3.ZERO, rot_deg := Vector3.ZERO) -> Node:
	var node : Node = load(path).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	if node_name != "":
		node.name = node_name
	parent.add_child(node)
	node.owner = root
	if node is Node3D:
		node.position = pos
		node.rotation_degrees = rot_deg
	return node


func group(parent: Node, node_name: String, root: Node, pos := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	n.position = pos
	return add(parent, n, root)


func box(parent: Node, node_name: String, size: Vector3, pos: Vector3, mat: Material, root: Node, rot_deg := Vector3.ZERO, collide := true) -> Node3D:
	var body : Node3D = StaticBody3D.new() if collide else Node3D.new()
	body.name = node_name
	body.position = pos
	body.rotation_degrees = rot_deg
	add(parent, body, root)
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	var m := BoxMesh.new()
	m.size = size
	mi.mesh = m
	mi.material_override = mat
	add(body, mi, root)
	if collide:
		var cs := CollisionShape3D.new()
		cs.name = "Shape"
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		add(body, cs, root)
	return body


func cylinder(parent: Node, node_name: String, radius: float, height: float, pos: Vector3, mat: Material, root: Node, segments := 24, collide := true) -> Node3D:
	var body : Node3D = StaticBody3D.new() if collide else Node3D.new()
	body.name = node_name
	body.position = pos
	add(parent, body, root)
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = height
	m.radial_segments = segments
	mi.mesh = m
	mi.material_override = mat
	add(body, mi, root)
	if collide:
		var cs := CollisionShape3D.new()
		cs.name = "Shape"
		var sh := CylinderShape3D.new()
		sh.radius = radius
		sh.height = height
		cs.shape = sh
		add(body, cs, root)
	return body


func label(parent: Node, text: String, pos: Vector3, root: Node, size := 48) -> Label3D:
	var l := Label3D.new()
	l.name = "Sign_" + text.get_slice("\n", 0).validate_node_name().replace(" ", "_").left(24)
	l.text = text
	l.position = pos
	l.font_size = size
	l.outline_size = 8
	l.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	return add(parent, l, root)


## Readable notice: StaticBody3D with CogitoObject + ReadableComponent.
func notice(parent: Node, node_name: String, title: String, content: String, pos: Vector3, rot_deg: Vector3, root: Node) -> Node3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.rotation_degrees = rot_deg
	body.collision_layer = 3
	body.set_script(load("res://framework/objects/Cogito_Object.gd"))
	add(parent, body, root)
	var mi := MeshInstance3D.new()
	mi.name = "Board"
	var m := BoxMesh.new()
	m.size = Vector3(1.0, 0.7, 0.06)
	mi.mesh = m
	mi.material_override = mat_orange
	add(body, mi, root)
	var post := MeshInstance3D.new()
	post.name = "Post"
	var pm := BoxMesh.new()
	pm.size = Vector3(0.08, 1.2, 0.08)
	post.mesh = pm
	post.position = Vector3(0, -0.8, 0)
	post.material_override = mat_dark
	add(body, post, root)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var sh := BoxShape3D.new()
	sh.size = Vector3(1.0, 0.7, 0.1)
	cs.shape = sh
	add(body, cs, root)
	var r := inst(body, READABLE, root, "ReadableComponent")
	r.set("input_map_action", "interact")
	r.set("interaction_text", "Read")
	r.set("readable_title", title)
	r.set("readable_content", content)
	return body


func environment(parent: Node, root: Node, preset_path: String, cycle := false) -> EnvironmentController:
	var controller := EnvironmentController.new()
	controller.name = "Environment"
	add(parent, controller, root)
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment = env
	add(controller, we, root)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	add(controller, sun, root)
	controller.world_environment = we
	controller.sun = sun
	controller.default_preset = load(preset_path)
	controller.day_night_cycle = cycle
	controller.time_of_day = 10.0
	return controller


func player_rig(root: Node, pos: Vector3, rot_deg: Vector3) -> Node:
	var player := inst(root, PLAYER, root, "Player", pos, rot_deg)
	inst(player, HEALTH, root, "HealthAttribute")
	inst(player, STAMINA, root, "StaminaAttribute")
	player.set("movement_settings", load("res://demo/presets/demo_movement_settings.tres"))
	var hud := inst(root, HUD, root, "Player_HUD")
	hud.set("player", player)
	var pause := inst(root, PAUSE, root, "PauseMenu")
	pause.set("main_menu_scene", MENU_PATH)
	player.set("pause_menu", NodePath("../PauseMenu"))
	player.set("player_hud", NodePath("../Player_HUD"))
	return player


func transition_zone(parent: Node, node_name: String, target_scene: String, connector: String, pos: Vector3, size: Vector3, root: Node) -> Area3D:
	var area := Area3D.new()
	area.name = node_name
	area.position = pos
	area.set_script(load("res://framework/scene_management/scene_transition_zone.gd"))
	area.set("path_to_new_scene", target_scene)
	area.set("target_connector", connector)
	add(parent, area, root)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	add(area, cs, root)
	var mi := MeshInstance3D.new()
	mi.name = "Marker"
	var m := BoxMesh.new()
	m.size = size
	mi.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 0.8, 1.0, 0.25)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = mat
	add(area, mi, root)
	return area


func marker(parent: Node, node_name: String, pos: Vector3, rot_deg: Vector3, root: Node) -> Marker3D:
	var mk := Marker3D.new()
	mk.name = node_name
	mk.position = pos
	mk.rotation_degrees = rot_deg
	return add(parent, mk, root)


func lod_prop(parent: Node, node_name: String, pos: Vector3, root: Node, kind := "rock", scale := 1.0) -> LodGroup:
	var g := LodGroup.new()
	g.name = node_name
	g.position = pos
	add(parent, g, root)
	var lod0 := StaticBody3D.new()
	lod0.name = "LOD0"
	add(g, lod0, root)
	var lod1 := Node3D.new()
	lod1.name = "LOD1"
	add(g, lod1, root)
	if kind == "tree":
		g.distances = PackedFloat32Array([35.0])
		g.cull_distance = 140.0
		var trunk := MeshInstance3D.new()
		trunk.name = "Trunk"
		var tm := CylinderMesh.new()
		tm.top_radius = 0.15 * scale
		tm.bottom_radius = 0.25 * scale
		tm.height = 3.0 * scale
		trunk.mesh = tm
		trunk.position = Vector3(0, 1.5 * scale, 0)
		trunk.material_override = mat_dark
		add(lod0, trunk, root)
		var crown := MeshInstance3D.new()
		crown.name = "Crown"
		var cm := SphereMesh.new()
		cm.radius = 1.4 * scale
		cm.height = 2.8 * scale
		crown.mesh = cm
		crown.position = Vector3(0, 3.6 * scale, 0)
		crown.material_override = mat_green
		add(lod0, crown, root)
		var cs := CollisionShape3D.new()
		cs.name = "Shape"
		var sh := CylinderShape3D.new()
		sh.radius = 0.25 * scale
		sh.height = 3.0 * scale
		cs.shape = sh
		cs.position = Vector3(0, 1.5 * scale, 0)
		add(lod0, cs, root)
		var far := MeshInstance3D.new()
		far.name = "Impostor"
		var fm := BoxMesh.new()
		fm.size = Vector3(2.2, 4.6, 2.2) * scale
		far.mesh = fm
		far.position = Vector3(0, 2.3 * scale, 0)
		far.material_override = mat_green
		add(lod1, far, root)
	else:
		g.distances = PackedFloat32Array([30.0])
		g.cull_distance = 110.0
		var rock := MeshInstance3D.new()
		rock.name = "Rock"
		var rm := SphereMesh.new()
		rm.radius = 0.8 * scale
		rm.height = 1.2 * scale
		rm.radial_segments = 32
		rm.rings = 16
		rock.mesh = rm
		rock.material_override = mat_neutral
		add(lod0, rock, root)
		var cs := CollisionShape3D.new()
		cs.name = "Shape"
		var sh := SphereShape3D.new()
		sh.radius = 0.6 * scale
		cs.shape = sh
		add(lod0, cs, root)
		var far := MeshInstance3D.new()
		far.name = "Impostor"
		var fm := BoxMesh.new()
		fm.size = Vector3(1.4, 1.0, 1.4) * scale
		far.mesh = fm
		far.material_override = mat_neutral
		add(lod1, far, root)
	return g


# ---------------------------------------------------------------- prefabs

func _build_ai_agent() -> Node:
	var root := AIAgent.new()
	root.name = "AIAgent"
	root.collision_layer = PhysicsLayers.mask([PhysicsLayers.ENVIRONMENT, PhysicsLayers.AI])
	root.collision_mask = PhysicsLayers.mask([PhysicsLayers.ENVIRONMENT, PhysicsLayers.INTERACTABLES, PhysicsLayers.AI])
	var cs := CollisionShape3D.new()
	cs.name = "CollisionShape3D"
	var sh := CapsuleShape3D.new()
	sh.radius = 0.35
	sh.height = 1.7
	cs.shape = sh
	cs.position = Vector3(0, 0.85, 0)
	add(root, cs, root)
	var model := group(root, "Model", root)
	var body := MeshInstance3D.new()
	body.name = "Body"
	var bm := CapsuleMesh.new()
	bm.radius = 0.35
	bm.height = 1.7
	body.mesh = bm
	body.position = Vector3(0, 0.85, 0)
	body.material_override = mat_ai
	add(model, body, root)
	var nose := MeshInstance3D.new()
	nose.name = "Facing"
	var nm := BoxMesh.new()
	nm.size = Vector3(0.3, 0.12, 0.25)
	nose.mesh = nm
	nose.position = Vector3(0, 1.45, -0.32)
	nose.material_override = mat_dark
	add(model, nose, root)
	var agent := NavigationAgent3D.new()
	agent.name = "NavigationAgent3D"
	agent.radius = 0.4
	agent.height = 1.7
	agent.path_max_distance = 3.0
	add(root, agent, root)
	var sm := StateMachine.new()
	sm.name = "StateMachine"
	add(root, sm, root)
	var idle := AIIdleState.new()
	idle.name = "Idle"
	add(sm, idle, root)
	var wander := AIWanderState.new()
	wander.name = "Wander"
	add(sm, wander, root)
	var follow := AIFollowState.new()
	follow.name = "Follow"
	add(sm, follow, root)
	sm.initial_state = idle
	var anim := LocomotionAnimator.new()
	anim.name = "LocomotionAnimator"
	anim.bob_target = model
	add(root, anim, root)
	root.facing_node = model
	return root


func _build_ball() -> Node:
	var root := RigidBody3D.new()
	root.name = "PooledBall"
	root.set_script(load("res://demo/scripts/pooled_ball.gd"))
	root.mass = 0.5
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var sh := SphereShape3D.new()
	sh.radius = 0.15
	cs.shape = sh
	add(root, cs, root)
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	var m := SphereMesh.new()
	m.radius = 0.15
	m.height = 0.3
	mi.mesh = m
	mi.material_override = mat_orange
	add(root, mi, root)
	return root


func _build_presets() -> void:
	var day := EnvironmentPreset.new()
	day.sun_energy = 1.1
	day.ambient_color = Color(0.62, 0.66, 0.72)
	day.ambient_energy = 0.7
	ResourceSaver.save(day, "res://demo/presets/outdoor_day.tres")
	var shade := EnvironmentPreset.new()
	shade.sun_energy = 0.35
	shade.sun_color = Color(0.85, 0.9, 1.0)
	shade.ambient_color = Color(0.45, 0.47, 0.55)
	shade.ambient_energy = 0.5
	shade.sky_top_color = Color(0.25, 0.32, 0.45)
	shade.sky_horizon_color = Color(0.5, 0.52, 0.58)
	shade.fog_enabled = true
	shade.fog_density = 0.01
	ResourceSaver.save(shade, "res://demo/presets/covered_area.tres")
	var interior := EnvironmentPreset.new()
	interior.sun_energy = 0.0
	interior.ambient_color = Color(0.5, 0.48, 0.45)
	interior.ambient_energy = 0.6
	interior.sky_top_color = Color(0.15, 0.15, 0.17)
	interior.sky_horizon_color = Color(0.2, 0.2, 0.22)
	ResourceSaver.save(interior, "res://demo/presets/interior.tres")


# ---------------------------------------------------------------- sections (streamed content)

func _build_section_north() -> Node:
	var root := Node3D.new()
	root.name = "SectionNorth"
	box(root, "Plaza", Vector3(36, 0.3, 36), Vector3(0, 0.15, 0), mat_dark, root)
	for i in 8:
		var a := TAU * i / 8.0
		cylinder(root, "Pillar%d" % i, 0.5, 5.0, Vector3(cos(a) * 12, 2.8, sin(a) * 12), mat_neutral, root)
	# A wall with a door: its open/closed state is saved per section.
	box(root, "WallLeft", Vector3(4, 3, 0.3), Vector3(-2.75, 1.8, 6), mat_neutral, root)
	box(root, "WallRight", Vector3(4, 3, 0.3), Vector3(2.75, 1.8, 6), mat_neutral, root)
	box(root, "WallTop", Vector3(1.5, 0.6, 0.3), Vector3(0, 3.0, 6), mat_neutral, root)
	inst(root, DOOR, root, "Door", Vector3(-0.75, 0.3, 6))
	inst(root, BOX, root, "Box1", Vector3(3, 1, -3))
	inst(root, BOX, root, "Box2", Vector3(-3, 1, -4))
	inst(root, LAMP, root, "Lamp", Vector3(0, 0.3, -6))
	label(root, "North section\n(streamed in and out)", Vector3(0, 3.5, 14), root, 64)
	return root


func _build_section_east() -> Node:
	var root := Node3D.new()
	root.name = "SectionEast"
	box(root, "Base", Vector3(36, 0.3, 36), Vector3(0, 0.15, 0), mat_dark, root)
	# Step test: 0.2 m, 0.3 m, 0.45 m and 0.6 m (too high) steps.
	var heights := [0.2, 0.3, 0.45, 0.6]
	for i in heights.size():
		var h : float = heights[i]
		box(root, "Step_%dcm" % int(h * 100), Vector3(2.5, h, 2.5), Vector3(-10 + i * 4, 0.3 + h / 2.0, -8), mat_orange, root)
		label(root, "%d cm" % int(h * 100), Vector3(-10 + i * 4, 1.6 + h, -8), root, 40)
	# Platforms of increasing height + a ladder to the top one.
	box(root, "Platform1", Vector3(4, 1.0, 4), Vector3(6, 0.8, 4), mat_neutral, root)
	box(root, "Platform2", Vector3(4, 2.0, 4), Vector3(10.5, 1.3, 4), mat_neutral, root)
	box(root, "Platform3", Vector3(4, 4.0, 4), Vector3(10.5, 2.3, 9), mat_neutral, root)
	inst(root, LADDER, root, "Ladder", Vector3(10.5, 0.3, 6.6), Vector3(0, 180, 0))
	box(root, "Slope", Vector3(3, 0.3, 10), Vector3(-6, 1.6, 8), mat_orange, root, Vector3(-15, 0, 0))
	label(root, "East section: movement course", Vector3(0, 3.5, -14), root, 64)
	return root


func _build_section_west() -> Node:
	var root := Node3D.new()
	root.name = "SectionWest"
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 18:
		var p := Vector3(rng.randf_range(-22, 22), 0, rng.randf_range(-22, 22))
		if p.length() < 4.0:
			continue
		if i % 3 == 0:
			lod_prop(root, "Rock%d" % i, p + Vector3(0, 0.3, 0), root, "rock", rng.randf_range(0.8, 1.8))
		else:
			lod_prop(root, "Tree%d" % i, p, root, "tree", rng.randf_range(0.8, 1.3))
	label(root, "West section: LOD props", Vector3(0, 3.5, 0), root, 64)
	return root


# ---------------------------------------------------------------- world

func _build_world() -> Node:
	var root := WorldRoot.new()
	root.name = "DemoWorld"
	environment(root, root, "res://demo/presets/outdoor_day.tres", false)

	# Static ground + hub geometry under a runtime-baked navigation region.
	var nav := NavigationAutoBaker.new()
	nav.name = "Navigation"
	nav.bake_bounds = AABB(Vector3(-30, -2, -34), Vector3(60, 12, 64))
	add(root, nav, root)
	var terrain := HeightmapTerrain.new()
	terrain.name = "Terrain"
	terrain.size = Vector2(300, 300)
	terrain.resolution = 100
	terrain.height_scale = 14.0
	var noise := FastNoiseLite.new()
	noise.frequency = 0.012
	noise.seed = 3
	terrain.noise = noise
	terrain.flatten_center_radius = 115.0
	terrain.material = mat_green
	add(nav, terrain, root)

	var hub := group(nav, "Hub", root)
	# Stairs (0.25 m rise) and a ramp for the player controller.
	for i in 6:
		box(hub, "Stair%d" % i, Vector3(3, 0.25 * (i + 1), 0.6), Vector3(-10, 0.125 * (i + 1), -6 - i * 0.6), mat_dark, root)
	box(hub, "StairTop", Vector3(3, 1.5, 3), Vector3(-10, 0.75, -11.1), mat_dark, root)
	box(hub, "Ramp", Vector3(3, 0.3, 8), Vector3(-5, 0.9, -9), mat_orange, root, Vector3(-12, 0, 0))
	# Covered pavilion (environment zone blends the lighting inside).
	for x in [-3, 3]:
		for z in [-3, 3]:
			cylinder(hub, "PavilionPost_%d_%d" % [x, z], 0.2, 3.2, Vector3(10 + x, 1.6, -8 + z), mat_neutral, root)
	box(hub, "PavilionRoof", Vector3(7.5, 0.3, 7.5), Vector3(10, 3.35, -8), mat_dark, root)
	# Gate to the interior scene.
	box(hub, "GateLeft", Vector3(0.5, 3, 0.5), Vector3(-1.5, 1.5, -22), mat_dark, root)
	box(hub, "GateRight", Vector3(0.5, 3, 0.5), Vector3(1.5, 1.5, -22), mat_dark, root)
	box(hub, "GateTop", Vector3(3.5, 0.4, 0.5), Vector3(0, 3.2, -22), mat_dark, root)
	box(hub, "LowWall", Vector3(8, 1.0, 0.4), Vector3(0, 0.5, 2), mat_neutral, root)

	var objects := group(root, "Objects", root)
	inst(objects, BOX, root, "Box1", Vector3(3, 1, -4))
	inst(objects, BOX, root, "Box2", Vector3(4, 1, -5))
	inst(objects, BOX, root, "Box3", Vector3(3.5, 2, -4.5))
	inst(objects, LAMP, root, "Lamp", Vector3(10, 0, -8))
	notice(objects, "Notice", "Framework demo",
		"[b]Controls[/b]\nWASD move, Shift sprint, Ctrl crouch (sprint+crouch slides), Space jump\nF interact, E carry objects\nV first/third person, mouse wheel zoom\nEsc pause menu (save, load, options)\n\n[b]Try[/b]\nWalk north, east or west to stream world sections in and out.\nPress the button for pooled physics objects.\nWalk through the gate to change scene.",
		Vector3(-2, 1.4, 4), Vector3(0, 0, 0), root)
	var spawner := Node3D.new()
	spawner.name = "PoolSpawner"
	spawner.position = Vector3(6, 2.5, 3)
	spawner.set_script(load("res://demo/scripts/pool_spawner.gd"))
	add(objects, spawner, root)
	var pool := ObjectPool.new()
	pool.name = "BallPool"
	pool.scene = load(BALL_PATH)
	pool.prewarm = 10
	pool.max_size = 30
	pool.recycle_oldest = true
	add(spawner, pool, root)
	spawner.set("pool", pool)
	box(objects, "ButtonStand", Vector3(0.6, 1.0, 0.6), Vector3(6, 0.5, 4.5), mat_dark, root)
	var button := inst(objects, BUTTON, root, "PoolButton", Vector3(6, 1.05, 4.5), Vector3(0, 0, 0))
	button.set("objects_call_interact", Array([NodePath("../PoolSpawner")], TYPE_NODE_PATH, &"", null))
	button.set("usable_interaction_text", "Spawn pooled objects")
	var lod := LodGroup.new()
	lod.name = "LodPillar"
	lod.position = Vector3(-12, 0, 4)
	lod.distances = PackedFloat32Array([25.0])
	lod.cull_distance = 150.0
	add(objects, lod, root)
	cylinder(lod, "LOD0", 0.6, 6.0, Vector3(0, 3, 0), mat_orange, root, 48, true)
	box(lod, "LOD1", Vector3(1.2, 6.0, 1.2), Vector3(0, 3, 0), mat_orange, root, Vector3.ZERO, false)

	# Streaming.
	var sections := group(root, "Sections", root)
	var streamer := WorldStreamer.new()
	streamer.name = "WorldStreamer"
	streamer.default_load_distance = 35.0
	streamer.default_unload_distance = 50.0
	add(sections, streamer, root)
	for data in [["North", Vector3(0, 0, -85), "res://demo/sections/section_north.tscn"],
			["East", Vector3(85, 0, 0), "res://demo/sections/section_east.tscn"],
			["West", Vector3(-85, 0, 0), "res://demo/sections/section_west.tscn"]]:
		var s := WorldSection.new()
		s.name = data[0]
		s.position = data[1]
		s.section_scene = data[2]
		s.bounds_size = Vector3(40, 30, 40)
		add(sections, s, root)

	# AI.
	var ai := group(root, "AI", root)
	for i in 2:
		var agent := inst(ai, AI_PATH, root, "Agent%d" % (i + 1), Vector3(-6 + i * 12, 0.2, -14))
		var settings := AIBehaviourSettings.new()
		settings.wander_radius = 9.0
		settings.follow_start_distance = 4.0 if i == 0 else 0.0
		settings.follow_stop_distance = 12.0
		agent.set("settings", settings)
		var act := DistanceActivator.new()
		act.name = "DistanceActivator"
		act.active_distance = 70.0
		add(agent, act, root)

	# Zones and transitions.
	var zones := group(root, "Zones", root)
	var envzone := EnvironmentZone.new()
	envzone.name = "PavilionZone"
	envzone.position = Vector3(10, 1.5, -8)
	envzone.preset = load("res://demo/presets/covered_area.tres")
	add(zones, envzone, root)
	var ezs := CollisionShape3D.new()
	ezs.name = "Shape"
	var ezb := BoxShape3D.new()
	ezb.size = Vector3(6, 3, 6)
	ezs.shape = ezb
	add(envzone, ezs, root)
	transition_zone(zones, "ToInterior", INTERIOR_PATH, "FromWorld", Vector3(0, 1.5, -22.8), Vector3(2.4, 3, 0.6), root)
	var from_interior := marker(root, "FromInterior", Vector3(0, 1.0, -19.5), Vector3(0, 0, 0), root)
	root.connectors = [from_interior]

	var signs := group(root, "Signs", root)
	label(signs, "Stairs", Vector3(-10, 3.2, -8), root)
	label(signs, "Ramp", Vector3(-5, 3.2, -9), root)
	label(signs, "Covered area\n(environment zone)", Vector3(10, 4.4, -8), root)
	label(signs, "Interior scene", Vector3(0, 4.0, -22), root)
	label(signs, "LOD pillar", Vector3(-12, 6.8, 4), root)
	label(signs, "North ↑ / East → / West ←", Vector3(0, 2.6, 2), root, 40)

	player_rig(root, Vector3(0, 1.0, 8), Vector3.ZERO)
	return root


func _build_interior() -> Node:
	var root := WorldRoot.new()
	root.name = "DemoInterior"
	var env := environment(root, root, "res://demo/presets/interior.tres", false)
	env.sun.visible = false
	var room := group(root, "Room", root)
	box(room, "Floor", Vector3(12, 0.3, 14), Vector3(0, -0.15, 0), mat_dark, root)
	box(room, "Ceiling", Vector3(12, 0.3, 14), Vector3(0, 3.65, 0), mat_dark, root)
	box(room, "WallN", Vector3(12, 3.5, 0.3), Vector3(0, 1.75, -7), mat_neutral, root)
	box(room, "WallE", Vector3(0.3, 3.5, 14), Vector3(6, 1.75, 0), mat_neutral, root)
	box(room, "WallW", Vector3(0.3, 3.5, 14), Vector3(-6, 1.75, 0), mat_neutral, root)
	box(room, "WallS_L", Vector3(5, 3.5, 0.3), Vector3(-3.5, 1.75, 7), mat_neutral, root)
	box(room, "WallS_R", Vector3(5, 3.5, 0.3), Vector3(3.5, 1.75, 7), mat_neutral, root)
	box(room, "WallS_Top", Vector3(2, 1.0, 0.3), Vector3(0, 3.0, 7), mat_neutral, root)
	var light := OmniLight3D.new()
	light.name = "RoomLight"
	light.position = Vector3(0, 3.0, 0)
	light.omni_range = 12.0
	light.light_energy = 1.5
	light.shadow_enabled = true
	add(room, light, root)
	var objects := group(root, "Objects", root)
	inst(objects, BOX, root, "Box1", Vector3(2, 0.5, -3))
	inst(objects, BOX, root, "Box2", Vector3(-2, 0.5, -4))
	inst(objects, LAMP, root, "Lamp", Vector3(4.5, 0, -5.5))
	notice(objects, "Notice", "Interior scene",
		"A separate scene loaded through CogitoSceneManager.\nObjects you move here are kept when you leave and come back (temp scene state), and saved with the slot.",
		Vector3(0, 1.4, -6.7), Vector3.ZERO, root)
	# Interior door (state saved).
	box(room, "Partition_L", Vector3(4, 3.5, 0.2), Vector3(-4, 1.75, 1), mat_neutral, root)
	box(room, "Partition_R", Vector3(4, 3.5, 0.2), Vector3(4, 1.75, 1), mat_neutral, root)
	box(room, "Partition_Top", Vector3(4, 1.4, 0.2), Vector3(0, 2.8, 1), mat_neutral, root)
	inst(objects, DOOR, root, "Door", Vector3(-0.75, 0, 1))
	var zones := group(root, "Zones", root)
	transition_zone(zones, "ToWorld", WORLD_PATH, "FromInterior", Vector3(0, 1.5, 7.6), Vector3(2.0, 3, 0.6), root)
	var from_world := marker(root, "FromWorld", Vector3(0, 1.0, 5.0), Vector3(0, 0, 0), root)
	root.connectors = [from_world]
	player_rig(root, Vector3(0, 1.0, 5.0), Vector3.ZERO)
	return root


func _build_menu() -> Node:
	var root := Control.new()
	root.name = "DemoMainMenu"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	var menu := inst(root, MAIN_MENU, root, "MainMenu")
	menu.set("start_game_scene", WORLD_PATH)
	# Optional extra levels shipped alongside the demo.
	if ResourceLoader.exists("res://taipei101/scenes/taipei101.tscn"):
		menu.set("extra_entries", {"Taipei 101": "res://taipei101/scenes/taipei101.tscn"})
	(menu as Control).set_anchors_preset(Control.PRESET_FULL_RECT)
	return root
