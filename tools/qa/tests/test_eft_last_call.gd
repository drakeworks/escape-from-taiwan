extends "res://tools/qa/test_case.gd"
## WP-212 stage 3: the call from Los Angeles (LastNight.call_home; D-285). At Tamsui, story mode, the boat ready.
## - Only once the way out is said, and never with the infected near, in a conversation or a scene, or at a wheel.
## - His mother asks; Escape only makes her ask again; told (a4_mum_told) or not (a4_mum_lied); the line goes in the middle of what she
##   was going to say. Once.
## - No strike while they talk. A load in the middle of it: the phone rings again.

const TAMSUI := "res://game/world/regions/tamsui/tamsui_region.tscn"
const FLAGS := ["a1_done", "a2_done", "a3_amy_met", "a3_fireworks_done", "a3_industrial_done", "a3_chen_met", "a3_chen_diesel", "a3_tamsui_done",
	"a3_chen_joined", "a3_route_boat", "a3_authority_done", "a3_fei_met", "a3_done", "a4_papers_done", "a4_freighter_done", "a4_plane_done", "a4_stay_done"]

var mm : Node
var ln : Node
var routes : Node


func _load(way_out := true) -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(TAMSUI)
	var before := _scene_id()
	await wait_until(func(): return _scene_id() != before, 90.0)
	await wait_for_scene("TamsuiRegion", 120.0)
	await frames(30)
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)
	for f in FLAGS + (["a4_way_out"] if way_out else []):
		mm.set_flag(f, true)
	routes.commit(&"boat")
	StoryKit.give(get_tree(), &"diesel_can", 1)
	StoryKit.give(get_tree(), &"fuel_pump", 1)
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(22.0)
	await wait_until(func(): return get_tree().get_first_node_in_group(&"story_sequence") == null, 20.0)


## The call up to her question; then [param pick], after Escape once.
func _talk(pick: int) -> void:
	ln.check()
	await wait_until(func(): return ln.box != null, 10.0)
	if ln.box:
		ln.box.dialogue.end()
	await wait_until(func(): return ln.box == null, 5.0)
	await wait_until(func(): return ln.box != null, 8.0)
	if ln.box:
		ln.box.dialogue.choose(pick)
	await wait_until(func(): return mm.get_flag("a4_mum_called", false), 10.0)


func run() -> void:
	mm = get_node("/root/MissionManager")
	ln = get_node("/root/LastNight")
	routes = get_node("/root/Routes")
	LastNight.auto = false
	StorySequence.fast = true
	Damageable.god_mode = true
	await _load()
	_calm()
	ln.reset()
	var p := StoryKit.player(get_tree()) as Node3D
	var inf := StoryKit.infected(get_tree().current_scene, p.global_position + Vector3(9, 0.3, 0))
	await frames(5)
	ln.check()
	var not_near : bool = !ln.calling
	inf.queue_free()
	await frames(5)
	p.set_meta(&"in_vehicle", p)
	ln.check()
	var not_driving : bool = !ln.calling and ln.state == ""
	p.remove_meta(&"in_vehicle")
	check(not_near and not_driving, "the phone does not ring with the infected near, nor at the wheel")
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(22.0)
	inf = StoryKit.infected(get_tree().current_scene, p.global_position + Vector3(9, 0.3, 0))
	await frames(5)
	for k in 20:
		ln.check()
	check(ln.state == "" and !ln.calling, "a strike that is due waits a while for a quiet minute")
	inf.queue_free()
	await frames(5)
	ln.reset()
	_calm()
	await _talk(0)
	for k in 5:
		ln.check()
	var quiet : bool = ln.state != "strike" or !ln.calling
	await seconds(0.5)
	check(quiet and mm.get_flag("a4_mum_told", false) and !mm.get_flag("a4_mum_lied", false) and ln.spoken.has("phone_la.04") and ln.spoken.has("phone_la.06") and !ln.spoken.has("phone_la.05"),
		"she asks, asks again after Escape, and is told; the line goes in the middle of her sentence")

	# A load in the middle; then the other answer.
	ln.reset()
	await _load()
	_calm()
	ln.check()
	await wait_until(func(): return ln.box != null, 10.0)
	var ringing : bool = ln.calling
	await _load()
	ln.check()
	await frames(5)
	check(ringing and !mm.get_flag("a4_mum_called", false), "a load in the middle: nothing is kept of it")
	_calm()
	await _talk(1)
	check(mm.get_flag("a4_mum_lied", false) and !mm.get_flag("a4_mum_told", false) and ln.spoken.has("phone_la.05"), "it rings again; 'I'm fine'")
	ln.spoken.clear()
	for k in 4:
		ln.check()
		await frames(3)
	check(!ln.spoken.has("phone_la.01") and !ln.calling, "once")
	routes.reset()
	ln.reset()
	LastNight.auto = true
	Damageable.god_mode = false
	StorySequence.fast = false


## No strike is due while the call is looked at: it is noon.
func _calm() -> void:
	get_tree().get_first_node_in_group(&"environment_controller").set_time_of_day(12.0)
