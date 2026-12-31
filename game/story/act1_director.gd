class_name Act1Director
extends Node
## Act 1 in Taipei (WP-071, bible section 7): picks up after the FamiWay prologue and runs the story beats
## from the mission flags, so a loaded game resumes where it was. Added by TaipeiRegion in story mode.
##
## Stage 1 (checkpoint 0096): the fever night.
## - Home (flag a1_prologue_done): 22:45, rain, on the balcony; flag a1_home.
## - The fever (mission a1_fever): Dr. Lin knocks; the player opens the door; the PB-7S injection; Grandpa's
##   dream (the Divine Slipper); morning at 07:30; three doses; flag a1_fever_done. Then the Supply Run.
## Dr. Lin stays in the flat afterwards (story extras are placed again on load).
##
## Stage 2 (checkpoint 0097): the first day.
## - Morning (mission a1_morning): Uncle Kao on his stool in the lobby.
## - Ah-Hui (mission a1_ah_hui): hiding in the FamiWay's back room; she moves into the flat and, once the
##   Supply Run is home, takes over the kitchen.
## - Ah-Hui's back (mission a1_kao_pills, Kao's conversation): two packs of painkillers; Kao's old knife.
## - Uncle Rage (mission a1_rage): infected break in; Kao holds the lobby with a red stool; the power.
## Uncle Kao replaces the placeholder survivor. He fights but cannot be hurt, and is saved like any survivor.

const MISSION_FEVER := &"a1_fever"
const ARRIVAL_HOUR := 22.75
const MORNING_HOUR := 7.5
const DOSES := 3
const KAO_DIALOGUE := "res://game/dialogues/a1_kao_pills.tres"
## Uncle Kao's stool in the safehouse lobby, and where the infected come from in Uncle Rage (street side).
const KAO_POS := Vector3(-31.6, SafehouseInterior.GROUND, 162.2)
## Where the raid's escape ends: the entrance of Songshou MRT station on Xinyi Road (WP-072), into the
## dead tunnels where Act 2 begins.
const ESCAPE := Vector3(-185.0, T101SiteLayout.SIDEWALK_HEIGHT, 107.5)
const RAID_INFECTED := [Vector3(-40.0, SafehouseInterior.GROUND, 120.0), Vector3(-38.0, SafehouseInterior.GROUND, 132.0),
	Vector3(-95.0, SafehouseInterior.GROUND, 88.0), Vector3(-120.0, SafehouseInterior.GROUND, 80.0)]
const RAGE_SPAWNS := [Vector3(-38.5, SafehouseInterior.GROUND, 159.2), Vector3(-39.5, SafehouseInterior.GROUND, 161.0),
	Vector3(-40.5, SafehouseInterior.GROUND, 158.4), Vector3(-41.0, SafehouseInterior.GROUND, 160.4)]

## The QA runner turns this off; tests call evaluate() themselves.
static var auto_run := true

var region : Node3D
var xinyi : XinyiSouth
var dr_lin : Survivor
var kao : Survivor
var ah_hui : Survivor
var rage_infected : Array[Node3D] = []
var raid_infected : Array[Node3D] = []
var escape_area : ObjectiveArea
var end_card : CanvasLayer
var _evidence_pending := false
var sequence : StorySequence
## Every line spoken so far, in order (tests).
var spoken : Array[String] = []
## Where the story is (for tests): "", "home", "knock", "door", "injection", "dream", "morning", "done";
## stage 2: "lobby", "find_hui", "hui_home", "pills", "rage", "rage_after", "day1";
## stage 3: "tower", "radio", "raid_wait", "raid", "escape", "end", "act1_done".
var stage := ""
var _busy := false


## The Supply Run waits until the fever night is over (only while the story runs).
static func supply_run_allowed(tree: SceneTree) -> bool:
	if !auto_run or tree.get_first_node_in_group(&"act1_director") == null:
		return true
	var mm := tree.root.get_node_or_null(^"MissionManager")
	return mm == null or mm.get_flag("a1_fever_done", false) or !mm.get_flag("a1_prologue_done", false)


