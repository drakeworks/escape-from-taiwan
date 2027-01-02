extends "res://tools/qa/tests/test_eft_interaction_sweep.gd"
## The mission bot (WP-197, D-269): plays the story the way a player does, in one game from New Game to an ending, with
## the story's own directors running (the act tests start each part from hand-set flags with the directors off).
## step() is one objective: it must be on offer (active in the tracker), its marker (if it has one) must be in the
## world and close to where the thing is done; the player goes there (a teleport: the ways are the movement sweep's),
## looks at the thing and presses the key. Then:
## - in the middle of the scene that follows (a line being spoken), the game is saved from the pause menu's function
##   and loaded; the objective must still be there to finish;
## - when the objective is done, saved and loaded again, and everything a save should keep is compared.
## Problems are collected (problem()), printed as BOT PROBLEM, and fail the test at the end; an objective that cannot
## be finished ends the run (BLOCKED).
## Runs at --fixed-fps 60 (faster than the clock): loads are waited for by the clock.

const PROLOGUE := "res://game/story/prologue/famiway_prologue.tscn"

var mm : Node
var slot := ""
var problems : Array[String] = []
var steps_done := 0
var loads := 0
var mids := 0
var blocked := false
var no_marker : Array[String] = []
var used := {}
var no_journal : Array[String] = []   # moments with nothing in the journal
## BOT_FROM=<mission>: carry on from the save an earlier run made as it began that mission.
var resumed := false
var rewound := {}


#region Set-up
func boot(slot_name: String) -> void:
	mm = get_node("/root/MissionManager")
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	# As in the game (the runner turns these off for the other tests).
	XinyiSouth.auto_start_missions = true
	FamiWayPrologue.auto_run = true
	Act1Director.auto_run = true
	Act2Director.auto_run = true
	SmallScenes.auto_run = true
	KaoAlong.auto_run = true
	Act3Director.auto_run = true
	Act3Tamsui.auto_run = true
	Act3Keelung.auto_run = true
	Act4Songshan.auto_run = true
	TaipeiRegion.story_clock = true
	StorySequence.fast = false
	PopulationManager.default_auto_spawn = OS.get_environment("BOT_SPAWN") != ""   # (else the story's own infected only)
	EFTSave.autosave_on_region_change = false
	Travel.force_event = "quiet"
	CogitoSceneManager.saving_enabled = true
	if "reload_on_load" in CogitoSceneManager:
		CogitoSceneManager.set("reload_on_load", OS.get_environment("BOT_IN_PLACE") == "")
	slot = slot_name
	CogitoSceneManager.switch_active_slot_to(slot)


## Loads the save an earlier run made at mission BOT_FROM, instead of a new game.
func resume(default := "") -> bool:
	var from := OS.get_environment("BOT_FROM")
	if from == "":
		from = default
	if from == "":
		return false
	resumed = true
	CogitoSceneManager.load_game("bot_at_" + from)
	var st := CogitoPlayerState.load_from_slot("bot_at_" + from)
	if st == null or !await arrived(st.player_current_scene):
		return block("no save bot_at_%s" % from)
	await seconds(2.5)
	refresh()
	for id in mm.active_missions():
		rewound[id] = true
	return true


func problem(text: String) -> void:
	var where := "%s: %s" % [get_tree().current_scene.name if get_tree().current_scene else "?", text]
	if !problems.has(where):
		problems.append(where)
		print("BOT PROBLEM ", where)


