class_name PenglaiGuard
extends AIAgent
## WP-144: Penglai Security (bible section 6): armed, professional, the main human enemy. A guard holds a
## post or walks a patrol; hears and investigates; on sight it radios the others in range and fights with
## a rifle; when it loses the player it pushes to the last known position, then searches, then goes back.
## - Senses: the infected's [Perception] with its own settings (guard_senses.tres: further, wider, quicker).
## - The rifle: bursts of [member burst] shots [member burst_interval] s apart, [member burst_pause] s
##   between bursts, [constant RELOAD_TIME] s after [constant MAGAZINE] shots, after [member reaction_time] s on first sight. Each shot needs a clear line from the
##   muzzle; it hits by chance (accuracy falls with distance, a running target, darkness) for
##   [member weapon_damage] bullet damage. Tracer, muzzle flash, a gunshot noise (the infected hear it)
##   and sound.
## - Hit zones as the infected's (head x2, x3 for bullets; limbs x0.6); a hit from anywhere alerts it
##   towards the player. Dead: drops 9 mm ammunition (and a bandage half the time); [signal guard_died].
## - Free roam: a guard never fights (no pressure in free roam).
## Stage 2 (checkpoint 0112):
## - Infected: a guard watches for infected within [member infected_range] (a clear line from its eyes) and
##   shoots them, the player first unless an infected is close; the infected go for guards too.
## - [member save_id]: a dead guard sets flag penglai_dead_<save_id>; sites don't place it again.
## - Hurt below half health, it falls back away from whoever hurt it before fighting on.
## WP-055 (D-141): [member faction]. Whether a guard fights the player depends on the standing with it (Factions):
## hostile, as before (its territory if it has one, else anywhere); wary or neutral, only inside its territory
## (never without one); friendly or trusted, only once provoked. The player's first hit on a guard costs
## FactionDefinition.attack_penalty, a kill kill_penalty. Penglai stays hostile (D-141), so Penglai's guards
## behave exactly as before; the Port Authority's and the Harbour Crew's (WP-081) use the same body.

signal guard_died(guard: PenglaiGuard)
signal shot_fired(hit: bool)

enum Mode { POST, PATROL, INVESTIGATE, COMBAT, SEARCH, DEAD }
const CATEGORIES := [&"ai", &"penglai"]
const HIT_LAYER := 8
const MAGAZINE := 30
const RELOAD_TIME := 2.1
const SHOT_SOUND := preload("res://assets/Audio/Generated/rifle_shot.wav")
const ZONE_BONES := {
	&"head": [["head", 0.24, 0.2]],
	&"torso": [["chest", 0.26, 0.1], ["hips", 0.22, 0.05]],
	&"limb": [["upperleg.l", 0.11, 0.15], ["upperleg.r", 0.11, 0.15], ["upperarm.l", 0.09, 0.12], ["upperarm.r", 0.09, 0.12]],
}

@export var weapon_damage := 8.0
@export var burst := 3
@export var burst_interval := 0.14
@export var burst_pause := 1.3
@export var reaction_time := 0.7
@export var max_range := 40.0
@export_range(0.0, 1.0) var base_accuracy := 0.72
## Patrol points (world); empty: the guard holds its post, facing [member post_facing].
@export var patrol : PackedVector3Array = PackedVector3Array()
@export var post_facing := Vector3(0, 0, -1)
## Guards within this range hear a spotting guard's radio call and come.
@export var radio_range := 30.0
## Infected within this range in plain sight are shot.
@export var infected_range := 20.0
## Set by the site that places the guard: its death is remembered (flag penglai_dead_<save_id>).
@export var save_id := ""
## Set by the site (WP-076 stage 5): the ground it guards (x, z). A player seen outside it is watched, not
## shot, until they come in or hurt a guard. Empty: anywhere.
@export var territory := Rect2()
var provoked := false   # hurt by the player: territory no longer matters
## The faction the guard belongs to (WP-055): its standing decides whether it fights the player. Radio calls
## and "man down" go only to guards of the same faction.
@export var faction : StringName = &"penglai"
## WP-081: once this story flag is set (Colonel Ho's check passed), the guard lets the player be unless they
## provoke it or its faction turns hostile. Empty: no pass.
@export var pass_flag := ""
## WP-081 stage 2: held back by a story scene (Victor's men while he talks): no fighting the player until the
## director lets go (or the player provokes it), whatever the faction's standing.
@export var hold_fire := false

