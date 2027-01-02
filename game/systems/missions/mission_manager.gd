extends Node
## MissionManager autoload (WP-038, D-012): tracks the state of every mission defined in
## res://game/missions/ (MissionDefinition resources), checks prerequisites, objectives, rewards and
## failure conditions, keeps global flags and saves through the save-provider interface.
## The definitions stay read-only; all state lives here.

signal mission_started(id: StringName)
signal objective_updated(id: StringName, objective_id: StringName, progress: int, goal: int)
signal objective_completed(id: StringName, objective_id: StringName)
signal mission_completed(id: StringName)
signal mission_failed(id: StringName, reason: String)
signal flag_changed(flag: String, value: Variant)
## Game events for objectives (WP-039): "area_entered", "interacted", "infected_killed", "safe_zone_entered".
signal event_reported(event: StringName, key: StringName, amount: int, data: Dictionary)
signal player_changed(player: Node)
## Any change the HUD shows (start, progress, completion, failure, tracking).
signal missions_changed

enum Status { LOCKED, AVAILABLE, ACTIVE, COMPLETED, FAILED }

const ROOT := "res://game/missions"
const SAVE_KEY := "missions"
const FLAG_PREFIX := "flag/"

## id -> MissionDefinition
var definitions := {}
## id -> {"status": Status (ACTIVE/COMPLETED/FAILED), "progress": {objective_id: int}, "elapsed": float, "completions": int}
var state := {}
var _watched_damageable : Damageable
var _player_ref : Node
## mission id -> {objective id: ObjectiveWatcher}
var _watchers := {}
## Mission shown by the HUD (the most recently started active one).
var tracked : StringName = &""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_scan(ROOT)
	CogitoSceneManager.register_save_provider(self)
	if CogitoSceneManager.has_signal(&"new_game_started"):
		CogitoSceneManager.new_game_started.connect(reset)
	EntityRegistry.entity_registered.connect(_on_entity_registered)
	mission_started.connect(_changed.unbind(1))
	objective_updated.connect(_changed.unbind(4))
	mission_completed.connect(_changed.unbind(1))
	mission_failed.connect(_changed.unbind(2))


func _changed() -> void:
	missions_changed.emit()


