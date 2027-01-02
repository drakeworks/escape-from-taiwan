class_name Weather
extends Node3D
## Weather (WP-131, D-092): clear, overcast or rain on the story clock, with wet streets.
## - The weather is set per block of BLOCK_HOURS in-game hours by a seeded Markov chain (Taipei: often
##   overcast, rain common). The first evening of a new story is scripted: overcast, rain from 19:30 to
##   23:00, as in the user's night references.
## - cloud, rain and wetness ease towards their targets (CHANGE_PER_HOUR); wetness rises in rain and dries
##   over about DRY_HOURS.
## - Looks: the Taipei lighting reads cloud and rain (sun, sky, haze); wet asphalt and paving lose their
##   roughness and darken, so they mirror the lamps and signs; puddles fade in; rain streaks fall round
##   the camera and stop on roofs (a height-field collision); a generated rain sound, quieter indoors.
## - Gameplay: rain masks quiet noises (noise_factor) and shortens infected sight a little (sight_factor).
## - Runs only while the story clock runs (TaipeiRegion.story_clock); a save provider ("weather:<scene>").
## WP-066 (D-190): two more states. **Fog** forms only at night and in the early morning (a block starting 20:00-08:00;
## otherwise the chain's fog is overcast) and thickens the haze: infected see much less far (FOG_SIGHT_LOSS).
## **Storm**, a typhoon's edge, follows rain now and then and stays for blocks: driven rain slanted by the [member wind],
## a louder hiss, darker light; it masks every sound a little and quiet ones more (STORM_MASK), and shortens sight.
## A story in progress hears of it once as it comes ("A typhoon is coming in...", "Fog is rolling in.").

signal changed

enum State { CLEAR, OVERCAST, RAIN, FOG, STORM }
const STATE_NAMES : Array[StringName] = [&"clear", &"overcast", &"rain", &"fog", &"storm"]
const BLOCK_HOURS := 3.0
const CHANGE_PER_HOUR := 2.0      # cloud and rain move this much per in-game hour towards the target
const WET_PER_HOUR := 1.5
const DRY_HOURS := 4.0
## Markov chain per block: from state -> [clear, overcast, rain, fog, storm].
const CHAIN := [[0.50, 0.33, 0.10, 0.07, 0.0], [0.27, 0.33, 0.33, 0.06, 0.01], [0.15, 0.42, 0.37, 0.0, 0.06],
	[0.40, 0.40, 0.10, 0.10, 0.0], [0.0, 0.15, 0.35, 0.0, 0.50]]
const FOG_HOURS := "20-8"         # fog forms only in blocks starting in these hours
## The first story evening (start-of-block hour -> state), before the chain takes over.
const OPENING := {15.0: State.OVERCAST, 18.0: State.OVERCAST, 19.5: State.RAIN, 21.0: State.RAIN, 23.0: State.OVERCAST}
## state -> [cloud, rain, fog, wind]
const TARGETS := {State.CLEAR: [0.0, 0.0, 0.0, 0.0], State.OVERCAST: [0.85, 0.0, 0.0, 0.0], State.RAIN: [1.0, 1.0, 0.0, 0.0],
	State.FOG: [0.6, 0.0, 1.0, 0.0], State.STORM: [1.0, 1.0, 0.2, 1.0]}
const FOG_PER_HOUR := 1.0
## Materials that get wet: [path, wet roughness, wet albedo scale].
const WET_MATERIALS := [["res://taipei101/materials/asphalt.tres", 0.1, 0.55], ["res://taipei101/materials/paving.tres", 0.18, 0.7],
	["res://taipei101/materials/paving_dark.tres", 0.15, 0.65]]
## Paint on the wide roads: its shader darkens and shines by itself.
const WET_PAINT := ["res://taipei101/materials/road_marking.tres", "res://taipei101/materials/road_marking_yellow.tres"]
## Noise types that rain masks (quiet, everyday sounds), and by how much at full rain.
const MASKED := [NoiseEvent.Type.FOOTSTEP, NoiseEvent.Type.LANDING, NoiseEvent.Type.JUMP, NoiseEvent.Type.SEARCH,
	NoiseEvent.Type.INTERACTION, NoiseEvent.Type.DOOR, NoiseEvent.Type.IMPACT, NoiseEvent.Type.VOICE]
