class_name Remarks
extends Node
## WP-211: what is said between the story's scenes: Zhen's remarks (bark_zhen) and those of the people with him
## (bark_companions, 3D from where they stand). A child "Remarks" of the EFT player.
## - [constant KINDS]: each kind has its lines, the seconds before it may come again, the seconds of quiet it wants
##   before it, and its chance. What happened (a hurt, a kill, a power) asks with [method say]; what is around Zhen is
##   looked at once a second ([method look_round]).
## - One voice at a time: nothing while a scene plays, somebody talks to Zhen, a message or a page is open; a scene
##   that begins cuts a remark short.
## - How often: Accessibility.remarks: "often", "sometimes" (three times as rare) or "never".

const KINDS := {
	# Fighting.
	&"many": [["bark_zhen.spot_4"], 100.0, 3.0, 1.0],
	&"come": [["bark_zhen.spot_1", "bark_zhen.spot_5"], 60.0, 6.0, 0.8],
	&"by_car": [["bark_zhen.spot_2"], 260.0, 15.0, 0.8],
	&"sneak": [["bark_zhen.spot_3"], 140.0, 12.0, 0.7],
	&"kill": [["bark_zhen.kill_1", "bark_zhen.kill_2", "bark_zhen.kill_3"], 50.0, 6.0, 0.5],
	&"down": [["bark_zhen.hit_1"], 70.0, 3.0, 0.7],
	&"hurt": [["bark_zhen.hurt_1", "bark_zhen.hurt_2"], 18.0, 2.0, 0.6],
	&"low_health": [["bark_zhen.low_health"], 100.0, 2.0, 1.0],
	&"reload": [["bark_zhen.reload"], 80.0, 3.0, 0.6],
	&"no_ammo": [["bark_zhen.no_ammo"], 60.0, 1.0, 1.0],
	&"death": [["bark_zhen.death"], 0.0, 0.0, 1.0],
	# The body.
	&"infection_up": [["bark_zhen.infection_up"], 300.0, 3.0, 1.0],
	&"infection_high": [["bark_zhen.infection_high"], 300.0, 3.0, 1.0],
	&"dose": [["bark_zhen.dose"], 60.0, 1.0, 1.0],
	&"tired": [["bark_zhen.tired"], 500.0, 8.0, 1.0],
	&"hungry": [["bark_zhen.hungry"], 500.0, 8.0, 1.0],
	&"thirsty": [["bark_zhen.thirsty"], 500.0, 8.0, 1.0],
	# Finding things.
	&"locked": [["bark_zhen.locked"], 120.0, 5.0, 0.8],
	&"stuck": [["bark_zhen.stuck"], 120.0, 5.0, 0.8],
	&"empty": [["bark_zhen.empty"], 150.0, 6.0, 0.6],
	&"jackpot": [["bark_zhen.jackpot"], 240.0, 6.0, 1.0],
	&"heavy": [["bark_zhen.heavy"], 120.0, 4.0, 1.0],
	&"batteries": [["bark_zhen.batteries"], 300.0, 6.0, 0.8],
	# The world.
	&"listen": [["bark_zhen.listen"], 260.0, 25.0, 0.7],
	&"door": [["bark_zhen.door"], 260.0, 20.0, 0.9],
	&"rain": [["bark_zhen.rain"], 1200.0, 15.0, 1.0],
	&"power": [["bark_zhen.power"], 900.0, 10.0, 1.0],
	&"home": [["bark_zhen.safehouse"], 900.0, 6.0, 0.9],
	# Six years behind a till (WP-215): said before he can stop himself.
	&"welcome": [["side_welcome.01"], 600.0, 0.0, 1.0],
	&"welcome_dead": [["side_welcome.02", "side_welcome.03"], 600.0, 0.0, 1.0],
	# His powers, each with the person it came from.
	&"slipper": [["bark_zhen.slipper"], 45.0, 0.0, 0.6],
	&"stool": [["bark_zhen.stool"], 45.0, 0.0, 0.6],
	&"vortex": [["bark_zhen.vortex"], 45.0, 0.0, 0.6],
	&"beehive": [["bark_zhen.beehive"], 45.0, 0.0, 0.6],
}
const POWERS := {&"divine_slipper": &"slipper", &"uncle_rage": &"stool", &"tapioca_vortex": &"vortex", &"beehive_blast": &"beehive"}

