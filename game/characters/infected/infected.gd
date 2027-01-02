class_name Infected
extends AIAgent
## Infected base character (WP-021, D-043): navigation body + animated catalog model + health through a
## Damageable + bone-attached hit zones + death/corpse handling, pool-safe.
## Senses: a [Perception] child (WP-022). Behaviour (WP-023): the StateMachine has the framework
## Idle/Wander plus Investigate, Chase, Search, Return, Stunned and Dead
## (game/characters/infected/states); this script routes perception, damage and death signals into
## transitions (no per-frame polling). Attacks come in WP-024.
## - Registers in EntityRegistry under &"ai" and &"infected" while alive and in the world (not while
##   parked in an ObjectPool); a corpse is unregistered.
## - Hit zones: Area3D on the AI layer (4) under nodes that follow bones (BoneFollow, WP-175), each tagged with a HitZone; weapons
##   query them with collide_with_areas and call Damageable.deal(collider, info).

signal infected_died(infected: Infected, info: DamageInfo)
signal corpse_removed(infected: Infected)
## An attack started (WP-024): "bite" or "swipe".
signal attack_started(kind: StringName)
## The hit check at the impact frame found the target (damage applied, possibly 0) or nothing.
signal attack_landed(target: Node3D, info: DamageInfo)
signal attack_missed()
## A bite that did damage: infection exposure for WP-031 (also visible as BITE damage on the target).
signal exposure(target: Node3D, amount: float)
## Chasing made no progress for blocked_time (a closed door or obstacle; WP-010/024 hook).
signal path_blocked(goal: Vector3)
## Thrown by a power (WP-105): the knockback arc started / ended.
signal flung(launch_velocity: Vector3)
signal landed_from_fling

const CATEGORIES := [&"ai", &"infected"]
## AI level of detail set by the PopulationManager (WP-025): FULL; REDUCED (perception 4x slower);
## FROZEN (processing off, like a sleeping DistanceActivator).
enum Lod { FULL, REDUCED, FROZEN }
const REDUCED_PERCEPTION_SCALE := 4.0
## Behaviour states that react to disturbances (WP-023).
const CALM_STATES := [&"Idle", &"Wander", &"Return", &"Follow"]
const HIT_LAYER := 8   # layer 4 "AI": hit-zone areas; the body is on this layer only too (D-047), so
                       # world rays (layer 1: sight, noise, aim) pass between infected
## Bones per zone on the shared KayKit rig: [bone, sphere radius, offset along the bone].
const ZONE_BONES := {
	&"head": [["head", 0.26, 0.22]],
	&"torso": [["chest", 0.24, 0.1], ["hips", 0.22, 0.05]],
	&"limb": [["upperarm.l", 0.09, 0.12], ["upperarm.r", 0.09, 0.12], ["lowerarm.l", 0.08, 0.12], ["lowerarm.r", 0.08, 0.12],
		["upperleg.l", 0.11, 0.15], ["upperleg.r", 0.11, 0.15], ["lowerleg.l", 0.09, 0.15], ["lowerleg.r", 0.09, 0.15]],
}

var humanoid : HumanoidCharacter
var _last_hurt_ms := 0
var damageable : Damageable
## WP-092: its voice and steps.
var voice : InfectedVoice
var health : CogitoHealthAttribute
var perception : Perception
var state_machine : StateMachine
var lod : Lod = Lod.FULL
var hit_zones : Array[Area3D] = []
var is_dead := false
var _life := 0   # bumps on every spawn/death so stale timers do nothing
var _body_layer := 0
var _body_mask := 0


func _enter_tree() -> void:
	if !is_dead and !(get_parent() is ObjectPool):
		EntityRegistry.register(self, CATEGORIES)


