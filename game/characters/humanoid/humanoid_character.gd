class_name HumanoidCharacter
extends Node3D
## Animated humanoid for NPCs (WP-006, D-042): a catalog model ([HumanoidVisual]) driven by an
## AnimationTree built at runtime from logical clips, so any catalog character works.
## Tree: locomotion blend space (idle 0, walk 1, run 2) → time scale (playback speed matched to the
## body's speed) → one-shot "action" (attack, hit, stagger...) → transition "state" (alive / dead).
## Someone with a long gun (clips aim, aim_walk; WP-203) has two such blend spaces: held low, and shouldered ([method set_stance]).
## Driving:
## - Locomotion: a [LocomotionAnimator] on the body writes the blend position (the body's own one is
##   reused when present, e.g. on an [AIAgent]); how far each clip is blended in and how fast it plays is decided together here ([method gait]), so that the feet cover the ground he covers.
## - [method play_action] for attacks; a [Damageable] on the body plays hit / stagger and death itself.
## Variant hooks: [member catalog_id], [member model_scale], [member tint].

signal action_started(logical: StringName)
signal died()

const PARAM_LOCOMOTION := "parameters/locomotion/blend_position"
const PARAM_AIM := "parameters/locomotion_aim/blend_position"
const PARAM_STANCE := "parameters/stance/transition_request"
const PARAM_TALK := "parameters/talk_mix/blend_amount"
const PARAM_SPEED_SCALE := "parameters/locomotion_speed/scale"
const PARAM_ACTION_REQUEST := "parameters/action/request"
const PARAM_ACTION_ACTIVE := "parameters/action/active"
const PARAM_ACTION_SPEED := "parameters/action_speed/scale"
const PARAM_STATE := "parameters/state/transition_request"
const PARAM_STATE_CURRENT := "parameters/state/current_state"
const STATE_ALIVE := "alive"
const STATE_DEAD := "dead"

@export var catalog_id : StringName = &"character.humanoid_base":
	set(v):
		catalog_id = v
		if visual:
			visual.catalog_id = v
## Multiplies the catalog scale (runner/brute variants).
@export var model_scale := 1.0:
	set(v):
		model_scale = v
		_apply_variant()
## Multiplies every material's albedo (white = unchanged).
@export var tint := Color.WHITE:
	set(v):
		tint = v
		_apply_variant()
## Applied health at or above this plays "stagger" instead of "hit".
@export var stagger_damage := 25.0
## A hit flagged to stagger plays "stagger" only if it did at least this much (tough variants).
@export var stagger_min_damage := 0.0
## For quick blows by hand instead of [member stagger_damage]; 0 = the same (WP-244).
var stagger_quick_damage := 0.0
## Until then ([PlayClock]) no hit throws it out of its stride.
var steady_until := 0.0
var jolt : BodyJolt
var _hold := 0.0
var _action_speed := 1.0
@export var max_speed_scale := 1.85   # WP-168: the runner's 5.4 m/s on a 3 m/s run

## KI-087: how somebody goes from standing over walking to running.
const LONG_WALK := 1.35          ## a walk is a walk up to so many times its clip's speed, by quicker steps; from there on the run comes in
const FULL_RUN := 0.85           ## ... all of it at this part of the run clip's speed
const WIDE := 0.30               ## metres to each side that somebody who falls needs (WP-237)
const BEHIND := [0.30, 0.62]     ## ... and behind his feet: on his back, on his face
const EASE := 12.0               ## how quickly the legs take up a new speed (a second)
static var _runs := {}           # run clip -> the same in step with the walk

var visual : HumanoidVisual
var tree : AnimationTree
var body : CharacterBody3D
var locomotion : LocomotionAnimator
var damageable : Damageable
var is_dead := false
var current_action : StringName = &""
var stance := &"low"             # &"low" or &"aim"
## What the hands do while standing (WP-214, [method set_pose]): &"" nothing, &"talk", &"fold" (arms), &"phone".
var pose : StringName = &""
var _pose_mix := 0.0
var _pace := 0.0                 # his speed as the legs have it (m/s, at the size of the catalogue's model)
## The feet on the ground (WP-231), or null.
var ground : BodyGround
var _base_scale := Vector3.ONE


