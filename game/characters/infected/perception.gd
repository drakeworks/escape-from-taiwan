class_name Perception
extends Node
## Infected senses (WP-022, D-044): sight on a timer and hearing through a NoiseListener. Reports only;
## behaviour (WP-023) reacts to [signal state_changed], [member last_known_position] and
## [member investigate_target].
## - Sight: every [code]perception_interval[/code] s the player is checked for range, field of view
##   (or proximity) and line of sight (world layer, to the player's eyes and chest). Visibility =
##   distance × angle × stance (crouch/sprint) × light; awareness rises with it and decays unseen.
## - States: CALM < suspicious ≤ SUSPICIOUS < alerted ≤ ALERTED (drops back below the midpoint).
## - Screams (WP-027): another infected's scream alerts it towards the screamer's last known player
##   position (no sight, so it does not scream in turn).
## - Hearing: a noise (not from infected) sets an investigate target, offset by uncertainty, and raises
##   awareness up to just below "alerted" – only sight confirms a target.
## - Debug: with the F11 AI overlay on, an awareness label and the sight cone are shown.

signal state_changed(old_state: int, new_state: int)
signal target_spotted(target: Node3D)
signal noise_heard(event: NoiseEvent, confidence: float)
## A scream from another infected alerted this one (WP-027).
signal scream_heard(event: NoiseEvent)

enum Alert { CALM, SUSPICIOUS, ALERTED }
const STATE_NAMES := ["calm", "suspicious", "alerted"]
const SIGHT_MASK := 1

var agent : AIAgent
var settings : InfectedSettings
var listener : NoiseListener
var awareness := 0.0
var state : Alert = Alert.CALM
var target : Node3D = null:           # (someone taken out of the world since the last look is nobody: WP-233)
	get: return target if is_instance_valid(target) else null
var can_see_target := false
var last_visibility := 0.0
var last_known_position := Vector3.ZERO
var has_last_known := false
var investigate_target := Vector3.ZERO
var investigate_confidence := 0.0
var has_investigate := false
## >= 0 overrides the light level (tests, scripted scenes); < 0 uses the EnvironmentController.
var light_override := -1.0
## The test menu's switch (WP-233): nobody notices anybody.
static var blind := false
## How far those see who have not noticed anything, of what they see otherwise: less while the streets rest (StreetDirector, WP-250).
static var at_rest := 1.0
var active := true
## Who besides the player it can target (WP-144: the infected also go for Penglai's guards).
var target_categories : Array[StringName] = [&"survivor"]
## Multiplies the check interval (PopulationManager LOD, WP-025: 4 when reduced).
var interval_scale := 1.0
var checks := 0
## Alerts received through screams (tests, debug).
var relayed_alerts := 0
var _timer : Timer
var _last_check_ms := 0
var _debug_label : Label3D
var _debug_cone : MeshInstance3D


func _ready() -> void:
	agent = get_parent() as AIAgent
	settings = agent.settings as InfectedSettings
	_timer = Timer.new()
	_timer.wait_time = settings.perception_interval
	_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	_timer.timeout.connect(_check)
	add_child(_timer)
	_timer.start(randf_range(0.01, settings.perception_interval))
	listener = NoiseListener.new()
	listener.name = "Ears"
	listener.hearing = settings.hearing
	listener.position = Vector3(0, settings.eye_height, 0)
	agent.add_child.call_deferred(listener)
	listener.heard.connect(_on_heard)


func set_active(on: bool) -> void:
	active = on
	listener.enabled = on
	if on:
		_timer.start(randf_range(0.01, settings.perception_interval))
	else:
		_timer.stop()
	_update_debug()


func reset() -> void:
	awareness = 0.0
	can_see_target = false
	has_last_known = false
	has_investigate = false
	investigate_confidence = 0.0
	_set_state(Alert.CALM)
	_last_check_ms = PlayClock.msec()


func eye_position() -> Vector3:
	return agent.global_position + Vector3(0, settings.eye_height, 0)


