class_name PopulationManager
extends Node
## Infected population (WP-025, D-049). One per region (Xinyi South creates it with its zones).
## A 5 Hz tick (no per-frame work, no allocations in the tick):
## - spawning: one zone per tick (round robin) may spawn one pooled infected if the zone is active
##   (player within activation_radius), not cleared, under its max_count and the global budget; never
##   in free roam (no pressure, D-024) or with auto_spawn off;
## - despawning: an infected farther than despawn_distance, unseen and not alerted goes back to the
##   pool (it does not count as killed);
## - AI LOD: < full_distance FULL, < reduced_distance REDUCED (perception 4x slower), beyond FROZEN
##   (processing off).
## Kills are counted per zone; a zone is cleared when max_count have been killed (NEVER: for good;
## AFTER_TIME: refills after respawn_minutes of play; ON_THREAT: refills on raise_threat()). Zone state
## and play time are saved (save key "population").
## Console hooks for WP-003: spawn_at(), kill_all().

## Variant for zones without their own settings (and pooled bodies returning from another variant).
const WALKER := preload("res://game/characters/infected/walker.tres")
signal infected_spawned(infected: Infected, zone_id: StringName)
signal infected_despawned(infected: Infected)
signal zone_cleared(zone_id: StringName)

## Tests turn automatic spawning off globally (tools/qa/test_runner.gd); a test can enable it per
## manager with [member auto_spawn].
static var default_auto_spawn := true

const TICK := 0.2
const SAVE_KEY := "population"
const INFECTED_SCENE := "res://game/characters/infected/infected.tscn"

@export var global_budget := 12
@export var full_distance := 40.0
@export var reduced_distance := 120.0
@export var despawn_distance := 100.0
@export var min_spawn_distance := 14.0
@export var activation_radius := 90.0
## Made ready while loading: as many as may live at once and a few bodies lying about. Each one made in play is a hitch of 40 ms (WP-240); it was 4.
@export var pool_prewarm := 16

var auto_spawn := true
var hushed := false                # see hush()
## While the streets rest (StreetDirector, WP-250) no zone sends anybody nearer to the player than this.
var keep_off := 0.0
var zones : Array[InfectedSpawnZone] = []
var managed : Array[Infected] = []
var zone_state := {}       # zone_id -> {"killed": int, "cleared": bool, "cleared_at": float}
## Infected put away with an unloaded area (WP-048, streamed Taipei 101 floors): zone_id -> how many to
## bring back when the area loads again. Not kills: the zone's kill count is untouched. Saved.
var stored := {}
## Alive caps shared by zone groups (WP-125): group -> max alive across all its zones.
var group_caps := {}
var play_time := 0.0
var alive_total := 0
var pool : ObjectPool
var last_tick_usec := 0
var ticks := 0
var _timer : Timer
var _zone_cursor := 0
var _rng := RandomNumberGenerator.new()
var _player : Node3D


func _ready() -> void:
	add_to_group(TimeSkip.GROUP)
	add_to_group(&"population_manager")
	auto_spawn = default_auto_spawn
	_rng.randomize()
	# WP-062: the region's threat scales the budget (Taipei 1.0: as authored).
	# WP-098 (D-167): and the difficulty.
	var acc := get_node_or_null(^"/root/Accessibility")
	global_budget = maxi(0, roundi(global_budget * RegionManager.threat() * (acc.infected_factor() if acc else 1.0)))
	pool = ObjectPool.new()
	pool.name = "InfectedPool"
	pool.scene = load(INFECTED_SCENE)
	pool.prewarm = pool_prewarm
	pool.max_size = global_budget + 48   # headroom for console spawns and the perf test
	add_child(pool)
	for c in get_children():
		if c is InfectedSpawnZone:
			register_zone(c)
	# The regions outside Taipei add their zones a moment later (they are built after this): until 0257 nobody asked, and nobody walked there (KI-079).
	child_entered_tree.connect(func(c: Node):
		if c is InfectedSpawnZone:
			register_zone(c))
	_timer = Timer.new()
	_timer.wait_time = TICK
	_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	_timer.timeout.connect(_tick)
	add_child(_timer)
	_timer.start()
	CogitoSceneManager.register_save_provider(self)


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)


static func find(tree: SceneTree) -> PopulationManager:
	return tree.get_first_node_in_group(&"population_manager") as PopulationManager


func register_zone(z: InfectedSpawnZone) -> void:
	if z in zones:
		return
	zones.append(z)
	if !zone_state.has(z.zone_id):
		zone_state[z.zone_id] = {"killed": 0, "cleared": false, "cleared_at": 0.0}


