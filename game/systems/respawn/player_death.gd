extends Node
class_name PlayerDeath
## Death and respawn of the EFT player (WP-042, D-056). A child of the player next to its Damageable.
## On death: the tree pauses and the DeathScreen offers
## - Load last save: the newest of the active slot and the autosave slot;
## - Return to safehouse: the backpack's contents (not the equipped gear or its quick slots) go into a
##   bag at the death spot (one bag at a time, saved), and the player wakes up in the safehouse with
##   reduced health, hunger and thirst at a minimum, and no status effects (values PROPOSED). Outside Taipei
##   there is no safehouse: he wakes where he came into the region (WP-242, D-310; he used to get up on the
##   spot where he was killed). The story's things (category "quest", but not cash) stay with him: a second
##   death used to take the first bag away with them in it;
## - Main menu.

signal player_died(info: DamageInfo)
signal respawned(bag_items: int)
signal bag_recovered

const SAVE_KEY := "death_bag"
const BAG_SCENE := "res://game/world/objects/containers/bag.tscn"
const BAG_ID := "death_bag"
## PROPOSED design values (WP-042).
const RESPAWN_HEALTH_FRACTION := 0.5
const RESPAWN_NEED_FLOOR := 30.0
## No infected this close to where he wakes outside Taipei.
const CLEAR_ROUND := 25.0

var player : Node
var damageable : Damageable
var screen : DeathScreen
var is_dead := false
var bag : LootContainer
## Saved bag: {"region": String, "pos": [x, y, z], "items": [[id, quantity, charge], ...]} or {}.
var bag_data := {}


func _ready() -> void:
	player = get_parent()
	damageable = Damageable.on(player)
	if damageable:
		damageable.died.connect(_on_died)
	CogitoSceneManager.register_save_provider(self)


func _exit_tree() -> void:
	CogitoSceneManager.unregister_save_provider(self)
	if get_tree().paused and is_dead:
		get_tree().paused = false


func _on_died(info: DamageInfo) -> void:
	if is_dead:
		return
	is_dead = true
	player_died.emit(info)
	if player.has_method("_on_pause_movement"):
		player._on_pause_movement()
	if screen == null:
		screen = DeathScreen.new()
		add_child(screen)
		screen.load_pressed.connect(load_last_save)
		screen.safehouse_pressed.connect(return_to_safehouse)
		screen.menu_pressed.connect(main_menu)
	screen.open(last_save_slot() != "", _safehouse() != null)
	get_tree().paused = true


## The newest existing slot among the active slot and the autosave slot ("" if none).
func last_save_slot() -> String:
	var best := ""
	var best_t := -1
	var es := get_node_or_null(^"/root/EFTSave")
	for slot in [CogitoSceneManager._active_slot, es.autosave_slot if es else ""]:
		if slot == "" or !CogitoSceneManager.slot_exists(slot):
			continue
		var t := FileAccess.get_modified_time(CogitoPlayerState.get_file_path(slot))
		if t > best_t:
			best_t = t
			best = slot
	return best


func load_last_save() -> bool:
	var slot := last_save_slot()
	if slot == "":
		return false
	_close_screen()
	CogitoSceneManager.load_game(slot)
	return true


func main_menu() -> void:
	_close_screen()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))


## Respawn in the safehouse; the backpack's contents go into a bag at the death spot.
func return_to_safehouse() -> int:
	var dropped := _drop_bag()
	var health := player.get_attribute("health") as CogitoAttribute
	health.set_attribute(health.value_max * RESPAWN_HEALTH_FRACTION, health.value_max)
	for n in ["hunger", "thirst"]:
		var a := player.get_attribute(n) as CogitoAttribute
		if a and a.value_current < RESPAWN_NEED_FLOOR:
			a.set_attribute(RESPAWN_NEED_FLOOR, a.value_max)
	var se := player.get_node_or_null(^"StatusEffects") as StatusEffects
	if se:
		se.clear()
	var inf := player.get_node_or_null(^"Infection") as Infection
	if inf:
		inf.on_respawn()
	if damageable:
		damageable.revive()
	if "is_dead" in player:
		player.is_dead = false
	var sh := _safehouse()
	var fell := (player as Node3D).global_position
	var way_in : Node3D = null if sh else _way_in(fell)
	var wake : Vector3 = sh.START if sh else (way_in.global_position if way_in else fell)
	var car = player.get_meta(&"in_vehicle") if player.has_meta(&"in_vehicle") else null
	if car is DrivableCar:
		(car as DrivableCar).let_out(wake)
	if sh or way_in:
		(player as Node3D).global_position = wake
		if way_in:
			(player as Node3D).global_rotation.y = way_in.global_rotation.y
			var pop := PopulationManager.find(get_tree())
			if pop:
				pop.clear_round(wake, CLEAR_ROUND)
		if "velocity" in player:
			player.velocity = Vector3.ZERO
	_close_screen()
	if player.has_method("_on_resume_movement"):
		player._on_resume_movement()
	var where := "You made it back to the safehouse." if sh else "You made it back to where you came in."
	_hint(where + (" Your bag is where you fell." if dropped > 0 else ""))
	respawned.emit(dropped)
	return dropped