## Facing of the model (AIAgent turns its facing node), flattened.
func forward() -> Vector3:
	var n : Node3D = agent.facing_node if agent.facing_node else agent
	var f := -n.global_transform.basis.z
	f.y = 0.0
	return f.normalized() if f.length() > 0.001 else Vector3.FORWARD


## It knows of nobody: a blow comes out of nowhere (WP-252). Not for one whose senses are switched off.
func is_unaware() -> bool:
	return active and !blind and state != Alert.ALERTED and !can_see_target


## 1 by day .. 0 at night, and 0 at any hour deep below the street (WP-246: the tunnels are as black at noon as at midnight).
func light_level() -> float:
	if light_override >= 0.0:
		return clampf(light_override, 0.0, 1.0)
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return (env.daylight() if env and env.has_method("daylight") else 1.0) * (1.0 - T101Lighting.underground)


## How much [param t]'s torch gives him away (WP-246): 0 without one or by day .. 1 in the dark.
func torch_of(t: Node3D) -> float:
	var torch := Torch.of(t)
	return torch.shine(1.0 - light_level()) if torch and torch.on else 0.0


## The human to track (WP-052): the nearest visible one among the player and survivors; with none in
## sight, the player.
func find_target() -> Node3D:
	if blind:
		return null
	var players := EntityRegistry.get_entities(&"player")
	var fallback : Node3D = players[0] as Node3D if players.size() else null
	var others : Array = []
	for c in target_categories:
		others.append_array(EntityRegistry.get_entities(c))
	if others.is_empty():
		return fallback
	var best : Node3D = null
	var best_d := INF
	for e in players + others:
		var n := e as Node3D
		if n == null or !n.is_inside_tree() or bool(n.get("is_dead")):
			continue
		var d := n.global_position.distance_squared_to(agent.global_position)
		if d < best_d and visibility_of(n) > 0.0:
			best_d = d
			best = n
	return best if best else fallback


#region Sight
func _check() -> void:
	if !active or !agent.is_inside_tree():
		return
	# start(phase) also set wait_time; restore the real interval after the random first tick.
	if !is_equal_approx(_timer.wait_time, settings.perception_interval * interval_scale):
		_timer.wait_time = settings.perception_interval * interval_scale
	checks += 1
	var now := PlayClock.msec()
	var dt := clampf((now - _last_check_ms) / 1000.0, 0.0, settings.perception_interval * interval_scale * 3.0) if _last_check_ms > 0 else settings.perception_interval
	_last_check_ms = now
	target = find_target()
	last_visibility = visibility_of(target) if target else 0.0
	can_see_target = last_visibility > 0.0
	if can_see_target:
		awareness = minf(awareness + last_visibility * settings.awareness_gain * dt, 1.0)
		last_known_position = target.global_position
		has_last_known = true
	elif !_lit_from_behind(dt):
		awareness = maxf(awareness - settings.awareness_decay * dt, 0.0)
	_update_state()
	_update_debug()


## The beam falls on his back in the dark (WP-246): he sees his own shadow jump ahead of him, and turns to look. Never more than suspicious by that alone.
func _lit_from_behind(dt: float) -> bool:
	if target == null or blind or state == Alert.ALERTED:
		return false
	var shine := torch_of(target)
	if shine < 0.5 or target.global_position.distance_to(agent.global_position) > settings.torch_behind or !Torch.of(target).lights_up(eye_position()) or !_line_of_sight(eye_position(), target):
		return false
	var was := awareness
	awareness = clampf(awareness + settings.torch_behind_gain * dt, awareness, maxf(awareness, settings.suspicious_threshold + 0.05))
	if awareness >= settings.suspicious_threshold and (was < settings.suspicious_threshold or !has_investigate):
		investigate_target = target.global_position
		investigate_confidence = 0.8
		has_investigate = true
	return true


