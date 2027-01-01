class_name Travel
extends Node
## WP-063: the journey between regions (D-128). Travel.offer(exit) asks (the dialogue box); a journey fades
## out, works out the time (on foot or by car) and what happened on the way, moves the clock and the
## player's needs on (TimeSkip), shows a card, then RegionManager.travel_to() the destination, which
## carries the clock into the new region.
## - Risk: the exit's risk, x1.5 at night (19:00-05:30), x0.5 by car. Events: infected on the road (on
##   foot: 10-25 damage, never below 10 health; by car: none, you drive through), a detour (+1 hour).
## - By car, the car goes too (WP-065 stage 2, D-159: Vehicles): it is parked beside Zhen on arrival.

const NIGHT_FROM := 19.0
const NIGHT_TO := 5.5
const DETOUR_HOURS := 1.0
## Tests: a fixed seed makes the roll repeatable; -1 is random.
static var roll_seed := -1
## Tests force an event ("quiet", "infected", "detour"); empty: rolled.
static var force_event := ""
static var current : Travel
## The last journey: {from, to, connector, by_car, hours, event, damage}.
static var last_journey := {}
## The last refusal shown (locked, no vehicle, no such region), for tests.
static var last_refusal := ""

var exit : TravelExit
var box : DialogueBox


## Asks the player in [param e]'s box whether to go; refuses with a hint if the road is closed.
static func offer(e: TravelExit) -> void:
	var tree := e.get_tree()
	var p := e.occupant()
	var car = (p.get_meta(&"in_vehicle") if p.has_meta(&"in_vehicle") else null) if p else null
	var why := ""
	if !e.destination_exists():
		why = e.locked_text if e.locked_text != "" else "This road is closed."
	elif e.is_story_locked():
		why = e.locked_text if e.locked_text != "" else "Not yet."
	elif e.requires_vehicle and car == null:
		why = "%s: too far on foot. You need a vehicle for this road." % e.route_title
	elif car is DrivableCar and (car as DrivableCar).fuel < (car as DrivableCar).journey_fuel(e.hours_by_car):
		# WP-058 (D-160): the journey burns fuel by its hours.
		why = "%s: not enough fuel. The road takes about %d L; the tank has %d L." % [e.route_title, ceili((car as DrivableCar).journey_fuel(e.hours_by_car)), floori((car as DrivableCar).fuel)]
	if why != "":
		last_refusal = why
		StoryKit.hint(tree, why)
		return
	var t := Travel.new()
	t.name = "Travel"
	t.exit = e
	tree.root.add_child(t)
	current = t
	t._ask(car != null)


## Hours and the chance of an event for a journey on [param e] (by car or not) starting at [param hour].
static func plan(e: TravelExit, by_car: bool, hour: float) -> Dictionary:
	var hours := e.hours_by_car if by_car else e.hours_on_foot
	var night := hour >= NIGHT_FROM or hour < NIGHT_TO
	var chance := e.risk * (1.5 if night else 1.0) * (0.5 if by_car else 1.0)
	return {"hours": hours, "night": night, "chance": clampf(chance, 0.0, 0.95)}


static func risk_words(chance: float) -> String:
	if chance < 0.15:
		return "The road looks quiet."
	if chance < 0.35:
		return "Some risk on the way."
	return "A dangerous road."


func _hour() -> float:
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	return float(env.get("time_of_day")) if env else 12.0