func _ready() -> void:
	if settings == null or !(settings is InfectedSettings):
		settings = load("res://game/characters/infected/walker.tres")
	super()
	# Spawners usually place the body after add_child: take home from the placed position.
	(func(): home_position = global_position).call_deferred()
	_body_layer = collision_layer
	_body_mask = collision_mask
	humanoid = $Model/Humanoid
	health = $Health
	damageable = $Damageable
	humanoid.visual.model_changed.connect(func(_m): _build_hit_zones())
	apply_settings()
	damageable.died.connect(_on_died)
	damageable.damage_filter = _spent_factor
	perception = Perception.new()
	perception.name = "Perception"
	perception.target_categories = [&"survivor", &"penglai"]   # WP-144: guards are prey too
	add_child(perception)
	state_machine = $StateMachine
	perception.state_changed.connect(_on_alert_changed)
	perception.noise_heard.connect(_on_noise)
	damageable.damaged.connect(_on_damaged)
	perception.target_spotted.connect(_on_target_spotted)
	path_blocked.connect(_on_path_blocked)
	# WP-092 stage 3: groans, screams, snarls, pain, death, and footsteps on the surface it walks.
	voice = InfectedVoice.new()
	voice.name = "Voice"
	add_child(voice)


func infected_settings() -> InfectedSettings:
	return settings as InfectedSettings


## Applies the variant in [member settings] (WP-026): health (full), stagger, model scale and tint,
## model, collider and hit zones. Called on ready and whenever a spawner gives a pooled body another
## variant ([PopulationManager]).
## PB-7's regrowth (WP-074, D-115): variants with regen_per_sec heal once left alone for regen_delay s.
func _regrow(delta: float) -> void:
	var s := infected_settings()
	if s.regen_per_sec <= 0.0 or is_dead or health == null or health.value_current >= health.value_max:
		return
	if PlayClock.msec() - _last_hurt_ms > int(s.regen_delay * 1000.0):
		health.add(s.regen_per_sec * delta)


func apply_settings() -> void:
	var s := infected_settings()
	health.set_attribute(s.max_health, s.max_health)
	humanoid.stagger_damage = s.stagger_damage
	humanoid.stagger_min_damage = s.stagger_min_damage
	humanoid.stagger_quick_damage = s.stagger_quick_damage
	humanoid.model_scale = s.model_scale
	humanoid.tint = s.tint
	_apply_collider(s)
	set_base_priority(s.avoidance_priority)   # WP-155: kept below the top while moving, the top when stopped
	var cs := get_node_or_null(^"CollisionShape3D") as CollisionShape3D
	if cs and cs.shape is CapsuleShape3D:
		nav_agent.radius = (cs.shape as CapsuleShape3D).radius + 0.05
	var looks : Array[StringName] = [s.catalog_id]
	looks.append_array(s.other_looks)
	if !looks.has(humanoid.catalog_id) or !_look_chosen:   # once for each body: a pooled one keeps its look
		_look_chosen = true
		var pick := looks[randi() % looks.size()]
		if humanoid.catalog_id == pick:
			_build_hit_zones()
		else:
			humanoid.catalog_id = pick   # rebuilds the hit zones when the model is in
	else:
		_build_hit_zones()


var _look_chosen := false


## This one looks like [param look] and nobody else (the Golden Harvest's crew, WP-210). Before it joins the tree; one of its variant's looks.
func keep_look(look: StringName) -> void:
	_look_chosen = true
	$Model/Humanoid.catalog_id = look


var _base_shape : CapsuleShape3D
var _base_shape_y := 0.0

func _apply_collider(s: InfectedSettings) -> void:
	var cs := get_node_or_null(^"CollisionShape3D") as CollisionShape3D
	if cs == null or !(cs.shape is CapsuleShape3D):
		return
	if _base_shape == null:
		_base_shape = cs.shape as CapsuleShape3D
		_base_shape_y = cs.position.y
	if s.collider_height <= 0.0 and s.collider_radius <= 0.0:
		cs.shape = _base_shape
		cs.position.y = _base_shape_y
		return
	var c := CapsuleShape3D.new()
	c.radius = s.collider_radius if s.collider_radius > 0.0 else _base_shape.radius
	c.height = maxf(s.collider_height if s.collider_height > 0.0 else _base_shape.height, c.radius * 2.0)
	cs.shape = c
	cs.position.y = c.height * 0.5


