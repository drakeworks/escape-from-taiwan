class_name Act3Director
extends Node
## Act 3 in New Taipei (WP-078, bible section 7): picks up when Act 2 is over (a2_done) and Zhen is in New
## Taipei, and runs the beats from the mission flags, so a loaded game resumes where it was. Added by
## NewTaipeiLanding in story mode.
##
## Stage 1 (checkpoint 0119, D-132): the Temple Watch. Mission a3_temple, "Incense at the Gate":
## - Arrival: smoke over the roofs to the west (a hint); find whoever keeps the Fu'an Temple (a marker at the
##   Watch's gate in the temple lane off Zhulin Road).
## - The gate is shut: a sliding sheet in the gap of the barricade. Behind it Master Wang and two of the
##   Watch. When Zhen is at the gate with no infected close: a3_temple.01-03 ("Light some incense. Then we
##   talk."). Flag a3_wang_met.
## - Incense: a bundle at Fu-long Incense, next to the lane (item incense_sticks; flag a3_has_incense once
##   Zhen carries it). Lit at the Watch's altar for strangers, outside the gate: one stick taken, flag
##   a3_incense. Wang: a3_temple.06 ("The gods are watching."). The gate slides open (flag a3_gate_open).
## - Inside: the plaza (area a3_plaza); Wang walks in to the censer; the Watch's people in their camp. The
##   sanctuary: a cot kept for Zhen in the camp, a bed (SafehouseBed): rest and save, sleep when no infected
##   are near. Resting there: flag a3_rested; the mission is done (flag a3_temple_in).
## - On a load: the gate, Wang and the Watch where the flags put them; the cot from the gate's opening on.
## Stage 2 (checkpoint 0120, D-133): the trading outpost. Once Zhen is in (a3_temple_in): Sister Hsu, the Watch's
## quartermaster, at her stall by the market lane (YongheTown.STALL); "Trade" opens the trade menu
## (TraderMenu, Trader, the temple_watch TraderDefinition; stock saved with the game). Mission a3_trade, "The
## Watch's Stores": the first trade (flag a3_first_trade); done: a3_trade_done.
## Stage 3 (checkpoint 0121, D-134): the night of the fireworks. Mission a3_fireworks, once Zhen is in:
## - Dusk: the hives are lit after dark (18:00-05:00); wait, or sleep at the cot until evening. Flag a3_dusk.
## - At dusk Wang walks out between the two hives (YongheTown.RACKS). With Zhen there (area a3_hives):
##   a3_temple.04; the Watch lights both hives, which fire across the plaza toward the stage (BeehiveBlast
##   effects standing at the racks); a3_temple.05 ("Stand close and you will feel it."). PB-7S makes a power of
##   it: Beehive Blast is unlocked. Flag a3_hives_lit.
## - The noise carried: TempleRaid sends three waves up Zhulin and Yonghe Roads, through the paifang and down
##   the temple lane to the gate. Held: flag a3_night_held (a load mid-raid starts it again).
## - Amy Lo in the camp: a3_temple.07-10 (the light aircraft at Songshan; four seats). Flag a3_amy_met; done:
##   a3_fireworks_done. She stays in the camp.
##
## WP-079 stage 1 (checkpoint 0122, D-135): the shopping list, in the Zhonghe industrial park (ZhongheIndustrial).
## Runs alongside the main beats (its own [member ind_stage]) once the fireworks night is over. Mission
## a3_industrial, "The Shopping List" (objectives in any order):
## - The park (area a3_park, at the gantry): a3_industrial.01 (flag a3_park_seen).
## - The box truck in the yard (ZhongheIndustrial.truck, a DrivableCar with the delivery body) is locked in story
##   mode: "Look at the truck" fits what Zhen carries: diesel (flag a3_truck_diesel), the parts (a3_truck_parts),
##   the battery (a3_truck_battery). All three: it runs (a3_truck_ready) and drives; driving it: a3_truck_started;
##   done: a3_industrial_done.
## - Diesel: the depot's pump fills a jerry can (diesel_can; one at a time, as often as wanted: Captain Chen
##   wants diesel too, stage 3).
## - The parts (truck_parts) on Ta-Fa Auto Repair's floor.
## - The battery: a crate on the top beam of warehouse A's rack. The forklift's keys are on the office desk
##   (picking them up: a3_industrial.03, flag a3_forklift_keys); with them the forklift brings the crate down
##   (flag a3_crate_down) and the battery (truck_battery) is in it.
## - a3_industrial.02 (Maya) waits for a companion in New Taipei (WP-054).

## WP-082 stage 3 (checkpoint 0135, D-148): Act 4's "The Fuel Pump" (a4_pump, begun by Routes when Act 3 is over and
## the boat route is known). Once Act 3 is over, the spares crate in the diesel depot's pump house holds a fuel
## pump (fuel_pump; one while Zhen carries none). Opening it the first time is loud: three infected come in from
## the depot's gate (flag a4_pump_found; [member pump_infected]).

