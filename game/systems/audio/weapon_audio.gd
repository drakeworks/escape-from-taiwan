extends Node
class_name WeaponAudio
## The player's weapon sounds (WP-092 stage 4, D-178), driven by the wieldables' signals the way CombatFeedback is:
## - melee: a swing (light or heavy), the hit by what was struck (flesh: blunt or sharp by the weapon's damage type;
##   a car: hard; anything else that takes damage, such as a door or a barricade: wood), a block, the
##   extinguisher's spray;
## - ranged: the shot by weapon (SHOTS, by the definition's file name; a pistol by default), an empty click, the
##   reload, and where a shot lands on something that takes no damage: a ricochet on the hard world, a soft thud
##   otherwise.
## Sounds play at the weapon on the World bus (so they ring in the space they are in) through 3D players, a few of
## each so quick shots overlap. The confirmed-hit cue (CombatFeedback) still plays on top.

const DIR := "res://assets/Audio/Weapons/"
const TAKES := 3
## The shot sound by the weapon definition's file name.
const SHOTS := {
	"gang_pistol": "shot_pistol", "police_pistol": "shot_pistol", "police_shotgun": "shot_shotgun",
	"flare_gun": "shot_flare", "pvc_cannon": "shot_pneumatic", "slingshot": "shot_slingshot",
	"speargun": "shot_speargun", "nail_gun": "shot_nailgun",
}
const VOICES := 4
## WP-249 (D-316): how loud each is at the ear (dB over its file): a shot over a blow, a blow over a swing. They were all equally loud (Ear).
const LEVELS := {
	&"shot_shotgun": 6.0, &"shot_pistol": 4.0, &"shot_pneumatic": 3.0, &"shot_flare": 0.0, &"shot_nailgun": 0.0, &"shot_speargun": -3.0, &"shot_slingshot": -3.0,
	&"hit_blunt": 0.0, &"hit_sharp": -1.0, &"hit_hard": 0.0, &"hit_wood": 1.0, &"block": 1.0, &"spray": -7.0,
	&"swing_light": -10.0, &"swing_heavy": -8.0, &"dry": 0.0, &"reload": -2.0, &"ricochet": -3.0, &"impact_soft": -3.0,
}
const HEAVY_DB := 3.0               # a heavy blow lands so much louder
const FISTS_DB := -3.0
const TOGETHER_MS := 40             # a shotgun's pellets land as one: two sounds of them, not eight

var player : Node3D
var counts := {}
var last_sound : StringName = &""
var _players : Array[AudioStreamPlayer3D] = []
var _next := 0
var _cache := {}
var _landed := 0
var _landed_at := -1000


func _ready() -> void:
	player = get_parent() as Node3D
	for i in VOICES:
		var p := AudioStreamPlayer3D.new()
		p.bus = &"World"
		p.max_distance = 80.0
		p.unit_size = 6.0
		add_child(p)
		_players.append(p)
	_bind.call_deferred()


func _bind() -> void:
	var w := player.get_node_or_null(^"Neck/Head/Wieldables") if player else null
	if w == null:
		return
	for n in w.get_children():
		if n is MeleeWieldable:
			var m := n as MeleeWieldable
			m.swing_started.connect(func(heavy: bool): play(&"swing_heavy" if heavy else &"swing_light", m))
			m.swing_hit.connect(func(target: Node, info: DamageInfo): play(melee_hit_sound(target, info), m, (HEAVY_DB if m.heavy else 0.0) + (FISTS_DB if m is BareHands else 0.0)))
			m.blocked.connect(func(_info): play(&"block", m))
			m.sprayed.connect(func(_n): play(&"spray", m))
			if m is BareHands:      # WP-245
				(m as BareHands).shove_started.connect(func(_armed): play(&"swing_light", m, -2.0))
				(m as BareHands).shoved.connect(func(n: int): if n > 0: play(&"hit_blunt", m, FISTS_DB))
		elif n is RangedWieldable:
			var r := n as RangedWieldable
			r.fired.connect(func(_shot): play(shot_sound(r.def), r))
			r.dry_fired.connect(func(): play(&"dry", r))
			r.reload_started.connect(func(): play(&"reload", r))
			r.impact.connect(func(pos: Vector3, collider: Node, info: DamageInfo): _impact(pos, collider, info))


## The shot sound for a weapon definition.
static func shot_sound(def: WeaponDefinition) -> StringName:
	if def == null:
		return &"shot_pistol"
	return StringName(SHOTS.get(def.resource_path.get_file().get_basename(), "shot_pistol"))


## The melee hit sound for what was struck.
static func melee_hit_sound(target: Node, info: DamageInfo) -> StringName:
	var hz := HitZone.of(target) if target else null
	var d : Damageable = hz.damageable() if hz else Damageable.on(target)
	var owner_node : Node = d.get_parent() if d else target
	if owner_node is VehicleBody3D:
		return &"hit_hard"
	if owner_node is CharacterBody3D:
		return &"hit_sharp" if info and info.type == DamageInfo.Type.SHARP else &"hit_blunt"
	return &"hit_wood"


func _impact(pos: Vector3, collider: Node, info: DamageInfo) -> void:
	if info and info.applied > 0.0:
		return   # a hit on something alive: CombatFeedback's cue
	var hard := collider is StaticBody3D or collider is VehicleBody3D or collider is CSGShape3D
	var now := Time.get_ticks_msec()
	_landed = _landed + 1 if now - _landed_at < TOGETHER_MS else 1
	if _landed == 1:
		_landed_at = now
	if _landed <= 2:
		play_at(&"ricochet" if hard else &"impact_soft", pos)


func stream(name: StringName) -> AudioStream:
	if !_cache.has(name):
		var base := DIR + String(name)
		if ResourceLoader.exists(base + "_0.ogg"):   # WP-172: several takes of it, never the same one twice running
			var r := AudioStreamRandomizer.new()
			r.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
			for i in TAKES:
				var s := load("%s_%d.ogg" % [base, i]) as AudioStream
				if s:
					r.add_stream(-1, s)
			_cache[name] = r
		else:
			_cache[name] = load(base + ".ogg") if ResourceLoader.exists(base + ".ogg") else null
	return _cache[name]


## Plays [param name] at [param at] (a node, or its parent's place if it is not 3D), [param db] louder than its level.
func play(name: StringName, at: Node, db := 0.0) -> void:
	var pos := Vector3.ZERO
	if at is Node3D and (at as Node3D).is_inside_tree():
		pos = (at as Node3D).global_position
	elif player and player.is_inside_tree():
		pos = player.global_position
	play_at(name, pos, db)


func play_at(name: StringName, pos: Vector3, db := 0.0) -> void:
	var s := stream(name)
	counts[name] = int(counts.get(name, 0)) + 1
	last_sound = name
	if s == null or _players.is_empty() or !is_inside_tree():
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = s
	p.pitch_scale = randf_range(0.95, 1.05)
	p.global_position = pos
	Ear.heard(p, float(LEVELS.get(name, -2.0)) + db)
	p.play()
