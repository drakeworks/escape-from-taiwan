class_name TaipeiRegion
extends T101World
## The Taipei region: the game's first level (decisions D-023, D-026).
##
## Instances the same Taipei 101 part scenes as the showcase (taipei101/scenes/taipei101.tscn) and adds
## the game layer. The showcase stays unchanged. Today the game layer is only the start point in
## Xinyi South (placeholder until WP-032/WP-035), the first-person camera rule (D-021) and the free-roam
## debug mode (D-024, WP-104).
## Later packages add the outbreak state (WP-047), the district (WP-032), free roam (WP-104) and spawns.

## Connector where New Game starts: the balcony of the starting safehouse flat (WP-035, SafehouseInterior).
const START_CONNECTOR := "XinyiSouthSafehouse"
## Story mode opens the tower lobby's south entrance (WP-048); the other entrances stay barricaded.
const OPEN_ENTRANCES : Array[StringName] = [&"tower_south"]
## Metres beyond which the lift system (cabs, doors, shafts) is not drawn (WP-037).
const LIFT_VISIBILITY_RANGE := 120.0


## Free-roam controller when GameMode is Free Roam (WP-104), else null.
var free_roam : FreeRoamController
## Abandoned cars, debris and (story mode) barricades when [member T101World.outbreak] is on (WP-047).
var dressing : TaipeiOutbreakDressing
## WP-181 (D-252): the dressing along the roads beyond [member TaipeiOutbreakDressing.radius] (outbreak only).
var route_dressing : RouteDressing


## Story-mode play area (WP-032); null in free roam.
var story_boundary : TaipeiStoryBoundary
## WP-072: the MRT station under Xinyi Road.
var mrt_station : MrtStation
var night_market : NightMarket
var hospital : XinyiHospital
var anhe : AnheLanes
var small : SmallScenes
var lab : NangangLab
## WP-250: the walkable ground of the streets between the sites.
var streets : StreetNav
## WP-208: the streets between the story's places.
var fabric : CityFabric
## Infected on streamed Taipei 101 floors (WP-048); story mode only.
var floor_population : T101FloorPopulation
## Lift power, keycards and fire stairs (WP-049); story mode only.
var access : T101Access
## Containers and mission props on streamed Taipei 101 floors (WP-050); story mode only.
var floor_loot : T101FloorLoot


## Story clock (WP-130, D-091): one in-game day lasts STORY_DAY_MINUTES real minutes and a new story starts
## at STORY_START_HOUR, so a first session runs into dusk and the first night. Survival, fatigue, infection
## and stores follow the same clock (GameTime). A loaded game keeps its saved hour. The QA harness turns
## the clock off (tests keep the scene's fixed 11:00 unless they ask for it).
static var story_clock := true
const STORY_DAY_MINUTES := 48.0
const STORY_START_HOUR := 16.5


## The weather (WP-131): story mode only; it changes while the story clock runs.
var weather : Weather
## Materials drawn by the shader warm-up at the start (WP-139; 0 until it has run).
var warmed_materials := 0


## WP-063: the roads out of Taipei (D-128). West on Xinyi Road to the Fuhe Bridge and Yonghe (New Taipei),
## open once Act 2 is over; east to Freeway 3 and Keelung, by vehicle, also from Act 3 (WP-080, D-138: the bible's
## Act 3 reaches Keelung, and from Act 3 the regions are open; D-128 had held it to Act 4). Keelung's arrival
## back is EastFreeway.
const EXITS := [
	{"name": "ExitWestXinyiRd", "pos": Vector3(-688.0, 1.5, 75.0), "rot": 0.0, "destination": &"new_taipei", "arrival": &"FuheBridgeEnd",
		"title": "Xinyi Road west, to the Fuhe Bridge", "zh": "往 永和 福和橋", "en": "To Yonghe, Fuhe Bridge", "foot": 1.5, "car": 0.5,
		"risk": 0.3, "vehicle": false, "flag": "a2_done", "locked": "Not yet. Zhen is not crossing the river with Taipei's business unfinished."},
	{"name": "ExitEastKeelung", "pos": Vector3(688.0, 1.5, 75.0), "rot": PI, "destination": &"keelung", "arrival": &"FreewayWest",
		"title": "Freeway 3, to Keelung", "zh": "往 基隆 國道三號", "en": "To Keelung, Freeway 3", "foot": 4.0, "car": 0.75,
		"risk": 0.5, "vehicle": true, "flag": "a2_done", "locked": "Not yet. Keelung can wait until Taipei's business is done."},
	# WP-082 stage 4a (D-149): north on Keelung Road to Songshan Airport, on foot or by car, once Amy Lo has told
	# Zhen about the plane (a3_amy_met). The way back arrives at KeelungRdNorth.
	{"name": "ExitNorthSongshan", "pos": Vector3(-520.0, 1.5, -688.0), "rot": -PI * 0.5, "destination": &"songshan", "arrival": &"DunhuaNorth",
		"title": "Keelung Road north, to Songshan Airport", "zh": "往 松山機場", "en": "To Songshan Airport", "foot": 1.5, "car": 0.4,
		"risk": 0.35, "vehicle": false, "flag": "a3_amy_met", "locked": "Not yet. Nothing at Songshan for Zhen, yet."},
]
var exits : Array[TravelExit] = []


