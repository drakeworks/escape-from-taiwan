extends Node3D
class_name SafehouseUpgrades
## WP-046 (D-193): four upgrades Zhen builds in the safehouse flat from materials he carries, each at its own spot:
## a build site (a taped outline and a few materials) that becomes the finished piece.
## - **Rain collector** (the balcony): while it rains, water collects: one bottle per [constant RAIN_HOURS_PER_BOTTLE]
##   hours of full rain, up to [constant MAX_WAITING] waiting to be taken from it.
## - **Generator and lights** (the balcony): the flat's lights are bright at night, and sleep in a lit flat heals
##   [constant LIT_HEAL] times as much.
## - **Barricades** (the hall): boards over the door and windows: infected outside the flat no longer stop Zhen
##   sleeping (the bed asks [method barricaded]).
## - **Medical station** (the living room): "Treat wounds" stops bleeding and restores [constant TREAT_HEALTH] health,
##   once every [constant TREAT_GAP_HOURS] in-game hours.
## Built is a MissionManager flag "upgrade/<id>"; the water collected and the last treatment are in the global state
## "safehouse_upgrades" (both saved).

const KEY := "safehouse_upgrades"
const RAIN_HOURS_PER_BOTTLE := 3.0
const MAX_WAITING := 4
const LIT_HEAL := 1.5
const TREAT_HEALTH := 25.0
const TREAT_GAP_HOURS := 12.0
const LOOKS := {&"rain_collector": "up_rain", &"generator": "up_generator", &"barricades": "up_boards", &"medical_station": "up_medical"}
const UPGRADES := {
	&"rain_collector": {"title": "Rain collector", "at": Vector3(13.45, 0.7, 0.0),
		"needs": {&"wood_planks": 2, &"duct_tape": 1, &"cloth_rags": 2},
		"done": "Planks, a tarp of rags and tape, a bucket under the spout: rain becomes water."},
	&"generator": {"title": "Generator and lights", "at": Vector3(11.75, 0.7, 0.0),
		"needs": {&"car_parts": 1, &"butane_canister": 2, &"batteries": 2},
		"done": "A scooter engine on a butane feed, wired to the flat's lights. Light, at last, and a hum."},
	&"barricades": {"title": "Barricades", "at": Vector3(2.55, 0.5, 0.0),
		"needs": {&"wood_planks": 3, &"scrap_wood": 2, &"duct_tape": 1},
		"done": "Boards across the door frame and the lower windows. Whatever is outside stays outside."},
	&"medical_station": {"title": "Medical station", "at": Vector3(3.75, 3.35, 0.0),
		"needs": {&"cloth_rags": 3, &"glass_bottle": 2, &"kaoliang": 1},
		"done": "Clean rags, boiled bottles, kaoliang to wash wounds: somewhere to patch up properly."},
}

var interior : Node3D          # the SafehouseInterior (flat_point)
var sites := {}                # id -> the StaticBody3D at its spot
var _since := 0.0


func _ready() -> void:
	add_to_group(TimeSkip.GROUP)   # sleep moves the rain collector on too
	for id in UPGRADES:
		sites[id] = _site(id)
	_apply()


## The saved state: {rain_hours, waiting, treated_at}.
static func state() -> Dictionary:
	var st = CogitoSceneManager.get_global(KEY)
	if !(st is Dictionary):
		st = {"rain_hours": 0.0, "waiting": 0, "treated_at": -1000.0, "hours": 0.0}
		CogitoSceneManager.set_global(KEY, st)
	return st


static func _mm() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node_or_null(^"MissionManager")


static func is_built(id: StringName) -> bool:
	var mm := _mm()
	return mm != null and bool(mm.get_flag("upgrade/" + String(id), false))


## True when the barricades are up (the bed lets Zhen sleep with infected outside the flat).
static func barricaded() -> bool:
	return is_built(&"barricades")