const MISSION_TEMPLE := &"a3_temple"
const INCENSE := &"incense_sticks"
## Master Wang behind the shut gate; inside, by the great censer.
const WANG_GATE := Vector3(-187.4, YongheTown.G, 48.0)
const WANG_PLAZA := Vector3(-230.0, YongheTown.G, 52.2)
## The gate's sliding sheet: shut across the gap, open behind the north sandbags.
const GATE_SHUT := Vector3(-186.35, 1.25, 48.0)
const GATE_OPEN := Vector3(-186.35, 1.25, 50.6)
const GATE_SIZE := Vector3(0.08, 2.5, 2.6)
## The two of the Watch at the gate, the people in the camp: [position, name, model, tint].
const GUARDS := [[Vector3(-189.4, YongheTown.G, 45.6), "Temple Watch", &"character.watch_man", Color.WHITE],
	[Vector3(-189.4, YongheTown.G, 50.6), "Temple Watch", &"character.watch_woman", Color.WHITE]]
const MEMBERS := [[Vector3(-252.6, YongheTown.G, 35.8), "Watch member", &"character.watch_woman", Color.WHITE],
	[Vector3(-248.2, YongheTown.G, 37.2), "Watch member", &"character.watch_man", Color.WHITE],
	[Vector3(-209.0, YongheTown.G, 57.0), "Watch member", &"character.neighbour_woman", Color.WHITE],
	[Vector3(-221.0, YongheTown.STAGE_H, 34.5), "Watch member", &"character.watch_man", Color.WHITE]]
## Where Zhen stands to be heard at the gate (outside), and the plaza inside.
const GATE_AREA := Vector3(-180.0, YongheTown.G, 48.0)
const PLAZA_AREA := Vector3(-215.0, YongheTown.G, 45.0)
## The bundle of incense in Fu-long Incense (the shop's floor), and the shop as a marker.
const INCENSE_SPOT := Vector3(-167.2, YongheTown.G + 0.3, 57.0)
const INCENSE_SHOP := Vector3(-168.0, YongheTown.G, 57.0)
## The cot kept for Zhen in the camp (the camp's east cot).
const COT := Vector3(-246.6, YongheTown.G, 39.6)
const INFECTED_CLEAR := 10.0
const MISSION_TRADE := &"a3_trade"
const TRADER := preload("res://game/systems/trade/traders/temple_watch.tres")
## Sister Hsu behind her table, and the trade prop on it.
const HSU := Vector3(-261.6, YongheTown.G, 36.6)
const MISSION_FIREWORKS := &"a3_fireworks"
## Wang between the hives at dusk; where Zhen joins him; inside the gate, where it is held.
const WANG_HIVES := Vector3(-230.0, YongheTown.G, 44.5)
const HIVES_AREA := Vector3(-230.0, YongheTown.G, 45.0)
const HOLD_AREA := Vector3(-193.0, YongheTown.G, 48.0)
## Amy Lo in the Watch's camp, in front of the cots, under the camp's bulb.
const AMY := Vector3(-249.6, YongheTown.G, 37.9)
## The hives fire south across the plaza, toward the opera stage, from just in front of their tubes.
const HIVE_FORWARD := Vector3(0, 0, -1)
const HIVE_MUZZLE := Vector3(0, 0, -0.45)
const HIVE_EFFECT := preload("res://game/systems/powers/effects/beehive_blast.gd")
const MISSION_INDUSTRIAL := &"a3_industrial"
## The park's gantry (the area that starts the line); the parts on the garage floor.
const PARK_AREA := Vector3(-308.0, ZhongheIndustrial.G, 0.0)
const PUMP_CAN := Vector3(-457.55, 0.425, -19.25)
const TRUCK_PARTS := [[&"diesel_can", "a3_truck_diesel", "diesel"], [&"truck_parts", "a3_truck_parts", "the engine parts"],
	[&"truck_battery", "a3_truck_battery", "a battery"]]

## The QA runner turns this off; tests call evaluate() themselves.
static var auto_run := true

var landing : Node3D
var town : YongheTown
var wang : Survivor
var watch : Array[Survivor] = []
var gate : StaticBody3D
var altar : StaticBody3D
var cot : SafehouseBed
var incense_pickup : Node3D
var hsu : Survivor
var trade_prop : StaticBody3D
var trader : Trader
var trade_menu : TraderMenu
var amy : Survivor
var industry : ZhongheIndustrial
var truck : DrivableCar
var pump : StaticBody3D
var forklift : StaticBody3D
var crate : StaticBody3D
var park_area : ObjectiveArea
## WP-082 stage 3: the spares crate in the pump house; the infected its lid brought.
var spares : StaticBody3D
var pump_infected : Array = []
## WP-079 stage 1, alongside the main beats: "" (not yet), "shopping", "ready", "done".
var ind_stage := ""
var raid : TempleRaid
var night : TempleNight     # A-Ming, Ting, and the middle of the night (WP-212)
var hive_effects : Array = []
var hives_area : ObjectiveArea
var hold_area : ObjectiveArea
var gate_area : ObjectiveArea
var plaza_area : ObjectiveArea
var shop_area : ObjectiveArea
var sequence : StorySequence
## Every line spoken so far, in order (tests).
var spoken : Array[String] = []
## Where the story is (tests): "" (Act 2 not over), "arrival", "gate", "incense", "open", "inside", "temple_in";
## stage 3: "dusk_wait", "dusk", "hives", "raid", "held", "amy", "fireworks_done".
var stage := ""
var _busy := false


func _ready() -> void:
	add_to_group(&"act3_director")
	if auto_run:
		evaluate.call_deferred()


func mm() -> Node:
	return get_node_or_null(^"/root/MissionManager")


func flag(f: String) -> bool:
	return bool(mm().get_flag(f, false)) if mm() else false


