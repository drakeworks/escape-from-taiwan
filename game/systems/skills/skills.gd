extends Node
class_name Skills
## WP-090 (D-194): six skills that grow by doing, each with a small effect per level (up to [constant MAX_LEVEL]):
## | Skill | Grows by | Each level |
## |---|---|---|
## | endurance | sprinting (1 a second) | stamina comes back 6% faster |
## | scavenging | searching a container (8) | searching takes 5% less time |
## | weapons | firing a gun (1 a shot) | reloading takes 5% less time |
## | melee | landing a melee hit (4) | melee hits do 5% more damage |
## | crafting | crafting at the workbench (12) | crafting takes 5% less time |
## | medical | using a medical item (8) | medical items heal 5% more |
## Levels come at [constant THRESHOLDS] experience. The experience is in the global state "skills" (saved with the
## game, cleared by a new game). A child "Skills" of the EFT player counts sprinting and keeps the stamina bonus
## applied; the other systems call [method gain] and read [method bonus] / [method time_factor] themselves. A level
## gained is told once ("Scavenging 2: you search faster.").

const KEY := "skills"
const MAX_LEVEL := 5
const THRESHOLDS : Array[int] = [40, 120, 260, 480, 800]
const PER_LEVEL := 0.05
const STAMINA_PER_LEVEL := 0.06
const IDS : Array[StringName] = [&"endurance", &"scavenging", &"weapons", &"melee", &"crafting", &"medical"]
const NAMES := {&"endurance": "Endurance", &"scavenging": "Scavenging", &"weapons": "Weapon handling", &"melee": "Melee",
	&"crafting": "Crafting", &"medical": "Medical"}
const TOLD := {&"endurance": "your breath comes back faster", &"scavenging": "you search faster", &"weapons": "you reload faster",
	&"melee": "your blows land harder", &"crafting": "you work faster at the bench", &"medical": "you patch wounds better"}
const XP := {&"sprint_second": 1.0, &"search": 8.0, &"shot": 1.0, &"melee_hit": 4.0, &"craft": 12.0, &"medical_use": 8.0}

var _sprint := 0.0


static func state() -> Dictionary:
	var st = CogitoSceneManager.get_global(KEY)
	if !(st is Dictionary):
		st = {}
		CogitoSceneManager.set_global(KEY, st)
	return st


static func xp(id: StringName) -> float:
	return float(state().get(String(id), 0.0))


static func level(id: StringName) -> int:
	var x := xp(id)
	var l := 0
	for t in THRESHOLDS:
		if x >= t:
			l += 1
	return l


## 1 + PER_LEVEL x level: for what grows (melee damage, healing).
static func bonus(id: StringName) -> float:
	return 1.0 + PER_LEVEL * level(id)


## 1 - PER_LEVEL x level: for what shrinks (search, reload and crafting times).
static func time_factor(id: StringName) -> float:
	return 1.0 - PER_LEVEL * level(id)


## Adds [param amount] experience to [param id]; tells a new level. Returns the level after.
static func gain(id: StringName, amount: float) -> int:
	if !(id in IDS) or amount <= 0.0:
		return level(id)
	var before := level(id)
	state()[String(id)] = xp(id) + amount
	var after := level(id)
	if after > before:
		var tree := Engine.get_main_loop() as SceneTree
		if tree and tree.current_scene:
			StoryKit.hint(tree, "%s %d: %s." % [NAMES[id], after, TOLD[id]])
	return after


## Lines for the journal's Standing page: "Scavenging 2 (150/260)".
static func lines() -> Array[String]:
	var out : Array[String] = []
	for id in IDS:
		var l := level(id)
		var next := "max" if l >= MAX_LEVEL else "%d/%d" % [int(xp(id)), THRESHOLDS[l]]
		out.append("%s %d (%s)" % [NAMES[id], l, next])
	return out


#region The tracker (a child of the player)
func _process(delta: float) -> void:
	var p := get_parent()
	if p == null:
		return
	if bool(p.get("is_sprinting")) and Vector2(p.get("velocity").x, p.get("velocity").z).length() > 1.0:
		_sprint += delta
		if _sprint >= 1.0:
			gain(&"endurance", floorf(_sprint) * XP.sprint_second)
			_sprint -= floorf(_sprint)
	var stamina = p.get("stamina_attribute")
	if stamina and stamina.get("regen_modifiers") is Dictionary:
		stamina.regen_modifiers[&"endurance"] = 1.0 + STAMINA_PER_LEVEL * level(&"endurance")
#endregion
