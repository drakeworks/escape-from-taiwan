class_name BugReport
## WP-233: "something's wrong here": the picture as it was when the key was pressed, where exactly that is and what is looked at, the mission, the state of the story and of the game,
## the log's end and a save from that very moment, in one file to send: user://reports/, and a copy on the desktop. Nothing leaves the computer by itself.

const DIR := "user://reports"
const SLOT := "test_report"
const LOG_TAIL := 90000


## What the screen shows, taken before anything opens over it.
static func picture(tree: SceneTree) -> Image:
	var tex := tree.root.get_viewport().get_texture()
	return tex.get_image() if tex else null


## Everything there is to say about this moment.
static func facts(tree: SceneTree) -> Dictionary:
	var d := {}
	var scene := tree.current_scene
	var cam := tree.root.get_viewport().get_camera_3d()
	var p := tree.get_first_node_in_group(&"Player") as Node3D
	var rm := tree.root.get_node_or_null(^"RegionManager")
	var mm := tree.root.get_node_or_null(^"MissionManager")
	d["when"] = Time.get_datetime_string_from_system()
	d["version"] = String(ProjectSettings.get_setting("application/config/version", "?"))
	d["scene"] = scene.scene_file_path if scene else ""
	d["region"] = String(rm.current_id) if rm else ""
	if cam:
		var e := cam.global_transform.basis.get_euler()
		d["camera"] = _v(cam.global_position)
		d["looks"] = [snappedf(rad_to_deg(e.y), 0.1), snappedf(rad_to_deg(e.x), 0.1)]
		d["look_at"] = "%s;%.2f,%.2f,%.2f,%.1f,%.1f" % [d["region"], cam.global_position.x, cam.global_position.y, cam.global_position.z, rad_to_deg(e.y), rad_to_deg(e.x)]
		d["seen"] = _seen(cam, p)
	if p:
		d["zhen"] = _v(p.global_position)
		d["speed"] = snappedf((p.get("velocity") as Vector3).length(), 0.01) if p.get("velocity") is Vector3 else 0.0
		d["on_floor"] = p.is_on_floor() if p is CharacterBody3D else null
		if p.has_method("get_movement_state"):
			d["movement"] = String(p.get_movement_state())
		var at := {}
		for a in p.find_children("*", "CogitoAttribute", true, false):
			at[String(a.get("attribute_name"))] = snappedf(float(a.get("value_current")), 0.1)
		d["measures"] = at
		var inf := p.find_children("*", "Infection", true, false)
		if !inf.is_empty():
			d["infection"] = snappedf((inf[0] as Infection).exposure, 0.1)
		var c := p.find_children("*", "PowerCaster", true, false)
		if !c.is_empty():
			d["powers"] = c[0].power_ids().filter(func(id): return c[0].is_unlocked(id)).map(func(id): return String(id))
		var pic = p.get("player_interaction_component")
		var held = pic.get("equipped_wieldable_item") if pic else null
		d["in_hand"] = String(held.name) if held and "name" in held else ""
		var inv = p.get("inventory_data")
		var bag := {}
		if inv:
			for s in inv.inventory_slots:
				if s and s.inventory_item:
					var it := EFTItemData.of(s.inventory_item)
					var k := String(it.id) if it else String(s.inventory_item.name)
					bag[k] = int(bag.get(k, 0)) + int(s.quantity)
		d["carries"] = bag
	var env := tree.get_first_node_in_group(&"environment_controller")
	if env:
		d["hour"] = snappedf(float(env.get("time_of_day")), 0.01)
	var w := Weather.find(tree)
	if w:
		d["weather"] = String(Weather.STATE_NAMES[w.state])
	for st in tree.get_nodes_in_group(&"t101_streamer"):
		if st.has_method("current_floor_name"):
			d["floor"] = String(st.current_floor_name())
	if mm:
		d["missions"] = mm.active_missions().map(func(id: StringName) -> String:
			var o = mm.current_objective(id)
			return "%s: %s" % [id, o.id if o else "-"])
		d["tracked"] = String(mm.get("tracked"))
		d["story"] = mm.get_save_data()
		d["flags"] = CogitoSceneManager.global_state.duplicate(true)
	var near := []
	if p:
		for i in EntityRegistry.get_in_radius(&"infected", p.global_position, 40.0):
			if is_instance_valid(i):
				near.append([_v((i as Node3D).global_position), String(i.get("settings").resource_path).get_file() if i.get("settings") else "", bool(i.get("is_dead"))])
	d["infected_near"] = near.slice(0, 20)
	d["switches"] = TestSwitches.NAMES.keys().filter(func(k: String) -> bool: return DevTools.switches != null and DevTools.switches.is_on(k))
	d["frames_a_second"] = Engine.get_frames_per_second()
	d["draws"] = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	d["primitives"] = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	d["memory_mb"] = int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
	d["screen"] = str(tree.root.size)
	d["graphics"] = "%s, %s, %s" % [RenderingServer.get_video_adapter_name(), OS.get_name(), String(GraphicsQuality.get("level")) if GraphicsQuality.get("level") != null else "?"]
	return d