func _ready() -> void:
	add_to_group(&"act1_director")
	if mm():
		mm().flag_changed.connect(func(f: String, _v):
			if f in ["a1_done", "a1_stool_seen", "side_lu_done", "a2_kao_left"]:
				_update_kao())
	if auto_run:
		_find_world()
		_place_kao()   # now, before a load applies the saved state of survivors (his position, mode, health)
		evaluate.call_deferred()   # after a load has applied the saved flags


func _find_world() -> void:
	if xinyi == null and region:
		xinyi = region.find_child("XinyiSouth", true, false) as XinyiSouth


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


## Runs whatever beat the flags call for.
func evaluate() -> void:
	if _busy or mm() == null:
		return
	_find_world()
	if !flag("a1_prologue_done"):
		return   # a game started straight in Taipei (tests, older saves): no Act 1 story here yet
	_busy = true
	_place_kao()
	_place_people()
	if !flag("a1_home"):
		_arrive()
	if !flag("a1_fever_done"):
		await _fever()
	_place_people()
	if !flag("a1_morning_done"):
		await _lobby_morning()
	# Uncle Kao is one of Zhen's people from here (WP-197: nothing in the game set this, only the tests did. The
	# household, the last choice and his epilogue all ask for it: he was "never found" in every real playthrough).
	mm().set_flag("a1_kao", true)
	if !flag("a1_hui_met"):
		await _find_hui()
	if !flag("a1_hui_home"):
		await _hui_home()
	_update_kao()
	if !flag("a1_kao_pills_done"):
		stage = "pills"
		# WP-197: begun here, with "he wants a word" as its first step (it began in the conversation, and until then the
		# tracker was empty: only a passing hint said where to go).
		if mm().is_active(&"a1_kao_pills") and !flag("a1_kao_word"):
			mm().set_flag("a1_kao_asked", true)   # a save from before this step
		mm().set_flag("a1_kao_word", true)
		_start(&"a1_kao_pills")
		await _wait_flag("a1_kao_pills_done")
		if mm().is_active(&"a1_kao_pills"):
			mm().complete(&"a1_kao_pills", true)   # handed over without being asked first
		_update_kao()
	if !flag("a1_rage_done"):
		await _rage()
	stage = "day1"
	if !flag("a1_tower_done"):
		await _tower()
	if !flag("a1_radio_done"):
		await _radio()
	if !flag("a1_done"):
		await _raid()
	stage = "act1_done"
	_busy = false


func _arrive() -> void:
	stage = "home"
	mm().set_flag("a1_home", true)
	var lighting := region.get_node_or_null(^"Lighting") if region else null
	if lighting and lighting.has_method("set_time_of_day"):
		lighting.call("set_time_of_day", ARRIVAL_HOUR)
	var w := Weather.find(get_tree())
	if w:
		w.opening = false
		w.set_state(Weather.State.RAIN, true)


func _say(steps: Array, wait := true) -> void:
	var sp := {&"zhen": StoryKit.player(get_tree())}
	for n in [dr_lin, kao, ah_hui]:
		if n and is_instance_valid(n):
			sp[n.voice_character] = n
	sequence = StorySequence.play(self, steps, sp)
	sequence.line_started.connect(func(id: String): spoken.append(id))
	if wait:
		await sequence.finished


func _fever() -> void:
	var m := mm()
	m.set_flag("a1_f_door", false)
	m.restart(MISSION_FEVER)   # left half-way, the night starts over
	stage = "knock"
	await StoryKit.wait(get_tree(), 4.0)
	await _say(["a1_fever.01"])
	var safehouse := xinyi.safehouse if xinyi else null
	var landing := safehouse.landing_point(SafehouseInterior.STOREY) if safehouse else Vector3.ZERO
	dr_lin = StoryKit.npc(xinyi if xinyi else self, "DrLin", "Dr. Lin", &"dr_lin_room", landing + Vector3(0.3, 0.1, 0.4), &"character.dr_lin")
	await StoryKit.wait(get_tree(), 1.0)
	await _say(["a1_fever.02", "a1_fever.03", "a1_fever.04"])
	StoryKit.hint(get_tree(), "Someone is at the door.")
	stage = "door"
	var door = safehouse.doors.get("flat") if safehouse else null
	if door and !door.is_open:
		await door.door_state_changed
	m.set_flag("a1_f_door", true)
	stage = "injection"
	if safehouse:
		dr_lin.walk_to(safehouse.flat_point(2.2, 2.6))
	await _say(["a1_fever.05", "a1_fever.06", "a1_fever.07", "a1_fever.08", "a1_fever.09", "a1_fever.10"])
	await _dream()
	await _morning()