const NOISE_MASK := 0.3
const SIGHT_LOSS := 0.2
const FOG_SIGHT_LOSS := 0.45
const WIND_SIGHT_LOSS := 0.1
const STORM_MASK := 0.25          # quiet sounds, at full wind, on top of the rain's mask
const STORM_MASK_ALL := 0.2       # every other sound (a gunshot, a car), at full wind
const MIN_SIGHT := 0.4

var state : int = State.CLEAR   # a State (an int: Godot 4.2 rejects the typed self-enum in places)
var cloud := 0.0
var rain := 0.0
var wetness := 0.0
var fog := 0.0
var wind := 0.0
var seed_value := 0
var opening := true               # the scripted first evening still applies
var running := false              # set by the region (story clock on)
var _hours := 0.0                 # in-game hours since the story began (for blocks)
var _block := -1
var _hold_until := -1.0           # a forced state (set_state with hold) stays until this many story hours
var _last_hour := -1.0
var _rng := RandomNumberGenerator.new()
var _wet_bases := {}              # material -> [roughness, albedo]
var rain_particles : GPUParticles3D
## True while the camera is under a roof (WP-139): the rain streaks are hidden and the hiss is muffled.
var indoors := false
## True while it is in a room besides (KI-066): walls on most sides, so that the mist of the rain stays outside. An arcade is a roof, not a room.
var in_room := false
var _indoor_check := 0.0
var _collision : GPUParticlesCollisionHeightField3D
var _puddles : MultiMeshInstance3D
var _puddle_mat : StandardMaterial3D
var _audio : AudioStreamPlayer
var _playback : AudioStreamGeneratorPlayback
var _noise_state := [0.0, 0.0]
var _emitted := Vector3(-1, -1, -1)
var _emitted_extra := Vector2(-1, -1)


static func find(tree: SceneTree) -> Weather:
	return tree.get_first_node_in_group(&"weather") as Weather if tree else null


## Multiplier for a noise's radius: rain masks quiet sounds; a storm's wind masks every sound a little, quiet ones more.
static func noise_factor(tree: SceneTree, type: int) -> float:
	var w := find(tree)
	if w == null:
		return 1.0
	if type in MASKED:
		return 1.0 - NOISE_MASK * w.rain - STORM_MASK * w.wind
	return 1.0 - STORM_MASK_ALL * w.wind


## Multiplier for infected sight range: rain, fog and a storm's wind shorten it (never below MIN_SIGHT).
static func sight_factor(tree: SceneTree) -> float:
	var w := find(tree)
	if w == null:
		return 1.0
	return maxf(MIN_SIGHT, 1.0 - SIGHT_LOSS * w.rain - FOG_SIGHT_LOSS * w.fog - WIND_SIGHT_LOSS * w.wind)


func _ready() -> void:
	add_to_group(&"weather")
	CogitoSceneManager.register_save_provider(self)
	if seed_value == 0:
		seed_value = randi() % 100000 + 1
	_rng.seed = seed_value
	for spec in WET_MATERIALS:
		var m := load(spec[0]) as StandardMaterial3D
		if m:
			_wet_bases[m] = [m.roughness, m.albedo_color]
	_build_rain()
	_apply_looks()


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)
	wetness = 0.0
	_apply_wet()   # shared materials: leave them dry for the next scene


## Places puddles over [param rects] (Rect2 in x/z, ground height [param y]).
func add_puddles(rects: Array, y: float, count := 48) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 1310
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _puddle_mesh()
	mm.instance_count = count
	var area := 0.0
	for rc in rects:
		area += (rc as Rect2).get_area()
	for i in count:
		var pick := r.randf() * area
		var rc : Rect2 = rects[0]
		for c in rects:
			pick -= (c as Rect2).get_area()
			rc = c
			if pick <= 0.0:
				break
		var p := Vector3(r.randf_range(rc.position.x + 0.6, rc.end.x - 0.6), y, r.randf_range(rc.position.y + 0.6, rc.end.y - 0.6))
		var s := r.randf_range(1.2, 3.4)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(s * r.randf_range(0.6, 1.4), 1.0, s)), p))
	_puddles = MultiMeshInstance3D.new()
	_puddles.name = "Puddles"
	_puddles.multimesh = mm
	_puddles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_puddles)
	_apply_wet()