func _close_screen() -> void:
	is_dead = false
	if screen:
		screen.visible = false
	get_tree().paused = false


func _safehouse() -> SafehouseInterior:
	var xs := get_tree().current_scene.find_child("XinyiSouth", true, false) if get_tree().current_scene else null
	return xs.safehouse if xs and "safehouse" in xs else null


## Where he wakes in a region without a safehouse: the nearest place one comes in by that is not where he fell; the farthest if all are near.
func _way_in(fell: Vector3) -> Node3D:
	var all = get_tree().current_scene.get("connectors") if get_tree().current_scene else null
	var best : Node3D = null
	var best_d := INF
	for c in all if all is Array else []:
		if !is_instance_valid(c):
			continue
		var d := (c as Node3D).global_position.distance_to(fell)
		if d < CLEAR_ROUND:
			d = 100000.0 - d
		if d < best_d:
			best_d = d
			best = c
	return best


## The story's things: never left behind in a bag.
static func stays_with_him(id: StringName) -> bool:
	var d := EFTItemData.of(ItemDatabase.get_item(id))
	return d != null and d.category == &"quest" and !d.tags.has(&"cash")


func _hint(text: String) -> void:
	var pic = player.get("player_interaction_component")
	if pic:
		pic.send_hint(null, text)


#region Bag
## Moves every backpack stack into a new bag at the player's position (replacing an older bag).
func _drop_bag() -> int:
	var inv = player.get("inventory_data")
	if inv == null:
		return 0
	var items := []
	for i in inv.inventory_slots.size():
		var s : InventorySlotPD = inv.inventory_slots[i]
		if s == null or EFTItemData.of(s.inventory_item) == null:
			continue
		if stays_with_him(EFTItemData.of(s.inventory_item).id):
			continue
		var charge = s.inventory_item.charge_current if "charge_current" in s.inventory_item else null
		items.append([String(EFTItemData.of(s.inventory_item).id), s.quantity, charge])
		inv.inventory_slots[i] = null
	# The story's things in an older bag (a save from before WP-242), which this one replaces.
	if !items.is_empty():
		for it in bag_data.get("items", []):
			if stays_with_him(StringName(it[0])):
				var slot := ItemDatabase.make_slot(StringName(it[0]), int(it[1]))
				if slot and !(inv as EFTInventoryPD).force_pick_up_slot_data(slot):
					items.append(it)
	inv.inventory_updated.emit(inv)
	if items.is_empty():
		return 0
	var pos := (player as Node3D).global_position
	bag_data = {"region": _region_name(), "pos": [pos.x, pos.y - 0.9, pos.z], "items": items}
	_spawn_bag()
	var n := 0
	for it in items:
		n += int(it[1])
	return n


func _region_name() -> String:
	var n : Node = player
	while n.get_parent() and n.get_parent() != get_tree().root:
		n = n.get_parent()
	return String(n.name)


func _spawn_bag() -> void:
	if is_instance_valid(bag):
		bag.queue_free()
	bag = null
	if bag_data.is_empty() or bag_data.get("region", "") != _region_name():
		return
	var items : Array = bag_data.items
	var c := (load(BAG_SCENE) as PackedScene).instantiate() as LootContainer
	c.container_id = BAG_ID
	c.loot_table = null
	c.slots = maxi(items.size(), 4)
	c.inventory_name = "Your Bag"
	c.name = "DeathBag"
	(player.get_parent() as Node).add_child(c)
	c.remove_from_group("save_object_state")   # saved by this provider, not the scene state
	c.remove_from_group("loot_container")
	c.searched = true
	c._update_text()
	c.global_position = Vector3(float(bag_data.pos[0]), float(bag_data.pos[1]), float(bag_data.pos[2]))
	for it in items:
		var slot := ItemDatabase.make_slot(StringName(it[0]), int(it[1]))
		if slot == null:
			continue
		if it[2] != null and "charge_current" in slot.inventory_item:
			slot.inventory_item.charge_current = float(it[2])
		c.inventory_data.pick_up_slot_data(slot)
	c.inventory_data.inventory_updated.connect(_on_bag_changed)
	bag = c


func _on_bag_changed(inv) -> void:
	var left := []
	for s in inv.inventory_slots:
		if s and EFTItemData.of(s.inventory_item):
			left.append([String(EFTItemData.of(s.inventory_item).id), s.quantity, s.inventory_item.charge_current if "charge_current" in s.inventory_item else null])
	if left.is_empty():
		bag_data = {}
		if is_instance_valid(bag):
			bag.queue_free.call_deferred()
		bag = null
		bag_recovered.emit()
		_hint("You got your things back.")
	else:
		bag_data.items = left
#endregion


#region Save provider
func get_save_key() -> String:
	return SAVE_KEY


func get_save_data() -> Variant:
	return bag_data.duplicate(true)


func apply_save_data(data: Variant) -> void:
	bag_data = data.duplicate(true) if typeof(data) == TYPE_DICTIONARY else {}
	_spawn_bag.call_deferred()


func reset_save_data() -> void:
	apply_save_data({})
#endregion
