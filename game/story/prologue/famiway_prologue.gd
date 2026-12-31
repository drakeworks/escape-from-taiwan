class_name FamiWayPrologue
extends WorldRoot
## Act 1 prologue, "The Last Shift" (WP-071, bible section 7): 22:00, rain, Zhen's last shift at the FamiWay.
## A scene of its own, before the outbreak: the store is stocked and lit, the doors work. New Game starts
## here; the back door leads to Taipei (the safehouse flat), where Act1Director carries on.
##
## Beats: regulars and the kiosk news; Ah-Hui brings back the umbrella (the first weapon); the porter
## staggers in and turns; mission a1_prologue: stop him, pull the shutter down (Zhen is bitten), leave.
## Saving is off here: a crash or quit restarts the prologue.

const TAIPEI := "res://game/world/regions/taipei/taipei_region.tscn"
const ARRIVAL := "XinyiSouthSafehouse"
const STORE_LAYOUT := "res://game/world/stores/layouts/famiway_residential.tres"
const MISSION := &"a1_prologue"
## The QA runner turns this off; tests call start() themselves.
static var auto_run := true

var navigation : NavigationAutoBaker
var store : StoreInstance
var kiosk : Node3D
var shutter : PrologueShutter
var su : Node3D            # Zhen's umbrella
var back_door : StaticBody3D
var npcs := {}          # wu, ting, hui, porter -> Survivor
var porter_infected : Node3D
var outside_infected : Array[Node3D] = []
## Where the story is (for tests): "", "shift", "hui", "porter", "fight", "shutter", "closed", "left".
var stage := ""
var sequence : StorySequence
## Every line spoken so far, in order (tests).
var spoken : Array[String] = []
var weather : Weather
var _started := false


func _ready() -> void:
	_build()
	super()
	CogitoSceneManager.saving_enabled = false
	var p := StoryKit.player(get_tree())
	if p:
		p.global_position = _counter_spot()
		p.rotation.y = 0.0   # facing +Z: the door and the street
	if auto_run:
		start.call_deferred()


func _exit_tree() -> void:
	CogitoSceneManager.saving_enabled = !GameMode.is_free_roam()


#region World
func _build() -> void:
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = AABB(Vector3(-14, -1, -13), Vector3(28, 5, 28))
	add_child(navigation)
	store = StoreBuilder.build(load(STORE_LAYOUT), null, false)
	store.name = "FamiWayStore"
	navigation.add_child(store)
	store.set_door_open(1.0)
	var drum := StreetKit.single("umbrella_drum", Color.WHITE, -0.3)
	store.add_child(drum)
	drum.position = LocalThings.stand(store.layout)
	for k in store.find_children("*", "StoreKiosk", true, false):   # its screen UI: the news comes from the machine
		var n : Node = k
		while n and !(n is Node3D):
			n = n.get_parent()
		kiosk = n as Node3D
	_street()
	shutter = PrologueShutter.new()
	shutter.name = "Shutter"
	shutter.width = store.layout.width + 0.4
	shutter.position = Vector3(0, 0, 0.16)
	add_child(shutter)
	# Markers only: a sibling, not a child, of the interactables, so only the story reports the
	# interaction (MissionManager reports interactions with any object that has an ObjectiveTarget child).
	var tgt := ObjectiveTarget.new()
	tgt.name = "ShutterMarker"
	tgt.target_id = &"a1_shutter"
	tgt.marker_offset = Vector3(0, 0.3, 0)
	tgt.position = shutter.control.position
	shutter.add_child(tgt)
	_back_door()
	weather = Weather.new()
	weather.name = "Weather"
	weather.running = false
	add_child(weather)
	weather.set_state(Weather.State.RAIN, true)
	weather.opening = false