## What the people with Zhen say: voice character -> [[line, when, seconds before the same line again]].
## When: "danger" (an infected on him), "hurt" (Zhen under 60 % of his health), "fever" (his infection is up), "morning"
## (5 to 10), "night" (from 20), "day" (between), "flag:x" (the story's flag x is set), "no_flag:x", "any".
const COMPANIONS := {
	&"ah_hui": [["bark_companions.hui_danger", "danger", 60.0], ["bark_companions.hui_hurt", "hurt", 240.0], ["bark_companions.hui_morning", "morning", 1500.0],
		["a1_supply.08", "morning", 1500.0], ["bark_companions.hui_scold", "day", 900.0], ["bark_companions.hui_night", "night", 900.0]],
	&"uncle_kao": [["bark_companions.kao_danger", "danger", 60.0], ["bark_companions.kao_guard", "night", 900.0],
		["bark_companions.kao_story", "day", 1200.0], ["side_lu.19", "flag:side_lu_order", 1500.0], ["bark_companions.kao_tired", "any", 1200.0]],
	&"maya": [["bark_companions.maya_danger", "danger", 60.0], ["bark_companions.maya_heal", "hurt", 240.0],
		["bark_companions.maya_night", "night", 900.0], ["bark_companions.maya_daughter", "day", 1800.0]],
	&"captain_chen": [["bark_companions.chen_danger", "danger", 60.0], ["bark_companions.chen_after", "flag:a3_chen_hold_open", 1200.0], ["bark_companions.chen_sea", "no_flag:a3_chen_hold_open", 900.0]],
	&"customer_ting": [["a3_ting.after_told", "flag:a3_bite_told", 1500.0], ["a3_ting.after_outed", "flag:a3_bite_outed", 1500.0]],
	&"dr_lin_room": [["bark_companions.lin_dose", "fever", 400.0], ["bark_companions.lin_guilt", "any", 1500.0]],
}
const TALK_RANGE := 5.5
const DANGER_RANGE := 14.0
## Between two things said by the people with him.
const COMPANION_GAP := 45.0
const CHASING := [&"Chase", &"Attack", &"BreakDoor"]
const VOICE_DB := -2.0

## Tests: no chance, no waiting for quiet.
static var certain := false

var player : Node3D
## Every line said, in order (tests).
var said : Array[String] = []
var speaking := ""
var _out : AudioStreamPlayer
var _out3 : AudioStreamPlayer3D
var _left := 0.0
var _quiet := 100.0              # since the last remark
var _next := {}                  # kind or line -> the clock from which it may come again
var _companion_at := 0.0
var _clock := 0.0
var _since := 0.0
var _turn := {}                  # kind -> which of its lines comes next
var _inventory : EFTInventoryPD
var _batteries := -1
var _raining := false
var _home := false
var _lit := {}
var _low := false
var _far_seen := {}              # searched containers already remarked on


func _ready() -> void:
	player = get_parent() as Node3D
	add_to_group(&"shop_bell")
	_out = AudioStreamPlayer.new()
	_out.bus = VoiceLibrary.bus()
	_out.volume_db = VOICE_DB
	add_child(_out)
	_bind.call_deferred()


#region What happened
func _bind() -> void:
	var d := Damageable.on(player)
	if d:
		d.damaged.connect(_on_hurt)
		d.died.connect(func(_i): say(&"death"))
	var fb : Node = player.find_child("CombatFeedback", true, false)
	for n in player.get_children():
		if n is CombatFeedback:
			fb = n
	if fb:
		fb.hit_confirmed.connect(func(_t, info: DamageInfo, kind: StringName):
			if kind == &"kill":
				say(&"kill")
			elif _t is Infected and (_t as Infected).current_state() == &"Stunned" and info:
				say(&"down"))
	var inf := player.get_node_or_null(^"Infection") as Infection
	if inf:
		inf.stage_changed.connect(_on_stage)
	var se := _child(func(n): return n is StatusEffects)
	if se:
		se.effect_added.connect(func(id: StringName):
			if id == Infection.SUPPRESSANT:
				say(&"dose"))
	var needs := _child(func(n): return n is SurvivalNeeds)
	if needs:
		needs.need_low.connect(func(n: String): say(&"hungry" if n == "hunger" else &"thirsty"))
	var tired := _child(func(n): return n is Fatigue)
	if tired:
		tired.state_changed.connect(func(s: int, was: int):
			if s > was:
				say(&"tired"))
	var pc := _child(func(n): return n is PowerCaster)
	if pc:
		pc.cast_started.connect(func(id: StringName): say(POWERS.get(id, &"")))
	var w := player.get_node_or_null(^"Neck/Head/Wieldables")
	if w:
		for n in w.get_children():
			if n.has_signal(&"reload_started"):
				n.reload_started.connect(func():
					if _chased(20.0) > 0:
						say(&"reload"))
				n.dry_fired.connect(func(): say(&"no_ammo"))
	var pic = player.get("player_interaction_component")
	if pic:
		pic.interaction_performed.connect(_on_used)
	var ns := get_node_or_null(^"/root/NoiseSystem")
	if ns:
		ns.noise_emitted.connect(_on_noise)
	bind_inventory(player.get("inventory_data"))


