extends "res://tools/qa/test_case.gd"
## QA_ARGS: --fixed-fps 60
## QA_TIMEOUT: 1800
## WP-231: how bodies move, measured and filmed on a bare floor. Every kind that walks the game is driven at the speeds it has there: from rest to its walk, to its run,
## round a bend and to rest again. Measured per kind and speed: how fast the foot that carries it slips over the ground (a planted foot: 0), how deep the lowest sole goes into
## the floor or how high it floats, and the largest jump of a joint from one frame to the next when a clip changes.
##   godot --headless --fixed-fps 60 --path . res://tools/qa/test_runner.tscn -- res://tools/qa/visual/motion_lab.gd
## MOTION_FILM=<folder>: also takes pictures (12 a second, from the side; not --headless); MOTION_ONLY=runner,brute: only these.

const KINDS := [
	# name, catalog entry, [speeds], model scale, clips to try after walking
	["walker", "character.infected_base", [0.45, 0.9, 3.2], 1.0],
	["dress", "character.infected_dress", [0.9, 3.2], 1.0],
	["runner", "character.infected_runner", [1.3, 5.4], 1.0],
	["brute", "character.infected_brute", [0.8, 2.6], 0.0],
	["crawler", "character.infected_crawler", [0.4, 0.9], 1.0],
	["patient", "character.infected_patient", [0.9, 3.2], 0.0],
	["guard", "character.penglai_guard", [1.4, 3.6], 1.0],
	["kao", "character.kao", [1.2, 3.0], 1.0],
	["hui", "character.ah_hui", [1.2, 3.4], 1.0],
	["zhen", "character.zhen", [1.6, 4.4], 1.0],
]
const VARIANTS := {"walker": "res://game/characters/infected/walker.tres", "dress": "res://game/characters/infected/walker.tres", "runner": "res://game/characters/infected/variants/runner.tres",
	"brute": "res://game/characters/infected/variants/brute.tres", "crawler": "res://game/characters/infected/variants/crawler.tres", "patient": "res://game/characters/infected/variants/patient.tres"}

## MOTION_STAIRS=1: up and down a flight of thirteen steps instead (2.25 m in 6 m, as in the hospital and the lab). MOTION_SIDE=1: sideways, backwards, then dying before a wall.
## MOTION_GROUND=off: with nobody's feet placed (BodyGround), the clips as they are. MOTION_SPEEDS=0.45,0.9: at these. MOTION_EVERY=2: a picture every so many of the sixty steps a second (else 5).
## MOTION_ALL=1: everybody in the catalogue who walks, at half, all and one and a half times the speed of their walk; MOTION_PART=0/3: every third of them.
var every := 5
var film := ""
var stairs := false
var cam : Camera3D
var _shot := 0


func _stage() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.62, 0.66, 0.70)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.75, 0.8)
	env.environment.ambient_light_energy = 0.6
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 14.0
	sun.shadow_bias = 0.02
	sun.shadow_normal_bias = 2.0
	add_child(sun)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	(cs.shape as BoxShape3D).size = Vector3(400, 1, 400)
	cs.position.y = -0.5
	body.add_child(cs)
	add_child(body)
	var g := MeshInstance3D.new()
	g.mesh = PlaneMesh.new()
	(g.mesh as PlaneMesh).size = Vector2(400, 400)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial;\nvarying vec3 w;\nvoid vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}\nvoid fragment(){float c=mod(floor(w.x*2.0)+floor(w.z*2.0),2.0);ALBEDO=mix(vec3(0.42),vec3(0.52),c);ROUGHNESS=0.9;}"
	g.material_override = m
	add_child(g)
	if stairs:
		var geo := Node3D.new()
		add_child(geo)
		var kit := MeshKit.new()
		InteriorKit.flight(geo, kit, "concrete", Vector3(0, 0, -4), Vector3(0, 2.25, -10), 3.0, 13)
		kit.build_into(geo, "Steps", false)
	cam = Camera3D.new()
	cam.fov = 40.0
	add_child(cam)
	cam.make_current()


## Where the sole's heel and ball are (world), from the ankle's bone.
func _soles(sk: Skeleton3D, bones: Array) -> Array:
	var out := []
	for b : int in bones:
		var t := sk.global_transform * sk.get_bone_global_pose(b)
		var rest := sk.global_transform * sk.get_bone_global_rest(b)
		var ankle := (rest.origin - sk.global_position).y           # the ankle's height standing at rest
		# The foot at rest is flat: heel and ball in the bone's own space.
		var fwd := -sk.global_transform.basis.z.normalized() if false else sk.global_transform.basis.z.normalized()
		var inv := rest.affine_inverse()
		out.append([t * (inv * (rest.origin - fwd * 0.05 - Vector3(0, ankle, 0))), t * (inv * (rest.origin + fwd * 0.13 - Vector3(0, ankle, 0)))])
	return out


