class_name Ending
extends RefCounted
## WP-089 stage 1 (checkpoint 0141, D-154): how the game ends (the bible's section 9). evaluate() reads the story's
## flags, Zhen's infection and doses, and the factions' standing when Zhen leaves (or stays), and returns the ending:
## the route, its good or bitter version, why, and the epilogue: a card per companion and ally, one for Penglai, one
## for Taiwan, and the last card, Zhen's mother. EndCard shows it.
## - Bitter, always: Victor's deal taken (a4_victor_deal; the bible: "the bitter version of any ending").
## - Bitter for its route ([constant ROUTE_BITTER]): the plane, if the infected reached it on the runway
##   (a4_runway_breached); the Golden Harvest, if she sails with her hold shut (a3_chen_hold_shut: WP-210, "The Hold"); the
##   evacuation ship, if the blue bands were let aboard (a3_line_nobody: WP-212, "The Tenth Night");
##   staying, if Penglai was never exposed (the city goes quiet around the lab).
## - Otherwise the score ([constant GOOD_SCORE] or more: good), from:
##   - people kept: Ah-Hui home (a1_hui_home), Jun alive, Uncle Kao's pills (a1_kao_pills_done), Maya joined, +1
##     each;
##   - Dr. Lin protected or a witness +1, given up -2;
##   - evidence: Penglai exposed (all four pieces broadcast by DJ Lulu: a4_evidence_lulu, stage 3) +2; otherwise
##     three or more pieces held +1;
##   - infection: stage 0-1 +1, stage 3 or more -2 (-1 if a dose holds it);
##   - doses carried: two or more +1;
##   - standing with the route's faction ([constant ROUTE_FACTION]): friendly or better +1, hostile -2;
##   - Victor handed to Colonel Ho +1.
## - WP-089 stage 2 (D-155), the final choice: a volunteer's offer accepted +1; someone left behind who did not
##   offer -2; refusing ("we all go": one too many aboard) makes it bitter.
## - WP-212 stage 3 (D-285): the sixth ending, [constant NIGHT_SHIFT]: "I stay" (a4_zhen_stays), with no cure to stay for. The others
##   leave; Zhen goes back to Lane A and turns the lights on. It has one version, and Victor's deal still spoils it.

const GOOD_SCORE := 3
const ROUTE_FACTION := {&"ship": &"port_authority", &"freighter": &"harbour_crew", &"plane": &"temple_watch"}
const ROUTE_BITTER := {&"plane": "a4_runway_breached", &"boat": "a3_chen_hold_shut", &"ship": "a3_line_nobody"}
const NIGHT_SHIFT := &"night"
const TITLES := {
	&"ship": ["The Last Ship", "Through the Check"],
	&"freighter": ["The Orient Star", "Victor's Cargo"],
	&"boat": ["The Golden Harvest", "Burial at Sea"],
	&"plane": ["Over Taipei 101", "After the Runway Fell"],
	&"stay": ["The Cure", "The Quiet City"],
	&"night": ["The Night Shift", "The Night Shift"]}
const TEXTS := {
	&"ship": ["Zhen and his people walk up the gangway together. The ship sails for Okinawa, and DJ Lulu's broadcast plays over the deck speakers until the signal fades.",
		"Zhen gets through Colonel Ho's check, but not everyone he loves does. He watches the dock from the rail until it is gone."],
	&"freighter": ["The Orient Star reaches Japan. Victor Tsai is not aboard to see it.",
		"Victor Tsai sails free with Zhen's blood in a cooler. Zhen got out. Victor got everything."],
	&"boat": ["Captain Chen sings as the Golden Harvest clears the harbour at dawn, heading north.",
		"The boat makes it, but not everyone aboard her does. A quiet burial at sea, and Chen does not sing."],
	&"plane": ["The plane climbs over Taipei 101 at sunrise. Nobody in it speaks until the coast is behind them.",
		"Zhen takes off alone, or with the wrong people, after the runway falls."],
	&"stay": ["PB-7C works. Zhen stays, and Taipei starts, very slowly, to heal.",
		"The cure works on him alone. The city goes quiet around the lab."],
	&"night": ["The others go. Zhen walks back to Lane A in the dark, runs the shutter up by hand, and turns the lights on, all of them. Whoever is left in Xinyi can see them.",
		"The others go. Zhen walks back to Lane A in the dark, runs the shutter up by hand, and turns the lights on. The first night nobody comes. He mops the floor anyway."]}