## By the clock on the wall: loads and bakes run on threads.
func until(ok: Callable, real_s: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while !ok.call():
		if Time.get_ticks_msec() - t0 > real_s * 1000.0:
			return false
		OS.delay_msec(3)
		await get_tree().process_frame
	return true


func refresh() -> void:
	player = find_player()
	pic = player.player_interaction_component if player else null
	_player_parent = player.get_parent() if player else null
	_region_path = get_tree().current_scene.scene_file_path if get_tree().current_scene else ""


## Waits for the scene [param scene_name] with a player in it (a load, a journey).
func arrived(scene_name: String, not_id := 0) -> bool:
	var ok := await until(func():
		var cs := get_tree().current_scene
		return cs != null and cs.name == scene_name and cs.get_instance_id() != not_id and find_player() != null, 240.0)
	await seconds(1.5)
	refresh()
	if !ok:
		problem("never arrived in %s" % scene_name)
		return false
	var bakers := get_tree().current_scene.find_children("*", "NavigationAutoBaker", true, false)
	await until(func(): return bakers.all(func(b): return !is_instance_valid(b) or b.is_baked), 200.0)
	await seconds(1.0)
	return true
#endregion


#region Saving and loading
func save_and_load(why: String, compare := true) -> void:
	if blocked or !CogitoSceneManager.saving_enabled:
		return
	await _close_all()
	var a := await settled() if compare else {}
	if compare and mm.active_missions().is_empty() and !no_journal.has(why):
		no_journal.append(why)
	var scene_name := String(get_tree().current_scene.name)
	var id := _scene_id()
	CogitoSceneManager.save_game(slot)
	CogitoSceneManager.load_game(slot)
	loads += 1
	var reloads : bool = CogitoSceneManager.get("reload_on_load") == true
	if reloads:
		if !await arrived(scene_name, id):
			return
	await seconds(2.5)
	refresh()
	if !compare:
		return
	var b := await settled()
	for d in differs(a, b):
		problem("after a save and load (%s): %s" % [why, d])


## The state once the story has stopped moving by itself (the next mission starts a few seconds after the last).
func settled() -> Dictionary:
	var last := snap()
	var same := 0.0
	var quiet := 0
	var t0 := Time.get_ticks_msec()
	while quiet < 60 and Time.get_ticks_msec() - t0 < 180000:
		await seconds(0.5)
		if !speaking():
			quiet += 1   # (a scene still being spoken is not counted: voices keep the wall's clock, and a fast machine runs ahead of them)
		var now := snap()
		same = same + 0.5 if differs(last, now).is_empty() and !speaking() else 0.0
		last = now
		if same >= 4.0:
			break
	return last


## What a save keeps, as far as a player can tell.
func snap() -> Dictionary:
	var out := {"scene": String(get_tree().current_scene.name)}
	var ms := {}
	var data : Dictionary = mm.get_save_data()
	for id in data:
		ms[id] = [data[id].status, data[id].progress, data[id].completions]
	out["missions"] = ms
	out["tracked"] = String(mm.tracked)
	var flags := {}
	for k in CogitoSceneManager.global_state:
		if String(k).begins_with("flag/") and !(k in ["flag/" + SideStories.CLOCK, "flag/side_roach_hides"]):   # (the side stories' clock goes on by itself; a load in the middle of It Flies: it is behind the cupboard, SideRoach.sync)
			flags[k] = CogitoSceneManager.global_state[k]
	out["flags"] = flags
	var routes := get_node("/root/Routes")
	out["route"] = [String(routes.committed), String(routes.departed)]
	out["factions"] = get_node("/root/Factions").get_save_data()
	var items := {}
	for s in player.inventory_data.inventory_slots:
		if s and s.inventory_item:
			var d := EFTItemData.of(s.inventory_item)
			var key := String(d.id) if d else String(s.inventory_item.name)
			items[key] = int(items.get(key, 0)) + int(s.quantity)
	out["items"] = items
	var caster := player.get_node_or_null(^"PowerCaster")
	out["powers"] = caster.unlocked.map(func(x): return String(x)) if caster else []
	var attrs := {}
	for at in player.player_attributes:
		attrs[String(at.attribute_name)] = at.value_current
	out["attributes"] = attrs
	out["position"] = player.global_position
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	out["hour"] = float(env.get("time_of_day")) if env else 0.0
	var people := {}
	for n in get_tree().current_scene.find_children("*", "Survivor", true, false):
		var sv := n as Survivor
		if sv.display_name != "" and sv.is_visible_in_tree() and !sv.is_queued_for_deletion():
			people[sv.display_name] = int(people.get(sv.display_name, 0)) + 1
	out["people"] = people
	var marks := {}
	var tr := tracker()
	for id in mm.active_missions():
		var o : MissionObjective = mm.current_objective(id)
		if o and tr and o.marker_key() != &"":
			marks["%s/%s" % [id, o.id]] = tr.find_marker(o) != null
	out["markers"] = marks
	return out


func tracker() -> MissionTracker:
	var ts := get_tree().root.find_children("*", "MissionTracker", true, false)
	return ts[0] as MissionTracker if ts.size() > 0 else null


## Who is on his way out of the region when the save is made: he is gone after it.
const WALKS_AWAY := ["Hao"]


func differs(a: Dictionary, b: Dictionary) -> Array:
	var out := []
	for k in a:
		if k == "position":
			if (a[k] as Vector3).distance_to(b[k]) > 1.5:
				out.append("the player was at %s, now at %s" % [(a[k] as Vector3).snapped(Vector3.ONE * 0.1), (b[k] as Vector3).snapped(Vector3.ONE * 0.1)])
		elif k == "hour":
			var d := absf(fposmod(float(a[k]) - float(b[k]) + 12.0, 24.0) - 12.0)
			if d > 0.4:
				out.append("the clock %.1f, now %.1f" % [a[k], b[k]])
		elif a[k] is Dictionary:
			for x in (a[k] as Dictionary).keys() + (b[k] as Dictionary).keys().filter(func(y): return !a[k].has(y)):
				var va = a[k].get(x)
				var vb = b[k].get(x)
				if k == "attributes" and va != null and vb != null and absf(float(va) - float(vb)) < 4.0 + absf(float(va)) * 0.05:
					continue
				if (va is float or va is int) and (vb is float or vb is int) and k == "flags" and absf(float(va) - float(vb)) < 0.5:
					continue
				if k == "people" and x in WALKS_AWAY and vb == null:
					continue
				if str(va) != str(vb):
					out.append("%s %s: %s, now %s" % [k, x, va, vb])
		elif str(a[k]) != str(b[k]):
			out.append("%s: %s, now %s" % [k, a[k], b[k]])
	return out


## Whether a story line is being spoken now.
func speaking() -> bool:
	for s in get_tree().root.find_children("*", "StorySequence", true, false):
		if s.running and !s.played.is_empty():
			return true
	return false
#endregion


#region One objective
func is_done(mission: StringName, objective: StringName) -> bool:
	return mm.is_completed(mission) or mm.is_objective_done(mission, objective)


## Plays objective [param objective] of [param mission] with [param act] (run again after a load in the middle of it).
## Options: wait (s to be on offer), time (s to be done after acting), mid (loads in the middle; default 1), marker
## (false: do not compare), at (Callable -> Vector3: where it is done, for the marker), restarts (the scene begins again
## on a load, by design: the load after it is not compared), save (false: no save at the end).
func step(mission: StringName, objective: StringName, act: Callable, o := {}) -> bool:
	if blocked:
		return false
	var name_ := "%s/%s" % [mission, objective]
	if resumed and is_done(mission, objective):
		return true
	resumed = false
	var offered := await wait_until(func(): return is_done(mission, objective) or mm.is_objective_active(mission, objective), o.get("wait", 90.0))
	if !offered:
		return block("%s is never offered (status %s, current %s)" % [name_, mm.status(mission), mm.current_objective(mission).id if mm.current_objective(mission) else "none"])
	var def : MissionDefinition = mm.definition(mission)
	var ob : MissionObjective = null
	for x in def.objectives:
		if x.id == objective:
			ob = x
	print("BOT %s: \"%s\"" % [name_, ob.text])
	_pace(name_, ob)
	if !is_done(mission, objective):
		var tr := tracker()
		var mk := tr.find_marker(ob) if tr else null
		if ob.marker_key() == &"" and !(ob is ReturnToSafehouseObjective):
			no_marker.append("%s \"%s\"" % [name_, ob.text])
		elif mk == null:
			problem("%s has a marker (%s) that is nowhere in the world" % [name_, ob.marker_key()])
		elif o.has("at"):
			var at : Vector3 = o.at.call()
			if mk.global_position.distance_to(at) > o.get("near", 12.0):
				problem("%s's marker stands %.0f m from where it is done" % [name_, mk.global_position.distance_to(at)])
	# Once a mission: the player saves here, plays on, thinks better of it and loads.
	var rewind : bool = o.get("rewind", !rewound.has(mission)) and CogitoSceneManager.saving_enabled and !is_done(mission, objective)
	if rewind:
		rewound[mission] = true
		await _close_all()
		CogitoSceneManager.save_game("bot_at_" + mission)
	var mid : int = o.get("mid", 1) if !pace else 0
	var tries := 0
	while !is_done(mission, objective) and tries < 4:
		tries += 1
		await act.call()
		var t := 0.0
		var limit : float = o.get("time", 90.0)
		while !is_done(mission, objective) and t < limit:
			await seconds(0.2)
			t += 0.2
			if mid > 0 and speaking() and !is_done(mission, objective):
				await seconds(0.8)
				if is_done(mission, objective):
					break
				mid -= 1
				mids += 1
				print("BOT   loaded in the middle of the scene")
				await save_and_load("%s, in the middle of its scene" % name_, false)
				tries = 0
				break
	if !is_done(mission, objective):
		return block("%s cannot be finished" % name_)
	if rewind and !pace:
		print("BOT   back to the save before it")
		o = o.duplicate()
		o["rewind"] = false
		var id := _scene_id()
		CogitoSceneManager.load_game("bot_at_" + mission)
		loads += 1
		if CogitoSceneManager.get("reload_on_load") == true and !await arrived(CogitoPlayerState.load_from_slot("bot_at_" + mission).player_current_scene, id):
			return block("the save before %s does not load" % name_)
		await seconds(2.5)
		refresh()
		if is_done(mission, objective):
			problem("%s is still done after loading the save from before it" % name_)
		return await step(mission, objective, act, o)
	steps_done += 1
	if o.get("save", true) and !pace:
		await save_and_load("%s done" % name_, !o.get("restarts", false))
	return true


func block(why: String) -> bool:
	blocked = true
	problem("BLOCKED: " + why)
	for g in [&"act1_director", &"act2_director", &"act3_director", &"act3_tamsui", &"act3_keelung", &"act4_songshan"]:
		var d := get_tree().get_first_node_in_group(g)
		if d:
			print("BOT   %s: stage %s, busy %s, last lines %s" % [g, d.get("stage"), d.get("_busy"), (d.get("spoken") as Array).slice(-4) if d.get("spoken") != null else ""])
	var ln := get_node_or_null(^"/root/LastNight")
	if ln:
		print("BOT   last night: state %s, ko %s, spawn point %s, can strike %s, hour %.1f" % [ln.state, ln.ko, ln.spawn_point(player) if is_instance_valid(player) else "", ln._can_strike(), hour()])
	print("BOT   active missions %s; player at %s; dialogue %s; paused %s" % [mm.active_missions(), player.global_position if is_instance_valid(player) else "gone", DialogueBox.current(get_tree()) != null, get_tree().paused])
	return false
#endregion


#region The pace of the story (WP-252)
## BOT_PACE=1: no loads; for each objective the way to its marker from where the last one was done, and the spoken lines and the fallen since.
var pace := OS.get_environment("BOT_PACE") != ""
var _spoken := [0, 0.0]
var _fell := 0
var _legs : Array = []


func _pace(name_: String, ob: MissionObjective) -> void:
	if !pace:
		return
	if !get_tree().node_added.is_connected(_listen):
		get_tree().node_added.connect(_listen)
	var tr := tracker()
	var mk := tr.find_marker(ob) if tr else null
	var straight := -1.0
	var way := -1.0
	if mk:
		straight = mk.global_position.distance_to(player.global_position)
		var map := player.get_world_3d().navigation_map
		var path := NavigationServer3D.map_get_path(map, player.global_position, mk.global_position, true)
		way = 0.0
		for i in range(1, path.size()):
			way += path[i].distance_to(path[i - 1])
		if path.size() < 2 or path[path.size() - 1].distance_to(mk.global_position) > 6.0:
			way = -1.0
	print("BOT PACE %s | %s | straight %.0f | way %.0f | before it: %d lines, %.0f s spoken, %d fell" % [get_tree().current_scene.name, name_, straight, way, _spoken[0], _spoken[1], _fell])
	_spoken = [0, 0.0]
	_fell = 0


func _listen(n: Node) -> void:
	if n is StorySequence:
		(n as StorySequence).line_started.connect(func(id: String):
			_spoken[0] += 1
			_spoken[1] += float(VoiceLibrary.line(id).get("seconds", 1.0)))
#endregion


#region What a player does
func infected_down(within := 60.0) -> void:
	for inf in EntityRegistry.get_entities(&"infected").duplicate():
		if is_instance_valid(inf) and inf is Node3D and !bool(inf.get("is_dead")) and (inf as Node3D).global_position.distance_to(player.global_position) < within:
			inf.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.BULLET, player))
			_fell += 1
	await seconds(0.3)