#region Definitions
func _scan(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for f in dir.get_files():
		f = f.trim_suffix(".remap")
		if f.ends_with(".tres") or f.ends_with(".res"):
			var r := load(dir_path.path_join(f))
			if r is MissionDefinition:
				register(r)
	for d in dir.get_directories():
		_scan(dir_path.path_join(d))


## Adds a definition (the folder scan does this; tests register fixtures).
func register(def: MissionDefinition) -> void:
	if def.id == &"":
		push_warning("MissionManager: mission without id in %s" % def.resource_path)
		return
	if definitions.has(def.id) and definitions[def.id] != def:
		push_warning("MissionManager: duplicate mission id %s" % def.id)
	definitions[def.id] = def


func definition(id: StringName) -> MissionDefinition:
	return definitions.get(id)
#endregion


#region Flags
func set_flag(flag: String, value: Variant = true) -> void:
	var was : Variant = CogitoSceneManager.get_global(FLAG_PREFIX + flag)
	var numbers : bool = (was is int or was is float) and (value is int or value is float)
	if (typeof(was) == typeof(value) or numbers) and was == value:   # (a flag may hold a place at one time and yes or no at another)
		return
	CogitoSceneManager.set_global(FLAG_PREFIX + flag, value)
	flag_changed.emit(flag, value)
	_check_flags()


func get_flag(flag: String, default: Variant = false) -> Variant:
	return CogitoSceneManager.get_global(FLAG_PREFIX + flag, default)


func has_flag(flag: String) -> bool:
	return get_flag(flag, false) == true
#endregion


#region Queries
func status(id: StringName) -> Status:
	if state.has(id):
		var s : Status = state[id].status
		if s != Status.ACTIVE and can_start(id):
			return Status.AVAILABLE   # repeatable
		return s
	return Status.AVAILABLE if can_start(id) else Status.LOCKED


func is_active(id: StringName) -> bool:
	return state.has(id) and state[id].status == Status.ACTIVE


func is_completed(id: StringName) -> bool:
	return state.has(id) and (state[id].status == Status.COMPLETED or int(state[id].completions) > 0)


func active_missions() -> Array[StringName]:
	var out : Array[StringName] = []
	for id in state:
		if state[id].status == Status.ACTIVE:
			out.append(id)
	return out


func progress(id: StringName, objective_id: StringName) -> int:
	return int(state[id].progress.get(objective_id, 0)) if state.has(id) else 0


func is_objective_done(id: StringName, objective_id: StringName) -> bool:
	var def := definition(id)
	var o := def.objective(objective_id) if def else null
	return o != null and progress(id, objective_id) >= _goal(o)


func completions(id: StringName) -> int:
	return int(state[id].completions) if state.has(id) else 0


## Why [param id] cannot start now ("" if it can).
func blocked_reason(id: StringName) -> String:
	var def := definition(id)
	if def == null:
		return "unknown mission"
	if state.has(id):
		var s : Status = state[id].status
		if s == Status.ACTIVE:
			return "already active"
		if !def.repeatable:
			return "already completed" if s == Status.COMPLETED else "already failed"
	for m in def.required_missions:
		if !is_completed(m):
			return "needs mission %s" % m
	for f in def.required_flags:
		if !has_flag(f):
			return "needs flag %s" % f
	for item_id in def.required_items:
		if _count_item(StringName(item_id)) < int(def.required_items[item_id]):
			return "needs %d x %s" % [int(def.required_items[item_id]), item_id]
	for region in def.required_threat_below:   # WP-068
		var below := RegionThreat.level_index(String(def.required_threat_below[region]))
		var t := RegionThreat.value(get_tree(), StringName(region))
		if below >= 0 and RegionThreat.level_index(RegionThreat.word(t)) >= below:
			return "needs %s's threat below %s (it is %s)" % [region, def.required_threat_below[region], RegionThreat.word(t)]
	var factions := get_node_or_null(^"/root/Factions")
	if factions and !def.required_standing.is_empty():
		return factions.requirement_gap(def.required_standing)
	return ""


func can_start(id: StringName) -> bool:
	return blocked_reason(id) == ""


## True if [param objective_id] is open now (not done; in a sequential mission the current one, or optional).
func is_objective_active(id: StringName, objective_id: StringName) -> bool:
	if !is_active(id) or is_objective_done(id, objective_id):
		return false
	var def := definition(id)
	if !def.sequential:
		return true
	var o := def.objective(objective_id)
	return is_listed(id, o) if o.optional else current_objective(id) == o


## Whether the optional step [param o] belongs to the part of the mission that is being played (WP-258).
func is_listed(id: StringName, o: MissionObjective) -> bool:
	return (o.from_step == &"" or is_objective_done(id, o.from_step)) and (o.until_step == &"" or !is_objective_done(id, o.until_step))


## First open non-optional objective (the HUD marks it), or null.
func current_objective(id: StringName) -> MissionObjective:
	var def := definition(id)
	if def == null or !is_active(id):
		return null
	for o in def.objectives:
		if !o.optional and !is_objective_done(id, o.id):
			return o
	return null


## The step whose place is shown on the screen and the map: the current one, or, while that has no place, the first open one of the jobs that belong
## to this part of the mission (WP-258).
func marked_objective(id: StringName) -> MissionObjective:
	var cur := current_objective(id)
	if cur and cur.marker_key() == &"":
		for o in definition(id).objectives:
			if o.optional and o.from_step != &"" and o.marker_key() != &"" and is_objective_active(id, o.id):
				return o
	return cur


func player() -> Node:
	return _player()


## How many of [param item_id] the player carries.
func count_item(item_id: StringName) -> int:
	return _count_item(item_id)


## How many items of an EFTItemData [param category] the player carries.
func count_category(category: StringName) -> int:
	var p := _player()
	if p == null or !("inventory_data" in p) or p.inventory_data == null:
		return 0
	var n := 0
	for s in p.inventory_data.inventory_slots:
		var d = EFTItemData.of(s.inventory_item) if s else null
		if d and d.category == category:
			n += s.quantity
	return n


func _hint(text: String) -> void:
	var p := _player()
	var pic = p.get("player_interaction_component") if p else null
	if text != "" and pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


## Game code reports events here; objective watchers listen (no polling).
func report(event: StringName, key: StringName = &"", amount := 1, data := {}) -> void:
	event_reported.emit(event, key, amount, data)
#endregion


#region Changes
func start(id: StringName) -> bool:
	var why := blocked_reason(id)
	if why != "":
		return false
	var def := definition(id)
	var prog := {}
	for o in def.objectives:
		prog[o.id] = 0
	state[id] = {"status": Status.ACTIVE, "progress": prog, "elapsed": 0.0, "completions": completions(id)}
	tracked = id
	mission_started.emit(id)
	_hint(def.start_message)
	for f in def.fail_flags:
		if has_flag(f):
			fail(id, "flag %s" % f)
			return true
	_check_flags()
	_activate(id, false)
	return true


## Sets (absolute) the progress of a MANUAL objective; [param add] true adds to it instead.
func update_objective(id: StringName, objective_id: StringName, value := 1, add := true) -> void:
	if !is_active(id):
		return
	var o := definition(id).objective(objective_id)
	if o == null:
		push_warning("MissionManager: %s has no objective %s" % [id, objective_id])
		return
	_set_progress(id, o, (progress(id, objective_id) + value) if add else value)


## Completes [param id] if every non-optional objective is done (or [param force]).
func complete(id: StringName, force := false) -> bool:
	if !is_active(id):
		return false
	var def := definition(id)
	if !force:
		for o in def.objectives:
			if !o.optional and progress(id, o.id) < _goal(o):
				return false
	state[id].status = Status.COMPLETED
	state[id].completions = int(state[id].completions) + 1
	_stop_watchers(id)
	_retrack()
	_grant_rewards(def)
	mission_completed.emit(id)
	_hint(def.completion_message)
	return true


## Starts [param id] over from its first step, whatever has become of it (WP-197): a story scene the player left
## half-way plays again after a load. (It was failed and started, and a failed mission does not start again: the
## scene played on with no objective and nothing in the journal.)
func restart(id: StringName) -> bool:
	if state.has(id):
		_stop_watchers(id)
		state.erase(id)
		_retrack()
	return start(id)


## Shows [param id] on the screen and the map (the journal's choice, WP-197: with five ways off the island open at
## once, the screen kept to whichever began last).
func track(id: StringName) -> bool:
	if !is_active(id):
		return false
	tracked = id
	missions_changed.emit()
	return true


func fail(id: StringName, reason := "") -> bool:
	if !is_active(id):
		return false
	state[id].status = Status.FAILED
	_stop_watchers(id)
	_retrack()
	mission_failed.emit(id, reason)
	return true


## At quit the watchers let go of the inventories and signals they listen to: a watcher and the inventory it
## counts hold each other through a signal, and would outlive the game (WP-187: "Resources still in use at exit").
func _exit_tree() -> void:
	for id in _watchers.keys():
		_stop_watchers(id)


## Forgets every mission state (new game). Flags live in CogitoSceneManager's global state.
func reset() -> void:
	for id in _watchers.keys():
		_stop_watchers(id)
	state.clear()
	tracked = &""
	missions_changed.emit()
#endregion


#region Internals
func _goal(o: MissionObjective) -> int:
	return 1 if o.kind == MissionObjective.Kind.FLAG else maxi(o.goal, 1)


func _set_progress(id: StringName, o: MissionObjective, value: int) -> void:
	var g := _goal(o)
	value = clampi(value, 0, g)
	var old := progress(id, o.id)
	if value == old:
		return
	state[id].progress[o.id] = value
	objective_updated.emit(id, o.id, value, g)
	if value >= g and old < g:
		if _watchers.has(id) and _watchers[id].has(o.id):
			_watchers[id][o.id].stop()
			_watchers[id].erase(o.id)
		objective_completed.emit(id, o.id)
		if !complete(id):
			_activate(id, true)


func _check_flags() -> void:
	for id in active_missions():
		var def := definition(id)
		for f in def.fail_flags:
			if has_flag(f):
				fail(id, "flag %s" % f)
				break
		if !is_active(id):
			continue
		for o in def.objectives:
			if o.kind == MissionObjective.Kind.FLAG and o.flag != "" and is_active(id) and (!def.sequential or is_objective_active(id, o.id) or is_objective_done(id, o.id)):
				_set_progress(id, o, 1 if get_flag(o.flag, null) == o.flag_value else 0)


func _process(delta: float) -> void:
	_watch_player()
	if state.is_empty() or GameMode.is_free_roam():
		return
	delta = minf(delta, 0.25)
	for id in active_missions():
		var def := definition(id)
		if def.time_limit_minutes <= 0.0:
			continue
		state[id].elapsed = float(state[id].elapsed) + delta
		if float(state[id].elapsed) >= def.time_limit_minutes * 60.0:
			fail(id, "time limit")


## Advances mission timers by [param seconds] (tests).
func advance_time(seconds: float) -> void:
	for id in active_missions():
		var def := definition(id)
		if def.time_limit_minutes > 0.0:
			state[id].elapsed = float(state[id].elapsed) + seconds
			if float(state[id].elapsed) >= def.time_limit_minutes * 60.0:
				fail(id, "time limit")


func _watch_player() -> void:
	var pl := get_tree().get_first_node_in_group(&"Player")
	if pl != _player_ref:
		_player_ref = pl
		if pl:
			var pic = pl.get("player_interaction_component")
			if pic and pic.has_signal(&"interaction_performed") and !pic.interaction_performed.is_connected(_on_interaction):
				pic.interaction_performed.connect(_on_interaction)
			for id in _watchers:
				for w in _watchers[id].values():
					w.on_player(pl)
			player_changed.emit(pl)
	if is_instance_valid(_watched_damageable):
		return
	var p := pl
	var d := Damageable.on(p) if p else null
	if d:
		_watched_damageable = d
		d.died.connect(_on_player_died)


func _on_player_died(_info) -> void:
	for id in active_missions():
		if definition(id).fail_on_death:
			fail(id, "player died")


func _on_interaction(node: Node, _action: String) -> void:
	var obj := node.get_parent() if node else null
	if obj == null:
		return
	for c in obj.get_children():
		if c.is_in_group(&"objective_marker") and "target_id" in c:   # ObjectiveTarget
			report(&"interacted", c.target_id, 1, {"object": obj})


func _on_entity_registered(entity: Node, category: StringName) -> void:
	if category == &"infected" and entity.has_signal(&"infected_died") and !entity.infected_died.is_connected(_on_infected_died):
		entity.infected_died.connect(_on_infected_died)


func _on_infected_died(inf: Node, info: DamageInfo) -> void:
	var by_player : bool = info != null and info.source != null and is_instance_valid(info.source) and (info.source as Node).is_in_group(&"Player")
	report(&"infected_killed", &"", 1, {"position": (inf as Node3D).global_position, "by_player": by_player})


## Creates watchers for the objectives of [param id] that are open now and not yet watched.
func _activate(id: StringName, late: bool) -> void:
	if !is_active(id):
		return
	var def := definition(id)
	if !_watchers.has(id):
		_watchers[id] = {}
	for o in def.objectives:
		if o.optional and def.sequential and _watchers[id].has(o.id) and !is_listed(id, o):
			_watchers[id][o.id].stop()      # its part of the mission is over
			_watchers[id].erase(o.id)
		if _watchers[id].has(o.id) or !is_objective_active(id, o.id):
			continue
		var w = o.create_watcher(self, id)   # ObjectiveWatcher (untyped: autoload parses before the class cache exists)
		if w == null:
			continue
		_watchers[id][o.id] = w
		w.start(late)
		if !is_active(id):
			return   # the watcher completed the mission at once


func _stop_watchers(id: StringName) -> void:
	if _watchers.has(id):
		for w in _watchers[id].values():
			w.stop()
		_watchers.erase(id)


func _retrack() -> void:
	if is_active(tracked):
		return
	var act := active_missions()
	tracked = act[act.size() - 1] if !act.is_empty() else &""


func _player() -> Node:
	return get_tree().get_first_node_in_group(&"Player")


func _count_item(item_id: StringName) -> int:
	var p := _player()
	if p == null or !("inventory_data" in p) or p.inventory_data == null:
		return 0
	var n := 0
	for s in p.inventory_data.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == item_id:
			n += s.quantity
	return n


func _grant_rewards(def: MissionDefinition) -> void:
	for f in def.reward_flags:
		set_flag(f, true)
	var factions := get_node_or_null(^"/root/Factions")
	if factions and !def.reward_standing.is_empty():
		factions.apply_reward(def.reward_standing, def.title)
	var p := _player()
	for item_id in def.reward_items:
		var n := int(def.reward_items[item_id])
		var slot := ItemDatabase.make_slot(StringName(item_id), n)
		if slot == null:
			push_warning("MissionManager: reward item %s does not exist" % item_id)
			continue
		if p and "inventory_data" in p and p.inventory_data and p.inventory_data.pick_up_slot_data(slot):
			continue
		if p is Node3D:
			StoryKit.put_down(get_tree(), StringName(item_id), n)
#endregion


#region Save provider
func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return 10   # after the player's inventory (prerequisite items) and flags


func get_save_data() -> Variant:
	var out := {}
	for id in state:
		var s : Dictionary = state[id]
		var prog := {}
		for k in s.progress:
			prog[String(k)] = int(s.progress[k])
		out[String(id)] = {"status": int(s.status), "progress": prog, "elapsed": float(s.elapsed), "completions": int(s.completions)}
		if id == tracked:
			out[String(id)]["tracked"] = true
	return out


func apply_save_data(data: Variant) -> void:
	state.clear()
	if typeof(data) != TYPE_DICTIONARY:
		data = {}
	for k in data:
		var id := StringName(k)
		if !definitions.has(id):
			push_warning("MissionManager: saved mission %s has no definition; dropped" % k)
			continue
		var d : Dictionary = data[k]
		var prog := {}
		for ok in d.get("progress", {}):
			prog[StringName(ok)] = int(d.progress[ok])
		state[id] = {"status": int(d.get("status", Status.ACTIVE)), "progress": prog, "elapsed": float(d.get("elapsed", 0.0)), "completions": int(d.get("completions", 0))}
	for id in _watchers.keys():
		_stop_watchers(id)
	tracked = &""
	for id in active_missions():
		tracked = id
		_activate(id, true)
	for k in data:   # the one the player had on the screen
		if bool((data[k] as Dictionary).get("tracked", false)) and is_active(StringName(k)):
			tracked = StringName(k)
	missions_changed.emit()


## Called when a loaded save has no mission data (older saves): nothing was started then.
func reset_save_data() -> void:
	reset()
#endregion