func _dream() -> void:
	stage = "dream"
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "FeverOverlay")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 1.5)
	await StoryKit.wait(get_tree(), 1.0)
	await StoryKit.fade(cover, Color(0.42, 0.3, 0.16, 0.86), 2.0)   # Tainan, years ago: warm and hazy
	StoryKit.hint(get_tree(), "Tainan. Grandpa's house.")
	await _say(["a1_fever.11", "a1_fever.12", "a1_fever.13", "a1_fever.14"])
	var p := StoryKit.player(get_tree())
	var caster = p.get_node_or_null(^"PowerCaster") if p else null
	if caster and caster.has_method("unlock"):
		caster.unlock(&"divine_slipper")
		if caster.has_method("equip"):
			caster.equip(&"divine_slipper")
	StoryKit.hint(get_tree(), "Divine Slipper: Grandpa's blue slipper. Use your power to throw it.")
	await _say(["a1_fever.15", "a1_fever.16"])
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 1.5)
	# The night passes.
	var lighting := region.get_node_or_null(^"Lighting") if region else null
	var now := float(lighting.get("time_of_day")) if lighting else ARRIVAL_HOUR
	TimeSkip.skip(get_tree(), TimeSkip.hours_until(now, MORNING_HOUR))
	var w := Weather.find(get_tree())
	if w:
		w.set_state(Weather.State.OVERCAST, true)
	var inf = p.get_node_or_null(^"Infection") if p else null
	if inf and inf.has_method("reduce_exposure"):
		inf.reduce_exposure(1000.0)
	await StoryKit.wait(get_tree(), 1.0)
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 2.0)
	cover.queue_free()


func _morning() -> void:
	stage = "morning"
	await _say(["a1_fever.17", "a1_fever.18"])
	StoryKit.give(get_tree(), &"suppressant", DOSES)
	StoryKit.hint(get_tree(), "Dr. Lin gave you %d doses of PB-7S (Suppressant). Take one every few days." % DOSES)
	await _say(["a1_fever.19", "a1_fever.20", "a1_fever.21", 1.0,
		"a1_rules.01", "a1_rules.02", "a1_rules.03", 0.8, "a1_rules.04", "a1_rules.05"])   # WP-213: she winds a strip of tape round a cup
	mm().set_flag("a1_rules_heard", true)
	mm().set_flag("a1_fever_done", true)
	stage = "done"
	# The day's first job: supplies (WP-040), now that the night is over.
	var m := mm()
	if XinyiSouth.auto_start_missions and m.definition(XinyiSouth.FIRST_MISSION) and m.status(XinyiSouth.FIRST_MISSION) == m.Status.AVAILABLE and m.completions(XinyiSouth.FIRST_MISSION) == 0:
		m.start(XinyiSouth.FIRST_MISSION)


#region People
## Story extras placed again after a load: Dr. Lin in the flat after the fever night (until the raid,
## stage 3); Ah-Hui in the kitchen once she has joined.
func _place_people() -> void:
	var safehouse := xinyi.safehouse if xinyi else null
	if safehouse == null:
		return
	if flag("a1_fever_done") and !flag("a1_done") and !(dr_lin and is_instance_valid(dr_lin)):   # after Act 1 she is with Zhen (Act2Director)
		dr_lin = StoryKit.npc(xinyi, "DrLin", "Dr. Lin", &"dr_lin_room", safehouse.flat_point(2.2, 2.6), &"character.dr_lin")
	if flag("a1_hui_met") and !(ah_hui and is_instance_valid(ah_hui)):
		ah_hui = StoryKit.npc(xinyi, "AhHui", "Ah-Hui", &"ah_hui", safehouse.flat_point(0.95, 4.0), &"character.ah_hui")
		StoryKit.face(ah_hui, safehouse.flat_point(0.3, 4.0))