var humanoid : HumanoidCharacter
var health : CogitoHealthAttribute
var damageable : Damageable
var perception : Perception
var mode : Mode = Mode.POST
var is_dead := false
var target : Node3D
var post := Vector3.ZERO
var shots := 0
var hits := 0
var hit_zones : Array[Area3D] = []
var _burst_left := 0
var _reload_at := MAGAZINE
var _shot_timer := 0.0
var _lost := 0.0
var _no_line := 0.0   # seen, but no clear shot (a railing, a car between): it moves to get one
var _mode_time := 0.0
var _patrol_i := 0
var _wait := 0.0
var _bark_ready_ms := 0
var _gun : AudioStreamPlayer3D
var _voice : AudioStreamPlayer3D
var _scan := 0.0
var _fallback_ready_ms := 0
var _fallback_left := 0.0   # falling back (game seconds left): moving, not shooting
var _player_target : Node3D


func _enter_tree() -> void:
	if !is_dead:
		EntityRegistry.register(self, CATEGORIES)


func _ready() -> void:
	if settings == null or !(settings is InfectedSettings):
		settings = load("res://game/characters/penglai/guard_senses.tres")
	super()
	add_to_group(&"penglai_guard")
	# The agent scene's generic state machine (Idle -> Wander) would walk the guard off its post: the guard
	# runs its own modes instead.
	var sm := get_node_or_null(^"StateMachine")
	if sm:
		sm.process_mode = Node.PROCESS_MODE_DISABLED
	humanoid = $Model/Humanoid
	health = $Health
	damageable = $Damageable
	var s := settings as InfectedSettings
	health.set_attribute(s.max_health, s.max_health)
	humanoid.stagger_damage = s.stagger_damage
	humanoid.tint = s.tint
	if humanoid.catalog_id != s.catalog_id:
		humanoid.catalog_id = s.catalog_id
	humanoid.visual.model_changed.connect(func(_m): _build_hit_zones())
	_build_hit_zones()
	damageable.died.connect(_on_died)
	damageable.damaged.connect(_on_damaged)
	perception = Perception.new()
	perception.name = "Perception"
	add_child(perception)
	perception.target_spotted.connect(_on_spotted)
	perception.noise_heard.connect(_on_noise)
	_gun = AudioStreamPlayer3D.new()
	_gun.stream = SHOT_SOUND
	_gun.bus = &"World"   # WP-092: a shot rings in the street or the hall
	_gun.unit_size = 12.0
	_gun.max_polyphony = 3
	_gun.position = Vector3(0, 1.4, 0)
	add_child(_gun)
	_voice = AudioStreamPlayer3D.new()
	_voice.unit_size = 8.0
	_voice.max_db = 0.0
	_voice.position = Vector3(0, 1.6, 0)
	add_child(_voice)
	(func(): post = global_position).call_deferred()
	if GameMode.is_free_roam():
		perception.set_active(false)


func current_mode() -> String:
	return Mode.keys()[mode]


## Whether the guard with [param id] was killed in this game (sites skip placing it).
static func is_dead_saved(tree: SceneTree, id: String) -> bool:
	var mm := tree.root.get_node_or_null(^"MissionManager")
	return id != "" and mm != null and bool(mm.get_flag("penglai_dead_" + id, false))


func _set_mode(m: Mode) -> void:
	if mode == Mode.DEAD:
		return
	mode = m
	_mode_time = 0.0
	_wait = 0.0
	if humanoid:
		humanoid.set_stance(&"aim" if m in [Mode.COMBAT, Mode.SEARCH] else &"low")


#region Behaviour
func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_mode_time += delta
	_shot_timer -= delta
	_scan -= delta
	if _scan <= 0.0:
		_scan = 0.4
		_watch_infected()
	match mode:
		Mode.POST:
			if !patrol.is_empty():
				_set_mode(Mode.PATROL)
			elif !is_moving:
				_wait -= delta
				if post.distance_to(global_position) > 1.5 and _wait <= 0.0:
					move_to(post)   # back to the post (now and then: close enough counts)
					_wait = 3.0
				else:
					_turn_to(global_position + post_facing, delta)   # and face the way it watches
		Mode.PATROL:
			if !is_moving:
				_wait -= delta
				if _wait <= 0.0:
					_patrol_i = (_patrol_i + 1) % patrol.size()
					move_to(patrol[_patrol_i])
					_wait = randf_range(2.0, 4.0)
		Mode.INVESTIGATE:
			if !is_moving and _mode_time > 0.5:
				_wait += delta
				_turn_to(global_position + Vector3(sin(_mode_time), 0, cos(_mode_time)), delta)
				if _wait > (settings as InfectedSettings).investigate_linger:
					_back()
		Mode.COMBAT:
			_combat(delta)
		Mode.SEARCH:
			if !is_moving:
				_wait -= delta
				if _wait <= 0.0:
					move_to(get_random_reachable_point(perception.last_known_position, (settings as InfectedSettings).search_radius))
					_wait = randf_range(1.0, 2.5)
			if _mode_time > (settings as InfectedSettings).search_time:
				_bark("bark_penglai.search")
				_back()
	super(delta)