## The recorded line that plays with each ending (WP-143; the freighter has none).
const LINES := {&"ship": "a4_endings.ship", &"boat": "a4_endings.boat", &"plane": "a4_endings.plane", &"stay": "a4_endings.stay"}
const KNOCK := "res://assets/Audio/Boat/hold_knock.ogg"
const EVIDENCE_LINES := ["a4_endings.evidence_1", "a4_endings.evidence_2"]
const EVIDENCE := ["a1_evidence_1", "a2_evidence_2", "a2_evidence_3", "a4_evidence_4"]

var route : StringName
var good := true
var score := 0
var exposed := false
## Why: one short entry per factor that counted ("+1 Ah-Hui home", "bitter: Victor's deal").
var reasons : Array[String] = []
var title := ""
var text := ""
## Recorded lines to play, in order.
var lines : Array[String] = []
## The epilogue: [heading, text] per card; the last is Zhen's mother.
var cards : Array = []

var _flags : Callable


## The ending for [param id], from the game as it is now.
static func evaluate(tree: SceneTree, id: StringName) -> Ending:
	var e := Ending.new()
	e.route = id
	var mm := tree.root.get_node_or_null(^"MissionManager")
	e._flags = func(f: String) -> bool: return mm != null and bool(mm.get_flag(f, false))
	var p := StoryKit.player(tree)
	var inf := p.get_node_or_null(^"Infection") as Infection if p else null
	var doses := StoryKit.count(tree, &"suppressant") if p else 0
	e._score(tree, inf, doses)
	e._compose()
	return e


func f(flag: String) -> bool:
	return bool(_flags.call(flag))


func _add(n: int, why: String) -> void:
	score += n
	reasons.append("%+d %s" % [n, why])


func _score(tree: SceneTree, inf: Infection, doses: int) -> void:
	exposed = f("a4_evidence_lulu")
	for pair in [["a1_hui_home", "Ah-Hui home"], ["a2_jun_alive", "Jun alive"], ["a1_kao_pills_done", "Uncle Kao's pills"], ["a2_maya_joined", "Maya with Zhen"]]:
		if f(pair[0]):
			_add(1, pair[1])
	if f("a2_lin_protect") or f("a2_lin_witness"):
		_add(1, "Dr. Lin kept from Penglai")
	elif f("a2_lin_given"):
		_add(-2, "Dr. Lin given up")
	var pieces := 0
	for e in EVIDENCE:
		if f(e):
			pieces += 1
	if exposed:
		_add(2, "Penglai exposed")
	elif pieces >= 3:
		_add(1, "%d pieces of evidence" % pieces)
	if inf:
		if inf.stage <= 1:
			_add(1, "the infection held off")
		elif inf.stage >= 3:
			_add(-1 if inf.is_suppressed() else -2, "the infection far gone")
	if doses >= 2:
		_add(1, "doses to spare")
	var fa := tree.root.get_node_or_null(^"Factions")
	var faction : StringName = ROUTE_FACTION.get(route, &"")
	if fa and faction != &"" and fa.definition(faction):
		if fa.is_hostile(faction):
			_add(-2, "%s hostile" % faction)
		elif fa.at_least(faction, fa.Tier.FRIENDLY):
			_add(1, "%s friendly" % faction)
	if f("a4_victor_arrested"):
		_add(1, "Victor in Colonel Ho's hands")
	for p in FinalChoice.PEOPLE:
		if f("a4_stays_" + p[0]):
			if p[3] and f("a4_final_volunteer"):
				_add(1, "%s's offer accepted" % p[1])
			else:
				_add(-2, "%s left behind" % p[1])
	good = score >= GOOD_SCORE
	if !good:
		reasons.append("bitter: score %d below %d" % [score, GOOD_SCORE])
	var rb : String = ROUTE_BITTER.get(route, "")
	if rb != "" and f(rb):
		good = false
		reasons.append("bitter: %s" % rb)
	if route == &"stay" and !exposed:
		good = false
		reasons.append("bitter: Penglai never exposed")
	if route == NIGHT_SHIFT:
		good = true
	if f("a4_victor_deal"):
		good = false
		reasons.append("bitter: Victor's deal")
	if f("a4_final_refused") and route != NIGHT_SHIFT:
		good = false
		reasons.append("bitter: one too many aboard")