func _ready() -> void:
	visual = get_node_or_null("Visual") as HumanoidVisual
	if visual == null:
		visual = (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate()
		visual.name = "Visual"
		add_child(visual)
	visual.model_changed.connect(_on_model_changed)
	if visual.catalog_id != catalog_id or visual.model == null:
		visual.catalog_id = catalog_id
	else:
		_on_model_changed(visual.model)
	body = _find_body()
	if body:
		locomotion = body.get_node_or_null("LocomotionAnimator") as LocomotionAnimator
		if locomotion == null:
			locomotion = LocomotionAnimator.new()
			locomotion.name = "LocomotionAnimator"
			locomotion.body = body
			body.add_child.call_deferred(locomotion)
		locomotion.bob_target = null
		locomotion.animation_player = null
		locomotion.blend_parameter = PARAM_LOCOMOTION
		damageable = Damageable.on(body)
		if damageable:
			damageable.damaged.connect(_on_damaged)
			damageable.died.connect(func(i: DamageInfo): die(-1, i.direction if i else Vector3.ZERO))
	_hook_tree()


func _find_body() -> CharacterBody3D:
	var n := get_parent()
	while n:
		if n is CharacterBody3D:
			return n
		n = n.get_parent()
	return null


func _on_model_changed(_model: Node3D) -> void:
	_base_scale = visual.model.scale
	_build_tree()
	_apply_variant()
	_hook_tree()
	if ground:
		ground.queue_free()
		ground = null
	_stand_on_ground.call_deferred()


## Those who crawl have no feet to place.
func _stand_on_ground() -> void:
	if ground == null and is_inside_tree() and visual and visual.skeleton() and !visual.clip_name(&"walk").begins_with("Crawl"):
		ground = BodyGround.attach(self, self, visual.skeleton(), body if body else _find_body())


func _hook_tree() -> void:
	if locomotion == null:
		return
	locomotion.animation_tree = tree   # null for placeholders: the animator then does nothing
	if tree:
		locomotion.walk_speed = _clip_speed(&"walk")
		locomotion.run_speed = maxf(_clip_speed(&"run"), locomotion.walk_speed + 0.5)
		locomotion.blend_from_speed = func(_speed: float) -> float: return gait(_pace).x


#region Tree
func _clip_speed(logical: StringName) -> float:
	return float(visual.entry().get("clip_speeds", {}).get(String(logical), 1.5 if logical == &"walk" else 3.6))


## How somebody goes at [param speed] (m/s, at the size of the catalogue's model): x: the blend (0 idle, 1 walk, 2 run), y: how fast the walk clip plays (the run goes in step with it).
## Slower than the walk's own speed the steps are both shorter (part idle) and slower, each by the root, so that together they cover the ground once. (Both by the whole of it, as before, covered half
## the ground at half the speed: the feet had to be dragged, KI-087.)
func gait(speed: float) -> Vector2:
	var walk := _clip_speed(&"walk")
	var part := speed / maxf(walk, 0.01)
	if part <= 1.0:
		return Vector2(sqrt(part), sqrt(part))
	if part <= LONG_WALK or !_can_run():
		return Vector2(1.0, part)
	var run := _clip_speed(&"run")
	var t := clampf((part - LONG_WALK) / maxf(FULL_RUN * run / walk - LONG_WALK, 0.3), 0.0, 1.0)
	var beat := _length(&"walk") / maxf(_length(&"run"), 0.01)                # steps a second of the run against the walk's
	var covers := lerpf(walk, run / beat, t)                                  # with the walk clip at its own pace
	return Vector2(1.0 + t, minf(speed / covers, max_speed_scale * lerpf(1.0, beat, t)))


func _can_run() -> bool:
	return visual.has_clip(&"run") and visual.clip_name(&"run") != visual.clip_name(&"walk")


func _length(logical: StringName) -> float:
	return visual.animation_player.get_animation(visual.clip_name(logical)).length if visual.has_clip(logical) else 1.0


## The run in step with the walk: as long as it, and begun half a turn later (the walk's cycle begins with the left foot coming down, the run's with the right: blended, the legs worked against each other).
func _run_node() -> AnimationNodeAnimation:
	if !_can_run() or !visual.has_clip(&"walk"):
		return _anim_node(&"run")
	var name_ := visual.clip_name(&"run")
	var from := visual.animation_player.get_animation(name_)
	var long := _length(&"walk")
	var key := "%d %.4f" % [from.get_instance_id(), long]
	if !_runs.has(key):
		_runs[key] = _in_step(from, long)
	var lib : AnimationLibrary
	if visual.animation_player.has_animation_library(&"gait"):
		lib = visual.animation_player.get_animation_library(&"gait")
	else:
		lib = AnimationLibrary.new()
		visual.animation_player.add_animation_library(&"gait", lib)
	if !lib.has_animation(&"run"):
		lib.add_animation(&"run", _runs[key])
	var a := AnimationNodeAnimation.new()
	a.animation = &"gait/run"
	return a


static func _in_step(from: Animation, long: float) -> Animation:
	var out := Animation.new()
	out.length = long
	out.loop_mode = Animation.LOOP_LINEAR
	var n := maxi(roundi(from.length * 30.0), 8)
	for t in from.get_track_count():
		var kind := from.track_get_type(t)
		if !(kind in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]):
			continue
		var to := out.add_track(kind)
		out.track_set_path(to, from.track_get_path(t))
		var still := from.track_get_key_count(t) < 2
		for i in (1 if still else n + 1):
			var at := fposmod(float(i) / n + 0.5, 1.0) * from.length
			var when := long * i / n
			match kind:
				Animation.TYPE_POSITION_3D:
					out.position_track_insert_key(to, when, from.position_track_interpolate(t, at))
				Animation.TYPE_ROTATION_3D:
					out.rotation_track_insert_key(to, when, from.rotation_track_interpolate(t, at))
				Animation.TYPE_SCALE_3D:
					out.scale_track_insert_key(to, when, from.scale_track_interpolate(t, at))
	return out


