extends Node
## Writes the Taipei 101 part scenes and the main level scene.
##   godot --headless --path . res://taipei101/tools/build_scenes.tscn
##   python3 tools/demo/clean_instance_overrides.py taipei101/scenes
## Part scenes hold generator nodes (geometry is generated when the scene loads, from T101Spec), so the
## files stay small and every dimension still comes from one place.

const PARTS := "res://taipei101/scenes/parts/"
const PLAYER := "res://framework/player/player.tscn"
const HUD := "res://framework/ui/hud/player_hud.tscn"
const PAUSE := "res://framework/ui/menus/Scenes/PauseMenu.tscn"
const HEALTH := "res://framework/attributes/HealthAttribute.tscn"
const STAMINA := "res://framework/attributes/StaminaAttribute.tscn"
const MAIN := "res://taipei101/scenes/taipei101.tscn"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(PARTS)
	_save(_lighting(), PARTS + "lighting.tscn")
	_save(_single(T101TowerExterior.new(), "TowerExterior"), PARTS + "tower_exterior.tscn")
	_save(_single(T101PodiumExterior.new(), "PodiumExterior"), PARTS + "podium_exterior.tscn")
	_save(_single(T101SiteBuilder.new(), "Site"), PARTS + "site.tscn")
	_save(_single(T101NeighboursBuilder.new(), "Neighbours"), PARTS + "neighbours.tscn")
	_save(_single(T101BackdropBuilder.new(), "Backdrop"), PARTS + "backdrop.tscn")
	for extra in _extra_parts():
		_save(extra[0], PARTS + extra[1])
	_save(_main(), MAIN)
	print("T101 SCENES OK")
	get_tree().quit()


## Hook for later stages: returns [[root_node, file_name], ...].
func _extra_parts() -> Array:
	var parts := []
	for script_path in ["res://taipei101/interiors/t101_interiors.gd", "res://taipei101/elevators/t101_elevators.gd",
			"res://taipei101/interiors/t101_damper.gd", "res://taipei101/site/t101_life.gd"]:
		if ResourceLoader.exists(script_path):
			var n := Node3D.new()
			n.set_script(load(script_path))
			n.name = script_path.get_file().get_basename().trim_prefix("t101_").capitalize().replace(" ", "")
			parts.append([n, script_path.get_file().get_basename().trim_prefix("t101_") + ".tscn"])
	return parts


func _save(root: Node, path: String) -> void:
	for n in root.find_children("*", "MeshInstance3D", true, false):
		n.remove_meta(&"corners")   # MeshKit's, for the game's DrawReach only
	var packed := PackedScene.new()
	assert(packed.pack(root) == OK)
	assert(ResourceSaver.save(packed, path) == OK)
	print("saved ", path)
	root.free()


func _own(node: Node, root: Node) -> void:
	for c in node.get_children():
		c.owner = root
		_own(c, root)


func _single(node: Node, node_name: String) -> Node:
	node.name = node_name
	return node


func _lighting() -> Node:
	var l := T101Lighting.new()
	l.name = "Lighting"
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ssao_enabled = true
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.glow_enabled = true
	we.environment = env
	l.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.shadow_enabled = true
	# Two splits to 500 m (E: budget for a mid-range GPU); the tower's own shadow beyond that is not needed.
	sun.directional_shadow_max_distance = 500.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = 0.12
	sun.shadow_blur = 1.2
	# 0.1 (the default) let the sun through 0.3 m of roof: a bright band along the top of every top-floor wall (WP-198).
	sun.shadow_bias = 0.03
	l.add_child(sun)
	var moon := DirectionalLight3D.new()
	moon.name = "Moon"
	moon.light_color = Color(0.6, 0.7, 1.0)
	moon.rotation_degrees = Vector3(-50, 140, 0)
	moon.shadow_enabled = false
	l.add_child(moon)
	l.world_environment = we
	l.sun = sun
	l.moon = moon
	l.sun_yaw_deg = -35.0
	l.time_of_day = 11.0
	_own(l, l)
	return l


func _inst(parent: Node, path: String, root: Node, node_name := "") -> Node:
	var n : Node = load(path).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	if node_name != "":
		n.name = node_name
	parent.add_child(n)
	n.owner = root
	return n


func _group(parent: Node, node_name: String, root: Node) -> Node3D:
	var g := Node3D.new()
	g.name = node_name
	parent.add_child(g)
	g.owner = root
	return g


func _main() -> Node:
	var root := T101World.new()
	root.name = "Taipei101"
	var lighting := _inst(root, PARTS + "lighting.tscn", root, "Lighting")
	root.environment_controller = lighting
	var ext := _group(root, "Exterior", root)
	_inst(ext, PARTS + "tower_exterior.tscn", root, "TowerExterior")
	_inst(ext, PARTS + "podium_exterior.tscn", root, "PodiumExterior")
	var site := _group(root, "Surroundings", root)
	_inst(site, PARTS + "site.tscn", root, "Site")
	_inst(site, PARTS + "neighbours.tscn", root, "Neighbours")
	_inst(site, PARTS + "backdrop.tscn", root, "Backdrop")
	for f in ["interiors.tscn", "elevators.tscn", "damper.tscn", "life.tscn"]:
		if FileAccess.file_exists(PARTS + f):
			_inst(root, PARTS + f, root)
	# Connectors / spawn points.
	var conn := _group(root, "Connectors", root)
	var spawn := Marker3D.new()
	spawn.name = "EastPlaza"
	spawn.position = Vector3(56, 1.0, 0)
	spawn.rotation_degrees = Vector3(0, 90, 0)
	conn.add_child(spawn)
	spawn.owner = root
	root.connectors = [spawn]
	# Player rig.
	var player := _inst(root, PLAYER, root, "Player")
	player.position = spawn.position
	player.rotation_degrees = spawn.rotation_degrees
	_inst(player, HEALTH, root, "HealthAttribute")
	_inst(player, STAMINA, root, "StaminaAttribute")
	var hud := _inst(root, HUD, root, "Player_HUD")
	hud.set("player", player)
	var pause := _inst(root, PAUSE, root, "PauseMenu")
	pause.set("main_menu_scene", "res://demo/demo_main_menu.tscn")
	player.set("pause_menu", NodePath("../PauseMenu"))
	player.set("player_hud", NodePath("../Player_HUD"))
	return root