func _compose() -> void:
	var k := 0 if good else 1
	title = (TITLES.get(route, ["Away", "Away"]) as Array)[k]
	text = (TEXTS.get(route, ["Zhen leaves the island.", "Zhen leaves the island."]) as Array)[k]
	if route == &"freighter" and good:   # the bible: Victor in chains in the hold, or never boarded
		text = "The Orient Star reaches Japan. " + ("Victor Tsai makes the crossing in chains, in the hold." if f("a4_victor_arrested") else "Victor Tsai never boarded her.")
	var held := f("a3_chen_hold_shut")
	if route == &"boat" and held:   # WP-210: what became of the hold is what the crossing is about
		title = "The Hold"
		text = "The boat makes it. All the way across something knocks in the hold, three times, and stops, and knocks again. Captain Chen says that it is fish. Nobody aboard asks twice, and nobody sings."
	elif route == &"boat" and good and f("a3_chen_hold_open"):
		text = "The Golden Harvest clears the river mouth at dawn, heading north. Where the water is deep Captain Chen cuts the engine for a minute, and starts it again, and sings. He sings all of it, to the last line."
	if route == &"ship" and f("a3_line_nobody"):   # WP-212: what Zhen said nothing about is what the crossing is about
		title = "The Tenth Night"
		text = "The ship sails with three hundred and forty blue bands aboard. Nobody has a fever. Mr. Wu, or somebody like him, does card tricks in the lounge. On the tenth night the lights go out on one deck, and then on the next."
	if exposed:
		lines.append_array(EVIDENCE_LINES)
	if route == &"boat" and held:
		lines.append_array([KNOCK, "a4_endings.boat_shut", KNOCK])
	elif LINES.has(route):
		lines.append(LINES[route])
		if route == &"boat" and good and f("a3_chen_hold_open"):
			lines.append("chen_song.all")
	var away := route != &"stay"
	var night := route == NIGHT_SHIFT   # the others are away; he is not
	cards.append(["Ah-Hui", _hui(away)])
	cards.append(["Uncle Kao", _kao()])
	if f("a2_maya_joined"):
		cards.append(["Maya Santos", "Maya is left on the dock. She waits for the next boat, and the next, and keeps calling Manila." if f("a4_stays_maya") else "Maya reaches Manila three weeks later and holds her daughter for a long time." if good and away else
			("Maya stays to nurse the lab's volunteers. Her daughter's letters come by the coast guard's boats." if !away else
			"Maya gets off the island, but her daughter's school in Manila has no record of her yet. She keeps calling.")])
	if f("a3_chen_joined"):
		cards.append(["Captain Chen", _chen()])
	cards.append(["Dr. Lin", _lin()])
	if f("a3_line_decided") or f("a4_ko_left"):
		cards.append(["The blue bands", _bands()])
	if f("a3_wu_met"):
		cards.append(["Mr. Wu", _wu()])
	if f("a4_night_done") or f("a3_kuan_told") or f("a3_kuan_untold"):
		cards.append(["Keelung", _keelung()])
	if f("a3_ming_dead"):
		cards.append(["Yonghe", "Master Wang puts a second bowl of rice by the temple's gate every evening, and eats beside it. The Watch looks under every sleeve now. Nobody is sent out for what is there."])
	if f("a4_hao_found"):
		cards.append(["Hao", "The door was unlocked, and there was rice. His grandmother rang the station to say so. Lulu played the call twice, and then once more, for herself." if f("a2_studio_met") else
			"The door was unlocked, and there was rice. He ate it standing up. She let him."])
	if f("a2_studio_met"):
		cards.append(["DJ Lulu", "Midnight Taipei reads Penglai's own papers to the whole island, and keeps reading them, every night, for a month." if exposed else
			"Midnight Taipei keeps playing, songs and survivor messages, until the generator gives out in the spring."])
	if f("a3_amy_met"):
		cards.append(["Amy Lo", ("Amy flies the plane herself, and lands it on Ishigaki with the tanks almost dry." if good else "Amy gets the plane off the ground. She does not talk about the runway.") if route == &"plane" else
			"Amy stays with the Temple Watch, and teaches Ting to read a weather map."])
	cards.append(["Penglai", _penglai()])
	cards.append(["Taiwan", "Penglai's papers are read in the Legislative Yuan. The evacuation becomes a recovery, and slowly the lights come back on." if exposed else
		("The island holds. The quarantine lifts district by district through the winter." if good else "The quarantine holds into the new year. Nobody outside asks how it began.")])
	cards.append(["Los Angeles", _mother(away, night)])


