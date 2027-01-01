"""Work package generator (WP-000 onwards): renders documentation/work_packages/WP-*.md, the register
(documentation/roadmap/WORK_PACKAGE_REGISTER.md) and the dependency map from the data in this folder.
- wp_data_a/b/c/d.py: detailed packages, one wp(...) call each (add or edit entries there; wp_data_c.py has the
  recent ones, wp_data_d.py the critical review's, WP-256 to WP-280). overrides.py: plan revisions. OUTLINE (below): outline-only packages for the register.
- Usage, from the project root:
    rm documentation/work_packages/*.md && python3 tools/wpgen/render.py documentation
  It prints "ok <count>" and the packages that have no detailed entry yet.
(Moved here from a session's /tmp at checkpoint 0111, so it travels with the project.)"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
import wp_data_a
import wp_data_b  # noqa: F401  (registers WP-021..043)
import overrides  # noqa: F401  (plan revision 1, WP-103)
import wp_data_c  # noqa: F401  (plan revision 2, M2 planning)
import wp_data_d  # noqa: F401  (the critical review's fixes, D-330)
from wp_data_a import WPS

OUT = sys.argv[1]
WPDIR = os.path.join(OUT, "work_packages")
os.makedirs(WPDIR, exist_ok=True)

PHASES = {
 "P0": "Project audit and management system", "P1": "Project foundation, tooling and free roam", "P2": "First-person player and assets",
 "P3": "Interaction with the EFT player", "P4": "Items, inventory and loot", "P5": "Combat foundation", "P6": "Infected AI",
 "P7": "Survival systems", "P29": "Serum powers", "P30": "Convenience stores", "P8": "Xinyi South district (first playable area, on the Taipei 101 map)", "P9": "Mission framework",
 "P10": "MVP integration and sign-off", "P11": "Safehouse and crafting", "P12": "Taipei 101 gameplay integration",
 "P13": "Survivors and factions", "P14": "Vehicles", "P15": "Regional structure and travel", "P16": "World simulation",
 "P17": "Story and narrative systems", "P18": "Taipei region completion", "P19": "New Taipei region", "P20": "Keelung region (harbour and finale)",
 "P21": "Hualien region (cancelled, D-104)", "P22": "Kaohsiung region (cancelled, D-104)", "P23": "Endgame and escape", "P24": "Progression and customisation",
 "P25": "Audio and visual polish", "P26": "Optimisation and performance", "P27": "Full-game testing and accessibility",
 "P28": "Release preparation",
}

# Outline work packages: register-level definition; a detailed file is written when the package becomes
# next in line (refinement step in AI_SESSION_PROTOCOL.md).
OUTLINE = [
 ("WP-124", "Store variants: night market, suburban, harbour", "P30", "P2", "L", "M3", ["WP-114"],
  "Further convenience-store layouts from the kit: night market (narrow, heavy signage), suburban (New Taipei, parking), harbour-front (Keelung; D-104 replaced the rural roadside store). Split from WP-114 (M2 planning). EPIC: one package per variant.",
  "Each variant generated from data with brand, loot and test; screenshots."),
 # id, title, phase, priority, size, milestone, deps, scope, acceptance
 ("WP-105", "Serum powers framework", "P29", "P1", "M", "M2", ["WP-007", "WP-016", "WP-031"],
  "Serum resource (meter refilled by serum vials), power slots, `power_use`/`power_cycle`, cooldowns and costs, left-hand cast in first person (arms from WP-007), HUD meter and selection wheel, data-driven PowerDefinition; respects free roam.",
  "A test power can be equipped, cast, consumes serum, cools down and persists in saves; tests."),
 ("WP-106", "First power: Neural Shock", "P29", "P1", "M", "M2", ["WP-105", "WP-024"],
  "Bioelectric burst from the left hand: stuns infected, chains through water/rain puddles, short-circuits electronics (lifts, alarms, doors); loud noise event.",
  "Stun, chaining in water and device interaction work; tests."),
 ("WP-107", "Serum and infection coupling", "P29", "P1", "S", "M2", ["WP-105", "WP-031"],
  "Power use raises infection exposure; serum doses lower it temporarily; high exposure boosts power strength but worsens symptoms (risk/reward). Values PROPOSED until play-tested.",
  "Coupling behaves as documented; never forces a game over; tests."),
 ("WP-108", "Additional powers", "P29", "P2", "L", "M3", ["WP-106", "WP-107"],
  "Lure Scream (pheromone call that draws or repels infected), Hive Sense (see infected through walls briefly), Brute Shove (heavy knockback), Regenerate (heal at exposure cost), Puppet (temporarily turn an infected against others). EPIC: one package per power.",
  "Each power has a test and a distinct tactical use."),
 ("WP-109", "Power upgrades and lab formulas", "P29", "P2", "M", "M3", ["WP-108", "WP-069"],
  "Upgrade tiers bought with rare serum samples found at lab sites across regions; formulas as collectible research notes; ties power progression to exploration.",
  "Upgrades persist and change power behaviour; tests."),
 ("WP-110", "Expanded improvised arsenal", "P5", "P1", "L", "M2", ["WP-019"],
  "More Taiwan-flavoured weapons: wok (bash and block), bamboo spear, MRT emergency hammer, fire extinguisher (bash, spray to stagger), golf umbrella; ranged: beehive firework launcher (Yanshui-style rocket rack: spread, fire, very loud lure), speargun, flare gun, PVC air cannon firing rebar; rare firearms: police shotgun, gang pistols from KTV/club hideouts. EPIC: split melee / ranged / firearms.",
  "Every weapon has a distinct role, data, model from the catalog and a test."),
 ("WP-111", "Throwables and distractions", "P5", "P1", "M", "M2", ["WP-017", "WP-018"],
  "Firecracker strings (lure infected), butane canister (explodes when shot or lit), Kaoliang cocktail (sorghum-liquor fire bomb), bottles/bricks/mahjong tiles (noise distraction); throw arc preview.",
  "Throwables create the documented noise/fire/damage; infected react; tests."),
 ("WP-114", "7GO downtown reference store and store variants", "P30", "P1", "L", "M2", ["WP-033"],
  "7GO downtown store on the Xinyi Rd street front of Xinyi South (M2); then variants as layouts: residential, night market (narrow, heavy signage), suburban (parking), rural roadside (EPIC, one package per variant, M3).",
  "Each variant generated from data with brand, loot and test; screenshots."),
 ("WP-115", "Store power and appliances", "P30", "P1", "M", "M2", ["WP-033", "WP-017", "WP-028"],
  "Breaker in the back room (backup generator fuel or district grid), lights, fridges (fresh food spoilage over in-game days without power), microwave (heats meals; 30 s countdown ending in a loud beep), coffee (fatigue), hot food station, hot water (noodles), automatic sliding doors (stuck when unpowered: pry or smash; powered: chime noise; manual switch). Store state saved.",
  "Each appliance tested; noise events emitted; spoilage persists; free roam has no spawns."),
 ("WP-116", "Store kiosk services", "P30", "P1", "M", "M2", ["WP-115", "WP-038"],
  "Kiosk UI (7GO 'GO Station', FamiWay 'FamiWay Hub' with more services): print district maps (reveal map), emergency broadcasts and news (lore), survivor request board (side missions), print transport passes and tickets used by escape routes.",
  "Services work when powered; printed items persist; tests."),
 ("WP-117", "Parcels and the parcel network", "P30", "P2", "M", "M3", ["WP-033", "WP-118"],
  "Parcel shelves with random loot; tracking slips in the world pointing to specific parcels (small quests); sending items between restored stores (shared storage across outposts and regions).",
  "Parcels and network storage persist across regions; tests."),
 ("WP-118", "Store outposts", "P30", "P1", "M", "M3", ["WP-115", "WP-044", "WP-063"],
  "Clear a store, restore power and secure doors to claim it as an outpost: save point, rest, network storage access, fast travel between outposts; no spawns inside; FamiWay seating gives a rest bonus.",
  "Claiming, saving, resting and fast travel work and persist; tests."),
 ("WP-119", "ATM, cash, loyalty points and collectibles", "P30", "P2", "M", "M3", ["WP-116", "WP-056"],
  "ATM (loud break-in, or quiet use with power and a bank card) giving cash for survivor traders; receipts give loyalty points redeemable at kiosks; collectible magnet/sticker sets with rewards.",
  "Cash, points and collectibles persist; trader accepts cash; tests."),
 ("WP-120", "Survivor clerks: store traders", "P30", "P2", "M", "M3", ["WP-052", "WP-056", "WP-118"],
  "Some stores are run by a surviving clerk: trading, rumours, quests; their store state (stock, safety) changes with world events.",
  "A clerk store can be found, traded with and persists; tests."),
 ("WP-121", "Input rebinding screen and control options", "P1", "P1", "M", "M3", ["WP-002"],
  "Replace the upstream 'Coming soon' Bindings tab: list actions by group (game/core/controls.gd), rebind keyboard/mouse and gamepad, conflict warnings inside the gameplay group, reset to defaults, save/load to user settings; options for crouch toggle/hold, aim toggle/hold, invert Y, gamepad sensitivity; hints update through InputLabels.",
  "Every gameplay action can be rebound and persists across restarts; conflicts are reported; tests."),
 ("WP-044", "Safehouse storage, resting and sleep time skip", "P11", "P1", "M", "M2", ["WP-035", "WP-030", "WP-041"],
  "Bed: sleep until a chosen hour (time skip via EnvironmentController), restores fatigue/health partially, autosaves; shared storage across safehouses (decide).",
  "Sleeping advances time, restores values, autosaves; tests."),
 ("WP-045", "Crafting system and workbench", "P11", "P1", "M", "M2", ["WP-011", "WP-014"],
  "Data-driven recipes (inputs, tools, output, time), workbench interaction, crafting UI tab; seed recipes (bandage, barricade planks, molotov placeholder, improvised spear).",
  "Recipes craft from inventory and storage; includes weapon mods (nails on bat, taped blade, electrified pipe); tests."),
 ("WP-046", "Safehouse upgrades", "P11", "P2", "M", "M3", ["WP-045"],
  "Upgrade tiers (rain collector, generator lights, reinforced door, medical station) consuming materials; effects on systems.",
  "Upgrades persist and apply effects; tests."),
 ("WP-048", "Navigation and infected in Taipei 101 streamed floors", "P12", "P1", "L", "M2", ["WP-025", "WP-047"],
  "Navmesh per generated floor (bake on build or prebuilt), spawn zones registered by the floor streamer, infected unloaded with floors, stair and lift behaviour for AI (AI do not ride lifts at first); removes the MVP barricades on the tower entrances.",
  "Infected spawn, path and despawn correctly on streamed floors; tests. EPIC: split into floors vs mall/parking if needed."),
 ("WP-049", "Taipei 101 power and access gameplay", "P12", "P1", "M", "M2", ["WP-047", "WP-038"],
  "Lifts need power (restore a generator), keycards for restricted lifts, fire stairs usable (currently locked doors), blocked floors.",
  "Access rules work and persist; tests."),
 ("WP-050", "Taipei 101 loot and missions", "P12", "P1", "M", "M2", ["WP-049", "WP-015", "WP-039"],
  "Loot tables for mall/offices/restaurants/observatory, two missions (e.g. reach the 89F radio; recover medical supplies from the mall).",
  "Missions completable; tests."),
 ("WP-051", "Taipei 101 streaming performance", "P12", "P1", "M", "M2", ["WP-047"],
  "Remove floor-build hitches (incremental or threaded building), reduce draw calls (merge labels, batch props), measure on real hardware if available.",
  "No floor build over 16 ms on the main thread (test machine); documented GPU numbers or a stated gap."),
 ("WP-052", "Survivor NPC base", "P13", "P1", "M", "M2", ["WP-023", "WP-016"],
  "Non-hostile humanoid NPC using AIAgent: idle, follow, wait, flee, fight infected (basic), interact prompt.",
  "Survivor follows/waits on command and survives basic encounters; tests."),
 ("WP-053", "Dialogue system", "P13", "P1", "M", "M2", ["WP-038"],
  "Data-driven dialogue trees (lines, choices, conditions on flags/items/missions, actions), dialogue UI, localisation-ready strings.",
  "Dialogue plays, branches and triggers actions; tests."),
 ("WP-054", "Survivor recruitment and safehouse roles", "P13", "P2", "M", "M3", ["WP-052", "WP-053", "WP-044"],
  "Recruit conditions, assign roles (medic, crafter, scavenger, mechanic, informant), passive benefits, needs (food).",
  "Roles give documented effects; persisted; tests."),
 ("WP-055", "Factions and reputation", "P13", "P2", "M", "M3", ["WP-053"],
  "Faction definitions, reputation values changed by actions/missions, hostility thresholds, faction-gated missions.",
  "Reputation changes behaviour and mission availability; tests."),
 ("WP-056", "Trading", "P13", "P2", "S", "M3", ["WP-055", "WP-014"],
  "Barter UI with survivors/traders using item value and reputation modifiers.",
  "Trades balance by value; tests."),
 ("WP-057", "Drivable car", "P14", "P1", "L", "M2", ["WP-005"],
  "One car on VehicleBody3D: enter/exit interaction, first-person cockpit camera (third-person chase camera optional), handbrake, collisions; works in Xinyi South and Xinyi.",
  "Car drives reliably on streets; enter/exit safe; tests."),
 ("WP-058", "Vehicle fuel, damage and repair", "P14", "P1", "M", "M3", ["WP-057", "WP-011"],
  "Fuel consumption and refuelling (jerry cans, stations), damage zones (engine, tyres), repair with parts/tools.",
  "Values persist and affect driving; tests."),
 ("WP-059", "Vehicle storage and persistence", "P14", "P2", "S", "M3", ["WP-057", "WP-041"],
  "Boot inventory, vehicle positions and state saved per region.",
  "Round-trip save/load of vehicles; tests."),
 ("WP-060", "Scooter and motorcycle", "P14", "P2", "M", "M3", ["WP-057"],
  "Two-wheeler driving model (lean, balance assist), Taiwan scooter visuals.",
  "Scooter rideable; tests."),
 ("WP-061", "Vehicle and infected interaction", "P14", "P2", "S", "M3", ["WP-057", "WP-024"],
  "Ramming damage, infected clinging/blocking, noise from engines and horns.",
  "Interactions work; tests."),
 ("WP-062", "Region architecture and region manager", "P15", "P1", "L", "M3", ["WP-041"],
  "Region scenes (WorldRoot + WorldStreamer sections), region data (threat, spawn tables, loot modifiers), region manager, interiors separated from exteriors; generalise the Taipei region scene from WP-001. EPIC: split into architecture vs content conversion.",
  "The Taipei region (Xinyi South, Xinyi, Taipei 101) runs as a region under the region manager; tests."),
 ("WP-063", "Travel between regions", "P15", "P1", "M", "M3", ["WP-062", "WP-057"],
  "Exit points on roads, travel confirmation, travel time and risk events, arrival connectors; vehicle required for some routes.",
  "Travel works both ways with state preserved; tests."),
 ("WP-064", "World map UI", "P15", "P2", "M", "M3", ["WP-062"],
  "Map screen with discovered locations, safehouses, mission markers, region overview.",
  "Map shows correct data; tests."),
 ("WP-065", "Cross-region persistence", "P15", "P1", "M", "M3", ["WP-062", "WP-041"],
  "Per-region state (containers, infected cleared, vehicles, doors) saved and restored; save size checks.",
  "State survives region changes and restarts; tests."),
 ("WP-066", "Weather system", "P16", "P2", "M", "M3", ["WP-062"],
  "Rain, fog, typhoon storms with EnvironmentController presets; visibility and noise modifiers for AI; wet surfaces.",
  "Weather cycles and affects perception; tests."),
 ("WP-067", "World events", "P16", "P2", "M", "M3", ["WP-062", "WP-038"],
  "Event scheduler: distress calls, supply drops, infected migrations, radio transmissions, abandoned vehicles.",
  "Events trigger by rules and resolve; tests."),
 ("WP-068", "Regional threat levels", "P16", "P2", "S", "M3", ["WP-062", "WP-025", "WP-015"],
  "Threat value per region affecting spawns, loot and mission conditions; changes with story progress.",
  "Threat changes measurable outputs; tests."),
 ("WP-069", "Narrative bible and story outline", "P17", "P1", "M", "M3", ["WP-000"],
  "Document: protagonist (proposal: a night-shift clerk at the Xinyi South FamiWay, CONVENIENCE_STORES.md section 7), outbreak origin (the lab and its serum, D-025), characters, factions, acts, mission list per region, lab sites per region, endings. Needs user approval before content work.",
  "User-approved document in documentation/project/."),
 ("WP-070", "Notes, radio and phone discovery system", "P17", "P2", "M", "M3", ["WP-038"],
  "Collectible documents, radio broadcasts by frequency/time, phone messages; journal UI.",
  "Discoverables appear in the journal and can trigger missions; tests."),
 ("WP-071", "Act 1 story missions", "P17", "P1", "L", "M3", ["WP-069", "WP-040", "WP-053"],
  "Implement Act 1 (The Collapse) per the approved outline. EPIC: split per mission.",
  "Act 1 completable; tests per mission."),
 ("WP-072", "MRT station and underground passages", "P18", "P2", "L", "M3", ["WP-062"],
  "Taipei City Hall-style station (invented name), concourse, platforms, tunnels linking to the mall. EPIC.",
  "Explorable, navigable, streamed; tests."),
 ("WP-073", "Night market", "P18", "P2", "M", "M3", ["WP-062"],
  "Market street with stalls, dense loot and ambush encounters.", "Explorable; tests."),
 ("WP-074", "Hospital", "P18", "P2", "L", "M3", ["WP-062"],
  "Multi-storey hospital with high-value medical loot and dangerous interiors. EPIC.", "Explorable; tests."),
 ("WP-075", "Residential district", "P18", "P2", "M", "M3", ["WP-062"],
  "Apartment blocks, lanes, small temples, parking garages using the interior kit.", "Explorable; tests."),
 ("WP-076", "Taipei region missions and completion", "P18", "P1", "L", "M3", ["WP-071", "WP-072", "WP-073", "WP-074", "WP-075"],
  "Act 2 Taipei missions, region polish and exit to New Taipei. EPIC.", "Region complete per checklist."),
 ("WP-077", "New Taipei: blockout and points of interest", "P19", "P2", "L", "M3", ["WP-062"],
  "Suburban streets, school, warehouses, small hospital, hillside settlement, road tunnel. EPIC.", "Explorable region; tests."),
 ("WP-078", "New Taipei: survivor community", "P19", "P2", "M", "M3", ["WP-077", "WP-054"],
  "Community hub with traders, recruitable survivors, faction intro.", "Hub functional; tests."),
 ("WP-079", "New Taipei: missions", "P19", "P2", "L", "M3", ["WP-078", "WP-063"],
  "Vehicle-related missions and complex encounters. EPIC.", "Missions completable."),
 ("WP-080", "Keelung: harbour, port and hillside town", "P20", "P2", "L", "M4", ["WP-062"],
  "Keelung (D-104): harbour basin, container terminal and passenger ferry pier, Miaokou night-market lanes, hillside stair streets, the harbour-front fort; reached from Taipei by the expressway and its tunnel. EPIC.", "Explorable region."),
 ("WP-081", "Keelung: factions at the port", "P20", "P2", "M", "M4", ["WP-080", "WP-055"],
  "Groups competing for the last ships: port workers, a military checkpoint, a smugglers' crew; territory and hostile human encounters (needs human-enemy combat AI - may add a WP).", "Content playable."),
 ("WP-082", "Keelung: final missions", "P20", "P2", "L", "M4", ["WP-081", "WP-088"],
  "Endgame missions and encounters for the escape routes that leave from Greater Taipei. EPIC.", "Missions completable."),
 ("WP-083", "Hualien: terrain, mountain roads and tunnels", "P21", "P2", "L", "-", [],
  "CANCELLED (D-104: the game is set in Greater Taipei).", "-"),
 ("WP-084", "Hualien: villages and wilderness survival", "P21", "P2", "M", "-", [],
  "CANCELLED (D-104).", "-"),
 ("WP-085", "Hualien: missions", "P21", "P2", "M", "-", [],
  "CANCELLED (D-104).", "-"),
 ("WP-086", "Kaohsiung: harbour and industrial region", "P22", "P2", "L", "-", [],
  "CANCELLED (D-104: the harbour finale moved to Keelung, WP-080).", "-"),
 ("WP-087", "Kaohsiung: final missions", "P22", "P2", "L", "-", [],
  "CANCELLED (D-104: the final missions moved to Keelung, WP-082).", "-"),
 ("WP-088", "Escape route system", "P23", "P1", "M", "M4", ["WP-038", "WP-062"],
  "Escape routes off the island from Greater Taipei (D-104; final list in the narrative bible: e.g. a ship from Keelung, a fishing boat from the north coast, a flight from Songshan airport, a military evacuation) with requirement chains tracked by missions.", "Routes selectable and completable; tests."),
 ("WP-089", "Endings and epilogues", "P23", "P1", "M", "M4", ["WP-088", "WP-055"],
  "Ending evaluation from route, survivors, decisions; epilogue sequences.", "Every ending reachable in tests."),
 ("WP-090", "Skills and character progression", "P24", "P2", "M", "M4", ["WP-018", "WP-029", "WP-045"],
  "Endurance, scavenging, weapon handling, melee, crafting, medical; small, noticeable effects.", "Skills apply documented modifiers; tests."),
 ("WP-091", "Character appearance and clothing customisation", "P24", "P3", "M", "M4", ["WP-006", "WP-013"],
  "First person: arms/gloves/sleeves appearance and clothing items as equipment with stats; full-body appearance only if a mirror/cutscene need appears.", "Customisation persists; tests."),
 ("WP-092", "Audio pass", "P25", "P1", "L", "M5", ["WP-062"],
  "Ambience per area, footsteps per surface, infected vocalisations, weapons, interior/exterior reverb buses. EPIC.", "Audio checklist complete."),
 ("WP-093", "Visual pass", "P25", "P1", "L", "M5", ["WP-062"],
  "Lighting, materials, VFX, decals, weather visuals; art replacement for blockouts. EPIC.", "Visual checklist complete."),
 ("WP-094", "Music and radio content", "P25", "P2", "M", "M5", ["WP-070"],
  "Music system with tension states; radio broadcast content.", "Content integrated."),
 ("WP-095", "Profiling tools and performance budgets", "P26", "P1", "M", "M3", ["WP-003"],
  "Automated perf captures per region, budgets (draw calls, primitives, AI ms, memory) in TESTING_STRATEGY.md, CI-style report.", "Budgets documented and measured."),
 ("WP-096", "Optimisation pass", "P26", "P1", "L", "M5", ["WP-095"],
  "Fix budget violations: LOD, occlusion, batching, AI LOD, streaming. EPIC.", "All regions within budgets on target hardware."),
 ("WP-097", "Full-game test plan and automated playthroughs", "P27", "P1", "L", "M5", ["WP-089"],
  "Test plan, automated route tests per region, save compatibility tests, soak tests.", "Plan executed; results logged."),
 ("WP-098", "Accessibility, settings and controller support", "P27", "P1", "M", "M5", ["WP-002"],
  "Subtitles, colour-blind safe HUD, motion/visual effect toggles, full gamepad UI, difficulty options.", "Checklist met."),
 ("WP-099", "Export pipelines and platform builds", "P28", "P1", "M", "M6", ["WP-096"],
  "Export presets (Windows/Linux, others if decided), build scripts, version stamping.", "Builds run on clean machines."),
 ("WP-100", "Licensing and credits compliance", "P28", "P0", "S", "M6", ["WP-004"],
  "Audit every asset/addon licence (COGITO MIT, Kenney CC0, fonts OFL, character assets), credits screen; legal review of fictional brand names and logos (7GO, FamiWay, Penglai Biomedical) against real trade marks (D-027).", "Every third-party asset has a recorded licence."),
 ("WP-101", "Release candidate and launch checklist", "P28", "P0", "M", "M6", ["WP-097", "WP-099", "WP-100", "WP-146", "WP-151", "WP-161", "WP-163", "WP-165", "WP-166"],
  "RC build, regression suite, launch checklist, store materials as decided. D-212: the hardware run is on the user's Mac (WP-146); the Windows run is deferred (no Windows PC). Needs the build tooling back (WP-151, KI-050).", "Checklist complete; user sign-off."),
]

STATUS_ORDER = ["NOT STARTED", "PLANNED", "IN PROGRESS", "IMPLEMENTED", "TESTED", "COMPLETE", "BLOCKED", "NEEDS REWORK", "CANCELLED"]

LAST_CHECK_OLD = 'Full suite: `tools/qa/run_checks.sh <godot>` must end with ALL CHECKS PASSED (or failures recorded as pre-existing known issues).'
LAST_CHECK = 'When done: `tools/qa/qa.sh quick` with these tests and those round them; the full QA only when the owner asks (D-307).'

def bullets(items):
    return "\n".join(f"- {x}" for x in items) if items else "- None."

def numbered(items):
    return "\n".join(f"{i+1}. {x}" for i, x in enumerate(items))

def wp_file(w):
    deps = ", ".join(w["deps"]) if w["deps"] else "None"
    return f"""# {w['id']}: {w['title']}