func _anim_node(logical: StringName) -> AnimationNodeAnimation:
	var a := AnimationNodeAnimation.new()
	a.animation = visual.clip_name(logical) if visual.has_clip(logical) else visual.clip_name(&"idle")
	return a


func _build_tree() -> void:
	if tree:
		tree.queue_free()
		tree = null
	if visual.animation_player == null:
		return   # placeholder without animations
	var root := AnimationNodeBlendTree.new()
	var bs := AnimationNodeBlendSpace1D.new()
	bs.min_space = 0.0
	bs.max_space = 2.0
	bs.add_blend_point(_anim_node(&"idle"), 0.0)
	bs.add_blend_point(_anim_node(&"walk"), 1.0)
	bs.add_blend_point(_run_node(), 2.0)
	bs.sync = true                                # (all three go on, heard or not: walk and run stay in step)
	root.add_node(&"locomotion", bs, Vector2(0, 0))
	root.add_node(&"locomotion_speed", AnimationNodeTimeScale.new(), Vector2(200, 0))
	var aims := visual.has_clip(&"aim")
	if aims:
		var up := AnimationNodeBlendSpace1D.new()
		up.min_space = 0.0
		up.max_space = 2.0
		up.add_blend_point(_anim_node(&"aim"), 0.0)
		up.add_blend_point(_anim_node(&"aim_walk"), 1.0)
		up.add_blend_point(_run_node(), 2.0)
		up.sync = true
		root.add_node(&"locomotion_aim", up, Vector2(0, 150))
		var how := AnimationNodeTransition.new()
		how.xfade_time = 0.22
		how.input_count = 2
		how.set_input_name(0, "low")
		how.set_input_name(1, "aim")
		root.add_node(&"stance", how, Vector2(100, 50))
	if visual.has_clip(&"talk"):
		root.add_node(&"talk_anim", _anim_node(&"talk"), Vector2(250, 250))
		root.add_node(&"talk_mix", AnimationNodeBlend2.new(), Vector2(320, 60))
	var shot := AnimationNodeOneShot.new()
	shot.fadein_time = 0.1
	shot.fadeout_time = 0.2
	root.add_node(&"action", shot, Vector2(400, 0))
	for track in _upper_tracks():
		shot.set_filter_path(track, true)
	root.add_node(&"action_anim", _anim_node(&"attack_1"), Vector2(200, 150))
	root.add_node(&"action_speed", AnimationNodeTimeScale.new(), Vector2(300, 150))
	var st := AnimationNodeTransition.new()
	st.xfade_time = 0.15
	# Godot 4.2: add_input() leaves the transition unprocessable; set the count and names instead.
	st.input_count = 2
	st.set_input_name(0, STATE_ALIVE)
	st.set_input_name(1, STATE_DEAD)
	root.add_node(&"state", st, Vector2(600, 0))
	root.add_node(&"death_anim", _anim_node(&"death_1"), Vector2(400, 150))
	if aims:
		root.connect_node(&"stance", 0, &"locomotion")
		root.connect_node(&"stance", 1, &"locomotion_aim")
	root.connect_node(&"locomotion_speed", 0, &"stance" if aims else &"locomotion")
	if visual.has_clip(&"talk"):
		root.connect_node(&"talk_mix", 0, &"locomotion_speed")
		root.connect_node(&"talk_mix", 1, &"talk_anim")
		root.connect_node(&"action", 0, &"talk_mix")
	else:
		root.connect_node(&"action", 0, &"locomotion_speed")
	root.connect_node(&"action_speed", 0, &"action_anim")
	root.connect_node(&"action", 1, &"action_speed")
	root.connect_node(&"state", 0, &"action")
	root.connect_node(&"state", 1, &"death_anim")
	root.connect_node(&"output", 0, &"state")
	tree = AnimationTree.new()
	tree.name = "AnimationTree"
	tree.tree_root = root
	add_child(tree)
	tree.anim_player = tree.get_path_to(visual.animation_player)
	tree.active = true
	if is_dead:
		tree.set(PARAM_STATE, STATE_DEAD)
	if aims:
		tree.set(PARAM_STANCE, String(stance))
	tree.advance.call_deferred(0.01)   # into its first pose before it is drawn: for one frame a newcomer stood with arms spread