static func _v(p: Vector3) -> Array:
	return [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)]


## What stands in the middle of the picture: its name in the scene, how far, what else it is part of.
static func _seen(cam: Camera3D, p: Node3D) -> Dictionary:
	var from := cam.global_position
	var q := PhysicsRayQueryParameters3D.create(from, from - cam.global_transform.basis.z * 200.0)
	if p is CollisionObject3D:
		q.exclude = [(p as CollisionObject3D).get_rid()]
	var hit := cam.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return {"what": "nothing solid"}
	var n := hit.collider as Node
	return {"what": String(n.get_path()) if n and n.is_inside_tree() else "a wall of the city", "at": _v(hit.position), "far": snappedf(from.distance_to(hit.position), 0.01), "faces": _v(hit.normal)}


## The same in plain words, for whoever opens the file.
static func words(d: Dictionary, note: String) -> String:
	var l := PackedStringArray()
	l.append("Escape from Taiwan %s, %s" % [d.get("version", ""), d.get("when", "")])
	l.append("")
	l.append("What is wrong: " + (note if note != "" else "(nothing written)"))
	l.append("")
	l.append("Region: %s%s" % [d.get("region", ""), "  floor " + String(d["floor"]) if String(d.get("floor", "-")) not in ["", "-"] else ""])
	l.append("Zhen stands at %s, looks %s" % [str(d.get("zhen", "")), str(d.get("looks", ""))])
	l.append("In the middle of the picture: %s" % str(d.get("seen", "")))
	l.append("Hour %s, %s" % [str(d.get("hour", "")), str(d.get("weather", ""))])
	l.append("Missions: %s" % ", ".join(d.get("missions", [])))
	l.append("%s frames a second, %s draws, %s" % [str(d.get("frames_a_second", "")), str(d.get("draws", "")), str(d.get("graphics", ""))])
	return "\n".join(l) + "\n"


## Writes the report. Its path (the copy on the desktop if there is one), "" when it could not be written.
static func write(tree: SceneTree, image: Image, d: Dictionary, note := "") -> String:
	DirAccess.make_dir_recursive_absolute(DIR)
	var t := Time.get_datetime_dict_from_system()
	var name := "EFT-report-%04d%02d%02d-%02d%02d%02d.zip" % [t.year, t.month, t.day, t.hour, t.minute, t.second]
	var path := DIR.path_join(name)
	var z := ZIPPacker.new()
	if z.open(path) != OK:
		return ""
	var put := func(n: String, b: PackedByteArray) -> void:
		if b.is_empty():
			return
		z.start_file(n)
		z.write_file(b)
		z.close_file()
	d["note"] = note
	put.call("report.txt", words(d, note).to_utf8_buffer())
	put.call("report.json", JSON.stringify(d, "\t").to_utf8_buffer())
	if image:
		put.call("picture.jpg", image.save_jpg_to_buffer(0.92))
	for f : Array in _save_files():
		put.call("save/" + f[0], f[1])
	put.call("log.txt", _tail("user://logs/godot.log", LOG_TAIL))
	var pl := tree.root.get_node_or_null(^"PlayLog")
	if pl and String(pl.get("path")) != "":
		put.call("playlog.jsonl", _tail(pl.get("path"), 40000))
	z.close()
	CogitoSceneManager.delete_save_slot(SLOT)
	var desk := OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP)
	if desk != "" and DirAccess.dir_exists_absolute(desk) and DirAccess.copy_absolute(ProjectSettings.globalize_path(path), desk.path_join(name)) == OK:
		return desk.path_join(name)
	return ProjectSettings.globalize_path(path)


## A save of this moment, in a slot of its own; the game's own slots are left as they are.
static func _save_files() -> Array:
	var out := []
	var csm := CogitoSceneManager
	if csm.is_loading or !is_instance_valid(csm._current_player_node) or !csm._current_player_node.is_inside_tree():
		return out
	var was : bool = csm.saving_enabled
	var safe : int = csm._safe_at
	var state = csm._player_state
	csm.saving_enabled = true
	csm._player_state = state.duplicate(true) if state else null
	var ok : bool = csm.save_game(SLOT)
	csm.saving_enabled = was
	csm._safe_at = safe
	csm._player_state = state
	if !ok:
		return out
	out.append(["player.res", FileAccess.get_file_as_bytes(CogitoPlayerState.get_file_path(SLOT))])
	for s in csm.scene_states_in(SLOT):
		out.append([s + ".res", FileAccess.get_file_as_bytes(CogitoSceneState.get_file_path(SLOT, s))])
	return out


static func _tail(path: String, n: int) -> PackedByteArray:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return PackedByteArray()
	f.seek(maxi(f.get_length() - n, 0))
	return f.get_buffer(n)