## Uncle Kao: a real survivor (saved, fights) who cannot be hurt, on his stool in the lobby. He takes the
## place of the placeholder survivor of WP-052.
func _place_kao() -> void:
	if xinyi == null or (kao and is_instance_valid(kao)):
		return
	if xinyi.survivor and is_instance_valid(xinyi.survivor):
		xinyi.survivor.queue_free()
		xinyi.survivor = null
	kao = xinyi.get_node_or_null(^"UncleKao") as Survivor
	if kao:
		return
	kao = (load(StoryKit.SURVIVOR_SCENE) as PackedScene).instantiate() as Survivor
	kao.name = "UncleKao"
	kao.display_name = "Uncle Kao"
	kao.voice_character = &"uncle_kao"
	kao.protected = true
	kao.dialogue = null
	kao.position = KAO_POS
	var h := kao.get_node_or_null(^"Model/Humanoid")
	if h:
		h.set("catalog_id", &"character.kao")
	xinyi.add_child(kao)
	kao.rotation.y = -PI * 0.5   # facing the street door
	var tgt := ObjectiveTarget.new()
	tgt.name = "KaoMarker"
	tgt.target_id = &"a1_kao"
	tgt.marker_offset = Vector3(0, 2.0, 0)
	kao.add_child(tgt)
	_update_kao()


## Kao talks (the painkiller conversation) once Ah-Hui is home; until then he only guards.
func _update_kao() -> void:
	if kao == null or !is_instance_valid(kao):
		return
	kao.dialogue = null
	if flag("a1_hui_home"):
		kao.dialogue = load(KAO_DIALOGUE) if !flag("a1_kao_pills_done") else KaoAlong.talk(mm())   # WP-213: afterwards he has other things to say
	var talks := kao.dialogue != null
	if talks and !kao.is_in_group("interactable"):
		kao.add_to_group("interactable")
	elif !talks and kao.is_in_group("interactable"):
		kao.remove_from_group("interactable")
#endregion


#region Waiting for the player
func _wait_near(target: Node3D, radius: float) -> void:
	while is_inside_tree():
		var p := StoryKit.player(get_tree())
		if p and target and is_instance_valid(target) and p.global_position.distance_to(target.global_position) < radius:
			return
		await get_tree().create_timer(0.4).timeout


func _wait_flag(f: String) -> void:
	while is_inside_tree() and !flag(f):
		await get_tree().create_timer(0.5).timeout


func _start(id: StringName) -> void:
	var m := mm()
	if m.definition(id) and !m.is_active(id) and !m.is_completed(id):
		m.start(id)
#endregion


#region Stage 2: the first day
func _lobby_morning() -> void:
	stage = "lobby"
	_start(&"a1_morning")
	await _wait_near(kao, 6.0)
	await _say(["a1_morning.01", "a1_morning.02", "a1_morning.03", "a1_morning.04", "a1_morning.05",
		"a1_morning.06", "a1_morning.07", "a1_morning.08", "a1_morning.09"])
	mm().set_flag("a1_morning_done", true)
	_start(&"a1_ah_hui")
	_say(["a1_supply.01"], false)


## Ah-Hui ran out the back of the FamiWay last night and came back to hide in its stockroom.
func _find_hui() -> void:
	stage = "find_hui"
	_start(&"a1_ah_hui")
	var store := xinyi.store if xinyi else null
	var pos := Vector3.ZERO
	if store:
		var r : Rect2 = store.areas[&"back_room"]
		pos = store.to_global(Vector3(r.get_center().x, 0.05, r.get_center().y))
	if ah_hui == null or !is_instance_valid(ah_hui):
		ah_hui = StoryKit.npc(xinyi, "AhHui", "Ah-Hui", &"ah_hui", pos, &"character.ah_hui")
	var tgt := ObjectiveTarget.new()
	tgt.name = "HuiMarker"
	tgt.target_id = &"a1_hui"
	tgt.marker_offset = Vector3(0, 2.0, 0)
	ah_hui.add_child(tgt)
	await _wait_near(ah_hui, 4.5)
	tgt.queue_free()
	StoryKit.face(ah_hui, StoryKit.player(get_tree()).global_position)
	await _say(["a1_supply.02", "a1_supply.03", "a1_supply.04"])
	mm().set_flag("a1_hui_met", true)
	# She goes on ahead to the flat (and is there from now on).
	var gone := ah_hui
	ah_hui = null
	if store:
		gone.walk_to(store.to_global(Vector3(0.0, 0.05, 1.5)))
	await StoryKit.wait(get_tree(), 6.0)
	if is_instance_valid(gone):
		gone.queue_free()
	_place_people()