## The last card. What she says depends on what he told her on the phone (WP-212: a4_mum_told, a4_mum_lied).
func _mother(away: bool, night: bool) -> String:
	var told := f("a4_mum_told")
	var lied := f("a4_mum_lied")
	if night:
		return "A little after four in the morning the phone behind the counter rings. \"FamiWay,\" says Zhen. It is a very bad line. " + \
			("\"Does it still hold?\" asks his mother. \"It holds, Mom.\" She says the rest of the sentence then." if told else
			"\"I wasn't fine,\" he says. \"I know,\" says his mother. \"I've known since you were six.\"" if lied else "Nobody says anything for a moment. Then somebody in Los Angeles begins to laugh, and to cry.")
	if !away:
		return "A phone rings in Los Angeles. Zhen's mother answers on the first ring. " + \
			("\"Does it still hold?\" she asks. \"It's gone, Mom,\" says Zhen." if told and good else "\"Does it still hold?\" she asks. \"It holds,\" says Zhen." if told else
			"\"I wasn't fine,\" says Zhen. \"I know,\" she says." if lied else "")
	if good:
		return "Los Angeles airport, behind the glass of the quarantine wing. A woman is holding a sign with his name on it. She has been there for nine days. When they let him through she says the end of the sentence." if told else \
			"The arrivals hall at Los Angeles airport. A woman by the barrier holds a sign with his name on it. She looks at his sleeve before she looks at his face. Then she takes his bag, and does not let go of it." if lied else \
			"The arrivals hall at Los Angeles airport. A woman by the barrier, waiting, holding a sign with his name on it."
	return "In Los Angeles she keeps the call. It is a minute and a half long. She plays it as far as \"It holds,\" and stops it there." if told else \
		"In Los Angeles she keeps the call. It is a minute and a half long. \"No, Mom,\" says her son. \"I'm fine.\"" if lied else \
		"A voice message, sent from Okinawa, waits in a phone in Los Angeles. It is never answered."


## What became of the three hundred and forty, and of Commander Ko, who is one of them.
func _bands() -> String:
	var cured := route == &"stay" and good
	var out := ""
	if f("a3_line_nobody"):
		out = "" if route == &"ship" else "The last ship sails for Okinawa with three hundred and forty blue bands aboard. She is found on the eleventh day, a long way out, with all her lights on."
	elif f("a3_line_ho"):
		out = "Colonel Ho opens the shut hall one person at a time, with a needle and a name. Two hundred and eleven walk out of it." if cured else \
			"Colonel Ho kept them in the hall, gently, and sat there himself. He asked everybody's name. He has them in a book."
	elif f("a3_line_island"):
		out = "They had heard it on the radio, and most of them had found a door with a lock. Lulu reads out the addresses, and people with cool-boxes go round on scooters." if cured else \
			"They had heard it on the radio, and most of them found a door with a lock. For nine nights Lulu read their names, in the order in which they rang."
	if f("a4_ko_left"):
		out += (" " if out != "" else "") + ("Commander Ko and four men knock at the lab with a day to spare. They have left their rifles outside, in a row." if cured else
			"Commander Ko found his door: a bank's vault in Banqiao. The five of them went in on a Thursday, with a pack of cards. He left the key outside.")
	return out if out != "" else "Nobody who boarded with a blue band is on any list."


func _wu() -> String:
	if route == &"stay" and good:
		return "Months later the shutter of the FamiWay in Lane A goes up. Mr. Wu is the first in. He puts the money for a tea on the counter, and then for another."
	if f("a3_wu_dose"):
		return "Mr. Wu had his week. He rang Tokyo every evening of it. On the sixth he told his daughter the truth, and on the seventh they talked about her wedding, and the rain."
	if f("a3_wu_told"):
		return "Mr. Wu had two days. He spent the first one on the telephone and the second one by the sea, in a hut with a lock on it, which he had asked for."
	return "Mr. Wu felt wonderful. He said so to everybody."


func _keelung() -> String:
	var out := ""
	if f("a4_night_done"):
		out = "The 103 runs again in April, from the station to Badouzi. On the first morning a colonel of the coast guard rides it to the last stop, and says thank you to the driver."
	if f("a3_kuan_told"):
		out += (" " if out != "" else "") + "Boss Fei keeps a chair by the stores that nobody sits on."
	elif f("a3_kuan_untold"):
		out += (" " if out != "" else "") + "Boss Fei has a picture of Zhen in his office, and will not say what he wants it for."
	return out