## Top of the body collider above the feet (tests, AI clearance).
func body_height() -> float:
	var cs := get_node_or_null(^"CollisionShape3D") as CollisionShape3D
	if cs and cs.shape is CapsuleShape3D:
		return cs.position.y + (cs.shape as CapsuleShape3D).height * 0.5
	return 0.0


#region Hit zones
## The skeleton's bone for a hit-zone bone name: exact, then any case, then the Quaternius rig's names
## (WP-135: "chest" is "Torso"). "" if the rig has none.
const ZONE_ALIASES := {"chest": "torso", "body": "hips"}

func _zone_bone(sk: Skeleton3D, wanted: String) -> String:
	if sk.find_bone(wanted) >= 0:
		return wanted
	var low := String(ZONE_ALIASES.get(wanted.to_lower(), wanted.to_lower()))
	for i in sk.get_bone_count():
		if sk.get_bone_name(i).to_lower() == low:
			return sk.get_bone_name(i)
	return ""


func _build_hit_zones() -> void:
	for z in hit_zones:
		if is_instance_valid(z):
			z.queue_free()
	hit_zones.clear()
	var s := infected_settings()
	var sk := humanoid.visual.skeleton()
	for zone in ZONE_BONES:
		for b in ZONE_BONES[zone]:
			var parent : Node3D
			var offset := Vector3(0, b[2], 0)
			var bone := _zone_bone(sk, String(b[0])) if sk else ""
			if bone != "":
				parent = BoneFollow.attach(sk, bone, "Zone_" + bone.replace(".", "_"))   # WP-175 (KI-048)
			else:
				parent = self   # placeholder model: fixed heights on the body
				offset = {&"head": Vector3(0, 1.6, 0), &"torso": Vector3(0, 1.1, 0), &"limb": Vector3(0, 0.5, 0)}[zone] * s.model_scale
			var area := Area3D.new()
			area.name = "HitZone_" + String(zone)
			area.collision_layer = HIT_LAYER
			area.collision_mask = 0
			area.monitoring = false
			area.monitorable = true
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
				_:
					hz.multiplier = 1.0
			area.add_child(hz)
			parent.add_child(area)
			hz.damageable_path = hz.get_path_to(damageable)
			hit_zones.append(area)
			if parent == self:
				break   # one zone per kind on a placeholder


func set_hit_zones_enabled(on: bool) -> void:
	for z in hit_zones:
		z.collision_layer = HIT_LAYER if on else 0
#endregion


#region The weak moment (WP-250)
var _spent_until := 0.0


## It has struck (InfectedAttackState): bent over for a moment, if it is one of those that tire (InfectedSettings.spent_time).
func spend() -> void:
	var s := infected_settings()
	if s.spent_time <= 0.0 or is_dead:
		return
	_spent_until = PlayClock.seconds() + s.spent_time
	humanoid.steady_until = 0.0
	humanoid.bow(0.28, s.spent_time)


func is_spent() -> bool:
	return PlayClock.seconds() < _spent_until


func _spent_factor(_info: DamageInfo) -> float:
	return infected_settings().spent_damage if is_spent() else 1.0
#endregion


#region AI level of detail (WP-025)
func set_lod(t: Lod) -> void:
	if t == lod:
		return
	lod = t
	match t:
		Lod.FULL:
			process_mode = Node.PROCESS_MODE_INHERIT
			perception.interval_scale = 1.0
		Lod.REDUCED:
			process_mode = Node.PROCESS_MODE_INHERIT
			perception.interval_scale = REDUCED_PERCEPTION_SCALE
		Lod.FROZEN:
			process_mode = Node.PROCESS_MODE_DISABLED
