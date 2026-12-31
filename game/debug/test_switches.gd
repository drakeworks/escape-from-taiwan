class_name TestSwitches
extends Node
## WP-233: what the test menu can switch on and off while playing, and what it gives. A child of DevTools; does nothing until something is on, then puts it in place again
## [constant EVERY] seconds (a region change, a load and a respawn make a new player and new infected).
## Kept for this run of the game only; [method all_off] ends it (the title does it).

signal changed

const EVERY := 0.25
## name -> [what it is called, what it does]
const NAMES := {
	"god": ["Nothing hurts Zhen", "Bites, falls and bullets do nothing."],
	"needs": ["No hunger, thirst or tiredness", "They stand still while this is on."],
	"ammo": ["Ammunition and serum never run out", "The gun stays loaded. Powers cost nothing."],
	"unseen": ["They do not notice Zhen", "He can walk up to them. Those after him already give up."],
	"frozen": ["They stand still", "Every one of them, where it is."],
	"no_new": ["No new ones come", "The streets do not fill up again."],
	"noclip": ["Fly through walls", "W A S D, jump for up, crouch for down, sprint for fast."],
	"no_hud": ["Hide the display", "For pictures. The menu key brings the menu back as always."],
	"numbers": ["Show the numbers", "Frames a second, position, what is drawn."],
}

var on := {}
var _t := 0.0
var _hidden : Array[CanvasItem] = []


func _ready() -> void:
	name = "Switches"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)


func is_on(what: String) -> bool:
	match what:
		"god":
			return Damageable.god_mode
		"noclip":
			return DevTools.noclip
		"numbers":
			return DevTools.is_overlay_open()
	return bool(on.get(what, false))


func set_on(what: String, yes: bool) -> void:
	match what:
		"god":
			Damageable.god_mode = yes
		"noclip":
			if DevTools.noclip != yes:
				DevTools.run("noclip")
		"numbers":
			DevTools.show_overlay(yes)
		_:
			on[what] = yes
			_put(what, yes)
	set_process(on.values().any(func(v: bool) -> bool: return v))
	changed.emit()


func all_off() -> void:
	for w : String in NAMES:
		if is_on(w):
			set_on(w, false)
	Engine.time_scale = 1.0


func _process(delta: float) -> void:
	_t -= delta
	if on.get("ammo", false):
		_feed()
	if _t > 0.0:
		return
	_t = EVERY
	for w : String in on:
		if on[w]:
			_put(w, true)


func _player() -> Node:
	return get_tree().get_first_node_in_group(&"Player")


func _put(what: String, yes: bool) -> void:
	var p := _player()
	match what:
		"needs":
			if p:
				for n in p.find_children("*", "", true, false):
					if n is SurvivalNeeds or n is Fatigue:
						n.set("enabled", !yes)
		"unseen":
			Perception.blind = yes
			if yes:
				for inf in _infected():
					if inf.perception.state != Perception.Alert.CALM or inf.perception.awareness > 0.0:
						inf.perception.reset()
		"frozen":
			for inf in _infected():
				if yes and inf.process_mode != Node.PROCESS_MODE_DISABLED:
					inf.process_mode = Node.PROCESS_MODE_DISABLED
					inf.set_meta(&"stopped", true)
				elif !yes and inf.has_meta(&"stopped"):
					inf.remove_meta(&"stopped")
					inf.process_mode = Node.PROCESS_MODE_DISABLED if inf.lod == Infected.Lod.FROZEN else Node.PROCESS_MODE_INHERIT
		"no_new":
			var pop := PopulationManager.find(get_tree())
			if pop and (yes or on.has("no_new")):
				pop.auto_spawn = !yes and PopulationManager.default_auto_spawn
		"no_hud":
			_hide(yes)


func _infected() -> Array:
	return EntityRegistry.get_entities(&"infected").filter(func(i): return is_instance_valid(i) and i is Infected and !i.is_dead)


## Everything the display is made of: the player's own and the pages over it, not the menus.
func _hide(yes: bool) -> void:
	if !yes:
		for c in _hidden:
			if is_instance_valid(c):
				c.visible = true
		_hidden.clear()
		return
	var scene := get_tree().current_scene
	if scene == null or get_tree().paused:
		return
	for c in scene.find_children("Player_HUD", "CanvasItem", true, false) + scene.find_children("MissionTracker", "CanvasItem", true, false):
		if (c as CanvasItem).visible:
			(c as CanvasItem).visible = false
			_hidden.append(c)


## The gun in his hands stays loaded, the serum full.
func _feed() -> void:
	var p := _player()
	if p == null:
		return
	var pic = p.get("player_interaction_component")
	var item = pic.get("equipped_wieldable_item") if pic else null
	if item and "charge_current" in item and "charge_max" in item and float(item.charge_current) < float(item.charge_max):
		item.charge_current = item.charge_max
	var pc := caster()
	if pc and pc.serum() and pc.serum().value_current < pc.serum().value_max:
		pc.serum().set_attribute(pc.serum().value_max, pc.serum().value_max)


func caster() -> PowerCaster:
	var p := _player()
	if p == null:
		return null
	var c := p.find_children("*", "PowerCaster", true, false)
	return c[0] if !c.is_empty() else null


func infection() -> Infection:
	var p := _player()
	if p == null:
		return null
	var c := p.find_children("*", "Infection", true, false)
	return c[0] if !c.is_empty() else null


## Everything he has a measure of, full; nothing in his blood but what the story put there.
func heal() -> String:
	var p := _player()
	if p == null:
		return "error: no player"
	for a in p.find_children("*", "CogitoAttribute", true, false):
		(a as CogitoAttribute).set_attribute((a as CogitoAttribute).value_max, (a as CogitoAttribute).value_max)
	return "full health, fed, rested"


func all_powers() -> String:
	var c := caster()
	if c == null:
		return "error: no player"
	var n := 0
	for id in c.power_ids():
		if !c.is_unlocked(id):
			c.unlock(id)
			n += 1
	return "all %d powers (%d new)" % [c.power_ids().size(), n]


func set_infection(value: float) -> String:
	var i := infection()
	if i == null:
		return "error: no player"
	if value > i.exposure:
		i.add_exposure(value - i.exposure)
	else:
		i.reduce_exposure(i.exposure - value)
	return "infection %d of 100 (%s)" % [roundi(i.exposure), i.stage_name()]