## The lane outside, on the first night of it: walk-ups over arcades on both sides, signs still lit, scooters along the kerb, a lorry and a
## van left across it where the shift's customers will come running (WP-204; six grey blocks before). What stops anybody is the old six blocks.
func _street() -> void:
	const FAR := 46.0            # how far it goes on, drawn
	const ACROSS := 19.0         # the houses' faces over the way
	const PAVED := 0.15
	var street := Node3D.new()
	street.name = "Street"
	navigation.add_child(street)
	var w := store.layout.width
	var d := store.layout.depth
	var ground := MeshKit.new()
	T101Materials.apply(ground, ["asphalt", "concrete", "curb"])
	ground.set_material("pavers", StreetKit.pavement())
	ground.box("asphalt", Vector3(0, -0.5, 11.0), Vector3(FAR * 2.0, 1.0, 15.0))
	for z : Array in [[0.0, 3.5], [15.5, ACROSS]]:
		ground.box("pavers", Vector3(0, PAVED * 0.5 - 0.25, (z[0] + z[1]) * 0.5), Vector3(FAR * 2.0, PAVED + 0.5, z[1] - z[0]))
	for z : float in [3.56, 15.44]:
		ground.box("curb", Vector3(0, PAVED * 0.5 - 0.02, z), Vector3(FAR * 2.0, PAVED + 0.04, 0.14))
	var kit := StreetKit.new(ground, 1104)
	kit.ground = PAVED
	kit.gf = 3.55
	kit.st = 3.2
	kit.use_storeys()
	kit.plates = "wx"
	kit.lit_share = 0.7
	kit.homes_lit = 0.30
	kit.lanterns_lit = 0.8
	# Our side: the house over the shop, its neighbours. Over the way: eight more. The seed is chosen by eye.
	var row := func(x0: float, x1: float, face: float, out: float, list: Array) -> void:
		var x := x0
		var k := 0
		while x < x1 - 3.0:
			var e : Array = list[k % list.size()]
			var to := minf(x + float(e[0]), x1)
			kit.house(0, x, to, face, face - out * (d + 1.0), out, e[1], {"kind": e[2], "over": 0.95, "clutter": 0.75, "fronts": 1})
			x = to
			k += 1
	row.call(w * 0.5, FAR, 0.0, 1.0, [[8.6, 5, "closed"], [7.4, 4, "gate"], [9.0, 6, "closed"], [7.0, 5, "closed"]])
	row.call(-FAR, -w * 0.5, 0.0, 1.0, [[8.2, 5, "closed"], [7.6, 4, "closed"], [8.8, 5, "gate"], [8.0, 6, "closed"]])
	row.call(-FAR, FAR, ACROSS, -1.0, [[8.0, 5, "closed"], [7.2, 4, "gate"], [9.0, 6, "closed"], [7.6, 5, "closed"], [8.4, 4, "closed"]])
	kit.block_behind(Rect2(-w * 0.5, -d - 1.0, w, d + 0.95), kit.gf, kit.gf + kit.st * 4.0)
	kit.over_wall(StreetKit.along_x(-w * 0.5, w * 0.5, 0.0, 1.0), w, 5, 7, 0.95, {"row": false, "clear": Vector2(0.2, w - 0.2)})
	kit.road(Rect2(-FAR, 3.6, FAR * 2.0, 11.8), 0.004, true)
	kit.side_line([Vector3(-31.0, PAVED, 3.0), Vector3(-9.6, PAVED, 3.0), Vector3(12.0, PAVED, 3.0), Vector3(33.0, PAVED, 3.0)], Vector3(0, 0, 1))
	var scooters := []
	for run : Array in [[-13.0, 7, 4.3, 0.0], [6.6, 8, 4.3, 0.0], [-20.0, 9, 14.6, PI], [3.0, 12, 14.6, PI]]:
		for k in int(run[1]):
			if kit.rng.randf() < 0.86:
				scooters.append([Transform3D(Basis(Vector3.UP, float(run[3]) + 0.4 + kit.rng.randf_range(-0.1, 0.1)), Vector3(float(run[0]) + k * 0.78, 0.0, run[2])), ["car_paint_white", "car_paint_red", "car_paint_silver", "car_paint_blue"][kit.rng.randi() % 4]])
	VehicleModels.scooters(street, scooters)
	VehicleModels.leave(street, ground, Transform3D(Basis(Vector3.UP, 0.72), Vector3(16.4, 0.0, 9.6)), "lorry", "", Color(0.16, 0.24, 0.42))
	VehicleModels.leave(street, ground, Transform3D(Basis(Vector3.UP, 2.0), Vector3(-15.8, 0.0, 9.0)), "taxi", "", Color(0.86, 0.60, 0.08))
	VehicleModels.leave(street, ground, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-7.6, 0.0, 14.3)), "sedan", "", Color(0.50, 0.51, 0.52))
	for at : Vector3 in [Vector3(-4.4, PAVED, 17.6), Vector3(5.2, PAVED, 1.2), Vector3(-6.0, PAVED, 1.1), Vector3(9.0, PAVED, 17.8)]:
		kit.part(["bags", "litter_box", "crates", "cone"][int(absf(at.x)) % 4], Transform3D(Basis(Vector3.UP, at.x), at), Color.WHITE, 0.4)
	ground.build_into(street, "Ground", true, 1)
	kit.build_into(street, "Lane")
	for l in street.find_children("*", "StreetLights", true, false):
		(l as StreetLights).set_factor(1.0)
	# What stops anybody: a solid over the shop, over the way and at either end.
	_solid(street, "Above", Vector3(w, 8, d), Vector3(0, 7.55, -d * 0.5))
	_solid(street, "EndWest", Vector3(1, 12, 20), Vector3(-15, 6, 10))
	_solid(street, "EndEast", Vector3(1, 12, 20), Vector3(15, 6, 10))
	for x in [-9.6, 12.0]:   # the lamps on their poles
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(1.0, 0.72, 0.42)
		lamp.light_energy = 2.2
		lamp.omni_range = 15.0
		lamp.position = Vector3(x, 5.4, 4.6)
		street.add_child(lamp)
	var opposite_sign := OmniLight3D.new()   # a lit sign across the lane
	opposite_sign.light_color = Color(0.4, 0.8, 1.0)
	opposite_sign.light_energy = 1.2
	opposite_sign.omni_range = 9.0
	opposite_sign.position = Vector3(-3, 3.8, ACROSS - 1.6)
	street.add_child(opposite_sign)


