class_name EndStage
extends Node3D
## The stages the endings are played on (WP-212 stage 3, D-285): each a small set in a world of its own, put together from the city's
## parts, with a light, a camera and people who stand still. EndFilm plays them.

const PEOPLE_LOOKS := {"hui": &"character.ah_hui", "jun": &"character.jun", "maya": &"character.maya", "lin": &"character.dr_lin", "chen": &"character.captain_chen", "kao": &"character.kao"}

var cam : Camera3D
var env : Environment
var sun : DirectionalLight3D
var kit := MeshKit.new()
var _mats := {}
var _glide : Tween
## Things a film changes while it runs (lamps, leaves, somebody).
var lamps : Array[OmniLight3D] = []
var cast := {}
var marks := {}


func _init() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)
	cam = Camera3D.new()
	cam.far = 3000.0
	add_child(cam)


#region Tools
## [param top], [param horizon]: the sky; [param air]: the haze and how thick; [param light]: the sun, its strength, height and side (degrees).
func light_up(top: Color, horizon: Color, ambient: Color, ambient_e: float, air: Color, thick: float, light: Color, light_e: float, high: float, side: float) -> void:
	var s := Sky.new()
	var m := ProceduralSkyMaterial.new()
	m.sky_top_color = top
	m.sky_horizon_color = horizon
	m.ground_horizon_color = horizon
	m.ground_bottom_color = horizon.darkened(0.5)
	m.sun_angle_max = 12.0
	m.sun_curve = 0.12
	s.sky_material = m
	env.background_mode = Environment.BG_SKY
	env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = ambient
	env.ambient_light_energy = ambient_e
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.05
	env.fog_enabled = thick > 0.0
	env.fog_light_color = air
	env.fog_density = thick
	env.fog_sky_affect = 0.15
	sun.light_color = light
	sun.light_energy = light_e
	sun.visible = light_e > 0.0
	sun.rotation_degrees = Vector3(-high, side, 0)


func paint(key: String, col: Color, rough := 0.7, metal := 0.0, glow := 0.0) -> String:
	if !_mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = rough
		m.metallic = metal
		if glow > 0.0:
			m.emission_enabled = true
			m.emission = col
			m.emission_energy_multiplier = glow
		_mats[key] = m
		kit.set_material(key, m)
	return key


func built() -> void:
	kit.build_into(self, "Set", false)


func part(what: String, at: Vector3, yaw := 0.0, tint := Color.WHITE, old := 0.3, size := 1.0) -> Node3D:
	var n := StreetKit.single(what, tint, old)
	add_child(n)
	n.position = at
	n.rotation.y = yaw
	n.scale = Vector3.ONE * size
	return n


func lamp(at: Vector3, col: Color, energy: float, reach: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = at
	o.light_color = col
	o.light_energy = energy
	o.omni_range = reach
	o.set_meta(&"full", energy)
	add_child(o)
	lamps.append(o)
	return o


## Somebody, looking towards [param to]. [param clip]: a clip of the catalogue's; [param late]: seconds into it, so that no two move together.
func person(who: String, look: StringName, at: Vector3, to: Vector3, clip := &"idle", late := 0.0) -> HumanoidVisual:
	var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
	v.catalog_id = look
	add_child(v)
	v.position = at
	var d := to - at
	v.rotation.y = atan2(-d.x, -d.z)
	v.play(clip, 0.0)
	if v.animation_player and late > 0.0:
		v.animation_player.advance(late)
	cast[who] = v
	return v


func band_on(v: HumanoidVisual) -> void:
	var s := v.socket(&"hand_l")
	if s:
		var b := StreetKit.single("band_blue", Color.WHITE, 0.1)
		b.position = Vector3(0, -0.02, 0)
		s.add_child(b)


func sea(deep := Color(0.02, 0.045, 0.055), shallow := Color(0.10, 0.12, 0.12), swell := 0.5, at := Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(2400, 2400)
	p.material = StreetKit.water_material(deep, shallow, swell)
	mi.mesh = p
	mi.position = at
	add_child(mi)


## The camera from one place to another; at once if [param seconds] is 0 or motion is reduced (then it stands at the end).
func shot(from: Vector3, look: Vector3, to := Vector3.INF, look_to := Vector3.INF, seconds := 0.0, fov := 45.0) -> void:
	if _glide:
		_glide.kill()
	cam.current = true
	cam.fov = fov
	if to == Vector3.INF:
		to = from
	if look_to == Vector3.INF:
		look_to = look
	var set_at := func(k: float) -> void:
		cam.position = from.lerp(to, k)
		cam.look_at_from_position(cam.position, look.lerp(look_to, k))
	if seconds <= 0.0 or StorySequence.fast or still():
		set_at.call(0.5 if still() else 0.0)
		return
	set_at.call(0.0)
	_glide = create_tween()
	_glide.tween_method(set_at, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


static func still() -> bool:
	var acc := (Engine.get_main_loop() as SceneTree).root.get_node_or_null(^"Accessibility")
	return acc != null and bool(acc.get("reduced_motion"))
#endregion
