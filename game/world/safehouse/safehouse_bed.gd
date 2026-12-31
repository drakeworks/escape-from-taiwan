class_name SafehouseBed
extends StaticBody3D
## Safehouse bed (WP-035, WP-044): F rests and saves the game (the active save slot; off in free roam,
## D-024). E opens the sleep menu: sleep until morning / evening or nap; time skips (TimeSkip), rest and
## some health come back, the game autosaves. No sleep with infected close by, while bleeding, or with
## the flat door unbolted (numbers and rules PROPOSED, D-070).

signal rested(saved: bool)
signal slept(hours: float)
## Read by COGITO's BasicInteraction for the prompt text.
signal object_state_updated(interaction_text: String)

## Empty = the active slot.
@export var save_slot := ""
var interaction_text := "Rest (save game)"
var alt_text := "Sleep"
## The flat door (set by SafehouseInterior): sleep needs it bolted.
var door : Node3D
var menu : SleepMenu
const INFECTED_SAFE_DISTANCE := 20.0
## Health back per hour of sleep, as a fraction of the maximum (not while starving or parched).
const HEAL_PER_HOUR := 0.04
var interaction_nodes : Array[Node] = []


func _ready() -> void:
	add_to_group("interactable")
	add_to_group("safehouse_bed")
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	var alt := AltInteraction.new()
	alt.name = "SleepInteraction"
	add_child(alt)
	interaction_nodes.append(alt)
	object_state_updated.emit(interaction_text)


func can_save() -> bool:
	return !GameMode.is_free_roam() and CogitoSceneManager.saving_enabled


func interact(player_interaction_component) -> void:
	var ok := can_save()
	if ok:
		if save_slot != "":
			CogitoSceneManager.save_game(save_slot)
		else:
			CogitoSceneManager.save_game()
	if player_interaction_component:
		player_interaction_component.send_hint(null, "Game saved." if ok else "Saving is off in free roam.")
	rested.emit(ok)


#region Sleep (WP-044)
func interact_alt(pic) -> void:
	if menu == null:
		menu = SleepMenu.new()
		menu.bed = self
		add_child(menu)
	menu.open(pic)


func clock() -> float:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return float(env.time_of_day) if env else 12.0


## "" if the player may sleep now, else the reason.
func sleep_refusal() -> String:
	if GameMode.is_free_roam():
		return "No sleeping in free roam."
	if SideRoach.keeps_awake(get_tree()):
		return "Not until somebody finds it."
	if door and door.get("is_locked") == false:
		return "Bolt the door first."
	for inf in EntityRegistry.get_entities(&"infected"):
		if inf is Node3D and !inf.get("is_dead") and (inf as Node3D).global_position.distance_to(global_position) < INFECTED_SAFE_DISTANCE:
			# WP-046: behind the barricades only infected inside the flat keep Zhen awake.
			if (SafehouseUpgrades.barricaded() or SafehouseUpgrades.screened() or Household.has_role(&"guard")) and !SafeZone.is_safe(get_tree(), (inf as Node3D).global_position):   # WP-054: a guard
				continue
			return "You can't sleep with infected this close."
	var p := CogitoSceneManager._current_player_node
	var se = p.get_node_or_null("StatusEffects") if p else null
	if se and se.has(&"bleeding"):
		return "You are bleeding. Treat it first."
	return ""


## Sleeps [param hours]: time skips for every system, rest and health come back, autosave.
## Returns {ok, reason, hours, saved}.
func sleep(hours: float, pic = null) -> Dictionary:
	var why := sleep_refusal()
	if why != "":
		return {"ok": false, "reason": why, "hours": 0.0, "saved": false}
	var p := CogitoSceneManager._current_player_node
	TimeSkip.skip(get_tree(), hours)
	if p and p.has_method("get_attribute"):
		var hp := p.get_attribute("health") as CogitoAttribute
		var hunger := p.get_attribute("hunger") as CogitoAttribute
		var thirst := p.get_attribute("thirst") as CogitoAttribute
		var fed : bool = (hunger == null or hunger.value_current > 0.0) and (thirst == null or thirst.value_current > 0.0)
		if hp and fed:
			hp.add(hp.value_max * HEAL_PER_HOUR * hours * SafehouseUpgrades.heal_factor() * Household.heal_factor())   # WP-054: a medic   # WP-046: a lit flat heals more
	var saved := can_save()
	if saved:
		if save_slot != "":
			CogitoSceneManager.save_game(save_slot)
		else:
			CogitoSceneManager.save_game()
	if pic:
		pic.send_hint(null, "You slept %d hours. It is %s.%s" % [roundi(hours), TimeSkip.clock_text(clock()), " Game saved." if saved else ""])
	slept.emit(hours)
	return {"ok": true, "reason": "", "hours": hours, "saved": saved}
#endregion