#endregion


#region Group alerting (WP-027, D-064)
## Global bound on screams: at most MAX_SCREAMS within SCREAM_WINDOW_MS (a crowd spotting the player
## at once does not make a wall of noise).
const MAX_SCREAMS := 3
const SCREAM_WINDOW_MS := 4000
static var _scream_times : Array[int] = []
var _last_scream_ms := -1000000
var screams := 0
signal screamed


## Screams if it sees the player now, has a voice, is off cooldown and the global bound allows it.
func try_scream() -> bool:
	var s := infected_settings()
	var now := PlayClock.msec()
	if is_dead or s.scream_radius <= 0.0 or !perception.can_see_target:
		return false
	if now - _last_scream_ms < int(s.scream_cooldown * 1000.0):
		return false
	_scream_times = _scream_times.filter(func(t): return now - t < SCREAM_WINDOW_MS)
	if _scream_times.size() >= MAX_SCREAMS:
		return false
	_scream_times.append(now)
	_last_scream_ms = now
	screams += 1
	NoiseSystem.emit_noise(perception.eye_position(), s.scream_radius, s.scream_loudness, NoiseEvent.Type.SCREAM, self)
	screamed.emit()
	return true


func _on_target_spotted(_t: Node3D) -> void:
	try_scream()


## Tests: forget the global scream history.
static func reset_scream_bound() -> void:
	_scream_times.clear()
#endregion


#region Doors (WP-010)
## Reach (m) within which a blocking closed door is attacked.
const DOOR_REACH := 2.2


## Stuck while chasing: a closed breakable survival door within reach, roughly towards the goal, is
## smashed (BreakDoor state).
func _on_path_blocked(goal: Vector3) -> void:
	if is_dead or current_state() != &"Chase":
		return
	var d := blocking_door(goal)
	if d:
		_go(&"BreakDoor", {"door": d})


## At a shut door on its way to somebody it stays, and breaks it down (0251: 0250's way round corners sent it off along the wall).
func _means_to_stay() -> bool:
	return current_state() == &"Chase" and blocking_door(nav_agent.target_position) != null


func blocking_door(goal: Vector3) -> SurvivalDoor:
	var best : SurvivalDoor
	var best_d := DOOR_REACH
	var to_goal := goal - global_position
	to_goal.y = 0.0
	for n in get_tree().get_nodes_in_group(&"survival_door"):
		var d := n as SurvivalDoor
		if d == null or d.is_open or d.is_broken or !d.breakable:
			continue
		var c := d.global_position + d.global_transform.basis.z * 0.5
		var off := c - global_position
		off.y = 0.0
		var dist := off.length()
		if dist < best_d and (to_goal.length() < 0.5 or off.dot(to_goal) > 0.0):
			best = d
			best_d = dist
	return best
#endregion


#region Behaviour routing (WP-023)
func current_state() -> StringName:
	return state_machine.get_current_state_name()


func _go(state_name: StringName, data := {}) -> void:
	if !is_dead and state_machine.states.has(state_name) and state_machine.process_mode != Node.PROCESS_MODE_DISABLED:
		state_machine.transition_to(state_name, data)


func _on_alert_changed(old: int, new: int) -> void:
	var cur := current_state()
	if is_dead or cur == &"Stunned":
		return
	if new == Perception.Alert.ALERTED:
		if cur != &"Chase":
			_go(&"Chase")
	elif old == Perception.Alert.ALERTED:
		if cur == &"Chase" or cur == &"Attack":
			_go(&"Search")
	elif new == Perception.Alert.SUSPICIOUS and cur in CALM_STATES:
		_go(&"Investigate", {"point": perception.investigate_target if perception.has_investigate else perception.last_known_position})


