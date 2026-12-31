extends Node3D
class_name Household
## WP-054 (D-196): the companions who live at the safehouse, their roles and their food. A child "Household" of the
## SafehouseInterior; the flat's whiteboard is its board ("Household: who does what"), where Zhen gives each one a
## role (HouseholdMenu).
## - **Residents** join through the story ([constant PEOPLE]: Ah-Hui home, Uncle Kao, Maya, Jun alive and home);
##   Captain Chen stays by his boat. Each starts in the role the bible gives them.
## - **Roles** ([constant ROLES]), one person each at most counts:
##   cook (Zhen wakes fed: hunger and thirst +30 after sleeping here), medic (sleep here heals 1.5 times as much and
##   stops bleeding), guard (infected outside the flat do not stop Zhen sleeping), crafter (work at the bench 25%
##   quicker), scavenger (two useful things in the chest each morning), mechanic (the district's vehicles' engines
##   mended 20 a day), informant (the district's stores on the map; a rumour each day).
## - **Food:** each resident eats one thing a day from the fridge or the chest. A day without leaves them hungry;
##   hungry two days running, they cannot work (their role does nothing) until they have eaten.
## The roles, the day count and the hunger are in the global state "household" (saved). Days pass with the world
## hours while the safehouse's region is loaded and with sleep (the time-skip group).

const KEY := "household"
const DAY_HOURS := 24.0
const HUNGRY_DAYS_TO_STOP := 2
const COOK_MEAL := 30.0
const MEDIC_HEAL := 1.5
const CRAFTER_TIME := 0.75
const MECHANIC_PER_DAY := 20.0
const FOODS : Array[StringName] = [&"canned_food", &"instant_noodles", &"bento", &"onigiri", &"tea_egg", &"pudding", &"hot_bento", &"hot_noodles"]
const SCAVENGED : Array[StringName] = [&"bottled_water", &"canned_food", &"instant_noodles", &"bandage", &"cloth_rags", &"duct_tape", &"scrap_wood", &"batteries"]
## id -> [name, the flag that makes them a resident (all must be set), the role they start in]
const PEOPLE := {
	&"hui": ["Ah-Hui", ["a1_hui_home"], &"cook"],
	&"kao": ["Uncle Kao", ["a1_kao"], &"guard"],
	&"maya": ["Maya", ["a2_maya_joined"], &"medic"],
	&"jun": ["Jun", ["a2_jun_alive", "a2_hospital_done"], &"scavenger"],
}
const ROLES : Array[StringName] = [&"none", &"cook", &"medic", &"guard", &"crafter", &"scavenger", &"mechanic", &"informant"]
const ROLE_NAMES := {&"none": "Resting", &"cook": "Cook", &"medic": "Medic", &"guard": "Guard", &"crafter": "Crafter",
	&"scavenger": "Scavenger", &"mechanic": "Mechanic", &"informant": "Informant"}
const ROLE_TEXT := {&"none": "Rests.", &"cook": "Zhen wakes fed after sleeping here.", &"medic": "Sleep here heals more and stops bleeding.",
	&"guard": "Infected outside don't stop Zhen sleeping.", &"crafter": "Work at the bench is quicker.",
	&"scavenger": "Brings two useful things home each morning.", &"mechanic": "Mends the district's vehicles' engines.",
	&"informant": "Marks the district's stores; hears rumours."}
const RUMOURS := ["Uncle Kao heard a truck with Penglai markings on Civic Boulevard before dawn.",
	"Someone saw lights on the 33rd floor of Taipei 101 last night.", "The aunties at the temple in Yonghe are trading rice for diesel again.",
	"A boat came into Tamsui's river mouth and left without anyone getting off.", "The infected avoid the market after rain. Nobody knows why."]

var interior : Node3D          # the SafehouseInterior
var board : StaticBody3D
var menu : CanvasLayer
var _since := 0.0


func _ready() -> void:
	add_to_group(TimeSkip.GROUP)
	board = StaticBody3D.new()
	board.name = "HouseholdBoard"
	board.set_script(load("res://game/world/regions/taipei/t101_prop.gd"))
	board.set("text", "Household: who does what")
	board.set("action", func(_pic): open_menu())
	board.collision_layer = 3
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(2.0, 1.1, 0.08)
	cs.shape = bs
	board.add_child(cs)
	board.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	add_child(board)
	board.position = interior.call("flat_point", 6.0, 5.88, 1.6) if interior else Vector3.ZERO
	# The whiteboard is also the route map, whose box stands in front of this one (the 0150 QA moved it clear of
	# the wall): the household is the map's second action (F), and this box stops catching the ray (WP-195).
	var rm := interior.get_node_or_null(^"RouteMap") if interior else null
	if rm and rm.has_method("add_alt"):
		rm.add_alt("Household: who does what", func(_pic): open_menu())
		board.collision_layer = 0


## A rumour as it is told now: some of them get an answer (WP-216: Mrs. Kuei's cart).
static func rumour_text(r: String) -> String:
	if _mm() and _mm().get_flag("side_tofu_done", false):
		return r.replace("Nobody knows why.", "It's the tofu.")
	return r