## Back with the supplies: Ah-Hui has taken over the kitchen.
func _hui_home() -> void:
	stage = "hui_home"
	_place_people()
	while is_inside_tree() and !mm().is_completed(XinyiSouth.FIRST_MISSION):
		await get_tree().create_timer(0.5).timeout
	await _wait_near(ah_hui, 4.0)
	await _say(["a1_supply.05", "a1_supply.06", "a1_supply.07"])
	mm().set_flag("a1_hui_home", true)
	_update_kao()
	StoryKit.hint(get_tree(), "Uncle Kao wants a word. He's in the lobby.")


## Uncle Rage: infected come in from the street; Kao holds the lobby with a red stool.
func _rage() -> void:
	stage = "rage"
	await StoryKit.wait(get_tree(), 3.0)
	var m := mm()
	m.set_flag("a1_rage_wave_done", false)
	m.restart(&"a1_rage")   # left half-way, it starts over
	var safehouse := xinyi.safehouse if xinyi else null
	var door = safehouse.doors.get("street") if safehouse else null
	if door and !door.is_open:
		door.open_door(StoryKit.player(get_tree()))
	kao.set_mode(&"Wait")   # he holds the lobby and fights from there
	rage_infected.clear()
	for pos in RAGE_SPAWNS:
		rage_infected.append(StoryKit.infected(xinyi, pos))
	_say(["a1_rage.01", "a1_rage.02", 1.5, "a1_rage.03", "a1_rage.04"], false)
	while is_inside_tree() and rage_infected.any(func(i): return is_instance_valid(i) and !i.get("is_dead")):
		await get_tree().create_timer(0.5).timeout
	m.set_flag("a1_rage_wave_done", true)
	stage = "rage_after"
	if sequence and is_instance_valid(sequence):
		await sequence.finished
	await _say(["a1_rage.05", "a1_rage.06", "a1_rage.07", "a1_rage.08"])
	var p := StoryKit.player(get_tree())
	var caster = p.get_node_or_null(^"PowerCaster") if p else null
	if caster and caster.has_method("unlock"):
		caster.unlock(&"uncle_rage")
	StoryKit.hint(get_tree(), "Uncle Rage: the red stool and an uncle's temper. Switch powers to use it.")
	await _say(["a1_rage.09", "a1_rage.10"])
	m.set_flag("a1_rage_done", true)
#endregion


#region Stage 3: the tower and the raid
## The payment record on 33F was read (T101FloorLoot calls this).
func on_evidence() -> void:
	_evidence_pending = true


func _on_floor(f: int) -> bool:
	var p := StoryKit.player(get_tree())
	return p != null and Vector2(p.global_position.x, p.global_position.z).length() < 45.0 \
		and T101Spec.floor_at_height(p.global_position.y - 0.6) == f   # the body sits 1 m above the slab


func _tower() -> void:
	stage = "tower"
	_start(&"a1_tower")
	await _say(["a1_tower.01"])
	var note_said := false
	while is_inside_tree() and !(flag("t101_note_read") and flag("a1_power") and flag("a1_33f") and flag("a1_doses") and flag("a1_evidence_1")):
		if flag("t101_note_read") and !note_said:
			note_said = true
			await _say(["a1_tower.02", "a1_tower.03", 0.6, "a1_lu.01"])
			mm().set_flag("a1_lu_note", true)   # WP-213: "On duty where?" (Old Lu's Post begins with it)
		var acc := T101Access.find(get_tree())
		if !flag("a1_power") and acc and acc.power:
			mm().set_flag("a1_power", true)
			await _say(["a1_tower.04"])
		if !flag("a1_33f") and _on_floor(33):
			mm().set_flag("a1_33f", true)
			await _say(["a1_tower.05", "a1_tower.06"])
		if _evidence_pending and !flag("a1_evidence_1"):
			await _say(["a1_tower.07", "a1_tower.08", "a1_tower.09", "a1_tower.10"])
			mm().set_flag("a1_evidence_1", true)
		await get_tree().create_timer(0.5).timeout
	mm().set_flag("a1_tower_done", true)


