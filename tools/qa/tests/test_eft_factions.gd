extends "res://tools/qa/test_case.gd"
## WP-055: factions and reputation (Factions; D-141).
## - The four factions of the bible's section 6 with their starting standings; the tiers' boundaries.
## - Standing changes, clamps (Penglai never above hostile) and capped changes (trading); signals.
## - Choices: a story flag changes standing once; flags holding numbers are ignored.
## - Missions: a mission needing standing is blocked until it is reached; a mission's reward changes standing;
##   the Temple Watch's three missions carry rewards.
## - Dialogue: a STANDING condition (tier or number) and a CHANGE_STANDING action.
## - Trading: no trade while hostile; a trade adds standing up to the cap.
## - Guards: whether a guard fights by its faction's tier (hostile: on sight; neutral: in its territory only;
##   friendly: not even there) with the player in plain sight; a hit and a kill cost standing.
## - Save: standings round-trip through a save slot; a save from before WP-055 catches up from its flags and
##   missions; a new game resets.
## - The Standing screen: J opens it, it lists the factions met.

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const SPOT := Vector3(-40.5, 0.3, 128.0)
const SLOT := "test_factions"

var f : Node
var mm : Node


func _guard(at: Vector3, faction: StringName) -> PenglaiGuard:
	var g := (load("res://game/characters/penglai/penglai_guard.tscn") as PackedScene).instantiate() as PenglaiGuard
	g.settings = (load("res://game/characters/penglai/guard_senses.tres") as InfectedSettings).duplicate()
	g.post_facing = Vector3(0, 0, 1)
	g.faction = faction
	get_tree().current_scene.add_child(g)
	g.global_position = at
	return g