func guards_down(within := 80.0) -> void:
	for g in get_tree().current_scene.find_children("*", "PenglaiGuard", true, false):
		if is_instance_valid(g) and !g.is_dead and g.faction == &"penglai" and g.global_position.distance_to(player.global_position) < within:
			g.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.BULLET, player))
	await seconds(0.3)


## To a place where a person fits, [param d] m from [param at], looking at it.
func go(at: Vector3, d := 2.0) -> bool:
	player.is_crouching = false
	var space := player.get_world_3d().direct_space_state
	for r in [d, d * 0.7, d * 1.3, d * 0.4]:
		for k in 12:
			var a : float = TAU * k / 12.0
			var spot : Vector3 = at + Vector3(sin(a), 0, cos(a)) * r
			var q := PhysicsRayQueryParameters3D.create(spot + Vector3(0, 1.2, 0), spot + Vector3(0, -2.5, 0), 1)
			q.exclude = [player.get_rid()]
			var hit := space.intersect_ray(q)
			if hit.is_empty() or !_fits(space, hit.position + Vector3(0, 0.05, 0)):
				continue
			# Seen from there (not the other side of a wall).
			var sight := PhysicsRayQueryParameters3D.create(hit.position + Vector3(0, 1.5, 0), at + Vector3(0, 1.2, 0), 1)
			sight.exclude = [player.get_rid()]
			var wall := space.intersect_ray(sight)
			if !wall.is_empty() and (wall.position as Vector3).distance_to(at + Vector3(0, 1.2, 0)) > 0.9:
				continue
			place_player(player, hit.position + Vector3(0, 0.85, 0), at + Vector3(0, 1.0, 0))
			await seconds(0.5)
			return true
	problem("no place to stand within %.1f m of %s" % [d * 1.3, at.snapped(Vector3.ONE * 0.1)])
	player.global_position = at + Vector3(0, 1.0, 0)
	await seconds(0.5)
	return false


