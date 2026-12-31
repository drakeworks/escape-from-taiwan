class_name XinyiSouth
extends Node3D
## Xinyi South district (WP-032): a navigation region that bakes over the district geometry built by
## XinyiSouthBuilder. Layout: PLAN.md next to this file.

## Up to y 17.5 so the apartment's upper floors and roof are baked (WP-034).
const NAV_BOUNDS := AABB(Vector3(-112.0, -1.0, 93.0), Vector3(104.0, 18.5, 99.0))
## FamiWay store (WP-033b): fills the store building's 9 m shop front on Lane A (east face, z = 110),
## its front 3 cm proud of the facade, facing +X.
const STORE_LAYOUT := "res://game/world/stores/layouts/famiway_residential.tres"
const STORE_FRONT := Vector3(-43.97, XinyiSouthBuilder.GROUND, 110.0)
## 7GO downtown store (WP-114): front on the store building's arcade wall on Xinyi Rd, facing north.
const STORE_7GO_LAYOUT := "res://game/world/stores/layouts/7go_downtown.tres"
const STORE_7GO_FRONT := Vector3(-67.5, XinyiSouthBuilder.GROUND, 102.47)

var navigation : NavigationAutoBaker
var builder : XinyiSouthBuilder
var dressing : XinyiSouthDressing
var street_kit : XinyiSouthStreetKit
var garbage_truck : GarbageTruck
var store : StoreInstance
## The 7GO downtown store on Xinyi Rd (WP-114).
var store_7go : StoreInstance
var apartment : ApartmentInterior
var commercial : CommercialInterior
var safehouse : SafehouseInterior
var population : PopulationManager
## Door navigation links added (WP-036).
var door_links := 0