func run() -> void:
	f = get_node(^"/root/Factions")
	mm = get_node(^"/root/MissionManager")
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(30)
	var p := find_player() as EFTPlayer
	var pop := PopulationManager.find(get_tree())
	if pop:
		pop.kill_all()
		pop.set_process(false)

	# The factions and the tiers.
	var T = f.Tier
	check(f.ids().map(func(x): return String(x)) == ["harbour_crew", "penglai", "port_authority", "temple_watch"] and f.standing(&"temple_watch") == -15 and f.tier(&"temple_watch") == T.WARY
			and f.standing(&"penglai") == -80 and f.is_hostile(&"penglai") and f.tier(&"port_authority") == T.NEUTRAL and f.tier(&"harbour_crew") == T.NEUTRAL,
		"four factions %s: Temple Watch wary (%d), Penglai hostile (%d), the Port Authority and the Harbour Crew neutral (%s, %s)" % [f.ids(), f.standing(&"temple_watch"), f.standing(&"penglai"), f.tier(&"port_authority"), f.tier(&"harbour_crew")])
	var bounds := [[-100, T.HOSTILE], [-50, T.HOSTILE], [-49, T.WARY], [-10, T.WARY], [-9, T.NEUTRAL], [24, T.NEUTRAL], [25, T.FRIENDLY], [59, T.FRIENDLY], [60, T.TRUSTED], [100, T.TRUSTED]]
	var wrong := bounds.filter(func(b): return f.tier_of(b[0]) != b[1])
	check(wrong.is_empty() and f.tier_from_name("Friendly") == T.FRIENDLY, "tiers: hostile to -50, wary to -10, neutral to 24, friendly to 59, trusted from 60 %s" % [wrong])

	# Changes, clamps, the cap, signals.
	var seen := {"changes": 0, "tiers": 0}
	f.standing_changed.connect(func(_i, _o, _n, _r): seen.changes += 1)
	f.tier_changed.connect(func(_i, _o, _n): seen.tiers += 1)
	var a : int = f.change(&"port_authority", 30, "test")
	var b : int = f.change(&"port_authority", 500)
	var c : int = f.change(&"penglai", 200)
	f.set_standing(&"harbour_crew", 20)
	var d : int = f.change_capped(&"harbour_crew", 10, 24)
	f.set_standing(&"harbour_crew", 30)
	var e : int = f.change_capped(&"harbour_crew", 1, 24)
	check(a == 30 and b == 100 and c == -50 and f.is_hostile(&"penglai") and d == 24 and e == 30 and seen.changes >= 5 and seen.tiers >= 3,
		"changes: +30 (%d), clamped at 100 (%d), Penglai held at hostile (%d); capped to 24 (%d), not lowered from above (%d); %d signals, %d tier changes" % [a, b, c, d, e, seen.changes, seen.tiers])
	f.reset()

	# A choice: Dr. Lin as a witness for the coast guard.
	mm.set_flag("test_factions_clock", 12.5)   # a flag holding a number: ignored (a script error until 0129)
	mm.set_flag("a2_lin_witness", true)
	var once : int = f.standing(&"port_authority")
	mm.set_flag("a2_lin_witness", false)
	mm.set_flag("a2_lin_witness", true)
	check(once == 15 and f.standing(&"port_authority") == 15, "a choice: handing Dr. Lin to the coast guard +15 with the Port Authority, once (%d, %d)" % [once, f.standing(&"port_authority")])

	# Missions.
	var md := MissionDefinition.new()
	md.id = &"test_factions_mission"
	md.title = "Papers"
	md.required_standing = {"port_authority": 25}
	md.reward_standing = {"port_authority": 20, "harbour_crew": -10}
	mm.register(md)
	var blocked : String = mm.blocked_reason(md.id)
	f.change(&"port_authority", 10)
	var started : bool = mm.start(md.id)
	mm.complete(md.id, true)
	var tw := ["a3_temple", "a3_trade", "a3_fireworks"].map(func(m): return int(mm.definition(StringName(m)).reward_standing.get("temple_watch", 0)))
	check(blocked.contains("standing 25") and started and f.standing(&"port_authority") == 45 and f.standing(&"harbour_crew") == -10 and tw == [20, 5, 25],
		"missions: blocked below standing 25 (\"%s\"), open at 25; the reward +20 / -10 (%d, %d); the Temple Watch's missions reward %s" % [blocked, f.standing(&"port_authority"), f.standing(&"harbour_crew"), tw])

	# Dialogue.
	var cond := DialogueCondition.new()
	cond.kind = DialogueCondition.Kind.STANDING
	cond.key = "port_authority"
	cond.value = "friendly"
	var c1 := cond.test(mm, p)
	cond.value = "trusted"
	var c2 := cond.test(mm, p)
	cond.value = "40"
	var c3 := cond.test(mm, p)
	var dd := DialogueDefinition.new()
	var dlg := Dialogue.new()
	var act := DialogueAction.new()
	act.kind = DialogueAction.Kind.CHANGE_STANDING
	act.key = "temple_watch"
	act.value = "7"
	var before : int = f.standing(&"temple_watch")
	dlg._run(act)
	check(c1 and !c2 and c3 and f.standing(&"temple_watch") == before + 7, "dialogue: friendly yes, trusted no, 40 yes; an action +7 (%d to %d)" % [before, f.standing(&"temple_watch")])
	dd = null

	# Trading with the Temple Watch's quartermaster.
	var tr := Trader.new(load("res://game/systems/trade/traders/temple_watch.tres"))
	f.set_standing(&"temple_watch", -60)
	var no : String = tr.refusal(get_tree(), {&"bandage": 1}, {})
	f.set_standing(&"temple_watch", 0)
	StoryKit.give(get_tree(), &"bandage", 3)
	var why : String = tr.trade(get_tree(), {&"bandage": 2}, {&"bottled_water": 1})
	var after_trade : int = f.standing(&"temple_watch")
	f.set_standing(&"temple_watch", 24)
	tr.trade(get_tree(), {&"bandage": 1}, {})
	check(no.contains("will not trade") and why == "" and after_trade == 1 and f.standing(&"temple_watch") == 24,
		"trading: refused while hostile (\"%s\"); a trade +1 (%d); never past 24 by trading (%d)" % [no, after_trade, f.standing(&"temple_watch")])

	# Guards: the player in plain sight, 9 m in front of a guard with a territory round both.
	place_player(p, SPOT + Vector3(0, 0, 9.0), SPOT)
	var results := {}
	for t in [[&"hostile", -80], [&"neutral_in", 0], [&"neutral_out", 0], [&"friendly", 40]]:
		f.set_standing(&"port_authority", t[1])
		var g := _guard(SPOT, &"port_authority")
		g.territory = Rect2(SPOT.x - 20.0, SPOT.z - 20.0, 40.0, 40.0) if t[0] != &"neutral_out" else Rect2(SPOT.x - 20.0, SPOT.z - 20.0, 40.0, 10.0)
		await seconds(1.0)
		g.perception.light_override = 1.0
		var fought := await wait_until(func(): return g.current_mode() == "COMBAT", 5.0)
		results[t[0]] = fought
		g.queue_free()
		await frames(5)
	check(results[&"hostile"] and results[&"neutral_in"] and !results[&"neutral_out"] and !results[&"friendly"],
		"guards: hostile fights (%s); neutral fights inside its territory (%s), not outside it (%s); friendly holds fire (%s)"
			% [results[&"hostile"], results[&"neutral_in"], results[&"neutral_out"], results[&"friendly"]])
	f.set_standing(&"port_authority", 40)
	var g2 := _guard(SPOT + Vector3(6.0, 0, 0), &"port_authority")
	await seconds(1.0)
	g2.damageable.apply_damage(DamageInfo.new(5.0, DamageInfo.Type.BULLET, p))
	var hit : int = f.standing(&"port_authority")
	g2.damageable.apply_damage(DamageInfo.new(500.0, DamageInfo.Type.BULLET, p))
	await frames(5)
	check(hit == 30 and f.standing(&"port_authority") == 15 and g2.is_dead, "a hit on a guard -10 (%d), a kill -15 (%d)" % [hit, f.standing(&"port_authority")])

	# Save and load; a save from before WP-055; a new game.
	f.set_standing(&"harbour_crew", 33)
	CogitoSceneManager.save_game(SLOT)
	f.reset()
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.load_game(SLOT)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var loaded := [f.standing(&"harbour_crew"), f.standing(&"port_authority"), f.applied.has("a2_lin_witness")]
	mm.state[&"a3_temple"] = {"status": mm.Status.COMPLETED, "progress": {}, "elapsed": 0.0, "completions": 1}
	f.reset_save_data()   # the flag (+15) and the completed test mission (+20) with the Port Authority; a3_temple (+20) with the Temple Watch
	var caught := [f.standing(&"port_authority"), f.standing(&"temple_watch")]
	var connected : bool = CogitoSceneManager.new_game_started.is_connected(f.reset)
	f.reset()
	check(loaded == [33, 15, true] and caught == [35, 5] and connected and f.standing(&"harbour_crew") == 0,
		"save: loaded back %s; an old save catches up from its flag and its completed missions %s; a new game resets (%s)" % [loaded, caught, connected])
	CogitoSceneManager.delete_save_slot(SLOT)

	# The Standing screen.
	p = find_player() as EFTPlayer
	var panel := p.find_child("StandingPanel", true, false) as StandingPanel
	var ev := InputEventAction.new()
	ev.action = &"journal"
	ev.pressed = true
	f.set_standing(&"harbour_crew", 10)
	if panel:
		panel._unhandled_input(ev)
	await frames(3)
	var open := panel != null and panel.is_open()
	var rows := panel.rows() if panel else -1
	if panel:
		panel._unhandled_input(ev)
	check(open and rows >= 1 and !panel.is_open(), "the Standing screen: J opens it (%s) with the factions met (%d rows), J closes it" % [open, rows])
	mm.set_flag("a2_lin_witness", false)
	GameMode.set_mode(GameMode.Mode.STORY)