func _add_exits() -> void:
	for e in EXITS:
		var x := TravelExit.new()
		x.name = e.name
		x.destination = e.destination
		x.arrival_connector = e.arrival
		x.route_title = e.title
		x.sign_zh = e.zh
		x.sign_en = e.en
		x.size = Vector3(10.0, 4.0, 40.0)
		x.hours_on_foot = e.foot
		x.hours_by_car = e.car
		x.risk = e.risk
		x.requires_vehicle = e.vehicle
		x.required_flag = e.flag
		x.locked_text = e.locked
		add_child(x)
		x.global_position = e.pos
		x.rotation.y = e.rot
		exits.append(x)


## WP-190 (D-258): Taipei's navigation map matches no free edges between regions. Its sites and streets meet at
## places that are written down (StreetNav), the tower's floors have edge connections off already (WP-141) and levels are
## joined by navigation links; but with the map's matching on, every floor the tower streams in or out made
## Godot 4.2 re-match every free edge of the city: 145-180 ms on the main thread at each floor change (the
## soak's worst frames). Off, the same change takes about 30 ms. Restored when the region closes (the map
## belongs to the window and outlives the region).
func _set_edge_matching(on: bool) -> void:
	if is_inside_tree():
		NavigationServer3D.map_set_use_edge_connections(get_world_3d().navigation_map, on)