| Field | Value |
|---|---|
| ID | {w['id']} |
| Phase | {w['phase']} - {PHASES[w['phase']]} |
| Priority | {w['priority']} |
| Status | {w['status']} |
| Estimated scope | {w['size']} (S: under ~300 lines of code, M: one full session, L: may need splitting) |
| Milestone | {w['milestone']} |
| Dependencies | {deps} |

## 1. Objective
{w['objective']}

## 2. Existing project context
{w['context']}

## 3. Relevant files and systems
{bullets(['`' + f + '`' if not f.startswith('`') and ' ' not in f.split(',')[0] else f for f in w['files']])}

## 4. Prerequisites
{bullets(w['prereqs'])}

## 5. Exact scope
{bullets(w['scope'])}

## 6. Explicitly excluded
{bullets(w['excluded'])}

## 7. Implementation steps
{numbered(w['steps'])}
{len(w['steps'])+1}. Update documentation and produce a checkpoint as required by `documentation/development/AI_SESSION_PROTOCOL.md`.

## 8. Files expected to be created or modified
{bullets(w['expected'])}

## 9. Technical requirements
{bullets(w['tech'] + ['Follow `documentation/development/DEVELOPMENT_RULES.md` and `QUALITY_STANDARDS.md`.'])}

## 10. Acceptance criteria
{bullets(w['acceptance'])}

