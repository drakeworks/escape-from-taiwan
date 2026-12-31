extends "res://tools/qa/test_case.gd"
## KI-014 (D-246): Taipei 101's lifts and the damper's wind setting are saved with the region.
## - Each public lift parked on a different floor, the wind turned to "typhoon"; saved; then everything moved
##   back; a load parks every lift where it was saved, doors shut, idle, and brings the wind back.
## - A lift saved while moving is restored at the floor it was going to.
## - The time of day is already saved (test_eft_save_full); checked here too.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SLOT := "test_t101_state"


func _floors() -> Dictionary:
	var out := {}
	for l in T101Elevators.all_lifts():
		if is_instance_valid(l):
			out[l.shaft.id] = l.current_floor
	return out


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	EFTSave.autosave_on_region_change = false
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var lifts := T101Elevators.all_lifts().filter(func(l): return is_instance_valid(l))
	var damper := get_tree().get_first_node_in_group(&"t101_damper") as T101Damper
	var env := get_tree().get_first_node_in_group(&"environment_controller")
	check(lifts.size() >= 4 and damper != null, "the tower's lifts (%d) and damper are there" % lifts.size())

	# Each lift at its top stop, the wind at typhoon.
	var want := {}
	for l in lifts:
		var f : int = l.stops[-1]
		l.park_at(f)
		want[l.shaft.id] = f
	# One lift saved while moving: it comes back at the floor it was going to.
	var mover : T101Elevator = lifts[0]
	mover.park_at(mover.stops[0])
	var dest : int = mover.stops[-1]
	mover.request(dest)
	await frames(20)
	var moving := mover.is_moving()
	want[mover.shaft.id] = dest
	while damper.wind_level != "typhoon":
		damper.next_wind_level()
	env.set_time_of_day(21.5)
	await frames(5)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.save_game(SLOT)
	await frames(5)

	# Everything moved back.
	for l in lifts:
		l.park_at(l.stops[0])
	damper.wind_level = "calm"
	env.set_time_of_day(9.0)
	await frames(5)
	check(_floors() != want, "before the load the lifts stand elsewhere")

	CogitoSceneManager.load_game(SLOT)
	await frames(40)
	var got := _floors()
	var idle := lifts.all(func(l): return is_instance_valid(l) and !l.is_moving() and l.door_t == 0.0 and l.queue.is_empty())
	var cab_ok := lifts.all(func(l): return is_instance_valid(l) and absf(l.cab_y - T101LiftPlan.stop_height(l.current_floor)) < 0.05)
	check(got == want and idle and cab_ok, "after the load every lift stands where it was saved, doors shut and idle (%s)" % [got])
	check(moving and got.get(mover.shaft.id) == dest, "the lift saved mid-ride is at the floor it was going to (moving %s, floor %s)" % [moving, got.get(mover.shaft.id)])
	check(damper.wind_level == "typhoon", "the damper's wind is back at typhoon (%s)" % damper.wind_level)
	check(absf(float(env.time_of_day) - 21.5) < 0.3, "the time of day is restored (%.2f)" % float(env.time_of_day))
	CogitoSceneManager.delete_save_slot(SLOT)