## The saved state: {hours, day, roles: {id: role}, hungry: {id: days}}.
static func state() -> Dictionary:
	var st = CogitoSceneManager.get_global(KEY)
	if !(st is Dictionary):
		st = {"hours": 0.0, "day": 0, "roles": {}, "hungry": {}}
		CogitoSceneManager.set_global(KEY, st)
	return st


static func _mm() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null(^"MissionManager")


## The ids of the people living at the safehouse now.
static func residents() -> Array[StringName]:
	var out : Array[StringName] = []
	var mm := _mm()
	if mm == null:
		return out
	for id in PEOPLE:
		var ok := true
		for f in PEOPLE[id][1]:
			ok = ok and bool(mm.get_flag(f, false))
		if ok:
			out.append(id)
	return out


static func role_of(id: StringName) -> StringName:
	return StringName(state().roles.get(String(id), PEOPLE[id][2] if PEOPLE.has(id) else &"none"))


static func set_role(id: StringName, role: StringName) -> void:
	if PEOPLE.has(id) and role in ROLES:
		state().roles[String(id)] = String(role)


## True if [param id] is too hungry to work.
static func too_hungry(id: StringName) -> bool:
	return int(state().hungry.get(String(id), 0)) >= HUNGRY_DAYS_TO_STOP


## True if a resident able to work has [param role].
static func has_role(role: StringName) -> bool:
	if role == &"cook" and _mm() and _mm().get_flag("a2_kitchen_shut", false) and !_mm().get_flag("a2_kitchen_open", false):
		return false   # WP-213: she has shut the kitchen
	for id in residents():
		if role_of(id) == role and !too_hungry(id):
			return true
	return false


## The heal multiplier the household adds for sleep in the flat (the medic).
static func heal_factor() -> float:
	return MEDIC_HEAL if has_role(&"medic") else 1.0


## The crafting time multiplier (the crafter).
static func craft_factor() -> float:
	return CRAFTER_TIME if has_role(&"crafter") else 1.0


#region Days
func _process(delta: float) -> void:
	_since += delta
	if _since < 1.0:
		return
	var step := _since * GameTime.hours_per_second(get_tree()) if GameTime.running(get_tree()) else 0.0
	_since = 0.0
	advance(step)


func on_time_skip(hours: float, _real: float) -> void:
	advance(hours)
	var p := CogitoSceneManager._current_player_node as Node3D
	if p and hours >= 4.0 and SafeZone.is_safe(get_tree(), p.global_position):
		woke(p)


## Moves the household on by [param hours]; each new day, everyone eats and works.
func advance(hours: float) -> void:
	var st := state()
	st.hours = float(st.hours) + hours
	while float(st.hours) >= (int(st.day) + 1) * DAY_HOURS:
		st.day = int(st.day) + 1
		new_day()


## A day: the residents eat (one thing each from the flat's storage) and the ones able to work do.
func new_day() -> void:
	var st := state()
	for id in residents():
		if eat():
			st.hungry[String(id)] = 0
		else:
			st.hungry[String(id)] = int(st.hungry.get(String(id), 0)) + 1
	if has_role(&"scavenger"):
		var rng := RandomNumberGenerator.new()
		rng.seed = int(st.day) * 7919
		for i in 2:
			_store(SCAVENGED[rng.randi() % SCAVENGED.size()])
	if has_role(&"mechanic") and get_tree().current_scene:
		for car in get_tree().current_scene.find_children("*", "DrivableCar", true, false):
			(car as DrivableCar).engine = minf(100.0, (car as DrivableCar).engine + MECHANIC_PER_DAY)
	if has_role(&"informant"):
		var mm := _mm()
		if mm:
			mm.set_flag("map/xinyi_south", true)
		StoryKit.hint(get_tree(), rumour_text(RUMOURS[int(st.day) % RUMOURS.size()]))


## One food item eaten from the flat's storage; false if there was none.
func eat() -> bool:
	for inv in storages():
		for food in FOODS:
			if Crafting.count(food, [inv]) > 0:
				Crafting._take(inv, food, 1)
				return true
	return false


## What the household has to eat (items).
func food_left() -> int:
	var n := 0
	for food in FOODS:
		n += Crafting.count(food, storages())
	return n


func storages() -> Array:
	var wb = interior.get("workbench") if interior else null
	return (wb as Workbench).storage_inventories() if wb else []


func _store(item: StringName) -> void:
	for inv in storages():
		if (inv as InventoryPD).pick_up_slot_data(ItemDatabase.make_slot(item, 1)):
			return


## Zhen wakes in the flat: the cook's breakfast, the medic's dressing.
func woke(p: Node) -> void:
	if has_role(&"cook") and p.has_method("get_attribute"):
		for need in ["hunger", "thirst"]:
			var a = p.get_attribute(need)
			if a:
				a.add(COOK_MEAL)
	if has_role(&"medic"):
		var se := p.get_node_or_null("StatusEffects") as StatusEffects
		if se and se.has(&"bleeding"):
			se.remove(&"bleeding")
#endregion


#region The board
func open_menu() -> void:
	if menu == null:
		menu = HouseholdMenu.new()
		menu.household = self
		add_child(menu)
	menu.open()
#endregion