func _on_noise(_event: NoiseEvent, confidence: float) -> void:
	var cur := current_state()
	if is_dead:
		return
	if cur == &"Investigate":
		(state_machine.current_state as InfectedInvestigateState).retarget(perception.investigate_target)
	elif cur in CALM_STATES and confidence >= infected_settings().investigate_min_confidence:
		_go(&"Investigate", {"point": perception.investigate_target})


## Stuns it for [param seconds] without damage (WP-110 extinguisher spray); it then reacts to [param point].
func stun(seconds: float, point: Vector3) -> void:
	if is_dead:
		return
	perception.notice_hit(point)
	_go(&"Stunned", {"point": point, "time": seconds})


## Driven back by a blow or a shove (WP-244): [param metres] along [param way] for one of 100 health; who is heavier goes less far. It does not
## fall off anything by it, and dying it goes the same way.
func knock(way: Vector3, metres: float, after := 0.0) -> void:
	way.y = 0.0
	if way.length() < 0.01 or metres <= 0.0 or flying:
		return
	var m := metres * clampf(100.0 / maxf(infected_settings().max_health, 1.0), 0.3, 1.3)
	_knock = way.normalized() * m * 2.0 / KNOCK_TIME
	_knock_left = KNOCK_TIME
	_knock_wait = after
	_rest_frames = REST_CHECK_FRAMES      # (a body at rest would not look)


## Pushed off by his hands (WP-245): no harm, but it knows where he is, gives [param metres] of ground and has lost its footing for [param seconds] (0: it keeps it, and goes on with
## what it was doing). Shoved again soon after that it has braced itself: it gives a little ground and keeps its footing. Returns whether it lost it.
func shove(way: Vector3, metres: float, seconds: float, from: Vector3) -> bool:
	if is_dead or flying:
		return false
	var give := infected_settings().shove_give
	var braced := PlayClock.seconds() < _braced_until
	var falls := give >= 0.5 and seconds > 0.0 and !braced
	perception.notice_hit(from)
	if falls:
		_braced_until = PlayClock.seconds() + seconds + BRACED
		_go(&"Stunned", {"point": from, "time": seconds})
		humanoid.play_action(&"stagger")
	knock(way, metres * give * (0.4 if braced else 1.0) / clampf(100.0 / maxf(infected_settings().max_health, 1.0), 0.3, 1.3))      # (the same for all but those who give less)
	return falls


## How long after it has its footing back a shove does not take it again (s).
const BRACED := 3.5
const KNOCK_TIME := 0.24
var _knock := Vector3.ZERO
var _knock_left := 0.0
var _knock_wait := 0.0
var _braced_until := 0.0


func _knocked(delta: float) -> void:
	if _knock_wait > 0.0:
		_knock_wait -= delta
		velocity.x = 0.0
		velocity.z = 0.0
	else:
		var v := _knock * (_knock_left / KNOCK_TIME)
		_knock_left -= delta
		var ahead := global_position + _knock.normalized() * 0.45 + Vector3(0, 0.4, 0)
		if get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ahead, ahead + Vector3(0, -1.3, 0), 1, [get_rid()])).is_empty():
			_knock_left = 0.0      # nothing to stand on there
			v = Vector3.ZERO
		velocity.x = v.x
		velocity.z = v.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravity * delta
	move_and_slide()


## Away from whoever struck, and along with the blow.
func _way_of(info: DamageInfo) -> Vector3:
	var away := Vector3.ZERO
	if info.source is Node3D and (info.source as Node3D).is_inside_tree():
		away = global_position - (info.source as Node3D).global_position
		away.y = 0.0
	return away.normalized() * 0.8 + Vector3(info.direction.x, 0.0, info.direction.z) * 0.5