func _back_door() -> void:
	var d := store.layout.depth
	back_door = StaticBody3D.new()
	back_door.name = "BackDoor"
	back_door.set_script(load("res://game/story/prologue/prologue_back_door.gd"))
	# On the free stretch of the back wall (WP-197: it stood behind the stock racks, seen only through a slit).
	back_door.position = Vector3(0.9, 1.05, -d + StoreBuilder.WALL_T + 0.05)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 2.1, 0.08)
	shape.shape = box
	back_door.add_child(shape)
	# A way out reads as one: a steel door in its frame, a push bar, a lit exit sign over it.
	var door := StreetKit.single("door_fire", Color(0.40, 0.44, 0.42), -0.45)
	door.position = Vector3(0, -1.05, -0.05)
	back_door.add_child(door)
	var bar := StreetKit.single("push_bar", Color.WHITE, -0.3)
	bar.position = Vector3(0, -0.02, 0.03)
	back_door.add_child(bar)
	var lit := StreetKit.single("mrt_exit_lamp", Color.WHITE, -0.2)
	lit.position = Vector3(0, 1.32, 0.0)
	back_door.add_child(lit)
	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 1.3, 0.25)
	glow.light_color = Color(0.45, 1.0, 0.65)
	glow.light_energy = 0.35
	glow.omni_range = 2.2
	back_door.add_child(glow)
	add_child(back_door)
	var tgt := ObjectiveTarget.new()
	tgt.name = "BackDoorMarker"
	tgt.target_id = &"a1_back_door"
	tgt.position = back_door.position
	add_child(tgt)


func _solid(parent: Node3D, n: String, size: Vector3, pos: Vector3) -> void:
	var b := StaticBody3D.new()
	b.name = n
	b.position = pos
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	parent.add_child(b)


## Staff side of the counter, where the shift starts.
func _counter_spot() -> Vector3:
	var r : Rect2 = store.areas[&"counter"]
	var x := r.end.x - 0.45 - StoreBuilder.STAFF_GAP * 0.5
	return store.to_global(Vector3(x, 0.1, r.get_center().y))


func _customer_spot(dx := 0.0, dz := 0.0) -> Vector3:
	var r : Rect2 = store.areas[&"counter"]
	return store.to_global(Vector3(r.position.x - 0.7 + dx, 0.05, r.get_center().y + dz))


func _area_point(area: StringName, u := 0.5, v := 0.5) -> Vector3:
	var r : Rect2 = store.areas[area]
	return store.to_global(Vector3(r.position.x + r.size.x * u, 0.05, r.position.y + r.size.y * v))
#endregion


#region Story
func start() -> void:
	if _started:
		return
	_started = true
	var mm := get_node_or_null(^"/root/MissionManager")
	if !navigation.is_baked:   # the extras walk: wait for the store's navmesh
		await navigation.navigation_ready
	await _shift()
	await _ah_hui()
	await _porter()


