class_name Lessons
extends Node
## WP-247 (D-314, KI-122): the controls, one short line at a time, each when it is first of use: "[E] use what you look at" before the first thing to
## use, "[Left click] hit" when the first infected comes. A line stays until the player has done it once and never comes again in that game; what is not
## of use just now waits. The keys are the player's own (InputLabels: rebound keys, a pad's buttons). Options, Accessibility: "Show a control when it is
## first needed" (on). Not in free roam, not over a screen, not in a vehicle.
## A child of the player. What has been learned is kept in the save (the global "lessons"); a save from after the first supply run without it has learned
## everything. The story may bring a line forward: Lessons.offer(tree, &"run").

signal shown(id: StringName)
signal learned(id: StringName)

const KEY := "lessons"
## In the order they are asked for; of several that fit, the first one is shown. {action} becomes a key's name in a box.
const LIST := [
	[&"hit", "{action_primary} hit"],
	[&"heavy", "Hold {action_primary} and let go: hit hard"],
	[&"block", "Hold {action_secondary} block"],
	[&"shove", "{melee} push them away from you"],
	[&"aim", "Hold {action_secondary} aim"],
	[&"reload", "{reload} reload"],
	[&"power", "{power_use} use your power"],
	[&"wheel", "{jump} handbrake, {sprint} horn, {interact} get out"],
	[&"run", "Hold {sprint} run"],
	[&"look", "{mouse} look round"],
	[&"use", "{interact} use what you look at"],
	[&"walk", "{forward}{left}{back}{right} walk"],
	[&"torch", "{flashlight} torch on and off"],
	[&"crouch", "Hold {crouch} walk crouched: they see and hear you later, and a blow they do not expect counts double"],
	[&"heal", "{inventory} your bag: use a bandage from it"],
	[&"bag", "{inventory} your bag"],
	[&"quick", "{quickslot_1}{quickslot_2} what you have in your hand"],
	[&"throw", "Hold {throw} and let go: throw"],
	[&"climb", "{jump} climb over"],
	[&"journal", "{journal} what there is to do"],
	[&"map", "{map} the map"],
	[&"drive", "A long way: {interact} at a car or a scooter to drive it"],
]
const NAMES := {"LMB": "Left click", "RMB": "Right click", "MMB": "Middle click"}
const EVERY := 0.2          # s between looks at what fits
const PAUSE := 0.9          # s between one line and the next
const FITS_NOT := 1.5       # s a line stays after its moment has passed
const LONG := 30.0          # s: nobody has to look at one line for ever; it comes again after AGAIN
const AGAIN := 75.0
const LOW := 0.74           # of the screen's height: the line's lower edge
const FAR := 350.0          # m to the next objective: worth driving (WP-252)
const NEAR_CAR := 30.0
const FIGHT := 13.0         # m: an infected after him nearer than this is a fight

## Off: nothing is shown or learned (tests, films).
static var enabled := true

var player : PlayerController
## The line on the screen, or &"".
var current : StringName = &""
var panel : PanelContainer
var _row : HBoxContainer
var _layer : CanvasLayer
var _offered := {}
var _not_before := {}       # id -> _clock
var _clock := 0.0
var _tick := 0.0
var _wait := 1.2
var _unfit := 0.0
var _since := 0.0
var _done := false          # the line on the screen has been done: it says so and goes
var _tween : Tween
var _yaw := INF
var _pitch := 0.0
var _turned := 0.0
var _at := Vector3.INF
var _walked := 0.0
var _held := {}             # id -> seconds it has been done
var _weapon : Node
var _usable := false
var _push := 0.0
var _drove := false


static func of(p: Node) -> Lessons:
	return p.get_node_or_null(^"Lessons") as Lessons if p else null


## The story brings a line forward: it is shown as soon as the ones before it are done.
static func offer(tree: SceneTree, id: StringName) -> void:
	var l := of(tree.get_first_node_in_group(&"Player"))
	if l:
		l._offered[id] = true


func _ready() -> void:
	player = get_parent() as PlayerController
	_build()
	_connect.call_deferred()
	InputHelper.device_changed.connect(func(_d, _i): if current != &"" and !_done: _write(current))