## Sets the weather at once (tests, the console, look screenshots). [param wet] sets the wetness too.
## Forces [param new_state]. With [param hold] > 0 the chain leaves it alone for that many in-game hours
## (otherwise it may change at the next 3-hour block).
func set_state(new_state: int, immediate := true, wet := -1.0, hold := 0.0) -> void:
	state = new_state
	opening = false
	_hold_until = _hours + hold if hold > 0.0 else -1.0
	if immediate:
		cloud = TARGETS[state][0]
		rain = TARGETS[state][1]
		fog = TARGETS[state][2]
		wind = TARGETS[state][3]
		if wet >= 0.0:
			wetness = wet
	_emitted = Vector3(-1, -1, -1)
	_apply_looks()


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if rain_particles and cam:
		rain_particles.global_position = cam.global_position + Vector3(0, 14.0, 0)
		_collision.global_position = Vector3(cam.global_position.x, cam.global_position.y + 4.0, cam.global_position.z)
		_indoor_check -= delta
		if _indoor_check <= 0.0:
			_indoor_check = 0.2
			indoors = is_under_roof(cam.global_position)
			in_room = indoors and is_walled_in(cam.global_position)
		rain_particles.visible = !indoors
	if _playback:
		_fill_audio(cam)
	if !running:
		return
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
	if lighting == null:
		return
	var h := float(lighting.get("time_of_day"))
	if _last_hour < 0.0:
		_last_hour = h
		return
	var dh := wrapf(h - _last_hour, -12.0, 12.0)
	_last_hour = h
	if dh <= 0.0:
		return
	advance(dh, h)


## Moves the weather on by [param hours] in-game hours (a time skip passes large values), ending at [param hour].
func advance(hours: float, hour: float) -> void:
	var left := hours
	var t := wrapf(hour - hours, 0.0, 24.0)
	while left > 0.0:
		var step := minf(left, 0.25)
		left -= step
		t = wrapf(t + step, 0.0, 24.0)
		_hours += step
		_pick_state(t)
		var target : Array = TARGETS[state]
		cloud = move_toward(cloud, target[0], CHANGE_PER_HOUR * step)
		rain = move_toward(rain, target[1], CHANGE_PER_HOUR * step)
		fog = move_toward(fog, target[2], FOG_PER_HOUR * step)
		wind = move_toward(wind, target[3], CHANGE_PER_HOUR * step)
		if rain > 0.3:
			wetness = minf(1.0, wetness + WET_PER_HOUR * rain * step)
		else:
			wetness = maxf(0.0, wetness - step / DRY_HOURS * (1.5 - cloud * 0.5))
	_apply_looks()


func _pick_state(hour: float) -> void:
	var block := int(floor(_hours / BLOCK_HOURS))
	if opening:
		if _hours > 9.0:
			opening = false
		else:
			var keys := OPENING.keys()
			keys.sort()
			for k in keys:
				if hour >= float(k) or hour < 6.0:
					state = int(OPENING[k])
			return
	if block == _block:
		return
	_block = block
	if _hours < _hold_until:
		return
	var p : Array = CHAIN[state]
	var r := _rng.randf()
	var was := state
	state = State.STORM
	var acc := 0.0
	for i in p.size():
		acc += float(p[i])
		if r < acc:
			state = i
			break
	if state == State.FOG and !RadioSchedule.in_hours(FOG_HOURS, hour):
		state = State.OVERCAST   # fog forms at night and in the early morning; by day it is low cloud
	if state != was and running and (state == State.STORM or state == State.FOG):
		_tell.call_deferred(state)


## A story in progress hears of a storm or fog once as it comes.
func _tell(s: int) -> void:
	if !is_inside_tree() or !GameMode.is_story():
		return
	StoryKit.hint(get_tree(), "A typhoon is coming in: the wind is rising. Get under cover." if s == State.STORM else "Fog is rolling in. You won't see them coming, and they won't see you.")


func _apply_looks() -> void:
	if rain_particles:
		rain_particles.emitting = rain > 0.02
		rain_particles.amount_ratio = clampf(rain, 0.0, 1.0)
		var pm := rain_particles.process_material as ParticleProcessMaterial
		if pm:   # the storm's wind drives the rain slantwise
			pm.direction = Vector3(0.08 + 0.85 * wind, -1.0, 0.04 + 0.3 * wind).normalized()
			pm.initial_velocity_min = 20.0 + 8.0 * wind
			pm.initial_velocity_max = 24.0 + 10.0 * wind
	_apply_wet()
	# Signal only real changes (the lighting re-applies its whole look on each).
	var now := Vector3(cloud, rain, wetness)
	var extra := Vector2(fog, wind)
	if now.distance_to(_emitted) >= 0.01 or _emitted.x < 0.0 or extra.distance_to(_emitted_extra) >= 0.01:
		_emitted_extra = extra
		_emitted = now
		changed.emit()