func _on_damaged(info: DamageInfo) -> void:
	if info.applied > 0.0 and info.push > 0.0:
		knock(_way_of(info), info.push, info.hold)
	if is_dead or info.applied <= 0.0:
		return
	_last_hurt_ms = PlayClock.msec()
	var point := global_position
	if info.source is Node3D and (info.source as Node3D).is_inside_tree():
		point = (info.source as Node3D).global_position
	elif info.hit_position != Vector3.ZERO:
		point = info.hit_position - info.direction * 5.0
	perception.notice_hit(point)
	var s := infected_settings()
	if humanoid.staggers(info):      # (the body has already played it: it hears of a hit first)
		if s.stagger_rest > 0.0:
			humanoid.steady_until = PlayClock.seconds() + s.stun_time + s.stagger_rest
		_go(&"Stunned", {"point": point})
	elif current_state() in CALM_STATES:
		_go(&"Investigate", {"point": point})
#endregion


#region Death and corpse
func _on_died(info: DamageInfo) -> void:
	if is_dead:
		return
	is_dead = true
	var rm := get_node_or_null(^"/root/RegionManager")
	if rm:
		rm.note_kill()   # WP-068: the region thins out
	_life += 1
	var life := _life
	if state_machine.states.has(&"Dead"):
		state_machine.transition_to(&"Dead")
	$StateMachine.process_mode = Node.PROCESS_MODE_DISABLED
	perception.set_active(false)
	stop()
	velocity = Vector3.ZERO
	current_speed = 0.0
	EntityRegistry.unregister(self)
	if !humanoid.is_dead:
		humanoid.die(randi() % 2)
	infected_died.emit(self, info)
	var s := infected_settings()
	await get_tree().create_timer(s.collision_off_delay).timeout
	if life != _life or !is_instance_valid(self):
		return
	collision_layer = 0
	set_in_the_way(false)
	collision_mask = 1   # keep resting on the ground
	set_hit_zones_enabled(false)
	await get_tree().create_timer(maxf(s.corpse_time - s.collision_off_delay, 0.0)).timeout
	if life != _life or !is_instance_valid(self):
		return
	corpse_removed.emit(self)
	ObjectPool.release_node(self)


#region Knockback arc (WP-105, D-083)
## In the air on a knockback arc.
var flying := false
## Highest point of the last arc above its start (tests read it).
var fling_peak := 0.0
var _fly_t := 0.0
var _fly_y0 := 0.0

const FLING_MAX_TIME := 4.0
const FLING_TUMBLE_SPEED := 9.0
const FLING_STUN := 1.2


## Throws the body along a ballistic arc with [param v] (powers, D-083: exaggerated knockback instead of
## ragdolls). It tumbles in the air; on landing a living infected is stunned for FLING_STUN seconds, a
## dead one stays a corpse where it fell.
func fling(v: Vector3) -> void:
	if !is_inside_tree():
		return
	stop()
	flying = true
	_fly_t = 0.0
	_fly_y0 = global_position.y
	fling_peak = 0.0
	if !is_dead:
		_go(&"Stunned", {"time": FLING_MAX_TIME + 1.0, "point": global_position - Vector3(v.x, 0, v.z).normalized() * 3.0})
	# After the state change: entering Stunned stops the body dead, which would cancel the throw's horizontal part
	# for one that was not already stunned (WP-108, found with Brute Shove's light damage).
	velocity = v
	flung.emit(v)


func _fly(delta: float) -> void:
	_fly_t += delta
	velocity.y -= _gravity * delta
	move_and_slide()
	fling_peak = maxf(fling_peak, global_position.y - _fly_y0)
	if humanoid:
		humanoid.rotation.x += FLING_TUMBLE_SPEED * delta
	if (_fly_t > 0.2 and is_on_floor()) or _fly_t > FLING_MAX_TIME:
		flying = false
		velocity = Vector3.ZERO
		if humanoid:
			humanoid.rotation = Vector3.ZERO
		if !is_dead:
			_go(&"Stunned", {"time": FLING_STUN, "point": global_position})
		landed_from_fling.emit()
#endregion