## The tracks of everything above the hips: what a blow or a hit moves in somebody who is walking (WP-231: his legs stood still and he slid).
func _upper_tracks() -> Array[NodePath]:
	var out : Array[NodePath] = []
	var a := visual.animation_player.get_animation(visual.clip_name(&"walk")) if visual.has_clip(&"walk") else null
	for i in a.get_track_count() if a else 0:
		var p := a.track_get_path(i)
		var bone := String(p.get_concatenated_subnames())
		if !(bone in ["Root", "Body", "Hips"] or bone.begins_with("UpperLeg") or bone.begins_with("LowerLeg") or bone.begins_with("Foot") or bone.begins_with("PT")) and !out.has(p):
			out.append(p)
	return out
#endregion


## A long gun held &"low" across the body or up at the shoulder, &"aim". Nothing changes for who has none.
func set_stance(s: StringName) -> void:
	if s == stance:
		return
	stance = s
	if tree and visual.has_clip(&"aim"):
		tree.set(PARAM_STANCE, String(s))


## Talks with the hands, folds the arms or holds a phone while standing (&"" ends it). Nothing for who lacks the clip.
func set_pose(p: StringName) -> void:
	if p == pose or tree == null:
		pose = p if tree else &""
		return
	pose = p
	if p != &"" and visual.has_clip(p) and visual.has_clip(&"talk"):
		((tree.tree_root as AnimationNodeBlendTree).get_node(&"talk_anim") as AnimationNodeAnimation).animation = visual.clip_name(p)