func _find_world() -> void:
	if landing == null:
		landing = get_parent() as Node3D
	if town == null and landing:
		town = landing.get("town") as YongheTown
	if industry == null and landing:
		industry = landing.get("industrial") as ZhongheIndustrial


func evaluate() -> void:
	if _busy or mm() == null:
		return
	_busy = true
	_find_world()
	while is_inside_tree() and !flag("a2_done"):
		await get_tree().create_timer(1.0).timeout
	if !is_inside_tree():
		return
	mm().set_flag("a3_crossed", true)   # mission a3_crossing (Act2Director)
	_lock_truck()
	_place_pump()
	_place_watch()
	if !flag("a3_temple_in"):
		await _temple()
	stage = "temple_in"
	_open_trading()
	if !flag("a3_fireworks_done"):
		await _fireworks()
		if !is_inside_tree():
			return
	stage = "fireworks_done"
	_industrial()   # WP-079 stage 1: runs on its own
	_act4_pump()   # WP-082 stage 3: runs on its own
	_busy = false
	Act3LastShip.wait_and_say(self, amy, "a3_lastship.04", "a3_amy_runway")   # WP-082 stage 1: Act 3's end


func _say(steps: Array, wait := true, facing := true) -> void:
	var sp := {&"zhen": StoryKit.player(get_tree())}
	if wang and is_instance_valid(wang):
		sp[wang.voice_character] = wang
	if amy and is_instance_valid(amy):
		sp[amy.voice_character] = amy
	if night:
		sp.merge(night.speakers())
	sequence = StorySequence.play(self, steps, sp)
	sequence.turning = facing
	sequence.line_started.connect(func(id: String): spoken.append(id))
	if wait:
		await sequence.finished


#region The Watch: Wang, the guards, the people, the gate, the altar, the cot
## Places everyone and everything where the flags say (on a load, too).
func _place_watch() -> void:
	var open := flag("a3_gate_open")
	if wang == null or !is_instance_valid(wang):
		wang = StoryKit.npc(landing, "MasterWang", "Master Wang", &"master_wang", WANG_PLAZA if open else WANG_GATE,
			&"character.wang")
		StoryKit.face(wang, WANG_GATE + Vector3(6, 0, 0) if !open else PLAZA_AREA)
	if watch.is_empty():
		for g in GUARDS + MEMBERS:
			var n := StoryKit.npc(landing, "Watch_%d" % watch.size(), g[1], &"", g[0], g[2], g[3])
			watch.append(n)
		for i in GUARDS.size():
			StoryKit.face(watch[i], GATE_AREA)
	if gate == null:
		gate = StaticBody3D.new()
		gate.name = "WatchGate"
		gate.collision_layer = 1
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = GATE_SIZE
		cs.shape = bs
		gate.add_child(cs)
		# A barred sliding gate: solid to walk into, Wang seen through its bars.
		var k := MeshKit.new()
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.22, 0.24, 0.25)
		m.metallic = 0.5
		m.roughness = 0.5
		k.set_material("iron", m)
		var h := GATE_SIZE.y
		var w := GATE_SIZE.z
		for y in [-h * 0.5 + 0.06, -h * 0.5 + 1.0, h * 0.5 - 0.06]:
			k.box("iron", Vector3(0, y, 0), Vector3(0.06, 0.08, w))
		for z in [-w * 0.5 + 0.04, w * 0.5 - 0.04]:
			k.box("iron", Vector3(0, 0, z), Vector3(0.07, h, 0.08))
		for b in int(w / 0.14):
			k.box("iron", Vector3(0, 0, -w * 0.5 + 0.1 + b * 0.14), Vector3(0.025, h - 0.1, 0.025))
		var mi := MeshInstance3D.new()
		mi.mesh = k.commit()
		gate.add_child(mi)
		landing.add_child(gate)
	gate.global_position = GATE_OPEN if open else GATE_SHUT
	if altar == null:
		altar = StoryKit.prop(landing, "WatchAltar", YongheTown.ALTAR + Vector3(-0.1, 0.95, 0.05), "Light incense", &"a3_altar", _light_incense, "", Vector3(0.32, 0.26, 0.32))   # the censer on the offering table
	if flag("a3_incense"):
		_incense_lit()
	if open and cot == null:
		_make_cot()
	if flag("a3_night_held"):
		_place_amy()
	if night == null:
		night = TempleNight.new()
		night.setup(self)


## The altar: with incense in hand, one stick is lit and planted (flag a3_incense); without, a hint.
func _light_incense(_pic = null) -> void:
	if flag("a3_incense"):
		StoryKit.hint(get_tree(), "The incense is burning.")
		return
	if !flag("a3_wang_met"):
		StoryKit.hint(get_tree(), "A little censer on a table by the gate: the Watch's altar for strangers.")
		return
	if StoryKit.count(get_tree(), INCENSE) <= 0:
		StoryKit.hint(get_tree(), "You need incense. Fu-long Incense is by the temple lane.")
		return
	StoryKit.take(get_tree(), INCENSE, 1)
	mm().set_flag("a3_incense", true)
	_incense_lit()
	StoryKit.hint(get_tree(), "You light a stick, bow three times and plant it in the censer.")