func go_to(n: Node3D, d := 2.0) -> bool:
	if n == null or !is_instance_valid(n):
		problem("someone or something to go to is not there")
		return false
	return await go(n.global_position, d)


## Looks at [param t] and presses its key, as the player would.
func use(t: Node, wait_s := 1.0) -> bool:
	if t == null or !is_instance_valid(t):
		problem("something to use is not there")
		return false
	await _close_all()
	var n := t as Node3D
	var aimed := await _aim(n)
	if !aimed:
		problem("%s cannot be aimed at (%s), at %s, from %s" % [t.name, _last_miss, n.global_position.snapped(Vector3.ONE * 0.01), player.global_position.snapped(Vector3.ONE * 0.01)])
		if t.has_method("interact"):
			t.interact(pic)
	else:
		var act := "interact"
		for c in PlayerInteractionComponent.get_interaction_nodes_of(n):
			if !c.is_disabled:
				act = c.input_map_action
				break
		await frames(2)
		await get_tree().process_frame
		if OS.get_environment("BOT_DEBUG") != "":
			var rc = pic.interaction_raycast
			print("BOT dbg use ", t.name, " act ", act, " now on ", rc.get_collider() if rc.is_colliding() else null, " feet ", player.global_position, " eye ", rc.global_position, " interactable ", pic.interactable)
		press(act)
		await frames(3)
		release(act)
	await seconds(wait_s)
	if is_instance_valid(t) and t.get("is_searching") == true:
		await wait_until(func(): return !is_instance_valid(t) or t.get("is_searching") != true, 20.0)
		await frames(6)
	return aimed


