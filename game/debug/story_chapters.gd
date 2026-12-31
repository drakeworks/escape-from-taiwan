class_name StoryChapters
## WP-233: the story's chapters as places to begin from: for each mission the save of a whole playthrough as that mission began (made by the campaign's bots, tools/qa/bots:
## make_chapters.sh), so everything is as a player would have it: what he carries, his powers, who is with him, what happened before. All in one archive.
## Beginning from one never touches the player's own saves: it is kept in slots of its own ([constant SLOT], [constant AUTOSAVE]) until the title is seen again.

const ARCHIVE := "res://game/debug/chapters.zip"
const SLOT := "test"
const AUTOSAVE := "test_autosave"
const NEW_GAME := "res://game/story/prologue/famiway_prologue.tscn"
## [the act's name, [[mission, a word on it], ...]]: "new" is a new game.
const ACTS := [
	["Act 1: Taipei", [["new", "The Last Shift: the store, the first night"], ["a1_fever", "The Fever: Dr. Lin at the door"], ["a1_morning", "Morning: Uncle Kao in the lobby"], ["a1_ah_hui", "Ah-Hui: behind the store"], ["supply_run", "Supply Run"],
		["a1_kao_pills", "Ah-Hui's Back: painkillers"], ["a1_rage", "Nobody Passes: the lobby is attacked"], ["a1_tower", "Dr. Lin's Doses: Taipei 101"], ["t101_radio", "Radio on 89F: the observatory"], ["a1_raid", "The Raid: out of Xinyi"]]],
	["Act 2: the city", [["a2_daan", "Through the Tunnels"], ["a2_studio", "Midnight Taipei: Lulu"], ["a2_market", "Under the Tarps: the night market"], ["a2_hospital", "Where It Began: Xinyi General"], ["a2_lab", "The Last Truck: the Nangang lab"], ["a2_lin", "Commander Ko's Offer"]]],
	["Act 3: to the sea", [["a3_crossing", "Across the River"], ["a3_temple", "Incense at the Gate: the temple"], ["a3_trade", "The Watch's Stores"], ["a3_fireworks", "The Night of the Fireworks"], ["a3_industrial", "The Shopping List: the truck"], ["a3_roads", "Two Roads to the Sea"], ["a3_tamsui", "The Golden Harvest: Tamsui"],
		["a3_road", "The Road to Keelung"], ["a3_authority", "The Check: Colonel Ho"], ["a3_crew", "The Orient Star: Boss Fei"], ["a3_lastship", "The Blue Line"]]],
	["Act 4: the way out", [["a4_papers", "Papers for the Ship"], ["a4_freighter", "Passage on the Orient Star"], ["a4_pump", "The Fuel Pump: the boat"], ["a4_plane", "The Light Aircraft: Songshan"], ["a4_runway", "Clear the Runway"], ["a4_stay", "Staying for the Cure"], ["a4_last_night", "The Last Night"], ["a4_broadcast", "Midnight Taipei: the evidence"]]],
]

static var _index := {}            # mission -> [files in the archive]


## The missions there is a beginning for.
static func ids() -> Array:
	_read()
	return _index.keys()


static func has(id: String) -> bool:
	return id == "new" or ids().has(id)


static func _read() -> void:
	if !_index.is_empty():
		return
	var z := ZIPReader.new()
	if z.open(ARCHIVE) != OK:
		return
	for f in z.get_files():
		var id := f.get_slice("/", 0)
		if !_index.has(id):
			_index[id] = []
		_index[id].append(f)
	z.close()


## True while a game begun from the test menu is played: its saves go to slots of their own.
static func playing() -> bool:
	return CogitoSceneManager._active_slot == SLOT


## Lays the chapter [param id] into the test slot. Its player's scene, "" when there is none.
static func lay_out(id: String) -> bool:
	_read()
	if !_index.has(id):
		return false
	var csm := CogitoSceneManager
	csm.delete_save_slot(SLOT)
	var z := ZIPReader.new()
	if z.open(ARCHIVE) != OK:
		return false
	for f : String in _index[id]:
		var name := f.get_slice("/", 1)       # player.res, <Scene>.res
		var to := CogitoPlayerState.get_file_path(SLOT) if name == "player.res" else CogitoSceneState.get_file_path(SLOT, name.trim_suffix(".res"))
		var out := FileAccess.open(to, FileAccess.WRITE)
		if out == null:
			z.close()
			return false
		out.store_buffer(z.read_file(f))
		out.close()
	z.close()
	return true


## Begins from the chapter [param id]. What it says is for the menu.
static func begin(tree: SceneTree, id: String) -> String:
	if tree.current_scene == null:
		return "error: nothing is loaded yet"
	var es := tree.root.get_node_or_null(^"EFTSave")
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.saving_enabled = true
	if id == "new":
		_own_slots(es)
		CogitoSceneManager.start_new_game(NEW_GAME)
		return "a new game"
	if !lay_out(id):
		return "error: there is no beginning for '%s'" % id
	_own_slots(es)
	CogitoSceneManager.load_game(SLOT)
	return "from " + title(id)


static func own_slots(tree: SceneTree) -> void:
	_own_slots(tree.root.get_node_or_null(^"EFTSave"))


static func _own_slots(es: Node) -> void:
	if es:
		es.set("autosave_slot", AUTOSAVE)
	CogitoSceneManager._active_slot = SLOT


## The player's own saves again (the title calls it).
static func leave(tree: SceneTree) -> void:
	var es := tree.root.get_node_or_null(^"EFTSave")
	if es and es.get("autosave_slot") == AUTOSAVE:
		es.set("autosave_slot", es.get("AUTOSAVE_SLOT"))
	if CogitoSceneManager._active_slot == SLOT:
		CogitoSceneManager.switch_active_slot_to("A")


static func title(id: String) -> String:
	for a : Array in ACTS:
		for m : Array in a[1]:
			if m[0] == id:
				return m[1]
	return id