## Three glowing tips over the altar's censer, and a thread of smoke.
func _incense_lit() -> void:
	if altar == null or altar.get_node_or_null(^"Lit"):
		return
	var lit := Node3D.new()
	lit.name = "Lit"
	altar.add_child(lit)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.45, 0.15)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.4, 0.1)
	glow.emission_energy_multiplier = 3.0
	for k in 3:
		var stick := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.012, 0.32, 0.012)
		var red := StandardMaterial3D.new()
		red.albedo_color = Color(0.6, 0.1, 0.08)
		sm.material = red
		stick.mesh = sm
		stick.position = Vector3(-0.04 + k * 0.04, 0.28, 0.0)
		lit.add_child(stick)
		var tip := MeshInstance3D.new()
		var tm := SphereMesh.new()
		tm.radius = 0.012
		tm.height = 0.024
		tm.material = glow
		tip.mesh = tm
		tip.position = stick.position + Vector3(0, 0.17, 0)
		lit.add_child(tip)
	var smoke := CPUParticles3D.new()
	smoke.name = "Smoke"
	smoke.amount = 24
	smoke.lifetime = 3.0
	smoke.direction = Vector3.UP
	smoke.spread = 8.0
	smoke.gravity = Vector3(0, 0.15, 0)
	smoke.initial_velocity_min = 0.08
	smoke.initial_velocity_max = 0.15
	smoke.scale_amount_min = 0.6
	smoke.scale_amount_max = 2.2
	var pm := SphereMesh.new()
	pm.radius = 0.022
	pm.height = 0.044
	var sm2 := StandardMaterial3D.new()
	sm2.albedo_color = Color(0.8, 0.8, 0.8, 0.12)
	sm2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.material = sm2
	smoke.mesh = pm
	smoke.position = Vector3(0, 0.46, 0)
	lit.add_child(smoke)


## The cot kept for Zhen: a SafehouseBed over the camp's east cot (rest and save; sleep, no door to bolt).
func _make_cot() -> void:
	cot = SafehouseBed.new()
	cot.name = "WatchCot"
	cot.collision_layer = 3
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.84, 0.6, 1.94)
	cs.shape = bs
	cs.position = Vector3(0, 0.3, 0)
	cot.add_child(cs)
	var blanket := StreetKit.single("blanket_fold", Color(0.42, 0.45, 0.33), -0.3)   # a folded blanket on it
	blanket.position = Vector3(0, 0.51, -0.6)
	cot.add_child(blanket)
	var ot := ObjectiveTarget.new()
	ot.target_id = &"a3_cot"
	cot.add_child(ot)
	cot.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	cot.interaction_text = "Rest (save game)"
	landing.add_child(cot)
	cot.global_position = COT
	cot.rested.connect(func(_saved): _rested())
	cot.slept.connect(func(_h): _rested())


func _rested() -> void:
	if mm() and !flag("a3_rested"):
		mm().set_flag("a3_rested", true)


func _area(id: StringName, at: Vector3, size: Vector3) -> ObjectiveArea:
	var a := ObjectiveArea.new()
	a.name = String(id)
	a.area_id = id
	a.size = size
	add_child(a)
	a.global_position = at + Vector3(0, size.y * 0.5, 0)
	return a
#endregion


#region Stage 2: the trading outpost
## Sister Hsu and her trade, from the moment Zhen is in; the mission until the first trade.
func _open_trading() -> void:
	if trader == null:
		trader = Trader.new(TRADER)
	if hsu == null or !is_instance_valid(hsu):
		hsu = StoryKit.npc(landing, "SisterHsu", "Sister Hsu", &"", HSU, &"character.sister_hsu")
		StoryKit.face(hsu, HSU + Vector3(3, 0, 0))
	if trade_prop == null:
		trade_prop = StoryKit.prop(landing, "WatchStores", YongheTown.STALL + Vector3(0.15, 1.0, 0.55), "Trade with Sister Hsu", &"a3_trader", open_trade, "trade_box", Vector3(0.36, 0.3, 0.36), PI * 0.5)
	var m := mm()
	if !flag("a3_trade_done") and !m.is_active(MISSION_TRADE) and !m.is_completed(MISSION_TRADE):
		m.start(MISSION_TRADE)
		StoryKit.hint(get_tree(), "Sister Hsu keeps the Watch's stores by the market lane. She trades: what they have for what they need.")


func open_trade(pic = null) -> void:
	if trader == null:
		trader = Trader.new(TRADER)
	if trade_menu == null:
		trade_menu = TraderMenu.new()
		trade_menu.name = "TradeMenu"
		add_child(trade_menu)
		trade_menu.traded.connect(func(_g, _t): if mm(): mm().set_flag("a3_first_trade", true))
	trade_menu.open(trader, pic)
#endregion