#region What has been learned
func done() -> Dictionary:
	var d = CogitoSceneManager.get_global(KEY)
	if d is Dictionary:
		return d
	d = {}
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm and bool(mm.get_flag("a1_hui_home", false)):       # a game from before this, or a later chapter: he knows his way
		for e in LIST:
			d[String(e[0])] = true
	CogitoSceneManager.set_global(KEY, d)
	return d


func knows(id: StringName) -> bool:
	return done().has(String(id))


func learn(id: StringName) -> void:
	if knows(id) or !_on():
		return
	done()[String(id)] = true
	learned.emit(id)
	if current == id:
		_say_done()


func _on() -> bool:
	if !enabled or GameMode.is_free_roam():
		return false
	var acc := get_node_or_null(^"/root/Accessibility")
	return acc == null or bool(acc.get("lessons"))
#endregion


#region What the player does
func _connect() -> void:
	if !is_instance_valid(player):
		return
	var pic = player.player_interaction_component
	pic.interactive_object_detected.connect(func(nodes: Array): _usable = nodes.any(func(n): return is_instance_valid(n) and n.get("input_map_action") == "interact" and !n.get("is_disabled")))
	pic.nothing_detected.connect(func(): _usable = false)
	pic.interaction_performed.connect(func(_n, action): if action == "interact": learn(&"use"))
	var bare := player.find_child("BareHands", true, false)
	if bare:
		bare.shove_started.connect(func(_w): learn(&"shove"))
		bare.swing_started.connect(_on_swing)
	var t := player.get_node_or_null(^"Torch")
	if t:
		t.switched.connect(func(_o): learn(&"torch"))
	var c := player.get_node_or_null(^"PowerCaster")
	if c:
		c.cast_started.connect(func(_p): learn(&"power"))
	var th := player.get_node_or_null(^"Throwing")
	if th:
		th.thrown.connect(func(_i, _v): learn(&"throw"))
	var v := _vault()
	if v:
		v.vaulted.connect(func(_k, _a, _b): learn(&"climb"))


func _vault() -> EFTVault:
	return player.get_node_or_null(^"Vault") as EFTVault


func _on_swing(hard: bool) -> void:
	learn(&"heavy" if hard else &"hit")
	if hard:
		learn(&"hit")


func _watch_weapon() -> void:
	var w : Node = player.player_interaction_component.equipped_wieldable_node if player.player_interaction_component.is_wielding else null
	if w == _weapon:
		return
	_weapon = w
	if w is MeleeWieldable and !w.swing_started.is_connected(_on_swing):
		w.swing_started.connect(_on_swing)
	elif w is RangedWieldable and !w.reload_started.is_connected(_on_reload):
		w.reload_started.connect(_on_reload)


func _on_reload() -> void:
	learn(&"reload")


## Seconds on end of something that is held.
func _keep(id: StringName, is_so: bool, delta: float, enough: float) -> void:
	if knows(id):
		return
	_held[id] = _held.get(id, 0.0) + delta if is_so else 0.0
	if _held[id] >= enough:
		learn(id)


func _input(event: InputEvent) -> void:
	if event.is_echo() or !event.is_pressed() or player == null or bool(player.get("is_dead")) or get_tree().paused:
		return
	for id : StringName in [&"inventory", &"journal", &"map"]:
		if event.is_action_pressed(id):
			learn(&"bag" if id == &"inventory" else id)
			if id == &"inventory":
				learn(&"heal")
	for k in 4:
		if event.is_action_pressed("quickslot_%d" % (k + 1)):
			learn(&"quick")