## True when Uncle Chiu has mended the windows (WP-215): nothing comes in through them, and the flat is heard half as far.
static func screened() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var m := tree.root.get_node_or_null(^"MissionManager") if tree else null
	return m != null and bool(m.get_flag("side_screens_done", false))


## The heal multiplier for sleep in the flat (the generator's light).
static func heal_factor() -> float:
	return LIT_HEAL if is_built(&"generator") else 1.0


#region Building
## Where materials come from: Zhen's pockets first, then the flat's storage (the chest and the fridge), as at the
## workbench (WP-045).
func sources(inv: InventoryPD) -> Array:
	var out : Array = [inv]
	if interior and interior.get("workbench"):
		out += (interior.get("workbench") as Workbench).storage_inventories()
	return out


## What is missing for [param id]: {item_id: count}; empty when it can be built.
func missing(id: StringName, inv: InventoryPD) -> Dictionary:
	var out := {}
	var needs : Dictionary = UPGRADES[id].needs
	var src := sources(inv)
	for item in needs:
		var short := int(needs[item]) - Crafting.count(item, src)
		if short > 0:
			out[item] = short
	return out


## Builds [param id] with what Zhen has; returns "" or why not.
func build(id: StringName, inv: InventoryPD) -> String:
	if is_built(id):
		return "Already built."
	var lack := missing(id, inv)
	if !lack.is_empty():
		var parts := []
		for item in lack:
			parts.append("%d %s" % [lack[item], _name(item)])
		return "%s needs %s more." % [UPGRADES[id].title, ", ".join(parts)]
	var needs : Dictionary = UPGRADES[id].needs
	for item in needs:
		var need := int(needs[item])
		for src in sources(inv):
			need -= Crafting._take(src, item, need)
			if need <= 0:
				break
	_mm().set_flag("upgrade/" + String(id), true)
	NoiseSystem.emit_noise(global_position, 12.0, 0.5, NoiseEvent.Type.IMPACT, self)   # hammering
	_apply()
	return ""


## The item's name as the inventory shows it (WP-187: "AA Batteries ×2", not "2 aa batteries").
static func _display_name(item: StringName) -> String:
	var it := ItemDatabase.get_item(item)
	return String(it.name) if it and it.get("name") else String(item).replace("_", " ").capitalize()


static func _name(item: StringName) -> String:
	var it := ItemDatabase.get_item(item)
	return String(it.name).to_lower() if it and it.get("name") else String(item).replace("_", " ")
#endregion


#region Effects
func _process(delta: float) -> void:
	_since += delta
	if _since < 1.0:
		return
	var step := _since * GameTime.hours_per_second(get_tree()) if GameTime.running(get_tree()) else 0.0
	_since = 0.0
	advance(step)


func on_time_skip(hours: float, _real_seconds: float) -> void:
	advance(hours)


## Moves the upgrades on by [param hours] of world time (the rain collector fills while it rains).
func advance(hours: float) -> void:
	var st := state()
	st.hours = float(st.get("hours", 0.0)) + hours
	if is_built(&"rain_collector"):
		var w := Weather.find(get_tree())
		var rain := w.rain if w else 0.0
		st.rain_hours = float(st.rain_hours) + rain * hours
		while float(st.rain_hours) >= RAIN_HOURS_PER_BOTTLE and int(st.waiting) < MAX_WAITING:
			st.rain_hours = float(st.rain_hours) - RAIN_HOURS_PER_BOTTLE
			st.waiting = int(st.waiting) + 1
		if int(st.waiting) >= MAX_WAITING:
			st.rain_hours = minf(float(st.rain_hours), RAIN_HOURS_PER_BOTTLE)
	_texts()


## Takes the collected water into [param inv]; returns how many bottles.
func take_water(inv: InventoryPD) -> int:
	var st := state()
	var n := 0
	for i in int(st.waiting):
		if inv.pick_up_slot_data(ItemDatabase.make_slot(&"bottled_water", 1)):
			n += 1
	st.waiting = int(st.waiting) - n
	_texts()
	return n