## The player is no longer to be fought (WP-081: Colonel Ho's pass): a guard fighting or hunting the player goes
## back to its post or patrol; one fighting infected carries on (without coming back for the player). Not once
## provoked.
func stand_down() -> void:
	if is_dead or provoked:
		return
	_player_target = null
	if target is Infected and is_instance_valid(target):
		return
	if mode in [Mode.COMBAT, Mode.SEARCH, Mode.INVESTIGATE]:
		target = null
		stop()
		_back()


func _back() -> void:
	perception.reset()
	_set_mode(Mode.PATROL if !patrol.is_empty() else Mode.POST)
	if patrol.is_empty():
		move_to(post)


func _combat(delta: float) -> void:
	if target == null or !is_instance_valid(target) or bool(target.get("is_dead")):
		if _player_target and is_instance_valid(_player_target) and target != _player_target and perception.has_last_known:
			target = _player_target   # the infected dealt with: back to the player
		else:
			_back()
			return
	if _fallback_left > 0.0:
		_fallback_left -= delta
		if is_moving:
			return   # falling back: keep moving
	var sees := (perception.can_see_target and perception.target == target) if target == _player_target else _sees(target)
	var d := global_position.distance_to(target.global_position)
	if sees:
		_lost = 0.0
		if d > max_range * 0.85:
			move_to(target.global_position, true)
		elif _no_line > 2.0 and !is_moving:
			var step := (target.global_position - global_position)
			step.y = 0.0
			move_to(global_position + step.normalized() * minf(5.0, step.length() * 0.5), true)
			_no_line = 0.0
		elif is_moving and _no_line <= 0.0:
			stop()
		_turn_to(target.global_position, delta)
		if _shot_timer <= 0.0 and d <= max_range:
			if _burst_left <= 0:
				_burst_left = burst
			_fire()
			_burst_left -= 1
			_shot_timer = burst_interval if _burst_left > 0 else burst_pause * randf_range(0.8, 1.3)
			if shots >= _reload_at:   # an empty magazine: the player's moment
				_reload_at = shots + MAGAZINE
				_burst_left = 0
				_shot_timer = RELOAD_TIME
				humanoid.play_action(&"reload")
				_bark("bark_penglai.reload")
	else:
		_lost += delta
		_burst_left = 0
		if _lost > 1.2 and !is_moving and perception.has_last_known:
			if global_position.distance_to(perception.last_known_position) > 2.0:
				move_to(perception.last_known_position, true)
				_bark("bark_penglai.move")
			else:
				_set_mode(Mode.SEARCH)
		if _lost > 12.0:
			_set_mode(Mode.SEARCH)


## Turns the model (the facing node) towards [param at] while standing.
func _turn_to(at: Vector3, delta: float) -> void:
	var node : Node3D = facing_node if facing_node else self
	var flat := at - global_position
	flat.y = 0.0
	if flat.length() < 0.05:
		return
	var yaw := atan2(-flat.x, -flat.z)
	node.rotation.y = rotate_toward(node.rotation.y, yaw, deg_to_rad((settings as InfectedSettings).turn_speed_deg) * delta)