#region Stage 3: the night of the fireworks
func _fireworks() -> void:
	var m := mm()
	if !m.is_active(MISSION_FIREWORKS) and !m.is_completed(MISSION_FIREWORKS):
		m.start(MISSION_FIREWORKS)
	hives_area = _area(&"a3_hives", HIVES_AREA, Vector3(20, 4, 10))
	hold_area = _area(&"a3_gate_hold", HOLD_AREA, Vector3(12, 4, 8))
	if flag("a3_night_held") and !flag("a3_sleeve"):   # a save from before WP-212, in the middle of this mission: that night is over
		m.set_flag("a3_ming_dead", true)
		m.set_flag("a3_sleeve", true)
	night.chats()
	if !flag("a3_hives_lit"):
		stage = "dusk_wait"
		if !flag("a3_dusk"):
			if !is_dusk(clock()):
				StoryKit.hint(get_tree(), "Master Wang: the festival's fireworks are lit tonight, after dark. Rest at the cot until evening.")
			while is_inside_tree() and !is_dusk(clock()):
				await get_tree().create_timer(1.0).timeout
			m.set_flag("a3_dusk", true)
		stage = "dusk"
		if wang.global_position.distance_to(WANG_HIVES) > 1.5:
			wang.walk_to(WANG_HIVES)
		night.to_hives()
		StoryKit.hint(get_tree(), "Night. The Watch is gathering at the fireworks hives.")
		while is_inside_tree():
			var p := StoryKit.player(get_tree())
			if p and hives_area.contains(p.global_position) and _infected_near(p.global_position) == 0:
				break
			await get_tree().create_timer(0.5).timeout
		stage = "hives"
		StoryKit.face(wang, StoryKit.player(get_tree()).global_position)
		await _say(["a3_ming.04", "a3_temple.04"])
		fire_hives()
		await _say(["a3_temple.05"])
		var p := StoryKit.player(get_tree())
		var caster = p.get_node_or_null(^"PowerCaster") if p else null
		if caster and caster.has_method("unlock"):
			caster.unlock(&"beehive_blast")
		StoryKit.hint(get_tree(), "Beehive Blast: the Watch's hives, and standing too close to them. Switch powers to use it.")
		m.set_flag("a3_hives_lit", true)
	if !flag("a3_night_held"):
		if !await _raid():
			return
		m.set_flag("a3_night_held", true)
	stage = "held"
	_place_amy()
	if !flag("a3_amy_met"):
		StoryKit.hint(get_tree(), "The Watch held. Someone in the camp has been asking for you: a pilot.")
		while is_inside_tree():
			var p := StoryKit.player(get_tree())
			if p and p.global_position.distance_to(amy.global_position) < 3.5 and _infected_near(p.global_position) == 0:
				break
			await get_tree().create_timer(0.4).timeout
		stage = "amy"
		StoryKit.face(amy, StoryKit.player(get_tree()).global_position)
		await _say(["a3_temple.07", "a3_temple.08", "a3_temple.09", "a3_temple.10"])
		m.set_flag("a3_amy_met", true)
	while is_inside_tree() and !m.is_completed(MISSION_FIREWORKS):
		await get_tree().create_timer(0.5).timeout
	for a in [hives_area, hold_area]:
		if is_instance_valid(a):
			a.queue_free()


## The noise carried. The first wave; then A-Ming (TempleNight.fall), the question (sleeves), and the rest of them: with the
## Watch, or alone outside its gate. False if the region was left meanwhile.
func _raid() -> bool:
	stage = "raid"
	if raid == null:
		raid = TempleRaid.new()
		raid.name = "TempleRaid"
		raid.town = town
		add_child(raid)
	if !flag("a3_ming_dead"):
		raid.hold = true
		raid.start()
		night.to_gate()
		StoryKit.hint(get_tree(), "The noise carried. The dead are coming down the temple lane: hold the gate!")
		while is_inside_tree() and !(raid.wave >= 0 and raid.alive.is_empty()):
			await get_tree().create_timer(0.3).timeout
		if !is_inside_tree():
			return false
		await StoryKit.wait(get_tree(), 0.1 if StorySequence.fast else 2.0)
		if !is_inside_tree() or !await night.fall():
			return false
	if !flag("a3_sleeve"):
		if !await night.sleeves():
			return false
	elif flag("a3_bite_outed") and town.inside_walls(StoryKit.player(get_tree()).global_position):   # (a load)
		await night.send_out()
	elif flag("a3_bite_outed"):
		gate.global_position = GATE_SHUT
	stage = "raid"
	StoryKit.hint(get_tree(), "More of them, down the temple lane.")
	raid.hold = false
	if raid.state != &"running":   # (a load, after the first wave)
		raid.start(1)
	while is_inside_tree() and raid.state == &"running":
		await get_tree().create_timer(0.5).timeout
	if !is_inside_tree():
		return false
	return await night.after()


## The hour (0-24) on the world's clock.
func clock() -> float:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return float(env.get("time_of_day")) if env else 12.0


## Dusk to dawn: from 18:00 (the cot's "sleep until evening") to 05:00.
static func is_dusk(hour: float) -> bool:
	return hour >= 18.0 or hour < 5.0


## The Watch lights both hives: each fires south across the plaza toward the stage.
func fire_hives() -> void:
	hive_effects.clear()
	for rv in YongheTown.RACKS:
		var fx = HIVE_EFFECT.new()
		fx.at_rack = true
		fx.forward = HIVE_FORWARD
		fx.definition = load("res://game/systems/powers/powers/beehive_blast.tres")
		landing.add_child(fx)
		fx.global_position = (rv as Vector3) + HIVE_MUZZLE
		fx.begin()
		hive_effects.append(fx)


## Amy Lo in the camp (from the night held on, and on a load).
func _place_amy() -> void:
	if amy and is_instance_valid(amy):
		return
	if flag("a3_done"):   # WP-082 stage 4b (D-150): once Act 3 is over she waits at Songshan's hangar (Act4Songshan)
		return
	amy = StoryKit.npc(landing, "AmyLo", "Amy Lo", &"amy_lo", AMY, &"character.amy")
	StoryKit.face(amy, AMY + Vector3(1, 0, 0.6))
	var ot := ObjectiveTarget.new()
	ot.target_id = &"a3_amy"
	amy.add_child(ot)