func _watch(delta: float) -> void:
	var free := !player.is_movement_paused
	var head := player.get_viewport().get_camera_3d()
	var yaw := player.global_rotation.y
	var pitch := head.global_rotation.x if head else 0.0
	if _yaw != INF and free:
		_turned += absf(angle_difference(_yaw, yaw)) + absf(pitch - _pitch)
		if _turned > deg_to_rad(40.0):
			learn(&"look")
	_yaw = yaw
	_pitch = pitch
	var at := player.global_position
	var step := Vector2(at.x - _at.x, at.z - _at.z).length() if _at != Vector3.INF else 0.0
	if free and step < 0.5 and player.get_move_input().length_squared() > 0.1:       # (not when he is put somewhere)
		_walked += step
		if _walked > 1.2:
			learn(&"walk")
	_at = at
	_keep(&"run", player.is_sprinting and step > 0.0, delta, 0.4)
	_keep(&"crouch", player.is_crouching, delta, 0.5)
	var driving := player.has_meta(&"in_vehicle")
	if driving:
		learn(&"drive")
		_keep(&"wheel", Input.is_action_pressed(&"jump"), delta, 0.15)
	elif _drove:
		learn(&"wheel")
	_drove = driving
	_watch_weapon()
	_keep(&"block", _weapon is MeleeWieldable and (_weapon as MeleeWieldable).is_blocking(), delta, 0.25)
	_keep(&"aim", _weapon is RangedWieldable and (_weapon as RangedWieldable).is_aiming(), delta, 0.2)
#endregion


#region What fits now
## The nearest infected that is after him, within [param far] metres; INF if none.
func threat(far := FIGHT) -> float:
	var best := INF
	for e in EntityRegistry.get_in_radius(&"infected", player.global_position, far):
		var per = e.get("perception")
		if per and !bool(e.get("is_dead")) and per.state == Perception.Alert.ALERTED and per.target == player:
			best = minf(best, e.global_position.distance_to(player.global_position))
	return best


func _unaware() -> bool:
	for e in EntityRegistry.get_in_radius(&"infected", player.global_position, 20.0):
		var per = e.get("perception")
		if per and !bool(e.get("is_dead")) and per.state != Perception.Alert.ALERTED and absf(e.global_position.y - player.global_position.y) < 3.0 and !_behind_him(e):
			return true
	return false


func _behind_him(e: Node3D) -> bool:
	return (e.global_position - player.global_position).normalized().dot(-player.global_basis.z) < 0.4


func _flag(f: String) -> bool:
	var mm := get_node_or_null(^"/root/MissionManager")
	return mm != null and bool(mm.get_flag(f, false))


func fits(id: StringName) -> bool:
	if player.has_meta(&"in_vehicle"):
		return id == &"wheel"
	if _offered.has(id):
		return true
	var near := threat()
	var fight := near < INF
	var melee := _weapon == null or _weapon is MeleeWieldable
	match id:
		&"hit":
			return fight and melee
		&"heavy":
			return fight and melee and knows(&"hit")
		&"block":
			return fight and near < 7.0 and knows(&"hit") and _weapon is MeleeWieldable and (_weapon as MeleeWieldable).def != null and (_weapon as MeleeWieldable).def.can_block
		&"shove":
			return near < 5.0 and knows(&"hit")
		&"aim":
			return _weapon is RangedWieldable
		&"reload":
			var r := _weapon as RangedWieldable
			return r != null and r.item != null and r.item.rounds() * 2 < r.item.magazine()
		&"power":
			var c := player.get_node_or_null(^"PowerCaster")
			return fight and near > 3.0 and c != null and c.get("equipped") != &"" and knows(&"hit")
	if fight:
		return false
	match id:
		&"look":
			return true
		&"use":
			return _usable
		&"walk":
			return knows(&"look")
		&"run":
			return _walked > 60.0
	if !_flag("a1_fever_done"):       # the rest is of no use in the first shop, nor on the night that follows
		return false
	match id:
		&"torch":
			return Torch.has(player) and _dark()
		&"crouch":
			return _unaware()
		&"heal":
			return _hurt() and _bandage()
		&"bag", &"journal":
			return knows(&"walk")
		&"map":
			return _flag("a1_morning_done") and knows(&"journal")
		&"quick":
			return _in_hand_ready() >= 2
		&"throw":
			var t := player.get_node_or_null(^"Throwing")
			return t != null and t.current() != &""
		&"climb":
			return _push > 0.5
		&"drive":
			return _flag("a1_done") and _far_to_go() and _car_near()
	return false