## 11. Testing procedure
{bullets(w['testing'] + [LAST_CHECK_OLD if w['id'] < 'WP-237' else LAST_CHECK])}

## 12. Potential risks
{bullets(w['risks'])}

## 13. Dependencies
{bullets([d + (' - must be COMPLETE before starting' if d.startswith('WP-') else '') for d in w['deps']])}

## 14. Completion evidence
{w['evidence']}

## 15. Follow-up work packages
{bullets(w['followups'])}

## Completion record
{("Completed in checkpoint " + w.get('completed_in', '0001') + " (2026-12-05). See DEVELOPMENT_LOG.md.") if w['status'] == 'COMPLETE' else "Not completed. When completing, record: checkpoint number, date, files changed, tests run with results, deviations from this plan, and for a P0 package or a player-journey change the independent check (AI_SESSION_PROTOCOL.md step E.8)."}
"""

for w in WPS:
    with open(os.path.join(WPDIR, w["id"] + ".md"), "w") as f:
        f.write(wp_file(w))

# ---------- register
allwps = []
for w in WPS:
    allwps.append(dict(completed_in=w.get("completed_in", "0001"), id=w["id"], title=w["title"], phase=w["phase"], priority=w["priority"], status=w["status"], size=w["size"],
                       milestone=w["milestone"], deps=w["deps"], deliver="; ".join(w["expected"][:3]) + ("; ..." if len(w["expected"]) > 3 else ""),
                       accept=" ".join(w["acceptance"][:2]), tests="; ".join(w["testing"][:2]), detailed=True))
for o in [o for o in OUTLINE if o[0] not in {w["id"] for w in WPS}]:
    allwps.append(dict(id=o[0], title=o[1], phase=o[2], priority=o[3], status="CANCELLED" if o[7].startswith("CANCELLED") else "PLANNED", size=o[4], milestone=o[5], deps=o[6],
                       deliver=o[7], accept=o[8], tests="Automated test(s) named test_eft_*.gd plus full QA suite", detailed=False))
allwps.sort(key=lambda x: int(x["id"][3:]))
BY = {w["id"]: w for w in allwps}

lines = ["# Work package register", "",
 "Master list of every work package. **Status values:** NOT STARTED, PLANNED, IN PROGRESS, IMPLEMENTED, TESTED, COMPLETE, BLOCKED, NEEDS REWORK, CANCELLED (kept for the record; IDs are never reused).",
 "", "- **Detailed** packages have a file in `documentation/work_packages/` with all 19 sections and status NOT STARTED (ready) or BLOCKED.",
 "- **Outline** packages (status PLANNED) are defined here only. Before an outline package is started, the session must write its detailed file from `templates/WORK_PACKAGE_TEMPLATE.md` (refinement step, AI_SESSION_PROTOCOL.md step B) and, if it is marked EPIC or too large, split it into new IDs (next free ID; never reuse an ID).",
 "- **Priority:** P0 = on the MVP critical path or release-blocking; P1 = needed for the Vertical Slice/Alpha; P2 = needed for Beta/Release; P3 = optional.",
 "- **Scope:** S = small (under ~300 lines), M = one full session, L = large; split before starting if it will not fit one session.",
 "- **Completion evidence** is recorded in the detailed file's 'Completion record' and in `progress/DEVELOPMENT_LOG.md`.", "",
 f"Total: {len(allwps)} work packages ({sum(1 for w in allwps if w['detailed'])} detailed, {sum(1 for w in allwps if not w['detailed'])} outline).", ""]
for ph in PHASES:
    group = [w for w in allwps if w["phase"] == ph]
    if not group:
        continue
    lines += [f"## {ph}: {PHASES[ph]}", "",
              "| ID | Name | Priority | Status | Scope | Milestone | Dependencies | Deliverables | Acceptance criteria | Tests | Evidence |",
              "|---|---|---|---|---|---|---|---|---|---|---|"]
    for w in group:
        name = f"[{w['title']}](../work_packages/{w['id']}.md)" if w["detailed"] else w["title"] + " *(outline)*"
        ev = ("Checkpoint " + w.get("completed_in", "0001") + "; DEVELOPMENT_LOG.md") if w["status"] == "COMPLETE" else "-"
        deps = ", ".join(w["deps"]) or "-"
        lines.append(f"| {w['id']} | {name} | {w['priority']} | {w['status']} | {w['size']} | {w['milestone']} | {deps} | {w['deliver'].replace('|','/')} | {w['accept'].replace('|','/')} | {w['tests'].replace('|','/')} | {ev} |")
    lines.append("")
open(os.path.join(OUT, "roadmap", "WORK_PACKAGE_REGISTER.md"), "w").write("\n".join(lines) + "\n")

# ---------- dependency map + critical path
def longest_path(target):
    memo = {}
    def lp(i):
        if i in memo:
            return memo[i]
        best = [i]
        for d in BY[i]["deps"]:
            if d in BY:
                p = lp(d) + [i]
                if len(p) > len(best):
                    best = p
        memo[i] = best
        return best
    return lp(target)

crit = longest_path("WP-043")
dm = ["# Dependency map", "",
 "Generated from the work package register at checkpoint 0002; keep it in sync when dependencies change (the register is authoritative).", "",
 "## MVP critical path (longest dependency chain to WP-043)", "", " -> ".join(crit), "",
 "Every package on this chain delays the MVP if it slips. The asset chain WP-004 (CC0 assets; downloads may need the user to upload files) -> WP-006 -> WP-021 is the earliest schedule risk.", "",
 "## Dependency graph (Mermaid)", "", "Renders on GitHub and in most Markdown viewers. MVP (M1) packages only; later packages are listed below as text.", "", "```mermaid", "graph LR"]
for w in allwps:
    if w["milestone"] in ("M0", "M1"):
        for d in w["deps"]:
            if d in BY:
                dm.append(f"  {d.replace('-', '')}[{d}] --> {w['id'].replace('-', '')}[{w['id']}]")
dm += ["```", "", "## Full dependency list", "", "| Work package | Depends on | Required by |", "|---|---|---|"]
for w in allwps:
    req = [x["id"] for x in allwps if w["id"] in x["deps"]]
    other = [d for d in w["deps"] if d not in BY]
    deps = ", ".join([d for d in w["deps"] if d in BY] + other) or "-"
    dm.append(f"| {w['id']} {w['title']} | {deps} | {', '.join(req) or '-'} |")
dm += ["", "## Parallel work", "",
 "After WP-001, these chains are independent and can be done in any order (one package per session):",
 "- Player: WP-104 (free roam), WP-005 -> WP-007 -> WP-009; assets WP-004 -> WP-006.",
 "- Items: WP-011 -> WP-012 -> WP-013 -> WP-014 -> WP-015.",
 "- Combat/AI foundations: WP-016, WP-017, then WP-021 -> WP-022 -> WP-023.",
 "- World: WP-047 -> WP-032 -> WP-033 -> WP-034.", "- Missions: WP-038 -> WP-039."]
open(os.path.join(OUT, "roadmap", "DEPENDENCY_MAP.md"), "w").write("\n".join(dm) + "\n")

# summary for other docs
import json
json.dump({"total": len(allwps), "detailed": sum(1 for w in allwps if w['detailed']), "crit": crit,
           "by_phase": {ph: [w["id"] for w in allwps if w["phase"] == ph] for ph in PHASES}}, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "summary.json"), "w"), indent=1)
print("ok", len(allwps), crit)