## Treats Zhen's wounds at the medical station; returns "" or why not.
func treat(player: Node) -> String:
	var st := state()
	var since := float(st.get("hours", 0.0)) - float(st.treated_at)
	if since < TREAT_GAP_HOURS:
		return "The station needs restocking: boil the bottles, wash the rags. (%d hours)" % ceili(TREAT_GAP_HOURS - since)
	st.treated_at = float(st.get("hours", 0.0))
	var se = player.get_node_or_null("StatusEffects")
	if se and se.has(&"bleeding"):
		se.remove(&"bleeding")
	var hp = player.get_attribute("health") if player.has_method("get_attribute") else null
	if hp:
		hp.add(TREAT_HEALTH)
	_texts()
	return ""


## Lights and pieces as built.
func _apply() -> void:
	if interior and is_built(&"generator"):
		for l in interior.get("lanterns"):
			(l as OmniLight3D).light_energy = 2.2
			(l as OmniLight3D).light_color = Color(1.0, 0.93, 0.8)
			(l as OmniLight3D).omni_range = 8.0
	for id in sites:
		_dress(id)
	_texts()


func _texts() -> void:
	for id in sites:
		var b : StaticBody3D = sites[id]
		var t := ""
		if !is_built(id):
			var parts := []
			for item in UPGRADES[id].needs:
				parts.append("%s ×%d" % [_display_name(item), UPGRADES[id].needs[item]])
			t = "Build: %s (%s)" % [UPGRADES[id].title, ", ".join(parts)]
		elif id == &"rain_collector":
			t = "Take water (%d)" % int(state().waiting) if int(state().waiting) > 0 else "Rain collector: empty"
		elif id == &"medical_station":
			t = "Treat wounds"
		else:
			t = UPGRADES[id].title
		b.set("text", t)
		b.set("interaction_text", t)
		b.emit_signal(&"object_state_updated", t)
#endregion


#region The spots
func _site(id: StringName) -> StaticBody3D:
	var u : Vector3 = UPGRADES[id].at
	var b := StaticBody3D.new()
	b.name = "Upgrade_" + String(id)
	b.set_script(load("res://game/world/regions/taipei/t101_prop.gd"))
	b.set("action", func(pic): _use(id, pic))
	b.collision_layer = 3
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.9, 0.5, 0.7)
	cs.shape = bs
	cs.position.y = 0.25
	b.add_child(cs)
	b.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	add_child(b)
	b.position = interior.call("flat_point", u.x, u.y, u.z) if interior else u
	return b


func _use(id: StringName, pic) -> void:
	var p := CogitoSceneManager._current_player_node
	var inv : InventoryPD = p.get("inventory_data") if p else null
	var msg := ""
	if !is_built(id):
		msg = build(id, inv)
		if msg == "":
			msg = "Built: %s. %s" % [UPGRADES[id].title, UPGRADES[id].done]
	elif id == &"rain_collector":
		var n := take_water(inv)
		msg = "You take %d bottle%s of rainwater." % [n, "" if n == 1 else "s"] if n > 0 else "Nothing yet. It fills when it rains."
	elif id == &"medical_station":
		msg = treat(p)
		if msg == "":
			msg = "You wash the wounds with kaoliang and bind them properly."
	else:
		msg = UPGRADES[id].done
	if pic:
		pic.send_hint(null, msg)


## The site's look: a taped outline with a few materials, or the finished piece.
func _dress(id: StringName) -> void:
	var b : StaticBody3D = sites[id]
	var old := b.get_node_or_null("Look")
	if old:
		b.remove_child(old)
		old.queue_free()
	var mi := StreetKit.single(LOOKS[id] if is_built(id) else "up_site", Color.WHITE, -0.25)   # WP-204: tools/assets/street/modules_home.py
	mi.name = "Look"
	b.add_child(mi)
#endregion