## The way to what he is after is a long one, in a straight line.
func _far_to_go() -> bool:
	var mm := get_node_or_null(^"/root/MissionManager")
	var o : MissionObjective = mm.current_objective(mm.tracked) if mm and mm.tracked != &"" else null
	var mk := ObjectivePlaces.find(get_tree(), o.marker_key()) if o else null
	return mk != null and mk.global_position.distance_to(player.global_position) > FAR


func _car_near() -> bool:
	for c in get_tree().get_nodes_in_group(&"drivable_cars"):
		var car := c as DrivableCar
		if car and !car.stowed and car.locked_text == "" and car.fuel > 1.0 and car.is_visible_in_tree() and car.global_position.distance_to(player.global_position) < NEAR_CAR:
			return true
	return false


func _dark() -> bool:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return T101Lighting.underground > 0.5 or (env != null and env.has_method(&"daylight") and float(env.call(&"daylight")) < 0.35)


func _hurt() -> bool:
	var h := player.get_attribute("health")
	return h != null and h.value_current < h.value_max * 0.6


func _bandage() -> bool:
	return [&"bandage", &"first_aid_kit"].any(func(i): return StoryKit.count(get_tree(), i) > 0)


## How many of the number keys have something to them.
func _in_hand_ready() -> int:
	var eq := player.get("equipment") as EFTEquipment
	var n := 0
	for k in EquipmentPD.QUICK_SLOTS:
		if eq and eq.quick_key(k) != "":
			n += 1
	return n
#endregion


func _process(delta: float) -> void:
	if player == null or !_on():
		_hide_now()
		return
	_clock += delta
	if bool(player.get("is_dead")):
		_hide_now()
		return
	_watch(delta)
	var away := PlayerHudManager.screen_open(get_tree(), player)
	panel.visible = current != &"" and !away
	if panel.visible:
		_place()
		panel.visible = !_over_prompts()
	if _done:
		return
	if away:
		return
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = EVERY
	if !knows(&"climb"):
		var v := _vault()
		_push = _push + EVERY if v and player.get_move_input().y < -0.5 and !v.plan_ahead().is_empty() else 0.0
	if current != &"":
		_since += EVERY
		var fit := fits(current)
		_unfit = 0.0 if fit else _unfit + EVERY
		if _unfit > FITS_NOT or _since > LONG or (fit and _more_urgent()):
			if _since > LONG:
				_not_before[current] = _clock + AGAIN
				_offered.erase(current)
			_drop()
		return
	_wait -= EVERY
	if _wait <= 0.0:
		var id := _next()
		if id != &"":
			_show(id)


func _next() -> StringName:
	for e in LIST:
		if !knows(e[0]) and _clock >= float(_not_before.get(e[0], 0.0)) and fits(e[0]):
			return e[0]
	return &""


## A fight does not wait for "[M] the map".
func _more_urgent() -> bool:
	return !(current in [&"hit", &"heavy", &"block", &"shove", &"aim", &"reload", &"power"]) and threat() < INF


#region The line
func _build() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 3
	_layer.add_to_group(PlayerHudManager.LAYERS)
	add_child(_layer)
	panel = PanelContainer.new()
	panel.name = "Lesson"
	panel.theme = load("res://framework/ui/theme/Cogito_Theme_A.tres")
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = LOW
	panel.anchor_bottom = LOW
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var back := StyleBoxFlat.new()
	back.bg_color = Color(UILook.NIGHT, 0.72)
	back.set_corner_radius_all(5)
	back.content_margin_left = 14
	back.content_margin_right = 16
	back.content_margin_top = 8
	back.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", back)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 7)
	panel.add_child(_row)
	panel.visible = false
	_layer.add_child(panel)


## The text of a line as the screen has it (tests, and whoever reads it out).
func text(id: StringName) -> String:
	var out := PackedStringArray()
	for p in _parts(id):
		out.append("[%s]" % p[0] if p[1] else p[0])
	return " ".join(out)