func _drive(b: CharacterBody3D, v: float, yaw_rate: float, secs: float, accel: float, log_: Array, sk: Skeleton3D, bones: Array, film_as := "") -> void:
	var dt := 1.0 / 60.0
	for i in int(secs * 60.0):
		b.rotation.y += yaw_rate * dt
		var cur := Vector2(b.velocity.x, b.velocity.z).length()
		cur = move_toward(cur, v, accel * dt)
		var f := -b.global_transform.basis.z * cur
		b.velocity = Vector3(f.x, 0, f.z)
		b.global_position += b.velocity * dt
		if stairs:
			var h := get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(b.global_position + Vector3(0, 1.2, 0), b.global_position - Vector3(0, 1.5, 0), 1))
			if !h.is_empty():
				b.global_position.y = h.position.y
		# The picture is of the very step just made: a frame waited for besides let the clip run on while the body stood, and every film showed feet sliding that do not.
		var shoot := film != "" and film_as != "" and i % every == 0
		RenderingServer.render_loop_enabled = film == ""
		if shoot:
			var side := b.global_transform.basis.x
			cam.global_position = b.global_position + side * 3.4 + Vector3(0, 0.55, 0)
			cam.look_at(b.global_position + Vector3(0, 0.80, 0))
		await get_tree().physics_frame
		if shoot:
			RenderingServer.force_draw(false, 1.0 / 60.0)          # (drawn by hand: a Mac does not draw a window that is covered, and forty pictures in a row were the same one)
			_shot += 1
			get_viewport().get_texture().get_image().save_jpg("%s/%s_%04d.jpg" % [film, film_as, _shot], 0.85)
		await get_tree().process_frame
		var h_ := b.get_child(0) as HumanoidCharacter
		log_.append([_soles(sk, bones), cur, b.global_position, _knees(sk), h_.ground.steps if h_ and h_.ground else 0, (h_.ground.knees as Array).duplicate() if h_ and h_.ground and h_.ground.weight > 0.0 else [0.0, 0.0]])
	RenderingServer.render_loop_enabled = true


## How far each knee is bent (degrees; 0: a straight leg).
func _knees(sk: Skeleton3D) -> Array:
	var out := []
	for s : String in ["L", "R"]:
		var a := sk.get_bone_global_pose(sk.find_bone("UpperLeg." + s)).origin
		var k := sk.get_bone_global_pose(sk.find_bone("LowerLeg." + s)).origin
		var c := sk.get_bone_global_pose(sk.find_bone("Foot." + s)).origin
		out.append(rad_to_deg((k - a).angle_to(c - k)))
	return out


## How smooth it is: [the largest sudden change of a foot's speed (m/s from one step of 1/60 s to the next, 99 of 100), of a knee's (degrees a second, 99 of 100), steps taken to catch up,
## how far a knee strays from the clip (degrees, 95 of 100, and the most)].
func _smooth(log_: Array) -> Array:
	var foot := []
	var knee := []
	var off := []
	for i in range(2, log_.size()):
		for f in 2:
			var v1 : Vector3 = ((log_[i][0][f][0] + log_[i][0][f][1]) - (log_[i - 1][0][f][0] + log_[i - 1][0][f][1])) * 30.0
			var v0 : Vector3 = ((log_[i - 1][0][f][0] + log_[i - 1][0][f][1]) - (log_[i - 2][0][f][0] + log_[i - 2][0][f][1])) * 30.0
			foot.append((v1 - v0).length())
			knee.append(absf(log_[i][3][f] - 2.0 * log_[i - 1][3][f] + log_[i - 2][3][f]) * 60.0)
			off.append(absf(log_[i][5][f]))
	foot.sort()
	knee.sort()
	off.sort()
	return [foot[int(foot.size() * 0.99)], knee[int(knee.size() * 0.99)], log_[-1][4] - log_[0][4], off[int(off.size() * 0.95)], off[-1]]