## Moved by an outside force this physics frame (WP-127 Tapioca Vortex): [param v] replaces its own
## steering for two frames; call it every frame to keep it moving. Stuns it while it lasts.
## WP-218: it does not go willingly. [param against]: the way it tries to get away: it turns there and runs, leaning into it, and is dragged
## backwards all the same; [param lifted]: off its feet it goes over and over, still running.
func push_external(v: Vector3, against := Vector3.ZERO, lifted := false) -> void:
	if is_dead or flying:
		return
	if _external_frames <= 0:
		stop()
		_go(&"Stunned", {"time": 1.0, "point": global_position})
	_external_v = v
	_external_frames = 2
	_struggle = Vector3(against.x, 0, against.z)
	_struggle_lifted = lifted


var _external_v := Vector3.ZERO
var _external_frames := 0
var _struggle := Vector3.ZERO
var _struggle_lifted := false
var _struggle_t := 0.0


## How it fights what drags it (see [method push_external]); each a little out of step with the next.
func _struggle_pose(delta: float) -> void:
	_struggle_t += delta
	var own := float(get_instance_id() % 17)
	if _struggle.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-_struggle.x, -_struggle.z) + sin(_struggle_t * 3.1 + own) * 0.35, clampf(delta * 7.0, 0.0, 1.0))
	if _struggle_lifted:
		humanoid.rotation.x += (3.4 + own * 0.12) * delta
		humanoid.rotation.z = lerp_angle(humanoid.rotation.z, 0.9 * sin(_struggle_t * 2.3 + own), clampf(delta * 5.0, 0.0, 1.0))
	else:
		humanoid.rotation.x = lerp_angle(humanoid.rotation.x, -0.42 + 0.16 * sin(_struggle_t * 8.0 + own), clampf(delta * 8.0, 0.0, 1.0))
		humanoid.rotation.z = sin(_struggle_t * 11.0 + own) * 0.24


func _physics_process(delta: float) -> void:
	_regrow(delta)
	if flying:
		_fly(delta)
		return
	if _external_frames > 0 and !is_dead:
		_external_frames -= 1
		velocity = _external_v
		move_and_slide()
		if humanoid:
			_struggle_pose(delta)
		if _external_frames == 0 and humanoid:
			humanoid.rotation = Vector3.ZERO
		return
	if _knock_left > 0.0:
		_knocked(delta)
		return
	if is_dead:
		# A corpse only falls; no steering. One lying on the floor checks it only now and then (WP-174).
		velocity.x = 0.0
		velocity.z = 0.0
		if rest_skip and _on_fixed_floor and is_on_floor() and _rest_frames < REST_CHECK_FRAMES:
			_rest_frames += 1
			velocity.y = 0.0
			return
		_rest_frames = 0
		velocity.y = 0.0 if is_on_floor() else velocity.y - _gravity * delta
		move_and_slide()
		_check_fixed_floor()
		return
	super(delta)
#endregion


#region Pool
func _on_pool_acquire() -> void:
	_life += 1
	flying = false
	_knock_left = 0.0
	_braced_until = 0.0
	if humanoid:
		humanoid.steady_until = 0.0
		humanoid.rotation = Vector3.ZERO
	lod = Lod.FULL
	perception.interval_scale = 1.0
	_rest_frames = 0
	_on_fixed_floor = false
	is_dead = false
	var s := infected_settings()
	health.set_attribute(s.max_health, s.max_health)
	damageable.revive()
	humanoid.revive()
	collision_layer = _body_layer
	set_in_the_way(true)
	collision_mask = _body_mask
	set_hit_zones_enabled(true)
	perception.reset()
	perception.set_active(true)
	velocity = Vector3.ZERO
	home_position = global_position
	stop()
	var sm := $StateMachine
	sm.process_mode = Node.PROCESS_MODE_INHERIT
	if sm.has_method("transition_to"):
		sm.transition_to(sm.initial_state.name)
	EntityRegistry.register(self, CATEGORIES)


func _on_pool_release() -> void:
	_life += 1
	perception.set_active(false)
	stop()
	EntityRegistry.unregister(self)
#endregion