func _say(steps: Array) -> void:
	var sp := {}
	for k in npcs:
		var n : Survivor = npcs[k]
		if is_instance_valid(n):
			sp[n.voice_character] = n
	if kiosk:
		sp[&"news_anchor"] = kiosk
	sp[&"zhen"] = StoryKit.player(get_tree())
	sequence = StorySequence.play(self, steps, sp)
	sequence.line_started.connect(func(id: String): spoken.append(id))
	await sequence.finished


func _shift() -> void:
	stage = "shift"
	npcs["wu"] = StoryKit.npc(self, "MrWu", "Mr. Wu", &"customer_wu", _customer_spot(), &"character.mr_wu")
	npcs["ting"] = StoryKit.npc(self, "Ting", "Ting", &"customer_ting", _area_point(&"snacks_household", 0.5, 0.4), &"character.ting")
	StoryKit.face(npcs["wu"], _counter_spot())
	StoryKit.hint(get_tree(), "22:00. Your last shift at the FamiWay.")
	await _say(["a1_prologue.01", "a1_prologue.02", "a1_prologue.03", "a1_prologue.04", "a1_prologue.05", 0.8,
		"a1_prologue.06", "a1_prologue.07", 0.6, "kiosk.news_1", "a1_prologue.08", "a1_prologue.09"])
	(npcs["ting"] as Survivor).walk_to(_area_point(&"seating", 0.5, 0.5))


func _ah_hui() -> void:
	stage = "hui"
	npcs["hui"] = StoryKit.npc(self, "AhHui", "Ah-Hui", &"ah_hui", Vector3(2.5, 0.1, 5.0), &"character.ah_hui")
	(npcs["hui"] as Survivor).walk_to(_customer_spot(0.0, 0.9))
	await StoryKit.wait(get_tree(), 3.5)
	await _say(["a1_prologue.10", func(): _give_umbrella(), "a1_prologue.11", "a1_prologue.12", "a1_prologue.13", "a1_prologue.14"])


func _give_umbrella() -> void:
	var at := store.to_global(LocalThings.stand(store.layout))
	if su == null:
		su = StreetKit.single("umbrella_su", Color.WHITE, -0.3)   # his: into the stand by the door, where somebody will take it (WP-215)
		add_child(su)
		su.global_position = at + Vector3(0.05, 0.035, 0.02)
		su.rotation = Vector3(0.10, 0.6, 0.13)
	StoryKit.give(get_tree(), &"golf_umbrella")
	StoryKit.hint(get_tree(), "Your umbrella is back in the stand by the door. The big one nobody ever came back for is in your inventory.")


func _porter() -> void:
	stage = "porter"
	var porter := StoryKit.npc(self, "Porter", "Porter", &"porter", Vector3(-1.5, 0.1, 7.0), &"character.porter")
	npcs["porter"] = porter
	porter.walk_to(store.to_global(Vector3(0.0, 0.05, -1.6)))
	await StoryKit.wait(get_tree(), 4.0)
	await _say(["a1_prologue.15", "a1_prologue.16", "a1_prologue.17", "a1_prologue.18", "a1_prologue.19"])
	# He turns.
	var at := porter.global_position
	npcs.erase("porter")
	porter.queue_free()
	porter_infected = StoryKit.infected(self, at, 0.45)
	stage = "fight"
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.restart(MISSION)   # left half-way, the shift starts over
		mm.objective_completed.connect(_on_objective_completed)
		mm.mission_completed.connect(_on_mission_completed)
	for k in ["wu", "ting", "hui"]:
		var n : Survivor = npcs[k]
		n.walk_to(_area_point(&"back_room", 0.3 + 0.2 * ["wu", "ting", "hui"].find(k), 0.5), true)
	_say(["a1_prologue.20", "a1_prologue.21", "a1_prologue.22"])


func _on_objective_completed(id: StringName, objective_id: StringName) -> void:
	if id != MISSION:
		return
	if objective_id == &"porter":
		_after_porter()


## Leaves once the mission has completed and set its flags (the transition saves them).
func _on_mission_completed(id: StringName) -> void:
	if id == MISSION:
		_leave.call_deferred()


func _after_porter() -> void:
	stage = "shutter"
	for x in [-2.0, 2.5]:   # more of them, coming up the lane in the rain
		outside_infected.append(StoryKit.infected(self, Vector3(x, 0.1, 11.0)))
	if sequence and is_instance_valid(sequence):
		await sequence.finished
	await _say(["a1_prologue.23"])
	StoryKit.hint(get_tree(), "The shutter control is by the door.")