## A clear line from the guard's eyes to [param n]'s chest, within sight range.
func _sees(n: Node3D) -> bool:
	var eye := global_position + Vector3(0, (settings as InfectedSettings).eye_height, 0)
	var at := n.global_position + Vector3(0, 1.1, 0)
	if eye.distance_to(at) > (settings as InfectedSettings).sight_range:
		return false
	var q := PhysicsRayQueryParameters3D.create(eye, at, 1)
	q.exclude = [get_rid(), (n as CollisionObject3D).get_rid()] if n is CollisionObject3D else [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## Infected in plain sight within [member infected_range]: shot. The player stays the target unless an
## infected is within 8 m.
func _watch_infected() -> void:
	if is_dead or GameMode.is_free_roam():
		return
	# A player seen outside the territory who has come in (the perception does not spot them again).
	# (is_instance_valid: during a scene change the player can be freed before the guard; WP-081's load test.)
	if mode != Mode.COMBAT and territory.has_area() and perception.can_see_target and is_instance_valid(perception.target) \
			and perception.target.is_in_group(&"Player") and trespassing(perception.target):
		_on_spotted(perception.target)
	if mode == Mode.COMBAT and target and is_instance_valid(target) and target is Infected and !bool(target.get("is_dead")):
		return
	var best : Node3D = null
	var best_d := infected_range
	for e in EntityRegistry.get_entities(&"infected"):
		var n := e as Node3D
		if n == null or !n.is_inside_tree() or bool(n.get("is_dead")):
			continue
		var d := n.global_position.distance_to(global_position)
		if d < best_d and _sees(n):
			best_d = d
			best = n
	if best == null:
		return
	if mode == Mode.COMBAT and target == _player_target and best_d > 8.0:
		return
	if mode != Mode.COMBAT:
		_shot_timer = reaction_time
	target = best
	if mode != Mode.COMBAT:
		_set_mode(Mode.COMBAT)
	_bark("bark_penglai.infected")


## Called by a guard that spotted the player (radio), or by the story.
func alert_to(at: Vector3, who: Node3D = null) -> void:
	if is_dead or GameMode.is_free_roam():
		return
	perception.notice_hit(at)
	if who:
		target = who
	_player_target = who if who else StoryKit.player(get_tree())
	if mode != Mode.COMBAT:
		target = _player_target
		_set_mode(Mode.COMBAT)
		_shot_timer = reaction_time + randf_range(0.0, 0.4)
		perception.has_last_known = true
		perception.last_known_position = at


func _on_spotted(t: Node3D) -> void:
	if is_dead or GameMode.is_free_roam() or t == null or !t.is_in_group(&"Player"):
		return
	if !trespassing(t):
		return   # seen on the street: watched (the territory check in _watch_infected picks it up when they come in)
	_player_target = t
	if mode != Mode.COMBAT or target is Infected:
		target = t
		_set_mode(Mode.COMBAT)
		_shot_timer = reaction_time
		_bark("bark_penglai.contact" if _roofed(t) else "bark_penglai.spot")
		for g in get_tree().get_nodes_in_group(&"penglai_guard"):
			if g != self and !g.is_dead and g.faction == faction and g.global_position.distance_to(global_position) < radio_range:
				g.alert_to(t.global_position, t)


## True if [param t] is where this guard fights them, by the standing with its faction (WP-055): hostile,
## inside its territory (if it has one) or anywhere; wary or neutral, inside its territory only; friendly or
## trusted, never. Anywhere once provoked.
func trespassing(t: Node3D) -> bool:
	if provoked:
		return true
	if hold_fire:
		return false
	var f := get_node_or_null(^"/root/Factions")
	var mm := get_node_or_null(^"/root/MissionManager")
	if pass_flag != "" and mm and mm.has_flag(pass_flag) and !(f and f.is_hostile(faction)):
		return false
	var inside := territory.has_area() and territory.has_point(Vector2(t.global_position.x, t.global_position.z))
	if f == null or f.fights_on_sight(faction):
		return inside or !territory.has_area()
	return inside and f.fights_in_territory(faction)


## Alarms and music (the garbage truck's Für Elise, a store's alarm) are the dead city's background: a
## guard does not leave its post for them. Anything else it goes to look at.
func _on_noise(e: NoiseEvent, _c: float) -> void:
	if is_dead or mode in [Mode.COMBAT, Mode.SEARCH] or GameMode.is_free_roam() or (e and e.type == NoiseEvent.Type.ALARM):
		return
	if perception.has_investigate:
		_set_mode(Mode.INVESTIGATE)
		move_to(perception.investigate_target)


func _on_damaged(info: DamageInfo) -> void:
	if is_dead:
		return
	var src = info.source if info else null
	if src is Infected and is_instance_valid(src):
		if mode != Mode.COMBAT or !(target and is_instance_valid(target) and _sees(target)):
			target = src
			_set_mode(Mode.COMBAT)
		_fall_back(src)
		return
	var p := StoryKit.player(get_tree())
	if p:
		if !provoked:   # the first hit on this guard costs standing with its faction
			_standing(&"attack")
		provoked = true
		alert_to(p.global_position, p)
		_fall_back(p)


## The player hurt ([param what] &"attack") or killed (&"kill") this guard: standing with its faction falls.
func _standing(what: StringName) -> void:
	var f := get_node_or_null(^"/root/Factions")
	var def : FactionDefinition = f.definition(faction) if f else null
	if def:
		f.change(faction, def.attack_penalty if what == &"attack" else def.kill_penalty, "a guard attacked" if what == &"attack" else "a guard killed")


## Below half health: back off 6 m from [param from], holding fire on the way.
func _fall_back(from: Node3D) -> void:
	if health.value_current > health.value_max * 0.5 or PlayClock.msec() < _fallback_ready_ms or from == null:
		return
	_fallback_ready_ms = PlayClock.msec() + 8000
	_fallback_left = 4.0
	var away := global_position - from.global_position
	away.y = 0.0
	if away.length() < 0.1:
		away = Vector3(1, 0, 0)
	move_to(get_random_reachable_point(global_position + away.normalized() * 6.0, 2.0), true)
	_shot_timer = maxf(_shot_timer, 1.2)
	_bark("bark_penglai.retreat")


## Whether [param n] is under a roof ("He's inside the building!").
func _roofed(n: Node3D) -> bool:
	var q := PhysicsRayQueryParameters3D.create(n.global_position + Vector3.UP * 1.2, n.global_position + Vector3.UP * 9.0, 1)
	return !get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _bark(id: String) -> void:
	if PlayClock.msec() < _bark_ready_ms:
		return
	var s := VoiceLibrary.stream(id)
	if s:
		_voice.stream = s
		_voice.play()
	_bark_ready_ms = PlayClock.msec() + 8000
#endregion


#region The rifle
func muzzle() -> Vector3:
	var node : Node3D = facing_node if facing_node else self
	var fwd := -node.global_transform.basis.z
	fwd.y = 0.0
	return global_position + Vector3(0, 1.35, 0) + fwd.normalized() * 0.6


## The chance that a shot at [param t] from [param dist] m hits.
func hit_chance(t: Node3D, dist: float) -> float:
	var acc := base_accuracy - dist * 0.01
	var v = t.get("velocity")
	if v is Vector3 and Vector2(v.x, v.z).length() > 3.0:
		acc -= 0.15
	acc -= 0.12 * (1.0 - perception.light_level())
	return clampf(acc, 0.08, 0.9)


func _fire() -> void:
	var from := muzzle()
	var aim := target.global_position + Vector3(0, 0.35, 0)   # the player's body is 1 m up: the chest
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, aim, 1)
	q.exclude = [get_rid(), (target as CollisionObject3D).get_rid()] if target is CollisionObject3D else [get_rid()]
	var block := space.intersect_ray(q)
	if !block.is_empty():
		_no_line += burst_pause   # no clear line: hold fire; after a while, move for one
		return
	_no_line = 0.0
	var dist := from.distance_to(aim)
	var hit := randf() < hit_chance(target, dist)
	var end := aim
	if hit:
		var info := DamageInfo.new(weapon_damage, DamageInfo.Type.BULLET, self)
		info.hit_position = aim
		info.direction = (aim - from).normalized()
		var dmg := Damageable.on(target)
		if dmg:
			dmg.apply_damage(info)
		hits += 1
	else:
		var side := (aim - from).cross(Vector3.UP).normalized()
		end = aim + side * randf_range(-1.4, 1.4) + Vector3(0, randf_range(-0.6, 0.9), 0)
		end = from + (end - from).normalized() * (dist + 15.0)
		var mq := PhysicsRayQueryParameters3D.create(from, end, 1)
		mq.exclude = [get_rid()]
		var mh := space.intersect_ray(mq)
		if !mh.is_empty():
			end = mh.position
	shots += 1
	humanoid.play_action(&"attack_1")
	var barrel : Variant = humanoid.visual.muzzle()   # seen from the barrel's end; reckoned from the chest
	_tracer(barrel if barrel != null and from.distance_to(barrel) < 1.2 else from, end)
	_gun.play()
	NoiseSystem.emit_noise(from, 45.0, 1.0, NoiseEvent.Type.GUNSHOT, self)
	shot_fired.emit(hit)