#endregion


#region WP-079 stage 1: the shopping list
## The truck stays locked in story mode until it runs (from the start of Act 3, so it cannot be driven early).
func _lock_truck() -> void:
	if industry == null or industry.truck == null:
		return
	truck = industry.truck
	if flag("a3_truck_ready"):
		truck.unlock()
	else:
		truck.lock("Look at the truck", fit_truck)
	if !truck.entered.is_connected(_truck_entered):
		truck.entered.connect(_truck_entered)
	if truck.get_node_or_null(^"Marker") == null:
		var ot := ObjectiveTarget.new()
		ot.name = "Marker"
		ot.target_id = &"a3_truck"
		truck.add_child(ot)


func _truck_entered(_p) -> void:
	if mm() and flag("a3_truck_ready") and !flag("a3_truck_started"):
		mm().set_flag("a3_truck_started", true)


func _industrial() -> void:
	if industry == null or flag("a3_industrial_done"):
		ind_stage = "done" if flag("a3_industrial_done") else ""
		_roads()
		return
	var m := mm()
	if !m.is_active(MISSION_INDUSTRIAL) and !m.is_completed(MISSION_INDUSTRIAL):
		m.start(MISSION_INDUSTRIAL)
		_wang_says("a3_industrial.04")
	if park_area == null:
		park_area = _area(&"a3_park", PARK_AREA, Vector3(14, 4, 18))
	_place_industrial()
	ind_stage = "ready" if flag("a3_truck_ready") else "shopping"
	while is_inside_tree() and !m.is_completed(MISSION_INDUSTRIAL):
		var p := StoryKit.player(get_tree())
		if !flag("a3_park_seen") and p and park_area.contains(p.global_position):
			m.set_flag("a3_park_seen", true)
			await _say(["a3_industrial.01"])
		if !flag("a3_forklift_keys") and StoryKit.count(get_tree(), &"forklift_keys") > 0:
			m.set_flag("a3_forklift_keys", true)
			await _say(["a3_industrial.03"])
		if flag("a3_truck_ready"):
			ind_stage = "ready"
		await get_tree().create_timer(0.4).timeout
	ind_stage = "done"
	if is_instance_valid(park_area):
		park_area.queue_free()
	_roads()


## The truck runs: where the roads go now (WP-197: until then nothing in the game said Tamsui or Keelung).
func _roads() -> void:
	var m := mm()
	if m == null or !flag("a3_industrial_done") or flag("a3_done") or m.is_active(&"a3_roads") or m.is_completed(&"a3_roads"):
		return
	if flag("a3_tamsui_seen") and flag("a3_keelung_seen"):
		return
	m.start(&"a3_roads")
	_wang_says("a3_roads.01")


## Master Wang to Zhen, wherever he is: from where he stands if that is near, else over the Watch's radio (heard flat).
func _wang_says(id: String) -> void:
	while is_inside_tree() and get_tree().get_first_node_in_group(&"story_sequence"):
		await get_tree().create_timer(0.5).timeout
	if !is_inside_tree():
		return
	var p := StoryKit.player(get_tree())
	var near : bool = wang != null and is_instance_valid(wang) and p != null and p.global_position.distance_to(wang.global_position) < 14.0
	var s := StorySequence.play(self, [id], {&"master_wang": wang} if near else {})
	s.line_started.connect(func(x: String): spoken.append(x))


## WP-082 stage 3: the spares crate, once Act 3 is over.
const SPARES := Vector3(-429.6, ZhongheIndustrial.G + 0.3, -21.6)   # in the pump house, by its east wall
const PUMP_CALL := [Vector3(-450.0, 0.0, -13.0), Vector3(-446.0, 0.0, -12.0), Vector3(-454.0, 0.0, -12.5)]   # inside the depot's gate


func _act4_pump() -> void:
	if industry == null:
		return
	while is_inside_tree() and !flag("a3_done"):
		await get_tree().create_timer(1.0).timeout
	if !is_inside_tree() or spares != null:
		return
	spares = StoryKit.prop(landing, "SparesCrate", SPARES, "Open the spares crate", &"a4_pump_crate", open_spares, "crate_wood", Vector3(0.9, 0.6, 0.7))
	var bulb := OmniLight3D.new()   # the pump house is dark inside: a work light over the crate (the picture check)
	bulb.position = Vector3(-1.4, 2.4, 1.2)
	bulb.light_color = Color(1.0, 0.9, 0.75)
	bulb.light_energy = 1.2
	bulb.omni_range = 6.0
	spares.add_child(bulb)


## The spares crate: a fuel pump while Zhen carries none; the first time, the lid's screech brings three infected.
func open_spares(_pic = null) -> void:
	if !flag("a3_done"):
		StoryKit.hint(get_tree(), "Spares for the depot's pumps. Nothing you need, yet.")
		return
	if StoryKit.count(get_tree(), &"fuel_pump") > 0:
		StoryKit.hint(get_tree(), "You already carry a fuel pump.")
		return
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	if flag("a4_pump_found"):
		StoryKit.hint(get_tree(), "Another fuel pump, in its box.")
		return
	mm().set_flag("a4_pump_found", true)
	StoryKit.hint(get_tree(), "Under the packing: a fuel pump, new in its box. The lid's screech carries across the depot, and something at the gate answers.")
	var pop := PopulationManager.find(get_tree())
	if pop == null:
		return
	var map := industry.get_world_3d().navigation_map
	for at in PUMP_CALL:
		var nav := NavigationServer3D.map_get_closest_point(map, at)
		var inf := pop.spawn_at(nav if nav != Vector3.ZERO else at)
		if inf:
			inf.perception.notice_hit(SPARES)
			pump_infected.append(inf)