func _ready() -> void:
	show_controls_card = false   # the tower demo's card (WP-193)
	_set_edge_matching(false)
	var near := NearLinks.new()
	near.name = "NearLinks"
	add_child(near)
	_add_exits()
	if GameMode.is_story():
		weather = Weather.new()
		weather.name = "Weather"
		weather.running = story_clock
		add_child(weather)
		var g := XinyiSouthBuilder.GROUND + XinyiSouthBuilder.PUDDLE_Y
		weather.add_puddles([XinyiSouthBuilder.LANE_A, XinyiSouthBuilder.LANE_B, XinyiSouthBuilder.ALLEY_C, XinyiSouthBuilder.LOT], g)
		if story_clock:   # a new story opens overcast; the scripted first evening follows (a load overrides)
			weather.set_state(Weather.State.OVERCAST, true)
			weather.opening = true
	if GameMode.is_story() and story_clock:
		var lighting := get_node_or_null(^"Lighting")
		if lighting:
			lighting.set("day_length_minutes", STORY_DAY_MINUTES)
			lighting.set("day_night_cycle", true)
			lighting.call("set_time_of_day", STORY_START_HOUR)
	if GameMode.is_story():
		# Before super(): Taipei 101 reads the door hooks while it builds its first floors.
		access = T101Access.new()
		access.name = "T101Access"
		add_child(access)
		story_boundary = TaipeiStoryBoundary.new()
		story_boundary.name = "StoryBoundary"
		add_child(story_boundary)
	if outbreak:
		dressing = TaipeiOutbreakDressing.new()
		dressing.name = "OutbreakDressing"
		dressing.barricades = !GameMode.is_free_roam() # free roam keeps Taipei 101 open (D-024)
		dressing.open_entrances = OPEN_ENTRANCES
		add_child(dressing)
	super()
	# The lifts sit in the tower's closed core: invisible from outside, yet they were 787 draw calls
	# from Xinyi South (WP-037). Nothing of them is drawn beyond LIFT_VISIBILITY_RANGE.
	var lifts := get_node_or_null(^"Elevators")
	if lifts:
		VisibilityLimiter.attach(lifts, LIFT_VISIBILITY_RANGE)
	# WP-208: the rest of the city: old streets, the new district north of the tower.
	var nb := get_node(^"Surroundings/Neighbours") as T101NeighboursBuilder
	fabric = CityFabric.taipei(nb.reserved_rects + MrtStation.ground_holes().map(func(r: Rect2) -> Rect2: return r.grow(4.0)))
	add_child(fabric)
	fabric.build(player_start())
	nb.generic_solids = fabric.solids
	var basin := BasinCity.new()        # WP-232: the city round it, as the tower's top sees it
	basin.low = [get_node("Surroundings/Backdrop")]
	add_child(basin)
	# WP-072: Songshou MRT station under Xinyi Road; its infected join Xinyi South's population.
	mrt_station = MrtStation.new()
	add_child(mrt_station)
	var xs := find_child("XinyiSouth", true, false) as XinyiSouth
	if xs and xs.population:
		mrt_station.add_zones_to(xs.population)
	# WP-073: Linjiang night market, west of Keelung Road (its infected join the same population).
	night_market = NightMarket.new()
	add_child(night_market)
	if xs and xs.population:
		night_market.add_zones_to(xs.population)
	# WP-074: Xinyi General Hospital, south of Xinyi South.
	hospital = XinyiHospital.new()
	add_child(hospital)
	if xs and xs.population:
		hospital.add_zones_to(xs.population)
	# WP-075: the Anhe lanes in Daan, west of Keelung Road, south of Xinyi Road.
	anhe = AnheLanes.new()
	add_child(anhe)
	if xs and xs.population:
		anhe.add_zones_to(xs.population)
	# WP-076 stage 5: Penglai Biotech's Nangang lab, east of Songren Road.
	lab = NangangLab.new()
	add_child(lab)
	if xs and xs.population:
		lab.add_zones_to(xs.population)
	if outbreak:      # WP-253: what happened at the tower's foot (the streets' walkable ground was made with it standing there)
		var solid := MeshKit.new()
		T101Materials.apply(solid, ["wood_light", "wood_dark", "white_paint", "car_paint_white"])
		SceneGroups.build(self, &"taipei_tower", solid, func(_x: float, _z: float) -> float: return T101SiteLayout.SIDEWALK_HEIGHT)
		solid.build_into(self, "TowerFoot", true, 1)
	streets = StreetNav.place(self)      # WP-250: and between them, the streets
	if streets and xs and xs.population:
		streets.add_zones_to(xs.population)
	if GameMode.is_story():
		# WP-088 stage 2 (D-145): staying for the cure leaves from the Nangang lab, by the bioreactor's panel.
		RouteDeparture.place(self, &"stay", NangangLab.PANEL + Vector3(1.5, 0.0, -2.5))
		# WP-071: Act 1 picks up after the FamiWay prologue (runs from the mission flags).
		var director := Act1Director.new()
		director.name = "Act1Director"
		director.region = self
		add_child(director)
		# WP-076: Act 2 picks up when Act 1 is over.
		var director2 := Act2Director.new()
		director2.name = "Act2Director"
		director2.region = self
		add_child(director2)
		# WP-213: the short scenes between the big ones, and what they leave behind in the building.
		small = SmallScenes.new()
		small.region = self
		add_child(small)
		T101FloorNav.load_cache()   # WP-141: shipped floor navmeshes (no bakes in play)
		floor_population = T101FloorPopulation.new()
		floor_population.name = "FloorPopulation"
		add_child(floor_population)
		floor_loot = T101FloorLoot.new()
		floor_loot.name = "FloorLoot"
		add_child(floor_loot)
	# WP-196 (D-268): the city's ground ends here; a cordon round it, open at the exit roads.
	var gaps := []
	for x in EXITS:
		gaps.append(Rect2(x.pos.x - 21.0, x.pos.z - 21.0, 42.0, 42.0))
	WorldEdge.setup(self, Rect2(-700.0, -700.0, 1400.0, 1400.0), "nesw", [], -40.0, true, gaps)
	# WP-181 (D-252): the outbreak along the roads beyond the tower's 450 m (after the sites, which it keeps clear
	# of; before the shader warm-up, which then compiles its materials).
	if outbreak:
		route_dressing = RouteDressing.build(self, outer_roads(), outer_exclusions(), 181)
	# WP-139: compile every shader now, behind a cover, instead of hitching when a street, shop or tower
	# storey first comes into view. The tower's storeys are built later: their materials are added by hand.
	var tower : Array[Material] = []
	for k in T101Materials.ALL:
		tower.append(T101Materials.get_material(k))
	ShaderWarmup.begin(self, tower).finished.connect(func(n: int): warmed_materials = n)