## Searches [param c] for real and takes [param want] (all of it when empty): item id -> how many are wanted.
func loot(c: LootContainer, want := {}) -> int:
	if c == null:
		problem("a container to search is not there")
		return 0
	if !c.searched:
		await use(c)
		if !c.searched:   # disturbed: once more, as a player would
			await _close_all()
			await use(c)
	if !c.searched:
		problem("%s could not be searched" % c.name)
	await _close_all()
	var n := 0
	for i in c.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = c.inventory_data.inventory_slots[i]
		if s == null or s.inventory_item == null:
			continue
		var id := EFTItemData.of(s.inventory_item).id
		if !want.is_empty() and !want.has(id):
			continue
		if player.inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, s.quantity)):
			n += s.quantity
			c.inventory_data.inventory_slots[i] = null
	c.inventory_data.inventory_updated.emit(c.inventory_data)
	await frames(2)
	return n


func have(id: StringName) -> int:
	return StoryKit.count(get_tree(), id)


## Puts away what is not needed (the chest's work; the bag has little room), so what comes next fits.
func lighten(keep: Array) -> void:
	for i in player.inventory_data.inventory_slots.size():
		var s : InventorySlotPD = player.inventory_data.inventory_slots[i]
		if s and s.inventory_item:
			var d := EFTItemData.of(s.inventory_item)
			if d and !keep.has(d.id):
				player.inventory_data.inventory_slots[i] = null
	player.inventory_data.inventory_updated.emit(player.inventory_data)
	await frames(2)