## Removes a zone whose area is unloading (WP-048). Its living infected go back to the pool and are
## remembered in [member stored]; corpses are just released. Returns how many living ones were stored.
func unregister_zone(z: InfectedSpawnZone) -> int:
	var n := 0
	for inf in managed.duplicate():
		if !is_instance_valid(inf) or inf.get_parent() == pool or inf.get_meta(&"spawn_zone", &"") != z.zone_id:
			continue
		if inf.is_dead:
			managed.erase(inf)
			ObjectPool.release_node(inf)
		else:
			_despawn(inf)
			n += 1
	if n > 0:
		stored[z.zone_id] = int(stored.get(z.zone_id, 0)) + n
	zones.erase(z)
	z.alive = 0
	return n


## Brings back the infected stored for [param z] (WP-048) at random navmesh points in it; budgets do not
## apply (they were already counted when they first spawned). Returns how many came back.
func restore(z: InfectedSpawnZone) -> int:
	var want := int(stored.get(z.zone_id, 0))
	stored.erase(z.zone_id)
	if want <= 0 or !z.is_inside_tree():
		return 0
	var map := z.get_world_3d().navigation_map
	var n := 0
	var spots : Array[Vector3] = []
	for attempt in want * 30:
		if spots.size() >= want:
			break
		var p := z.random_point(_rng)
		var nav := NavigationServer3D.map_get_closest_point(map, p)
		if Vector2(nav.x - p.x, nav.z - p.z).length() > 1.5 or !z.contains(nav) or absf(nav.y - p.y) > 0.75:
			continue
		if _crowded(nav) or spots.any(func(s): return s.distance_to(nav) < SPAWN_CLEARANCE):
			continue   # KI-047: each restored body on a spot of its own
		spots.append(nav)
	if spots.is_empty():
		var c := NavigationServer3D.map_get_closest_point(map, z.global_position - Vector3(0, z.size.y * 0.5, 0))
		if z.contains(c) and !_crowded(c):
			spots.append(c)
	for i in mini(want, spots.size()):   # KI-047: never two on one spot; the rest stay stored for later
		if spawn_at(spots[i], z.zone_id):
			n += 1
	if n < want:
		stored[z.zone_id] = want - n
	return n


func zone(zone_id: StringName) -> InfectedSpawnZone:
	for z in zones:
		if z.zone_id == zone_id:
			return z
	return null


func is_cleared(zone_id: StringName) -> bool:
	return bool(zone_state.get(zone_id, {}).get("cleared", false))


#region Tick
func _tick() -> void:
	var t0 := Time.get_ticks_usec()
	ticks += 1
	play_time += TICK
	if _player == null or !is_instance_valid(_player) or !_player.is_inside_tree():
		_player = get_tree().get_first_node_in_group(&"Player") as Node3D
	if _player == null:
		return
	_update_respawns()
	if auto_spawn and !hushed and !GameMode.is_free_roam() and !zones.is_empty():
		_zone_cursor = (_zone_cursor + 1) % zones.size()
		_try_spawn(zones[_zone_cursor])
	var ppos := _player.global_position
	var i := managed.size() - 1
	while i >= 0:
		var inf := managed[i]
		if !is_instance_valid(inf) or inf.get_parent() == pool:
			managed.remove_at(i)
			i -= 1
			continue
		var d := inf.global_position.distance_to(ppos)
		# Alerted on the player it stays (no shaking a pursuer off); one hunting a survivor far from the
		# player goes back to the pool like any other (WP-052/053: off-screen fights are not simulated).
		var hunting_player := inf.perception.state == Perception.Alert.ALERTED and inf.perception.target == _player
		if !inf.is_dead and d > despawn_distance and !hunting_player and !_seen(inf.global_position + Vector3(0, 1.2, 0)):
			var zs := zone(inf.get_meta(&"spawn_zone", &""))
			if zs and zs.store_on_despawn:
				stored[zs.zone_id] = int(stored.get(zs.zone_id, 0)) + 1
			_despawn(inf)
		elif d < full_distance:
			inf.set_lod(Infected.Lod.FULL)
		elif d < reduced_distance:
			inf.set_lod(Infected.Lod.REDUCED)
		else:
			inf.set_lod(Infected.Lod.FROZEN)
		i -= 1
	last_tick_usec = Time.get_ticks_usec() - t0


func _update_respawns() -> void:
	for z in zones:
		var st : Dictionary = zone_state[z.zone_id]
		if st.cleared and z.respawn == InfectedSpawnZone.Respawn.AFTER_TIME and play_time - float(st.cleared_at) >= z.respawn_minutes * 60.0:
			st.cleared = false
			st.killed = 0