## A shop's doors have chimed ([StorePower]) for Zhen or for [param dead]: whoever is inside is welcome. Once in ten minutes, whichever it is.
func on_shop_bell(store: StoreInstance, dead: Node) -> void:
	if !_flag("a1_home") or !store.has_customer(player):
		return
	var small := SmallScenes.find(get_tree())
	if small and !small.aside_free():
		return
	if say(&"welcome_dead" if dead else &"welcome"):
		_next[&"welcome"] = _clock + 600.0
		_next[&"welcome_dead"] = _clock + 600.0
		if small:
			small.aside_said()


func _child(what: Callable) -> Node:
	for n in player.find_children("*", "", true, false):
		if what.call(n):
			return n
	return null


func bind_inventory(inv) -> void:
	if _inventory and _inventory.pickup_refused.is_connected(_on_heavy):
		_inventory.pickup_refused.disconnect(_on_heavy)
	_inventory = inv as EFTInventoryPD
	if _inventory:
		_inventory.pickup_refused.connect(_on_heavy)
	_batteries = -1


func _on_heavy(_s, _w, _l) -> void:
	say(&"heavy")


func _on_hurt(info: DamageInfo) -> void:
	if info == null or info.amount < 4.0:
		return
	if _health() < 0.3:
		say(&"low_health")
	else:
		say(&"hurt")


func _on_stage(stage: int, before: int) -> void:
	if stage <= before:
		return
	say(&"infection_high" if stage >= 3 else &"infection_up")
	# Dr. Lin calls about the fever (phone_lin.01-02, Discoveries), as long as she is free to.
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm and GameMode.is_story() and mm.get_flag("a1_fever_done", false) and !mm.get_flag("a2_lin_given", false):
		if stage >= 2:
			mm.set_flag("calls/lin_fever", true)
		if stage >= 3:
			mm.set_flag("calls/lin_late", true)


## Something was used: a door that will not open, a box with nothing or a lot in it.
func _on_used(node: Node, _action: String) -> void:
	var box := node as LootContainer
	if box == null and node:
		box = node.get_parent() as LootContainer
	if box:
		if !box.search_finished.is_connected(_on_searched):
			box.search_finished.connect(_on_searched)
		return
	var door : Node = node
	while door and !(door is CogitoDoor) and door != get_tree().current_scene:
		door = door.get_parent()
	if door is CogitoDoor:
		if door.has_method("is_barricaded") and door.is_barricaded():
			say(&"stuck")
		elif door.get("is_locked"):
			say(&"locked")


func _on_searched(box: LootContainer) -> void:
	if _far_seen.has(box.get_instance_id()):
		return
	_far_seen[box.get_instance_id()] = true
	var n := 0
	var inv = box.get("inventory_data")
	if inv:
		for s in inv.inventory_slots:
			if s and s.inventory_item:
				n += 1
	if n == 0:
		say(&"empty")
	elif n >= 5:
		say(&"jackpot")


func _on_noise(e: NoiseEvent) -> void:
	if e.type != NoiseEvent.Type.DOOR or e.source == null or player == null:
		return
	if e.source == player or player.is_ancestor_of(e.source) or e.position.distance_to(player.global_position) > 16.0 or e.position.distance_to(player.global_position) < 3.0:
		return
	if !_sees(e.position):
		say(&"door")
#endregion


#region What is around him
func _process(delta: float) -> void:
	_clock += delta
	if speaking != "":
		_left -= delta
		if _left <= 0.0 or (speaking != "bark_zhen.death" and _scene_on()):
			hush()
	else:
		_quiet += delta
	_since += delta
	if _since >= 1.0:
		_since = 0.0
		if speaking == "" and player and player.is_inside_tree():
			look_round()