func _apply_wet() -> void:
	StreetKit.set_wet(wetness)   # the street parts, tiles and pavements have shaders of their own (WP-208)
	for m in _wet_bases:
		var spec : Array = WET_MATERIALS.filter(func(s): return load(s[0]) == m)[0]
		var base : Array = _wet_bases[m]
		(m as StandardMaterial3D).roughness = lerpf(base[0], spec[1], wetness)
		(m as StandardMaterial3D).albedo_color = (base[1] as Color) * lerpf(1.0, spec[2], wetness)
	for path : String in WET_PAINT:
		(load(path) as ShaderMaterial).set_shader_parameter("wet", wetness)
	if _puddle_mat:
		_puddle_mat.albedo_color.a = smoothstep(0.35, 0.9, wetness) * 0.85
		if _puddles:
			_puddles.visible = wetness > 0.35


# ------------------------------------------------------------------------------------------- building


func _puddle_mesh() -> Mesh:
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	q.orientation = PlaneMesh.FACE_Y
	# The mask: noise above a threshold (an irregular blob), faded towards the quad's edges.
	var noise := FastNoiseLite.new()
	noise.seed = 131
	noise.frequency = 0.014
	noise.fractal_octaves = 3
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var d := Vector2(x - 63.5, y - 63.5).length() / 63.5
			var v := noise.get_noise_2d(x, y) * 0.6 + (0.7 - d) * 1.2   # one broad blob, ragged at the edge
			var a := clampf((v - 0.2) * 5.0, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	_puddle_mat = StandardMaterial3D.new()
	_puddle_mat.albedo_color = Color(0.03, 0.035, 0.04, 0.0)
	img.generate_mipmaps()   # WP-140: without mipmaps the puddle edges sparkled at a distance
	_puddle_mat.albedo_texture = ImageTexture.create_from_image(img)
	_puddle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_puddle_mat.roughness = 0.02
	_puddle_mat.metallic_specular = 0.9
	q.material = _puddle_mat
	return q


func _build_rain() -> void:
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "Rain"
	rain_particles.amount = 5000
	rain_particles.lifetime = 1.2
	rain_particles.visibility_aabb = AABB(Vector3(-22, -30, -22), Vector3(44, 34, 44))
	rain_particles.emitting = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(20, 1, 20)
	pm.direction = Vector3(0.08, -1, 0.04)
	pm.spread = 2.0
	pm.initial_velocity_min = 20.0
	pm.initial_velocity_max = 24.0
	pm.gravity = Vector3(0, -9.8, 0)
	pm.collision_mode = ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT
	pm.particle_flag_align_y = true
	rain_particles.process_material = pm
	var streak := QuadMesh.new()
	streak.size = Vector2(0.022, 0.6)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_color = Color(0.78, 0.84, 0.9, 0.32)
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	sm.billboard_keep_scale = true
	sm.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA      # a drop right before the eye was a white bar half a screen high (WP-239)
	sm.distance_fade_min_distance = 0.8
	sm.distance_fade_max_distance = 4.0
	streak.material = sm
	rain_particles.draw_pass_1 = streak
	rain_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain_particles)
	_collision = GPUParticlesCollisionHeightField3D.new()   # roofs and awnings stop the rain
	_collision.size = Vector3(44, 40, 44)
	_collision.resolution = GPUParticlesCollisionHeightField3D.RESOLUTION_256
	_collision.update_mode = GPUParticlesCollisionHeightField3D.UPDATE_MODE_WHEN_MOVED
	_collision.follow_camera_enabled = true
	add_child(_collision)
	if DisplayServer.get_name() != "headless":
		_audio = AudioStreamPlayer.new()
		var gen := AudioStreamGenerator.new()
		gen.mix_rate = 22050.0
		gen.buffer_length = 0.25
		_audio.stream = gen
		_audio.bus = &"Ambience"   # WP-092: with the other ambience (the SFX slider)
		_audio.volume_db = -80.0
		add_child(_audio)
		_audio.play()
		_playback = _audio.get_stream_playback() as AudioStreamGeneratorPlayback