## The pump, the forklift's controls, the crate; the keys, the parts and the battery where the flags leave them.
func _place_industrial() -> void:
	var sp : Dictionary = ZhongheIndustrial.STORY_POINTS
	_place_pump()
	if forklift == null:
		forklift = StoryKit.prop(landing, "ForkliftControls", ZhongheIndustrial.FORKLIFT_PANEL, "Use the forklift", &"a3_forklift", use_forklift, "fork_panel", Vector3(0.3, 0.24, 0.24), PI)
	if crate == null:
		crate = _make_crate()
	crate.global_position = ZhongheIndustrial.CRATE_FLOOR if flag("a3_crate_down") else ZhongheIndustrial.BATTERY_SLOT
	if !flag("a3_forklift_keys") and !flag("a3_crate_down"):
		_spawn_once(&"forklift_keys", ZhongheIndustrial.KEYS_SPOT, &"")
	if !flag("a3_truck_parts"):
		_spawn_once(&"truck_parts", (sp["engine_parts"] as Vector3) + Vector3(0, 0.3, 0), &"a3_parts")
	if flag("a3_crate_down") and !flag("a3_truck_battery"):
		_spawn_once(&"truck_battery", ZhongheIndustrial.BATTERY_FLOOR, &"")


## The depot's diesel, always there from the start of Act 3 (WP-197): it was placed only while the truck was being
## mended, so after that (a load, or a visit to Tamsui and back) it was gone, and Captain Chen's diesel with it: the
## fishing boat could not be had.
func _place_pump() -> void:
	if pump == null and industry:
		# A green jerry can on the pump's island, in front of the west pump (the island's top is 0.2 m up).
		pump = StoryKit.prop(landing, "DieselPump", PUMP_CAN, "Fill a jerry can with diesel", &"a3_pump", use_pump, "jerrycan", Vector3(0.34, 0.45, 0.34), 0.35)


## A quest item lying in the world, once: not if Zhen carries it or it lies there already (from a save).
func _spawn_once(id: StringName, at: Vector3, marker: StringName) -> Node3D:
	if StoryKit.count(get_tree(), id) > 0:
		return null
	var group := StringName("a3_pickup_" + String(id))
	for n in get_tree().get_nodes_in_group(group):
		if is_instance_valid(n):
			return n
	var pk := ItemDatabase.spawn_pickup(id, 1, landing, StoryKit.on_top(landing, at))
	if pk:
		StoryKit.keep(pk, at)
		pk.add_to_group(group)
		if marker != &"":
			var ot := ObjectiveTarget.new()
			ot.target_id = marker
			pk.add_child(ot)
	return pk


## The crate on its pallet: a StaticBody, so it sits on the rack and then on the floor.
func _make_crate() -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = "BatteryCrate"
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.2, 0.92, 1.0)
	cs.shape = bs
	cs.position = Vector3(0, 0.46, 0)
	b.add_child(cs)
	b.add_child(StreetKit.single("crate_battery", Color.WHITE, -0.4))
	landing.add_child(b)
	return b


## The depot's hand pump: a jerry can of diesel, if Zhen is not carrying one already.
func use_pump(_pic = null) -> void:
	if StoryKit.count(get_tree(), &"diesel_can") > 0:
		StoryKit.hint(get_tree(), "You already carry a full can.")
		return
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.hint(get_tree(), "You work the hand pump and fill a jerry can with diesel.")


## The forklift: with its keys, the crate comes down from the top rack, and the battery is in it.
func use_forklift(_pic = null) -> void:
	if flag("a3_crate_down"):
		StoryKit.hint(get_tree(), "The crate is down.")
		return
	if StoryKit.count(get_tree(), &"forklift_keys") <= 0:
		StoryKit.hint(get_tree(), "No key in the forklift. The warehouse office, maybe.")
		return
	mm().set_flag("a3_crate_down", true)
	if crate == null:
		crate = _make_crate()
	if StorySequence.fast:
		crate.global_position = ZhongheIndustrial.CRATE_FLOOR
	else:
		var tw := create_tween()   # down from the top beam, out over the aisle, onto the floor
		tw.tween_property(crate, "global_position", ZhongheIndustrial.BATTERY_SLOT + Vector3(0, 0, -1.6), 1.2).set_trans(Tween.TRANS_SINE)
		tw.tween_property(crate, "global_position", ZhongheIndustrial.CRATE_FLOOR, 2.0).set_trans(Tween.TRANS_SINE)
		await tw.finished
	_spawn_once(&"truck_battery", ZhongheIndustrial.BATTERY_FLOOR, &"")
	StoryKit.hint(get_tree(), "You bring the crate down from the top rack. Inside, packed in straw: a truck battery.")