## Once a second: what there is to say something about, the most pressing first.
func look_round() -> void:
	if busy():
		return
	var chasing := 0
	var close : Array[Infected] = []
	var music = player.get("music")
	var near : Array = music.nearby(player.global_position) if music else []
	for inf : Infected in near:
		if inf.global_position.distance_to(player.global_position) < 22.0:
			if inf.current_state() in CHASING:
				chasing += 1
			else:
				close.append(inf)
	if chasing > 0:
		if _companions(true):
			return
		if say(&"many" if chasing >= 5 else &"come"):
			return
	elif !close.is_empty():
		for inf in close:
			if _sees(inf.global_position + Vector3.UP * 1.4) and _ahead(inf.global_position):
				if player.get("is_crouching") and inf.global_position.distance_to(player.global_position) < 12.0:
					if say(&"sneak"):
						return
				elif _by_car(inf.global_position) and say(&"by_car"):
					return
			elif inf.global_position.distance_to(player.global_position) < 11.0 and absf(inf.global_position.y - player.global_position.y) < 3.5 and !_sees(inf.global_position + Vector3.UP * 1.4):
				if say(&"listen"):
					return
	var low := _health() < 0.3
	if low and !_low:
		say(&"low_health")
	_low = low
	var n := _inventory_count(&"batteries")
	if _batteries >= 0 and n > _batteries:
		say(&"batteries")
	_batteries = n
	var we := Weather.find(get_tree())
	var rain : bool = we != null and we.state in [Weather.State.RAIN, Weather.State.STORM]
	if rain and !_raining and _open_sky():
		say(&"rain")
	_raining = rain
	var home := SafeZone.is_safe(get_tree(), player.global_position)
	if home and !_home:
		say(&"home")
	_home = home
	_lights()
	if chasing == 0:
		_companions(false)


## A store with its lights on, that he did not switch on himself.
func _lights() -> void:
	for o in get_tree().get_nodes_in_group(&"store_outpost"):
		var st := o as Node3D
		if _lit.has(st.get_instance_id()) or st.global_position.distance_to(player.global_position) > 26.0:
			continue
		_lit[st.get_instance_id()] = true
		var pw := (st as StoreOutpost).store.get_node_or_null(^"Power") as StorePower if (st as StoreOutpost).store else null
		if pw and pw.is_powered():
			say(&"power")


## Somebody with him says something: in a fight, or for the hour and how he looks. True if they did.
func _companions(danger: bool) -> bool:
	if _clock < _companion_at or (!danger and !certain and _quiet < 12.0):
		return false
	for s in EntityRegistry.get_in_radius(&"survivor", player.global_position, DANGER_RANGE if danger else TALK_RANGE):
		var who := s as Survivor
		if who == null or who.is_dead or !COMPANIONS.has(who.voice_character) or !who.is_visible_in_tree():
			continue
		if !_sees(who.global_position + Vector3.UP * 1.5):
			continue
		if who.voice_character == &"uncle_kao" and _flag("a1_done") and !_flag("a1_stool_seen"):
			continue   # WP-213: "Somebody passed." Until Zhen has heard that, he says nothing at all
		for l : Array in COMPANIONS[who.voice_character]:
			if l[0] == "bark_companions.kao_danger" and _flag("a1_stool_seen") and !_flag("side_lu_done"):
				continue   # "Nobody passes!": not from him, not yet
			if l[0] == "bark_companions.kao_story" and _flag("side_lu_order"):
				continue   # he tells it another way now: side_lu.19
			if _clock >= float(_next.get(l[0], 0.0)) and _fits(l[1], danger) and _speak(l[0], who):
				_next[l[0]] = _clock + float(l[2]) * _rarity()
				_companion_at = _clock + COMPANION_GAP * _rarity()
				return true
	return false


func _flag(f: String) -> bool:
	var mm := get_node_or_null(^"/root/MissionManager")
	return mm != null and bool(mm.get_flag(f, false))


func _fits(when: String, danger: bool) -> bool:
	if danger or when == "danger":
		return danger and when == "danger"
	if when.contains("flag:"):
		var mm := get_node_or_null(^"/root/MissionManager")
		return mm != null and _flag(when.get_slice(":", 1)) == when.begins_with("flag:")
	var h := RadioSchedule.hour(get_tree())
	match when:
		"hurt":
			return _health() < 0.6
		"fever":
			var inf := player.get_node_or_null(^"Infection") as Infection
			return inf != null and inf.stage >= 1
		"morning":
			return h >= 5.0 and h < 10.0
		"night":
			return h >= 20.0 or h < 2.0
		"day":
			return h >= 10.0 and h < 20.0
	return true
#endregion