func _physics_process(delta: float) -> void:
	if tree == null or body == null:
		return
	if pose != &"" or _pose_mix > 0.0:
		var still := Vector2(body.velocity.x, body.velocity.z).length() < 0.25
		_pose_mix = move_toward(_pose_mix, 1.0 if pose != &"" and still and !is_dead else 0.0, delta * 3.5)
		if visual.has_clip(&"talk"):
			tree.set(PARAM_TALK, smoothstep(0.0, 1.0, _pose_mix))
	# The legs cover the ground he covers.
	var speed := Vector2(body.velocity.x, body.velocity.z).length()
	_pace = lerpf(_pace, speed / maxf(model_scale, 0.1), 1.0 - exp(-delta * EASE))   # WP-189: a bigger variant (brute) takes longer strides, so plays slower
	if _pace < 0.02:
		_pace = 0.0
	var how := gait(_pace)
	var scale_v := lerpf(1.0, how.y, clampf(how.x * 2.5, 0.0, 1.0))      # (who stands breathes as fast as ever)
	if speed > 0.2:
		if ground:                                # sideways and backwards: the legs go where he goes, the rest looks where he looks (WP-231)
			var way := (global_transform.basis.orthonormalized().inverse() * Vector3(body.velocity.x, 0, body.velocity.z)).normalized()
			ground.way = atan2(-way.x, -way.z)
			if absf(ground.way) > 1.9:
				ground.way = wrapf(ground.way + PI, -PI, PI)
				scale_v = -scale_v
	elif ground:
		ground.way = 0.0
	if _hold > 0.0:
		_hold -= delta
		scale_v = 0.0
		if _hold <= 0.0:
			tree.set(PARAM_ACTION_SPEED, _action_speed)
	tree.set(PARAM_SPEED_SCALE, scale_v)
	if ground:
		ground.on = !is_dead and tree.active
		ground.runs = how.x > 1.5
	if visual.has_clip(&"aim"):
		tree.set(PARAM_AIM, tree.get(PARAM_LOCOMOTION))