func _radio() -> void:
	stage = "radio"
	_start(&"t101_radio")
	await _wait_flag("t101_radio_done")
	await _say(["a1_radio89.01", "a1_radio89.02", "a1_radio89.03", "a1_radio89.04", "a1_radio89.05"])
	mm().set_flag("a1_radio_done", true)


func _in_flat() -> bool:
	var p := StoryKit.player(get_tree())
	var sh := xinyi.safehouse if xinyi else null
	if p == null or sh == null:
		return false
	return sh.flat_rect().has_point(Vector2(p.global_position.x, p.global_position.z)) \
		and absf(p.global_position.y - sh.level(SafehouseInterior.STOREY)) < 2.5


func _raid() -> void:
	stage = "raid_wait"
	_place_people()
	StoryKit.hint(get_tree(), "Head home. Dr. Lin will want to hear what you found.")
	_start(&"a1_raid")   # its first step is the way home (WP-197: until he was there, nothing was in the journal)
	while is_inside_tree() and !_in_flat():
		await get_tree().create_timer(0.5).timeout
	stage = "raid"
	var m := mm()
	m.set_flag("a1_raid_warned", false)
	m.set_flag("a1_raid_home", true)
	m.restart(&"a1_raid")   # left half-way, it starts over
	escape_area = ObjectiveArea.new()
	escape_area.name = "RaidEscape"
	escape_area.area_id = &"a1_escape"
	escape_area.size = Vector3(10, 6, 10)
	escape_area.position = ESCAPE + Vector3(0, 1.5, 0)
	region.add_child(escape_area)
	await _say(["a1_raid.01", "a1_raid.02", "a1_raid.03", "a1_raid.04", "a1_raid.05"])
	m.set_flag("a1_raid_warned", true)
	stage = "escape"
	if dr_lin and is_instance_valid(dr_lin):
		dr_lin.set_mode(&"Follow")
	raid_infected.clear()
	for pos in RAID_INFECTED:   # drawn by the loudhailer
		raid_infected.append(StoryKit.infected(xinyi, pos))
	_say(["a1_raid.06"], false)
	_barks()
	_kao_stays()
	while is_inside_tree() and !m.is_completed(&"a1_raid"):
		await get_tree().create_timer(0.5).timeout
	stage = "end"
	await _say(["a1_raid.10", "a1_raid.11"])
	var cover := StoryKit.overlay(get_tree(), Color(0, 0, 0, 0), "ActEndOverlay")
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 2.0)
	end_card = StoryKit.card(get_tree(), "End of Act 1", "Down into the dead MRT. Act 2: the search for safety.")
	await StoryKit.wait(get_tree(), 6.0)
	# Dr. Lin stays with Zhen: Act 2's director (WP-076) brings her along through the tunnels.
	if dr_lin and is_instance_valid(dr_lin):
		dr_lin.queue_free()
	dr_lin = null
	_place_people.call_deferred()
	if is_instance_valid(escape_area):
		escape_area.queue_free()
	end_card.queue_free()
	end_card = null
	await StoryKit.fade(cover, Color(0, 0, 0, 0), 2.0)
	cover.queue_free()


## Penglai's teams, heard through the lanes while Zhen gets Dr. Lin out.
func _barks() -> void:
	var barks := ["bark_penglai.search", "bark_penglai.move", "bark_penglai.spot", "bark_penglai.alive", "bark_penglai.warn"]
	var i := 0
	while is_inside_tree() and stage == "escape":
		await StoryKit.wait(get_tree(), 9.0)
		if stage == "escape" and (sequence == null or !is_instance_valid(sequence)):
			StorySequence.play(self, [barks[i % barks.size()]])
		i += 1


## Kao will not leave his building: his goodbye when Zhen passes the lobby.
func _kao_stays() -> void:
	if kao == null or !is_instance_valid(kao):
		return
	await _wait_near(kao, 7.0)
	if stage == "escape":
		await _say(["a1_raid.07", "a1_raid.08", "a1_raid.09"])
#endregion