## [words, is a key] in order.
func _parts(id: StringName) -> Array:
	var line := ""
	for e in LIST:
		if e[0] == id:
			line = e[1]
	var ib := get_node_or_null(^"/root/InputBindings")
	if ib and ((id == &"run" and ib.get("sprint_toggle") == true) or (id == &"crouch" and ib.get("crouch_toggle") == true) or (id in [&"aim", &"block"] and ib.get("aim_toggle") == true)):
		line = line.trim_prefix("Hold ")
	var out := []
	var at := 0
	while at < line.length():
		var a := line.find("{", at)
		if a < 0:
			out.append([line.substr(at).strip_edges(), false])
			break
		if a > at and line.substr(at, a - at).strip_edges() != "":
			out.append([line.substr(at, a - at).strip_edges(), false])
		var b := line.find("}", a)
		var act := line.substr(a + 1, b - a - 1)
		if act == "mouse":
			out.append(["Right stick" if InputLabels.using_pad() else "Mouse", true])
		elif act in ["forward", "left", "back", "right"] and InputLabels.using_pad():
			if act == "forward":
				out.append(["Left stick", true])
		else:
			var k := InputLabels.label(StringName(act))
			out.append([NAMES.get(k, k), true])
		at = b + 1
	return out


func _write(id: StringName) -> void:
	for c in _row.get_children():
		c.free()
	for p in _parts(id):
		var l := Label.new()
		l.text = p[0]
		l.add_theme_font_size_override("font_size", 19)
		if !p[1]:
			_row.add_child(l)
			continue
		var cap := PanelContainer.new()
		var box := StyleBoxFlat.new()
		box.bg_color = Color(1, 1, 1, 0.10)
		box.border_color = Color(1, 1, 1, 0.62)
		box.set_border_width_all(1)
		box.border_width_bottom = 3
		box.set_corner_radius_all(4)
		box.content_margin_left = 9
		box.content_margin_right = 9
		box.content_margin_top = 1
		box.content_margin_bottom = 1
		cap.add_theme_stylebox_override("panel", box)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap.add_child(l)
		_row.add_child(cap)
	_place()


## In the middle, under the crosshair; above a spoken line that reaches up to it.
func _place() -> void:
	var h := panel.get_viewport_rect().size.y
	var up := 0.0
	var s := Subtitles.find(get_tree())
	if s and s.panel.visible:
		up = minf(0.0, s.panel.get_global_rect().position.y - 10.0 - h * LOW)
	panel.offset_left = 0.0
	panel.offset_right = 0.0
	panel.offset_top = up
	panel.offset_bottom = up


## A key prompt stands where the line would be (a large GUI scale in a small window, with a long subtitle): the prompt is the more urgent, the line waits.
func _over_prompts() -> bool:
	var hud := player.get_node_or_null(player.get("player_hud")) as PlayerHudManager if player.get("player_hud") else null
	if hud == null or !hud.prompt_area.visible:
		return false
	var mine := panel.get_global_rect()
	return hud.prompt_area.get_children().any(func(c): return c is Control and c.visible and (c as Control).get_global_rect().intersects(mine))


func _show(id: StringName) -> void:
	current = id
	_done = false
	_since = 0.0
	_unfit = 0.0
	_write(id)
	panel.visible = true
	panel.modulate = Color(1, 1, 1, 0)
	_fade(1.0, 0.25)
	shown.emit(id)


func _fade(to: float, time: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(panel, "modulate:a", to, time)


## Done: it turns green for a moment and goes.
func _say_done() -> void:
	_done = true
	if _tween:
		_tween.kill()
	panel.modulate = Color(UILook.LIT, 1.0)
	_tween = create_tween()
	_tween.tween_interval(0.45)
	_tween.tween_property(panel, "modulate:a", 0.0, 0.3)
	_tween.tween_callback(_away)


func _drop() -> void:
	_done = true
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(panel, "modulate:a", 0.0, 0.25)
	_tween.tween_callback(_away)


func _away() -> void:
	current = &""
	_done = false
	_wait = PAUSE if threat() == INF else 0.2
	panel.visible = false


func _hide_now() -> void:
	if current != &"":
		if _tween:
			_tween.kill()
		_away()
#endregion