func _tracer(muzzle_at: Vector3, end: Vector3) -> void:
	GunFx.of(self, &"rifle").shot(muzzle_at, end - muzzle_at)
	# A streak along the middle of the shot's path: not from the muzzle, and stopping short of the target
	# (a line through the player's own view would fill the screen).
	var dir := (end - muzzle_at).normalized()
	var full := muzzle_at.distance_to(end)
	if full < 3.0:
		return
	var from := muzzle_at + dir * 1.0
	var to := end - dir * 1.8
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	var len_ := from.distance_to(to)
	bm.size = Vector3(0.01, 0.01, len_)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.85, 0.5)
	bm.material = m
	mi.mesh = bm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_parent().add_child(mi)
	mi.global_position = (from + to) * 0.5
	if len_ > 0.01:
		mi.look_at(to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)
	var tw := create_tween()
	tw.tween_interval(0.05)
	tw.tween_callback(mi.queue_free)
#endregion


#region Hit zones, death
func _zone_bone(sk: Skeleton3D, wanted: String) -> String:
	var low := "torso" if wanted == "chest" else wanted.to_lower()
	for i in sk.get_bone_count():
		if sk.get_bone_name(i).to_lower() in [wanted, low] or sk.get_bone_name(i).to_lower().replace("_", ".") == wanted:
			return sk.get_bone_name(i)
	return ""