## Picks the choice whose text holds [param part], by its number key.
func say(part: String) -> bool:
	var ok := await wait_until(func(): return DialogueBox.current(get_tree()) != null and !DialogueBox.current(get_tree()).choice_texts().filter(func(t): return part in t).is_empty(), 100.0)   # (what is said first takes its time)
	var box := DialogueBox.current(get_tree())
	if !ok or box == null:
		problem("no choice \"%s\" (on screen: %s)" % [part, box.choice_texts() if box else "no dialogue"])
		return false
	var texts := box.choice_texts()
	for i in texts.size():
		if part in texts[i]:
			var e := InputEventKey.new()
			e.keycode = KEY_1 + i
			e.physical_keycode = KEY_1 + i
			e.pressed = true
			send(e)
			await seconds(0.4)
			return true
	return false


func hour() -> float:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return float(env.get("time_of_day")) if env else 0.0


## The hours pass (a sleep's work: the clock and the needs).
func wait_hours(until_hour: float) -> void:
	TimeSkip.skip(get_tree(), TimeSkip.hours_until(hour(), until_hour))
	await seconds(1.0)


## The thing or person that carries the objective target [param key].
func target(key: StringName) -> Node3D:
	for n in get_tree().get_nodes_in_group(ObjectiveArea.GROUP):
		if n is ObjectiveTarget and n.target_id == key:
			return n.get_parent() as Node3D
	problem("nothing in the world carries %s" % key)
	return null


func director(g: StringName) -> Node:
	return get_tree().get_first_node_in_group(g)


## Through a travel exit to another region, by the question on screen. [param by_car]: in this car.
func travel(exit_path: String, scene_name: String, car: DrivableCar = null) -> bool:
	if blocked:
		return false
	var x := get_tree().current_scene.find_child(exit_path, true, false) as TravelExit
	if x == null:
		return block("no exit %s in %s" % [exit_path, get_tree().current_scene.name])
	await _close_all()
	var id := _scene_id()
	if car:
		if car.fuel < car.journey_fuel(x.hours_by_car) + 1.0:
			await _fill_up(car)
		await _seat(car)
		car.global_position = Vector3(x.global_position.x, x.global_position.y - 0.7, x.global_position.z)
		PhysicsServer3D.body_set_state(car.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, car.global_transform)
	else:
		await go(x.global_position - Vector3(0, 1.4, 0), 1.0)
	var asked := await wait_until(func(): return DialogueBox.current(get_tree()) != null, 8.0)
	if !asked:
		print("BOT   the last refusal: ", Travel.last_refusal)
		return block("%s offers no journey" % exit_path)
	if !await say("Go"):
		return block("%s: no way to go" % exit_path)
	if !await arrived(scene_name, id):
		return block("the journey through %s does not end in %s" % [exit_path, scene_name])
	return true