## A scene that wants the street to itself (Penglai's people come to talk): nobody new comes while [param on], and those about go, but for who is
## after Zhen already or stands in his sight.
func hush(on: bool) -> void:
	hushed = on
	if !on or _player == null or !is_instance_valid(_player) or !_player.is_inside_tree():
		return
	for inf in managed.duplicate():
		if is_instance_valid(inf) and inf.get_parent() != pool and !inf.is_dead and inf.perception.state != Perception.Alert.ALERTED and !_seen(inf.global_position + Vector3(0, 1.2, 0)):
			_despawn(inf)


## True if the player can see [param point]: in the camera frustum with a clear line on the world layer.
func _seen(point: Vector3) -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null or !cam.is_position_in_frustum(point):
		return false
	var q := PhysicsRayQueryParameters3D.create(cam.global_position, point, 1)
	if _player is CollisionObject3D:
		q.exclude = [(_player as CollisionObject3D).get_rid()]
	return cam.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _zone_can_spawn(z: InfectedSpawnZone) -> bool:
	var st : Dictionary = zone_state[z.zone_id]
	if !z.enabled or !z.is_inside_tree() or st.cleared or z.alive + int(stored.get(z.zone_id, 0)) >= z.max_count or alive_total >= global_budget:
		return false
	if z.group != &"" and group_caps.has(z.group) and group_alive(z.group) >= int(group_caps[z.group]):
		return false
	if z.respawn != InfectedSpawnZone.Respawn.AFTER_TIME and int(st.killed) + z.alive + int(stored.get(z.zone_id, 0)) >= z.max_count:
		return false   # NEVER / ON_THREAT: only the remaining count
	return z.global_position.distance_to(_player.global_position) <= activation_radius


## Living infected across the zones of [param group] (WP-125).
func group_alive(group: StringName) -> int:
	var n := 0
	for z in zones:
		if z.group == group:
			n += z.alive
	return n


## A stored infected (WP-048) may come back: the zone is on, under its count and the budget, and near.
func _zone_can_restore(z: InfectedSpawnZone) -> bool:
	return z.enabled and z.is_inside_tree() and z.alive < z.max_count and alive_total < global_budget \
		and z.global_position.distance_to(_player.global_position) <= activation_radius


func _try_spawn(z: InfectedSpawnZone) -> void:
	var from_store := int(stored.get(z.zone_id, 0)) > 0
	if from_store:
		if !_zone_can_restore(z):
			return
	elif !_zone_can_spawn(z):
		return
	var map := z.get_world_3d().navigation_map
	for attempt in 4:
		var p := z.random_point(_rng)
		var nav := NavigationServer3D.map_get_closest_point(map, p)
		if nav == Vector3.ZERO or Vector2(nav.x - p.x, nav.z - p.z).length() > 1.5 or !z.contains(nav):
			continue
		if absf(nav.y - p.y) > 0.75:
			continue   # on the zone's floor (navmesh up to 0.5 m above it), not on a desk or a car roof (WP-048)
		if nav.distance_to(_player.global_position) < maxf(min_spawn_distance, keep_off) or SafeZone.is_safe(get_tree(), nav):
			continue
		if _seen(nav + Vector3(0, 1.2, 0)) or _seen(nav + Vector3(0, 0.3, 0)):
			continue
		if _crowded(nav):
			continue   # KI-047: bodies spawned into each other are thrown apart, sometimes hundreds of metres
		spawn_at(nav, z.zone_id)
		if from_store:
			stored[z.zone_id] = int(stored[z.zone_id]) - 1
			if int(stored[z.zone_id]) <= 0:
				stored.erase(z.zone_id)
		return
#endregion


#region Spawning, despawning, kills
## KI-047 (WP-097): the least distance between a new body and a live infected (their capsules are 0.7 m wide).
const OWN_PLACE := 0.55        # infected spawn no nearer to one another than this
const SPAWN_CLEARANCE := 0.9


## True if a live infected stands within SPAWN_CLEARANCE of [param at].
func _crowded(at: Vector3) -> bool:
	return !EntityRegistry.get_in_radius(&"infected", at, SPAWN_CLEARANCE).is_empty()


## Spawns one infected at [param position] (on the navmesh). Console hook; ignores budgets.
func spawn_at(position: Vector3, zone_id := &"") -> Infected:
	var z := zone(zone_id)
	position = _own_place(position)
	var inf := pool.acquire(get_parent(), Transform3D(Basis(), position + Vector3(0, 0.1, 0))) as Infected
	if inf == null:
		return null
	var want : InfectedSettings = z.settings if z and z.settings else WALKER
	if inf.settings != want:
		inf.settings = want
		inf.apply_settings()   # a pooled body takes the zone's variant, or back to a walker (WP-026)
	inf.set_meta(&"spawn_zone", zone_id)
	if !inf.infected_died.is_connected(_on_infected_died):
		inf.infected_died.connect(_on_infected_died)
	inf.set_lod(Infected.Lod.FULL)
	managed.append(inf)
	alive_total += 1
	if z:
		z.alive += 1
	infected_spawned.emit(inf, zone_id)
	return inf