func _ask(by_car: bool) -> void:
	var def_to := RegionManager.get_definition(exit.destination)
	var pl := plan(exit, by_car, _hour())
	var d := DialogueDefinition.new()
	d.id = &"travel_offer"
	d.speaker = exit.route_title
	var n := DialogueNode.new()
	n.id = &"start"
	var how := "about %s by car" % _h(pl.hours) if by_car else "about %s on foot (%s by car)" % [_h(pl.hours), _h(exit.hours_by_car)]
	var danger := " Danger there: %s." % RegionThreat.word(RegionManager.threat_of(exit.destination))   # WP-068
	n.text = "To %s: %s. %s%s%s" % [def_to.title, how, risk_words(pl.chance), danger, " It is dark: the infected are out." if pl.night else ""]
	for c in [["go", "Go" + (" (drive)" if by_car else "")], ["stay", "Not yet"]]:
		var ch := DialogueChoice.new()
		ch.text = c[1]
		ch.next = StringName(c[0])
		n.choices.append(ch)
		var e := DialogueNode.new()
		e.id = StringName(c[0])
		d.nodes.append(e)
	d.nodes.append(n)
	box = DialogueBox.open(d, self, null)
	var picked := [""]
	box.dialogue.node_entered.connect(func(x: DialogueNode):
		if x.id != &"start":
			picked[0] = String(x.id)
			box.dialogue.end.call_deferred())
	await box.closed
	box = null
	if picked[0] == "go":
		await _journey(by_car)
	else:
		_finish()


func _journey(by_car: bool) -> void:
	var tree := get_tree()
	var p := tree.get_first_node_in_group(&"Player") as Node3D
	var car = (p.get_meta(&"in_vehicle") if p.has_meta(&"in_vehicle") else null) if p else null
	if car and car.has_method("exit"):
		car.exit()
	if car is DrivableCar and by_car:
		(car as DrivableCar).fuel = maxf(0.0, (car as DrivableCar).fuel - (car as DrivableCar).journey_fuel(exit.hours_by_car))
		Vehicles.depart(car, exit.destination, exit.arrival_connector)
	var from := RegionManager.current_id
	var pl := plan(exit, by_car, _hour())
	var rng := RandomNumberGenerator.new()
	if roll_seed >= 0:
		rng.seed = roll_seed
	else:
		rng.randomize()
	var event := force_event
	if event == "":
		event = "quiet"
		if rng.randf() < pl.chance:
			event = "infected" if rng.randf() < 0.6 else "detour"
	var hours : float = pl.hours + (DETOUR_HOURS if event == "detour" else 0.0)
	var damage := 0.0
	var text := "The road is empty. You keep moving and do not look back."
	match event:
		"infected":
			if by_car:
				text = "Infected on the road. You drive through them and do not stop."
			else:
				damage = rng.randf_range(10.0, 25.0)
				var dmg = p.get("damageable") if p else null
				if dmg and dmg.health:
					damage = minf(damage, maxf(0.0, dmg.health.value_current - 10.0))
				if damage > 0.0:
					p.decrease_attribute("health", damage)
				text = "Infected on the road. You get past them, not cleanly."
		"detour":
			text = "A pile-up blocks the way. The detour costs you an hour."
	var cover := StoryKit.overlay(tree, Color(0, 0, 0, 0), "TravelOverlay")
	if p:
		p.set_meta(Damageable.TRAVELLING, true)
	await StoryKit.fade(cover, Color(0, 0, 0, 1), 1.0)
	TimeSkip.skip(tree, hours)
	var def_to := RegionManager.get_definition(exit.destination)
	var card := StoryKit.card(tree, "To " + def_to.title, text)
	last_journey = {"from": from, "to": exit.destination, "connector": exit.arrival_connector, "by_car": by_car,
		"hours": hours, "event": event, "damage": damage, "arrive_hour": fmod(_hour(), 24.0)}
	await tree.create_timer(2.5).timeout
	if is_instance_valid(card):
		card.queue_free()
	RegionManager.travel_to(exit.destination, exit.arrival_connector)
	_finish()


func _finish() -> void:
	if current == self:
		current = null
	queue_free()


static func _h(hours: float) -> String:
	if hours < 1.0:
		return "%d minutes" % roundi(hours * 60.0)
	if is_equal_approx(hours, 1.0):
		return "an hour"
	return "%s hours" % (str(hours) if hours != floorf(hours) else str(int(hours)))