## [slip of the carrying foot (m/s, median and 90 of 100), lowest sole (m, 5 of 100), share of time no foot is within 4 cm of the floor]
func _measure(log_: Array) -> Array:
	var slips := []
	var lows := []
	var air := 0
	for i in range(1, log_.size()):
		var a : Array = log_[i - 1][0]
		var c : Array = log_[i][0]
		var best := 1e9
		var slip := 0.0
		for f in 2:
			for k in 2:
				var p : Vector3 = c[f][k]
				if p.y < best:
					best = p.y
					slip = Vector2(p.x - a[f][k].x, p.z - a[f][k].z).length() * 60.0
		lows.append(best)
		if best < 0.06:
			slips.append(slip)
		else:
			air += 1
	slips.sort()
	lows.sort()
	if slips.is_empty():
		return [NAN, NAN, lows[int(lows.size() * 0.05)], 1.0]
	return [slips[slips.size() / 2], slips[int(slips.size() * 0.9)], lows[int(lows.size() * 0.05)], float(air) / log_.size()]


func run() -> void:
	film = OS.get_environment("MOTION_FILM")
	if film != "":
		DirAccess.make_dir_recursive_absolute(film)
	var only := Array(OS.get_environment("MOTION_ONLY").split(",", false))
	stairs = OS.get_environment("MOTION_STAIRS") != ""
	BodyGround.enabled = OS.get_environment("MOTION_GROUND") != "off"
	every = int(OS.get_environment("MOTION_EVERY")) if OS.get_environment("MOTION_EVERY") != "" else 5
	var speeds := Array(OS.get_environment("MOTION_SPEEDS").split_floats(",", false))
	if film != "":
		var hands := preload("res://tools/qa/visual/hands_off.gd").new()
		hands.size = Vector2i(720, 540)
		get_tree().root.add_child(hands)
	_stage()
	var bad := []
	var rough := []
	var kinds : Array = KINDS
	if OS.get_environment("MOTION_ALL") != "":
		kinds = []
		var part := OS.get_environment("MOTION_PART").split("/")
		var n_ := 0
		for m in RegEx.create_from_string("\"(character\\.[a-z0-9_]+)\": \\{").search_all(FileAccess.get_file_as_string("res://game/assets/asset_catalog.tres")):
			var w := float(AssetCatalog.entry(StringName(m.get_string(1))).get("clip_speeds", {}).get("walk", 0.0))
			n_ += 1
			if w > 0.0 and (part.size() < 2 or n_ % int(part[1]) == int(part[0])):
				kinds.append([m.get_string(1).get_slice(".", 1), m.get_string(1), [snappedf(w * 0.5, 0.01), w, snappedf(w * 1.5, 0.01)], 1.0])
	for q : Array in kinds:
		if !only.is_empty() and !only.has(q[0]):
			continue
		var b := CharacterBody3D.new()
		add_child(b)
		var h := (load("res://game/characters/humanoid/humanoid_character.tscn") as PackedScene).instantiate() as HumanoidCharacter
		h.catalog_id = StringName(q[1])
		var s : InfectedSettings = load(VARIANTS[q[0]]) if VARIANTS.has(q[0]) else null
		if s:
			h.model_scale = s.model_scale
		b.add_child(h)
		await frames(5)
		var sk := h.visual.skeleton()
		if h.ground:
			h.ground.watch = true
		var bones := [sk.find_bone("Foot.L"), sk.find_bone("Foot.R")]
		var still := []
		await _drive(b, 0.0, 0.0, 1.5, 6.0, still, sk, bones, q[0] + "_0still")
		var r0 := _measure(still)
		print("MOTION %-8s still      slip %.2f m/s  lowest sole %+.3f m" % [q[0], r0[0], r0[2]])
		if stairs:
			for v : float in [q[2][-2], q[2][-1]]:
				b.global_position = Vector3(0, 0, -2.5)
				b.rotation.y = 0.0
				await _drive(b, v, 0.0, 7.0 / v, 99.0, [], sk, bones, "%s_up%d" % [q[0], int(v * 10)])
				b.rotation.y = PI
				await _drive(b, v, 0.0, 6.0 / v, 99.0, [], sk, bones, "%s_down%d" % [q[0], int(v * 10)])
			b.queue_free()
			continue
		if OS.get_environment("MOTION_SIDE") != "":
			for a : float in [PI * 0.5, PI, -PI * 0.25]:
				for i in 90:
					var f := (b.global_transform.basis * Basis(Vector3.UP, a)).z * -1.3
					b.velocity = Vector3(f.x, 0, f.z)
					b.global_position += b.velocity / 60.0
					await get_tree().physics_frame
					await get_tree().process_frame
					if film != "" and i % 5 == 0 and i > 25:
						cam.global_position = b.global_position - b.global_transform.basis.z * 3.4 + Vector3(1.0, 0.7, 0)
						cam.look_at(b.global_position + Vector3(0, 0.8, 0))
						await RenderingServer.frame_post_draw
						_shot += 1
						get_viewport().get_texture().get_image().save_jpg("%s/%s_side%d_%04d.jpg" % [film, q[0], int(a * 10), _shot], 0.85)
			b.velocity = Vector3.ZERO
			var wall := StaticBody3D.new()
			var ws := CollisionShape3D.new()
			ws.shape = BoxShape3D.new()
			(ws.shape as BoxShape3D).size = Vector3(4, 2.5, 0.2)
			wall.add_child(ws)
			var wm := MeshInstance3D.new()
			wm.mesh = BoxMesh.new()
			(wm.mesh as BoxMesh).size = Vector3(4, 0.5, 0.2)
			wall.add_child(wm)
			add_child(wall)
			wall.global_transform = b.global_transform.translated_local(Vector3(0, 0.25, 0.7))
			await get_tree().physics_frame
			await get_tree().physics_frame
			h.die(0)
			await _drive(b, 0.0, 0.0, 2.0, 8.0, [], sk, bones, q[0] + "_wall")
			b.queue_free()
			continue
		var n := 0
		for v : float in ((speeds if !speeds.is_empty() else q[2]) if OS.get_environment("MOTION_ACTIONS") == "" else []):
			n += 1
			var log_ := []
			await _drive(b, v, 0.0, 1.2, s.acceleration if s else 8.0, [], sk, bones, "%s_%dstart" % [q[0], n])
			await _drive(b, v, 0.0, 3.0, 99.0, log_, sk, bones, "%s_%dgo" % [q[0], n])
			var r := _measure(log_)
			var bend := []
			await _drive(b, v, deg_to_rad(90.0), 1.5, 99.0, bend, sk, bones, "%s_%dturn" % [q[0], n])
			var rb := _measure(bend)
			print("MOTION %-8s %.2f m/s   slip %.2f (90%%: %.2f) = %3.0f%% of its speed   lowest sole %+.3f m   in the air %2.0f%%   in a bend %.2f   clip speed %.2f blend %.2f" % [q[0], v, r[0], r[1],
				r[0] / v * 100.0, r[2], r[3] * 100.0, rb[0], h.tree.get(HumanoidCharacter.PARAM_SPEED_SCALE), h.tree.get(HumanoidCharacter.PARAM_LOCOMOTION)])
			var sm := _smooth(log_)
			print("       %-8s %.2f m/s   jumps: foot %.2f m/s, knee %4.0f deg/s   catch-up steps %d   knee off the clip %.1f deg (most %.1f)" % [q[0], v, sm[0], sm[1], sm[2], sm[3], sm[4]])
			if h.ground and r[0] > v * (0.15 if v < 2.5 else 0.20):          # (a run clip's foot does not go back evenly: that much is its own)
				bad.append("%s %.1f" % [q[0], v])
			if sm[2] > 0:
				rough.append("%s %.1f: %d steps to catch up" % [q[0], v, sm[2]])
			if sm[4] > 12.0:
				rough.append("%s %.1f: a knee %.0f degrees off the clip" % [q[0], v, sm[4]])
		await _drive(b, 0.0, 0.0, 1.2, 8.0, [], sk, bones, q[0] + "_9stop")
		await _drive(b, 0.0, deg_to_rad(120.0), 0.8, 8.0, [], sk, bones, q[0] + "_9spin")
		if OS.get_environment("MOTION_ACTIONS") != "":
			for act : StringName in [&"attack_1", &"attack_2", &"hit", &"stagger"]:
				h.play_action(act)
				await _drive(b, 0.0, 0.0, 1.5, 8.0, [], sk, bones, "%s_act_%s" % [q[0], act])
			h.die(1 if OS.get_environment("MOTION_ACTIONS") == "2" else 0)
			await _drive(b, 0.0, 0.0, 3.0, 8.0, [], sk, bones, q[0] + "_death")
		b.queue_free()
		await frames(2)
	check(bad.is_empty(), "no kind's feet slip by more than 15 of 100 of its speed (20 in a run) %s" % [bad])
	check(rough.is_empty(), "who goes straight on takes no step to catch up, and his knees do what the clip does %s" % [rough])