## [param at], or the nearest walkable place beside it when another infected stands right there (WP-196: two bodies in
## one place push each other up, a body's height a step, out of sight for good: a wave from one point lost some).
func _own_place(at: Vector3) -> Vector3:
	var taken := func(q: Vector3) -> bool:
		for o in managed:
			if is_instance_valid(o) and o.is_inside_tree() and !o.is_dead and absf(o.global_position.y - q.y) < 1.8 \
					and Vector2(o.global_position.x - q.x, o.global_position.z - q.z).length() < OWN_PLACE:
				return true
		return false
	if !taken.call(at):
		return at
	var map := (get_parent() as Node3D).get_world_3d().navigation_map if get_parent() is Node3D else RID()
	for ring in [0.8, 1.6, 2.4]:
		for k in 8:
			var q : Vector3 = at + Vector3(ring, 0, 0).rotated(Vector3.UP, TAU * k / 8.0)
			if map.is_valid():
				var on := NavigationServer3D.map_get_closest_point(map, q)
				if on.distance_to(q) > 0.6:
					continue
				q = on
			if !taken.call(q):
				return q
	return at + Vector3(0.1, 0, 0)   # nowhere free: at least not the very same place


## Puts one of them away, as if it had wandered off (StreetDirector makes room with it). Not a kill.
func send_away(inf: Infected) -> void:
	managed.erase(inf)
	_despawn(inf)


func _despawn(inf: Infected) -> void:
	_forget_alive(inf)
	infected_despawned.emit(inf)
	ObjectPool.release_node(inf)


## Takes the infected of the zones away within [param radius] of [param at] (WP-242: where the player wakes after a death). What the story
## has placed itself (no zone) stays: it may be counting them.
func clear_round(at: Vector3, radius: float) -> int:
	var n := 0
	for inf in managed.duplicate():
		if is_instance_valid(inf) and inf.is_inside_tree() and !inf.is_dead and StringName(inf.get_meta(&"spawn_zone", &"")) != &"" and inf.global_position.distance_to(at) < radius:
			managed.erase(inf)
			_despawn(inf)
			n += 1
	return n


func _forget_alive(inf: Infected) -> void:
	alive_total = maxi(alive_total - 1, 0)
	var z := zone(inf.get_meta(&"spawn_zone", &""))
	if z:
		z.alive = maxi(z.alive - 1, 0)


func _on_infected_died(inf: Infected, _info: DamageInfo) -> void:
	_forget_alive(inf)
	var zid : StringName = inf.get_meta(&"spawn_zone", &"")
	if !zone_state.has(zid):
		return
	var st : Dictionary = zone_state[zid]
	st.killed = int(st.killed) + 1
	var z := zone(zid)
	if z and !st.cleared and int(st.killed) >= z.max_count:
		st.cleared = true
		st.cleared_at = play_time
		zone_cleared.emit(zid)


## Kills every managed living infected (console hook).
func kill_all() -> int:
	var n := 0
	for inf in managed.duplicate():
		if is_instance_valid(inf) and !inf.is_dead and inf.get_parent() != pool:
			inf.damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
			n += 1
	return n


## Region threat rose (WP-067 hordes, scripted events): ON_THREAT zones refill.
func raise_threat() -> void:
	for z in zones:
		if z.respawn == InfectedSpawnZone.Respawn.ON_THREAT:
			zone_state[z.zone_id].cleared = false
			zone_state[z.zone_id].killed = 0
#endregion


#region Save provider
func get_save_key() -> String:
	return RegionManager.scoped_key(SAVE_KEY)   # one per region (WP-062): "population@taipei"


func get_save_priority() -> int:
	return 0


func get_save_data() -> Variant:
	var zs := {}
	for k in zone_state:
		zs[String(k)] = zone_state[k].duplicate()
	var st := {}
	for k in stored:
		st[String(k)] = int(stored[k])
	return {"play_time": play_time, "zones": zs, "stored": st}


func apply_save_data(data: Variant) -> void:
	if typeof(data) != TYPE_DICTIONARY:
		return
	play_time = float(data.get("play_time", 0.0))
	var zs : Dictionary = data.get("zones", {})
	for k in zs:
		zone_state[StringName(k)] = {"killed": int(zs[k].get("killed", 0)), "cleared": bool(zs[k].get("cleared", false)), "cleared_at": float(zs[k].get("cleared_at", 0.0))}
	stored.clear()
	var st : Dictionary = data.get("stored", {})
	for k in st:
		stored[StringName(k)] = int(st[k])
#endregion


## Sleep (WP-044): cleared zones count the skipped time towards their respawn.
func on_time_skip(_hours: float, real_seconds: float) -> void:
	play_time += real_seconds