## The truck: fits what Zhen carries; with all three it runs.
func fit_truck(_pic = null) -> void:
	var fitted : Array[String] = []
	var missing : Array[String] = []
	for part in TRUCK_PARTS:
		if !flag(part[1]) and StoryKit.count(get_tree(), part[0]) > 0:
			StoryKit.take(get_tree(), part[0], 1)
			mm().set_flag(part[1], true)
			fitted.append(part[2])
		if !flag(part[1]):
			missing.append(part[2])
	if missing.is_empty():
		mm().set_flag("a3_truck_ready", true)
		truck.unlock()
		StoryKit.hint(get_tree(), "The engine coughs, catches and runs. The truck will drive.")
	elif !fitted.is_empty():
		StoryKit.hint(get_tree(), "You fit %s. It still needs %s." % [", ".join(fitted), " and ".join(missing)])
	else:
		StoryKit.hint(get_tree(), "A box truck, keys in it, dead. It needs %s." % " and ".join(missing))
#endregion


#region Stage 1: the Temple Watch
func _temple() -> void:
	stage = "arrival"
	var m := mm()
	if !m.is_active(MISSION_TEMPLE) and !m.is_completed(MISSION_TEMPLE):
		m.start(MISSION_TEMPLE)
	gate_area = _area(&"a3_gate", GATE_AREA, Vector3(12, 4, 7.6))
	plaza_area = _area(&"a3_plaza", PLAZA_AREA, Vector3(30, 4, 26))
	shop_area = _area(&"a3_incense_shop", INCENSE_SHOP, Vector3(7, 3, 9))
	if !flag("a3_wang_met"):
		await StoryKit.wait(get_tree(), 3.0)
		StoryKit.hint(get_tree(), "Smoke over the roofs to the west: incense. Someone is keeping a temple off Zhulin Road.")
		# At the gate, with no infected close, Wang speaks through the gap.
		while is_inside_tree():
			var p := StoryKit.player(get_tree())
			if p and gate_area.contains(p.global_position) and _infected_near(p.global_position) == 0:
				break
			await get_tree().create_timer(0.5).timeout
		stage = "gate"
		StoryKit.face(wang, StoryKit.player(get_tree()).global_position)
		await _say(["a3_temple.01", "a3_temple.02", 0.8, "a3_gate.wang_1", "a3_gate.zhen_1", "a3_gate.ming_1", "a3_gate.ting_1", "a3_gate.wang_2", 1.2, "a3_gate.ting_2", 0.6, "a3_temple.03"])
		m.set_flag("a3_wang_met", true)
	stage = "incense"
	if !flag("a3_incense"):
		_place_incense()
		while is_inside_tree() and !flag("a3_incense"):
			if !flag("a3_has_incense") and StoryKit.count(get_tree(), INCENSE) > 0:
				m.set_flag("a3_has_incense", true)
			await get_tree().create_timer(0.4).timeout
	m.set_flag("a3_has_incense", true)
	if !flag("a3_gate_open"):
		StoryKit.face(wang, YongheTown.ALTAR)
		await _say(["a3_temple.06"])
		await _open_gate()
		m.set_flag("a3_gate_open", true)
	stage = "open"
	if cot == null:
		_make_cot()
	night.gate_open()
	night.chats()
	if wang.global_position.distance_to(WANG_PLAZA) > 2.0:
		wang.walk_to(WANG_PLAZA)
	while is_inside_tree() and !m.is_completed(MISSION_TEMPLE) and !flag("a3_rested"):
		var p := StoryKit.player(get_tree())
		if stage == "open" and p and plaza_area.contains(p.global_position):
			stage = "inside"
			StoryKit.hint(get_tree(), "Sanctuary. The Temple Watch keeps a cot for you in their camp: rest there to save, sleep when it is quiet.")
		await get_tree().create_timer(0.5).timeout
	while is_inside_tree() and !m.is_completed(MISSION_TEMPLE):
		await get_tree().create_timer(0.5).timeout
	m.set_flag("a3_temple_in", true)
	for a in [gate_area, plaza_area, shop_area]:
		if is_instance_valid(a):
			a.queue_free()


func _infected_near(at: Vector3) -> int:
	var n := 0
	for inf in EntityRegistry.get_entities(&"infected"):
		if inf is Node3D and is_instance_valid(inf) and !bool(inf.get("is_dead")) and (inf as Node3D).global_position.distance_to(at) < INFECTED_CLEAR:
			n += 1
	return n


## The bundle in Fu-long Incense, unless Zhen has it already or it lies there from a save.
func _place_incense() -> void:
	if StoryKit.count(get_tree(), INCENSE) > 0:
		return
	if incense_pickup and is_instance_valid(incense_pickup):
		return
	for n in get_tree().get_nodes_in_group(&"a3_incense_pickup"):
		if is_instance_valid(n):
			incense_pickup = n
			return
	incense_pickup = ItemDatabase.spawn_pickup(INCENSE, 3, landing, StoryKit.on_top(landing, INCENSE_SPOT))
	if incense_pickup:
		StoryKit.keep(incense_pickup, INCENSE_SPOT)
		incense_pickup.add_to_group(&"a3_incense_pickup")


## The sheet slides along behind the north sandbags.
func _open_gate() -> void:
	if gate == null:
		return
	if StorySequence.fast:
		gate.global_position = GATE_OPEN
		return
	var tw := create_tween()
	tw.tween_property(gate, "global_position", GATE_OPEN, 2.0).set_trans(Tween.TRANS_SINE)
	await tw.finished
#endregion