## Plays a one-shot clip over locomotion (attack_1, attack_2, hit, stagger, block, pickup...): the whole body of one who stands, what is above the hips of one who walks.
## [param lands_in]: in how many seconds a blow is to land; the clip is played so fast that it does (the catalogue's strikes say when it lands in the clip).
## Returns false when dead or the model has no such clip.
func play_action(logical: StringName, lands_in := 0.0) -> bool:
	if tree == null or is_dead or !visual.has_clip(logical):
		return false
	var anim := (tree.tree_root as AnimationNodeBlendTree).get_node(&"action_anim") as AnimationNodeAnimation
	anim.animation = visual.clip_name(logical)
	((tree.tree_root as AnimationNodeBlendTree).get_node(&"action") as AnimationNodeOneShot).fadein_time = 0.02 if stance == &"aim" and logical == &"attack_1" else 0.1   # a shot kicks at once
	((tree.tree_root as AnimationNodeBlendTree).get_node(&"action") as AnimationNodeOneShot).filter_enabled = body != null and Vector2(body.velocity.x, body.velocity.z).length() > 0.4
	var strike := float(visual.entry().get("strikes", {}).get(String(logical), 0.0))
	_action_speed = clampf(strike / lands_in, 0.5, 2.2) if strike > 0.0 and lands_in > 0.0 else 1.0
	tree.set(PARAM_ACTION_SPEED, _action_speed if _hold <= 0.0 else 0.0)
	tree.set(PARAM_ACTION_REQUEST, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	current_action = logical
	action_started.emit(logical)
	return true


## Stands stock-still for [param seconds], in the middle of whatever he is doing (WP-244: the moment a blow lands).
func hold(seconds: float) -> void:
	_hold = maxf(_hold, seconds)
	if tree and _hold > 0.0:
		tree.set(PARAM_ACTION_SPEED, 0.0)
		tree.set(PARAM_SPEED_SCALE, 0.0)


func is_action_playing() -> bool:
	return tree != null and bool(tree.get(PARAM_ACTION_ACTIVE))


## Falls and holds the clip's last pose: [param variant] 0 on his back (death_1), 1 on his back after a turn (death_2), 2 on his face (death_3), -1 as the blow that came along
## [param push] throws him: on his face when it came from behind, mostly on his back when from the front.
func die(variant := 0, push := Vector3.ZERO) -> void:
	if is_dead:
		return
	is_dead = true
	if variant < 0:
		var from_behind := push.dot(-global_transform.basis.z) if push.length() > 0.1 and is_inside_tree() else 0.0
		variant = 2 if from_behind > 0.35 or (from_behind > -0.35 and randf() < 0.35) else randi() % 2
	var clip : StringName = [&"death_1", &"death_2", &"death_3"][clampi(variant, 0, 2)]
	if visual and !visual.has_clip(clip):
		clip = &"death_1"
	if tree:
		var anim := (tree.tree_root as AnimationNodeBlendTree).get_node(&"death_anim") as AnimationNodeAnimation
		anim.animation = visual.clip_name(clip)
		tree.set(PARAM_ACTION_REQUEST, AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
		tree.set(PARAM_STATE, STATE_DEAD)
	died.emit()
	if is_inside_tree():
		_lie_down.call_deferred(clip == &"death_3")
		get_tree().create_timer(1.3).timeout.connect(_bleed)


## WP-231: turns a falling body to where there is room for it (it fell through walls) and lays it along the ground it falls on (stairs, slopes).
func _lie_down(forward: bool, tries := 0) -> void:
	if !is_dead or !is_inside_tree() or visual == null or visual.clip_name(&"walk").begins_with("Crawl"):
		return
	if body and !body.is_on_floor() and tries < 30 and !body.velocity.is_zero_approx():
		await get_tree().create_timer(0.1).timeout
		if is_instance_valid(self):
			_lie_down(forward, tries + 1)
		return
	var space := get_world_3d().direct_space_state
	var out := [body.get_rid()] if body else []
	var up := global_position
	var tall := 1.65 * visual.model.scale.y / 0.95 if visual.model else 1.65
	var facing := global_transform.basis.orthonormalized()
	var turn_ := 0.0
	var most := -1.0
	for a : float in [0.0, 0.4, -0.4, 0.85, -0.85, 1.3, -1.3, 1.8, -1.8, 2.4, -2.4, PI]:
		var room := _room(up, (facing * Basis(Vector3.UP, a)).z * (-1.0 if forward else 1.0), tall + 0.15, out)
		if room > most + 0.05:                  # (nowhere enough: where there is most)
			most = room
			turn_ = a
		if room >= tall + 0.15:
			break
	var way := (facing * Basis(Vector3.UP, turn_)).z * (-1.0 if forward else 1.0)
	var at := []
	for p : Vector3 in [up + way * 0.1, up + way * tall * 0.8, up + way * tall * 0.45 + way.cross(Vector3.UP) * 0.3, up + way * tall * 0.45 - way.cross(Vector3.UP) * 0.3]:
		var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.9, 0), p - Vector3(0, 0.9, 0), 1)
		q.exclude = out
		var hit := space.intersect_ray(q)
		at.append((hit.position as Vector3).y if !hit.is_empty() else NAN)
	if !is_nan(at[0]) and is_nan(at[1]):
		# A tall body's head lies further down (or up) a stair than that: looked for again, and believed when the ground halfway goes the same way (not over a platform's edge).
		var ends := []
		for part : float in [0.45, 0.8]:
			var p : Vector3 = up + way * tall * part
			var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.7, 0), p - Vector3(0, 1.7, 0), 1)
			q.exclude = out
			var hit := space.intersect_ray(q)
			ends.append((hit.position as Vector3).y - float(at[0]) if !hit.is_empty() else NAN)
		if !is_nan(ends[0]) and !is_nan(ends[1]) and absf(ends[0] - ends[1] * 0.5) < 0.25:
			at[1] = float(at[0]) + float(ends[1])
	var pitch := 0.0
	var roll := 0.0
	if !is_nan(at[0]) and !is_nan(at[1]):
		pitch = clampf(atan2(at[1] - at[0], tall * 0.7), -0.7, 0.7)
	if !is_nan(at[2]) and !is_nan(at[3]):
		roll = clampf(atan2(at[3] - at[2], 0.6), -0.6, 0.6)          # (about the way he lies a positive turn lowers the first side)
	# What lies behind his feet: there he needs room too, his knees on his face; he slides on as far as that takes, and as there is room ahead.
	var behind : float = BEHIND[1 if forward else 0] * tall / 1.65
	var slide := minf(behind - _room(up, -way, behind, out), maxf(_room(up, way, tall + 0.15 + behind, out) - tall - 0.15, 0.0))
	if absf(turn_) + absf(pitch) + absf(roll) + slide < 0.02:
		return
	var along := (facing.inverse() * way).normalized()          # in this node's own space
	var there := (along + Vector3.UP * tan(pitch)) * slide
	var from := visual.quaternion
	var to := Quaternion(along.cross(Vector3.UP).normalized(), pitch) * Quaternion(along, roll) * Quaternion(Vector3.UP, turn_) * from
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		visual.quaternion = from.slerp(to, k)
		visual.position = there * k, 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	if absf(pitch) + absf(roll) > 0.05:
		get_tree().create_timer(maxf(_length(&"death_3" if forward else &"death_1"), _length(&"death_2")) + 0.1).timeout.connect(_rest_hands)