## True when [param pos] is inside a building (WP-139): a roof above it and above four points 1.5 m
## around it (so a shop awning or a balcony overhead does not count; the rain stops there by the height
## field), or the player is inside Taipei 101 (whose storeys above may not be built).
func is_under_roof(pos: Vector3) -> bool:
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer")
	if streamer and streamer.has_method("player_inside") and streamer.player_inside():
		return true
	var space := get_world_3d().direct_space_state
	for o in [Vector3.ZERO, Vector3(1.5, 0, 0), Vector3(-1.5, 0, 0), Vector3(0, 0, 1.5), Vector3(0, 0, -1.5)]:
		var from : Vector3 = pos + o
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3(0, 40, 0), 1)
		q.hit_back_faces = true
		if space.intersect_ray(q).is_empty():
			return false
	return true


## Walls (or panes) within 12 m on at least six sides of eight; or inside Taipei 101.
func is_walled_in(pos: Vector3) -> bool:
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer")
	if streamer and streamer.has_method("player_inside") and streamer.player_inside():
		return true
	var space := get_world_3d().direct_space_state
	var open := 0
	for k in 8:
		var q := PhysicsRayQueryParameters3D.create(pos, pos + Vector3(12, 0, 0).rotated(Vector3.UP, TAU * (k + 0.37) / 8.0), 1)
		q.hit_back_faces = true
		if space.intersect_ray(q).is_empty():
			open += 1
			if open > 2:
				return false
	return true


## WP-092 stage 2: true if [param pos] (world) stands in a visible rain puddle (a footstep splashes).
func puddle_at(pos: Vector3) -> bool:
	if _puddles == null or !_puddles.visible or _puddles.multimesh == null:
		return false
	var mm := _puddles.multimesh
	var local := _puddles.global_transform.affine_inverse() * pos
	for i in mm.instance_count:
		var t := mm.get_instance_transform(i)
		var q := t.affine_inverse() * local   # puddle space: the quad is about 1 x 1 around its origin
		if absf(q.x) <= 0.5 and absf(q.z) <= 0.5 and absf(local.y - t.origin.y) <= 0.3:
			return true
	return false


## WP-249: rain is behind everything (-24 LUFS, a storm -20). At 0.5 it was as loud as somebody speaking, and a storm hid whatever came.
const RAIN_LOUD := 0.18


## Rain hiss: filtered noise, louder with the rain, muffled under a roof.
func _fill_audio(_cam: Camera3D) -> void:
	var level := rain * (0.35 if indoors else 1.0) * (1.0 + 0.7 * wind)   # a storm roars
	_audio.volume_db = linear_to_db(maxf(level * RAIN_LOUD, 0.0001))
	var cut := 0.08 if indoors else 0.35   # one-pole low-pass: muffled indoors
	var frames := _playback.get_frames_available()
	for i in frames:
		var n := randf_range(-1.0, 1.0)
		_noise_state[0] = float(_noise_state[0]) + cut * (n - float(_noise_state[0]))
		_noise_state[1] = float(_noise_state[1]) + 0.5 * (float(_noise_state[0]) - float(_noise_state[1]))
		var v : float = float(_noise_state[1]) * 0.8
		_playback.push_frame(Vector2(v, v))


#region Save provider
func get_save_key() -> String:
	var n : Node = self
	while n.get_parent() and n.get_parent() != get_tree().root:
		n = n.get_parent()
	return "weather:" + str(n.name)


func get_save_data() -> Variant:
	return {"state": state, "cloud": cloud, "rain": rain, "wetness": wetness, "fog": fog, "wind": wind, "seed": seed_value,
		"opening": opening, "hours": _hours, "block": _block, "hold_until": _hold_until}


func apply_save_data(data: Variant) -> void:
	if !(data is Dictionary):
		return
	state = int(data.get("state", 0))
	cloud = float(data.get("cloud", 0.0))
	rain = float(data.get("rain", 0.0))
	wetness = float(data.get("wetness", 0.0))
	fog = float(data.get("fog", 0.0))
	wind = float(data.get("wind", 0.0))
	seed_value = int(data.get("seed", seed_value))
	opening = bool(data.get("opening", false))
	_hours = float(data.get("hours", 0.0))
	_block = int(data.get("block", -1))
	_hold_until = float(data.get("hold_until", -1.0))
	_rng.seed = seed_value
	_rng.state = hash(seed_value + _block)   # the chain continues deterministically from the saved block
	_last_hour = -1.0
	_apply_looks()
#endregion