## 0 when [param t] cannot be seen, else how visible it is (0..~1.3).
func visibility_of(t: Node3D) -> float:
	if blind:
		return 0.0
	if Reek.on and state != Alert.ALERTED and t.is_in_group(&"Player"):
		return 0.0   # (stinky tofu: WP-215)
	var eye := eye_position()
	var to := t.global_position - agent.global_position
	to.y = 0.0
	var d := to.length()
	var sight := settings.sight_range * Weather.sight_factor(get_tree())   # rain shortens sight (WP-131)
	if at_rest < 1.0 and state == Alert.CALM and t.is_in_group(&"Player"):
		sight *= at_rest
	if state != Alert.ALERTED and t.get("is_crouching"):
		sight *= settings.crouch_sight
	var torch := torch_of(t)   # a light in the dark is seen from further off, furthest by who looks into it (WP-246)
	if torch > 0.0:
		sight *= lerpf(1.0, settings.torch_dazzle if Torch.of(t).lights_up(eye) else settings.torch_sight, torch)
	if d > sight:
		return 0.0
	var angle_f := 1.0
	if d > settings.sight_proximity:
		var ang := rad_to_deg(forward().angle_to(to.normalized()))
		if ang > settings.sight_fov_deg * 0.5:
			return 0.0
		angle_f = lerpf(1.0, 0.6, ang / (settings.sight_fov_deg * 0.5))
	if !_line_of_sight(eye, t):
		return 0.0
	var dist_f := lerpf(1.0, 0.4, clampf(d / sight, 0.0, 1.0))
	var stance := 1.0
	if t.get("is_crouching"):
		stance = settings.crouch_visibility
	elif t.get("is_sprinting"):
		stance = settings.sprint_visibility
	var light := maxf(lerpf(settings.dark_visibility, 1.0, light_level()), torch)
	return dist_f * angle_f * stance * light


func _line_of_sight(eye: Vector3, t: Node3D) -> bool:
	var space := agent.get_world_3d().direct_space_state
	var points := [t.global_position]
	var cam = t.get("camera")
	if cam is Node3D:
		points.push_front((cam as Node3D).global_position)
	for p in points:
		var q := PhysicsRayQueryParameters3D.create(eye, p, SIGHT_MASK)
		# exclude returns a copy: build the list, then assign it.
		var ex : Array[RID] = [agent.get_rid()]
		if t is CollisionObject3D:
			ex.append((t as CollisionObject3D).get_rid())
		q.exclude = ex
		if space.intersect_ray(q).is_empty():
			return true
	return false
#endregion


## Being hurt (WP-023): the hit's origin becomes the investigate target and awareness rises to at
## least between suspicious and alerted (only sight alerts).
func notice_hit(point: Vector3) -> void:
	if !active:
		return
	investigate_target = point
	investigate_confidence = 1.0
	has_investigate = true
	var mid := (settings.suspicious_threshold + settings.alerted_threshold) * 0.5
	if awareness < mid:
		awareness = mid
	_update_state()
	_update_debug()


## Told where the player is (who a StreetDirector sends after him, WP-250): alerted, without having seen him.
func knows(point: Vector3) -> void:
	if !active or blind:
		return
	last_known_position = point
	has_last_known = true
	investigate_target = point
	investigate_confidence = 1.0
	has_investigate = true
	awareness = maxf(awareness, 1.0)
	_update_state()


#region Hearing
func _on_heard(event: NoiseEvent) -> void:
	if blind:
		return
	if Reek.on and state != Alert.ALERTED and event.type != NoiseEvent.Type.GUNSHOT and event.source and event.source.is_in_group(&"Player"):
		return
	if !active or (event.source and event.source == agent):
		return
	if event.type == NoiseEvent.Type.SCREAM:
		_on_scream(event)
		return
	if event.source and (event.source.is_in_group(&"infected") or event.source is Infected):
		return
	var confidence := clampf((1.0 - event.distance / maxf(event.effective_radius, 0.01)) * (0.5 + event.loudness), 0.1, 1.0)
	if at_rest < 1.0 and state == Alert.CALM and event.type == NoiseEvent.Type.FOOTSTEP:
		confidence = maxf(confidence * at_rest, 0.1)
	var spread := (1.0 - confidence) * 3.0
	investigate_target = event.position + Vector3(randf_range(-spread, spread), 0, randf_range(-spread, spread))
	investigate_confidence = confidence
	has_investigate = true
	var cap := settings.alerted_threshold - 0.01
	if awareness < cap:
		awareness = minf(awareness + confidence * settings.hearing_awareness, cap)
	_update_state()
	_update_debug()
	noise_heard.emit(event, confidence)