## On stairs and slopes a hand of the flat clip hangs in the air or lies in a step: lifted onto what is under it once he lies still (WP-238). The animation is over then and is switched off.
func _rest_hands() -> void:
	var sk := visual.skeleton() if visual and is_dead and is_inside_tree() else null
	if sk == null or tree == null or sk.find_bone("Wrist.L") < 0:
		return
	tree.active = false
	var was := {}
	for s : String in ["L", "R"]:
		var upper := sk.find_bone("UpperArm." + s)
		var wrist := sk.find_bone("Wrist." + s)
		was[upper] = sk.get_bone_pose_rotation(upper)
		was[wrist] = sk.get_bone_pose_rotation(wrist)
		for i in 3:
			_lift(sk, upper, [sk.find_bone("LowerArm." + s), wrist], 0.045)
		var tips := []
		for f : String in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
			for n : String in ["2.", "4.", "3."]:
				if sk.find_bone(f + n + s) >= 0:
					tips.append(sk.find_bone(f + n + s))
		for i in 3:
			_lift(sk, wrist, tips, 0.02)
	var to := {}
	for b : int in was:
		to[b] = sk.get_bone_pose_rotation(b)
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		if is_dead:
			for b : int in was:
				sk.set_bone_pose_rotation(b, (was[b] as Quaternion).slerp(to[b], k)), 0.0, 1.0, 0.25)


## Turns [param bone] up until none of [param ends] is nearer the ground under it than [param clear] metres.
func _lift(sk: Skeleton3D, bone: int, ends: Array, clear: float) -> void:
	var G := sk.global_transform
	var from : Vector3 = G * sk.get_bone_global_pose(bone).origin
	var most := 0.0
	var dir := Vector3.ZERO
	for e : int in ends:
		var p : Vector3 = G * sk.get_bone_global_pose(e).origin
		var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.45, 0), p - Vector3(0, 0.2, 0), 1)
		q.exclude = [body.get_rid()] if body else []
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		var flat := Vector2(p.x - from.x, p.z - from.z).length()
		if hit.is_empty() or flat < 0.02:
			continue
		var a := ((hit.position as Vector3).y + clear - p.y) / maxf(flat, 0.08)
		if a > most:
			most = a
			dir = p - from
	if most <= 0.0:
		return
	var axis := (G.basis.orthonormalized().inverse() * dir.cross(Vector3.UP)).normalized()
	var turned := Quaternion(axis, atan(minf(most, 0.7))) * sk.get_bone_global_pose(bone).basis.get_rotation_quaternion()
	sk.set_bone_pose_rotation(bone, sk.get_bone_global_pose(sk.get_bone_parent(bone)).basis.get_rotation_quaternion().inverse() * turned)