## Infected spawn zones (WP-025, D-049): id, rect (x, z, w, d), max count, respawn[, variant (WP-026)].
## Encounter plan (WP-036, PLAN.md "Encounters"): [id, area (x, z), max alive, respawn]. Quiet route:
## Lane A to the FamiWay store (light outside, guarded inside). Dangerous route: Lane B west, Alley C or
## the Xinyi Rd arcade to the clinic (guarded inside). Sum 16 > budget 12: not every zone is full at once.
const SPAWN_ZONES := [
	[&"xs_lane_a_north", Rect2(-43.0, 96.0, 6.0, 22.0), 2, InfectedSpawnZone.Respawn.AFTER_TIME],
	[&"xs_store", Rect2(-55.0, 106.0, 9.0, 8.0), 2, InfectedSpawnZone.Respawn.NEVER],
	[&"xs_7go", Rect2(-72.0, 105.0, 9.0, 8.0), 2, InfectedSpawnZone.Respawn.NEVER],
	[&"xs_lot", Rect2(-34.0, 101.0, 22.0, 42.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME],
	[&"xs_lane_b_west", Rect2(-100.0, 148.0, 50.0, 4.0), 3, InfectedSpawnZone.Respawn.AFTER_TIME, "runner"],
	[&"xs_alley_c", Rect2(-81.5, 100.0, 2.0, 44.0), 2, InfectedSpawnZone.Respawn.NEVER],
	[&"xs_arcade", Rect2(-106.0, 95.5, 60.0, 3.0), 2, InfectedSpawnZone.Respawn.AFTER_TIME, "brute"],
	[&"xs_clinic", Rect2(-104.0, 108.0, 18.0, 18.0), 2, InfectedSpawnZone.Respawn.NEVER, "crawler"],
]
## First mission and its marker areas (WP-040): [id, centre, size].
const FIRST_MISSION := &"supply_run"
## The QA runner turns this off before each test (like PopulationManager.default_auto_spawn).
static var auto_start_missions := true
const MISSION_AREAS := [
	[&"supply_store", Vector3(-50.0, 1.65, 110.0), Vector3(11.0, 3.0, 9.0)],
	[&"supply_clinic", Vector3(-95.0, 1.65, 112.0), Vector3(24.0, 3.0, 22.0)],
]
## Police scooter box on the Xinyi Rd sidewalk by the arcade (WP-019): the only source of the police
## pistol (police_locker table, 40 %), on the dangerous route.
const POLICE_BOX := [Vector3(-60.95, 0.15, 97.3), Vector3(0, 0, -1)]   # between a tree and the scooters (it stood in the tree's bed)
## Gang stash at the west end of the Xinyi Rd arcade, by the brute (WP-123): the only source of the worn
## pistol (gang_stash table, 50 %). Taipei 101's KTV gets a second stash later.
const GANG_STASH := [Vector3(-100.0, 0.15, 97.2), Vector3(0, 0, -1)]
## The drivable car (WP-057): in the parking lot east of Lane A, nose north.
const CAR_POS := Vector3(-22.0, 0.9, 140.0)
const SCOOTER_POS := Vector3(-19.4, 0.6, 140.6)   # WP-060: a scooter beside the car
## The placeholder survivor (WP-052): waiting in the 2F west flat of the Lane B walk-up (the neighbour
## from the painkiller request). Identity comes with the story input.
const SURVIVOR_POS := Vector3(-100.0, ApartmentInterior.GROUND + ApartmentInterior.SH + 0.1, 162.0)
## Loot plan (WP-036): items always found in these containers on top of their table rolls, so the first
## mission (WP-040, Supply Run: water, food, medicine) can always be finished.
const LOOT_GUARANTEES := {
	"famiway_xinyi_south/drinks/0": [&"bottled_water"],
	"famiway_xinyi_south/drinks/2": [&"bottled_water"],
	# fresh/3 (not fresh/0): reachable on the player-size bake whatever else is in the district (WP-114, KI-038).
	"famiway_xinyi_south/fresh/3": [&"onigiri", &"bento"],
	"commercial/1F/pharmacy_shelf_0": [&"bandage", &"painkillers"],
	"commercial/1F/pharmacy_shelf_1": [&"painkillers"],   # with shelf 0: the 2 painkillers the survivor asks for, outside the locked dispensary (WP-126)
	"commercial/1F/store_bag": [&"fuel_can"],   # fuel for a store generator: powers the kiosk board (WP-126)
	"commercial/1F/dispensary_cabinet_0": [&"painkillers"],
	"commercial/1F/treatment_cabinet": [&"first_aid_kit"],
}
## The four signature powers' syringes, in free roam only (WP-218): there is no story there to bring them. In the story each comes with its scene:
## the slipper in the fever, the stool from Uncle Kao, the tea in the market's raid, the beehive on the temple's night. (The slipper's is the
## survivor's thanks, survivor_intro.)
const FREE_ROAM_POWERS := {
	"famiway_xinyi_south/drinks/2": [&"syringe_vortex"],      # by the drinks
	"xinyi_rd/gang_stash": [&"syringe_uncle"],                # by the arcade's brute
	"commercial/1F/treatment_cabinet": [&"syringe_beehive"],
}


## The placeholder survivor (WP-052).
var survivor : Survivor
## The drivable car (WP-057).
var car : DrivableCar
var scooter : DrivableCar
var clerk : StoreClerk


func _ready() -> void:
	navigation = NavigationAutoBaker.new()
	navigation.name = "Navigation"
	navigation.bake_bounds = NAV_BOUNDS
	# Layers partitioning: the apartment's stacked stair landings vanish with watershed (WP-034, D-037).
	navigation.partition_type = NavigationMesh.SAMPLE_PARTITION_LAYERS
	builder = XinyiSouthBuilder.new()
	builder.name = "Builder"
	navigation.add_child(builder)
	# Under the navigation region so the store's floor and fixtures are baked too.
	store = StoreBuilder.build(load(STORE_LAYOUT), null, T101World.outbreak_for(self))
	store.name = "FamiWayStore"
	store.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), STORE_FRONT)
	navigation.add_child(store)
	store_7go = StoreBuilder.build(load(STORE_7GO_LAYOUT), null, T101World.outbreak_for(self))
	store_7go.name = "SevenGoStore"
	store_7go.transform = Transform3D(Basis(Vector3.UP, PI), STORE_7GO_FRONT)
	navigation.add_child(store_7go)
	for st in [store, store_7go]:   # kiosk maps cover this district (WP-116, read by the world map WP-064)
		st.set_meta(&"district", "xinyi_south")
		StoreOutpost.attach(st)   # WP-118: either can be claimed as an outpost
	# Walk-up apartment interior (WP-034a), also baked into the navmesh.
	apartment = ApartmentInterior.new()
	navigation.add_child(apartment)
	# Clinic/pharmacy and office (WP-034b).
	commercial = CommercialInterior.new()
	navigation.add_child(commercial)
	# Starting safehouse (WP-035): the walk-up east of Lane A, 4F flat.
	safehouse = SafehouseInterior.new()
	navigation.add_child(safehouse)
	# Infected population (WP-025): zones on lanes, the lot and the alley; budget 12.
	population = PopulationManager.new()
	population.name = "Population"
	for z in SPAWN_ZONES:
		var zone := InfectedSpawnZone.new()
		zone.name = String(z[0])
		zone.zone_id = z[0]
		var r : Rect2 = z[1]
		zone.size = Vector3(r.size.x, 3.0, r.size.y)
		zone.position = Vector3(r.get_center().x, XinyiSouthBuilder.GROUND + 1.5, r.get_center().y)
		zone.max_count = z[2]
		zone.respawn = z[3]
		if z.size() > 4:   # variant (WP-026): runners on the open Lane B, a brute on the Xinyi Rd arcade, crawlers in the clinic
			zone.settings = load("res://game/characters/infected/variants/%s.tres" % z[4])
		population.add_child(zone)
	add_child(population)
	add_child(navigation)
	# Outbreak dressing (WP-037): shutters, signs, notices, rubbish, lamps, ambience. Visual only.
	dressing = XinyiSouthDressing.new()
	dressing.name = "Dressing"
	add_child(dressing)
	# Taiwanese street details (WP-133): under the navigation region so its solids (shrine, mailboxes,
	# rooftop sheds and tanks) are baked; the bake is deferred, so it runs after this.
	street_kit = XinyiSouthStreetKit.new()
	navigation.add_child(street_kit)
	street_kit.build(builder, dressing.signs)
	# The garbage truck abandoned on Xinyi Rd, still playing Für Elise (WP-134); outside the navmesh bounds.
	garbage_truck = GarbageTruck.new()
	add_child(garbage_truck)
	InteriorKit.container(self, "police_box", POLICE_BOX[0], POLICE_BOX[1], "xinyi_rd/police_scooter_box", load("res://game/items/loot_tables/police_locker.tres"), "Police Scooter Box")
	InteriorKit.container(self, "stash", GANG_STASH[0], GANG_STASH[1], "xinyi_rd/gang_stash", load("res://game/items/loot_tables/gang_stash.tres"), "Gang Stash")
	_apply_loot_plan()
	car = DrivableCar.new()
	car.name = "Car"
	car.engine = 85.0   # an old car, not looked after (WP-058)
	car.position = CAR_POS
	car.rotation.y = PI   # nose north (the car's front is its +Z)
	add_child(car)
	scooter = DrivableCar.new()   # WP-060: a 125 cc scooter, half a tank, the key in it
	scooter.name = "Scooter"
	scooter.body_kind = &"scooter"
	scooter.fuel = 2.5
	scooter.position = SCOOTER_POS
	scooter.rotation.y = PI
	add_child(scooter)
	clerk = StoreClerk.place(self, store_7go)   # WP-120: Ah-Bing runs the 7GO
	survivor = (load("res://game/characters/survivor/survivor.tscn") as PackedScene).instantiate() as Survivor
	survivor.name = "Survivor"
	survivor.position = SURVIVOR_POS
	add_child(survivor)
	# Infected path through open doors (KI-030): links enabled while each door is open.
	door_links = DoorNavLink.attach_all(self)
	# First mission (WP-040): mission areas for the HUD markers, start on entering the safehouse.
	for area in MISSION_AREAS:
		var oa := ObjectiveArea.new()
		oa.name = String(area[0])
		oa.area_id = area[0]
		oa.size = area[2]
		oa.position = area[1]
		add_child(oa)
	safehouse.safe_zone.player_entered.connect(_on_safehouse_entered)