## WP-181 (D-252): the parts of Taipei's roads (T101SiteLayout.ROADS) that lie wholly beyond the tower's
## dressing radius, as RouteDressing roads. A road crossing the circle gives a piece at each end; a road
## outside it (Keelung Road) is used whole.
static func outer_roads(radius := 450.0) -> Array:
	var out := []
	for name in T101SiteLayout.ROADS:
		var r : Dictionary = T101SiteLayout.ROADS[name]
		var full := T101SiteLayout.road_rect(name)
		var near : float = absf(r.centre) - r.width * 0.5   # the road's edge nearest the tower
		if near >= radius:
			out.append({"rect": full, "y": 0.0, "name": name})
			continue
		var reach := sqrt(radius * radius - near * near)   # beyond this along the road, all of it is outside
		var e := T101SiteLayout.EXTENT
		if reach >= e - 20.0:
			continue
		for side in [-1.0, 1.0]:
			var a : float = reach if side > 0.0 else -e
			var b : float = e if side > 0.0 else -reach
			var rect := Rect2(a, full.position.y, b - a, full.size.y) if r.axis == "x" else Rect2(full.position.x, a, full.size.x, b - a)
			out.append({"rect": rect, "y": 0.0, "name": "%s %s" % [name, "east" if (side > 0.0 and r.axis == "x") else "west" if r.axis == "x" else "south" if side > 0.0 else "north"]})
	return out


## Kept clear: the road exits, each site's way in from the road (the WP-159 corridors' turn-offs) and the
## stores on the street.
static func outer_exclusions() -> Array:
	var out := []
	for e in EXITS:
		out.append(RouteDressing.around(e.pos, 45.0))
	for p in [Vector3(-520.0, 0.0, -10.0), Vector3(-520.0, 0.0, 153.0), Vector3(-540.0, 0.0, 98.0), Vector3(315.0, 0.0, -30.0)]:
		out.append(RouteDressing.around(p, 26.0))   # night market, Anhe's lane, Anhe station exit 2, the lab's street
	return out


## Where the player stands when the region opens.
func player_start() -> Vector3:
	var p := get_node_or_null(^"Player") as Node3D
	return p.global_position if p else Vector3(-18.0, 10.3, 156.0)


func _configure_player(player: PlayerController) -> void:
	super(player)
	var cc := player.get_node_or_null("CameraController") as PlayerCameraController
	if cc:
		# Story mode is first person only (D-021); free roam enables every camera.
		cc.enabled_modes = [PlayerCameraController.CameraMode.FIRST_PERSON]
		cc.set_mode(PlayerCameraController.CameraMode.FIRST_PERSON)
	if GameMode.is_free_roam():
		free_roam = FreeRoamController.new()
		add_child(free_roam)
		free_roam.setup(player)
		var save_button := find_child("SaveButton", true, false) as Button
		if save_button:
			save_button.disabled = true
			save_button.tooltip_text = "Saving is off in free roam"


func _enter_tree() -> void:
	# WP-138: the game's Taipei 101 keeps only its story storeys (the rest is sealed and never built), and
	# after the outbreak nobody strolls round its lobby, mall or observatory. Set on entering the tree: the
	# lifts and the floor streamer (children, ready before this node) read both while they set up.
	T101Spec.playable_only = true
	T101Walkers.enabled = !outbreak
	T101TowerFloor.special_fits[T101Penglai.FLOOR] = T101Penglai.fit      # WP-232: Penglai's offices
	T101Stranded.register()      # KI-092: who was on top when the lifts stopped
	# WP-140: Xinyi South's buildings have their own ground floors; the site leaves its surface out there.
	T101SiteBuilder.cap_holes.clear()
	for b in XinyiSouthBuilder.BUILDINGS.values():
		T101SiteBuilder.cap_holes.append(b["rect"])
	# WP-072: the MRT station's entrance stair goes down through the pavement of Xinyi Road.
	T101SiteBuilder.ground_holes = MrtStation.ground_holes()
	# WP-073: the night market lays its own ground.
	T101SiteBuilder.cap_holes.append(NightMarket.AREA)
	T101SiteBuilder.cap_holes.append(XinyiHospital.SITE)   # WP-074
	T101SiteBuilder.cap_holes.append(AnheLanes.AREA)       # WP-075
	T101SiteBuilder.cap_holes.append(NangangLab.AREA)      # WP-076 stage 5
	T101SiteBuilder.inner_key = "asphalt"   # WP-208: lanes between the houses (CityFabric)
	T101SiteBuilder.inner_paved = CityFabric.taipei_paved()
	T101SiteBuilder.prop_clear.clear()
	for r in NightMarket.CLEAR + AnheLanes.CLEAR + NangangLab.CLEAR:
		T101SiteBuilder.prop_clear.append(r)


func _exit_tree() -> void:
	_set_edge_matching(true)   # WP-190
	# Leave the showcase (or the next region) with the full tower and its people.
	T101Spec.playable_only = false
	T101Walkers.enabled = true
	T101TowerFloor.special_fits.erase(T101Penglai.FLOOR)
	T101Stranded.register(false)
	T101SiteBuilder.cap_holes.clear()
	T101SiteBuilder.ground_holes.clear()
	T101SiteBuilder.prop_clear.clear()
	T101SiteBuilder.inner_key = "concrete"
	T101SiteBuilder.inner_paved.clear()