## Another infected screamed (WP-027): alerted towards where the screamer last placed the player. The
## relayed alert carries no sight, so this infected does not scream in turn (bounded propagation).
func _on_scream(event: NoiseEvent) -> void:
	if state == Alert.ALERTED:
		return
	var point := event.position
	var other = event.source.get("perception") if event.source else null
	if other and other.has_last_known:
		point = other.last_known_position
	last_known_position = point
	has_last_known = true
	investigate_target = point
	investigate_confidence = 1.0
	has_investigate = true
	awareness = maxf(awareness, settings.alerted_threshold)
	relayed_alerts += 1
	_update_state()
	_update_debug()
	scream_heard.emit(event)
#endregion


func _update_state() -> void:
	var s := state
	if awareness >= settings.alerted_threshold:
		s = Alert.ALERTED
	elif state == Alert.ALERTED and awareness >= (settings.alerted_threshold + settings.suspicious_threshold) * 0.5:
		s = Alert.ALERTED
	elif awareness >= settings.suspicious_threshold:
		s = Alert.SUSPICIOUS
	else:
		s = Alert.CALM
	_set_state(s)


func _set_state(s: Alert) -> void:
	if s == state:
		return
	var old := state
	state = s
	state_changed.emit(old, s)
	if s == Alert.ALERTED and target:
		target_spotted.emit(target)


#region Debug (F11 AI overlay)
func _update_debug() -> void:
	var on := active and NoiseSystem.overlay_enabled and agent.is_inside_tree()
	if !on:
		if _debug_label:
			_debug_label.visible = false
			_debug_cone.visible = false
		return
	if _debug_label == null:
		_debug_label = Label3D.new()
		_debug_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_debug_label.no_depth_test = true
		_debug_label.font_size = 48
		_debug_label.outline_size = 12
		_debug_label.pixel_size = 0.008
		_debug_label.position = Vector3(0, settings.eye_height + 0.6, 0)
		agent.add_child(_debug_label)
		_debug_cone = MeshInstance3D.new()
		_debug_cone.mesh = _cone_mesh()
		_debug_cone.position = Vector3(0, settings.eye_height, 0)
		(agent.facing_node if agent.facing_node else agent).add_child(_debug_cone)
	_debug_label.visible = true
	_debug_cone.visible = true
	var bars := int(round(awareness * 10.0))
	_debug_label.text = "%s %s %.2f" % ["|".repeat(bars) + ".".repeat(10 - bars), STATE_NAMES[state], awareness]
	_debug_label.modulate = [Color(0.6, 0.9, 0.6), Color(1.0, 0.8, 0.2), Color(1.0, 0.25, 0.2)][state]


func _cone_mesh() -> ImmediateMesh:
	var m := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.8, 0.2)
	m.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	var half := deg_to_rad(settings.sight_fov_deg * 0.5)
	var r := settings.sight_range
	var prev := Vector3.ZERO
	for i in 13:
		var a := lerpf(-half, half, i / 12.0)
		var p := Vector3(-sin(a) * r, 0, -cos(a) * r)
		if i == 0 or i == 12:
			m.surface_add_vertex(Vector3.ZERO)
			m.surface_add_vertex(p)
		if i > 0:
			m.surface_add_vertex(prev)
			m.surface_add_vertex(p)
		prev = p
	m.surface_end()
	return m
#endregion