## Starts the Supply Run the first time the player is in the safehouse in story mode (a new game starts
## inside, so it starts at once). Nothing starts in free roam.
func _on_safehouse_entered(_player: Node3D) -> void:
	var mm := get_node_or_null(^"/root/MissionManager")
	if !auto_start_missions or mm == null or GameMode.is_free_roam() or mm.definition(FIRST_MISSION) == null:
		return
	if !Act1Director.supply_run_allowed(get_tree()):   # WP-071: after the fever night
		return
	if mm.status(FIRST_MISSION) == mm.Status.AVAILABLE and mm.completions(FIRST_MISSION) == 0:
		mm.start(FIRST_MISSION)


## What the loot plan holds in this mode: container -> items.
static func loot_plan() -> Dictionary:
	var plan := LOOT_GUARANTEES.duplicate(true)
	if GameMode.is_free_roam():
		for id in FREE_ROAM_POWERS:
			plan[id] = plan.get(id, []) + FREE_ROAM_POWERS[id]
	return plan


## Adds the loot plan to the built containers (interior kits may set their own, e.g. keys).
func _apply_loot_plan() -> void:
	var plan := loot_plan()
	var found := 0
	for c in find_children("*", "LootContainer", true, false):
		var lc := c as LootContainer
		if plan.has(lc.container_id):
			var g := lc.guaranteed_items.duplicate()   # never append to an array another container may share
			for id in plan[lc.container_id]:
				if !(id in g):
					g.append(id)
			lc.guaranteed_items = g
			if lc.has_meta(&"looted"):   # what a mission counts on has not been taken by others (0251: a fridge of the first mission's had)
				lc.remove_meta(&"looted")
				lc.searched = false
				lc._update_text()
			found += 1
	if found != plan.size():
		push_warning("XinyiSouth: %d of %d loot-plan containers found" % [found, plan.size()])