## How far somebody [param tall] metres long finds room from [param from] along [param way], at most: as wide as he is, not a line that slips between two parked scooters (WP-237).
func _room(from: Vector3, way: Vector3, tall: float, out: Array) -> float:
	var side := way.cross(Vector3.UP) * WIDE
	var room := tall
	for s : float in [0.0, -1.0, 1.0]:
		for h : float in [0.3, 0.9]:
			var a := from + side * s + Vector3(0, h, 0)
			var q := PhysicsRayQueryParameters3D.create(a, a + way * tall, 1)
			q.exclude = out
			q.hit_from_inside = s != 0.0
			var hit := get_world_3d().direct_space_state.intersect_ray(q)
			if !hit.is_empty():
				room = minf(room, a.distance_to(hit.position))
	return room


## Blood gathers under the body once it lies (WP-206).
func _bleed() -> void:
	if !is_dead or !is_inside_tree() or !is_visible_in_tree():
		return
	var sk := visual.skeleton() if visual else null
	var b := sk.find_bone("Chest") if sk else -1
	ImpactFx.pool(get_tree(), sk.global_transform * sk.get_bone_global_pose(b).origin if b >= 0 else global_position, randf_range(0.8, 1.2))


func revive() -> void:
	is_dead = false
	if visual:
		visual.quaternion = Quaternion.IDENTITY
		visual.position = Vector3.ZERO
	if tree:
		tree.active = true
		tree.set(PARAM_STATE, STATE_ALIVE)


## "alive" or "dead" (what was last requested from the tree).
func state() -> String:
	return STATE_DEAD if is_dead else STATE_ALIVE


func _on_damaged(info: DamageInfo) -> void:
	if info.applied > 0.0 and info.hold > 0.0:
		hold(info.hold)
		_jolt(info)
	if is_dead or info.applied <= 0.0:
		return
	play_action(&"stagger" if staggers(info) else &"hit")


## Whether this hit throws it out of its stride (what it does then is its owner's business).
func staggers(info: DamageInfo) -> bool:
	if PlayClock.seconds() < steady_until:
		return false
	var need := stagger_quick_damage if info.quick and stagger_quick_damage > 0.0 else stagger_damage
	return (info.stagger and info.applied >= stagger_min_damage) or info.applied >= need


## Bends his back forward by [param angle] radians for [param seconds], out of breath (WP-250).
func bow(angle: float, seconds: float) -> void:
	var sk := visual.skeleton() if visual and !is_dead else null
	if sk == null:
		return
	_need_jolt(sk)
	if jolt:
		jolt.bow(angle, seconds)


func _need_jolt(sk: Skeleton3D) -> void:
	if jolt == null or !is_instance_valid(jolt) or jolt.skeleton != sk:
		if jolt and is_instance_valid(jolt):
			jolt.queue_free()
		jolt = BodyJolt.attach(self, sk)


## A blow goes through the body: the back and the head are driven the way it went, and come back (WP-244).
func _jolt(info: DamageInfo) -> void:
	var sk := visual.skeleton() if visual else null
	if sk == null or info.direction == Vector3.ZERO:
		return
	_need_jolt(sk)
	if jolt:
		jolt.strike(info.direction, clampf(info.applied / 50.0, 0.3, 1.25), info.hit_zone == HitZone.HEAD, info.hold)


func _apply_variant() -> void:
	if visual == null or visual.model == null:
		return
	visual.model.scale = _base_scale * model_scale
	for mi in visual.model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for i in m.mesh.get_surface_count() if m.mesh else 0:
			var src := m.mesh.surface_get_material(i) as StandardMaterial3D
			if src == null:
				continue
			if tint == Color.WHITE:
				m.set_surface_override_material(i, null)
			else:
				var mat := src.duplicate() as StandardMaterial3D
				mat.albedo_color = src.albedo_color * tint
				m.set_surface_override_material(i, mat)