#region Saying it
## Says one of [param kind]'s lines if its time has come. True if it is said.
func say(kind: StringName) -> bool:
	if !KINDS.has(kind) or busy(kind == &"death"):
		return false
	var k : Array = KINDS[kind]
	if _clock < float(_next.get(kind, 0.0)):
		return false
	if !certain and (_quiet < float(k[2]) * _rarity() or randf() > float(k[3])):
		return false
	var lines : Array = k[0]
	var i := int(_turn.get(kind, 0))
	if !_speak(lines[i % lines.size()], null):
		return false
	_turn[kind] = i + 1
	_next[kind] = _clock + float(k[1]) * _rarity()
	return true


## Whether nobody may speak now: options, a scene, a talk, a message, a page.
func busy(last_words := false) -> bool:
	if player == null or !is_inside_tree() or _rarity() <= 0.0:
		return true
	if last_words:
		return false
	return speaking != "" or player.get("is_dead") == true or _scene_on()


func _scene_on() -> bool:
	if get_tree().get_first_node_in_group(&"story_sequence") or DialogueBox.current(get_tree()):
		return true
	if player.get("is_showing_ui") == true:
		return true
	var disc = player.get("discoveries")
	return disc != null and disc.audio != null and disc.audio.is_playing()


## "often" 1, "sometimes" 3, "never" 0.
func _rarity() -> float:
	var acc := get_node_or_null(^"/root/Accessibility")
	return float({"often": 1.0, "sometimes": 3.0, "never": 0.0}.get(acc.remarks if acc else "often", 1.0))


func _speak(id: String, from: Node3D) -> bool:
	var stream := VoiceLibrary.stream(id)
	var e := VoiceLibrary.line(id)
	if stream == null or e.is_empty():
		return false
	hush()
	if from:
		_out3 = AudioStreamPlayer3D.new()
		_out3.bus = VoiceLibrary.bus()
		_out3.unit_size = 6.0
		_out3.max_db = 0.0
		_out3.position = Vector3(0, 1.6, 0)
		_out3.stream = stream
		from.add_child(_out3)
		_out3.play()
		StoryKit.turn(from, player.global_position)
		StoryKit.pose(from, &"talk")
		LipSync.speak(from, id, _out3)
	else:
		_out.stream = stream
		_out.play()
	speaking = id
	said.append(id)
	_left = stream.get_length() + 0.2
	_quiet = 0.0
	var sub := Subtitles.get_or_make(get_tree())
	if sub:
		sub.show_line(e.get("speaker", ""), e.get("subtitle", ""))
	return true


## Ends what is being said.
func hush() -> void:
	if speaking == "":
		return
	_out.stop()
	if _out3 and is_instance_valid(_out3):
		StoryKit.pose(_out3.get_parent(), &"")
		_out3.queue_free()
	_out3 = null
	var sub := Subtitles.find(get_tree())
	if sub and sub.current_text == String(VoiceLibrary.line(speaking).get("subtitle", "")):
		sub.clear()
	speaking = ""
	_quiet = 0.0
#endregion


#region Looking
func _health() -> float:
	for a in player.get("player_attributes"):
		if a is CogitoHealthAttribute and a.value_max > 0.0:
			return a.value_current / a.value_max
	return 1.0


func _inventory_count(id: StringName) -> int:
	return StoryKit.count(get_tree(), id)


func _chased(within: float) -> int:
	var music = player.get("music")
	if music == null:
		return 0
	return music.nearby(player.global_position).filter(func(i): return i.current_state() in CHASING and i.global_position.distance_to(player.global_position) < within).size()


func _eye() -> Vector3:
	var cam := player.get_node_or_null(^"Neck/Head/Eyes/Camera") as Node3D
	return cam.global_position if cam else player.global_position + Vector3.UP * 0.7


func _sees(at: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(_eye(), at, 1)
	return player.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _ahead(at: Vector3) -> bool:
	var cam := player.get_node_or_null(^"Neck/Head/Eyes/Camera") as Node3D
	return cam == null or (-cam.global_basis.z).dot((at - cam.global_position).normalized()) > 0.6


func _open_sky() -> bool:
	var q := PhysicsRayQueryParameters3D.create(_eye(), _eye() + Vector3.UP * 40.0, 1)
	return player.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## A car beside it: a drivable one within 3 m.
func _by_car(at: Vector3) -> bool:
	for v in get_tree().get_nodes_in_group(&"drivable_cars"):
		if v is Node3D and (v as Node3D).global_position.distance_to(at) < 4.0:
			return true
	return false
#endregion