func _hui(away: bool) -> String:
	if f("a4_stays_hui"):
		return "Ah-Hui stays behind at the dock, because Zhen chose so. She goes home to Lane A and opens the shop. She does not wave."
	if !f("a1_hui_met"):
		return "The breakfast shop across Lane A stays shuttered. No one knows what became of her."
	var jun := " and Jun" if f("a2_jun_alive") else ""
	if f("a2_jun_found") and !f("a2_jun_alive"):
		return "Ah-Hui buries her son in the hospital garden before she leaves. She never sells betel nut again."
	if !away:
		return "Ah-Hui%s reopen the breakfast shop to feed the lab's volunteers. She charges them anyway." % jun
	return ("Ah-Hui%s get off the island. Within a month she is frying turnip cakes for the other evacuees, and charging them." % jun) if good else \
		("Ah-Hui%s are turned back at the last moment, and go home to Lane A to wait for the next ship." % jun)


func _kao() -> String:
	if !f("a1_kao"):
		return "The building's old security guard is never found. His red stool is still by the gate."
	if route == NIGHT_SHIFT and f("a1_kao_pills_done") and !f("a4_stays_kao"):
		return "Uncle Kao did not go either. He had never said that he would. In the evenings he walks over to Lane A for a tea egg, and complains about the light."
	if f("a1_kao_pills_done"):
		return "Uncle Kao stays with his building, as he always said he would. In the spring the lights come back on, and he takes the credit."
	return "Uncle Kao stays with his building. Without his pills the winter is hard on him. His stool is still by the gate."


func _chen() -> String:
	if f("a4_stays_chen") and !f("a3_chen_hold_shut"):
		return "Captain Chen gave his place to someone with more years left. He sails the Golden Harvest north alone in the spring."
	if f("a3_chen_hold_shut"):
		return "One night off Yonaguni, while the others sleep, Captain Chen opens the hold himself. He sells the boat that spring and moves to Nantou, the one county in Taiwan without a coast." if route == &"boat" else \
			"Captain Chen takes the Golden Harvest out alone on the next high tide, with the hold shut. On still nights the coast guard hears hammering out beyond Keelung, and never finds a boat."
	if route == &"boat":
		return "Captain Chen brings the Golden Harvest home to Keelung's fish market in March, and sings the whole way in." if good else \
			"Captain Chen brings the boat home. He sells her that spring and never goes to sea again."
	if f("a3_chen_hold_open"):
		return "Captain Chen takes the Golden Harvest north on the next high tide. A postcard from Yonaguni arrives in December, with no message on it: only four names, and the last line of a song."
	return "Captain Chen takes the Golden Harvest north alone on the next high tide. A postcard from Yonaguni arrives in December."


func _lin() -> String:
	if f("a4_stays_lin"):
		return "Dr. Lin stayed, as she asked. She is at the Nangang lab when the coast guard comes, and she tells them everything." if f("a4_final_volunteer") else \
			"Dr. Lin is left on the dock. Penglai's lawyers find her before the coast guard does."
	if f("a2_lin_given"):
		return "Penglai Security took Dr. Lin. She was not seen again."
	if f("a2_lin_witness"):
		return "Dr. Lin testifies for the coast guard, for eleven days. Every word of it is broadcast."
	if route == &"stay":
		return "Dr. Lin makes PB-7C from Zhen's blood, batch after batch. She does not sleep much." if good else \
			"Dr. Lin's cure works on Zhen alone. She keeps trying."
	if route == NIGHT_SHIFT:
		return "Dr. Lin leaves without Zhen. She has left him a cool-box, and a page of instructions in very small writing. She carries her notes in a waterproof bag and never lets it out of her sight."
	return "Dr. Lin leaves with Zhen. She carries her notes in a waterproof bag and never lets it out of her sight."


func _penglai() -> String:
	var victor := "Victor Tsai sold Zhen's blood in Singapore." if f("a4_victor_deal") else \
		("Victor Tsai stands trial in Keelung." if f("a4_victor_arrested") else
		"Victor Tsai counted to ten. He had always been able to add." if f("a4_victor_turned") else
		("Victor Tsai died on the last night." if f("a4_victor_killed") or f("a4_victor_left") else "Victor Tsai is not found."))
	return ("Penglai Biomedical is exposed: twice warned, twice it kept going. " if exposed else "Penglai Biomedical's story is never told in full. ") + victor