## The car the player is in, or the nearest that opens.
func my_car() -> DrivableCar:
	var c = player.get_meta(&"in_vehicle") if player.has_meta(&"in_vehicle") else null
	if c is DrivableCar:
		return c
	var best : DrivableCar = null
	for x in get_tree().current_scene.find_children("*", "DrivableCar", true, false):
		if x.locked_text == "" and x.visible and x.collision_layer != 0 and (best == null or x.global_position.distance_to(player.global_position) < best.global_position.distance_to(player.global_position)):
			best = x
	if best == null:
		problem("no car here that opens")
	return best


## The tank filled at the region's pump, the car standing by it.
func _fill_up(car: DrivableCar) -> void:
	await _close_all()
	var pump : FuelPump = null
	for p in get_tree().current_scene.find_children("*", "FuelPump", true, false):
		pump = p
	if pump == null:
		print("BOT   the tank is low (%d L) and there is no pump in %s: cans, then" % [int(car.fuel), get_tree().current_scene.name])
		car.fuel = car.tank() if car.has_method("tank") else 40.0
		return
	var at := pump.global_position + pump.global_transform.basis.z * 5.0 + Vector3(0, 0.6, 0)
	car.global_position = at
	PhysicsServer3D.body_set_state(car.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, car.global_transform)
	await seconds(1.0)
	var had := car.fuel
	for i in 6:
		await use(pump)
	print("BOT   filled up: %d L, now %d" % [int(had), int(car.fuel)])
	if car.fuel <= had:
		problem("the pump in %s gives the car nothing" % get_tree().current_scene.name)


func _seat(car: DrivableCar) -> void:
	if car.is_driving():
		return
	if !await use(car) or !car.is_driving():
		if !car.is_driving():
			problem("the car %s does not let one in" % car.name)
			car.enter(player)
	await seconds(0.3)
#endregion


const ROADS := {
	"TamsuiRegion": {"NewTaipeiLanding": "ExitToYonghe"},
	"NewTaipeiLanding": {"TaipeiRegion": "ExitFuheBridge", "TamsuiRegion": "ExitTamsui"},
	"TaipeiRegion": {"NewTaipeiLanding": "ExitWestXinyiRd", "KeelungRegion": "ExitEastKeelung", "SongshanRegion": "ExitNorthSongshan"},
	"KeelungRegion": {"TaipeiRegion": "ExitToTaipei"},
	"SongshanRegion": {"TaipeiRegion": "ExitDunhuaSouth"},
}


## Drives to [param region] by the roads between.
func drive_to(region: String) -> bool:
	for hop in 5:
		var here := String(get_tree().current_scene.name)
		if here == region or blocked:
			return !blocked
		var next := region
		if !(ROADS[here] as Dictionary).has(region):
			next = "NewTaipeiLanding" if here == "TamsuiRegion" else "TaipeiRegion"
			if here == "TaipeiRegion":
				next = "NewTaipeiLanding"
		if !await travel(ROADS[here][next], next, my_car()):
			return false
	return String(get_tree().current_scene.name) == region


## Everyday supplies a player has gathered by now (what lies where is the loot tests' matter).
func supplies(item: StringName, n: int) -> void:
	var miss := n - have(item)
	if miss > 0:
		await lighten([item, &"diesel_can", &"fuel_pump", &"avgas_drum", &"lin_research", &"suppressant", &"crowbar"])
		StoryKit.give(get_tree(), item, miss)
		await seconds(0.2)
	if have(item) < n:
		problem("no room for %d %s" % [n, item])


func finish(label: String) -> void:
	print("BOT %s: %d objectives played, %d saves loaded (%d in the middle of a scene), %d problems" % [label, steps_done, loads, mids, problems.size()])
	for n in no_marker:
		print("BOT NO MARKER ", n)
	for n in no_journal:
		print("BOT NO MISSION AT ALL after ", n)
	check(problems.is_empty() and !blocked, "%s: every objective on offer, done as a player would, and kept by a save (%d objectives, %d loads, %d problems)" % [label, steps_done, loads, problems.size()])