## The shutter control was used (PrologueShutter calls this).
func on_shutter_pulled() -> void:
	if stage != "shutter":
		return
	stage = "closing"
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.report(&"interacted", &"a1_shutter", 1, {"object": shutter.control})
	shutter.close()
	await StoryKit.wait(get_tree(), 1.0)
	_bite()
	_at_the_back_door()
	await _say(["a1_prologue.24", 0.5, "a1_look.01", 0.6, _pull_her_out, "a1_look.02", _shut_back_door, 0.4, "a1_prologue.25"])
	if mm:
		mm.set_flag("a1_ting_saw", true)   # WP-213: what she means on the quay in Keelung ("I saw your arm when the shutter came down")
	if !shutter.is_closed:
		await shutter.closed
	stage = "closed"
	for inf in outside_infected:
		if is_instance_valid(inf):
			inf.queue_free()
	outside_infected.clear()
	for k in ["wu", "ting", "hui"]:   # they slip out the back
		if npcs.has(k) and is_instance_valid(npcs[k]):
			npcs[k].queue_free()
		npcs.erase(k)
	await _say(["a1_prologue.26"])
	StoryKit.hint(get_tree(), "Ah-Hui and the customers slipped out the back. Go home.")


## Zhen is bitten pulling the shutter down: a real bite (infection exposure), from the nearest infected.
func _bite() -> void:
	var p := StoryKit.player(get_tree())
	var dmg = p.get_node_or_null(^"Damageable") if p else null
	var src : Node3D = null
	for inf in outside_infected:
		if is_instance_valid(inf) and (src == null or inf.global_position.distance_to(p.global_position) < src.global_position.distance_to(p.global_position)):
			src = inf
	if dmg and dmg.has_method("apply_damage"):
		dmg.apply_damage(DamageInfo.new(12.0, DamageInfo.Type.BITE, src))


## WP-213: the staff's doorway at the back of the shop, a lamp lit behind it. Mr. Wu is through it already; Ting has stopped, one hand on the frame, and
## looks at Zhen's arm, not at his face.
func _at_the_back_door() -> void:
	var w := store.layout.width
	var at := Vector3(StoreBuilder.staff_door_x(w * 0.5), 0.05, -(store.layout.depth - store.layout.back_room_depth))
	var lamp := OmniLight3D.new()
	lamp.name = "BackRoomLamp"
	lamp.light_color = Color(1.0, 0.84, 0.60)
	lamp.light_energy = 2.6
	lamp.omni_range = 4.5
	lamp.position = at + Vector3(0.1, 2.2, -1.1)
	store.add_child(lamp)
	var eyes := StoryKit.player(get_tree()).global_position
	for e : Array in [["ting", Vector3(0.22, 0, 0.18)], ["wu", Vector3(-0.28, 0, -0.62)]]:
		var n : Survivor = npcs.get(e[0])
		if n and is_instance_valid(n):
			n.set_mode(&"Wait")
			n.stop()
			n.global_position = store.to_global(at + (e[1] as Vector3))
			StoryKit.face(n, eyes)
	var hui : Survivor = npcs.get("hui")
	if hui and is_instance_valid(hui):   # out already
		hui.queue_free()
		npcs.erase("hui")


func _pull_her_out() -> void:
	var ting : Survivor = npcs.get("ting")
	var wu : Survivor = npcs.get("wu")
	if wu and is_instance_valid(wu) and ting and is_instance_valid(ting):
		StoryKit.turn(wu, ting.global_position, 0.25)
		if wu.humanoid:
			wu.humanoid.play_action(&"interact")


func _shut_back_door() -> void:
	for k in ["ting", "wu"]:
		if npcs.has(k) and is_instance_valid(npcs[k]):
			npcs[k].queue_free()
		npcs.erase(k)
	back_door.call("slam")


## The back door: once the store is shut, home (Taipei, the safehouse flat).
func on_back_door(pic) -> void:
	if stage != "closed":
		if pic and pic.has_method("send_hint"):
			pic.send_hint(null, "Not now. They need you out front.")
		return
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.report(&"interacted", &"a1_back_door", 1, {"object": back_door})


func _leave() -> void:
	stage = "left"
	CogitoSceneManager.saving_enabled = true
	CogitoSceneManager.transition_to_scene(TAIPEI, ARRIVAL)
#endregion
