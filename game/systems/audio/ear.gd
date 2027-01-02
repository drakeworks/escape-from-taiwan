class_name Ear
extends RefCounted
## WP-249 (D-316, KI-120): how loud a sound in the world is for the one who hears it. Every 3D sound the game makes gets its level here.
## - **Near by** ([method level]): Godot adds the nearness to volume_db and cuts at max_db (3 dB) only then. Next to the ear everything was equally loud,
##   whatever its level: fists like a shotgun, a scratch on the car like a crash. Here the cap goes with the level: a sound is as loud as it says up to
##   its unit_size, and less farther off.
## - **Where it is** ([method heard], for what starts now, or asked again now and then for what goes on): far off it loses its highs, and a wall between
##   takes WALL_DB and nearly all of them. So an infected behind a door is not one behind his back.
## What nothing may do is go over the top: the Master bus ends in a limiter (default_bus_layout.tres): Godot 4.2's compressor counts every dB over its
## threshold 2.08 times, so at ratio 1.92 it holds the threshold exactly (test_eft_sound_mix measures it), and a hard ceiling stands behind it.

const WALL_DB := 8.0
const WALL_HZ := 700.0
const FAR_HZ := 4000.0
const FAR_DB := -24.0                # what the highs lose at the end of its reach


## Plays as loud as [param db] within unit_size metres, [param near] dB more right beside it.
static func level(p: AudioStreamPlayer3D, db: float, near := 0.0) -> void:
	p.volume_db = db
	p.max_db = db + near
	p.attenuation_filter_cutoff_hz = 20500.0      # (off: Godot's own goes by loudness, so it dulled every quiet sound beside him)


## [method level], where it is now: [param p] is in the tree and in its place; [param from]: where to look for walls (a step's is the head above it).
static func heard(p: AudioStreamPlayer3D, db: float, near := 0.0, from := Vector3.INF) -> void:
	level(p, db, near)
	var cam := p.get_viewport().get_camera_3d() if p.is_inside_tree() else null
	if cam == null:
		return
	var d := cam.global_position.distance_to(p.global_position)
	var wall := walled(p, from if from != Vector3.INF else p.global_position)
	if wall:
		level(p, db - WALL_DB, near)
	var reach := p.max_distance if p.max_distance > 0.0 else p.unit_size * 12.0
	var lost := FAR_DB if wall else FAR_DB * clampf((d - p.unit_size * 0.5) / reach, 0.0, 1.0)
	# What Godot takes is attenuation_filter_db x (1 - loudness): so much of it that this is lost.
	var loud := db_to_linear(minf(p.volume_db + linear_to_db(p.unit_size / maxf(d, 0.01)), p.max_db)) * clampf(1.0 - d / reach, 0.0, 1.0)
	p.attenuation_filter_cutoff_hz = WALL_HZ if wall else FAR_HZ
	p.attenuation_filter_db = maxf(lost / maxf(1.0 - loud, 0.1), -80.0)


## [method heard] for what goes on (an engine, a loudspeaker): asked ten times a second, it comes and goes by [param step] dB at most, so that a door
## is walked through and not switched.
static func follow(p: AudioStreamPlayer3D, db: float, near := 0.0, from := Vector3.INF, step := 1.5) -> void:
	var was := p.volume_db
	var hz := p.attenuation_filter_cutoff_hz
	heard(p, db, near, from)
	p.volume_db = move_toward(was, p.volume_db, step)
	p.max_db = p.volume_db + near
	p.attenuation_filter_cutoff_hz = lerpf(hz, p.attenuation_filter_cutoff_hz, 0.25)


## True when something solid stands between the listener and [param at].
static func walled(n: Node3D, at: Vector3) -> bool:
	var cam := n.get_viewport().get_camera_3d() if n.is_inside_tree() else null
	if cam == null:
		return false
	var hit := n.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position, at, 1))
	return !hit.is_empty() and !(hit.collider is VehicleBody3D) and !(hit.collider is CharacterBody3D) and (hit.position as Vector3).distance_to(at) > 0.35