func _build_hit_zones() -> void:
	for z in hit_zones:
		if is_instance_valid(z):
			z.queue_free()
	hit_zones.clear()
	var s := settings as InfectedSettings
	var sk := humanoid.visual.skeleton() if humanoid.visual else null
	for zone in ZONE_BONES:
		for b in ZONE_BONES[zone]:
			var parent : Node3D = self
			var offset : Vector3 = {&"head": Vector3(0, 1.7, 0), &"torso": Vector3(0, 1.15, 0), &"limb": Vector3(0, 0.5, 0)}[zone]
			var bone := _zone_bone(sk, String(b[0])) if sk else ""
			if bone != "":
				parent = BoneFollow.attach(sk, bone, "Zone_" + bone.replace(".", "_"))   # WP-175 (KI-048)
				offset = Vector3(0, b[2], 0)
			var area := Area3D.new()
			area.name = "HitZone_" + String(zone)
			area.collision_layer = HIT_LAYER
			area.collision_mask = 0
			area.monitoring = false
			var cs := CollisionShape3D.new()
			var sph := SphereShape3D.new()
			sph.radius = b[1]
			cs.shape = sph
			area.add_child(cs)
			area.position = offset
			var hz := HitZone.new()
			hz.zone = zone
			match zone:
				&"head":
					hz.multiplier = s.head_multiplier
					hz.type_multipliers = {"bullet": s.head_bullet_multiplier}
				&"limb":
					hz.multiplier = s.limb_multiplier
			area.add_child(hz)
			parent.add_child(area)
			hz.damageable_path = hz.get_path_to(damageable)
			hit_zones.append(area)
			if parent == self:
				break


func _on_died(info: DamageInfo) -> void:
	if is_dead:
		return
	is_dead = true
	mode = Mode.DEAD
	stop()
	perception.set_active(false)
	for z in hit_zones:
		if is_instance_valid(z):
			z.collision_layer = 0
	collision_layer = 0
	set_in_the_way(false)
	EntityRegistry.unregister(self)
	if save_id != "":
		var mm := get_node_or_null(^"/root/MissionManager")
		if mm:
			mm.set_flag("penglai_dead_" + save_id, true)
	var src = info.source if info else null
	if !(src is Infected) and (provoked or src == StoryKit.player(get_tree())):   # killed by the player
		_standing(&"kill")
	var at := global_position + Vector3(0, 0.3, 0)
	ItemDatabase.spawn_pickup(&"ammo_9mm", randi_range(6, 12), get_parent(), at + Vector3(0.4, 0, 0))
	if randf() < 0.5:
		ItemDatabase.spawn_pickup(&"bandage", 1, get_parent(), at + Vector3(-0.4, 0, 0.2))
	for g in get_tree().get_nodes_in_group(&"penglai_guard"):   # the nearest one of its faction calls it in
		if g != self and !g.is_dead and g.faction == faction and g.global_position.distance_to(global_position) < radio_range:
			g._bark("bark_penglai.down")
			break
	guard_died.emit(self)
#endregion
