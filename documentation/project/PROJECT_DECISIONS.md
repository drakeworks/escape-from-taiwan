# Project decisions

**Purpose:** the record of significant decisions so they are not reopened without reason. Add a new entry for every architecture, data-format, dependency, performance or design decision. Never delete entries; supersede them.

**Status values:** ACCEPTED · PROPOSED (needs confirmation, usually by the user or a work package) · OPEN (undecided) · SUPERSEDED (by D-xxx) · ABANDONED.

| ID | Decision | Status | Date |
|---|---|---|---|
| D-001 | Stay on Godot 4.2.2 | ACCEPTED | 2026-12-05 |
| D-002 | Build on the Cogito-derived framework | ACCEPTED | 2026-12-05 |
| D-003 | Game code in `res://game/`; framework stays genre-neutral | ACCEPTED | 2026-12-05 |
| D-004 | Management documentation in `documentation/` | ACCEPTED | 2026-12-05 |
| D-005 | ZIP checkpoints via `tools/checkpoint/make_checkpoint.py` | ACCEPTED | 2026-12-05 |
| D-006 | Git branch `escape-from-taiwan`, one commit per work package | ACCEPTED | 2026-12-05 |
| D-007 | Headless QA harness; every work package adds tests | ACCEPTED | 2026-12-05 |
| D-008 | Third person only in gameplay (orbit + shoulder aim) | SUPERSEDED (by D-021) | 2026-12-05 |
| D-009 | Keep Taipei 101 at real scale as the Taipei centrepiece | ACCEPTED | 2026-12-05 |
| D-010 | Character and animation assets: CC0 now, swappable through an asset catalog | ACCEPTED | 2026-12-05 |
| D-011 | New third-person weapon system; COGITO wieldables not used for gameplay | SUPERSEDED (by D-022) | 2026-12-05 |
| D-012 | Missions: new MissionManager autoload + MissionDefinition resources; COGITO quests untouched | ACCEPTED (WP-038) | 2026-12-07 |
| D-013 | Fictionalised geography; invented brands and signage | ACCEPTED | 2026-12-05 |
| D-014 | Procedural generation allowed for architecture and blockouts | ACCEPTED | 2026-12-05 |
| D-015 | Single-player only | ACCEPTED | 2026-12-05 |
| D-016 | Firearms rare; improvised melee and ranged weapons are the majority | ACCEPTED | 2026-12-05 |
| D-017 | Target hardware: mid-range PC, 1080p, 60 fps | ACCEPTED | 2026-12-05 |
| D-018 | Forward+ renderer with occlusion culling | ACCEPTED | 2026-12-05 |
| D-019 | Detailed work packages for the MVP path; outline packages refined when next | ACCEPTED | 2026-12-05 |
| D-020 | `AGENTS.md` at the project root points AI agents to the protocol | ACCEPTED | 2026-12-05 |
| D-021 | First-person gameplay camera; third person/orbit only in free roam | ACCEPTED | 2026-12-05 |
| D-022 | Gameplay weapons built on COGITO wieldables, extended in `game/` | ACCEPTED | 2026-12-05 |
| D-023 | First level and starting safehouse in Xinyi South on the Taipei 101 map | ACCEPTED (exact spot PROPOSED) | 2026-12-05 |
| D-024 | Game modes: Story and Free Roam (debug, no enemies) | ACCEPTED | 2026-12-05 |
| D-025 | Serum powers from the outbreak lab (BioShock-style) | ACCEPTED (design details PROPOSED) | 2026-12-05 |
| D-026 | Taipei region scene composes the Taipei 101 parts; showcase stays separate | ACCEPTED (implemented in WP-001) | 2026-12-05 |
| D-027 | Convenience stores as a core location and service network; fictional chains 7GO and FamiWay | ACCEPTED (mechanics PROPOSED) | 2026-12-05 |
| D-028 | Control scheme: first-person FPS layout, dev keys on the F-row, documented gamepad sharing | ACCEPTED (WP-002) | 2026-12-05 |
| D-029 | Xinyi South layout; procedural helpers stay in taipei101/ for now; story play area | ACCEPTED (WP-032; layout PROPOSED for user review) | 2026-12-05 |
| D-030 | Item data by composition: EFTItemData as metadata on COGITO item resources; ItemDatabase autoload | ACCEPTED (WP-011) | 2026-12-05 |
| D-058 | Developer tools: one DevTools autoload (registry + F3 overlay + F1 console), off by project setting; F-keys only | ACCEPTED (WP-003) | 2026-12-07 |
| D-174 | WP-099, export builds: Linux and Windows presets (x86_64, pack beside the binary) versioned in the repo; json, csv and txt included (the game reads them with FileAccess); demos, COGITO's demo scenes, documentation, docs, tools and *.md left out; tools/build/build.py exports, checks the pack, ships CREDITS.md and LICENSE, writes a manifest and smoke-runs the Linux build (SmokeTest); application/config/version 0.1.0 on the menu; exports drop the developer entries, Free Roam stays. Windows not run here (Wine aborts) | ACCEPTED |
| D-175 | WP-092, the audio pass, detailed into four stages (ambience and spaces; footsteps per surface; infected voices and steps; weapons, cars, interface cues and the audio checklist). Stage 1: AmbienceDirector (autoload) picks a bed per region and site, a room bed under a roof with the outside muffled, a night layer, and the World bus's reverb by space; buses Ambience, AmbienceMuffled, World; nine generated beds | ACCEPTED |
| D-176 | WP-092 stage 2, footsteps per surface: eight surfaces (concrete, asphalt, tile, metal, wood, dirt, water, carpet) with six steps and a landing each; FootstepSurfaces resolves a foot's ray by puddle, ground overlay, MeshKit collision face key, body meta, vehicle, then roof; MeshKit records every collision face's key and its flat tops (those without collision become overlays); the player's detector uses it; landings over 3.5 m/s | ACCEPTED |
| D-177 | WP-092 stage 3, the infected's voices and steps: InfectedVoice on every infected (groans while calm, screams, snarls, hurt at most every 0.6 s, death; steps by surface every step_length), pitched per variant (InfectedSettings.voice_pitch), within 45 m (voice) and 25 m (steps), only at full detail | ACCEPTED |
| D-178 | WP-092 stage 4: WeaponAudio (swings, hits by what was struck, blocks, spray, a shot per ranged weapon, dry, reload, ricochet and soft impacts), VehicleAudio (starter, engine loop by speed and throttle, doors, crashes via DrivableCar.crashed), UiAudio (panels, missions, objectives, refusals), Voice and Ambience volume sliders, and documentation/development/AUDIO_CHECKLIST.md; WP-092 COMPLETE | ACCEPTED |
| D-179 | WP-093, the visual pass, detailed into three stages (the graphics audit of every region; combat effects: impacts by surface, blood, decals; the regions' looks by day and night and the visual checklist). Stage 1: test_eft_graphics_regions runs WP-140's audit (flicker, mipmaps, pop-in) on New Taipei, Tamsui, Keelung and Songshan; its 28 flickering pairs fixed in the builders | ACCEPTED |
| D-180 | WP-093 stage 2, combat effects: ImpactFx turns every weapon hit into a burst by what was struck (blood on flesh; sparks, splinters, splashes, dirt or dust by FootstepSurfaces' surface) and a mark (a bullet hole for a shot; blood on the ground under flesh), as pooled Decals (48) with textures drawn in code; bursts are one-shot CPU particles (16 at once); the white impact sphere is gone | ACCEPTED |
| D-181 | WP-093 stage 3, the regions' looks: every region pictured by day and night; Tamsui's old street gets iron window cages (121, some with plants or laundry) and Songshan's apron four floodlight masts (it read black at night); documentation/development/VISUAL_CHECKLIST.md records every region's light, weather, detail and audit, and the owner's checks; weather outside Taipei becomes stage 4 | ACCEPTED |
| D-182 | WP-093 stage 4, weather in every region: RegionWeather gives New Taipei, Tamsui, Keelung and Songshan (story mode) a Weather with puddles on their roads and runs their lighting on the story clock (it stood still outside Taipei); RegionManager carries the weather with the clock on a journey; Tamsui's street lamps give light. WP-093 COMPLETE | ACCEPTED |
| D-183 | WP-008, vault and climb: EFTVault, a node on the EFT player run before its physics, takes the jump key when an obstacle ahead is 0.6-1.1 m (vault over it if its top is no deeper than 0.9 m and there is floor beyond, else climb onto it) or up to 1.8 m (climb onto it), and the body fits along the way and at the end; a scripted half-second move with a camera dip and roll; it stops and goes back if something moves into the way; not on stairs, crouched, carrying, aiming, in a vehicle or out of stamina | ACCEPTED |
| D-184 | WP-061, the car and the infected: infected in the moving car's way (found with a shape query, not contacts) are hurt by speed (14 per m/s over 2.5 m/s), thrown and bleed; the car keeps 0.9 of its speed and takes no damage; the horn (sprint while driving) is a 45 m noise. Clinging infected left out | ACCEPTED |
| D-185 | WP-059, the car's boot: every car gets player storage at its back (12 slots, 20 in a truck); a car driven to another region carries the boot's contents in its Vehicles record (written on departure, kept current, saved, put back wherever the car is placed); a stowed car's boot cannot be opened | ACCEPTED |
| D-186 | WP-068, regional threat: RegionThreat = the region's authored threat + the story's effects (flags) - 0.004 per infected killed there (at most 0.25), never below 0.3; levels Low, Moderate, High, Extreme; it sets the infected budget as a region loads, is named on the travel offer, and a mission can require a region below a level (required_threat_below). Loot stays as authored | ACCEPTED |
| D-187 | WP-056, trading by standing: a trader of a faction sells 10% cheaper and pays 10% more at Friendly, 20% at Trusted; Wary and Neutral keep the base prices; the trade menu shows the standing and its effect. Ah-Kuan, the Harbour Crew's storekeeper, trades by the Crew's office in Keelung once Fei knows Zhen | ACCEPTED |
| D-188 | WP-064, the map: M (Back held) opens a full-screen map: the current region from above as a height picture made by rays straight down (built a few rows a frame, kept for the session), with Zhen, the roads out, the safehouse, claimed outposts, the district's stores once its map is printed at a kiosk, and the tracked objective; beside it Greater Taipei, each region visited or not with its threat level. The world keeps running while it is open | ACCEPTED |
| D-189 | WP-070, notes, phones and the radio: entries found once and kept as MissionManager flags (found/<id>); notes and abandoned phones placed near anchors in each region (a named node, a store's floor, a road out, never inside a road out's zone), read on a card; the mother's messages, the evidence and the lobby note made known by story flags; the radio by frequency and hour (the emergency service by day, Midnight Taipei at night once Lulu has answered), heard on the journal's new page (J after Standing and Routes); a note can offer a mission | ACCEPTED |
| D-190 | WP-066, fog and storms: two more weather states. Fog forms only in blocks starting 20:00-08:00 and cuts infected sight to 0.55; a storm (a typhoon's edge) follows rain now and then and lasts, with wind: quiet sounds carry 0.45 as far, all others 0.8, sight shortened, a darker day and a slate sky, a louder hiss; a story in progress is told once as each comes. Plain rain keeps its effects |
| D-191 | WP-067, world events: every 8 in-game hours in story mode (after the fever night) a 60% chance of an event in Zhen's region: a supply drop (a crate under the open sky in an infected zone, a day), a distress call's stash (a day), or a horde of 8 coming in at least 40 m away and walking to the far zone. Crates are marked on the map, kept in the saved global state and put back when the region loads; an opened one is gone after |
| D-192 | WP-094, music and the radio heard: a music director on the player with four synthesised loops (calm now and then, tense, combat, safe) picked from the infected near Zhen, gunshots and the safe zones, cross-faded and ducked under voices; the radio's Midnight Taipei becomes Lulu's ten voiced segments heard in order, with a song after one; the emergency service's first bulletin voiced after an attention tone; the mother's messages are her six voiced lines, played as they arrive and in the journal |
| D-193 | WP-046, safehouse upgrades: four build sites in the flat, built from materials in the pockets or the flat's storage: a rain collector (a bottle per 3 rain hours, at most 4 waiting), a generator and lights (bright lights, sleep heals 1.5 times as much), barricades (infected outside the flat no longer stop sleep), a medical station (stops bleeding, +25 health, every 12 hours) |
| D-194 | WP-090, skills: six skills that grow by doing (endurance by sprinting, scavenging by searching, weapon handling by firing, melee by hits, crafting at the bench, medical by using medicine), five levels each, 5% a level (stamina 6%): faster stamina, searches, reloads and crafting, harder blows, more healing; kept in the saved global state; listed on the journal's Standing page |
| D-195 | WP-060, the scooter: a third DrivableCar body with two wheels to see over four narrow-set physics wheels, a balance assist holding the frame level, the body leaning into turns, less steering lock at speed, gentle brakes; light and quick, quiet (18 m), a 5 L tank, storage under the seat; the rider is in the open (an infected beside a slow scooter drags him off); one in Xinyi South beside the car |
| D-196 | WP-054, the household: the story's companions living at the safehouse (Ah-Hui, Uncle Kao, Maya, Jun) get roles on the flat's whiteboard (cook, medic, guard, crafter, scavenger, mechanic, informant), each a documented passive effect; each eats one thing a day from the flat's storage, and two hungry days stop their work; kept in the saved global state |
| D-197 | WP-120, survivor clerks: Ah-Bing runs Xinyi South's 7GO from behind its counter: a trader, a rumour a day, one favour at a time; his shelves restock a little each day, take a share of a supply drop nearby, and his shutter is down for 12 hours after a horde or at Extreme threat; the store stays claimable as an outpost |
| D-198 | Full QA every 5 packages instead of 3 (amends D-096): each package still runs its own new test, the tests of the systems it touches, its load test and the import check; the full run comes with every fifth checkpoint, a milestone sign-off, or when the user asks. Next full QA with 0185 |
| D-199 | WP-119, ATM, cash, loyalty points and collectibles: NT$100 notes traders take and give at face value; each store ATM pays once, quietly with power and a bank card or loudly forced with a crowbar; receipts scan into loyalty points at kiosks for small rewards; two collectible sets (magnets, stickers) filed in a kiosk album pay once each; all in the saved global state |
| D-200 | WP-117, parcels and the parcel network: a parcel locker in every store (works with the store's power) and at the Temple Watch's camp (Yonghe) and the Harbour Crew's yard (Keelung), all opening onto one shared 16-slot store kept in the global state; four tracking slips each name a parcel waiting in one of those lockers, handed over once when it opens |
| D-201 | WP-108, additional powers, detailed into five stages (one power each, in the outline's order: Lure Scream, Hive Sense, Brute Shove, Regenerate, Puppet), each a PowerDefinition with its syringe placed in the world and a test. Stage 1, Lure Scream: a pheromone haze thrown where Zhen looks calls the infected within 26 m of it (chasers further than 4 m lose him), pulsing for 9 s; 20 serum, 20 s; its syringe in the Nangang lab's cold store |
| D-202 | WP-108 stage 2, Hive Sense: for 6 s every living infected within 30 m of Zhen glows red through walls (an overlay without the depth test), refreshed every 0.5 s; silent, alerts nobody; 15 serum, 25 s; its syringe in An-he Hospital's dispensary (New Taipei) |
| D-203 | WP-108 stage 3, Brute Shove: a two-handed shove throws every infected within 5 m in a 110° wedge ahead (no wall between) back about 7 m, stunned, for 15 damage; loose objects pushed; a 12 m thump; 15 serum, 10 s; its syringe in the Tamsui chandler's locker. The knockback arc keeps its throw for an infected that was not already stunned (a latent fault: entering Stunned stopped it dead) |
| D-204 | WP-108 stage 4, Regenerate: 50 health over 5 s in even steps and any bleeding stopped, for 12 infection exposure at once (it can move him to the next stage); damage meanwhile does not interrupt it; 25 serum, 30 s; its syringe in the Keelung road tunnel's emergency cabinet |
| D-205 | WP-108 stage 5, Puppet: the nearest infected Zhen looks at (14 m, 40°, no wall) hunts and strikes the other infected for 10 s, never Zhen, and they take it for prey; then it is dazed and ordinary again; nobody to take: serum and recharge given back; 30 serum, 35 s; its syringe in a courier's bag at Songshan Airport. WP-108 complete |
| D-206 | WP-109, power upgrades and lab formulas: two tiers per power, refined at the Nangang lab's serum bench. Tier I (the power's research note filed + 1 serum sample): 20% less serum, a quarter less recharge. Tier II (+2 samples): also 30% stronger in the power's signature number. Nine notes and seven samples placed at the lab sites in five regions; samples also in medicine cabinets and clinic stores |
| D-207 | WP-124, store variants, detailed into three stages (night market, suburban, harbour-front; one package each). Stage 1: the night-market variant, a 7GO (7.5 x 11 m) under the shophouse arcade on Linjiang night market's south row in place of the bare mini-mart room: no canopy, a lowered sign, lit blade signs, banners, red lanterns; built from the store kit with its kiosk, ATM, parcel locker and outpost |
| D-208 | WP-124 stage 2, the suburban store: a freestanding FamiWay (11 x 12 m) at the west end of Yonghe's parking lot (New Taipei), facing east down the aisle, with a forecourt of five parking bays and wheel stops, bollards along the glass and a pylon sign; two cars in its bays; built in its outbreak state (New Taipei is only seen in the outbreak); the lot's infected zone moved off it |
| D-209 | WP-124 stage 3, the harbour-front store: a 7GO (10 x 12 m) cut into the ground storey of the corner block on Keelung's harbour road, facing north to the Ocean Plaza and the water; a roller shutter half down, typhoon boards, a salt band, fish boxes and a chest freezer selling ice. WP-124 complete; P30 complete |
| D-210 | WP-091, clothing and the first-person look: two equipment slots, top and gloves; three tops (leather jacket: 12% armour that adds to a vest's; field jacket: 2 slots and 2 kg; hoodie: none) and two pairs of gloves (work gloves: melee 15% harder; nitrile gloves: medical items heal 20% more); the first-person arms take the clothes' colours (sleeve, forearm for long sleeves, hands); saved with the equipment; no full-body customisation (no mirror or cutscene needs it) |
| D-211 | WP-145, the first-person arms model (a new package at the user's request): the placeholder arms replaced by a generated model of swept tubes (T-shirt sleeves with a hem, tapering forearms, fists closed round the grip, a watch); the hand sockets unchanged; two-handed items turn the left arm about its shoulder onto a second grip (0.13 m up a melee handle, 45% of the way to a gun's muzzle, or the item's own fp_grip_l); clothing colours the named parts and a long sleeve covers the watch; one pose for every item |
| D-212 | WP-146, the macOS build: the user has only a Mac, so the Windows run (WP-099) is deferred and the release candidate's hardware run is on the Mac. A universal, ad-hoc signed (Godot's built-in codesign; no notarisation) app in a zip with a read-me (Open Anyway, xattr, the smoke command); build.py checks the bundle and smoke-runs its pack on the Linux template; a trackpad's scroll and pinch zoom like the wheel; on Retina the render scale defaults to the screen's point size |
| D-213 | WP-147, hand poses: fists for 1.35, 1.9 and 2.6 cm handles in each hand and, for the right, a pistol grip with and without the trigger finger; HandPoses reads the pose from the part of the item's model at the grip (its axis and thickness), the left hand's at its second grip; an item can name its poses; one pose shown per hand |
| D-214 | WP-148, the game's icon and boot splash: original artwork drawn by a script (Taiwan's outline on night blue, a red glow over Taipei, a dashed route out of Keelung); the project icon (window, Mac app), the boot splash and the empty save slot's picture; build.py rewrites the Windows exe's six icons in place (no rcedit); KI-021 fixed, KI-033 closed |
| D-215 | WP-149, the main menu's backdrop: a drawn picture of Taipei at night during the outbreak across the river (left third shaded for the menu), scaled to cover any window; a searchlight sweeping right of the menu, rain from a shader, a slow drift; no input taken; no live 3D scene |
| D-216 | WP-150, reduced motion: one Accessibility switch (off by default, saved) that stills the menu backdrop (the beam at its arc's middle, no drift, the rain frozen), head bob, weapon sway and bob, and the camera shake; the player's own head bob and shake options are kept (the shake switch greyed while on); the recoil stays |
| D-217 | WP-151, the build tooling restored: build.py and the Mac read-me rewritten from D-174, D-212 and D-214 (exports, pack checks with every MD5, CREDITS.md and LICENSE, the build manifest, smoke runs, mac_check with the app icon, the exe icons with pefile); fetch_templates.py; the checkpoint tool requires the build files |
| D-218 | WP-152 stage 1, the station store: a FamiWay from the kit in MRT Tamsui Station's front at its west end, facing the plaza; the station's body cut away up to the store's roof; no canopy, the band on the header; coin lockers, an umbrella stand, the dark train-times screen and a printed notice, an exit sign; no pavement seating or scooter bays |
| D-219 | The user's choices at 0201: next, more store variants (WP-152) and clothing on the third-person body (WP-153), not the release candidate's preparation; the release candidate's version will be 1.0.0-rc1 (WP-101) |
| D-220 | WP-152 stage 2, the service area: a car park south of Keelung's freeway through a slip road in the sound barrier near the arrival, walled in; a FamiWay (service-area variant: vending machines, a toilet block, a picnic table), bays, a tour bus and cars, lamps, a green freeway sign, a spawn zone; the signage font regenerated with the new signs' characters |
| D-221 | The user, at 0202: while the Mac run waits, do all of it: WP-152 stage 2, WP-153 (clothing on the third-person body), a records cleanup (the phase table and stale issues), then fixes for the open issues (AI avoidance, Taipei's street navmesh, loot and office reachability, the Keelung save drift, the small ones) |
| D-222 | WP-153, Zhen's third-person body: the NPCs' survivor model in place of the capsule (free roam's third person and orbit), wearing his top and gloves through a shader that repaints the atlas's clothing cells from Clothing.look; idle, walk, run from his speed, paused while hidden |
| D-223 | WP-154, the records cleanup: 13 phase rows corrected from the register (27 complete, P10 and P28 in progress, 2 cancelled); known issues audited against the code (KI-005, 006, 010, 016, 023, 028 resolved; KI-008 won't fix; KI-015, 032 updated); test_eft_records keeps the phase table, register and roadmap total in step |
| D-224 | WP-155, KI-022: a stopped agent keeps telling the avoidance server its velocity (zero), and takes the top avoidance priority (1.0) while moving agents stay at most 0.99, so they steer fully round it; AIAgent.set_base_priority for variants |
| D-225 | WP-156, KI-046: Keelung's connector stood on the freeway's median barrier (z 0), so Zhen arrived inside it and was pushed aside; moved into the lane (z 2.5); test_eft_arrivals checks every connector of every region clear |
| D-226 | WP-157: a key unlocks and opens its door in one press; Taipei 101's fill lights follow its generator's power; the objective marker is a saved option in Options > Controls (K toggles it too) and the pause menu has a Journal button (the gamepad's ways); the unused region intro panel removed (KI-036); KI-034 left for the user |
| D-227 | WP-158: Taipei 101's office floors get a cross aisle every five desks and 1.6 m meeting-room doorways kept clear (33F: 37 of 38 spots reach the fire stair, was 16 of 40); every Xinyi South container required reachable (102 of 102); KI-038 and KI-040 resolved |
| D-228 | WP-159: Taipei's streets proven walkable for the player (a tiled player-size bake along the main roads; test_eft_city_routes); the story boundary's walls come down when Act 1 ends (they blocked Act 2's sites and every road exit, KI-051); KI-045 and KI-051 resolved |
| D-229 | WP-160: each melee weapon and firearm is its own copy (ItemInstances): wear and rounds per weapon, saved whole; shared ones become copies before use; old saves settle after a load. KI-034 resolved (it was critical: a bat found after one broke had 0 durability) |
| D-230 | The studio review (19-specialist panel, checkpoint 0210): the owner keeps Taipei 101, 7GO and FamiWay as they are and placeholder credits; the panel keeps the Taipei walls opening all at once after Act 1 and judged per-item durability critical (D-229); its roadmap: feature freeze, the owner's playthrough first, then presentation |
| D-231 | (Amended by D-233: open-licence assets first where better.) Production is AI creation only: code, geometry and textures built in code, sounds synthesised by scripts, voices from the local text-to-speech model, all text by AI; no artists, voice actors, composers or paid packs. The owner directs, plays, looks and listens. The studio review is tailored to it |
| D-232 | Studio review 1 turned into a plan: 31 findings scored (REVIEW_FINDINGS.md); 18 work packages WP-161 to WP-178 (12 NOT STARTED, 6 BLOCKED); board priority P0-P5 mapped to the register's P0-P3; backlog after 1.0: engine upgrade, Traditional Chinese, a newer voice model, KI-014; WP-101 now depends on WP-161, WP-163, WP-165, WP-166 |
| D-233 | Amends D-231: free open-licence assets come first wherever they are better than what AI makes (CC0 preferred; any other licence only if it allows commercial use and is recorded); the owner downloads what the workspace cannot reach with tools/assets/fetch_open_assets.py and uploads the zip; WP-179 imports; WP-167, WP-168, WP-169, WP-172 revised |
| D-234 | WP-161: a frame-rate readout (fps, average and worst frame time over a second) in the top-right corner, an Accessibility option off by default, in release builds too (FrameTimeOverlay autoload, not DevTools); five measuring places in FULL_GAME_TEST_PLAN section 8 |
| D-235 | WP-163: the shared-state audit as a test (every .tres under game and the inventory and wieldables modules recorded, play run, compared); found KI-052: a new game in the same session inherited the last game's inventory (the player's inventory file shared its slot array); InventoryPlayer deep-copies it on entering the tree |
| D-236 | WP-162: the play log: a JSON-lines file per new game in user://playlogs (new game, regions, act ends, missions, deaths with place and cause, saves, loads, the ending, the menu and quitting), with play seconds (paused, loading and long frames left out); local only; an Accessibility option, on by default, and a folder button |
| D-237 | WP-176: the independent check: before a P0 package, or one that changes a player journey, is completed, a fresh agent with only the package, the diff and the logs checks each acceptance criterion, walks one journey and lists what is untested; its report goes in the DEVELOPMENT_LOG (AI_SESSION_PROTOCOL E.8). First used on WP-163 |
| D-238 | WP-177: the end card's last page, "The other ways out": every route, the one taken (good or bitter) and the others not taken, and a line that each has a good and a bitter ending; nothing unlocked or saved |
| D-239 | WP-173: sprint as a toggle (Controls; saved; it ends when Zhen stops moving), and every game screen fits at the largest GUI scale: UIFit scales the inventory and the journal down only as far as needed (at GUI scale 1.5 the canvas is 853 x 480) |
| D-240 | WP-175: no BoneAttachment3D at run time (they log engine errors with the 4.2.2 release templates, KI-048): BoneFollow moves plain nodes to their bones on the skeleton's pose_updated; the hit zones, the catalog's sockets and the imported characters' props (AssetCatalog.replace_bone_attachments) use it |
| D-241 | WP-178: the headless null-mesh error (KI-041) is the dummy renderer's missing mesh-to-instance dependency: freeing a node that holds its mesh's last reference asks the freed mesh for its surfaces. QA only: HeadlessMeshKeeper (tools/qa) holds each mesh until its node is gone, in the test runner and the soak; run_checks.sh reports any left. The game is unchanged |
| D-242 | WP-164: COGITO's inventory HUD connects containers as they join the tree (node_added), not only at start and after a load, and closes its screen when the open container leaves the tree (or just lets go if the whole scene is going) |
| D-243 | WP-171: voice direction: voice_lines.csv gains a per-line speed (blank = the character's; 0.6-1.6) and pauses come from tts_text punctuation; the line hash (Python and GDScript) uses the line's speed; 24 key lines of Zhen, Ah-Hui, Dr. Lin and Lulu directed; TESTED until the owner listens |
| D-244 | WP-174 stage 1: the headless horde profile (no single part dominates: ~0.25-0.3 ms per chasing infected over animation, hit zones, collision, movement); standing agents and corpses on fixed ground skip move_and_slide (checked again every 20 frames, never on a moving floor); an animation-rate cut showed no saving and was undone. The Mac number decides the rest |
| D-245 | WP-169 stage 1: RouteDressing places the outbreak along each region's main roads by rules (cars at the kerbs only, a 6 m corridor kept, junctions, arrivals, exits, pumps, doors and containers kept clear, nothing where the region already built), seeded, under the navigation geometry before the bake; Songshan, Keelung, Tamsui, New Taipei. Taipei's lane cars turned to run along their lanes. Stage 2 (materials) waits for WP-167/WP-179 |
| D-246 | KI-014: Taipei 101's lifts (each lift's floor; one saved mid-ride comes back at its destination, doors shut) and the damper's wind setting are saved with the region (save_object_state on T101Elevators and T101Damper); the time of day was already saved |
| D-247 | Studio review 2 (checkpoint 0226): 15 of review 1's 31 findings dealt with; audit 5.4 to 5.7; Sprint 1 (save-path guard, Taipei's outer route dressing, a look sweep in the full QA, JPEG evidence, fewer null-mesh errors) needs nothing from the owner; the rest waits on the owner's play (Gate A) or the asset download (Gate B); the download list gains props, grime, interface sounds and ambience |
| D-248 | Studio review 2's findings become packages WP-180 to WP-186: WP-180 save-path guard, WP-181 Taipei's outer route dressing, WP-182 look sweep, WP-183 JPEG evidence, WP-184 fewer null-mesh errors (Sprint 1, ready); WP-185 real-GPU interior shots (BLOCKED, the owner) and WP-186 larger-text inventory (BLOCKED, Gate B). The full QA runs after Sprint 1 (at the owner's request), not at 0230 |
| D-249 | WP-180: a test guards KI-011's rule. Every res:// path held by the shipped save fixtures must exist, and every ItemDatabase item must match a frozen path list (item_paths.txt), so moving an item file fails the suite before it can break a player's save. A move needs an alias or migration and a list update. | 0229 |
| D-250 | WP-183: evidence images are JPEG (quality 85) above 200 KB; tools/checkpoint/evidence_jpeg.py converts and fixes references; make_checkpoint.py warns when a checkpoint's evidence passes 1 MB. The ZIP shrinks by about 110 MB. | 0230 |
| D-251 | WP-184: off-tree builds are freed with their meshes taken off first (HeadlessMeshKeeper.free_offtree in tests; T101FloorStreamer.discard in the game for a floor built but never attached). The suite's headless null-mesh errors fall from 639 to about 14; run_checks.sh warns above 50. | 0231 |
| D-252 | WP-181: Taipei's roads beyond the tower's 450 m get RouteDressing (outbreak only): the roads cut to the pieces wholly outside the circle, exits (45 m) and the sites' turn-offs (26 m) kept clear. The tower's own dressing is unchanged. | 0232 |
| D-253 | WP-182: every full QA renders the look sweep (fixed views across all regions at 11:00, one contact sheet); the independent checker compares it with the last sheet and logs changes and faults in DEVELOPMENT_LOG.md. No pixel diffs. | 0233 |
| D-254 | The owner: polish before new detail. The detail brainstorm (the doc `Escape from Taiwan: detail brainstorm`) becomes five polish packages, WP-187 to WP-191, built in order before any new detail; new detail from the doc is allowed after them (a relaxation of the feature freeze, D-230, for detail only). | 0234 |
| D-255 | WP-187: the kiosk shows a news feed that follows the story; hit markers have their own generated sounds; a wording rule and test_eft_wording keep placeholder text, development notes, title-case prompts and three-dot ellipses out of the game (mission titles stay title case as chapter headings); the mission watchers and the menu's input helper are freed at quit. | 0235 |
| D-256 | WP-188: loudness targets per sound category (room voices -18, filtered voices -20, beds -27 LUFS; other categories keep the level the game sets and are guarded by a range), no peak above -1 dBFS; tools/audio/loudness.py levels and the QA checks. 109 files gained. | 0236 |
| D-257 | WP-189: route dressing leaves cars askew and up on the kerb, with broken glass, without narrowing the corridor; the humanoid's playback rate also scales by the variant's size. Clip-speed recalibration and the longer tree range wait for the downloaded assets (KI-053, WP-179). | 0237 |
| D-258 | WP-190: Taipei's navigation map keeps edge matching off (a floor change cost 145-180 ms); the lift cars hide outside the tower and building interiors draw within 80 m (KI-054 resolved); draw-distance fades on High only; the snag sweep walks the player's body; the full QA runs Taipei's real perf capture; the soak reports its slowest frames. | 0238 |
| D-259 | WP-191: Keelung's box hills wear a generated wooded hillside (canopy, house clusters, lit windows; world-space triplanar, 64 m a tile) instead of a flat colour; no other region's edge needed a skyline card. Renders fix the weather at clear. | 0239 |
| D-260 | The deep bug hunt after the polish plan: an engine-error tally over every test log, and four tests that look below the suite (leak watch x2, save round trip, input monkey). The old scene is freed at once on a region change; Escape and Start close the map and journal pages and the pause menu; tests compare freed nodes by id. | 0240 |
| D-261 | WP-193: the visual audit: scene audit, shot grid with image checks, clips, turntables, UI sizes and the Mac capture, with an independent review; RangeFade's self-fade off until a real GPU check (KI-062). | 0241 |
| D-262 | The coverage-first quality plan (WP-194 to WP-199): map what a player can meet and which checks cover it, then sweep the gaps: interactions, movement, missions by bot, the dense visual sweep, and every fixed finding into a test, in what this machine can do. | 0242 |
| D-263 | The interaction and screen sweeps: every interactable used through the player's own ray and every in-game button clicked with the mouse, each failure named by path; a planted-fault self-check in the full QA. | 0243 |
| D-264 | The asset plan: the owner's upload checked; ten packages queued after the quality plan (WP-196 to WP-199); a second, smaller download for the characters, sounds and decals. | 0244 |
| D-265 | One last asset round for the whole game: people in modern clothes, street and room props, vehicles, effects, sound and music (WP-204 to WP-206); after it the owner downloads nothing more. | 0245 |
| D-266 | Assets that ask for a credit (CC-BY) are used where they are better, and credited; the modular people packs are the candidate for every character. | 0246 |
| D-267 | The people of the modular packs replace every character: civilians, the story's people, Zhen, the guards and the infected (the owner's approval; the characters' part of Gate B). | 0246 |
| D-268 | The movement sweep (the player's body explores every region by itself; infected and a car do too), the world's edge (walls, a cordon round Taipei, rescue from water and falls), collision faces of at most 40 m, infected that free themselves. | 0246 |
| D-269 | The mission bots (New Game to five endings, saving and loading all the way); a load always builds the region anew; objective markers that point to the place or the road there; the journal chooses the mission on the screen. | 0247 |
| D-270 | The open assets live in assets/open/, taken in by a tool from the upload, each with its source and the package that wants it; characters are built by tools/assets/people from the packs' parts. | 0248 |
| D-271 | The people built by tools/assets/people are the game's people: one body a character, shared clips, sizes and clothing by the catalogue; the old character packs are deleted. | 0249 |
| D-272 | A new player's options are put right once: quick smoothing by default (no 2x MSAA, which switches off the soft light in this engine version), full volumes, normal look, v-sync; options files from before are repaired. The sun's shadow bias is 0.03. | 0249 |
| D-273 | The checks run in three tiers (qa.sh quick, periodic, release); a finding that is fixed gets a rule in the cheapest tier that can see it. | 0249 |
| D-274 | Vehicles are the project's own models (tools/assets/cars), placed through VehicleModels; the Kenney car kit is retired. | 0249 |
| D-275 | Every item has its own model and an icon photographed from it by a tool; pickups show the item. | 0249 |
| D-276 | Settings act at once and are kept without "Apply"; a save is written beside the old one and swapped in; leaving with unsaved play asks. | 0249 |
| D-277 | The approved look (Gate B): Taiwanese streets from modelled parts, tiles and signs of invented shops (StreetKit, RoomKit); the city far off is drawn from photographs of its own rows (CityFabric). | 0249 |
| D-278 | Two-handed holds are baked into the shared clips by a tool (holds.py), not solved while playing; a guard changes magazines after 30 shots. | 0249 |
| D-279 | How much blood is shown is the player's choice (full, less, none); effects are pooled and capped; no light for a shot on Low. | 0250 |
| D-280 | A room is lined and furnished from modelled parts; what the story lets one use is made by StoryKit.prop with a part its size; nothing one can use may be a plain box (test_eft_rooms). The main thread never just waits for a lock a floor's builder holds. | 0250 |
| D-281 | The story is reviewed and improved the way the graphics were (WP-209 to WP-215); it may be changed freely, and the owner reads the new storyline and adjusts it before it is built. | 0250 |
| D-282 | Between scenes people speak through one voice (Remarks): one at a time, silent in scenes, rarer or off as the player likes; whoever speaks turns to whom they answer and uses their hands. What a character says is a recorded line, never a pop-up. | 0251 |
| D-283 | The Golden Harvest is the pattern for the new storyline: a person with something to hide, a turn the player finds, a choice named again later, an ending of its own. A scene may ask for the screen to itself (group quiet_scene). Sung lines are made by tools/voice/sing.py and stand as recorded. | 0252 |
| D-284 | The blue band is seen, asked about and answered for in act 3: A-Ming, Mr. Wu and Ah-Kuan wear it; act 3 ends with what Zhen does about it (tell the island, tell Colonel Ho, tell nobody). What a story person carries and what lies about for a mission is put on top of what it lies on, and the mission bot plays every mission that is written anew before it is handed over. | 0253 |
| D-285 | Act 4 is about people: a night in the infirmary for Colonel Ho's papers, Hao on the runway, a call from Los Angeles, Commander Ko's bands, Victor's tenth day, "I stay" as a sixth ending. An ending is watched first (EndFilm, on a stage of its own) and then read. A thing that speaks does not turn round; only people do. | 0254 |
| D-286 | Acts 1 and 2 are built word for word from the owner's story pack: what is said between the big scenes is played when there is a quiet moment (SmallScenes) and leaves something behind (HomeThings). The lab can be entered at the head of the evening collection: the garbage truck, its tune, and everybody who hears it. The owner's 205 sounds replace or join the old ones; each infected keeps its own voice. | 0255 |
| D-287 | Side stories are small nodes of their own (SideStory) that SideStories offers one at a time, twenty minutes of play apart, never during a clock or a raid; the talks at home are rows in the table of small scenes. What Zhen carries in both hands he cannot fight with. Every sound of Taiwan has a place, an hour and a weather. | 0256 |
| D-288 | A crowd that belongs to a story is held by the story: forty people of the dead are drawn along by one voice, stand while it sings and are nobody's business but its own. The population manager takes in zones whenever they are added (KI-079); a scene that needs an empty street hushes it. The mission bots play with the streets full. | 0257 |
| D-289 | The last five of the ten side stories, in the north: a house to go into for each that needs one, people who sit down together, a wedding, a procession of the dead that is nobody's enemy. A story's things catch up when its scene is over; whoever is put somewhere stands on the ground there. | 0258 |
| D-290 | Part E of the story pack: errands of ten minutes in Taipei and things nobody explains. Smell, a lamp and new window wire change how the dead behave, by the means there already are; a cockroach may stop the whole house from sleeping. | 0259 |
| D-291 | The powers are done by Zhen's own two hands: arms with a bone in every joint, moved by a list of keys for each power; the things in them are modelled and painted from one field each; all particles are two rings of instances that move by themselves in the shader. What the powers do is unchanged. The signature powers' syringes lie about in free roam only. | 0260 |
| D-292 | What rain does stays outside: a room is a roof and walls, and in it the mist goes and floors stay dry; the sun follows the clouds on every frame. Mirrors look their picture up instead of drawing the world twice. A region goes on beyond its walls as far rows of Taipei's own houses, only for the eye. | 0261 |
| D-293 | The sixty-three people are built by one script from the free MakeHuman body and its clothes: a face, an age, a weight and clothes of each. Zhen's arms close their fingers round the handle that is there; what he holds is drawn as a thing in a hand. | 0262 |
| D-294 | Wherever a player can walk, something tells what the place was for; each place is photographed from the same spot before and after. Nothing solid stands in a way of three metres, an infected's zone or a story's place. | 0262 |
| D-295 | The heads of the sixty-three people come from ICT's scanned face model (MIT), each a shape and an expression of its own; hair is grown lock by lock; near by a person may cost 40,000 to 60,000 triangles, farther off three lighter versions of our own making take over. Models are imported with a screen, never with --headless. | 0263 |
| D-296 | Whatever a power throws about is worked out as a solid thing with a lit and a shaded side, never as a drawing of an effect; seen from outside, Zhen's own body does what his hands do. | 0263 |
| D-297 | What grows is made of leaves cut out of photographs, near and far; what a part is made of is written in its corners and drawn from one picture array; round things get as many sides as their size on the screen needs. | 0264 |
| D-298 | A room is filled by its kind (RoomKit.fill_room) and open ground by groups of things that belong together (StreetKit.scatter); both keep the ways people need free. A trade has shelves of its own. | 0264 |
| D-299 | One look for the whole interface: a lit Taiwanese exit sign, Overpass as its letters, one theme written by a tool and laid over the engine's own by the autoload InterfaceTheme. No text under 15. | 0264 |
| D-300 | Whoever is near the camera has his feet placed after the animation (BodyGround): the foot that carries stays, each foot stands on what is under it. Clips are made to touch the floor; blows land when the attack says; bodies fall where there is room. | 0265 |
| D-301 | From above the roofs the camera sees a city of its own (BasinCity: rows of houses drawn by a shader, a painted ground, hills to 15 km) and thinner haze; at street level the old one. The storeys the damper's well joins are kept together. | 0265 |
| D-302 | The test menu: all there is for trying the game out can be clicked, without F keys; chapters are saves the campaign's bots made, begun in slots of their own; what is wrong is reported in one file. Off without the debug setting. | 0265 |
| D-303 | Lips move with the words: seven mouth shapes from the scans' own expressions on every speaker's head; a track of shapes for each voiced line, made when the voice is built (Rhubarb, MIT, not in the game), follows the sound that plays. | 0266 |
| D-304 | What hangs (skirts, gowns, coats, aprons, long hair, tails) has bones of its own and is moved by a spring after the animation, lifted by the limbs beneath; no cloth simulation. Within 14 m of the camera only. | 0266 |
| D-305 | The project is developed on the owner's Mac as well as on Linux: every tool that starts Godot has a data folder of its own there, and what must draw does so in a small window that takes no keys (drawn.sh). | 0266 |
| D-306 | The player stands only where his whole body fits: what is overhead is asked with the shape of his upper half, not one line above his middle. | 0266 |
| D-307 | The full QA, the checkpoint ZIP and the Mac app are made only when the owner asks. Each package runs the quick tier with its own tests and those round it, then is committed and pushed. | 0267 |
| D-308 | Four graphics levels: Low, Medium, High, Ultra. Medium, the default, holds what shows; indirect light, screen reflections and light through the skin begin at High, SDFGI at Ultra. | 0269 |
| D-309 | Only the navigation links near the player are on the map; every region ends its loading with the same shader warm-up. | 0270 |
| D-310 | Outside Taipei a death ends where the player came into the region; the story's things are never left in the bag; the game waits while another program is in front. | 0272 |
| D-311 | Blows by hand: clicks wait their turn, six styles, aimed heads, tired blows | 0274 |
| D-312 | The shove is a way out, not a way to fight; fists are weaker than any weapon | 0275 |
| D-313 | The torch needs no batteries; its price is being seen | 0276 |
| D-314 | Each control is taught once, in one line, when it is first needed | 0277 |
| D-315 | The middle of the screen is free; the HUD shows what matters now, and steps aside for every screen | 0278 |
| D-316 | The mix: speech in the middle, nothing over the top, and every sound has a level that counts beside the ear | 0279 |
| D-317 | The streets have a rhythm: something every 60 to 90 seconds on foot, then 30 to 45 quiet ones | 0280 |
| D-318 | About a month of food in the whole world, and something of its own in every sort of place | 0281 |
| D-319 | Sneaking is worth it, the view comes back after a shot, and the gamepad helps a little | 0282 |
| D-320 | The widest grounds get a few large groups, each with a story and a light | 0283 |
| D-321 | The view from 65 to 100 degrees; the options explain themselves; the makers' entries are in the test menu | 0284 |
| D-322 | The opening's jobs are steps that exist only for a part of a mission; whoever leaves them undone misses nothing | 0286 |
| D-330 | The critical review's 20 fixes are approved and become WP-256 to WP-278. Four change the owner's story: who offers to stay, the gangway, Dr. Lin in the car, why Victor waits. Plan: design/REVIEW_FIX_PLAN.md. D-311 to D-329 are kept for the first playthrough plan. | plan, 2027-01-01 |
| D-331 | The review's other line rewrites (WP-279) and more kinds of infected outside Taipei (WP-280) are approved; voices by people are taken out (WP-277); the plane's seats are a line of Amy's, not a count; Keelung's pause waits for the playtest. The voice tools run on the owner's Mac. | plan, 2027-01-01 |
| D-173 | WP-097 stages 3b/3c: the soak driver's regions mode (a road tour of all five regions with saves and loads); test_eft_route_chains (from the Act 4 save fixture to both endings of every route through the posts and the end card); KI-042's causes found and fixed in the test (overlapping spawns: a pinned chaser, two walkers thrown into the sky; scream bound counted per window); KI-047: the population manager keeps spawns 0.9 m clear of live infected. WP-097 complete | ACCEPTED |
| D-172 | WP-097 stage 3a, save compatibility: fixture saves frozen per checkpoint (set 0159: one per act, built with the real systems and saved by the game) under tools/qa/fixtures/saves/ with the state the game held (expect.json); test_eft_save_fixtures loads every set from the main menu in every later build and compares it; a set is never rewritten, a break needs a migration; stage 3 split into 3a and 3b/3c | ACCEPTED |
| D-171 | WP-097 stage 2, route tests per region: every region loaded in story mode with its meshes baked and doors open; every arrival, road exit, departure post, store, outpost and load-time marker walked to on its site's mesh from the site's start (or beside it), or on solid ground outside every mesh (Taipei's streets); one exception (the safehouse flat, off the infected mesh on purpose); director-placed markers stay with the act tests; Taipei's streets unmeshed (KI-045) | ACCEPTED |
| D-170 | WP-097 stage 1, the full-game test plan: three stages (the plan, groups, coverage and story audit; route tests per region; save fixtures, an all-region soak, chained playthroughs and KI-042); every suite test in one of 16 groups (tools/qa/test_plan.json, run_plan.sh); coverage by what each test names, checked and written as TEST_MATRIX.md; a static audit of the story's wiring (StoryAudit), proven against a broken set; the gap it found closed (four ending titles unchecked) | ACCEPTED |
| D-169 | WP-100, licensing and credits: the asset register (assets/licenses.json) holds every media file (1,262) with source, author and an allowed licence, enforced by a test; Montserrat's OFL added, Poyekhali's CC BY sound credited; the credits screen (main menu) and CREDITS.md with the MIT and OFL texts and Godot's notices; a trade-mark review (not legal advice): Taipei 101 the highest risk, 7GO and FamiWay echo real chains, open for the owner. WP-100 complete | ACCEPTED |
| D-168 | WP-098 stage 3, the gamepad and its glyphs: pads told apart by their system name (Xbox, PlayStation, Nintendo, else generic); button names and four glyph sheets per family (drawn for the project; COGITO's sheet did not follow Godot's button numbers past 4); hints follow the device in use; Controls > Button prompts (automatic or a family), saved; the inventory, workbench and end card take focus for the d-pad. WP-098 complete; KI-027 fixed | ACCEPTED |
| D-167 | WP-098 stage 2, difficulty: easy, normal, hard scale the damage the player takes (0.5/1/1.5), a region's infected budget (0.6/1/1.4) and containers' loot rolls (1.4/1/0.7); in the Accessibility settings and tab; any time (infected from the next region) | ACCEPTED |
| D-166 | WP-098 detailed in three stages; stage 1, accessibility options: the Accessibility autoload and options tab (subtitles on/size, colour vision palettes for the HUD chosen by simulating each deficiency, camera shake, the infection blur), saved; subtitles grow upward | ACCEPTED |
| D-165 | WP-096, optimisation (one stage; KI-043): Taipei's car fields (parked, abandoned) and fallen scooters in 60 m cells (ChunkedMultiMesh), full cars to 90 m, one tinted box per cell to 400 m; the site's trees in 120 m cells, full to 120 m. Taipei 4.4-6.9 M primitives to 1.10-1.73 M, draw calls 1,240-1,974: every view within budget. WP-096 complete; target-hardware times remain the user's check | ACCEPTED |
| D-164 | WP-095, profiling and budgets: budgets as data (tools/qa/perf/budgets.json) checked by PerfBudgets; a capture of every region (each connector's view and Xinyi South's) with load time, draw calls, primitives, objects, nodes, memory, frame/physics/AI ms, screenshots, a report and a pass/fail exit; on the VM only counts and load times are checked. First capture: Taipei over the primitive budget (KI-043) | ACCEPTED |
| D-163 | WP-118 stage 2: fast travel between the safehouse and claimed outposts (route maps: the safehouse whiteboard, a map on each outpost's counter; 400 m an hour, at least 15 min; night risk); an outpost's back-room locker shares the safehouse storage chest's inventory; WP-118 complete | ACCEPTED |
| D-162 | WP-118 detailed in two stages; stage 1, claiming a store as an outpost: a logbook on the counter; no infected inside, the power on, the front secure (a smashed front boarded up with 2 wood planks); claimed: a safe zone, rest and save, sleep (a FamiWay's seating +25 % rest); saved | ACCEPTED |
| D-161 | WP-058 stage 2, damage and repair: engine 0-100 % and four tyres; crashes (not people) and weapons damage them; a weak engine pulls less and smokes, a dead one will not run, a flat caps the speed at 35 km/h; a tyre repair kit fixes a flat, car parts with a toolbox add 50 %; three new items; saved. WP-058 complete | ACCEPTED |
| D-160 | WP-058 detailed in two stages; stage 1, fuel: tanks (sedan 40 L petrol, truck 70 L diesel), burned by distance (1 and 1.6 L/km) and by journeys (6 and 8 L/h), an empty tank kills the engine, the road refuses a car short of fuel; refuel from a can (E) or a hand pump (Keelung, Tamsui); the dash gauge; saved. Fix: getting out no longer throws the car | ACCEPTED |
| D-159 | WP-065 stage 2, vehicles cross regions: the Vehicles autoload records a vehicle driven out (region, arrival); in the region left it is stowed, in the region reached it is parked beside the arrival (a free spot found by physics), or takes a stand-in's place (Keelung, Tamsui); saved (provider "vehicles"). WP-065 complete; supersedes D-128's "the car stays" | ACCEPTED |
| D-158 | WP-065 detailed in two stages; stage 1, every region's state in every save: a save copies the temp slot's scene states (each region left) into the slot, loading copies the slot's back into the temp slot, a new game starts a fresh player state; dropped items keep what they carry; a slot's size budget 2 MB (all five regions measured 98 KB) | ACCEPTED |
| D-157 | WP-121, rebinding and control options: the InputBindings autoload (defaults captured at start-up, the player's bindings in user://input_bindings.cfg); the Bindings tab ("Controls"): every gameplay and camera action, keyboard/mouse and gamepad, conflicts refused naming the action (the scheme's shared gamepad pairs allowed), reset to defaults; crouch and aim as toggles, the gamepad look sensitivity, head bob | ACCEPTED |
| D-156 | WP-089 stage 3, the evidence to DJ Lulu: with all four pieces (Victor's orders the last), mission a4_broadcast 'Midnight Taipei'; Zhen at Lulu's desk with them: a4_evidence_lulu (Penglai exposed in every ending, her broadcast in the ending). The ending's lines are subtitled on the card. WP-089 complete | ACCEPTED |
| D-155 | WP-089 stage 2, the final choice: FinalChoice between "Leave" and the departure, when two or more of Zhen's people would go (Ah-Hui, Uncle Kao, Maya, Dr. Lin protected, Captain Chen off his own boat), never when staying: .01, the volunteers' offers (Kao, Lin, Chen), then accept a volunteer (.accept), leave someone else behind, or refuse ("we all go", .refuse). Ending: an accepted offer +1, someone left behind -2, refusing bitter; the cards say who stayed | ACCEPTED |
| D-154 | WP-089 detailed into three stages (1 the endings and the epilogue; 2 the final choice at the dock; 3 the evidence to DJ Lulu). Stage 1: Ending.evaluate: each route good or bitter: bitter always with Victor's deal; the plane if the runway was breached; staying unless Penglai was exposed; otherwise a score (people kept, Dr. Lin, evidence, infection, doses, the route faction's standing, Victor arrested) of 3 or more is good. EndCard shows the ending and its recorded lines (Lulu's broadcast first if exposed), then a card per person met, Penglai, Taiwan, and Zhen's mother last | ACCEPTED |
| D-153 | WP-082 stage 5b, Victor: after Ko falls Victor Tsai steps out of the SUV and his men hold their fire; close, his offer (a4_last_night.06) and four choices: the deal (.deal; a4_victor_deal, the bitter version of any ending; no evidence 4), kill him (a4_victor_killed), leave him to the infected (.left; three infected come; a4_victor_left), hand him to Colonel Ho (.arrest, .arrest_ho; a4_victor_arrested; only with evidence 1-3 and a Port Authority not hostile). Every fate but the deal gives evidence 4 (a4_evidence_4). Then the night is over. WP-082 complete | ACCEPTED |
| D-152 | WP-082 stage 5 (the last night) split: 5a the strike and Commander Ko (0139), 5b Victor's offer and his fate. 5a: autoload LastNight: once the chosen route's needs are met ("One way out", a4_last_night.01), the first night Zhen is in a region, Commander Ko (three times a guard's health) and four guards arrive by SUV 28-42 m away; mission a4_last_night; Ko's words (.02-.05); Ko dead: a4_ko_down, a4_last_night_done; a strike left mid-way comes again the next night; Routes holds every departure until the night is over | ACCEPTED |
| D-151 | WP-082 stage 4c, the runway: mission a4_runway 'Clear the Runway', begun once the plane is repaired: four wrecks on runway 10/28 (two cars, a baggage train, a catering truck) pushed onto the grass (a4_runway_wreckage); then the hold (RunwayRaid): Amy taxis to runway 10's threshold in three legs while waves of 4, 6 and 8 infected come for the plane; a4_runway_cleared; the plane, Amy and the departure post wait at the threshold. Stage 4 complete | ACCEPTED |
| D-150 | WP-082 stage 4b, the plane's needs: Act4Songshan; mission a4_plane 'The Light Aircraft' (the plane route's mission): Amy Lo at Songshan's hangar once Act 3 is over (gone from the Temple Watch's camp), avgas drums from the fuel farm's hand pump (two: a4_avgas), the padlocked parts cage forced with a crowbar (the hangar's tool cabinet always has one), the repair at the engine: Amy runs it up, five infected come, held: a4_plane_repaired. The drums weigh 9 kg, not 18 (two could not be carried) | ACCEPTED |
| D-149 | WP-082 stage 4 (the plane) split into 4a Songshan Airport as a region (0136), 4b Amy, the fuel and the repair, 4c the runway. 4a: SongshanRegion (terminal, apron with two airliners, taxiway, runway 10/28 at 520 m, tower, the flight school's hangar with Amy's plane B-07216, the fuel farm), reached from Taipei by Keelung Road north (on foot; story: once a3_amy_met), back by Dunhua North Road; the plane's departure post in the hangar; the plane route's region is songshan | ACCEPTED |
| D-148 | WP-082 stage 3, the boat's and staying's needs: Routes begins each known route's Act 4 mission once Act 3 is over (RouteDefinition.mission, story mode; mission_unless: staying not if Dr. Lin was given up). a4_pump 'The Fuel Pump': the spares crate in the Zhonghe diesel depot's pump house (fuel_pump; the first opening brings three infected), shown to Captain Chen (kept until the boat sails). a4_stay 'Staying for the Cure' at the Nangang lab: Dr. Lin's research copied at a server terminal (lin_research), a fuel can in the bioreactor's generator, the panel restarts it (a4_bioreactor_power); a status lamp red/green | ACCEPTED |
| D-147 | WP-082 stage 2, the Keelung routes' needs: Act 4's missions a4_papers 'Papers for the Ship' (two first-aid kits and a fuel can at Colonel Ho's desk: a4_ship_papers; +15 Port Authority) and a4_freighter 'Passage on the Orient Star' (Boss Fei's price at his table, two fuel cans, two first-aid kits or two suppressant doses: a4_fei_paid; the fort's searchlight switched off at night, 18:00-05:00: a4_port_night_way, -15 Port Authority if a guard sees it; +10 Harbour Crew); the freighter sails at night (22:00-04:00, at departure). No gold item, so no gold | ACCEPTED |
| D-146 | WP-082 detailed into five stages (1 Act 3 ends; 2 the Keelung routes' needs; 3 the boat's and staying's needs; 4 the plane and Songshan; 5 the last night). Stage 1: mission a3_lastship 'Every Route in Sight' after both Keelung missions: Colonel Ho on the harbour speakers, Boss Fei's price, Captain Chen's fuel pump, Amy Lo's runway (a3_lastship.01-04); all four: Act 3 over (a3_done); a route can be chosen only after (Routes.COMMIT_FLAG) | ACCEPTED |
| D-145 | WP-088 stage 2: a departure post per route in story mode (Keelung: the ship's gangway landing, the Orient Star's quay; Tamsui: the Golden Harvest's beach; the Nangang lab: the bioreactor; the plane's waits for Songshan). At the post: choose the route (confirmed, final), see its first unmet need, leave (confirmed): the interim end card (paused, back to the menu) until WP-089. WP-088 complete | ACCEPTED |
| D-144 | WP-088 detailed into two stages (1 the system and the routes, 2 the departure points). Stage 1: RouteDefinition and RouteRequirement (flags, items, standing, no fever, the hour; departure checks; consumed items); the Routes autoload (known, ready, commit once, depart, hints, save); the bible's five routes in the game's terms; three quest items for WP-082 to place; the journal's Routes page (J cycles Standing, Routes, closed) | ACCEPTED |
| D-143 | WP-081 stage 2: mission a3_crew 'The Orient Star' beside 'The Check'. Boss Fei by the Crew's office (a3_keelung.03-04); five orange Harbour Crew guards whose territory leaves the way to Fei open and who stand down after his say; Victor Tsai at the Orient Star with three Penglai men held back (hold_fire) until his offer and Zhen's answer (a3_keelung.05-08), then let loose: put down or 60 m clear (+5 with the Crew); a load after he boards ends the scene. WP-081 complete | ACCEPTED |
| D-142 | WP-081 detailed into two stages (1 the Port Authority, 2 the Harbour Crew and Victor). Stage 1: after the road, Colonel Ho's desk and infection check by the gate (a3_keelung.01-02; passed with no fever, a suppressant, or the Authority's trust); six khaki Port Authority guards inside the wall (faction port_authority, territory, a pass flag: they shoot who comes in without the check, stand down after it); mission a3_authority 'The Check' (+10). Guards radio only their own faction. Fix: Factions ignores non-boolean flags | ACCEPTED |
| D-141 | WP-055: factions and reputation. Four factions (FactionDefinition, the Factions autoload): standing -100..100 in five tiers, moved by missions, story flags (once), dialogue, trades (capped) and hurting or killing their people; read by guards (fight by tier), missions (required standing), traders (no trade when hostile) and dialogue; saved (old saves catch up); the Standing screen on J. Penglai stays hostile; the Temple Watch starts wary | ACCEPTED |
| D-140 | WP-080 stage 3: Keelung's hillside town. Rensan Road opened (stage 1's barricade gone): Miaokou's night market (32 stalls under numbered yellow lanterns, arcaded shophouses, five shops open, the arch, the lane west), Aisi Road, Dianji Temple (its hall entered); the stair streets up three terraces (y 4, 8, 12; houses, two entered) to the lookout's pavilion; Zhongzheng Park's white Guanyin on the sign's hill; the detail range 560 m; lit signs; WP-080 complete | ACCEPTED |
| D-139 | WP-080 stage 2: Keelung's port. The Port Authority's gate stands open (its yard; the West Passenger Terminal, its hall entered; the evacuation ship's boarding area; the old fort on its 8 m terrace at the harbour mouth); the Harbour Crew's fence broken open (the container terminal: 240 stacks in aisles, three quay cranes, a straddle carrier, the Crew's office; the Orient Star moored); gangways raised, the people left to WP-081 | ACCEPTED |
| D-138 | WP-080 detailed in three stages (the road and the harbour head; the port; the hillside town); Taipei's exit east to Keelung opens with Act 3 (amends D-128); stage 1: KeelungRegion (Freeway 3's jam, the tunnel, the harbour head, Keelung Station, the Port Authority's floodlit wall, the KEELUNG sign), mission a3_road (a3_road.01, .03); a stand-in car at the arrival; Taipei's arrival from New Taipei turned to face the city | ACCEPTED |
| D-137 | WP-079 stage 3: Captain Chen by the beached Golden Harvest (Act3Tamsui, story mode): mission a3_tamsui (meet him: a3_tamsui.01-04; diesel at his toolbox: .05); he joins (stays by his boat), the fishing-boat route opens (a3_route_boat); the fuel pump left for WP-082/WP-088; a plank up to the deck; WP-079 complete | ACCEPTED |
| D-136 | WP-079 stage 2: Tamsui, a region of its own (TamsuiRegion: the old street, the promenade and ferry pier, MRT Tamsui Station, Fort San Domingo on its terrace, Fisherman's Wharf and Lover's Bridge, the beach and the beached Golden Harvest); reached by vehicle from Zhulin Road's north end and back; the truck stands at Tamsui's arrival (a stand-in until WP-065); the Fuhe Bridge arrival turned to face town | ACCEPTED |
| D-135 | WP-079 detailed in three stages (the shopping list; Tamsui, a region reached with the truck; Captain Chen), the road to Keelung moved to WP-080; stage 1: mission a3_industrial in the Zhonghe park (diesel, parts, the forklift and the battery crate, the yard's box truck locked until fitted); DrivableCar body layouts (the delivery truck) and lock | ACCEPTED |
| D-134 | The Temple Watch, stage 3: the night of the fireworks (mission a3_fireworks): dusk 18:00-05:00 (sleep until evening brings it); Wang between the hives; both hives fire across the plaza (BeehiveBlast effects at the racks, `at_rack`); Beehive Blast unlocked by the story (the Xinyi South syringe stays); TempleRaid, three waves (4/6/8) to the gate; Amy Lo in the camp (a3_temple.07-10); WP-078 complete | ACCEPTED |
| D-133 | The Temple Watch, stage 2: the trading outpost: Trader/TraderDefinition (prices from EFTItemData.value: sells at 1.25x, buys at 0.6x, full value for what it wants), barter only with no change, stock saved in the global state; TraderMenu; Sister Hsu, the Watch's quartermaster, by the market lane once Zhen is in; mission a3_trade "The Watch's Stores" | ACCEPTED |
| D-132 | WP-078 in three stages (the Watch's gate and sanctuary; the trading outpost; the fireworks night and Amy Lo), recruitment left to WP-054; stage 1: Act3Director, mission a3_temple "Incense at the Gate", the barred gate, the incense, the cot kept for Zhen | ACCEPTED |
| D-131 | New Taipei stage 3 (WP-077 complete): the south down Zhulin Road: Zhu-an Elementary and its fallen shelter, An-he Hospital, Nanshan Road, Honglu Mountain's three terraces (the settlement, single-storey houses), the Fude Temple and the giant Earth God, the Honglu tunnel; one bake over all New Taipei | ACCEPTED |
| D-130 | New Taipei stage 2 (WP-077): the Zhonghe industrial park west of Yonghe (warehouses, a garage, a diesel depot, a truck yard, containers); story points for WP-079; loot tables industrial and garage; Yonghe Road opened west | ACCEPTED |
| D-129 | New Taipei stage 1 (WP-077): Yonghe town west of the landing (Zhulin Road, shops, a parking lot) and the Fu'an Temple quarter for the Temple Watch; one navigation bake with the landing; WP-077 split into three stages | ACCEPTED |
| D-128 | Travel between regions (WP-063): road exits with a confirmation, time and risk; the clock carried; the west road opens after Act 2; a New Taipei landing at the Fuhe Bridge until Act 3 builds the region | ACCEPTED |
| D-127 | Act 2 stage 6 (WP-076, complete): Dr. Lin's fate, chosen on screen (protect, witness, give up), carried by flags; the bridges close; End of Act 2; the dialogue box raised above the HUD | ACCEPTED |
| D-126 | Act 2 stage 5b (WP-076): the lab's story, mission a2_lab "The Last Truck"; the props in any order; Ko's "all teams" alerts every guard; StoryKit.face fixed (characters faced away) | ACCEPTED |
| D-125 | Penglai guards and the infected fight each other; guards fall back when hurt; kills saved (penglai_dead_<id>); a guard fights the player only on its ground (territory) unless provoked | ACCEPTED |
| D-124 | Act 2 stage 5a (WP-076): Penglai Biotech's Nangang lab east of Songren Road (compressed from Nangang), on its own block; compound, two-storey lab, bioreactor hall, loading dock, eight guards | ACCEPTED |
| D-123 | The project carries its own tools (work package generator, test helpers, the sign font's source) and a setup guide for a new session (`documentation/development/NEW_SESSION_SETUP.md`) | ACCEPTED |
| D-122 | Act 2 stage 4 (WP-076): Xinyi General: Ah-Hui at the entrance, Jun alive or his badge by game hours (JUN_HOURS), evidence 2, Penglai's team on 1F, out of the building | ACCEPTED |
| D-121 | Human enemies (WP-144, the user's choice): Penglai Security guards with rifles; stage 1 the guard (post, patrol, investigate, combat, radio, search), stage 2 with the Nangang lab | ACCEPTED |
| D-120 | Act 2 stage 3 (WP-076): the night market: Maya in the camp's clinic, nightfall, Ah-Hui's milk tea, the raid (MarketRaid) and Tapioca Vortex, Maya joins; Maya and Ah-Hui live in the safehouse flat | ACCEPTED |
| D-119 | Act 2 stage 2 (WP-076): DJ Lulu's studio on No. 9's top floor (desk, records, transmitter, generator and aerial on the roof, the cat); mission 'Midnight Taipei'; Dr. Lin stays at the studio; Lulu's lead to the night market | ACCEPTED |
| D-118 | Act 2 (WP-076) refined into six stages run by Act2Director; stage 1: through the tunnels (the flood gates' winch, the tunnel beyond, the escape stair to Xinyi Anhe exit 2, Lulu's broadcast, Dr. Lin following); Lulu's studio goes in Lane 78 No. 9 | ACCEPTED |
| D-117 | Residential district stage 2 (WP-075 COMPLETE): the Anhe parking garage (four decks, ramps alternating sides through railed holes, a lost camp on 3F) and Lane 78 No. 9, a walk-up to climb to its roof | ACCEPTED |
| D-116 | Residential district stage 1 (WP-075): the Anhe lanes in Daan (`AnheLanes`): Lane 78, two alleys, four rows of walk-ups, four open shops, the pocket park and shrine, Xinyi Anhe exit 2, the garage site behind hoarding; stage 2 the garage and one walk-up | ACCEPTED |
| D-115 | Hospital stage 2 (WP-074 COMPLETE): dark inside (`T101Lighting.indoor_dim`), the trial ward darkest (blinds, flicker); trial patients (variant `patient`: see in the dark, hear more, PB-7 regrowth `regen_per_sec`); two ambush doors (once each, flags); Jun's hooks (`place_jun`, `open_xray`, the `jun_badge` item) for WP-076 | ACCEPTED |
| D-114 | Hospital (WP-074 stage 1): Xinyi General south of Xinyi South, 9 storeys; 1F (lobby, ER, radiology with the locked X-ray room, the locked pharmacy) and 8F (the trial ward, records, trial lab) open, 2F-7F and 9F sealed; evidence 2 as a flag; doses; a multi-storey stair bakes with Layers partitioning | ACCEPTED |
| D-113 | Night market stage 2 (WP-073 COMPLETE): three ambushes (shutters burst up as the player passes; saved, once each) and the night raid on the camp (`MarketRaid`: three waves, called to the barricade's gap by a repeated relayed alert, no leash; signals for WP-076's defence mission) | ACCEPTED |
| D-112 | Night market (WP-073 stage 1): Linjiang night market in the block west of Keelung Road and north of Xinyi Road: shophouse street with arcades, stall row, tarps, five open shops, a side lane and car park; the survivors' camp at the west end (Fude temple, clinic, kitchen, barricade with one gap, generator lights at night, safe zone), empty of people until WP-076; ambushes and the night raid in stage 2 | ACCEPTED |
| D-111 | MRT stage 2 (WP-072 COMPLETE): the west tunnel runs 270 m to shut flood gates (the way on to Xinyi Anhe and Daan for WP-076, marker MrtWestGate, flag mrt_gate_seen); four cross-passages, the first by a staff door at the platform's end; a maintenance room with the crew's log; a ventilation shaft; the stalled train walkable (doors open on the platform side). Openings that agents pass: tops at least 2.25 m and 1.6 m clear wide | ACCEPTED |
| D-110 | MRT (WP-072): Songshou station (invented) under Xinyi Road, entered from the pavement where the decorative entrance stood; concourse and island platform, a stalled train, track tunnels blocked for now; dark below ground (the sky's light and haze fade out on the way down); Act 1's escape ends at its entrance; Act 2 packages follow the bible's order (MRT, night market, hospital, residential, then WP-076) and travel between regions (WP-063) comes before Act 3 | ACCEPTED |
| D-109 | Act 1 (WP-071) is built in three stages. New Game starts in a prologue scene of its own (the FamiWay before the outbreak, 22:00, rain); the story in Taipei runs from mission flags (Act1Director), so loads resume; voiced scenes play voice-script lines with subtitles (StorySequence); the fever night skips to 07:30 | ACCEPTED |
| D-108 | Voice script v1 (WP-143): all 306 spoken lines of the game drafted from the bible (Acts 1-4, phones, radio, barks), voiced as placeholders; Taiwanese characters use Chinese voices (one voice in every language); a speech-recognition check on every line; later acts' lines are revised when their packages are built | ACCEPTED |
| D-107 | Voice script (WP-142): every spoken line is a row in `game/audio/voice/voice_lines.csv` (stable id, character, language, text, status); `tools/voice/generate_voice.py` makes placeholder voices offline with Kokoro (sherpa-onnx), only for changed lines; recordings replace them line by line; dialogue plays `<dialogue>.<node>` automatically | ACCEPTED |
| D-106 | Regions (WP-062): one RegionDefinition per region (`game/world/regions/<id>/region.tres`), a RegionManager autoload (current region, travel, threat and loot scale, region-scoped save keys); save version 2; the loading screen takes the old scene out before the new one enters | ACCEPTED |
| D-105 | Narrative bible v1.2 (WP-069): the recommended options; the lead is Su Zhen-wen ("Zhen", 26), his mother in Los Angeles; the Divine Slipper is Grandpa's slipper (阿公的拖鞋); the Temple Watch's leader is Master Wang; documentation/design/NARRATIVE_BIBLE.md | ACCEPTED |
| D-104 | Scope: Greater Taipei only (Taipei, New Taipei, Keelung); the escape off the island leaves from there; Hualien and Kaohsiung packages cancelled, Taichung's turned into Keelung | ACCEPTED (plan revision 3) |
| D-103 | M2 (vertical slice) signed off by the user at checkpoint 0088; PC-check items not answered are waived | ACCEPTED (WP-126) |
| D-102b | Taipei 101 stutter: floor navmeshes ship baked; floor navigation regions have no edge connections (links join the levels); the mall stays loaded to 60 m; one floor freed per frame | ACCEPTED (WP-141) |
| D-102 | Graphics audit: an automated scan for z-fighting surfaces, textures without mipmaps and close pop-in over the region and the kept tower storeys; full-height walls end 3 cm under the next floor; mall shelving moved into the shops | ACCEPTED (WP-140) |
| D-101 | Smoothness: the region compiles every shader at start behind a cover (ShaderWarmup); rain streaks are hidden under a roof (five rays up, or inside Taipei 101); ground overlays that can overlap are at least 1.2 cm apart | ACCEPTED (WP-139) |
| D-100 | The game's Taipei 101 keeps only its story storeys (B3-B1, the mall and 1F-5F, 33F, 35F, 88F-89F, 91F, 101F, the roof); the rest is sealed: never built, no lift stops, stair doors welded; no ambient people after the outbreak; a dead lift starts "Restore the Power" | ACCEPTED (WP-138) |
| D-099 | Store interiors are walkable by a 0.42 m capsule: 1.2 m staff doorway, 1.05 m staff aisle, gondola aisles of at least 1.2 m, tables only with a deepened front aisle; a flood-fill test proves every floor cell, container and appliance reachable | ACCEPTED (WP-137) |
| D-098 | Interior layout rules, checked by an audit test: no furniture in front of a doorway (0.9 m both sides) or a door's swing, none sunk into a wall, containers open into the room, window panes not cut by partitions | ACCEPTED (WP-136) |
| D-097 | Hero models from the user's packs: Quaternius zombies (one per variant) and survivors, Kenney cars (repainted) for every car, the drivable car and the garbage truck, Quaternius street trees and bin bags; a code-built Taiwanese scooter | ACCEPTED (WP-135) |
| D-096 | Faster rhythm: full QA every 3 packages or when the user asks (each package still runs its own and related tests); the user does a 15-minute PC check of the M2 build instead of the full manual checklist | ACCEPTED (the user, 2026-12-10); the cadence amended to every 5 packages by D-198 (the user, 2026-12-19) |
| D-095 | First-day dressing: the street looks almost normal (later-chapter signs and rubbish kept but not built, some shutters down); bags dropped at an abandoned garbage truck that still plays Für Elise, a noise lure the player can switch off; fresh signs of panic | ACCEPTED (WP-134) |
| D-094 | Photo-textured materials: the user's CC0 ambientCG pack (15 assets used) and generated 二丁掛 tiles; world-triplanar street and interior materials; district facades with per-storey grime (district_facade.gdshader) | ACCEPTED (WP-132) |
| D-093 | Taiwanese street details: iron window cages (plants, laundry), rooftop sheds and water tanks, a lantern row, an Earth God shrine, mailboxes, traffic mirrors, green pedestrian strips, more vertical signs, blue lane plates; two merged meshes | ACCEPTED (WP-133) |
| D-092 | Weather: clear / overcast / rain per 3-hour block (seeded chain; the first story evening rains from 19:30); wet asphalt and paving, puddles, rain streaks that stop at roofs, generated rain sound; rain masks quiet noises (-30%) and shortens infected sight (-20%); saved; console `weather`; power at night confirmed patchy (the user) | ACCEPTED (WP-131) | 2026-12-09 |
| D-091 | Visual polish before M3 (the user): 'almost normal, just after the outbreak', unmistakably Taiwanese, night after the user's references; a running story clock (48-minute day, new story at 16:30); sky-based ambient and per-hour looks; white LED street lamps, lit windows and light-box signs from sunset; Taipei 101 stays lit; Graphics quality Low/Medium/High; WP-130-135 | ACCEPTED (WP-130) | 2026-12-09 |
| D-090 | M2 candidate: the slice is completable from loot alone (2 painkillers on the open clinic shelves, fuel cans in the clinic's store bag and a B2 car boot); the Taipei 101 radio's power step counts only a real generator start; tower storeys more than one floor away are hidden while inside (lobby 2,118 -> 1,866 draw calls); manual checklist and sign-off with the user | ACCEPTED (WP-126) | 2026-12-09 |
| D-089 | Drivable car: one placeholder `DrivableCar` (VehicleBody3D, +Z forward, rear drive) in the Xinyi South parking lot; interact to get in and out (first free exit point; stays in if all are blocked); driving on the movement actions, jump = handbrake; first-person cockpit; no weapons or powers while driving; engine noise draws infected; saved in place | ACCEPTED (WP-057) | 2026-12-09 |
| D-088 | Uncle Rage: a shout and the red plastic stool raised (0.9 s), then one 360° sweep in 0.55 s at arm's length: every infected within 4 m hit once as the stool passes (60 damage, knockback 12 m/s away from the player), a ground shockwave ring; the camera never turns; syringe in the gang stash. Powers never reach through walls (`PowerEffect.clear_to`, `clip_to_world`) | ACCEPTED (WP-128) | 2026-12-09 |
| D-087 | Tapioca Vortex: a low milk tea swirl opens 7 m ahead (0.8 s grow), pulls every infected within 9 m with a clear line to its centre for 3 s (slide and stumble at the rim, lifted and circling within 2.5 m; no damage), then a burst (20 damage, knockback arcs within 4 m) and it collapses; walls block the pull; syringe on the FamiWay drinks shelf | ACCEPTED (WP-127) | 2026-12-09 |
| D-086 | Divine Slipper: a 0.5 s aim with the slipper raised at arm's length, then it homes at 24 m/s on the nearest infected ahead (16 m, 140°), slaps (25 damage, knockback arc) and bounces to the nearest unhit infected within 9 m, up to 6 hits, then returns; no target: straight out 16 m and back; syringe: the survivor's thanks | ACCEPTED (WP-107) | 2026-12-09 |
| D-085 | Beehive Blast: a rack ahead-right, 0.9 s fuse anticipation, 48 rockets over 1.4 s into a 14 m / 120° cone (14 damage per burst within 1.6 m, knockback), area lit, 60 m noise, burn-out; syringe in the clinic treatment cabinet | ACCEPTED (WP-106) | 2026-12-09 |
| D-084 | Powers framework: PowerDefinition resources, PowerCaster (unlock by syringe, one equipped, Q cast / Z switch, serum + cooldown, wind-up then effect), PowerEffect base, Infected.fling knockback arcs, serum vials | ACCEPTED (WP-105) | 2026-12-09 |
| D-083 | Signature powers (user input 2026-12-08): Beehive Blast, Divine Slipper, Tapioca Vortex, Uncle Rage; all four collectable, one equipped at a time (BioShock style); serum meter + cooldown, no infection link; knockback arcs instead of ragdolls; the rocket rack weapon is removed | ACCEPTED | 2026-12-09 |
| D-082 | Dialogue: DialogueDefinition resources (nodes, conditional choices, actions); a Dialogue runner and a subtitle DialogueBox; English source texts as tr() keys; restart at the start node | ACCEPTED (WP-053) | 2026-12-09 |
| D-081 | Survivor NPC: AIAgent with Wait / Follow / Fight / Flee; interacting toggles follow and wait; infected target the nearest visible human; placeholder survivor in the Lane B walk-up; free roam no damage | ACCEPTED (WP-052) | 2026-12-09 |
| D-080 | Taipei 101 loot and missions: containers on streamed floors at navmesh spots chosen from the floor key, state kept by container id (provider t101_loot); keycard desks; 'Mall pharmacy' (kiosk board) and 'Radio on 89F' (lobby note) | ACCEPTED (WP-050) | 2026-12-09 |
| D-079 | Taipei 101 access in story mode: lifts dead until the B2 generator is fuelled; keycards for the sky-lobby shuttles and observatory lifts; fire-stair doors move one storey (debris above 33F and 57F); power saved | ACCEPTED (WP-049) | 2026-12-09 |
| D-078 | Mall and parking infected: every mall level two zones in one group capped at 4 alive (the atrium shows all levels); two zones per parking level; navigation links along escalators and down parking ramps | ACCEPTED (WP-125) | 2026-12-08 |
| D-077 | Infected on streamed Taipei 101 floors: per-floor navmesh baked on load (worker), two spawn zones per office storey and one in the lobby, stored by count on unload and restored on load; the lobby's south entrance opens in story mode | ACCEPTED (WP-048) | 2026-12-08 |
| D-076 | Taipei 101 floors build on a WorkerThreadPool task; the main thread only adds the finished floor; streamed collision uses shape owners (Godot 4.2 read thread guard) | ACCEPTED (WP-051) | 2026-12-08 |
| D-075 | Rare firearms: police shotgun (8 pellets, pump) only in the police locker table; worn gang pistol only in the gang_stash table, one stash on the Xinyi Rd arcade | ACCEPTED (WP-123) | 2026-12-08 |
| D-074 | Improvised ranged: beehive rocket rack (volley, small fires, very loud), speargun (pins, recoverable), flare gun (red burning lure), PVC cannon (rebar, steep drop, slow reload); generic pellets and on-impact options | ACCEPTED (WP-122) | 2026-12-08 |
| D-073 | Melee arsenal: wok, bamboo spear, MRT hammer, fire extinguisher (secondary spray stuns), golf umbrella (opens, blocks bites); data plus two generic WeaponDefinition options (secondary, block_types) | ACCEPTED (WP-110) | 2026-12-08 |
| D-072 | Throwables: ThrowableItemPD kinds (impact, firecracker, blast, fire); select from inventory, hold G for a predicted arc, release to throw; effects as scene nodes (FireArea, FirecrackerString, ButaneProp) | ACCEPTED (WP-111) | 2026-12-08 |
| D-071 | Crafting: recipes as resources; safehouse workbench menu draws on inventory then storage; tools kept; weapon mods are new items with their own WeaponDefinition | ACCEPTED (WP-045) | 2026-12-08 |
| D-070 | Sleep: E on the safehouse bed; TimeSkip moves the clock and calls on_time_skip on every time-based system; refused unbolted / infected within 20 m / bleeding; +4 % health per hour when fed; autosave | ACCEPTED (WP-044) | 2026-12-08 |
| D-069 | Store kiosks: services from the brand's kiosk_services (news and board everywhere, map with printing, pass with tickets); prints once per kiosk; flags map/<district> and pass/printed; board starts side missions; needs power | ACCEPTED (WP-116) | 2026-12-08 |
| D-068 | Store power: StorePower per store (grid flag or fuelled generator + breaker); spoilage per store clock (3 days without power); microwave, coffee/hot water, automatic or forced doors; saved per store | ACCEPTED (WP-115) | 2026-12-08 |
| D-067 | 7GO downtown store on Xinyi Rd in the store building's 11 m arcade opening (layout data + seating_corner); food guarantee moved to fresh/3; reachability probe tries every side | ACCEPTED (WP-114) | 2026-12-08 |
| D-066 | District dressing and draw calls: dressing as one merged mesh + one MultiMesh + labels from signage.json with a subset Noto Sans TC (OFL); Taipei 101 lifts limited to 120 m (game-side VisibilityLimiter); tower barricades merged | ACCEPTED (WP-037) | 2026-12-08 |
| D-065 | Survival doors: every kit door is a SurvivalDoor (COGITO door + health/Damageable, planks, pry forcing, breaking, saved); closed breakable doors are on a chase-only nav layer; stuck chasers break them; the safehouse flat door is unbreakable | ACCEPTED (WP-010) | 2026-12-07 |
| D-064 | Group alerting: a sight alert screams (SCREAM noise) and alerts infected in range towards the screamer's last known player position; relays never scream, 20 s cooldown, max 3 screams per 4 s; chasers fan out and separate; navigation avoidance on | ACCEPTED (WP-027) | 2026-12-07 |
| D-063 | Infected variants as InfectedSettings data (runner, brute, crawler) with four generic hooks: collider size, stagger_min_damage, attack_knockback (PlayerController.push), apply_settings() for pooled bodies; district zones get a variant each | ACCEPTED (WP-026) | 2026-12-07 |
| D-062 | Combat feedback: one CombatFeedback component bound to wieldable signals and the player's Damageable; code-drawn hit marker (body/head/kill) and hurt arcs; camera shake via camera offsets with an accessibility switch | ACCEPTED (WP-020) | 2026-12-07 |
| D-061 | Fatigue: a 'Rest' bar drained by hours awake and stamina spent; tired / exhausted lower max stamina; sleep and coffee restore; never kills | ACCEPTED (WP-030) | 2026-12-07 |
| D-060 | Infection: exposure 0-100 in four stages from bites; symptoms, suppressant / antiviral / rest; never kills; own folder game/systems/infection/ | ACCEPTED (WP-031) | 2026-12-07 |
| D-059 | M2 plan: every M2 package detailed; EPIC splits (WP-110 → 110/122/123, WP-114 → 114 + WP-124 in M3, WP-048 → 048/125); new WP-126 sign-off; region architecture WP-062 stays M3 | ACCEPTED (M2 planning) | 2026-12-07 |
| D-057 | Ranged weapons: WeaponDefinition ranged fields + RangedWeaponItemPD (magazine = charge) + one generic RangedWieldable; hitscan rays / simulated projectiles (no bodies); pistol only from police_locker | ACCEPTED (WP-019) | 2026-12-07 |
| D-056 | Death: pause + EFT death screen (load last save / return to safehouse / main menu); respawn penalty = backpack into a saved bag at the death spot, 50 % health, needs >= 30, effects cleared (PROPOSED values) | ACCEPTED (WP-042) | 2026-12-07 |
| D-055 | Save: EFTSave autoload with save version 1, migration hook run before other providers, region-change autosave; equipment saves equipped charges | ACCEPTED (WP-041) | 2026-12-07 |
| D-054 | Supply Run: sequential collect-by-category steps (store, clinic) then return; starts on first safehouse entry in story mode; reward flags; QA runner disables auto-start | ACCEPTED (WP-040) | 2026-12-07 |
| D-053 | Xinyi South encounters: quiet vs dangerous route, 7 zones (caps 16, budget 12), loot guarantees for the Supply Run, door navigation links | ACCEPTED (WP-036) | 2026-12-07 |
| D-052 | Objectives: MissionObjective subclasses + per-objective ObjectiveWatcher fed by a MissionManager event bus (no polling); ObjectiveArea / ObjectiveTarget world nodes; MissionTracker HUD with toggleable marker | ACCEPTED (WP-039) | 2026-12-07 |
| D-051 | Status effects: StatusEffect resources + StatusEffects component on the player (timed or until treated, health over time, speed via EFTCarry modifiers, suppression); bleeding/limp from damage; MedicalItemPD cures/applies | ACCEPTED (WP-029) | 2026-12-07 |
| D-050 | Hunger and thirst: NeedAttribute pair on the player + SurvivalNeeds (in-game-hour decay, low = stamina regen x0.5, empty = 1 HP/min each down to a 10 % floor, off in free roam/pause/UI); FoodItemPD restores | ACCEPTED (WP-028) | 2026-12-07 |
| D-049 | Population: InfectedSpawnZone boxes + one PopulationManager per region (5 Hz tick, global budget, pooled infected, out-of-view spawns, despawn far/unseen, 3 LOD tiers, cleared zones saved) | ACCEPTED (WP-025) | 2026-12-07 |
| D-048 | Weapons: WeaponDefinition data + MeleeWeaponItemPD (COGITO wieldable item, durability = charge) + one generic MeleeWieldable node; light/heavy/block, sphere sweep, stamina, wear | ACCEPTED (WP-018) | 2026-12-07 |
| D-047 | First-person weapon rig: game-side FPWeaponRig (arms, opt-in ADS, sway, bob, recoil) on top of COGITO wieldables; Aim helper; infected bodies on the AI layer only | ACCEPTED (WP-007) | 2026-12-07 |
| D-046 | Infected attacks: Attack state with wind-up, one sphere hit check at impact, recovery, cooldown; swipe (blunt) or bite (bite + exposure signal); damage through the target Damageable | ACCEPTED (WP-024) | 2026-12-07 |
| D-045 | Infected behaviour: framework Idle/Wander + Investigate/Chase/Search/Return/Stunned/Dead states; Infected routes perception, noise, damage and death signals into transitions | ACCEPTED (WP-023) | 2026-12-07 |
| D-044 | Infected perception: timer-based sight with awareness 0..1 (distance, angle, stance, light), calm/suspicious/alerted with hysteresis; hearing sets investigate targets but cannot alert alone | ACCEPTED (WP-022) | 2026-12-07 |
| D-043 | Infected base: Infected extends AIAgent (scene inherits humanoid_npc), InfectedSettings per variant, bone-attached Area3D hit zones on the AI layer, corpse then pool release, registry only while in the world | ACCEPTED (WP-021) | 2026-12-07 |
| D-042 | Humanoid animation: AnimationTree built at runtime from logical clips (blend space, time scale, one-shot, alive/dead transition); driven by LocomotionAnimator + Damageable; models face −Z via catalog yaw | ACCEPTED (WP-006) | 2026-12-07 |
| D-041 | Asset catalog: logical IDs in AssetCatalog with sockets, clip maps and placeholders; wrappers CatalogVisual/HumanoidVisual; KayKit CC0 characters (stylised) as placeholders; project-made weapon and arms primitives | ACCEPTED (WP-004) | 2026-12-07 |
| D-040 | Noise: NoiseSystem autoload, NoiseListener registered in EntityRegistry, wall occlusion halves the radius with a ray cap per event, player noise by gait | ACCEPTED (WP-017) | 2026-12-07 |
| D-039 | Damage pipeline: DamageInfo + Damageable component on the COGITO health attribute + HitZone collider tags; HitboxComponent not used for EFT content; body armour as an EFTItemData fraction on the torso | ACCEPTED (WP-016) | 2026-12-07 |
| D-038 | Starting safehouse: 4F east flat of the walk-up east of Lane A, open balcony facing Taipei 101; New Game starts on the balcony; LootContainer persistent storage; SafeZone API for spawners and respawn | ACCEPTED (WP-035; spot PROPOSED for user review, D-023) | 2026-12-06 |
| D-037 | Building interiors are built at runtime with the district (no separate interior scenes or streaming yet); apartment section via InteriorKit; Layers navmesh partitioning for Xinyi South; WP-034 split into 034a (apartment) and 034b (commercial) | ACCEPTED (WP-034a, WP-034b) | 2026-12-06 |
| D-036 | Store kit: StoreBuilder builds a StoreInstance from StoreLayout + StoreBrand, geometry merged per material, stock one MultiMesh per product label, lootable fixtures as LootContainers; WP-033 split into 033a (kit) and 033b (FamiWay in Xinyi South) | ACCEPTED (WP-033a) | 2026-12-06 |
| D-035 | Store brands as StoreBrand resources; original art generated by a script in the repo; Chinese text baked into textures with Noto Sans CJK TC (OFL), no CJK font file added yet | ACCEPTED (WP-113) | 2026-12-06 |
| D-034 | Loot: LootTable resources rolled once when a LootContainer's first search completes; seed = container id + save salt + reroll count; containers saved in place, unsearched ones as flags only | ACCEPTED (WP-015) | 2026-12-06 |
| D-033 | Inventory screen wraps COGITO's inventory interface (grids, held item, container panel); the game keeps running while it is open | ACCEPTED (WP-014) | 2026-12-05 |
| D-032 | Equipment: EquipmentPD slots matched by category + tag, kept outside the inventory; quick slots bound by item key, unbound slots keep COGITO hotbar | ACCEPTED (WP-013) | 2026-12-05 |
| D-031 | Carry weight: EFTInventoryPD subclass enforces the hard limit, EFTCarry component applies thresholds; values in CarrySettings | ACCEPTED (WP-012) | 2026-12-05 |

---

### D-001 Stay on Godot 4.2.2
- **Status:** ACCEPTED · **Date:** 2026-12-05
- **Decision:** keep Godot 4.2.2-stable for development.
- **Reason:** the framework, the Taipei 101 level and all 19 test suites are built and verified on 4.2.2; upgrading now adds risk without a feature the MVP needs.
- **Consequences:** do not use features added after 4.2. An upgrade can be proposed later as its own work package (full QA must pass on the new version).

### D-002 Build on the Cogito-derived framework
- **Status:** ACCEPTED · **Date:** 2026-12-05 (framework created in earlier work)
- **Decision:** use `framework/` + `modules/` (COGITO commit `600c7ba`, restructured and extended) as the foundation.
- **Reason:** working, tested player, interaction, save/load, scene management, UI, world and AI foundations.
- **Consequences:** respect its conventions (attributes, save providers, interaction components). Some COGITO parts (wieldables, immersive-sim) do not fit a third-person action game and are kept as optional modules.

### D-003 Game code in `res://game/`
- **Status:** ACCEPTED · **Date:** 2026-12-05
- **Decision:** all Escape from Taiwan code and content goes in `res://game/`, with the layout in TECHNICAL_ARCHITECTURE.md. The framework stays genre-neutral; generic improvements go into `framework/` with tests.
- **Reason:** keeps the reusable foundation clean, avoids moving hundreds of COGITO files (the design brief allows preserving sound existing conventions), and makes game changes easy to find.
- **Consequences:** the brief's proposed top-level folders (`core/`, `player/`, `systems/`…) live under `game/` instead of `res://`.

### D-004 Management documentation in `documentation/`
- **Status:** ACCEPTED · **Date:** 2026-12-05
- **Decision:** the Escape from Taiwan management system lives in `documentation/` with the structure required by the management brief. Existing framework documents (`README.md`, `ARCHITECTURE.md`, `SYSTEMS.md`, `DEVELOPMENT_GUIDE.md`, `INSTALLATION.md`, `CHANGELOG.md`, `docs/`, `taipei101/README.md`, `taipei101/docs/REFERENCE.md`) stay where they are as framework/level reference.
- **Reason:** the existing `docs/` folder holds framework audit material; mixing would blur the source of truth.
- **Consequences:** `documentation/` is authoritative for project state and planning. Root `CHANGELOG.md` remains the framework changelog; `documentation/progress/CHANGELOG.md` is the game changelog by checkpoint.

### D-005 ZIP checkpoints
- **Status:** ACCEPTED · **Date:** 2026-12-05
- **Decision:** after every session, `python3 tools/checkpoint/make_checkpoint.py` writes `deliveries/EscapeFromTaiwan_Checkpoint_NNNN.zip` (complete project, excluding `.git/`, `.godot/`, `.qa_logs/`, `deliveries/`, caches) and verifies it (zip test, required files, extraction, optional headless import + project check). Existing archives are never overwritten.
- **Reason:** the management brief requires transferable full snapshots; `.godot/` is regenerated on import; `.git/` history is over 1.5 GB (COGITO asset history).
- **Consequences:** the first open of an extracted checkpoint re-imports assets (a minute or two). Git history is not in the ZIP; the ZIP plus documentation is the hand-over mechanism.

### D-006 Git branch and commits
- **Status:** ACCEPTED · **Date:** 2026-12-05
- **Decision:** develop on branch `escape-from-taiwan` (created from `taipei101`). One commit per completed work package, message starting with the WP ID.
- **Consequences:** branches `framework` and `taipei101` remain as history. If a session receives only a ZIP (no `.git/`), it may run `git init` and commit; the documentation, not git, is the source of truth.

### D-007 Testing approach
- **Status:** ACCEPTED · **Date:** 2026-12-05
- **Decision:** keep the headless harness (`tools/qa/run_checks.sh`, `test_runner.tscn`, `test_case.gd`). Every work package adds `tools/qa/tests/test_eft_*.gd` covering its acceptance criteria and must leave the full suite passing.
- **Consequences:** tests must not need a GPU or display; visual checks use the Taipei 101 screenshot tool where a renderer is available.

### D-008 Third person only in gameplay
- **Status:** SUPERSEDED by D-021 (user direction, 2026-12-05) · **Date:** 2026-12-05
- **Decision:** free-orbit camera while exploring, shoulder camera while aiming; first person disabled for the game player.
- **Reason:** the design brief specifies third-person gameplay.
- **Consequences:** interaction reach and aiming must work from a camera behind the character.

### D-009 Taipei 101 at real scale
- **Status:** ACCEPTED · **Date:** 2026-12-05 (level built earlier at real scale with verified data)
- **Decision:** keep the tower, podium and immediate Xinyi blocks at real scale; compress the surrounding playable region around it.
- **Consequences:** region design (WP-062) places Taipei 101 as a sub-area; its generators stay data-driven.

### D-010 Character and animation asset source
- **Status:** ACCEPTED (user, 2026-12-05): option 1, CC0 assets for now, and every asset must be swappable · **Date:** 2026-12-05
- **Question:** where do humanoid models and animations come from?
- **Options:**
  1. CC0 libraries (for example Quaternius "Universal Animation Library" and its mannequins, or Kenney animated characters) – free, no attribution required, stylised/low-poly.
  2. Adobe Mixamo characters/animations – free for use in games under Adobe's terms (an Adobe account is needed; redistribution of raw files is restricted), more realistic.
  3. Purchased marketplace packs (realistic civilians and zombies) – cost, licence per seat/project.
  4. Commissioned or self-made assets.
- **Recommendation:** start with option 1 for development (licence-safe, works with Godot's humanoid retargeting) and keep the pipeline retargetable so higher-quality assets can replace it.
- **Decision:** CC0 sources (Quaternius, Kenney, Poly Haven, ambientCG, Poly Pizza CC0 items). Gameplay refers to assets only through logical IDs in an asset catalog (`game/assets/asset_catalog.tres`) and visual wrapper scenes, so a model can be replaced by changing one catalog entry (WP-004). Every file is recorded in `assets/LICENSES.md`.
- **Note:** sessions may be unable to download from the internet; the user may need to upload asset packs.
- **Unblocks:** WP-004 → WP-006, WP-007.

### D-011 New third-person weapon system
- **Status:** SUPERSEDED by D-022 (first person makes COGITO wieldables the right base) · **Date:** 2026-12-05
- **Decision:** implement weapons in `game/systems/combat/`; do not build gameplay on COGITO wieldables.
- **Reason:** wieldables are first-person viewmodels with demo items (toy pistol, laser rifle).
- **Consequences:** `modules/wieldables` stays for COGITO demos and as reference.

### D-012 Mission framework approach
- **Status:** ACCEPTED (WP-038) · **Date:** 2026-12-05, decided 2026-12-07
- **Options:** extend CogitoQuestManager and its resources, or write a new MissionManager that copies its save-provider pattern.
- **Decision:** a new `MissionManager` autoload (`game/systems/missions/`). Reasons found in `modules/quests`: quest state (counter, completed flag, description) lives inside the quest resources themselves, which are shared and saved as whole objects; one integer counter per quest; int ids; no prerequisites, rewards, failure conditions or repeatability. Extending it would have meant rewriting most of it. COGITO's quests stay as they are (demo scenes, simple counters).
- **Model:** `MissionDefinition` resources (read-only) in `res://game/missions/`, scanned at start; all state in the manager: per mission status (ACTIVE / COMPLETED / FAILED; LOCKED and AVAILABLE are computed), objective progress, elapsed active time, completions. `MissionObjective` kinds FLAG and MANUAL; WP-039 adds subclasses that listen to game signals.
- **Flags:** global flags are `CogitoSceneManager` global state under `flag/<name>`, set through `MissionManager.set_flag()` (which re-checks FLAG objectives and failure flags). They are saved with the player state and cleared by a new game.
- **Rewards:** items go into the inventory, or are dropped at the player's feet if they do not fit; flags are set to true.
- **Failure:** any `fail_flags` true, `time_limit_minutes` of active play (frames clamped, not in free roam), or the player's death (`fail_on_death`). Repeatable missions can start again after completing or failing.
- **Save:** provider "missions" (priority 10). A new game resets the manager through CogitoSceneManager's new `new_game_started` signal; a save without mission data resets it through the new `reset_save_data()` hook.

### D-013 Fictionalised geography and branding
- **Status:** ACCEPTED (design brief) · **Date:** 2026-12-05
- **Decision:** regions are fictionalised and compressed; real landmarks may appear; shop, company and product names are invented; no real logos.

### D-014 Procedural generation for architecture
- **Status:** ACCEPTED · **Date:** 2026-12-05
- **Decision:** generators (MeshKit and similar) may produce buildings and blockouts; final art can replace them later.
- **Reason:** proven in Taipei 101; fast iteration; consistent real-world scale.

### D-015 Single-player
- **Status:** ACCEPTED (user, 2026-12-05) · **Date:** 2026-12-05 – single-player only. No networking code, no authority model; saves, AI and physics assume one local player.

### D-016 Firearm availability
- **Status:** ACCEPTED (user, 2026-12-05) · **Date:** 2026-12-05
- **Decision:** firearms are rare, as they would be in Taiwan. Real guns come only from specific places: police stations and police boxes, and gang hideouts (a KTV club or bar); later possibly military or coast guard posts. Most weapons are fun improvised melee and ranged weapons with a Taiwanese flavour.
- **Arsenal:** the proposed list is in GDD section 7 (to be confirmed through play-testing). MVP: bat, cleaver, scooter lock, pipe, nail gun, slingshot, police pistol (WP-018/019); the rest in WP-110/111.

### D-017 Target hardware
- **Status:** ACCEPTED (user answer during the Taipei 101 work) · **Date:** 2026-12-05
- **Decision:** mid-range PC (GTX 1660 / RX 580 class), 1080p, 60 fps.
- **Consequences:** performance budgets in TESTING_STRATEGY.md; measurements on real hardware are still missing (KI-004).

### D-018 Renderer
- **Status:** ACCEPTED · **Date:** 2026-12-05 – Forward+, occlusion culling enabled in project settings; Taipei 101 uses box occluders that switch off when the camera is inside.

### D-019 Work package detail levels
- **Status:** ACCEPTED · **Date:** 2026-12-05
- **Decision:** WP-000 to WP-043 (the MVP path) and WP-102 have detailed files; WP-044 to WP-101 are outline entries in the register and get a detailed file (and are split if large) when they become next in line.
- **Reason:** later packages depend on decisions and results not yet known; detailing them now would produce speculative plans.

### D-020 AGENTS.md
- **Status:** ACCEPTED · **Date:** 2026-12-05 – a short `AGENTS.md` at the root tells any AI coding agent (Cursor, Claude Code and others) to follow `documentation/development/AI_SESSION_PROTOCOL.md`.

### D-021 First-person gameplay camera
- **Status:** ACCEPTED (user, 2026-12-05) · **Date:** 2026-12-05 · supersedes D-008
- **Decision:** gameplay uses the first-person camera. Third-person and orbit cameras stay in the framework and are enabled only in free-roam debug mode (D-024).
- **Reason:** the COGITO foundation is designed for first person: interaction, wieldables, viewmodels and headbob all work as built, and humanoid assets are needed only for NPCs.
- **Consequences:** WP-005-009 were rewritten for first person; first-person arms are needed (WP-004/007); character customisation becomes less important (WP-091).

### D-022 Gameplay weapons on COGITO wieldables
- **Status:** ACCEPTED · **Date:** 2026-12-05 · supersedes D-011
- **Decision:** weapons are wieldables, extended with game-side weapon data (`WeaponDefinition`) and systems in `game/systems/combat/`. Do not edit `modules/cogito_kit`; subclass or compose.
- **Consequences:** the COGITO demo weapons keep working; weapon models come from the asset catalog.

### D-023 First level and starting safehouse location
- **Status:** ACCEPTED (user: first level in Taipei, safehouse on the Taipei 101 map) · exact spot PROPOSED · **Date:** 2026-12-05
- **Decision:** the MVP area is *Xinyi South*, the residential lanes south of Xinyi Road Section 5, across the road from Taipei 101 (level coordinates roughly x -191..66, z 95 and beyond). The safehouse is an apartment unit there with a window or balcony facing the tower. The placeholder start marker is at about (-40, 0, 150) until WP-032/035 fix the final spot.
- **Reason:** the area currently holds only generic solid blocks, so it can be replaced without touching the verified Taipei 101 data. It is typical Taipei housing (walk-ups, qilou arcades, scooters), and the tower looms over it.
- **Consequences:** the earlier "prototype district" is now Xinyi South inside the Taipei region; the generic city generator must reserve the area. Taipei 101 entrances are barricaded in story mode until P12.
- **Current state:** no building except Taipei 101 can be entered (CURRENT_PROJECT_STATE.md section 13).

### D-024 Game modes and free roam
- **Status:** ACCEPTED (user) · **Date:** 2026-12-05
- **Decision:** the game has a Story mode and a Free Roam debug mode reached from the main menu. Free roam has no enemies or survival pressure; it has noclip, teleports, time control and all cameras (WP-104).
- **Consequences:** every system that spawns enemies or applies pressure must check the mode (DEVELOPMENT_RULES.md, "Game modes").

### D-025 Serum powers
- **Status:** ACCEPTED (user direction: BioShock-style powers from a serum made by the same lab whose experiment caused the outbreak) · design details PROPOSED · **Date:** 2026-12-05
- **Decision:** powers are cast with the left hand and fuelled by a serum meter. Using them raises infection exposure, which ties them to the infection system. The proposed list, the lore (an invented company, *Penglai Biomedical*) and the progression are in GDD sections 2 and 7a.
- **Consequences:** new phase P29 (WP-105-109), placed after combat and survival; powers target the Vertical Slice (M2), not the MVP.
- **Open:** final power list; whether one power enters the MVP.

### D-026 Taipei region scene
- **Status:** ACCEPTED – implemented in WP-001 (checkpoint 0003) · **Date:** 2026-12-05
- **Decision:** `game/world/regions/taipei/taipei_region.tscn` instances the Taipei 101 part scenes and adds the game layer (player, safehouse marker, HUD, later districts and spawns), with outbreak state on (WP-047). The existing `taipei101/scenes/taipei101.tscn` stays as a showcase with street life, and its tests keep passing.

### D-027 Convenience stores: 7GO and FamiWay
- **Status:** ACCEPTED (user direction and concept, 2026-12-05); mechanics PROPOSED · **Date:** 2026-12-05
- **Decision:** convenience stores are a core location type and service network in every region.
  - **Chains:** two fictional chains, as specified in the user's concept: **7GO** (urban; green/orange/red) and **FamiWay** (neighbourhood; blue/green/white).
  - **Kit:** one modular, brand-driven store kit; brands are data (`StoreBrand`).
  - **Reference stores:** the FamiWay in Xinyi South (MVP) and a 7GO downtown (Vertical Slice), with regional variants after that.
  - **Design document:** `documentation/project/CONVENIENCE_STORES.md`.
- **Rules:**
  - Logos, wordmarks, chimes, mascots and product names are original. Do not copy real stripe patterns or logo shapes (D-013).
  - The names and colours echo real Taiwanese chains on purpose. WP-100 reviews them before release; renaming is a data change.
- **Consequences:**
  - New phase P30 (WP-114-120).
  - WP-113 and the rewritten WP-033 are on the MVP path.
  - WP-040's Supply Run uses the FamiWay store.

### D-028 Control scheme
- **Status:** ACCEPTED (WP-002) · **Date:** 2026-12-05
- **Decision:**
  - **Keyboard and mouse:** an FPS layout. LMB attack/fire, RMB aim/block, F use, E pick up (COGITO's convention), R reload, V melee, G throw, Q power, Z power cycle, T flashlight, Tab inventory, M map, J journal.
  - **Developer keys:** on the F-row (F1 console, F2 teleport, F3 overlay, F5 camera, F6/F7 time, F8 lift skip), plus N for noclip. They never sit on a gameplay key.
  - **Gamepad:** CoD-like, with four documented shared buttons (X, Y, LB, Back) resolved by context or tap/hold.
  - **Journal on gamepad:** reached through the inventory screen tabs.
- **Reason:** first-person defaults players already know; leaves room for the left-hand power (Q/LB); keeps debug keys out of the way.
- **Consequences:**
  - Packages that implement a shared gamepad action must implement its context or tap/hold rule.
  - UI hints use `InputLabels`.
  - The Taipei 101 showcase keys moved from V/T/Y/X to F5-F8.
  - In-game rebinding is WP-121.

### D-029 Xinyi South layout, procedural helpers, story play area
- **Status:** ACCEPTED (WP-032). The layout is PROPOSED for user review, with screenshots in `documentation/progress/evidence/cp0011/` · **Date:** 2026-12-05
- **Layout:** as in `game/world/regions/taipei/xinyi_south/PLAN.md`. The district is x -110..-10, z 95..190, with lanes A and B, Alley C, four buildings and a parking lot. The safehouse is the 4-storey walk-up east of Lane A.
- **Procedural helpers:** `MeshKit` and `T101Materials` stay in `taipei101/`; game code depends on them. Move them to `game/world/procedural/` or the framework when a second region needs them.
- **Generic city:** a game district is reserved through `T101NeighboursBuilder.reserved_rects`, not through a layout constant, so the showcase keeps its buildings.
- **Story play area (MVP):** x -193..68, z -126..192 (Xinyi South, Xinyi Rd, the Taipei 101 block), enforced by invisible walls and marked with jersey barriers. It widens as the story opens new areas.

### D-030 Item data by composition
- **Status:** ACCEPTED (WP-011) · **Date:** 2026-12-05
- **Options considered:**
  1. Subclass every COGITO item class (EFTConsumableItem, EFTAmmoItem, EFTWieldableItem, …). This duplicates the same fields in each, because GDScript has no mixins.
  2. Add game fields to `InventoryItemPD` in the inventory module. This edits a framework module with game-specific data (category list, rarity).
  3. **Composition:** an `EFTItemData` resource stored as metadata `eft` inside the item's own `.tres`.
- **Decision:** option 3.
  - Items stay ordinary COGITO resources (`ConsumableItemPD`, `AmmoItemPD`, …) and keep their behaviour.
  - Game data (id, category, weight, value, rarity, tags, model id) is read with `EFTItemData.of(item)`.
  - Saves keep working, because COGITO stores items by resource path and the metadata lives in the same file (tested).
  - `ItemDatabase` (autoload) scans `game/items/definitions/**` and finds items by id.
- **Rules:**
  - Ids are snake_case and never reused. The file is named `<id>.tres` and lives in the folder of its category.
  - Every item has a `drop_scene`; `game/items/pickups/generic_item_pickup.tscn` is the default.
  - World models come from the asset catalog via `model_id` (WP-004).

### D-031 Carry weight
- **Status:** ACCEPTED (WP-012) · **Date:** 2026-12-05
- **Options considered:**
  1. Check the weight in every caller (pickup component, take-all, inventory UI). Four framework call sites, easy to miss one.
  2. **Subclass the inventory** (`EFTInventoryPD extends InventoryPD`) so every route that adds an item checks the limit, plus a **component** (`EFTCarry`) on the player for thresholds and movement.
- **Decision:** option 2. The inventory enforces only the hard limit it is given; the component owns the rules and the player effects.
- **Values** (`game/systems/inventory/carry_settings_default.tres`):
  - limit 20 kg + `carry_bonus_kg` (equipment, WP-013);
  - burdened above 70 % of the limit: speeds x0.85, sprinting drains stamina x1.5;
  - over-encumbered above the limit: speeds x0.6, no sprinting;
  - hard limit 1.5 x the limit: pickups, take-all and UI drops that would pass it are refused with a hint;
  - items without `EFTItemData` (COGITO demo items) weigh 0.5 kg.
- **Rules:**
  - The weight is recomputed on `inventory_updated` only, never per frame, and is never saved: it is derived from the saved inventory.
  - Closing the inventory UI returns a held item even past the limit, so no item is lost.
  - Free roam tracks the weight but applies no limit or slowdown (D-024).

### D-032 Equipment and quick slots
- **Status:** ACCEPTED (WP-013) · **Date:** 2026-12-05
- **Equipment store:** equipped items leave the inventory and live in `EquipmentPD` (saved by `EFTEquipment`, key "equipment", applied after the inventory). `EFTCarry` adds their weight once.
- **Slots:** melee (weapon + melee), long gun (weapon + long_gun), sidearm (weapon + sidearm), backpack (clothing + back), body armour (clothing + armour), light (tool + light). The table is data in `EquipmentPD.SLOT_DEFS`; items qualify through `EFTItemData` category and tags.
- **Backpacks:** `EFTItemData.carry_bonus_kg` and `extra_slots`. Equipping appends slots; unequipping moves items out of the extra slots and is refused if they would not fit.
- **Quick slots:** bound by item key (EFT id, or resource path for COGITO items), one slot per item. Pressing uses a consumable, wields/puts away a wieldable, or equips equipment. A bound slot consumes the key; unbound slots fall through to COGITO's hotbar (use inventory slot 1-4), keeping COGITO's behaviour.
- **Using equipment** in the inventory (the COGITO "use" action) equips it, so the current inventory UI can equip before WP-014.
- **Options rejected:** keeping equipped items in inventory slots with a flag (every inventory operation would need to skip them, and the COGITO UI could drop or move them); replacing COGITO's hotbar (WP-013 risk note: extend, not replace).

### D-033 Inventory screen
- **Status:** ACCEPTED (WP-014) · **Date:** 2026-12-05
- **Options considered:**
  1. A new inventory screen replacing COGITO's interface.
  2. **Wrap COGITO's interface:** keep its slot grids, held-item logic, container panel, Take All and gamepad slot actions; an `EFTInventoryScreen` child lays them out and adds the EFT panels.
- **Decision:** option 2. COGITO's behaviour is tested and saves/loads already work with it; the EFT screen only moves its two grids into its own columns and talks to `EFTCarry` and `EFTEquipment`.
- **Interaction model:** pick up and place (COGITO). Holding an item and pressing an equipment slot equips it; pressing a quick slot assigns it (the item stays held). Empty-handed, an equipped slot unequips and a quick slot clears. Keyboard 1-4 assigns the hovered item. Mouse drag and drop is added on top (press on a slot, release on another slot or panel).
- **Gamepad:** the D-pad is both the quick-slot keys and UI navigation, so number-key assignment is keyboard only; gamepad players use the quick-slot panel.
- **Time:** the game keeps running while the inventory is open (COGITO's behaviour; survival pressure stays). Revisit if play tests find it too harsh.

### D-034 Loot tables and containers
- **Status:** ACCEPTED (WP-015) · **Date:** 2026-12-06
- **Tables:** `LootTable` = guaranteed entries + `rolls_min`-`rolls_max` weighted picks from `entries`, unless the table rolls empty (`empty_chance`). A `LootEntry` is an item id or a nested table, with weight, chance and min/max count. `validate()` reports unknown ids. Rolls use a `RandomNumberGenerator`, so they are deterministic.
- **Containers:** `LootContainer` extends COGITO's external-inventory container (WP text: "extends Cogito container"; that is the inventory container COGITO uses, `external_inventory.gd`).
  - The first interaction is a search (`search_time`, HUD bar, cancelled beyond `search_cancel_distance`); the table is rolled when it completes, so nothing is rolled on scene load.
  - Seed = hash(container id, save salt, reroll count). The id is `container_id` or the node path in the scene; the salt is created once per game and stored in `CogitoSceneManager` global state, so it is saved with the slot.
  - Saved in place (group `save_object_state`, not COGITO's `Persist` re-instantiation): unsearched containers store position and flags only; searched ones also their contents.
  - `noise_radius` > 0 emits `noise_emitted` and calls `hear_noise(position, radius, source)` on group `noise_listeners` (for the infected hearing system).
- **Debug:** free roam F9 (`dev_loot_reroll`) empties every loot container and bumps its reroll count.
- **Container overflow:** items that do not fit the container's slots are dropped from the roll.

### D-035 Store brand kit
- **Status:** ACCEPTED (WP-113) · **Date:** 2026-12-06
- **Data:** a `StoreBrand` resource per chain holds everything brand-specific (identity, palette, materials, graphics, lighting, chime, loot and layout values). The store kit (WP-033) reads only the resource, so a store is re-branded by swapping it; `brand_preview.tscn` proves this (its test builds the brands in both orders).
- **Art pipeline:** `tools/brands/generate_brand_assets.py` draws every texture and synthesises the chimes, so final art can replace files one by one and the placeholders can be regenerated.
- **Original identity (CONVENIENCE_STORES.md 2.4):**
  - 7GO: a green roundel with a "7GO" wordmark and an orange forward arrow; facade stripes are forward-leaning chevron segments, not continuous horizontal bands.
  - FamiWay: a rounded tile with a winding green path to a blue house; a wave-shaped band and a striped, scalloped awning, not flat colour bands.
  - Chinese names are invented: 柒購便利商店 (7GO) and 家路便利商店 (FamiWay). The test rejects real chain names.
  - Chimes are original figures (7GO: quick bell D6-A5-D6-G6; FamiWay: soft marimba A4-C#5-F#5-E5-A5). WP-100 reviews logos, names and chimes before release.
- **Chinese text:** rendered into textures with Noto Sans CJK TC (OFL; system package), so no CJK font file is distributed yet. In-game dynamic text (Label3D, UI) still has no CJK font (KI-028); when needed, add a subset of Noto Sans TC to `assets/Fonts/`.
- **Signs:** sign faces are unshaded (exact brand colours at any light level); the brand's `sign_light_energy` drives a separate light for the surroundings.

### D-036 Store kit
- **Status:** ACCEPTED (WP-033a) · **Date:** 2026-12-06
- **Split:** WP-033 is split as its own step 1 allows: **033a** the kit with a test layout (checkpoint 0018), **033b** the FamiWay store in Xinyi South with its outbreak state, store items, store loot tables and navigation.
- **Frame:** a store's front is the plane z = 0 facing +Z; it extends to z = -depth; origin at pavement level. `StoreLayout` holds size, door, back room depth, covered front, stock level, loot table per area and a seed.
- **Fixed plan (for every brand):** door towards +x; counter along the +x wall facing the door, a bench behind it with the coffee machine and microwave, and the parcel shelf; kiosk and ATM further back on the +x wall; drinks fridges along the back-room partition; open chillers and a dessert fridge along the -x wall; double-sided gondola rows in the middle; a window bar with stools on the -x side of the door; back room with two stock racks. Brand values change aisle width (`shelf_density`), stock per shelf, seating (tables inside and outside from `seating_density` 0.5), awning or canopy, materials and light.
- **Performance:** shell, fixtures, ceiling panels and fridge interiors are merged MeshKit meshes (one surface per material); stock is one MultiMesh per product label. The test store is 47-48 draw calls.
- **Loot:** each lootable fixture is a `LootContainer` with an invisible box collider (the merged fixture mesh has no trimesh collision there, so the interaction ray reaches it). Ids are `<store_id>/<area>/<n>`; `roll_scale` = brand area weight, `tag_weights` = brand food focus.
- **Power:** `StoreInstance.set_power()` hides the lights, shows the emergency light and swaps the sign, ceiling panels and fridge glow to unlit materials. Appliances report "no power" until WP-115.
- **WP-033b additions (2026-12-06):**
  - **Placement:** the FamiWay store is built by `XinyiSouth` under its navigation region, front 3 cm proud of the store building's east facade at z = 110, facing Lane A (+X). The building's shop-front opening is 9 m x 3.25 m to fit the kit's 9 m store (the kit's minimum width is 7 m; the original 6 m opening was too narrow).
  - **Outbreak state** (`StoreBuilder.build(..., in_outbreak)`, from the region's outbreak flag): power off, doors stuck part-open, stock at `outbreak_stock`, `fallen_shelves` modules leaning into the aisle (with box collision), litter, `looted_share` of the containers already searched and empty. Deterministic per layout.
  - **Stuck doors at 80 %:** at 60 % (1.14 m gap) the player fits (capsule radius 0.4 m) but the navmesh, eroded by the 0.4 m agent radius at 0.25 m cells, did not pass; at 80 % (1.52 m) both do. A pry/smash interaction was not needed.

### D-037 Building interiors and streaming
- **Status:** ACCEPTED (WP-034a) · **Date:** 2026-12-06
- **Streaming (WP-034 asked to decide):** interiors are built at runtime by the district (`XinyiSouth`) together with the shells, not as separate scenes. Xinyi South is one small district and its interiors cost little (the apartment section is a few merged meshes, 42 containers, ~45 dim lights). Separate interior scenes and streaming are revisited when a second district or a large interior arrives (open question for the M2 world-streaming work).
- **Apartment (WP-034a):** only the west stairwell section of the 62 m block is enterable (x -107.75..-76, z 155.25..167); the rear flats and the east stairwell are sealed. 1F lobby and scooter store, 2F-5F with two flats each, roof access. Taiwanese floor numbering (ground = 1F).
- **Stairs:** visible steps without collision over a ramp collider per flight (32-34°, under the 40° navmesh limit); players and agents walk the ramps.
- **Stair core size:** 1.5 m flights and 1.8 m landings. With 1.3 m flights and 1.4 m landings the eroded navmesh (0.4 m agent radius, 0.25 m cells) lost the landings.
- **Navmesh partitioning:** Xinyi South bakes with Recast Layers partitioning (`NavigationAutoBaker.partition_type`); with the default watershed the stacked stair landings vanished in the district-wide bake although a standalone bake of the same building was fine (isolated in a diagnosis bake). Other bakers keep watershed.
- **Doors and keys:** flat doors and the gates are COGITO doors with custom leaves (`InteriorKit.door`); locked flats use KeyItemPD keys placed in containers nearby through `LootContainer.guaranteed_items` (still needs two interactions to unlock and open, KI-024).
- **WP-034 split:** 034a apartment (checkpoint 0020), 034b clinic/pharmacy and office building (checkpoint 0021).
- **Commercial building (WP-034b):** only 1F and 2F of the front 31 m are enterable (x -107.75..-82.25, z 99..131); 3F/4F and the rear are sealed. 1F clinic and pharmacy behind the qilou arcade, 2F office; the stair core sits against the east wall (Alley C). The front door opens outward under the arcade (an inward 1.6 m leaf crowded the pharmacy). The locked dispensary's key is upstairs in the manager's desk, so the player has to climb before getting at the best medical loot.

### D-038 Starting safehouse
- **Status:** ACCEPTED (WP-035) · the exact spot stays PROPOSED until the user confirms it (D-023) · **Date:** 2026-12-06
- **Where:** the 4F east flat of the 4-storey walk-up east of Lane A (`XinyiSouthBuilder.BUILDINGS["safehouse"]`, D-029). The top floor gives the clearest line to Taipei 101; the building already had roof access and the street door on Lane A.
- **View:** the shell's north wall has a real opening on 4F (`openings` in the building data): an open balcony with a solid parapet and a rail. New Game starts on the balcony facing the tower (`SafehouseInterior.START`, connector `XinyiSouthSafehouse`).
- **Access:** street door → lobby → stair (same core as the apartment, D-037) → 4F. The 2F/3F flats and the 4F west flat are barricaded (sealed); the rear of the building is sealed.
- **Door:** an ordinary COGITO door with a bolt (`SafehouseLock`) on its inside face: bolted, it does not open from either side; the bolt only works on a closed door. No key is needed, so the player cannot lock themselves out.
- **Storage:** `LootContainer.persistent_storage` instead of a new container class: opens without a search, never rolls loot, skips rerolls, saved in place like any searched container. The chest (24 slots) and the fridge (8) start empty.
- **Bed:** saves to the active slot (`SafehouseBed`); refuses in free roam (D-024). No time skip or healing yet (WP-044/045).
- **Safe zone:** `SafeZone` (Area3D box over the flat). Spawners must reject points where `SafeZone.is_safe(tree, point)` is true (WP-025, KI-031); the player carries the meta `eft_in_safe_zone` while inside (`SafeZone.player_is_safe`, for WP-042 respawn).

### D-039 Damage pipeline
- **Status:** ACCEPTED (WP-016) · **Date:** 2026-12-07
- **Shape:** a `DamageInfo` per hit (amount, type, source, position, direction, hit zone). A `Damageable` node sits next to the COGITO health attribute and is the only place damage is applied: zone multiplier × type multiplier × (1 − armour), clamped to the health left, then `health.subtract`. A `HitZone` node tags a collider (head, torso, limb) with its multiplier; weapons call `Damageable.deal(collider, info)`.
- **Types:** blunt, sharp, bullet, explosion, fall, bite, environmental. Falls and environmental drains are "continuous": no armour and no invulnerability window.
- **Death:** reported once through `Damageable.died(info)`; damage while dead is ignored; restoring health (load, respawn) or `revive()` makes it damageable again. COGITO's attribute `death` signal still drives the player's `died` and the HUD.
- **Compatibility:** on a `CogitoObject` the Damageable takes COGITO's `damage_received(float)` as blunt damage, so the existing wieldables and projectiles work. EFT content does not use COGITO's `HitboxComponent` (it would apply the same hit twice; the Damageable warns if both are present). The player overrides `decrease_attribute("health")` (hazard zones, sanity) and the new framework hook `take_fall_damage`.
- **Armour:** `EFTItemData.armour` (fraction) on the equipped body armour; it protects torso and body hits (no zone) against blunt, sharp, bullet, bite and explosion. First armour item: Stab Vest, 35%, not yet in loot tables (WP-038 police/security loot).
- **Invulnerability:** god mode (`Damageable.god_mode`, F10 in debug builds) protects the player only; free roam's locked health (D-024) blocks everything; the player has a 0.25 s window after a hit so several attackers in one frame do not stack.

### D-040 Noise events
- **Status:** ACCEPTED (WP-017) · **Date:** 2026-12-07
- **Shape:** an autoload `NoiseSystem` (so the debug overlay and the event signal have one home). `emit_noise(position, radius, loudness, type, source)` builds a `NoiseEvent` and hands each `NoiseListener` in range its own copy with distance, occlusion and effective radius. Listeners register in `EntityRegistry` under `noise_listener`; the scan is a plain loop over that category inside `emit_noise` (no per-frame work).
- **Occlusion:** one ray from the noise to the listener on the world layer (layer 1), excluding the source's and the listener's own bodies; a hit halves the radius. At most 8 rays per event, nearest listeners first; the rest count as unoccluded (cheap and errs on the side of hearing).
- **Radii (m):** footsteps crouch 2, walk 6, sprint 14, slide 10; jump 5; landing 4 + 1.2 × fall speed (max 18, only from 3 m/s); doors 8; loot searches use each container's `noise_radius`. Loudness 0..1 ranks noises for AI (WP-022). Gunshots, melee and alarms come with their packages (WP-018/019/WP-025).
- **Gait:** read from the player's crouch/sprint/slide flags at the footstep, because the movement state updates after footsteps in the same frame.
- **Framework:** the player emits a generic `footstep()` signal; the EFT player's `PlayerNoise` child turns it into noise.

### D-041 Asset catalog and first CC0 models
- **Status:** ACCEPTED (WP-004) · **Date:** 2026-12-07
- **Catalog:** `AssetCatalog` resource (`game/assets/asset_catalog.tres`) maps logical IDs to models. Entries carry `kind`, `path`, `scale`, `sockets` (socket → bone or node), `clips` (logical → model clip), `hide` (props baked into a pack's characters) and a `license` key that must appear in `assets/LICENSES.md`. A missing entry or file gives a primitive placeholder of the wrapper's kind with the same sockets, so a scene never breaks.
- **Wrappers:** gameplay instances `CatalogVisual` scenes (`weapon_visual.tscn`, `fp_arms_visual.tscn`) or `HumanoidVisual` (`humanoid_visual.tscn`), never a model. Sockets: hand_r, hand_l, head (characters, arms), grip, tip (weapons), muzzle later (WP-019). Characters expose logical clips (idle, walk, run, attack_1/2, hit, stagger, death_1/2 required; block, melee_1h/2h, pickup, interact, sit, jump; infected: shamble, rise, lie).
- **Models:** KayKit (Kay Lousberg, CC0), cloned from GitHub because the Quaternius, Kenney and itch.io sites are blocked for this session: Rogue and Barbarian as survivor placeholders, Skeleton Minion as the infected placeholder. They share one rig (handslot bones), so the clips in each file work for all of them and no retargeting is needed yet. Scaled 0.808 to 1.75 m; their fantasy props (crossbows, axes, shield, mug) are hidden through `hide`.
- **Style caveat:** the KayKit characters are stylised chibi fantasy figures, not Taiwanese civilians or realistic infected (KI-032). They exist to make WP-006/021/022 workable; swapping them is a catalog change. Quaternius's Universal Animation Library (CC0, realistic proportions) is the preferred upgrade if the user uploads it.
- **Project-made placeholders:** the four MVP improvised weapons (baseball bat, chef's cleaver, steering-wheel lock, steel pipe) and first-person arms are primitive meshes written by `tools/assets/make_placeholder_models.py` (project-owned). WP-007 replaces the arms (e.g. derived from a CC0 humanoid).
- **Not here:** AnimationTree and blending (WP-006); BoneMap retargeting to Godot's humanoid profile is only needed when a model with a different rig arrives.

### D-042 Humanoid animation
- **Status:** ACCEPTED (WP-006) · **Date:** 2026-12-07
- **Tree:** `HumanoidCharacter` builds its AnimationTree in code whenever the catalog model changes, from the model's logical clips: blend space 1D `locomotion` (idle 0, walk 1, run 2) → `locomotion_speed` (TimeScale) → one-shot `action` (its animation is swapped per request) → transition `state` (alive / dead, the death clip holds its last frame). Parameter paths are constants on the class. Building in code means a catalog swap needs no hand-made tree per model; an infected model simply maps `walk` to its shamble.
- **Driving:** the body's `LocomotionAnimator` (framework) writes the blend position, configured with the clip's authored walk/run speeds; `HumanoidCharacter` sets the time scale = real speed / authored speed (0.6–1.6) to limit foot sliding. A `Damageable` on the body triggers `hit`, `stagger` (≥ 25 health in one hit) and death; AI calls `play_action()` for attacks (WP-024).
- **Facing:** wrappers face −Z (the AIAgent turns its `Model` node that way); glTF characters face +Z, so catalog entries carry `yaw_deg = 180`.
- **Variants:** `catalog_id`, `model_scale`, `tint` (duplicated materials, albedo × tint) per instance, for runner/brute/crawler later (WP-052).
- **Placeholders:** a model without an AnimationPlayer gets no tree; the character still moves and `play_action()` returns false.
- **Godot 4.2 pitfall:** `AnimationNodeTransition.add_input()` leaves the transition unprocessable (requests are never consumed); set `input_count` and `set_input_name()` instead. `parameters/<transition>/current_state` stays empty until the tree has processed, so the class tracks alive/dead itself.

### D-043 Infected base character
- **Status:** ACCEPTED (WP-021) · **Date:** 2026-12-07
- **Scene chain:** `framework/ai/ai_agent.tscn` → `game/characters/humanoid/humanoid_npc.tscn` (HumanoidCharacter model) → `game/characters/infected/infected.tscn` (script `Infected` extends AIAgent, plus `Health` and `Damageable`). The inherited Idle/Wander states run until WP-023 replaces the behaviour.
- **Settings:** `InfectedSettings` extends `AIBehaviourSettings`: variant (ID, catalog model, scale, tint), health and zone multipliers, stagger threshold, attack values (WP-024), perception values (WP-022/023), corpse timings. One `.tres` per variant; `walker.tres` is the default (100 health, 0.9 m/s walk, 3.2 m/s run).
- **Hit zones:** built from the model's bones (head, chest, hips, upper/lower arms and legs on the shared KayKit rig) as Area3D spheres on layer 4 (AI) with a `HitZone` child; weapons query with `collide_with_areas` and call `Damageable.deal(collider, info)`. Head ×1.5 (bullets ×2.5), torso ×1, limbs ×0.6. A placeholder model gets one zone per kind at fixed heights. They are rebuilt when the catalog model changes.
- **Death:** reported once by the Damageable; the AI stops, the state machine is disabled, the death clip (random of two) holds, and the infected leaves the `infected` category. After `collision_off_delay` (1.2 s) the body stops blocking and the zones stop taking hits; after `corpse_time` (30 s) it goes back to its pool (`ObjectPool.release_node`), or is freed if it was not pooled. Stale timers are ignored through a life counter.
- **Registry and pooling:** AIAgent registration is turned off in the scene; `Infected` registers (`ai`, `infected`) when it enters the world and not while parked in an `ObjectPool`. `_on_pool_acquire` restores health, revives Damageable and HumanoidCharacter, collision and zones, restarts the state machine and sets the new home position.
- **No ragdolls** (cost); the death clip is the collapse.

### D-044 Infected perception
- **Status:** ACCEPTED (WP-022) · **Date:** 2026-12-07
- **Sight:** a Timer (0.2 s, random first phase per infected) checks the player from `EntityRegistry` (`player`): within `sight_range` (18 m) and the `sight_fov_deg` cone (110°) around the model's facing, or within `sight_proximity` (1.5 m) from any side; line of sight on the world layer from 1.5 m eye height to the player's camera or body centre.
- **Visibility** = distance factor (1 → 0.4 at max range) × angle factor (1 → 0.6 at the cone edge) × stance (crouch 0.5, sprint 1.3) × light (0.35 at night → 1 in daylight, from `EnvironmentController.daylight()`, overridable). Awareness grows by visibility × 1.4 per second and decays by 0.12 per second unseen.
- **States:** calm < 0.3 ≤ suspicious < 0.8 ≤ alerted; alerted holds down to 0.55 (hysteresis). `target_spotted` on alert; `last_known_position` is kept after losing sight.
- **Hearing:** the infected's `NoiseListener` (radius × `hearing`). Confidence = (1 − distance / effective radius) × (0.5 + loudness); the investigate target is the noise position offset by up to 3 m × (1 − confidence). A noise adds up to 0.6 × confidence awareness but never reaches "alerted": sight confirms. Noises from infected are ignored.
- **Cost:** no per-frame work; one or two rays per check per infected. **Debug:** awareness label and cone with the F11 AI overlay (`NoiseSystem.overlay_enabled`).
- **Godot pitfalls met:** `Timer.start(t)` also sets `wait_time`; `PhysicsRayQueryParameters3D.exclude` returns a copy (appending to it does nothing).

### D-045 Infected behaviour
- **Status:** ACCEPTED (WP-023) · **Date:** 2026-12-07
- **States** (`game/characters/infected/states/`, base `InfectedState`): the framework `Idle` and `Wander` (unchanged) plus `Investigate` (walk to the disturbance, look around for `investigate_linger`, then `Return`), `Chase` (run; repath every `chase_repath_interval` to the target while seen, else to the last known position; hold at `attack_range`; give up past `leash_distance` from home; `Search` when it reaches the last known position without sight), `Search` (random reachable points within `search_radius` of the last known position for `search_time`, then `Return`), `Return` (walk home, then `Idle`), `Stunned` (stop dead for `stun_time`, then chase if alerted, else investigate where the hit came from) and `Dead`.
- **Routing:** `Infected` connects signals rather than polling: perception `state_changed` (alerted → Chase; dropped from alerted while chasing → Search; suspicious while calm → Investigate), `noise_heard` (calm → Investigate when confidence ≥ `investigate_min_confidence`; while investigating → retarget), Damageable `damaged` (the hit's origin becomes an investigate target and awareness rises to suspicious via `Perception.notice_hit`; ≥ `stagger_damage` → Stunned; otherwise calm → Investigate), death → Dead and the machine stops.
- **Door hook:** `Chase` emits `Infected.path_blocked(goal)` after `blocked_time` without progress; WP-010/024 can attack the door.
- **Home:** taken one frame after `_ready` (spawners place the body after `add_child`) and on pool acquire.

### D-046 Infected attacks
- **Status:** ACCEPTED (WP-024) · **Date:** 2026-12-07
- **Cycle:** Chase hands over to `Attack` at `attack_range` (1.4 m) with the target in sight. Wind-up `attack_windup` (0.6 s; attack clip, keeps facing) → one hit check → recovery `attack_recovery` (0.5 s) → cooldown `attack_cooldown` (1.6 s from the impact) while facing; it attacks again if the target is still within reach + 0.3 m, else returns to `Chase`.
- **Hit check:** a sphere (`attack_hit_radius` 0.6 m) at `attack_reach` (1 m) ahead and `attack_height` (1.1 m) up, on the environment and player layers, at the impact time only – stepping out of reach during the wind-up dodges it. The first body with a Damageable (other than the infected) gets `DamageInfo(source = infected)` through `Damageable.apply_damage`, so the player's armour, 0.25 s window and god mode apply.
- **Kinds:** swipe (`attack_damage` 15, blunt, clip attack_1) or bite (chance `bite_chance` 0.35, `bite_damage` 18, type bite, clip attack_2). A bite that does damage emits `Infected.exposure(target, bite_exposure)`; WP-031 can also read bite damage on the player's Damageable.
- **Interruptions:** a stagger (heavy hit) during the wind-up moves it to `Stunned`; the hit never lands and half the cooldown remains. Losing sight while attacking → `Search`.
- **Doors:** WP-010 is not done; `Infected.path_blocked` stays the hook.

### D-047 First-person weapon rig
- **Status:** ACCEPTED (WP-007) · **Date:** 2026-12-07
- **Where:** a game-side component, not a change to COGITO's wieldables: `FPWeaponRig` (node `FPRig` under the player's `Neck/Head`) reads the WieldablePlayerInteractionComponent's equipped node and moves the `Wieldables` node (sway, bob, ADS offset, recoil kick). COGITO's pistol and laser rifle keep their own ADS code; new EFT weapons opt into the rig.
- **Arms:** the catalog's `arms.first_person` (`fp_arms_visual.tscn`) inside a `ViewmodelSpace` (COGITO's shader trick: drawn over the world, never clipping into walls). Visible only while wielding. The arms are moved so the `hand_r` socket sits on the wieldable's `fp_grip` (meta, local to the wieldable); the model's `ArmL` node shows only with meta `fp_two_handed`.
- **ADS:** for a wieldable with meta `fp_ads_fov` (optional `fp_ads_offset`): holding `action_secondary` blends to the ADS FOV through the camera controller's `target_fov` (which owns the FOV and keeps the player's zoom), centres the weapon, multiplies `MOUSE_SENS` by 0.6 and hides the crosshair; release restores everything.
- **Aim:** `Aim.from_camera(camera, max_distance, exclude)`: one ray against world bodies (layer 1) and one against hit-zone areas (layer 4, areas only); the nearer hit wins. `FPWeaponRig.get_aim_ray()` excludes the player.
- **Layers:** infected bodies are on the AI layer (4) only, so world rays (aim, infected sight, noise occlusion) pass between them and reach the hit zones; the EFT player's mask includes layer 4, so infected still block the player. Infected attack queries (layers 1 and 3) therefore never hit other infected.
- **Recoil:** `add_recoil(pitch_deg, kick)` for WP-019.

### D-048 Weapon framework and improvised melee
- **Status:** ACCEPTED (WP-018, not split) · **Date:** 2026-12-07
- **Data:** `WeaponDefinition` (kind melee/ranged/throwable; catalog model; two-handed; damage type; light and heavy damage, duration, stamina and stagger; heavy hold time; hit window as a fraction of the swing; reach and sweep radius; durability and wear per hit; block reduction, stamina and wear; impact noise radius). One `.tres` per weapon in `game/items/weapons/definitions/`.
- **Item:** `MeleeWeaponItemPD` extends COGITO's `WieldableItemPD`; durability is its `charge_max` / `charge_current`, which COGITO's wieldables save provider already saves. Item resources are shared per item type (COGITO), so two items of the same kind share durability (KI-034).
- **Wieldable:** one `MeleeWieldable` node on the player serves every melee item: the module's interaction component now falls back to a node with `accepts_item()` and calls `set_item()` (a 15-line change in `modules/wieldables`, not cogito_kit). The model comes from the catalog; the node opts into the FP rig (`fp_grip`, `fp_two_handed`).
- **Combat:** tap primary = light swing; hold ≥ `heavy_hold` and release = heavy swing (`DamageInfo.stagger` forces the stagger reaction). During the hit window spheres along the camera's forward axis sweep right to left over infected hit zones (areas, layer 4) and damageable world bodies (layer 1); each Damageable is hit once per swing through `Damageable.deal`. A swing needs and spends stamina (costs sized for the 30-point pool), wears the weapon only when it hits, and makes an impact noise. At 0 durability the weapon breaks and `EFTEquipment.destroy_item` removes it.
- **Block:** hold secondary (weapons with `can_block`); the EFT player's `Damageable.damage_filter` removes `block_reduction` of blunt/sharp/bite damage from sources in front (dot > 0.3) and spends block stamina and durability.
- **MVP set:** baseball bat (two-handed, 20/36), chef's cleaver (sharp, fast, no block, 40 durability), steering-wheel lock (sturdy, 120), steel pipe (100).

### D-049 Infected population and spawn manager
- **Status:** ACCEPTED (WP-025) · **Date:** 2026-12-07
- **Zones:** `InfectedSpawnZone` (Node3D with a box `size`, `zone_id`, `max_count`, `respawn` NEVER / AFTER_TIME (`respawn_minutes` of play time) / ON_THREAT (`raise_threat()`), optional `InfectedSettings`). NEVER and ON_THREAT zones only ever spawn their remaining count (max minus killed).
- **Manager:** one `PopulationManager` node per region, zones as its children. It ticks at 5 Hz (no per-frame work): respawn timers, one spawn attempt per tick round-robin over zones within 90 m, then despawn and LOD for every managed infected. Spawn points: random in the box, snapped to the navmesh, at least 14 m from the player, not in a safe zone (`SafeZone.is_safe`), not seen (camera frustum plus a clear world ray); four tries per tick. The global budget (12) caps alive infected.
- **Pool:** infected come from an `ObjectPool` (budget + 48, 4 prewarmed). Far (> 100 m), unseen, non-alerted infected despawn back to the pool and are not counted as kills; the zone may refill them later.
- **LOD:** < 40 m full; < 120 m reduced (perception runs 4x slower); beyond frozen (`process_mode` disabled). Tiers are reset when an infected is acquired from the pool.
- **Persistence:** save provider "population" stores play time and per-zone killed / cleared / cleared_at. A zone is cleared when all its infected have been killed and none remain.
- **Free roam:** no spawning (existing infected are left alone).
- **Tests:** automatic spawning is off by default in the QA runner (`default_auto_spawn = false`); tests that need it set `auto_spawn = true` on the manager.
- **Dev console:** `spawn_at(position, zone_id)` and `kill_all()` exist as hooks; the console commands came with WP-003 (`spawn infected [n]`, `kill_all`; checkpoint 0043), closing that deviation.

### D-050 Hunger and thirst
- **Status:** ACCEPTED (WP-028) · **Date:** 2026-12-07
- **Attributes:** `hunger` and `thirst` are `NeedAttribute` (a `CogitoAttribute` that starts at `value_start`) children of the EFT player, 0–100, full = satisfied. Being ordinary attributes, the HUD draws them and the save system stores them by name; they come after health and stamina so v1 saves (attributes by order) still map.
- **Time:** decay is per in-game hour. Hours per real second come from the EnvironmentController's `day_length_minutes` when its cycle runs, else `SurvivalSettings.fallback_day_length_minutes` (20). Hunger empties in 48 in-game hours (40 real minutes), thirst in 30 (25 minutes). A frame counts at most 0.25 s, so loading stalls do not eat a need.
- **Penalties (forgiving):** below 25 % a hint, a `need_low` signal and stamina regeneration x0.5 (`CogitoStaminaAttribute.regen_multiplier`). At 0: 1 health per real minute per empty need, applied every 15 s as ENVIRONMENTAL damage through the player's `Damageable` (god mode applies). **Floor:** hunger and thirst never take health below 10 % of its maximum: they make the player weak, they never kill (the open question in the WP, decided here).
- **Stops:** paused tree, any open UI (`is_showing_ui`), free roam, `SurvivalNeeds.enabled = false`.
- **Food:** `FoodItemPD` extends `ConsumableItemPD` with `hunger_restore` / `thirst_restore`; the COGITO `attribute_name` amount (small health) still applies. The item is used up only if something it restores was below full. Quality is expressed by per-item values (a bento restores more than an onigiri); per-instance quality and spoilage are not done (item resources are shared per type, KI-034).

### D-051 Status effects, injuries and medical items
- **Status:** ACCEPTED (WP-029) · **Date:** 2026-12-07
- **Definitions:** `StatusEffect` resources in `game/systems/status/effects/` (id, name, icon, duration (0 = until treated), health per minute, speed multiplier, blocks sprint, `suppresses` list, start / end hints). Infection (WP-031) will be another definition.
- **Component:** `StatusEffects` on the EFT player keeps `active` (id -> effect, time left). Refreshing an effect keeps the longer time left. An effect suppressed by another active effect (limp by painkillers) has no penalties but keeps running. Damage over time goes every 5 s through the player's `Damageable` as ENVIRONMENTAL damage. Movement goes through `EFTCarry.set_speed_modifier(&"status", …)`, because the carry system already owns the player's speeds; modifiers multiply with the carry state.
- **Injuries:** on `Damageable.damaged`: BITE (60 %) or SHARP (40 %) hits that remove at least 3 health start bleeding; FALL damage of at least 8 causes a limp; a hit on the legs zone of at least 15 would too (the player has no hit zones yet). Chances are in `InjurySettings`.
- **Balance (forgiving):** bleeding 3 health per minute and clots after 5 minutes (at most 15 health) unless bandaged; limp x0.6 speed and no sprint for 4 minutes; painkillers 3 minutes.
- **Items:** `MedicalItemPD` extends `ConsumableItemPD` with `cures` and `applies`; the COGITO health amount still applies; used up only if it did something. Bandage cures bleeding; first aid kit (new, rare) heals 40 and cures bleeding and limp; painkillers apply the painkiller effect.
- **Stops:** paused, UI open, free roam (no new injuries either), `enabled = false`. Frames count at most 0.25 s.
- **Save:** save provider "status_effects" (id -> time left).

### D-052 Objective types and mission HUD
- **Status:** ACCEPTED (WP-039) · **Date:** 2026-12-07
- **Types:** `MissionObjective` subclasses in `game/systems/missions/objectives/`: `CollectItemsObjective` (item id, goal; progress = count carried, so dropping lowers it), `ReachAreaObjective` (area id; done at once if already inside), `InteractObjective` (target id, goal), `KillInfectedObjective` (goal, optional area id; only kills whose damage source is the player), `ReturnToSafehouseObjective` (any or a named safe zone; in a sequential mission done at once if the player is already inside when it opens).
- **Events, no polling:** an objective type creates an `ObjectiveWatcher` (RefCounted) while it is open. Watchers connect to game signals: the inventory's `inventory_updated` directly, everything else through the MissionManager event bus `report(event, key, amount, data)`: "area_entered" (ObjectiveArea), "interacted" (the player's `interaction_performed` on an object with an `ObjectiveTarget` child), "infected_killed" (the manager connects every registered infected's `infected_died`), "safe_zone_entered" (SafeZone). Watchers stop when their objective is done or the mission ends, and are rebuilt after loading.
- **Order:** `MissionDefinition.sequential` opens one non-optional objective at a time (optional ones stay open); otherwise all are open at once.
- **HUD:** `MissionTracker` (CanvasLayer on the EFT player, right edge below the status icons) shows the tracked mission (the latest started active one): title, objectives with progress; later steps of sequential missions stay hidden. A diamond marker with the distance points at the current objective's `ObjectiveArea` / `ObjectiveTarget` (by `marker_key()`) or the nearest safe zone; `objective_marker` (K) toggles it. Keyboard only for now.

### D-053 Encounter and loot placement in Xinyi South
- **Status:** ACCEPTED (WP-036) · **Date:** 2026-12-07
- **Routes:** quiet (Lane A to the FamiWay store) and dangerous (Lane B west, Alley C or the Xinyi Rd arcade to the clinic); details and numbers in the district PLAN.md.
- **Zones:** Lane A north 2, store 2 (never), lot 3, Lane B west 3, Alley C 2 (never), arcade 2, clinic 2 (never). Caps add up to 16 over the budget of 12 on purpose: zones near the player fill first, and the district never holds every zone at full strength.
- **Loot plan:** fixed guaranteed items in named containers (`LOOT_GUARANTEES`) on top of the tables, so the first mission can always be finished; tables unchanged (the balance pass shows them generous; tune after play-testing).
- **Doors:** a `DoorNavLink` (NavigationLink3D) per door, enabled while the door is open. The navmesh stays baked with closed doors (re-baking per door would be slow), and door openings (about 1 m) are narrower than the agent clearance on the 0.25 m grid, so links are needed even for open doors.
- **Reachability check:** a test-only navmesh baked for the player (radius 0.3 on a 0.1 m grid, doors open). It proves 48 of 81 containers; the rest sit behind gaps Recast closes (0.8 m flat doorways, tight store aisles) and need a person to walk them (KI-038).

### D-054 First mission: Supply Run
- **Status:** ACCEPTED (WP-040) · **Date:** 2026-12-07
- **Steps (sequential):** find 2 drinks, find 2 meals (both marked at the FamiWay), find 2 medical supplies (marked at the clinic), return to the safehouse; optional, always open: the key to flat 4E (apartment lobby bag). Steps count by item category (`CollectItemsObjective.category`), so any drink or meal counts; items picked up before a step opens count the moment it opens.
- **Start:** the first time the player is in the safehouse in story mode. A new game starts there, so the mission starts at once (the "or from a note" option in the WP was not needed). Not in free roam; not again after completion.
- **Reward:** flags `supply_run_done` and `chapter_1_unlocked` (placeholder for the next chapter) and a placeholder completion message; no item reward.
- **Guaranteed supplies:** the loot plan (D-053) makes the store's drinks and meals and the clinic's bandage and first aid kit always available; the clinic's guaranteed painkillers sit behind the locked dispensary (key upstairs) as an extra.
- **Tests:** `XinyiSouth.auto_start_missions` is turned off by the QA runner so the other tests keep a mission-free world.

### D-055 Save and load for game systems
- **Status:** ACCEPTED (WP-041) · **Date:** 2026-12-07
- **Version:** every save carries `{"version": 1}` under the extension key "eft_save" (autoload `EFTSave`). Saves without it predate WP-041 and are version 0; 0 -> 1 changes nothing. A save from a newer build loads as is with a warning.
- **Migration hook:** `EFTSave` is the save provider with the lowest priority (-100), so it runs first and edits the other providers' data in place (`MIGRATIONS[from_version]`) before they read it.
- **Autosave:** after a region change (a TEMP scene transition; `CogitoSceneManager.last_load_mode`) in story mode to slot "autosave"; the safehouse bed keeps saving to the active slot (WP-035). Never in free roam (saving is off there).
- **Audit result:** all MVP state round-trips across processes (see the table in TECHNICAL_ARCHITECTURE.md "Save format"). Gaps fixed: equipped-item charges, time of day when loading from another scene. Not applicable yet: ammo inside weapons (no firearms until WP-019; ammo items in the inventory are saved). Game mode is not saved: saves are story-mode only.

### D-056 Death, respawn and game over
- **Status:** ACCEPTED (WP-042); the penalty values are **PROPOSED** (to confirm by play-testing) · **Date:** 2026-12-07
- **Flow:** the EFT player's `Damageable.died` -> `PlayerDeath` pauses the tree and opens `DeathScreen`. The framework HUD's one-button death screen is turned off for the EFT HUD (`show_death_screen = false`).
- **Load last save:** the newer (file time) of the active slot (the bed saves there) and the autosave slot; disabled when neither exists.
- **Return to safehouse (PROPOSED):** every backpack stack (with its durability) moves into a bag (`bag.tscn` container, "Your Bag") at the death spot; equipped gear and quick-slot bindings stay. Health 50 % of max; hunger and thirst raised to 30 if lower; status effects cleared; position = safehouse `START`. Missions with `fail_on_death` have already failed (WP-038). No save is written.
- **Bag:** one at a time (dying again replaces it: the older bag's contents are lost, PROPOSED). Emptying it removes it. Saved by the `death_bag` provider (region, position, items); restored on load in that region.
- **Main menu:** the project's main scene. Permadeath is out of scope.

### D-057 Improvised ranged weapons and rare firearms
- **Status:** ACCEPTED (WP-019) · **Date:** 2026-12-07
- **Data:** `WeaponDefinition` gains fire mode (hitscan / projectile), damage, fire interval, magazine, ammo item, reload time, auto-reload, hip / ADS spread, recoil, ADS FOV, range, falloff (start, minimum), shot and impact noise radius, projectile speed and gravity.
- **Item:** `RangedWeaponItemPD` (COGITO `WieldableItemPD`): rounds in the magazine are the charge (`charge_max` = magazine), so the WP-041 save rules cover them (inventory: wieldables provider; equipped: equipment provider). `ammo_item_name` feeds COGITO's ammo HUD.
- **Wieldable:** one `RangedWieldable` for all ranged items (like melee). Semi-automatic; secondary aims through the FP rig (`fp_ads_fov`); reload takes rounds from the inventory; empty click; auto-reload for the slingshot.
- **Hitscan:** `Aim.cast()` from the camera along the shot direction (spread cone, smaller in ADS): world bodies (layer 1) and infected hit-zone areas (layer 4), the shooter excluded; damage falls off linearly past `falloff_start`; hit zones multiply (head, bullet 2.5x).
- **Projectile:** no physics bodies (WP requirement): a point with velocity under gravity, ray-cast from its last to its next position every physics frame; a small mesh shows it.
- **Noise:** GUNSHOT at the muzzle (pistol 45 m, nail gun 10 m, slingshot none) and IMPACT where it lands (slingshot 9 m: a distraction).
- **MVP set (numbers PROPOSED):** pistol 34 dmg, 12 rounds; nail gun 22 dmg sharp, 20 nails, 18 m range; slingshot 10 dmg blunt, one ball, silent. The pistol drops only from `police_locker` (40 %), placed once in the district.

### D-058 Developer tools
- **Status:** ACCEPTED (WP-003) · **Date:** 2026-12-07
- **Where:** one autoload `DevTools` (not nodes on the EFT player), so the tools work in every scene (menus, demo scenes) and the registry exists before any level registers commands.
- **Registry:** `DevTools.register(name, Callable(args) -> String, help)`, `unregister`, `run(line)`; a command returns the text to print (`error:` prefix for failures). Built-ins: help, tp, god, noclip, time, give, spawn, kill_all, mode.
- **Overlay (F3)** and **console (F1)** are built on first use; the overlay refreshes at 4 Hz and nothing processes while both are hidden (noclip aside). The console sets the player's `is_showing_ui` and pauses movement, so gameplay input and survival timers stop; Esc closes it before the pause menu sees the key.
- **Keys:** F1 and F3 only. The WP also proposed the backquote key, but WP-002's rule keeps developer actions on F-keys or N (deviation, recorded).
- **Off switch:** project setting `escape_from_taiwan/debug/enabled` (true in the project; set false for release exports). God mode (F10) and the free-roam tools keep their own debug-build checks.

### D-059 M2 plan
- **Status:** ACCEPTED (M2 planning, checkpoint 0045) · **Date:** 2026-12-07
- **What:** all 24 M2 packages now have detailed files written against the M1 code (the seven older ones got their context refreshed). EPIC outlines were split with new IDs: WP-110 into melee (110), improvised ranged (WP-122) and rare firearms (WP-123); WP-114 keeps the 7GO downtown store and its other variants move to WP-124 (outline, M3); WP-048 covers the tower floors and WP-125 the mall and parking. WP-126 is the M2 sign-off package (like WP-043 for M1). WP-057 shrank from L to M (one car, no chase camera).
- **Region architecture (WP-062):** stays in M3. Every M2 package runs inside the existing Taipei region scene (Xinyi South + Taipei 101), so none depends on it; it heads the M3 critical path together with the narrative bible (WP-069).
- **User input needed:** the serum power list and lore (WP-105-107, D-025); survivor identity and dialogue lines (WP-052/053 use neutral placeholders until WP-069); kiosk news and lore text (WP-116 placeholders); the M2 play-test (WP-126).
- **Order:** see MASTER_ROADMAP.md 'M2 order'.

### D-060 Infection
- **Status:** ACCEPTED (WP-031, checkpoint 0046) · **Date:** 2026-12-07 · numbers PROPOSED until play-tested (`infection_default.tres`).
- **Exposure** 0-100 on an `Infection` component of the EFT player. A bite (the Damageable's BITE damage that did harm) adds the biting infected's `bite_exposure` x 100 (walker 0.2 → 20). The component listens to its own Damageable, not to each infected's `exposure` signal, so no per-infected wiring is needed; the signal stays for other listeners.
- **Stages:** Clear < 20, Mild < 45, Moderate < 70, Severe. Below Moderate the body fights it off (-2 per in-game hour); from Moderate on it grows (+1 per hour, capped at 100) unless suppressed.
- **Symptoms:** blurred-vision pulses (Mild 90 s, Moderate 45 s, Severe 20 s); coughs from Moderate (75 s / 40 s): a 14 m VOICE noise that infected hear and -8 stamina; stamina regeneration x0.8 / x0.6. The blur is a post-process that the project setting `escape_from_taiwan/accessibility/infection_visual_effects` turns off (the options menu will expose it, WP-098).
- **No game over (GDD open question 6 answered for now):** infection never costs health; it weakens and exposes the player. Death caps exposure at 30 on the return to the safehouse.
- **Treatment:** suppressant (common; status effect, 15 min: no growth, no symptoms, no penalty), antiviral injector (rare, clinic storage only; -40 exposure, not used up at 0), safehouse rest (`Infection.rest(hours)`, -4 per hour at Clear/Mild; WP-044 calls it).
- **Story hooks:** `stage_changed(stage, previous)` and the MissionManager event `infection_stage` (key = stage name, amount = stage); `add_exposure()` for scripted events; serum coupling (WP-107) will use the same API.
- **Stamina:** `CogitoStaminaAttribute.regen_modifiers` (source -> factor) was added so infection and hunger/thirst do not overwrite each other's multiplier.
- **HUD:** a row in the status-effect list ("Infection: Mild"), dimmed while suppressed, through `StatusEffects.set_extra()`.
- **Folder:** `game/systems/infection/` instead of the `game/systems/survival/infection.gd` that the WP proposed: infection has its own settings, effect and icons (deviation, recorded).

### D-061 Fatigue
- **Status:** ACCEPTED (WP-030, checkpoint 0047) · **Date:** 2026-12-07 · numbers PROPOSED (`fatigue_default.tres`).
- **Bar:** a `NeedAttribute` named `fatigue`, shown as **"Rest"** (full = rested, like hunger and thirst: full = satisfied). COGITO saves it by name with the other player attributes. No save-version bump is needed: older saves without it start rested.
- **Drain:** 40 in-game hours awake empty it. Each point of stamina spent costs 0.05 rest; this is read from the stamina attribute's decreases, so sprinting, jumping, melee and coughing all count without extra wiring.
- **Effect:** tired (< 30 %) sets max stamina x0.75; exhausted (< 10 %) x0.5. Current stamina is clamped to the new maximum. The scene's maximum is the base. It never costs health.
- **Recovery:** `Fatigue.rest(hours)` restores 12.5 per hour (8 h = full); WP-044 sleep calls it together with `Infection.rest`. `FoodItemPD.fatigue_restore`: canned coffee +15 (office desks; the store coffee machine comes with WP-115).
- **Stops** while paused, while a UI is open and in free roam (where max stamina is back to normal).

### D-062 Combat feedback
- **Status:** ACCEPTED (WP-020, checkpoint 0048) · **Date:** 2026-12-07
- **Signals only:** `CombatFeedback`, a child of the EFT player, connects to every wieldable under `Neck/Head/Wieldables` that has `swing_hit` (melee) or `impact` (ranged and projectiles), and to the player's `Damageable.damaged`. New damage sources (throwables WP-111, powers WP-105) call `CombatFeedback.report_hit(target, info)`; there are no per-weapon hooks.
- **Hit kinds:** kill if the target's Damageable is dead after the hit, head if `info.hit_zone == HitZone.HEAD`, else body; hits that did no damage (`applied` 0) show nothing. Marker: four strokes around the centre (white / amber / larger red), about 0.25 s.
- **Hurt:** a red arc on a 120 px ring pointing at `info.source` (or opposite `info.direction` when there is no source), fading over 1 s, at most four at once. A camera shake of 0.006 m per damage point (max 0.08 m, 0.3 s) uses `Camera3D.h_offset` / `v_offset`, so it never fights the head rotation or recoil. The project setting `escape_from_taiwan/accessibility/camera_shake` turns the shake off. Continuous damage (bleeding, hunger), ENVIRONMENTAL damage and falls get no arc and no shake; the COGITO damage vignette still flashes.
- **Stagger** on heavy hits was already the infected's own reaction (WP-023/024: `DamageInfo.stagger` or damage >= `stagger_damage` → Stunned); WP-020 tests it and adds nothing to it.
- **Sounds:** placeholders from the Kenney CC0 impact set already in `assets/Audio/Kenney/` (body, head, kill, hurt); the audio pass (WP-092) replaces them.

### D-063 Infected variants
- **Status:** ACCEPTED (WP-026, checkpoint 0049) · **Date:** 2026-12-07 · numbers PROPOSED.
- **Data:** `game/characters/infected/variants/runner.tres`, `brute.tres`, `crawler.tres`. The walker stays at `game/characters/infected/walker.tres`, which many scenes and tests reference.
  - **Runner:** 70 health, runs 5.4 m/s (walker 3.2), sees 26 m, gains awareness fast, hears 1.3x, leash 70 m.
  - **Brute:** 260 health, scale 1.25, 32-damage swipes with a long wind-up, knockback 7 m/s, staggers only from 60+ damage or flagged heavy hits of 30+.
  - **Crawler:** 60 health, 0.8 m body, sees 8 m with a 160-degree view and 2.5 m proximity, stays put (wander radius 0), lunges at 3.8 m/s, bites often (60 %).
- **Hooks (no variant-specific code paths):**
  - `InfectedSettings.collider_height` / `collider_radius`;
  - `stagger_min_damage`, also on `HumanoidCharacter` so the animation agrees;
  - `attack_knockback`: the attack state calls `push()` on the hit body if it has one;
  - `Infected.apply_settings()`.
- **Player push:** `PlayerController.push(v)` adds an external velocity on top of the player's own movement, decaying at 14 m/s². It is framework-level so blasts (WP-111) can use it.
- **Pooling:** `PopulationManager.spawn_at` applies the zone's variant, or the walker for zones without one, so a pooled body never keeps an old variant.
- **District:** runners on Lane B west (open), a brute zone on the Xinyi Rd arcade (the dangerous route past the police box), crawlers in the clinic (interior ambush); walkers elsewhere. The scripted M1 playthrough spawns plain walkers and is unaffected.
- **Interpretation:** "harder to see" (WP scope) is a low, dark, small body plus a sitting ambush behaviour; there is no player-side perception system to modify. The placeholder model has no crawl animation, so the crawler is a scaled-down standing model until art exists.

### D-064 Group alerting
- **Status:** ACCEPTED (WP-027, checkpoint 0050) · **Date:** 2026-12-07 · numbers PROPOSED.
- **Scream:** when an infected becomes alerted while it actually sees the player (`Perception.target_spotted` with `can_see_target`), it emits a `NoiseEvent.Type.SCREAM` noise (walker 16 m, runner 20 m, brute 12 m; crawlers 0 = silent ambushers). `SCREAM` is appended last to the enum so stored type indices stay valid.
- **Relay:** an infected that hears a scream is alerted towards the screamer's last known player position (or the scream's origin) and chases. It has no sight of the player, so it does not scream in turn. That keeps propagation to one hop, and its alert decays like any unconfirmed one if it never sees the player.
- **Bounds:** per-infected cooldown 20 s; at most 3 screams in any 4 s (static on `Infected`), so a crowd that spots the player together makes three screams, not a dozen.
- **Group movement:** while chasing more than 8 m from the target, each infected aims a little to one side (a stable lane from its instance id, `flock_spread`) and away from infected within `separation_radius`. The offset fades out by 4 m so the attack approach is direct.
- **Avoidance:** `NavigationAgent3D.avoidance_enabled` on the infected scene, with priority per variant (brute 1.0, walker 0.5, crawler 0.3) and radius from the collider. The framework `AIAgent` had an untested avoidance path that applied a stale avoidance velocity after `stop()` (infected slid past their attack range and kept moving while stunned); fixed by ignoring results once the agent has stopped.
- **Doors:** avoidance plus separation spread infected at doorways; there is no queueing logic.
- **Cost:** 40 full-LOD infected +6.3 / +8.4 ms physics (two runs), inside KI-035's recorded 5.9–9.4 ms.

### D-065 Survival doors
- **Status:** ACCEPTED (WP-010, checkpoint 0051) · **Date:** 2026-12-07 · numbers PROPOSED.
- **One door type:** `SurvivalDoor` extends `CogitoDoor`. `survival_door.tscn` inherits the framework door prefab and adds a `DoorActionInteraction` on `interact2` (E). `InteriorKit.door()` uses it, so all 15 Xinyi South doors are survival doors. The COGITO save keys are unchanged; `barricade_level`, `is_broken` and `door_health` are added, set by name and applied in `set_state()`.
- **Keys** work as before (F). **Forcing:** E on a locked door with a pry tool (item tag `pry`: the new crowbar) unlocks and opens it. This makes a 16 m noise and costs the door 25 % of its health; the crowbar is not used up.
- **Barricades:** E on a closed door with `wood_planks` nails one plank (max 3, +60 health each, 10 m noise). A barricaded door does not open from either side. F pulls one plank off and returns it.
- **Health and breaking:** a Damageable with health = door 120 + planks. Damage takes planks first (a plank is lost each time health drops below its share). At zero the door is broken: open for good, leaf hidden, collision off, interactions off, nav link on. Player weapons damage doors too (bashing is a loud alternative to a key or crowbar). `breakable = false` makes a door immune; `forceable = false` stops pry tools.
- **Safehouse:** the flat door is neither breakable nor forceable, so the safehouse stays safe. The building's street door is an ordinary survival door.
- **Infected:** a closed breakable door's `DoorNavLink` is enabled on `BREAK_LAYER` (2) only. The chase state adds that layer to the agent and removes it on exit, so chasers path to the door and wanderers never walk into closed doors. A chaser stuck for `blocked_time` emits `path_blocked`; `Infected` finds a closed breakable door within 2.2 m towards the goal and enters `BreakDoor`, which hits it with swipe damage every `attack_cooldown` until it is broken or opened, then resumes the chase (or Search if the alert is lost).
- **Fix on the way:** the chase state kept running after `path_blocked` handed it to another state and sent the infected to Search; it now returns once it is no longer current.
- **Items:** crowbar (tool, tag `pry`) and wood planks (material, tag `barricade`), found in store back rooms. Crafting planks is WP-045.

### D-066 District dressing and draw calls
- **Status:** ACCEPTED (WP-037, checkpoint 0052) · **Date:** 2026-12-08
- **Where the draw calls went:** a new helper (`tools/qa/shots/drawcall_attribution.tscn`) hides each part of the region in turn on the software renderer. At Lane A × Lane B (1,977 without infected):
  - sun shadows 1,254 (everything drawn twice);
  - **Taipei 101 lifts 787**: inside the tower's closed core 150 m away;
  - Xinyi South 444;
  - outbreak dressing 238 (about 100 separate barricade and tape meshes);
  - neighbours 214;
  - tower interiors 212.
- **Fixes:**
  - `VisibilityLimiter` gives every mesh under a root, including meshes built later, a visibility range end. `TaipeiRegion` applies 120 m to the lifts, so the verified Taipei 101 code is unchanged; a ride keeps the cab within range.
  - Each tower barricade (plywood, sandbags, crates) is one merged mesh, and the police tape is one mesh without shadows.
- **Dressing (`XinyiSouthDressing`, outside the navigation root, no colliders):**
  - 10 rolled-down shutters over the arcade shop fronts (doors left clear);
  - 5 shop signs and 2 vertical signs with faint emission (they face north into shade);
  - 4 notices and a poster (evacuation to the City Hall shelter, curfew, a missing person, clinic closed);
  - 4 spray-painted warnings;
  - 43 rubbish bags in 7 piles;
  - 6 street lamps (3 lit, 1 flickering, 3 dead, no shadows);
  - 6 overhead cables;
  - looping wind and a dripping pipe in Alley C.

  All shops and names are invented. The batching is one merged mesh (a surface per material), one MultiMesh and 28 labels.
- **Text:** `signage.json` is the single source. `tools/fonts/make_signage_font.py` subsets Noto Sans TC Bold (SIL OFL 1.1, from the noto-cjk GitHub repository) to exactly its characters plus ASCII: 75 KB instead of 5.8 MB. The test checks that every character is present. Edit the JSON, then rerun the script.
- **Audio:** placeholder loops generated by `tools/audio/make_ambience.py` (project-owned); the audio pass (WP-092) replaces them.
- **Result (perf capture, 1280×720, 12 infected):** Safehouse 1,192, Lane A × Lane B 1,249, FamiWay 1,215, Xinyi Rd 1,131, Alley C 1,252, parking lot 1,167, clinic 699 draw calls. Before: 1,852 / 2,204 / 1,779 / 1,524 / 2,207 / 2,134 / 665. Primitives 0.90–1.15 M. Closes KI-039.

### D-067 7GO downtown store
- **Status:** ACCEPTED (WP-114, checkpoint 0053) · **Date:** 2026-12-08
- **Data:** `game/world/stores/layouts/7go_downtown.tres` (11 × 14 m, ceiling 3.3 m, 2.4 m door, 7GO brand, the store loot tables, outbreak: 30 % stock, 45 % looted, 3 fallen shelves). New layout field `seating_corner`: a downtown store gets the window seating corner (with a second table) whatever the brand's seating density. The kit still has no brand checks.
- **Place:** the store building's ground floor behind the Xinyi Rd arcade, front at (-67.5, z 102.47) facing north. The building's 1.6 m arcade doorway (onto the hollow shell) became an 11 m opening the store fills, like FamiWay's on Lane A. Spawn zone `xs_7go` (2, never respawns; caps sum 18 over the budget of 12). The WP-037 shutters were moved off its front.
- **Reachability check:** adding the store changed Recast's player-size bake in an unrelated corner. FamiWay's `fresh/0` lost its proof, although the colliders around it are identical and a finer grid gave the same result. The check only probed the container's local +Z, which for fridges against a side wall points along the row. It now tries all four sides: 90 of 101 containers proven (was 49 of 82). The Supply Run's food guarantee moved from `fresh/0` to `fresh/3`, which is proven with and without the 7GO and at 0.1 and 0.05 m grids; the M1 playthrough and the Supply Run test search `fresh/3`.
- **Not done:** the sign band sits partly behind the arcade ceiling from across the road (the kit's in-building front); revisit with WP-093.

### D-068 Store power and appliances
- **Status:** ACCEPTED (WP-115, checkpoint 0054) · **Date:** 2026-12-08 · numbers PROPOSED.
- **One component per store:** `StorePower`, attached by the store kit, so every store built by `StoreBuilder` has it. It owns supply, appliances, doors, spoilage and saving (key `store_power/<store_id>`). Stores built outside the outbreak are on the mains.
- **Supply:** the global flag `power_grid` (for later missions that restore the district grid) or the back-room generator. A fuel can gives 8 in-game hours; the running generator hums, a 12 m noise every 6 s that infected hear. The breaker box switches the store; lights, sign and emergency light follow `StoreInstance.set_power`.
- **Spoilage (no per-item state, KI-034):** each store counts in-game hours without power. After 72, the food tagged `fresh` in its drinks and fresh fridges becomes `spoiled_food` when the fridge is searched. Spoiled food still counts as food, so the Supply Run cannot be lost to it.
- **Microwave:** takes a bento, 30 s (pauses without power), ends with a 16 m beep; the hot bento waits inside until taken. **Coffee machine:** a coffee gives +25 rest and +10 thirst (6 cups per store), or turns instant noodles into hot noodles.
- **Doors:** powered, they slide open when the player is within 2.6 m (brand chime, 10 m noise) and close 2 s later. Unpowered, they stay stuck as built; "pry open" with a crowbar is quiet (6 m), "smash" without one is loud (18 m) and removes the glass.
- **Time:** `GameTime.hours_per_second()` and `GameTime.running()` (story mode, not paused) are a small shared helper for systems not on the player.
- **Items:** fuel can (car boots), spoiled food, hot bento, hot noodles.

### D-069 Store kiosks
- **Status:** ACCEPTED (WP-116, checkpoint 0055) · **Date:** 2026-12-08
- **Component:** `StoreKiosk` (a CanvasLayer screen) is attached by `StorePower` to every store that has a kiosk appliance. It opens only with power. It pauses the player's movement like the inventory; Escape or Close leaves.
- **Names and services come from the brand:** `StoreBrand.kiosk_name` (FamiWay "FamiWay Hub", 7GO "GO Station") and `kiosk_services`. News and the request board are always offered; "printing" adds the district map and "tickets" the transport pass. So the FamiWay Hub has four services and the GO Station three.
- **Printing:** the district map (item `district_map`, flag `map/<district>` from the store's `district` meta, here `map/xinyi_south`, for the world map in WP-064) and the transport pass (item `transport_pass`, flag `pass/printed`, for the escape routes in WP-088). Each prints once per kiosk ("Out of paper."); the printer makes a 6 m noise. Printed state is saved with the store (`store_power/<id>`).
- **Board:** starts the first available mission in `BOARD_MISSIONS`; for now one sample, `board_medicine` ("Request: Painkillers": find 2 packs).
- **Placeholders (need the user / WP-069):** the news text, and the board mission's description and delivery (delivering needs survivors, WP-052). These are marked `[PLACEHOLDER]` in the data.

### D-070 Sleep and time skip
- **Status:** ACCEPTED (WP-044, checkpoint 0056) · **Date:** 2026-12-08 · numbers PROPOSED.
- **Bed:** F still rests and saves (WP-035). E (`AltInteraction`, a generic second interaction for any object with `alt_text` / `interact_alt`) opens the sleep menu: until morning (06:00), until evening (18:00), a 2-hour nap, cancel. A fade to black covers the skip.
- **Refused:** with the flat door unbolted, with a living infected within 20 m of the bed, while bleeding, and in free roam.
- **TimeSkip (`game/systems/time/time_skip.gd`):** moves the EnvironmentController clock, then calls `on_time_skip(hours, real_seconds)` on every node in the group `time_skip`. `real_seconds` is how long those hours take in play. Each system advances itself as it does in its own update:
  - needs decay (no starvation damage while asleep);
  - the rest bar refills (`Fatigue.rest`);
  - infection runs its course, then rests (Mild recovers);
  - timed status effects run out;
  - cleared spawn zones count the time towards respawning;
  - store fuel burns and fridges warm up.

  Symptoms and noises are not replayed. A new time-based system joins the group.
- **After sleep:** health +4 % of the maximum per hour slept (not while starving or parched); the game autosaves (not in free roam).
- **Not done:** shared storage across safehouses (needs a second safehouse, M3).

### D-071 Crafting
- **Status:** ACCEPTED (WP-045, checkpoint 0057) · **Date:** 2026-12-08 · recipes PROPOSED.
- **Data:** `RecipeDefinition` resources in `game/crafting/recipes/`: inputs (consumed), tools (kept), output, work time and noise. `Crafting` (static) loads them; `missing()` lists the shortfall; `craft()` consumes from the player's inventory first, then the given storages, and puts the result in the inventory (or the first storage with room).
- **Workbench:** in the safehouse living room against the east wall. It uses the flat's chest and fridge. Its menu lists every recipe with what is missing; Craft works for the recipe's time, then makes the item with hammering noise.
  - **Deviation:** the WP asked for a crafting tab on the inventory screen, but that screen has no tab structure. A workbench menu fits "craft at the bench" and needs no rework of the inventory UI.
- **Seed recipes:**
  - bandage (2 cloth rags);
  - barricade planks (2 scrap wood + 6 nails);
  - nailed bat (bat + 12 nails: sharp, 26/44 damage);
  - taped cleaver (cleaver + duct tape: durability 64 instead of 40);
  - electrified pipe (pipe + 2 batteries + tape: every hit staggers, a placeholder for an electric effect).

  The Kaoliang cocktail comes with WP-111.
- **Weapon mods are their own items** (KI-034: items share data per type, so a mod cannot change one weapon). Each has its own `WeaponDefinition` and reuses the base model; icons are the base icon with an overlay.
- **Materials:** cloth rags (bedrooms), scrap wood (store back rooms, car boots).

### D-072 Throwables and distractions
- **Status:** ACCEPTED (WP-111, checkpoint 0058) · **Date:** 2026-12-08 · numbers PROPOSED.
- **Data:** `ThrowableItemPD` (extends InventoryItemPD) with a `kind` and its numbers: throw speed, noise radius, duration, effect radius, effect damage. Using one from the inventory **selects** it (nothing is consumed); the selection is the `Throwing` node on the player.
- **Throwing:** hold G to see a dotted arc and its landing point; release to throw one. The arc and the flight use the same stepped simulation (gravity 9.8, 1/30 s steps, up to 4 s), so the item lands where the arc showed. Opening a menu or pausing cancels the aim.
- **Kinds:**
  - **Impact** (glass bottle 14 m, brick 12 m with 12 damage on a direct hit, mahjong tiles 9 m): one impact noise where it lands.
  - **Firecracker string:** pops for 5 s, an alarm noise every 0.15–0.4 s within 22 m. Calm infected go to investigate the spot.
  - **Butane canister (blast):** lies where it lands as a prop that explodes when damaged (a shot, a swing) or when fire or another blast reaches it. Blast: 4 m radius, 70 damage falling off to 30 % at the edge, line of sight required, stagger at half damage or more, 35 m noise, a flash.
  - **Kaoliang cocktail (fire):** a 2.5 m fire for 8 s, 8 damage per second (environmental) to anything inside; lights and sets off butane canisters.
- **Sources:** firecrackers, Kaoliang and bottles in store back rooms, car boots and kitchens; mahjong tiles in apartment bedrooms; the cocktail is crafted (Kaoliang + cloth rags, a sixth recipe).
- **Not yet:** throw animations and sounds for the item in flight (WP-110 / the audio pass), fire spreading, and burning status on the player.

### D-073 Expanded improvised melee
- **Status:** ACCEPTED (WP-110, checkpoint 0059) · **Date:** 2026-12-08 · numbers PROPOSED.
- **Weapons** (all data on the one `MeleeWieldable`, D-048):
  - **Wok:** one-handed bash 16/28; blocks 85 % (the pipe 60 %); a 16 m impact noise, twice the bat's.
  - **Bamboo spear:** two-handed, sharp 22/34, 2.6 m reach; durability 25.
  - **MRT emergency hammer:** short (1.1 m), quick; every hit staggers (12/22); durability 90; cannot block.
  - **Fire extinguisher:** two-handed, heavy bash 24/40, both stagger. Secondary sprays a 4 m, 30° cone: infected in it (in line of sight) are stunned for 3 s without damage. 6 sprays per extinguisher; a 10 m noise.
  - **Golf umbrella:** weak (7/12). Held secondary opens the canopy, which blocks 90 % of bites from the front and nothing else.
- **Generic additions:**
  - `WeaponDefinition.secondary` (BLOCK or SPRAY) and the spray numbers;
  - `block_types` (empty means blunt, sharp and bite);
  - `MeleeWeaponItemPD.secondary_charge`, saved with the equipment like durability;
  - `Infected.stun(seconds, point)`, which the stunned state reads as an optional time;
  - models with `Open` / `Closed` children switch while blocking.
- **Loot:**
  - wok: kitchens;
  - umbrella: car boots, office desks, bedrooms;
  - spear and hammer: car boots, office desks (MRT-style stations come later);
  - extinguisher: office desks, store back rooms.

### D-074 Improvised ranged weapons
- **Status:** ACCEPTED (WP-122, checkpoint 0060) · **Date:** 2026-12-08 · numbers PROPOSED.
- **Weapons** (projectiles on the one `RangedWieldable`, still no bodies, D-057):
  - **Beehive rocket rack (蜂炮):** one refill fires 12 rockets in a 12° spread. Each does 6 explosion damage and starts a 0.6 m fire for 2.5 s. 60 m shot noise: the loudest lure in the game. 3 s reload.
  - **Speargun:** one 60-damage spear. A 6 m noise, so it is quiet. It pins an infected with 150 health or less (not a brute) for 2 s, and the spear drops as a pickup where it hit.
  - **Flare gun:** the flare burns where it lands for 20 s: red light, a 1 m fire at 4 damage per second.
  - **PVC air cannon:** 90-damage rebar at 22 m/s under full gravity (about 1 m of drop over 10 m); 6 s reload.
- **Flare lure (deviation):** perception has no light sense. A flare instead emits a low-confidence alarm stimulus every 2 s: 10 m by day, 25 m at night (19:00–06:00, `GameTime.is_night`). Calm infected investigate it like firecrackers.
- **Generic additions:**
  - `WeaponDefinition.pellets` (also used by the WP-123 shotgun);
  - on-impact options: `impact_fire_*`, `impact_flare`, `pin_time` / `pin_max_health`, `recover_item_id`;
  - `RangedWieldable` fires `pellets` shots per pull (the `fired` dictionary gets `pellets`) and applies the impact options;
  - `FireArea.make_flare()`.

  A projectile that flies out of range without hitting anything is lost: no fire, no spear.
- **Ammo and loot:**
  - rocket refills: store back rooms, car boots;
  - spears, flares, rebar: car boots, store back rooms.
  - The weapons are rarer: the rack in store back rooms, the speargun and flare gun in car boots, the cannon in office desks.

### D-075 Rare firearms
- **Status:** ACCEPTED (WP-123, checkpoint 0061) · **Date:** 2026-12-08 · numbers PROPOSED.
- **Police shotgun:** hitscan, 8 pellets of 14 per shell in a 6° cone (4° aimed). Damage falls to 30 % between 8 m and 35 m. Pump: 0.9 s between shots. 5 shells; a 55 m noise.
  - At 4 m about half the pellets hit, for about 90 per shell (a pistol shot does 34); at 20 m almost nothing hits.
  - Source: the `police_locker` table only (35 %), with 12-gauge shells (60 %), which are rarer than the gun.
- **Worn pistol:** a poor 9 mm pistol. 26 damage, 6° hip spread (the police pistol 3°), 8 rounds, a 45 m noise.
  - Source: the new `gang_stash` table only (50 %, with 9 mm rounds, painkillers, tape and a crowbar).
  - One stash is in the district, at the west end of the Xinyi Rd arcade by the brute (`xinyi_rd/gang_stash`). A Taipei 101 KTV stash comes with WP-050.
- **Pellets** reuse WP-122's `WeaponDefinition.pellets`. The district now has 102 containers, and the stash is proven reachable (91 of 102).

### D-076 Threaded floor streaming in Taipei 101
- **Status:** ACCEPTED (WP-051, checkpoint 0062) · **Date:** 2026-12-08.
- **Measured first** (test VM, per floor):
  - the builder call takes 3-58 ms: tower floors 3-24, mall levels 36-50, basements 47-58;
  - adding the finished node to the tree takes 0.1-2.6 ms.

  So the builder is the hitch, not the tree.
- **Change:**
  - `T101FloorStreamer.threaded` (on) runs one builder at a time on a `WorkerThreadPool` task, on nodes outside the tree. `_process` adds the finished floor, or drops it if the player has moved on.
  - `load_now` stays synchronous, for level start, tests and points of interest. It first finishes a running task.
  - Shared static caches (elevations, lift plan, materials, office configuration) are filled on the main thread at start (`prewarm`), so the task only reads them.
  - Signal `floor_main_thread_step(key, ms)` and `max_main_step_ms`.
- **Godot 4.2 caveat:** a `CollisionShape3D` parented on another thread cannot read its own transform, even outside the tree. Its shape sat at the body's origin and an error was logged per shape (402 on one office floor).
  - Streamed geometry now attaches shapes through the body's shape-owner API (`T101Shapes`): MeshKit trimeshes, buttons, landing doors, escalators, the damper and café tables.
  - Lifts and the site, built once on the main thread, keep their `CollisionShape3D` nodes.
- **Result:**
  - 19 floors streamed in `test_t101_streaming_perf` with the longest main-thread step at 8.6 ms (P:1) and 18 under 8 ms;
  - a threaded floor equals the synchronous build;
  - collision stands in place;
  - all Taipei 101 suites pass without thread errors.
- **Not done:**
  - Merging labels and props per floor was not needed for the build-time goal and was not done.
  - Draw calls remain KI-004: the lobby view draws 2,118, the other views 413-1,559 (`documentation/progress/screenshots/0062/perf_taipei101.md`, software renderer).

### D-077 Infected on Taipei 101 floors
- **Status:** ACCEPTED (WP-048, checkpoint 0063) · **Date:** 2026-12-08 · numbers PROPOSED.
- **Navmesh per floor:** `T101FloorNav` (a NavigationRegion3D under the floor node) is added when a lobby or office storey loads.
  - It parses the floor's static colliders on the main thread (2-3 ms), bakes on a worker thread (13-30 ms) and goes with the floor when it unloads.
  - Agent radius 0.3 m, height 1.75 m, climb 0.25 m, cells 0.25 m. The cell height must match the navigation map (0.25), so the mesh sits up to 0.5 m above the slab; spawn and floor checks allow for that.
  - The floor counts as ready two physics frames after the mesh is assigned. The map takes it on its next synchronisation: before that fix, restoring stored infected found no navmesh and silently failed.
- **Spawn zones:** `T101FloorPopulation` (added by TaipeiRegion in story mode) gives each office storey two zones (east and west arms, 2 each) and the lobby one (2).
  - Zones never refill once cleared. They stay off until the navmesh is baked, then join the region's PopulationManager. Budget 12 and LOD apply as in the district.
- **Unloading:** a floor's living infected are stored by zone (`PopulationManager.stored`), not killed, and its zones are removed. When the floor loads again the same number come back.
  - Infected despawned for distance from such a zone are stored too (`InfectedSpawnZone.store_on_despawn`), so riding a lift away does not lose them. Stored counts are saved.
- **Spawn rule:** a spawn point must be within 0.75 m of the zone's floor height. Without it, one infected spawned on a desk top.
- **Lobby:** story mode leaves the tower's south entrance open (`TaipeiRegion.OPEN_ENTRANCES`); the other four stay barricaded.
- **Deviation, stairs:** on typical storeys the fire stairs are locked doors with no stair geometry, so floors are not linked. Infected path to the fire-stair door on their own floor. AI do not ride lifts.
- **Gap (KI-040):** desk rows and the lift-lobby walls split office floors into navmesh islands. On 20F the fire-stair door is reachable from 16 of 40 sampled spots in the two zones.

### D-078 Infected in the Taipei 101 mall and parking
- **Status:** ACCEPTED (WP-125, checkpoint 0064) · **Date:** 2026-12-08 · numbers PROPOSED.
- **Mall:** every mall level (B1-5F) gets a navmesh over the podium and two zones along the atrium (north-west and south-east, 2 each).
  - All mall zones are in one group (`InfectedSpawnZone.group`) with a shared cap (`PopulationManager.group_caps`): at most 4 mall infected alive, however many levels are loaded. The atrium shows them all at once (KI-035). With the budget raised to 30 the mall held exactly 4.
- **Parking:** every basement level gets a navmesh over the parking area and two zones (2 each), without a shared cap.
- **Links between levels:** a bidirectional `NavigationLink3D` runs along every escalator (mall level f to f+1) and down each parking ramp (level f to f-1). A link end on a level that is not loaded has no navmesh under it.
  - Paths cross 1F↔2F by escalator both ways and B2→B3 by the ramp.
- Storing and restoring by count works as on the tower floors (D-077). The lifts are still excluded.
- **Bake speed:** the first version used Recast's layers partition (as the district does). It took 26-57 s on the large mall and parking levels: the last mall level was ready after 43 s, and the stress run timed out.
  - The bake window is a single storey, so the watershed partition is enough: 0.1 s for the B1 mall level and the B2 parking level, and 0.01-0.02 s for an office storey (measured on the test VM).

### D-079 Getting up Taipei 101
- **Status:** ACCEPTED (WP-049, checkpoint 0065) · **Date:** 2026-12-09 · rules PROPOSED.
- **Hooks in the showcase code** (unset there and in free roam, so every lift and door behaves as before):
  - `T101Elevators.access_gate`: a callable giving the reason a lift refuses. Player calls (landing buttons, cab buttons) go through `T101Elevator.player_request()`, which shows the reason as a hint and emits `refused`. Scripted `request()` is ungated.
  - `T101Fit.door_handlers`: a prompt and an action, by sign text, for locked doors. Floor builders read it, so `TaipeiRegion` adds `T101Access` before Taipei 101 builds its first floors.
- **Power:** all lifts are dead until the building generator on B2 (by the plant rooms) is fuelled with a fuel can and started. Starting it makes a 35 m alarm noise. Saved (`t101_access` provider; in `test_eft_save_full_*`).
- **Keycards:**
  - the Sky Lobby keycard opens the S1 and S2 shuttles;
  - the Observatory keycard opens O1, O2 and U1;
  - both are carried in the inventory.

  The cards have no source yet: they come with the missions (WP-050).
- **Fire stairs (deviation):** the stairwell is not modelled.
  - The "Fire stairs" doors of public storeys work in story mode: the west door climbs one storey, the east door goes down one. The player comes out at the same door on the next storey, which is built at once (`load_now`).
  - Debris blocks the stairwell above 33F and above 57F, so the zones above need the lifts and keycards. The stairs run from 1F to 88F.

### D-080 Taipei 101 loot and missions
- **Status:** ACCEPTED (WP-050, checkpoint 0066) · **Date:** 2026-12-09 · content PROPOSED (placeholder text until WP-069).
- **Containers on streamed floors** (`T101FloorLoot`, story mode): when a floor's navmesh is ready, it places containers at navmesh points chosen from the floor key, so they appear in the same spots every time.
  - two office desks per office storey (new table `t101_office`);
  - two shop shelves per mall level (new table `t101_mall_shop`);
  - two car boots per parking level.
- **Fixed containers and props:**
  - **1F:** the lobby security desk (Sky Lobby keycard) and a note that starts "Radio on 89F".
  - **35F:** the concierge desk (Observatory keycard).
  - **Mall 2F:** the pharmacy cabinet (2 first aid kits and an antiviral, plus the pharmacy table).
  - **89F:** the emergency radio.
  - 35F and 89F get a navmesh with no infected so the props can be placed.
- **Persistence (decision):** container nodes on streamed floors come and go, so they are taken out of the scene state.
  - When a floor unloads, each container's state (searched, reroll count, contents) is kept by container id (`t101/<floor key>/<n>`) and put back when it loads again.
  - Provider `t101_loot` saves all of it with the game. Rolls stay deterministic by container id and the loot salt.
- **Missions:**
  - **Mall pharmacy:** "Request: Mall Pharmacy", from the kiosk board after the painkiller request. Collect 2 first aid kits and an antiviral; flags `t101_pharmacy_done`, `m3_medicine_cache`.
  - **Radio on 89F:** from the lobby note. Start the B2 generator (an objective target on it), then use the 89F radio; flags `t101_radio_done`, `m3_radio_contact`.
  - The route: lobby desk card → S1 to 35F → concierge card → O1 from 5F to 89F.

### D-081 Survivor NPC
- **Status:** ACCEPTED (WP-052, checkpoint 0067) · **Date:** 2026-12-09 · numbers PROPOSED; identity waits for the story input.
- **Survivor** (`game/characters/survivor/`): an `AIAgent` with the humanoid model (`character.survivor_a`), health 100 and a Damageable.
  - Registered as `survivor`. Its body is on the player layer, so infected attacks reach it.
  - An `Eye` node at 1.6 m serves as the sight point (Perception reads `camera`).
- **States:**
  - **Wait** (the default): holds position.
  - **Follow:** follows the player, keeping 2.2 m.
  - **Fight:** an infected within 7 m. It closes in and hits for 15 every 1.1 s.
  - **Flee:** below 35 % health with an infected within 15 m. It runs 10 m away along the navmesh until none is within 15 m.
  - After fighting or fleeing it goes back to the commanded mode.
- **Commands:** interacting toggles follow and wait, with a spoken hint; the prompt says which. This is the command menu until dialogue (WP-053).
- **Infected targeting:** `Perception.find_target()` picks the nearest visible human among the player and survivors, and falls back to the player.
- **Placement:** one placeholder survivor, named "Survivor", waits in the 2F west flat of the Lane B walk-up. That is the neighbour from the painkiller request, out of the way of the district's test areas.
- **Free roam:** the survivor takes no damage and never fights or flees.
- **Despawning (amended in checkpoint 0068):** only infected alerted on the player are kept when far from the player. One hunting a survivor goes back to the pool like any other; fights away from the player are not simulated.
- **Saved** in the scene state (`save()` / `set_state()`: position, health, mode, alive); covered by `test_eft_save_full_*`.

### D-082 Dialogue
- **Status:** ACCEPTED (WP-053, checkpoint 0068) · **Date:** 2026-12-09.
- **Data** (`game/systems/dialogue/`; conversations only as resources in `game/dialogues/`):
  - `DialogueDefinition`: id, default speaker, start node, nodes.
  - `DialogueNode`: id, speaker, text, actions, choices, next.
  - `DialogueChoice`: text, next, conditions.
  - `DialogueCondition`: a flag, a mission status, or an item count; can be negated.
  - `DialogueAction`: set a flag, start a mission, give or take an item, or call a method on the speaker (the survivor's `set_mode`).
- **Runner:** `Dialogue` (logic only) runs the actions on entering a node and offers only the choices whose conditions hold. A conversation always restarts at its start node; nothing is saved mid-conversation.
- **UI:** `DialogueBox` is a subtitle panel at the bottom of the screen. It shows the speaker, the line and numbered replies, and pauses movement. Keys are in CONTROLS.md "Dialogue".
- **Localisation:** texts are English source strings that double as translation keys (`TranslationServer.translate`). Adding a translation localises them with no change to the resources; the test proves it with a runtime translation.
- **Sample:** `survivor_intro` (placeholder text until the narrative bible).
  - **Replies:** follow, wait, ask what they need (starts the painkiller request), hand over 2 painkillers (a reply shown only when you carry them), goodbye.
  - **Handing over:** takes the painkillers, sets `survivor_got_painkillers` and gives water back.
  - Talking to the survivor now opens it; `Survivor.toggle_mode()` is the command without dialogue.

### D-083 Signature powers (supersedes the open details of D-025)
- **Status:** ACCEPTED · **Date:** 2026-12-09.
- **Source:** the user's document "Character signature powers" (`documentation/design/inputs/character_signature_powers_2026-12-08.txt`).
- **The four powers:**
  - **Beehive Blast (蜂炮):** a giant Yanshui beehive fireworks rack erupts into a rocket storm over an area.
  - **Divine Slipper (阿嬤的拖鞋):** grandma's blue slipper homes in, chains between zombies and comes back.
  - **Tapioca Vortex (珍珠黑洞):** a bubble-milk-tea black hole pulls zombies in, then throws them out.
  - **Uncle Rage (阿伯發飆):** one huge spin with a red plastic stool that blasts everything around away.
- **Each power has exactly one ability:** one activation, one main effect, a clear area, and a start, peak and end. Taiwanese identity first; exaggerated and funny, yet strong against groups.
- **The user's answers (2026-12-09):**
  - **Who:** the player collects all four and equips one at a time, BioShock style.
  - **Cost:** a serum meter (vials) plus a cooldown. Casting does not raise infection, so the planned serum-infection coupling (old WP-107) is dropped.
  - **Zombie reactions:** exaggerated knockback arcs with tumbling, not physics ragdolls.
  - **The Beehive rocket rack weapon (WP-122) is removed,** so Beehive Blast stays unique (done in WP-105).
- **Plan:**
  - WP-105 framework (meter, unlocks, one equipped, cooldowns, HUD, knockback arcs, rack removal);
  - WP-106 Beehive Blast;
  - WP-107 Divine Slipper (replaces the coupling);
  - WP-127 Tapioca Vortex;
  - WP-128 Uncle Rage.

  The old Neural Shock is not in the user's list and is dropped.
- **Still open (story input):** how the player comes by each power in the world, and the lore. Until then, unlock items are placed simply.

### D-084 Powers framework
- **Status:** ACCEPTED (WP-105, checkpoint 0069) · **Date:** 2026-12-09 · numbers PROPOSED.
- **Data:** `PowerDefinition` resources in `game/systems/powers/powers/` (loaded at start): id, name, icon, serum cost, cooldown, wind-up, an effect script (a `PowerEffect` subclass), and the unlock item.
- **Caster:** `PowerCaster` on the player.
  - A syringe item (`PowerUnlockItemPD`) unlocks a power and equips it; only one is equipped at a time.
  - **Z** (`power_cycle`) equips the next unlocked power.
  - **Q** (`power_use`) casts: it spends serum, runs the wind-up (nothing happens yet), then instances the effect at the player's feet facing the view, then starts the cooldown. It refuses (with a hint) without serum, while recharging or while already casting.
  - A HUD line shows the equipped power, its state and its cost.
  - Free roam: no serum cost.
- **Serum:** a `serum` attribute (0-100, start 50) shown with the other bars. Serum vials (`MedicalItemPD`, +40) are in clinic storage, the gang stash, pharmacy shelves and Taipei 101 office desks.
- **Knockback arcs:** `PowerEffect.hit()` damages and calls `Infected.fling(velocity)`.
  - The body flies a ballistic arc, tumbling.
  - On landing a living infected is stunned for 1.2 s; a dead one stays where it fell.
  - The pool resets it.
- **Removed:** the Beehive rocket rack weapon and its rocket refills (item, definition, model, icons, loot, catalog). WP-122's pellets and impact fire stay: the shotgun and the flare use them.
- **Saved:** provider `powers` (unlocked, equipped, cooldowns; unknown ids are kept) and the `serum` attribute; covered by `test_eft_save_full_*`.
- **Not yet:**
  - a left-hand cast pose (the rig has none; each power brings its own activation visuals);
  - where the four syringes are found (the story input) — each power package places its own for now.

### D-085 Beehive Blast (蜂炮)
- **Status:** ACCEPTED (WP-106, checkpoint 0070) · **Date:** 2026-12-09 · numbers PROPOSED. Spec: the user's document, Character 1.
- **Cost:** 35 serum, a 25 s cooldown, a 0.3 s cast wind-up.
- **Activation:** the rack appears 3 m ahead and 1.8 m to the right, so it never hides the target area.
  - It is an oversized wooden frame with red trim and 99 rocket tubes with glowing fuses.
  - Sparks and smoke build for 0.9 s; nothing is hurt yet.
- **Eruption:**
  - 48 rockets over 1.4 s, as glowing streaks on short arcs into a cone in front: 14 m, 120° wide.
  - Three in four are aimed at the infected in the cone, the rest at open ground.
  - Each lands as a coloured burst (light and sparks) that does 14 explosion damage and a knockback arc to every infected within 1.6 m inside the cone.
  - The rack's light floods the area (range 26 m), and the noise carries 60 m (it is a lure too).
- **End:** the rack burns down and its light fades while smoke lingers (1.6 s), then everything is gone.
- **Syringe:** in the clinic's treatment cabinet on 1F (a loot-plan guarantee) until the story places it.
- **Sound:** a placeholder (the noise event); the firecracker rolls, whistles and drums come with the audio pass.
- **Screenshot:** `documentation/progress/screenshots/0070/beehive_blast.jpg` (software renderer at dusk: the rack, the lit lane, infected flung).

### D-086 Divine Slipper (阿嬤的拖鞋)
- **Status:** ACCEPTED (WP-107, checkpoint 0071) · **Date:** 2026-12-09 · numbers PROPOSED. Spec: the user's document, Character 2.
- **Cost:** 25 serum, a 15 s cooldown, a 0.2 s cast wind-up.
- **Activation:** grandma's blue-and-white plastic slipper (slightly oversized, 0.36 m) comes off and is raised at arm's length, ahead and to the right, toe up.
  - A 0.5 s aim picks the nearest infected within 16 m in front (140° wide); nothing is hit yet.
- **Throw:** it flies at an impossible 24 m/s, spinning, with a pale blue trail.
  - Each hit is a slap: 25 blunt damage and an exaggerated knockback arc.
  - It then bounces to the nearest infected not hit yet within 9 m of that hit, up to 6 hits. Nobody is hit twice; infected behind the player are never chosen.
  - With nothing to hit, it flies straight out 16 m.
- **Return:** it flies back (30 m/s) to the player's hand and is gone.
- **Syringe:** the survivor gives it with her thanks once she has her painkillers (an action on the dialogue's "after" node: "It was my mother's. She would want it to fight back."). Placeholder until the story input.
- **Sound:** placeholders (a slap noise per hit, a small accent per bounce).
- **Screenshots:** `documentation/progress/screenshots/0071/divine_slipper_aim.jpg` and `divine_slipper_flight.jpg`.

### D-087 Tapioca Vortex (珍珠黑洞)
- **Status:** ACCEPTED (WP-127, checkpoint 0072) · **Date:** 2026-12-09 · numbers PROPOSED. Spec: the user's document, Character 3.
- **Cost:** 40 serum, a 30 s cooldown, a 0.3 s cast wind-up.
- **Activation:** a small brown-sugar milk tea swirl opens on the ground 7 m ahead (snapped to the navmesh), boba pearls start orbiting, and it grows to full size over 0.8 s. Nothing is pulled yet.
- **Pull (3 s):** every infected within 9 m of the centre is dragged in, stronger closer in, with a sideways swirl so they circle.
  - At the rim they slide and stumble along the ground (a wobble); within 2.5 m they are lifted about 1.2 m and circle above the centre.
  - They are stunned while pulled and take no damage.
  - **Walls block it:** an infected with a wall between it and the centre (world layer, checked once each) is never pulled.
- **Burst:** milk tea energy throws everything within 4 m of the centre outward: 20 blunt damage and a knockback arc. The vortex then collapses in 0.45 s and is gone.
- **Readability:** the swirl is low (0.45 m) and translucent, with a small dark core, so the cluster stays visible.
- **New infected hook:** `Infected.push_external(v)` moves it by an outside force for two physics frames (it replaces its own steering; call it every frame) and stuns it while it lasts.
- **Syringe:** on the FamiWay drinks shelf in Xinyi South (a loot-plan guarantee) until the story places it.
- **Sound:** placeholders (a slurp noise on opening, an impact on the burst).
- **Screenshots:** `documentation/progress/screenshots/0072/tapioca_vortex_pull.jpg` and `tapioca_vortex_cluster.jpg`.

### D-088 Uncle Rage (阿伯發飆), and walls for every power
- **Status:** ACCEPTED (WP-128, checkpoint 0073) · **Date:** 2026-12-09 · numbers PROPOSED. Spec: the user's document, Character 4.
- **Cost:** 30 serum, a 20 s cooldown, a 0.1 s cast wind-up.
- **Activation (0.9 s):** an angry shout (a voice noise, 20 m), and the classic red plastic stool is raised in front of the player at about eye height. Nobody is hit yet.
- **Sweep (0.55 s):** the stool swings once all the way round the player at 1.6 m, seat at chest height.
  - Each infected within 4 m is hit once, at the moment the stool passes it: 60 blunt damage and a big knockback arc away from the player (12 m/s, 5 up), with a plastic WHACK noise.
  - A shockwave ring spreads over the ground and fades.
  - **First-person comfort:** the camera never turns; only the stool goes round.
- **End:** the stool, perfectly intact, shrinks away in 0.5 s.
- **Syringe:** in the gang stash on Xinyi Road (a loot-plan guarantee) until the story places it.
- **Sound:** placeholders (noise events).
- **Screenshots:** `documentation/progress/screenshots/0073/uncle_rage_windup.jpg` and `uncle_rage_sweep.jpg`.

**Walls, for all four powers:**
- `PowerEffect.clear_to(inf, from)` is a world-layer ray to the infected's chest that ignores the caster (the player's body is on the world layer).
  - Divine Slipper uses it to choose and chain targets; Uncle Rage for each hit; Tapioca Vortex for its pull.
  - Beehive Blast uses it to aim rockets and for its burst damage.
- `PowerEffect.clip_to_world(from, to)`: a Beehive rocket aimed at open ground bursts on the first wall in its way.
- **Low barriers:** rockets arc up to about 3 m, so one can come down beyond a fence (the lane's east hoarding is about 1.8 m). The chest-height powers are blocked by such a fence.
- **Test:** `test_eft_power_walls.gd`, with an infected behind the lane's east fence.

### D-089 Drivable car
- **Status:** ACCEPTED (WP-057, checkpoint 0074) · **Date:** 2026-12-09 · handling numbers PROPOSED.
- **The car:** one `DrivableCar` (`game/vehicles/drivable_car.gd`): a Godot `VehicleBody3D` built in code, 1250 kg.
  - A red placeholder body: chassis, glass cabin, roof, dashboard and steering wheel.
  - Front-wheel steering, rear-wheel drive.
  - It stands in the Xinyi South parking lot east of Lane A (`XinyiSouth.CAR_POS`), nose north.
- **Axes:** Godot's vehicle drives along its +Z axis, so the car's front is +Z, and the player's body is turned 180° from the car's heading while seated.
- **Getting in:** interact ("Drive").
  - The player's body leaves physics: no collision, physics processing off.
  - The camera sits at the driver's eye point above the bonnet. Mouse look stays free, and the body turns with the car.
  - Weapons and powers are off (`in_vehicle` meta on the player), and the held item is hidden.
- **Controls (no new actions):**
  - forward is the throttle;
  - back brakes, then reverses once nearly stopped;
  - left / right steer;
  - jump is the handbrake;
  - interact gets out.
- **Getting out:** at the first free exit point (driver side, passenger side, behind): room for a standing person and ground under it. If all three are blocked the player stays in, with a hint. The handbrake is set on leaving.
- **Noise:** the running engine emits `NoiseEvent.Type.VEHICLE` every 0.5 s (12 m idle, 28 m when driving); infected investigate it.
- **Save:** position and heading (scene state).
- **Excluded:** fuel, damage, repair (WP-058), a chase camera, other cars.
- **Screenshots:** `documentation/progress/screenshots/0074/car_outside.jpg` and `car_driving.jpg`.

### D-090 M2 candidate: completability, mission and draw-call fixes
- **Status:** ACCEPTED (WP-126, checkpoint 0075) · **Date:** 2026-12-09.
- **Completability.** A playthrough with loot alone (no console) used to depend on random rolls in two places:
  - The survivor asks for 2 painkillers; only 1 was guaranteed, and it was behind the locked dispensary. Now `commercial/1F/pharmacy_shelf_0` and `_1` each guarantee one.
  - The Taipei 101 generator and FamiWay's generator (which powers the kiosk board that gives the Taipei 101 request) need fuel cans, which only came from random car boots. Now `commercial/1F/store_bag` and the first car boot on B2, next to the generator (`T101FloorLoot.GENERATOR_KEY`), each guarantee one.
- **Mission fix:** the "Radio on 89F" power step completed on any interaction with the generator, even a dry one, so the mission could say "powered" while the lifts stayed dead.
  - The generator's ObjectiveTarget now sits one node down, so a plain interaction does not count.
  - `T101Access.generator_interact` reports the step itself when the generator really starts.
- **Draw calls:** the Taipei 101 lobby view was 118 over the proposed 2,000 budget (KI-004). With the mall it loads T:-1..T:5, and the closed storeys T:3..T:5 cannot be seen from the lobby but cost about 250 draw calls.
  - `T101FloorStreamer.hide_far_storeys`: while the player is inside, tower storeys more than one floor from the player's are hidden (still loaded).
  - The lobby view drops to 1,866 draw calls; every captured view is now inside the budget.
- **Milestone:** M2 is a CANDIDATE. Every M2 package is complete, and the playthrough, soak and captures are the automated evidence. The manual checklist (`M2_MANUAL_CHECKLIST.md`) and the user's sign-off decide M2. WP-126 stays TESTED until then.

### D-091 Visual polish: direction, time of day and lighting
- **Status:** ACCEPTED (WP-130, checkpoint 0076) · **Date:** 2026-12-09 · lighting values PROPOSED (tuned on a software renderer).
- **The user's direction:**
  - The outbreak has only just happened, so the city looks almost normal.
  - Not hyper-realistic, but the small details must be unmistakably Taiwanese.
  - Night as in the four reference photos (`documentation/design/references/night_mood/`).
  - The plan and the research: `documentation/design/VISUAL_POLISH_PLAN.md`, with work packages WP-130 to WP-135.
- **Time of day.** The lighting had a full day/night system (WP-051), but story mode froze the sky at 11:00 while survival and stores ran a 20-minute day of their own. Now there is one clock:
  - In story mode it runs: a day lasts 48 real minutes (`TaipeiRegion.STORY_DAY_MINUTES`), and a new story opens at 16:30, so a first session runs into dusk and night.
  - Survival, fatigue, infection, stores and time skips already read this clock (`GameTime`). Survival values stay in in-game hours, so in real time they are gentler than before: a full hunger bar lasts about 96 minutes instead of 40, and thirst about 60 instead of 25. Proposed; this fits D-050 ("forgiving") and is for the user's play-test.
  - A loaded game keeps its hour. Free roam is unchanged (fixed hour; the Taipei 101 time keys).
  - The QA harness turns the clock off (`TaipeiRegion.story_clock = false`). `test_eft_time_of_day` turns it on.
- **Looks** (`T101Lighting._apply_atmosphere`, applied when the hour has moved by 0.02 h):
  - **Ambient:** from the sky, mixed with a warm bounce colour by day and a teal city glow at night. Before it was one flat grey-blue, which made all shade dead.
  - **Day:** humid haze.
  - **Dusk:** golden and pink.
  - **Night:** a teal night with thicker haze.
  - **Per hour:** exposure, white point, glow, contrast and saturation; volumetric haze with halos round the lamps.
- **Night lights:**
  - Xinyi South has 15 street lamps (13 pole lamps and 2 wall lamps in Alley C; before, 6 with 3 dead). They are white LED, since Taipei replaced its sodium lamps in 2017-18, with downward spots and glowing heads. One flickers and one is dead.
  - Sign boards light up like light boxes.
  - About 35% of district windows glow, warm or cool, picked by position.
  - All of these come on around sunset (`T101Lighting.lamps`: the sun below about 11°), before full night.
  - **Taipei 101 stays floodlit with its crown colour** in the outbreak, with about a third of its windows lit. WP-047 had switched it off; the user's references and "just happened" overrule that.
- **Graphics quality** (`GraphicsQuality` autoload; Options → Graphics; saved in `user://options.cfg`):
  - Low: no SSAO, SSIL, SSR or volumetric haze; 2K shadows.
  - Medium (default): all of those; 4K shadows.
  - High: adds SDFGI and finer haze.
  - Target: Medium at 60 fps on a GTX 1660 / RX 580 at 1080p. **Not measured (KI-004)**: the user's check.
- **Screenshots:** `documentation/progress/screenshots/0076/` holds before and after sheets at 11:00, 17:48 and 21:30, from `tools/qa/shots/look_shots.tscn`.

### D-092 Weather and wet streets
- **Status:** ACCEPTED (WP-131, checkpoint 0077) · **Date:** 2026-12-09 · numbers PROPOSED.
- **States and schedule:** `Weather` (`game/systems/weather/weather.gd`), a child of the Taipei region in story mode, has three states: clear, overcast and rain.
  - Weather is set per 3-hour block by a seeded Markov chain. Taipei is often overcast and rain is common; over 300 blocks it gave 98 clear, 123 overcast and 79 rain.
  - The first evening of a new story is scripted, so a first session sees the user's reference look: it opens overcast and rains from 19:30 to about 23:00.
  - Cloud and rain ease in over about half an in-game hour. Streets get wet in rain and dry over about 4 hours.
  - The weather only changes while the story clock runs (not in QA tests or free roam).
- **Looks:**
  - **Lighting:** cloud dims the sun (up to −72%) and greys the sky. At night, low cloud is lit teal by the city (reference 04). Rain thickens the depth and volumetric haze.
  - **Wet streets:** asphalt, paving and road markings lose their roughness (0.9 → 0.1 on asphalt) and darken, so they mirror the lamps and signs. With SSR (Medium and High) they also reflect the scene.
  - **Puddles:** 48 across Lane A, Lane B, Alley C and the parking lot (one MultiMesh, one draw call), with a noise mask; they fade in above 35% wetness.
  - **Rain:** 5,000 streaks round the camera that stop on roofs and awnings (a height-field particle collision that follows the camera).
  - **Sound:** a generated rain hiss, louder with the rain and muffled under a roof (no asset; not in headless runs).
- **Gameplay:**
  - Rain masks quiet noises (footsteps, landings, searching, doors, impacts, voices) by up to 30%. Gunshots, alarms, screams and the car are unaffected.
  - Rain shortens infected sight by up to 20%.
- **Saving and testing:**
  - Saved (`weather:<scene>`): state, amounts, wetness, seed and block.
  - The dev console command `weather clear|overcast|rain` sets it at once, for testing.
- **Confirmed by the user, 2026-12-09:** power at night is patchy. Street lamps and many signs are on, and the stores in the slice have lost power (D-091).
- **Screenshots:** `documentation/progress/screenshots/0077/`, rain at 21:30 and 11:00.

### D-093 Taiwanese street-detail kit
- **Status:** ACCEPTED (WP-133, checkpoint 0078) · **Date:** 2026-12-10 · layout PROPOSED (the user reviews the screenshots).
- **What:** `XinyiSouthStreetKit` (`game/world/regions/taipei/xinyi_south/xinyi_south_street_kit.gd`) adds the small things that read as Taipei (research: `VISUAL_POLISH_PLAN.md`):
  - **Iron window cages (鐵窗):** over 80% of the apartment's upper windows, 70% of the safehouse's and 55% of the commercial block's (280 in all). Five owners' colours (white, aluminium, green, rust, pale blue). 45% hold 1–3 potted plants, 17% a laundry pole with clothes. None over the first-floor shop signs or within 1.4 m of a vertical sign.
  - **Rooftop additions (頂樓加蓋):** four corrugated-steel sheds and seven stainless water tanks on stands, on the commercial block, the store and the walkable apartment roof (clear of the stair bulkhead).
  - **Street furniture:** a row of four red paper lanterns under the noodle shop's arcade, lit from sunset with the street lamps (one warm light); an Earth God shrine (土地公) with incense and two lanterns at the north end of Lane A; Chunghwa Post's green and red mailboxes on Xinyi Rd; two convex traffic mirrors at blind corners; green pedestrian strips along Lane A and Lane B.
  - **Signs (signage.json):** four more vertical signs (dentist, cram school, pawn shop, massage) and three blue lane plates (信義路五段150巷, 150巷22弄, 信義路五段138巷), a new sign kind `plate`. The subset font was rebuilt (189 characters).
- **Cost:** two merged meshes, 28 surfaces (draw calls) in all. The visual mesh (cages, lanterns, mirrors, paint, and the sheds and tanks on the roofs nobody can reach) has no collision and no shadows. The solids (the apartment roof's sheds and tanks, the shrine, the mailboxes) collide and cast shadows; the kit sits under the district's navigation region, so they are baked into the navmesh.
- **Not done here:** arcade ceilings and columns already exist; AC drip stains go with the textures (WP-132); light boxes stay the existing sign boards.
- **Roofs:** only the walkable apartment roof has solid sheds and tanks; on the store and commercial roofs they are visual only. Solid ones there drew the infected test into trouble (QA 78).
- **Screenshots:** `documentation/progress/screenshots/0078/` (Lane B by day and night, the lanterns at night, the shrine, the Lane A mouth, the apartment roof).

### D-094 Photo-textured materials
- **Status:** ACCEPTED (WP-132, checkpoint 0079) · **Date:** 2026-12-10 · choices PROPOSED (the user judges the look on their PC).
- **Source:** the user ran `tools/textures/download_textures.py` and uploaded three zips: 21 CC0 assets from ambientCG (1K JPG). 15 are used; `tools/textures/import_textures.py` copies their colour, OpenGL normal and roughness maps to `assets/textures/<Id>/` (re-encoded, 7.9 MB) with 3D import settings (VRAM compressed, mipmaps, normal maps flagged). The ambient-occlusion maps and the six spare assets are not copied (SSAO covers occlusion).
- **二丁掛 tiles** (the 227 × 60 mm glazed facade tiles of Taiwanese walk-ups) are not on ambientCG. `tools/textures/make_erdinggua.py` generates them in red-brown and cream (running bond, grout, glaze roughness, a normal map).
- **Where they go** (`T101Materials`, `SurfaceTextures`):
  - **Streets, shared by the whole city:** asphalt (Road013A), pavements (PavingStones136 tiles, PavingStones152 red brick), concrete (Concrete034, Concrete035) and brushed steel (Metal009). World-space triplanar mapping, so they tile the same on any mesh. The weather still wets them (it scales the roughness and colour).
  - **District facades** (`taipei101/materials/district_facade.gdshader`): the apartment wears red 二丁掛, the commercial block cream 二丁掛, the safehouse blue mosaic (Tiles019) and the store block plaster (Plaster001). Roofs and arcade ceilings take concrete; the arcade floors take beige tiles (Tiles139). The safehouse's mosaic is washed towards pale grey, and the facade normal maps are weak (0.35–0.5) so the grout does not shimmer. Water streaks (Leaking012C) repeat once per storey and a dirt band darkens the foot of each wall. The old `neighbour_*` keys stay for the skyline.
  - **Interiors** (apartment, commercial, safehouse): plaster, dirty plaster, concrete, terrazzo (the stairs) and tiles.
  - **Street kit and dressing:** corrugated steel for the rooftop sheds and the rolling shutters, steel for the water tanks and AC units.
- **Cost:** each textured surface samples three maps (triplanar: up to three times). No new draw calls.
- **Licences:** `assets/LICENSES.md` (`ambientcg_textures`, CC0; `erdinggua_generated`, project-owned).
- **Screenshots:** `documentation/progress/screenshots/0079/` (before and after, by day and night).

### D-095 First-day ("just happened") dressing and the garbage truck
- **Status:** ACCEPTED (WP-134, checkpoint 0080) · **Date:** 2026-12-10 · look PROPOSED (the user reviews the screenshots).
- **Why:** the user: the outbreak has only just happened, so the city should look almost normal. WP-037 dressed the district as if days had passed.
- **Pulled back** (kept in the data for later chapters, not deleted):
  - **Signs:** the four spray-painted warnings and the missing-person poster are marked `"stage": "later"` in `signage.json` and not built (`XinyiSouthDressing.STAGE = "first_day"`, `later_signs`). The evacuation and curfew notices, the clinic's note and the rent poster stay: an emergency broadcast is plausible on day one (the 7GO kiosk mentions it too).
  - **Shutters:** 4 of the 8 are down, 1 half up (someone ducked under), 3 shops left open with dark glass fronts (the noodle shop among them).
  - **Rubbish:** Taipei has no street bins; residents carry their bags to the truck when it comes. So the piles (`PILES_LATER`) are not built; the rubbish is 12 bags dropped round the garbage truck.
- **Added:**
  - **The garbage truck** (`GarbageTruck`): a yellow Taipei compactor truck abandoned in Xinyi Rd's kerb lane outside the store block. The cab door is open and an amber beacon flashes at night (light at night only). Its loudspeaker still plays Für Elise, as Taipei's trucks do: our own synthesis from the public-domain score (`tools/audio/make_fur_elise.py`, a 23.5 s loop, chime through a horn speaker).
  - **The music is a lure:** an ALARM noise every 4 s (radius 28 m, loudness 0.8, so infected investigate out to about 24 m in the open). It is emitted above the roof, so the truck's own collider does not muffle it. The player can switch it off at the rear panel, or on again; the state is saved (`garbage_truck`).
  - **The body is solid** (a box collider), outside the district navmesh bounds (the kerb lane, z < 93).
  - **Fresh panic:** four knocked-over scooters (one MultiMesh), two dropped bubble teas with spilled tea and pearls, a lost blue-and-white slipper (藍白拖) and a scooter helmet.
- **Cost:** the props join the dressing's merged mesh; one more MultiMesh; the truck is one mesh, four labels and one light.
- **Font:** the truck's texts (臺北市環保局, 清潔隊) are added to the signage subset (`make_signage_font.py`, 197 characters).
- **Screenshots:** `documentation/progress/screenshots/0080/` (the truck by day and night, the arcade fronts by day and night, the dropped tea in Lane A).

### D-096 Faster rhythm: full QA every 3 packages; a short PC check for M2
- **Status:** ACCEPTED · **Date:** 2026-12-10 · **Decided by:** the user ("full tests every 3 packages or when I say so"), on the options in the session.
- **QA:** the full QA suite and stress run now run every third package, at a milestone sign-off, or when the user asks. Every package still runs its own new test and the tests of the systems it touches, plus the import check. A checkpoint built without a full run says so in its report and the development log ("targeted tests only; full QA due at <checkpoint>").
- **Trade-off, stated to the user:** a regression may be found up to three packages later; in WP-131 to WP-134 the full runs caught three real problems.
- **M2 sign-off:** the user plays the final M2 build on their PC for about 15 minutes (looks, FPS, anything that bugs them) instead of the full `M2_MANUAL_CHECKLIST.md`; criteria not covered are recorded as waived at sign-off (WP-126).
- **Next full QA:** after WP-135 or the third package after WP-134, whichever comes first (WP-134, checkpoint 0080, had a full run).

### D-097 Hero models
- **Status:** ACCEPTED (WP-135, checkpoint 0081) · **Date:** 2026-12-10 · look PROPOSED (the user's PC check).
- **Source:** the asset sites (kenney.nl, quaternius.com, opengameart.org) are blocked from the work machine, and Kenney's GitHub kits only have cartoon racing trucks (MIT). So the user downloaded and uploaded three CC0 packs: Quaternius "Zombie Apocalypse Kit" (March 2024), Kenney "Car Kit" 3.1 and Quaternius "Ultimate Nature Pack" (June 2019). The user's instruction: use what fits best, even where we had built our own.
- **What changed:**
  - **Infected** (asset catalog): the KayKit skeleton is replaced by the Quaternius zombies, one per variant: the walker is Zombie_Basic (green), the runner Zombie_Chubby (the tall purple one), the brute Zombie_Arm (the hulking yellow one), and the crawler Zombie_Basic with the Crawl clip. Hit zones find the Quaternius bones (any case; "chest" is "Torso"). The variants lose their tints and now have scales 1.0 and 1.05.
  - **Survivors and the generic humanoid:** Quaternius Matt, Lis, Sam and Shaun replace the KayKit adventurers. Their pack weapons are hidden.
  - **Cars:** `T101Parking.car_mesh` uses Kenney cars, sized to real cars and repainted by `car_paint.gdshader` (the saturated atlas swatches take the paint colour). White is a sedan, silver an SUV, black a luxury SUV and red a hatchback; blue is a van and yellow a taxi (most yellow cars in Taipei are taxis). This covers the abandoned cars, the parking garages, the traffic and the district lot. The box car stays as the fallback.
  - **The drivable car:** the Kenney sedan body and Kenney wheels on the physics wheels.
  - **The garbage truck:** the Kenney garbage truck, repainted Taipei yellow, without its side-loading arm (Taipei's trucks load at the back), stretched to 7.4 m.
  - **Street trees:** Quaternius CommonTree_2 (6.8 m) in the granite planter, in our bark and foliage materials. Beyond 220 m the old sphere tree stands in (a cheap far copy).
  - **Bin bags:** Quaternius TrashBag_1 in the first-day dressing.
  - **Scooters:** no pack has one, so `TaipeiOutbreakDressing.scooter_mesh` is rebuilt in code as a Taiwanese 125 cc step-through scooter (small wheels, floorboard, leg shield, long seat, handlebar cover, mirrors, plate). MultiMesh instance colours paint them in Taipei's usual mix (mostly white, silver, black and grey).
- **Shared code:** `ModelLibrary` (`taipei101/core/model_library.gd`) merges a model's parts into one mesh. It can drop parts, scale the body non-uniformly while keeping wheels round, and remap materials by name or colour.
- **Style note for the user:** the Quaternius characters are cartoon, chibi-proportioned and brightly coloured (green, purple and yellow zombies). The KayKit skeletons they replace were cartoon too, but the street is now photo-textured. The PC check asks whether more realistic zombies are wanted.
- **Kept, unused:** the KayKit models stay in `assets/Models/KayKit/` (nothing deleted). So do the spare assets in the packs; only the used files are copied into the project.
- **Licences:** `assets/LICENSES.md` (`quaternius_zombie_apocalypse`, `kenney_car_kit`, `quaternius_ultimate_nature`), with each pack's `License.txt`.
- **Screenshots:** `documentation/progress/screenshots/0081/`.

### D-098 Interior layout rules and audit
- **Status:** ACCEPTED (WP-136, checkpoint 0082) · **Date:** 2026-12-10 · **Raised by:** the user: furniture in the safehouse blocked doors and clipped walls, and the other buildings probably did the same.
- **Rules:** in every interior built with InteriorKit:
  - no furniture or prop stands in a doorway's passage (the opening's width, 0.9 m deep on both sides) or in a door leaf's swing;
  - nothing sinks into a wall or facade by more than 1.5 cm;
  - containers open into the room, not towards a wall;
  - window panes are never cut by a partition (a pane straddling a wall showed on both sides).
- **How it is checked:** `test_eft_interior_layout.gd` reads what was actually built.
  - `MeshKit.box_log` (on when `log_boxes`) records every box.
  - `InteriorKit.wall` tags its wall boxes and doorway openings.
  - The district builder logs the facades.
  - Props are measured from their collision shapes and visible meshes.
- **What it found and what moved:**
  - **Safehouse:**
    - the hall shoe cabinet (in front of the hall-kitchen doorway): now against the core wall;
    - the kitchen table (in front of the doorway to the living room): moved 0.4 m into the kitchen;
    - the sofa (in front of bedroom 2's doorway): now between the bedroom doorways;
    - the workbench (through the balcony wall): moved into the living room, with the storage chest moved along;
    - an east window pane cut by the balcony wall: trimmed.
  - **Apartment block (the same template in all 8 flats):** the same shoe cabinet, table and sofa; the TV stand in front of the balcony doorway; window panes cut by partitions.
  - **Commercial building:** the 2F pantry counter (across the storage-room doorway) moved to the pantry's west wall; the dispensary cabinets moved off the wall; windows are built after all the walls, so they can be trimmed.
- **Not covered:** the store interiors (a fixture grid with its own walk-in and aisle tests) and the Taipei 101 interiors. They can be added to the audit if the user sees problems there.

### D-099 Store interiors: room to move
- **Status:** ACCEPTED (WP-137, checkpoint 0083) · **Date:** 2026-12-10 · **Raised by:** the user: trouble moving around in the convenience stores.
- **How it was measured:** `test_eft_store_layout.gd` places a capsule the player's size (radius 0.42 m: 0.4 m plus margin, 1.6 m tall) on a 10 cm grid over each store with physics shape queries. It flood-fills from the pavement in front of the door and reports trapped areas, plus containers and appliances with no reachable spot within 0.9 m. Set `EFT_DUMP_STORES=1` to write the grid as a character map.
- **What it found:**
  - **Back room unreachable in both stores** (10 and 18 m² trapped, with two stock racks each): the staff doorway was 0.9 m wide and its propped-open leaf stood in the middle of the opening, leaving two 0.42 m gaps.
  - **Behind the counter unreachable** (the microwave and coffee machine): the staff aisle was 0.85 m, too tight for the 0.8 m body with any margin.
  - **FamiWay's chillers unreachable:** the seating tables and stools filled the front aisle, which connects the shelf aisles. A knocked-over shelf blocked the chiller aisle's other end.
  - **Gondola aisles** were 1.1 m (7GO) and 1.2 m (FamiWay): walkable, but with little room either side.
- **Changes in `StoreBuilder`:**
  - The staff doorway is 1.2 m, 1.5 m from the side wall, with its leaf lying open against the partition; the drinks fridges stop short of it.
  - The staff aisle is 1.05 m (`STAFF_GAP`).
  - Gondola aisles are at least 1.2 m (`lerpf(1.45, 1.2, shelf_density)`).
  - When a store has tables, the gondolas start 1.4 m further back (`SEATING_DEPTH`), and the bar stools are tucked 0.15 m further under the bar.
- **Result:** both stores are 100% reachable, with all 42 containers and appliances in reach. Stores with tables lose one shelf module per gondola row. The knocked-over shelves still block parts of aisles (outbreak flavour), but every aisle can be reached from one end.

### D-100 Taipei 101: only the story storeys
- **Status:** ACCEPTED (WP-138, checkpoint 0084) · **Date:** 2026-12-10 · **Raised by:** the user: the moving "people" in the tower no longer make sense; the lifts seemed inaccessible; loading round the tower is bad, and only a few floors are needed. The user chose "story floors + a few" and "keep the power step, make it clear".
- **Kept (`T101Spec.PLAYABLE_FLOORS`):** parking B3-B1; the mall B1-5F with the tower's 1F-5F; 33F (the top of the low-zone offices); 35F (Sky Lobby, the Observatory keycard); 88F-89F (the observatory and the radio); the 91F deck; 101F and the Skyline 460 roof. 34F is a plant floor with no public door, so it is sealed too.
- **Sealed:** never built by the floor streamer (not even when asked for by key); no lift stops there; the fire-stair door to a sealed storey is "welded shut". The parking ends at B3: its down ramp is closed ("B4-B5 flooded") and the slab is whole over the lane.
- **Lifts:** low zone L1-L4 run 1F ↔ 33F; the S1 shuttle 1F ↔ 35F; O1 5F ↔ 89F and O2 88F ↔ 5F; U1 89F/91F/101F; mall P1/P2 B3-5F. A public bank left with one stop is out of service (no cab, no landing doors): the mid zone, the high zone, the 59F shuttle and the restaurant lift.
- **Scope:** the Taipei region only (`TaipeiRegion._enter_tree` sets `T101Spec.playable_only`; `_exit_tree` clears it). The standalone Taipei 101 showcase keeps the whole tower and its people.
- **People:** `T101Walkers.enabled` is false after the outbreak (set by the region): no strollers in the lobby, the mall or the 89F observatory. The street pedestrians were already off.
- **Lifts and power:** the power gate stays (D-080). The refusal now says what to do ("Fuel and start the generator on parking level B2"), and the first dead lift starts the tracked mission "Restore the Power" (`game/missions/t101_power.tres`, a marker on the B2 generator) unless "Radio on 89F" already has that step. The dry generator points to the car boots on B2 for fuel.
- **Why it helps loading:** only 15 storeys can ever be built, so there are fewer builds round the tower and no builds while riding past sealed storeys. Stutters, rain indoors and flickering surfaces are WP-139.

### D-101 Smoothness: shader warm-up, rain under roofs, overlays apart
- **Status:** ACCEPTED (WP-139, checkpoint 0085) · **Date:** 2026-12-10 · **Raised by:** the user: stutters or freezes round Taipei 101, rain inside buildings, "exploding" and flickering textures.
- **Stutters → shader warm-up.** Godot 4.2 compiles a material's shader the first time something using it is drawn (there are no ubershaders before 4.4), and that frame stalls. Every new street, shop, model or Taipei 101 storey that came into view could hitch. `ShaderWarmup` (`game/systems/rendering/shader_warmup.gd`) runs at region start, behind a full-screen cover ("Preparing the city..."). It draws every material once on a 4 mm quad 0.4 m in front of the camera, for 3 frames, then removes itself. The materials come from the whole region tree, hidden nodes included (pooled infected, closed interiors), plus the 76 Taipei 101 materials (`T101Materials.ALL`) used by storeys built later. 351 materials at present. It can only be measured on a real graphics card: the work machine renders on the CPU. The PC check asks for it.
- **Rain indoors → a roof check.** Rain streaks are GPU particles round the camera, stopped by a height-field collision. That cannot stop them under a ceiling that is invisible from above (backfaces), or under storeys that are not built (Taipei 101). Now `Weather.is_under_roof()` runs every 0.2 s: a ray 40 m up from the camera and from four points 1.5 m around it, all hitting something, or the player inside Taipei 101 (`T101FloorStreamer.player_inside()`). While true, the streaks are hidden and the rain sound muffled. A balcony or a shop awning does not count (some rays get through), so the rain still shows in front of you there. Trade-off: from inside, you see no rain through the windows.
- **Flickering → overlays apart.** Several layers sat 1-5 mm apart: the lane surfaces 6-7 mm over the pavement and 1 mm from each other, the painted lines 2 mm over the lanes, the green strips 9.5 mm up and the puddles 12 mm up. The Taipei 101 plaza's granite bands were coplanar where they cross, 5 mm over the paving. Further cases were the parking paint 2 mm apart, the office carpet and slab finishes, and the store sign band 5 mm off the front. Without a reversed depth buffer (Godot 4.3+), at a 0.05 m near plane the depth resolution is about 1 mm at 30 m and 12 mm at 100 m, so these flicker from a distance. New steps of 1.2 cm (`XinyiSouthBuilder.OVERLAY_Y` 0.012, `OVERLAY_LANE_B_Y` 0.024, `PUDDLE_Y` 0.036, `OVERLAY_GREEN_Y` 0.048, `OVERLAY_MARKING_Y` 0.06; the plaza bands at 1.0 and 2.2 cm; the parking, office and store finishes at 1.5-2 cm).
- **"Exploding textures":** not reproduced on the work machine; screenshots from the user requested.

### D-102 Graphics audit: flicker, mipmaps, pop-in
- **Status:** ACCEPTED (WP-140, checkpoint 0086) · **Date:** 2026-12-10 · **Raised by:** the user asked for more tests to polish the graphics before the M2 PC check.
- **The audit (`tools/qa/tests/test_eft_graphics_audit.gd`):** the story region with 12 Taipei 101 storeys loaded; about 239,000 large axis-aligned triangles from 591 meshes.
  - **Flicker:** two overlapping triangles facing the same way and less than 5 mm apart z-fight.
  - **What is ignored:**
    - pairs that are never drawn together (LOD copies with disjoint visibility ranges);
    - the same plain or world-mapped material on both, which draws the same colour;
    - exact duplicates;
    - hidden pairs: faces pressed against an opposite face in the same plane, faces looking into a box collider, bottoms resting on floors, undersides over a void or at street level, and faces covered by something within 25 cm.
  - **Minor (counted, not failed):** pairs with the same material, and pairs with less than 1 m² of overlap.
  - **Mipmaps:** every texture on a 3D material (the scene's and the 76 Taipei 101 library materials) must have mipmaps.
  - **Pop-in:** nothing over 1.5 m may end its visibility range closer than 30 m.
  - Set `EFT_AUDIT_DUMP=1` to list every finding.
  - Pitfall: Godot's front faces wind clockwise, so the triangle cross product points inwards.
- **What it found, and the fixes:**
  - **Walls whose tops lay in the plane of the floor above,** flickering through it as stripes (parking B2/B3, the mall, the tower core and columns, the damper-well lining, the 101F stair enclosure, the apartment and safehouse stair cores). Full-height walls now end 3 cm under the next floor, inside its slab: `T101Spec.STOREY_TOP_GAP` and `InteriorKit.TOP_GAP`.
  - **The mall's back shelving, its goods and the tills stood in the service corridors behind the shops,** flush with the corridor wall: a sign error (`back_z + inward` instead of `back_z - inward`). They are now inside the shops (renders).
  - **The site's asphalt plane ran under every block,** in the plane of the Taipei 101 lobby and mall floors. It now covers the roads only. The block surface is also left out under Xinyi South's buildings, whose ground floors lay in its plane (`T101SiteBuilder.cap_holes`, set by the region).
  - **Other coincident surfaces, now moved apart:**
    - Xinyi South roof slab edges (2 cm inside the facade);
    - the arcade ceiling (3 cm under the 2F floor);
    - the TWTC skybridge frame and walkway (and the bridge no longer overlaps the mall floor);
    - the Skyline 460 room ceiling and floor;
    - the podium glazing (1 cm short of its frames);
    - the store sign faces and bands (2 cm off);
    - the 101F stair glass (3.5 cm off the walls);
    - the escalator glass;
    - the ramp barricade;
    - the parking plant walls;
    - the stair cross walls.
  - **Mipmaps were off** for the store brand textures (signs, bands, posters, labels, floor tiles) and the car kit's colour map (36 imports), and for the generated puddle mask. These shimmer and sparkle at a distance; now generated.
  - **Pop-in:** nothing found.
- **Left as minor:** 74 pairs (same material, or under 1 m² each, mostly inside furniture). The Taipei 101 lobby and mall floors are covered by the plaza paving 15 cm above them (players walk on it); this is not a flicker but the lobby shows paving, not its own stone. It is noted for later.
- **Picture review:** street views at 11:00 and 21:30 (Medium) and tower views (a mall shop, the back corridor, the lobby, the skybridge, 33F, 35F, 89F). Nothing broken. The corridor shelving is gone and the shops have their shelving.

### D-102b Taipei 101 stutter: baked navmeshes, no edge connections
- **Status:** ACCEPTED (WP-141, checkpoint 0087) · **Date:** 2026-12-11 · **Raised by:** the user, after 0086: "it stutters a little bit around Taipei 101".
- **Measured** with `tools/qa/soak/t101_walk_probe.gd`: a run round the tower in story mode, logging every slow frame and what happened in it.
  - **Before:** frames of 100-790 ms each time the twelve mall storeys loaded from the street (the CPU here is slower than a PC, but the proportions hold).
  - **With the floor population and loot removed:** 20 ms at worst. So it was the floor navmeshes.
- **Cause 1, bakes:** in Godot 4.2 a navmesh bake held up the main thread for as long as it ran (77-574 ms per mall level, growing as they queued). **Fix:** the 12 storeys that get a navmesh ship it baked in `taipei101/navmeshes/` (`tools/navmesh/bake_t101_navmeshes.gd`). `T101FloorNav` uses the shipped mesh (`load_cache()` at region start) and is ready two physics frames later. `test_t101_nav_cache` fails when a floor changes without a re-bake.
- **Cause 2, edge connections:** even without bakes, each floor added took up to 0.7 s in the navigation map's sync. Godot 4.2 matches every free edge against every other (n²), and the mall and parking levels have thousands of them. **Fix:** floor regions have `use_edge_connections = false`. Levels were already joined by links (escalators, ramps). The mall 1F and the lobby, which had been joined only by an edge connection, now get a link (`LobbyLink`, through the east link corridor). The worst frame fell to 85 ms.
- **Churn:**
  - The mall storeys now load within 35 m of the podium but stay until 60 m, so walking along the plaza edge no longer loads and frees them repeatedly.
  - The streamer frees one floor per frame; leaving freed ten at once, a 45 ms frame.
- **Result:** the worst frame on the same walk went from 789 ms to 61 ms on this machine (about 13 times less). The rest is the floor builds' worker thread sharing two cores with the main thread here, which a PC with more cores should not see.

### D-103 M2 signed off
- **Status:** ACCEPTED (WP-126, checkpoint 0088) · **Date:** 2026-12-11 · **Decided by:** the user ("Sign off now" when asked after checkpoint 0087).
- **Evidence:**
  - the automated M2 playthrough (`test_eft_m2_playthrough`, 14 steps) and the 30-minute soak (0075);
  - full QA at 0084 and 0086;
  - the user's PC check: one finding, a stutter round Taipei 101, fixed in 0087 (D-102b).
- **Waived (D-096):** the PC-check questions the user did not answer: FPS on Low, Medium and High, the graphics card, the look of the street and models, combat feel, save and load, safehouse and store walkability, rain and flicker. They become the first items of the M3 playtest.
- **Still open:** the M1 manual checklist (WP-043, TESTED).

### D-104 Scope: Greater Taipei
- **Status:** ACCEPTED (plan revision 3, checkpoint 0089) · **Date:** 2026-12-11 · **Decided by:** the user ("let's go with greater Taipei"), after asking whether Taipei alone would make the game easier to make. Offered: Taipei only, Greater Taipei with a Keelung harbour finale (recommended), or all of Taiwan.
- **Decision:** three regions: Taipei, New Taipei, Keelung. The outbreak still covers Taiwan, and the goal is still to escape the island; every escape route leaves from Greater Taipei. The title stays *Escape from Taiwan*.
- **Plan changes:**
  - **WP-080-082** become Keelung: the harbour, port and hillside town; the factions at the port; the final missions.
  - **WP-083-085 (Hualien) and WP-086-087 (Kaohsiung)** are CANCELLED; their IDs are kept, never reused.
  - **WP-088** escape routes are re-scoped to Greater Taipei: candidates are a ship from Keelung, a fishing boat from a north-coast port, a flight from Songshan airport and a military evacuation.
  - **WP-124's** rural store becomes a harbour store.
  - **M4** is Keelung plus the endgame and progression.
- **What the dropped regions brought, kept where it fits:**
  - Taichung's industry and faction conflict go to New Taipei's industrial zones and Keelung's port factions.
  - Kaohsiung's harbour finale goes to Keelung.
  - Hualien's quiet roads shrink to New Taipei's hillside settlements and the north coast.
- **Effect:** 5 of the 59 open packages are cancelled, all large; 3 more are re-scoped from a new region to Keelung, which the harbour finale needed anyway. No terrain tools are needed (Hualien's mountains). Driving across the island becomes driving across the basin.
- **Story:** the narrative bible is not written yet (WP-069), so nothing written is lost. GAME_DESIGN_DOCUMENT sections 1, 2 (Act 3), 14 and 16 are rewritten. The story outline should be reviewed with the user as part of WP-069.

### D-105 Narrative bible, version 1
- **Status:** ACCEPTED (version 1.1, checkpoint 0091; version 1 PROPOSED at 0090) · **Date:** 2026-12-11 · **Raised by:** the user. Round 1 offered 18 questions with options (NARRATIVE_BIBLE_OPTIONS.md); the user chose "go with your recommendations and write the Bible", then asked for it as an MD file with the other documents.
- **The picks:** 1A, 2A, 3A, 4A, 5A, 6A, 7A, 8A, 9 A+B+C+E, 10 A+B+C+D, 11A, 12A, 13 A+B+C, 14A, 15A, 16A, 17A, 18 A+B+C+D.
- **The bible:** [documentation/design/NARRATIVE_BIBLE.md](../design/NARRATIVE_BIBLE.md). Its contents:
  - logline and tone;
  - the world and a timeline;
  - Penglai and the cover-up (four pieces of evidence);
  - PB-7S doses, and the powers tied to people and memories;
  - the PB-7C cure;
  - the player (version 1: Hsu Yi-ching; version 1.1: Su Zhen-wen);
  - the cast and the four factions;
  - four acts mapped to the regions;
  - escape routes with requirement chains (the evacuation ship, the *Orient Star*, the *Golden Harvest*, the Songshan plane) and staying for the cure;
  - endings by route and outcome, with a final choice;
  - how the story is told;
  - what changes in the existing game;
  - a list of names.
- **Choices made in writing it** (open to the user's review):
  - the player is named and voiced (version 1.1, the user: a man, Su Zhen-wen "Zhen", 26);
  - the player's mother abroad is the personal thread off the island (version 1.2: in Los Angeles);
  - Penglai's offices move to 33F;
  - the existing survivor becomes Uncle Kao;
  - DJ Lulu answers the 89F radio;
  - the freighter is a fourth route, beside the three picked;
  - DJ Lulu's studio and the Nangang lab are new Act 2 sites, under WP-076.
- **Next:** the user's approval or changes. Then WP-071 (Act 1), the first story package, refined from section 7.
- **Version 1.1 (checkpoint 0091), the user:** "The lead character should be male named Su Zhen Wen, 26 (known as Zhen) the rest is the same. Divine Slipper should be Grandpa's Slipper."
  - The player is Su Zhen-wen (蘇振文), "Zhen", 26, raised by his grandpa in Tainan.
  - The Divine Slipper is his grandpa's blue slipper (阿公的拖鞋). This supersedes "grandma's slipper" in D-083 and D-086; the game's power description and code comments are updated.
  - The rest of the bible stands as written: accepted.
- **Version 1.2 (checkpoint 0092), the user:** "His mom is in the US and change the temple master's name to Master Wang."
  - Zhen's mother lives in Los Angeles. Her message: "Get off the island. Get to Japan, and I'll get you here." The epilogue card shows the Los Angeles airport arrivals hall, or a phone ringing there.
  - The Temple Watch's leader is Master Wang (王師父).

### D-106 Regions: data, manager, scoped saves
- **Status:** ACCEPTED (WP-062, checkpoint 0093) · **Date:** 2026-12-11 · **Context:** Greater Taipei (D-104) has three regions (Taipei, New Taipei, Keelung) plus interiors; until now the game knew only one scene.
- **Region data:** `RegionDefinition` (`game/world/regions/region_definition.gd`), one `region.tres` per region folder: id, title, scene, connectors (arrival points), default connector, neighbours, threat (0-3), loot scale (0-3), map rectangle. Taipei: threat 1, loot 1, connectors `XinyiSouthSafehouse` (default) and `EastPlaza`, neighbours New Taipei and Keelung.
- **RegionManager** (autoload, after EFTSave): finds every `region.tres`; tests can register more.
  - The current region is the one whose scene is loaded. It is set when that scene's root enters the tree, before its children are ready, so managers built with the region already see its threat and save keys. Menus and showcases have no region (threat and loot scale 1).
  - `travel_to(id, connector)` is a normal COGITO scene transition (TEMP state): the region left is saved, the region entered is restored from its last visit. Travel UI and exit points are WP-063.
  - Saves the regions visited (provider `regions`).
- **What regions change now:**
  - The population budget is multiplied by the threat. Taipei is 1, so nothing changes in play.
  - Loot rolls are multiplied by the loot scale.
  - Population data (cleared zones, stored infected) is saved per region: `population@<region>`. **Save version 2** moves old saves' `population` to `population@taipei`. Taipei 101's power and floor loot keep their keys: they exist only in Taipei.
- **Loading screen fix (framework):** the loading screen used to add the new scene beside the old one, apply the saved state, then free the old scene. Every save provider received the new state, including the old scene's player and population manager. Returning to Taipei from a second region crashed (signal 11). On a Taipei-to-Taipei load, the old Taipei's `_exit_tree` also undid the tower trim the new Taipei had just set.
  - **Now:** the loading screen moves itself to the root, takes the old scene out of the tree, adds the new scene and makes it current, applies the state, then frees the old scene and itself.
- **Tests:** `test_eft_regions` (12 checks) uses a small fixture region (`tools/qa/fixtures/test_region/`, threat 0.5, loot 2). It covers: travel there, its own population key and budget, loot ×2, travel back with Taipei's state intact, Taipei to Taipei, save, load, and the version-1 migration.

### D-107 Voice script and placeholder voices
- **Status:** ACCEPTED (WP-142, checkpoint 0094) · **Date:** 2026-12-11 · **Raised by:** the user: the generated voices "should be fine", and asked for a script file to keep track of the lines.
- **The script:** `game/audio/voice/voice_lines.csv`, one row per spoken line. It opens in a spreadsheet. Its columns:
  - a stable id (`<dialogue>.<node>` for dialogue);
  - the character;
  - the language (en, zh, nan, mixed);
  - the subtitle text and an optional respelling for the voice (`tts_text`);
  - an optional Chinese subtitle;
  - the status (placeholder, recorded, final, cut);
  - the source, the work package, and notes for the actor.
- **Supporting files:** `voice_cast.csv` sets each character's English and Chinese voice, speed and filter (radio, phone, loudhailer, public address). `voice_pronunciations.csv` respells names the English voice can't read (Zhen as "Jen", Xinyi as "Shin ye").
- **Placeholder voices:** Kokoro v1.0 (Apache-2.0) through sherpa-onnx, fully offline. The model comes from GitHub, which this workspace can reach. `tools/voice/generate_voice.py`:
  - makes one Ogg per line, trimmed, levelled and filtered;
  - records a hash of what was spoken in `voice_manifest.json`, so only changed lines are remade;
  - stops on any word the voice would silently skip (the model drops unknown words: "painkillers" and "mother's" vanished in the first run).
  - **Recordings** replace a line's file, take the status `recorded` and are never overwritten.
- **Upgrades, when available:**
  - BreezyVoice (Taiwanese Mandarin, voice cloning, Apache-2.0);
  - BreezyVoice 26 (Taiwanese Hokkien);
  - real recordings.
  - Both voices' weights are on Hugging Face, which this session can't reach.
  - Hokkien lines have no placeholder voice until then.
- **In the game:**
  - the dialogue box plays a line's audio when it shows the line, on a new **Voice** bus, and stops when the conversation ends;
  - player choices aren't voiced yet.
- **Test:** `test_eft_voice_lines` fails when:
  - a dialogue line is missing from the script, or its text differs;
  - a line has no audio, or audio made from older text or another voice (the same hash in GDScript and Python).

### D-108 Voice script v1: every line, placeholder voices
- **Status:** ACCEPTED (WP-143, checkpoint 0095) · **Date:** 2026-12-11 · **Raised by:** the user: "create all the voice lines needed".
- **The script:** 306 lines, 19 minutes of audio, from the narrative bible v1.2 (sections 4-10). Every story beat has its lines:
  - the in-game survivor (6);
  - the kiosk news and emergency broadcasts (5);
  - Act 1 (prologue, fever and Grandpa's dream, morning, Uncle Kao's painkillers, Supply Run, Uncle Rage, the tower, the 89F radio, the raid);
  - Act 2 (Lulu's studio, the night market, the hospital, the Nangang lab, Dr. Lin's fate, the bridges);
  - Act 3 (Temple Watch, industrial zones, Tamsui, the road, Keelung, the last ship);
  - Act 4 (the last night, the final choice, the endings);
  - Zhen's mother's messages, Victor's and Dr. Lin's calls, ten Midnight Taipei broadcasts;
  - barks for Zhen (36), the companions (17) and Penglai soldiers (8).
- **Language:** English, with Mandarin where the bible puts it (Ah-Hui's scolding, elders, curses, the TV news) and English subtitles.
  - Grandpa speaks Taiwanese Hokkien. The script keeps his Hokkien, and the placeholder reads a Mandarin version until a Hokkien voice or speaker is available.
- **Voices:**
  - Taiwanese characters use Kokoro v1.1-zh voices (100 Chinese voices). These read Mandarin and English, so each character keeps one voice in every language, and their English carries a Taiwanese accent.
  - Maya and the English emergency broadcast use English voices.
  - Voices were cast by measured pitch: older characters get lower voices and a slower speed.
  - A character heard both through a phone or radio and in person has two cast rows with the same voice and different filters.
- **The generator** now:
  - makes the plurals and possessives the lexicon lacks (the model silently dropped "engines", "gets", even "that's");
  - reads numbers and spells out acronyms;
  - makes Chinese voices say names in Chinese (Zhen as 振);
  - checks every new line with a speech recogniser (SenseVoice, offline), scoring it in the manifest.
- **First full run:** 14 lines scored under 0.6, mostly one-word barks. 10 were reworded; 4 remain and are fine:
  - an "Ah!";
  - two lines that mix in Chinese names;
  - "靠，又一個" heard as a near-homophone.
- **Revisions:** lines for Acts 2-4, phones, radio and barks are drafts that their packages will revise. The ids stay, so the audio follows the text.

### D-109 Act 1: how the story runs
- **Status:** ACCEPTED (WP-071 stage 1, checkpoint 0096) · **Date:** 2026-12-11
- **Three stages:** WP-071 is too big for one checkpoint.
  1. The prologue and the fever night (0096).
  2. Morning, Uncle Kao, Ah-Hui and Uncle Rage.
  3. The tower beats, DJ Lulu and the raid.
- **The prologue is its own scene** (`game/story/prologue/famiway_prologue.tscn`): the FamiWay before the outbreak. The Taipei region is built after the outbreak (ransacked store, abandoned cars), and branching it for one scene would touch every system that builds it.
  - The prologue builds the same store layout intact (stocked, lit, doors working) on a short lane in the rain, at night.
  - **New Game** starts there.
  - **The back door** is a normal scene transition to Taipei's safehouse connector, so the bite, the inventory and the flags carry over.
  - **Saving is off** in the prologue; quitting half-way restarts it.
- **Story beats run from mission flags.**
  - `Act1Director`, added by TaipeiRegion in story mode, looks at the flags after a load has applied them and runs the beat they call for. A loaded game resumes where it was, and a finished beat never replays.
  - Story extras (`Survivor.story_npc`) aren't saved; the director places them again.
  - Each beat is a mission (`game/missions/act1/`), so the HUD shows objectives and markers.
- **Voiced scenes:** `StorySequence` plays voice-script lines in order (with pauses and script steps), from the speaker's body in 3D or flat for phones and inner voice, with subtitles (`Subtitles`: speaker and line). The player keeps control. The manifest now carries each line's speaker (`subtitle_name` in the cast) and subtitle, so the game doesn't read the CSVs. Tests use `StorySequence.fast`.
- **Time:** the bible's prologue is at 22:00, so a new story starts at night (D-091's 16:30 start now only applies to games started straight in Taipei, as in free roam and tests).
  - Zhen gets home at 22:45 in the rain.
  - The fever dream skips the night to 07:30 (TimeSkip, so needs, infection and stores advance consistently).
  - The day clock runs as before.
- **The first power:** Grandpa's dream unlocks and equips the Divine Slipper. Dr. Lin leaves three doses of PB-7S (the Suppressant item).
- **The Supply Run** starts after the fever night instead of on first entering the safehouse.
- **Known limits of stage 1:**
  - The dream is a warm overlay over the flat, not a set of its own.
  - Infected may chase the prologue's extras; they can't be hurt.
  - The placeholder survivor in the Lane B flat stays until stage 2 makes him Uncle Kao.

#### D-109 addendum: stage 2, the first day (checkpoint 0097)
- **Uncle Kao** replaces the placeholder survivor of WP-052 when the story runs.
  - He is a real survivor: he fights, and he is saved like any survivor.
  - He is `protected` (fights but can't be hurt).
  - He sits on his stool in the safehouse lobby. The director places him before a load applies saved state, so his state comes back.
  - He only talks (his conversation, `game/dialogues/a1_kao_pills.tres`) once Ah-Hui is home.
- **Ah-Hui** hides in the FamiWay's stockroom in Xinyi South (the store she fled the night before). Once found, she moves into the flat; once the Supply Run is home, she takes the kitchen.
- **Two of Kao's lines changed** to fit the world (regenerated):
  - the painkillers are at the clinic pharmacy on Xinyi Road, not on Lane B;
  - his gift is his old knife from the army kitchen (the existing Kitchen Knife), not a service knife.
- **New missions:**
  - Morning;
  - Ah-Hui (find her, then the supplies home);
  - Ah-Hui's Back (two painkillers, Kao);
  - Nobody Passes (Uncle Rage: four infected from the street door, Kao holds the lobby). Uncle Rage is unlocked afterwards.
- **The director:**
  - waits for the player (proximity, flags, the Supply Run) rather than timing anything;
  - runs one beat after another;
  - on a load, starts again from the first unfinished beat.

#### D-109 addendum: stage 3, the tower and the raid (checkpoint 0098); WP-071 COMPLETE
- **Dr. Lin's Doses** (mission `a1_tower`, objectives in any order, Dr. Lin on the phone):
  - the lobby note (now also sets `t101_note_read`);
  - the building's power;
  - 33F;
  - the cold room, a fridge on 33F with four guaranteed PB-7S doses, done when searched;
  - the payment record, a prop on 33F that is Act 1's evidence 1.
- **The 89F radio:** the existing "Radio on 89F" mission (WP-050); on completion DJ Lulu answers.
- **The raid** (mission `a1_raid`) starts when Zhen is next home in the flat:
  - Penglai's loudhailer;
  - Dr. Lin follows Zhen out;
  - Kao says goodbye as they pass the lobby;
  - four infected drawn by the noise, and Penglai's teams heard (their barks) but not seen;
  - the escape is west along Xinyi Road (x -165, z 42, on the street navmesh).
- **The end:** "Anywhere they're not." Then the "End of Act 1" card. Dr. Lin goes back to the flat for now: Act 2 (WP-072 onwards) picks the story up, and the player keeps playing Xinyi South and the tower.
- **Not in Act 1 as built:**
  - a gunfight with Penglai Security (human enemies come with the faction packages);
  - a modelled dream set;
  - the voice lines for Penglai soldiers in combat (they are used only as heard barks).
- **Fixed on the way:** the floor check read the 32nd floor for a body standing exactly on 33F's slab (the body sits 1 m above it; the check now allows for that).

### D-110 Songshou MRT station; the order of the Act 2 packages
- **Status:** ACCEPTED (WP-072 stage 1, checkpoint 0100) · **Date:** 2026-12-11
- **Order:** the roadmap named WP-063 (travel between regions) and WP-072 next. The bible's Act 2 runs across Taipei (the MRT, DJ Lulu's studio, the night market, the hospital, the Nangang lab), and regions become freely travelled only from Act 3, so the Taipei sites come first: WP-072 MRT, WP-073 night market, WP-074 hospital, WP-075 residential, then WP-076 (Act 2 missions, Lulu's studio, the lab). WP-063 comes before Act 3.
- **The station** (`game/world/regions/taipei/mrt/mrt_station.gd`, `MrtStation`): Songshou (松壽), an invented station under Xinyi Road south-west of the tower, where the real metro line runs.
  - **Entrance:** a glass canopy on the south pavement of Xinyi Road at x -185, replacing the decorative entrance that stood there. Its stair runs down northwards through an opening in the pavement (`T101SiteBuilder.ground_holes`; the site builder then leaves out the decorative entrance).
  - **Concourse** (5 m down, under the road): fare gates, ticket machines, the service centre, a kiosk, coin lockers.
  - **Platform level** (12 m down): a stair and a stopped escalator down to an island platform with screen doors (some panels gone), two tracks, and a stalled four-car train on the south track.
  - **Track tunnels:** west (towards Daan, Act 2) and east, both collapsed 40 m and 30 m out. Stage 2 opens the west tunnel.
- **Dark below ground:** the power is off; emergency lights (amber, a few red) and the signs glow.
  - `T101Lighting.underground` (0 street .. 1 below) fades out the sky's ambient light, the haze and the sky's reflections as the player goes down the entrance stair. The station sets it from the player's height.
  - A reflection probe gives the station its own dim ambient light.
  - The station's ceilings are plain concrete: the shared "ceiling" material glows (it stands in for bounce light) and read as sky in the first pictures.
- **Built under its own navigation region:** the navmesh links the pavement at the entrance to the far end of the platform.
  - Its three infected zones (concourse, platform, west tunnel with crawlers) join Xinyi South's population: one budget for the district.
  - Seven loot containers.
  - Markers `MrtConcourse` and `MrtPlatform` for travel later.
- **Act 1's escape** now ends at the station's entrance ("Get Dr. Lin to Songshou MRT station"), and the end card leads down into the dead MRT, where the bible starts Act 2.

### D-111 Songshou stage 2: the west tunnel and the train (WP-072 complete)
- **Status:** ACCEPTED (WP-072 stage 2, checkpoint 0101) · **Date:** 2026-12-11
- **The west tunnel** (`MrtStation._west_tunnel`): the two tubes run on 270 m west of the platform, to x -520.
  - Each tube: a low walkway (0.3 m, a step up) on its outer side, a cable tray and a pipe; rails and sleepers along both tracks. The tracks now run 1.6 m off the platform edges (`RAIL_Z`), as a train must, not down the tubes' middles.
  - Four cross-passages join the tubes. The first is reached from the platform: a staff door in the platform's west end wall and a ramp down to track level. The second opens into the maintenance room.
  - **The maintenance room:** switch cabinets, a workbench with the crew's log (flag `mrt_log_read`; it tells of the power cut, the passengers walking out west and the flood gates dropping), a tool cabinet (new loot table `mrt_maintenance`), a staff locker and a camp bed.
  - A ventilation shaft over the north tube lets a pale light down; an abandoned work cart stands on the north track; rubble and puddles.
  - **The far end:** flood gates across both tubes, shut, with dead control boxes (flag `mrt_gate_seen`). This is the connector for WP-076, which opens the way on to Xinyi Anhe and Daan (marker `MrtWestGate`).
- **The train:** four cars with a driver's cab at each end.
  - The doors on the platform side are stuck open and line up with gaps in the screen doors; the tunnel side is shut.
  - Inside: seats, poles, grab rails, gangways between the cars, dead lights, red emergency lamps.
  - A gap filler along the platform edge covers the gap to the doors.
- **Infected:** three more zones on Xinyi South's budget: the train (2), the maintenance room (1), the deep south tube (3). **Loot:** seven more containers (train bags, the driver's bag, dropped bags in the tunnel, the room's cabinet and locker).
- **Rule found here (navigation clearance):** the game navmesh rounds the agent to 0.25 m voxels. That makes the 0.4 m radius 0.5 m and the 1.8 m height 2.0 m, both measured from a floor that is rounded up.
  - **Height:** openings that agents must pass need tops at least 2.25 m above the floor. A 2.0 m door comes out at 1.75 m and blocks the mesh.
  - **Width:** they need about 1.6 m of clear width.
  - **Over a gap:** a short strip with drops on both sides, such as a sill, is lost to the ledge clearance, so bridge the gap with one long plate. Added to DEVELOPMENT_RULES.md.

### D-112 Linjiang night market, stage 1 (WP-073)
- **Status:** ACCEPTED (WP-073 stage 1, checkpoint 0102) · **Date:** 2026-12-11
- **Where:** the block west of Keelung Road and north of Xinyi Road (x -694..-546, z -40..49), where the real Linjiang Street (Tonghua) night market is, and near where the MRT runs on west past the flood gates (D-111).
  - The market lays its own ground: the site leaves its surface out there (`cap_holes`), the generic city builds nothing there (a reserved rect on Neighbours), and no street trees or lamps stand at the gate or at the lane's mouth (new `T101SiteBuilder.prop_clear`).
- **The street** (`game/world/regions/taipei/market/night_market.gd`, `NightMarket`): 9 m wide and 148 m long, from a red gate arch on Keelung Road to the camp at the west end.
  - Shophouses of three to five storeys on both sides, with qilou arcades, upper-storey windows, grilles and air conditioners. Most shutters are down, a few stuck part-way.
  - Five shops are open, with loot: a pharmacy, a tea shop, a clothes shop, a mini-mart and a noodle shop.
  - A row of stall carts down the middle (food carts, grills, balloon darts, clothes rails, fruit, tea), one knocked over, with gaps to cross. Tarps and red lanterns overhead.
  - Signs: 22 invented shops and notices in Traditional Chinese and English (`market_signage.json`). The sign font's subset now includes their characters (`tools/fonts/make_signage_font.py` reads both files).
- **Behind it:** a side lane south to Xinyi Road (fallen scooters, rubbish), a fenced car park with abandoned cars, and an apartment block east of the lane.
- **The survivors' camp** at the west end, behind a barricade of corrugated sheets and crates with one 1.8 m gap. It holds:
  - the small Fude temple (福德宮; courtyard, hall, altar, the wounded on mats);
  - the clinic (cots, a treatment table, drips: Maya's, WP-076), a kitchen and a store room;
  - a generator, tarps, tables, water barrels and a washing line;
  - string lights and lamps that come on at night (the Taipei lighting's lamp factor). This sets up the bible's "they come at night, when the lights go on".
  - The camp is a safe zone. Its people come with WP-076, which runs the Act 2 missions (D-110).
- **Infected:** six zones on Xinyi South's population (one budget): the street in two parts, the lane (runners), the car park (and a brute), the pharmacy. **Loot:** 18 containers.
- **Navigation:** its own region. The mesh links the gate to the camp (through the gap), the open shops, the temple, the clinic and, by the lane, the car park.
- **Places list:** two new entries in `TaipeiPOIs`, the gate and the camp, for free roam and the `tp` command. Markers `MarketGate`, `MarketCamp`, `MarketClinic`, `MarketTemple`, `MarketLane`.
- **Stage 2:** ambushes (infected bursting out behind shutters as the player passes) and the night raid on the camp (waves when the lights go on), ready for WP-076's defence mission.

### D-113 Night market stage 2: ambushes and the night raid (WP-073 complete)
- **Status:** ACCEPTED (WP-073 stage 2, checkpoint 0103) · **Date:** 2026-12-11
- **Ambushes** (`NightMarket.AMBUSHES`): three shops stand shut, with infected inside: two on the north side (x -633..-624 and -567..-557) and one on the south (x -598..-586), spaced so that one walk past sets off one at a time.
  - **Firing:** walking past a shop's front (within 2.5 m either side) fires it, in story mode only. The shutter flies up with a crash (a noise), and its infected (three; two runners in one) are already roused towards the player.
  - **Saved:** each fires once, saved as a mission flag (`market_ambush_*`). One fired before a load opens quietly, with nobody inside.
  - **The shutters** are their own bodies, outside the navigation region: the navmesh runs on into the shops, so the infected come out when a shutter goes up.
  - Each shop holds a container (21 in the market now).
- **The night raid** (`game/world/regions/taipei/market/market_raid.gd`, `MarketRaid`, the market's `raid`):
  - `start()` turns the camp's lights on (forced, by day too) and sends three waves (4, 5, 6) from the far end of the street and from the lane.
  - **Next wave:** each wave comes 6 s after the last one's infected are all dead or gone. Gone means put back in the pool because the player went far away.
  - **Reporting:** signals `wave_started` and `raid_won`. `breach` holds the most raiders inside the camp's safe zone at once, for the mission to judge. `stop()` ends it early.
  - Afterwards the lights follow the time of day again.
- **Getting them to the camp,** found by tracing the raiders' states:
  - Sent to investigate the gap, walkers shamble at 0.9 m/s: a minute or more per wave.
  - A relayed alert (the same alert another infected's scream passes on) makes them run, but with nothing in sight it fades within about a second. So the camp repeats it every 0.7 s, from the street side of the gap; from inside, the barricade halved its range.
  - A walker's 45 m leash turned them back, since they start 60-70 m out. Raiders get their own copy of the walker settings with no leash, which the pool resets when the body is reused.
  - Result: about 30 m in 10 s, a wave at the gap in about 20 s. Street infected nearby hear the alert too and join in.
- **WP-076** brings the defence mission (Maya: "They come at night, when the lights go on"), the camp's survivors, and Tapioca Vortex after the bad night.

### D-114 Xinyi General Hospital, stage 1 (WP-074)
- **Status:** ACCEPTED (WP-074 stage 1, checkpoint 0104) · **Date:** 2026-12-11
- **Where:** south of Xinyi South, in the big block between Shifu and Songzhi roads (site x -185..-105, z 196..286; the building x -170..-116, z 214..244).
  - This follows the real Taipei Medical University Hospital, south of Xinyi Road, and the story: the prologue's porter ran from here to the FamiWay; Ting's bus goes past it.
  - Its own ground: the site's surface is left out (`cap_holes`) and the generic city leaves the block (a reserved rect).
- **The building** (`game/world/regions/taipei/hospital/xinyi_hospital.gd`, `XinyiHospital`): nine storeys of 3.6 m, a stair core and a dead lift shaft.
  - **Open floors:** 1F and 8F have windows in real openings. The sealed floors show dark glass; their fire doors are jammed (taped, a hint when tried).
  - **Interior walls** meet the facades on the piers between windows.
  - **Outside:** a forecourt with the main entrance and the ER bay under canopies, two ambulances (their kits are loot), police cars and tape, a triage tent, a red cross and the name on the roof.
- **1F:**
  - the lobby and reception;
  - the ER: beds, curtains, and the nurses' station, which holds the pharmacy key (guaranteed);
  - a security office and a utility room;
  - radiology, whose X-ray room is locked from inside with no key: where Jun hides; WP-076 opens it;
  - the pharmacy, locked (key `key_hospital_pharmacy`), with one dose guaranteed in its fridge.
- **8F, the clinical trial ward** (Dr. Lin's line: the records room is next to the nurses' station):
  - three patient rooms (one bed thrown over, straps), the nurses' station, a treatment room and the staff room;
  - the trial lab, with two doses guaranteed in its fridge and a whiteboard ("GROUP 3: DOUBLE DOSE");
  - the records room, where the care-home report lies: evidence 2, which sets the flag `a2_evidence_2`. Its voice lines are WP-076's.
- **Loot and infected:** 21 containers. Six infected zones on Xinyi South's population: the forecourt, the lobby, the ER, the 1F corridor, and the trial ward's rooms and corridor.
- **Signs** (`hospital_signage.json`): the name on the roof, the entrance and ER, the ward's plates, a police notice, a warning painted on the wall, and floor numbers on every landing. The sign font's script now reads every `*signage.json`.
- **Navigation, two findings** (rules added to DEVELOPMENT_RULES.md):
  - **Stacked floors need Layers.** The default watershed partition broke the bake of a stair spiralling through nine floors over one footprint: polygons spanned from 1F to 9F and Godot logged an "already-merged edge" error. The hospital bakes with Layers, as WP-034's apartment stairs had to.
  - **Under-stair spaces.** Open space under a flight that is tall enough near the landing joins the landing, which gives a low walkable pocket under the stair. 1F's is filled (a cupboard).
  - Doorways agents use follow D-111: at least 1.6 m wide and 2.4 m tall. The utility and security doors were first 1.4 m and the mesh did not reach them.
- **Stage 2:** the dangers inside (darkness, trial patients as their own infected look, ward ambushes) and Jun's hooks for WP-076 (alive in the X-ray room, or his badge, by how fast the player comes).

### D-115 Xinyi General, stage 2: the dangers inside and Jun's hooks (WP-074 complete)
- **Status:** ACCEPTED (WP-074 stage 2, checkpoint 0105) · **Date:** 2026-12-11
- **Dark inside:**
  - Inside the building the sky's light dims, as underground in the MRT but less. `T101Lighting.indoor_dim` is set by the hospital: 0.45 on 1F and the sealed floors' landings, 0.75 on the trial ward. The stronger of it and `underground` applies.
  - The trial ward's windows have their blinds mostly down. Its red emergency lights flicker, sometimes going out.
- **Trial patients** (`game/characters/infected/variants/patient.tres`, the trial ward's two zones):
  - Pale, tinted. They see as well in the dark (`dark_visibility` 1.0) and hear more (1.4). 110 health.
  - **PB-7 regrowth:** a new `InfectedSettings` group with `regen_per_sec` and `regen_delay`, and `Infected._regrow`. Once nothing has hurt one for 4 s it heals 8 health a second. So a fight left half-done is lost, and the bible's "wound closing within hours" becomes a mechanic. Other variants keep 0.
- **Two ambushes** (`XinyiHospital.AMBUSHES`): the 8F treatment room (three trial patients) and the 1F utility room (two).
  - **Firing:** a shut, locked door ("Something moves on the other side") bursts open as the player passes along the corridor in story mode, and its infected are roused towards the player.
  - **Once each:** a flag (`hospital_ambush_*`); one fired before a load opens quietly, empty.
  - **Navigation:** the doors stand outside the navigation region, so the mesh runs on through the doorway (as the market's shutters, D-113).
- **Jun's hooks** (WP-076 chooses, by how fast the player comes, the bible's Act 2 beat 3):
  - `place_jun(true)`: Jun alive (a protected story NPC, voice `jun`) in the X-ray room, whose lead door stays locked until `open_xray()`.
  - `place_jun(false)`: the room open and empty; his staff badge lies on the floor (`jun_badge`, a quest item; new icon `staff_badge.png`). "Auntie. I'm sorry. It's his badge."
  - The badge gives Jun's given name only (阿俊): the bible has no family name for Ah-Hui's family.
- **WP-076** brings the scene itself: Ah-Hui, the lines (`a2_hospital`), the timing, and evidence 2's lines.

### D-116 The Anhe lanes, stage 1 (WP-075)
- **Status:** ACCEPTED (WP-075 stage 1, checkpoint 0106) · **Date:** 2026-12-12
- **Where:** the bible's residential Taipei is placed in the Anhe lanes (安和巷弄) of Daan: west of Keelung Road, south of Xinyi Road, beside Xinyi Anhe station, south of the night market. `AnheLanes.AREA` x -694..-546, z 101..211, on its own ground (cap holes, a reserved rect, no street trees or lamps at the mouths).
- **The layout:**
  - Lane 78 (安和路一段 78 巷) runs west from Keelung Road; alleys 3 and 7 cross it, north to Xinyi Road and south.
  - Four rows of 4-7 storey walk-ups (33 plots): tiled and plastered fronts, iron window cages (some with plants or laundry), air conditioners, a water tank on every roof, tin sheds on some.
  - Ground floors: four open shops with loot (the breakfast shop and the grocery on Xinyi Road, the laundromat and the hardware store on the lane); the rest shuttered, or a walk-up's iron gate and mailboxes.
  - The pocket park: a banyan, an Earth God shrine (福德正神), benches.
  - Xinyi Anhe station's exit 2 on the corner, its shutter down (WP-076 brings the player up through it), a YouBike rack.
  - The garage site behind hoarding, its gate shut (stage 2 builds the garage).
  - Scooters parked along the fronts, kept clear of shop doors and gates; cars, mirrors, lamp posts, pots.
- **The Xinyi Road row stands 4 m back** from the district's edge: at 2 m, the parked scooters left no way through to two shops and the station plaza.
- **Loot and infected:** 16 containers; six zones on Xinyi South's population (lane, alley runners, park, the Xinyi Road front, the laundromat).
- **Navigation** bakes with Layers partitioning, ready for stage 2's garage ramps.
- **Stage 2:** the multi-level parking garage on the hoarded site, and one walk-up's stair to its roof.

### D-117 The Anhe lanes, stage 2: the garage and the walk-up (WP-075 complete)
- **Status:** ACCEPTED (WP-075 stage 2, checkpoint 0107) · **Date:** 2026-12-12
- **The garage** (安和立體停車場, `AnheLanes.GARAGE`, x -691..-653, z 159..208) replaces the hoarding:
  - Four decks 3 m apart: the ground, 2F, 3F and the open roof.
  - **Ramps** alternate sides: west from the ground to 2F, east to 3F, west to the roof. Each rises through a hole in the deck above, railed along its open side and at its low end. A kerb wall runs up each ramp's open side.
  - Under each ramp the space is filled in steps, so no low walkable pocket is left under a sloping slab (D-114).
  - **Walls:** full on the west and south; parapets and columns on the lane and park sides. The ground floor has the car entrance, a door for people, a height bar, and a broken barrier arm.
  - **Inside:** the attendant's booth with its drawer, and two rows of cars down the middle of each deck (75 in all; some boots searchable).
  - **The camp on 3F:** mattresses, a tent, a stove and pallets knocked over. Painted on the wall: "THIS FLOOR IS TAKEN. STAY DOWN" (這層有人 別上來). Its three people are infected now and do not come back (zone `anhe_garage_camp`).
  - Zones on every deck: runners on the roof.
- **Lane 78 No. 9** (78 巷 9 號, the plot x -626..-613 on the park's corner), a four-storey walk-up you can climb:
  - Its iron gate stands open. The stair goes up through the middle: 2 m flights either side of a wall, landings front and back, the hospital core's layout (D-114). The space under the ground floor's second flight is filled.
  - Plaster lines the stairwell. There is a barred window on the lane at each landing.
  - The flats' doors on every landing are locked (shoes and mats outside; a shoe cabinet to search on 2F).
  - **On the roof:** a hut over the stair, parapets on the lane and park sides, a tin-roofed shelter with loot, plants, laundry and the water tank. One infected waits there.
- **Navigation:** the Layers bake covers both, from Keelung Road to every deck, the camp, the booth, every landing and both roofs (`test_eft_anhe_garage`).
- **Zones** take an optional floor height (`SPAWN_ZONES` entry 6).
- **For WP-076 (proposal, the user's call):** the bible puts DJ Lulu's studio in Daan; this walk-up, a short way from Xinyi Anhe station's exit, could be it.

### D-118 Act 2 in six stages; stage 1, through the tunnels (WP-076)
- **Status:** ACCEPTED (WP-076 stage 1, checkpoint 0108) · **Date:** 2026-12-12
- **The plan** (bible section 7, Act 2), run by `Act2Director` from mission flags as Act 1 is:
  1. Through the tunnels (0108).
  2. Lulu's studio.
  3. The night market (Maya, the defence, Tapioca Vortex).
  4. Xinyi General (Jun, evidence 2).
  5. The Nangang lab (evidence 3, PB-7C, Victor's recording).
  6. Dr. Lin's fate and the end of Act 2.
- **Lulu's studio** goes on the top floor of Lane 78 No. 9, the walk-up WP-075 made climbable (D-117's proposal). The user did not answer when asked and said "next", so this is the working choice. Stage 2 can move it if the user wants it elsewhere.
- **Stage 5 needs human enemies:** the bible's Penglai Security guards the lab, and the game has none yet. To be decided before that stage.
- **Stage 1:**
  - **Act 2 starts** when Act 1's end card is over. Dr. Lin stays with Zhen: Act 1's director no longer puts her back in the flat, and Act 2's follows the player with her. She catches up if left 30 m behind.
  - **Lulu on the radio** (a2_tunnel.01): she is in Daan, Anhe Road, lane 78. Mission `a2_daan`, "Through the Tunnels":
    1. Find the crank handle (`mrt_winch_handle`, guaranteed in the maintenance cabinet).
    2. Wind the gates up.
    3. Find a way up into Daan.
    4. Reach No. 9.
  - **The flood gates** are now bodies outside the navigation region, so the mesh runs under them. A hand winch on the south tube's wall lifts both over 14 s while the player stays at it. It is loud: a noise every 1.5 s. At 30 % three infected shut in beyond come under them (once, flag `mrt_gate_beyond`). Flags: `mrt_winch_seen`, `mrt_gate_cranking`, `mrt_gate_open` (a load puts the gates up).
  - **Beyond the gates:** the tubes run on 42 m to a roof fall (`FALL_X`). An emergency door in the south tube leads by a corridor under the road to the escape stair. Its four storeys of 2 m flights are the hospital core's layout, and it climbs to the pavement inside Xinyi Anhe's exit 2. The MRT now bakes with Layers partitioning.
  - **Exit 2:**
    - The enclosure now stands over the stair, and the lanes' paving is open over it. Its shutter is a body outside the navigation region.
    - A chain inside lifts the shutter (flag `anhe_exit_open`). From the street it does not open.
    - A `NavigationLink3D`, enabled with the shutter, joins the stair's mesh to the lanes'. The two regions' edges do not meet there. In Godot 4.2 a link must be in the tree before it is disabled, or it never joins the map.
  - **Lines:** nine new lines (`a2_tunnel`, voiced; pronunciation "Anhe" added). A flag per line said (`a2_said_*`), so a load does not repeat them.
  - **At No. 9** the mission completes (flag `a2_daan_done`), and Dr. Lin waits in the hall.
  - **Act 1's end card** now reads "Down into the dead MRT. Act 2: the search for safety."

### D-119 Act 2, stage 2: DJ Lulu's studio (WP-076)
- **Status:** ACCEPTED (WP-076 stage 2, checkpoint 0109) · **Date:** 2026-12-12
- **Where:** the top-floor flat of Lane 78 No. 9, east of the stair (`AnheLanes.STUDIO`, D-118's working choice; the user can still move it).
- **The room:**
  - Its door off the top landing stands open; the other flats stay locked.
  - Two glazed windows on the lane, lit at night: lamps fed by the generator.
  - The broadcast desk: console, two turntables, the microphone, speakers, a screen; egg-crate foam behind it.
  - The transmitter rack, records floor to ceiling on the back wall, a sofa, Dr. Lin's camp bed, a rug.
  - Cables from the door to the desk ("mind the cables"), the ON AIR plate and the Midnight Taipei poster (signs).
  - **The cat:** orange, curled on the sofa's arm, its tail flicking. Petting it gets a hint in three moods (flag `a2_cat_petted`).
- **On the roof:** the generator, fuel cans, and the cable down the facade to the window; the aerial, an 8 m mast with stays and a red lamp.
- **The story** (`Act2Director`, mission `a2_studio`, "Midnight Taipei"):
  - Lulu stands at her desk from the start of Act 2. She uses the woman's model (`survivor_b`, tinted); the first pictures showed her on a man's.
  - Dr. Lin follows Zhen up. If she fell behind, she comes in just behind him.
  - The meeting: a2_studio.01-07.
  - Dr. Lin asks to stay and Lulu agrees (new lines .10-.11). Dr. Lin goes to her camp bed.
  - Lulu passes on a nurse's calls from the Linjiang night market (new lines .08-.09; flag `a2_market_lead`).
  - Flags `a2_studio_met`, `a2_studio_done`. On a load, Lulu is at the desk and Dr. Lin at the studio.
- **Lines:** four new voiced lines; the pronunciation of "Linjiang" added.
- **Next, stage 3:** the night market, from `a2_market_lead`.

### D-120 Act 2, stage 3: the night market (WP-076)
- **Status:** ACCEPTED (WP-076 stage 3, checkpoint 0110) · **Date:** 2026-12-12
- **Mission `a2_market`, "Under the Tarps"** (from Lulu's lead, `a2_market_lead`):
  1. **The camp** (area `a2_camp`).
  2. **Maya:** she is in the clinic by the treatment table, nursing a wounded man. Her lines a2_market.01-.06 set flag `a2_maya_met`. She uses the third survivor model (`survivor_c`), tinted warm.
  3. **Nightfall:** if it is still day, the screen fades and the time skips to 19:30 ("Night falls over Linjiang Street": they come when the lights go on).
  4. **Ah-Hui and the raid:**
     - Ah-Hui has come over with supplies after Lulu's call. Her node, owned by Act1Director, is moved to the camp kitchen, and she shakes milk tea (.09-.10).
     - The raid starts (`MarketRaid`, D-113), and the pearls spin (.11): **Tapioca Vortex** is unlocked, as the bible ties it to Ah-Hui's milk tea and a bad night at the market.
     - Hold the barricade until the raid is won (flag `a2_raid_won`).
  5. **Maya joins** (.07-.08, flag `a2_maya_joined`). Flag `a2_market_done`.
- **Afterwards:** Maya lives in the safehouse flat in Xinyi South (companion roles come with WP-054), and Ah-Hui is back there. A load places them there.
- **A load mid-raid** brings the night back and restarts the raid. Lines are said once (flags).
- **The camp kitchen** got a light (it was dark at night, with Ah-Hui in it).
- **Next, stage 4:** Xinyi General, with Jun and evidence 2.

### D-121 Human enemies: Penglai Security (WP-144, stage 1)
- **Status:** ACCEPTED (checkpoint 0111) · **Date:** 2026-12-12
- **The user's choices at 0111:**
  - Lulu's studio stays in No. 9.
  - The lab gets human enemies, as a package of their own (WP-144), built together with WP-076 stage 4 as it was not too big.
- **The guard** (`game/characters/penglai/`):
  - `PenglaiGuard`, an AIAgent and not an Infected: the population and kill-infected objectives do not count it. Registry category `penglai`, group `penglai_guard`.
  - The guard model: the character pack's fourth figure (`character.penglai_guard`, tinted blue-grey), with its rifle shown and the gun clips (idle, walk and run with the gun).
  - Senses: the infected's `Perception` with its own settings (`guard_senses.tres`: 34 m sight, 120° field, quicker awareness).
  - **Post or patrol.** It goes to look at a noise. Alarms and music (the garbage truck, store alarms) are background: it ignores them. Back at its post it turns to face the way it watches.
  - **Combat:**
    - It reacts after 0.7 s, then fires bursts of 3 (0.14 s apart, about 1.3 s between bursts), but only with a clear line of sight.
    - Hit chance is 0.72, less 0.01 a metre, less 0.15 for a running target, less up to 0.12 in the dark (0.08-0.9). A hit does 8 bullet damage.
    - Each shot shows a tracer streak and a muzzle flash, makes a sound, and is a GUNSHOT noise, so the infected come to a firefight.
    - The first to see the player radios the others within 30 m.
  - **Losing the player:** it pushes to the last known position, then searches, then goes back to its post.
  - **Damage:** hit zones as the infected's (head x2, x3 for bullets; limbs x0.6). Any hit alerts it.
  - **Death:** it stops, its collision goes off, and it drops 9 mm rounds (and a bandage half the time).
  - **Free roam:** a guard never fights.
- **Found by the stress run:**
  - The agent scene's generic Idle-Wander state machine walked guards off their posts: guards switch it off and run their own modes.
  - A guard that sees the player but has no clear shot for 2 s moves towards them for one.
- **The shot's sound** is synthesised (`tools/audio/make_gunshot.py`): original, no third-party audio.
- **Stage 2, with the Nangang lab (WP-076 stage 5):** guards and infected aware of each other; cover; killed guards saved; the lab's placements; Commander Ko.

### D-122 Act 2, stage 4: Xinyi General (WP-076)
- **Status:** ACCEPTED (checkpoint 0111) · **Date:** 2026-12-12
- **Mission `a2_hospital`, "Where It Began",** after the night market:
  1. **The entrance:** Ah-Hui has gone ahead and waits there (.01-.03, Dr. Lin by phone). Then she follows Zhen.
  2. **Jun:** the game hours since the mission began are counted (flag `a2_hosp_hours`; a sleep or a time skip counts in full).
     - In radiology within `JUN_HOURS` (10), Jun is alive behind the locked X-ray room. At its door: "Ma? Ma, is that you?" The door opens and they are reunited (.04-.06).
     - Later than that, the room is open and empty, and his badge lies on the floor. Picking it up: "Auntie. I'm sorry. It's his badge." (.07-.08).
     - Flags `a2_jun_alive` / `a2_jun_gone`, then `a2_jun_found`. Ah-Hui (and Jun) wait in the X-ray room.
  3. **Evidence 2** on 8F (.09-.11, Dr. Lin by phone).
  4. **Penglai's team:** Penglai Security has come for the records. Three guards on 1F (WP-144), one patrolling. Get out of the building (flag `a2_hospital_out`).
- **Afterwards:** flag `a2_hospital_done`. Ah-Hui, and Jun if alive, go home to the safehouse flat, and a load keeps them there.
- **Jun** now uses the man's model (he was on the woman's).
- **Next:** stage 5, the Nangang lab, with WP-144 stage 2.

### D-123 Moving the project to a new conversation
- **Status:** ACCEPTED (checkpoint 0111) · **Date:** 2026-12-12
- **The user asked that the ZIP hold everything needed to continue in another conversation.**
- **Tools that had lived only in a session's /tmp now travel with the project:**
  - the work package generator (`tools/wpgen/`);
  - the test helpers (`tools/qa/run_some.sh`, `tools/qa/qa_full.sh`, using `$GODOT` or `godot`);
  - the sign font's source (`tools/fonts/source/NotoSansTC-Bold.otf`, OFL, about 6 MB).
- **`documentation/development/NEW_SESSION_SETUP.md`** covers what the ZIP holds and what it does not (git history, Godot's cache, the voice models), the setup, the commands, and the way of working.
- **The handover's start-up instructions and copyable prompt** are brought up to date.

### D-124 Act 2, stage 5a: the Nangang lab's site (WP-076)
- **Status:** ACCEPTED (checkpoint 0112) · **Date:** 2026-12-12
- **Where:** the real Nangang is about 6 km east of Taipei 101, beyond the modelled area. The lab stands on the region's east edge instead: the block east of Songren Road between Songshou and Xinyi Roads (x 329..479, z -111..55), reserved from generic buildings. The story calls it Nangang; the map is compressed, as it already is for the Anhe lanes.
- **The compound (x 345..475, z -95..40):** a 2.8 m wall with razor wire. Three ways in:
  - the main gate on Songren Road (gatehouse, barrier up, the Penglai sign outside);
  - the dock gate on Xinyi Road;
  - a breach in the north wall where a truck went through.
- **The lab building:** two storeys of 4.5 m.
  - Ground floor: lobby with the security desk and the stair; Lab A and Lab B; the containment room (three trial subjects behind glass, never respawned); the cold room; the packing room, with two roll-up doors to the loading apron.
  - Upper floor: records (the trial schedule, evidence 3), the server room, Victor Tsai's office (his laptop; a window onto the hall), the meeting room, the open office.
  - The bioreactor hall, double height: three tanks making PB-7C and their panel.
- **The yard:** two box trucks backed up to the dock under a canopy, shipping containers, parked cars, floodlights that work (Penglai has power).
- **Props for the story (stage 5b):** the trial schedule (`a2_evidence_3`), the laptop (`a2_victor_seen`), the bioreactor panel (`a2_pb7c_seen`).
- **15 containers, two infected zones:** containment, and Songren Road's pavement.
- **Navigation** bakes with Layers (two storeys, the stair). A collision-only forecourt floor (no mesh) carries it out to the roads' edges. Without it, the street's infected and the player's paths could not reach the gates, because the baker reads only colliders under its own node.
- **Next:** stage 5b, the story at the lab (mission `a2_lab`).

### D-125 Penglai Security, stage 2: guards, infected and the player's ground (WP-144)
- **Status:** ACCEPTED (checkpoint 0112) · **Date:** 2026-12-12
- **Guards and infected fight each other:**
  - The infected's perception targets survivors and Penglai's guards. An infected's blows land on a guard.
  - A guard shoots an infected it sees within 20 m. It stays on the player unless an infected comes within 8 m, and goes back to the player when the infected is dead.
- **Falling back:** a guard hurt below half health backs off 6 m from its attacker, holding fire for 4 game seconds (at most every 8 s).
- **Saved kills:** each placed guard has a save id. When it dies, flag `penglai_dead_<id>` is set, and the site does not place it again.
- **Territory:**
  - A guard fights the player only on the ground it guards, so the gate guards do not shoot a player walking along Songren Road (even in Act 1). A player seen outside it is watched.
  - Once the player comes in, or hurts a guard, the guard fights.
  - The lab's guards have the compound, grown 1 m.
- **Eight guards at the lab:** two at the main gate, two patrolling the yard, two at the dock, one in the lobby, one patrolling upstairs.
- **Commander Ko** is a voice on the radio (`a2_lab_ko`), not a guard: he is part of stage 5b's story.
- **Still open, for the user:** in the bible, Penglai wants Zhen alive (Victor needs his blood). For now the guards shoot to kill.

### D-126 Act 2, stage 5b: the story at the lab (WP-076)
- **Status:** ACCEPTED (checkpoint 0113) · **Date:** 2026-12-12
- **Mission `a2_lab`, "The Last Truck",** after Xinyi General.
  1. **Lulu's news:** back at the studio, Lulu tells Zhen that Penglai is emptying the lab for the port. Dr. Lin names Commander Ko (`a2_lab_lead.01-05`). Flag `a2_lab_lead`.
  2. **The approach:** within 35 m of the compound, Zhen says "Guards on every door" (`a2_lab.01`), and Ko comes on the guards' radio (`a2_lab_ko.01-03`). The guards only watch the road (D-125). Inside the walls: flag `a2_lab_in`.
  3. **The three finds, in any order.** The objectives stay in order on the HUD; one already found ticks when it comes up.
     - The trial schedule (evidence 3): `.02`, then Ko's "a clerk with a folder changes nothing" (`a2_lab_ko.04`).
     - Victor Tsai's laptop: his recorded message, spoken from the laptop (`.03-.05`).
     - The bioreactor panel: Dr. Lin by phone; the cure needs Zhen's blood (`.06-.08`).
     - Each group of lines plays once (flags `a2_lab_said_*`), so a load does not repeat them.
  4. **The escape:** with all three found, Ko sends all teams (`a2_lab_ko.05`). Every guard still standing is alerted and provoked, so it follows Zhen past its ground. Out of the compound: flag `a2_lab_out`; then `a2_lab_done`.
- **Fix (found in the picture check): `StoryKit.face`.**
  - It turned the body with +z to the target. But an agent looks along its model's -z and turns the model as it walks. So since Act 1, story characters set to face someone faced away, or in any direction once they had walked.
  - It now turns the facing node along -z. The facings written in Act 1, the prologue and Act 2 now point the way they were meant to.
- **Penglai's orders on Zhen:** still shoot to kill. The user has not yet answered whether they should take him alive.
- **Next:** stage 6, Dr. Lin's fate and the end of Act 2.

### D-127 Act 2, stage 6: Dr. Lin's fate and the end of Act 2 (WP-076 complete)
- **Status:** ACCEPTED (checkpoint 0114) · **Date:** 2026-12-12
- **Mission `a2_lin`, "Commander Ko's Offer",** after the lab.
- **The call:** at the studio, Ko is on the emergency band: Dr. Lin for the safehouse. She tells Zhen to do it (`a2_lin_lead`, `a2_lin_choice.01-03`).
- **The choice** is on screen in the dialogue box, with Zhen's three answers. Closing the box only puts it off: Ko asks again.
  - **Protect** (`a2_lin_protect`):
    - Ko: "then we come for her, and for you". Dr. Lin follows Zhen home.
    - Three of Penglai's guards wait in Lane A: provoked, no territory, save ids `a2/squad_*`.
    - At home, Maya: "If you'd given her up, I would have walked to Keelung alone." Dr. Lin then lives in the flat.
  - **Witness** (`a2_lin_witness`): Lulu will call her contact in the coast guard at Keelung. Dr. Lin lists the evidence and stays at the studio.
  - **Give up** (`a2_lin_given`):
    - Ko names the pickup.
    - A card shows dawn at the MRT exit: she gets into an unmarked van.
    - At home, Ah-Hui: "That woman saved your life."
- **The end of the act:** at night (a skip to 23:00 if it is still day), Lulu's broadcast says the bridges close and the last ships leave Keelung in about two weeks. Zhen: "We cross tonight." Then "End of Act 2", flag `a2_done`, and the squad is cleared. The game carries on in Taipei until WP-063 travel takes Zhen across the river.
- **Left for later:**
  - Uncle Kao's line (`a2_bridges.04`) needs a way to persuade him (WP-054).
  - The fate flags are for Acts 3 and 4 to read.
- **Fix (picture check):** the dialogue box covered the vitals and the hotbar, which showed through its choices. It is now at 47-75% of the screen's height.

### D-128 Travel between regions (WP-063)
- **Status:** ACCEPTED (checkpoint 0115) · **Date:** 2026-12-13
- **Exits:** a box on a road. Walking or driving in offers the journey in the dialogue box: where, how long on foot and by car, how risky, and a warning at night. "Not yet" stays, and the offer comes again only after leaving the box.
- **Refusals** (a hint): the road's region does not exist yet; the story has not opened it; it needs a vehicle and the player is on foot.
- **The journey:**
  - fade out;
  - roll the risk: the exit's risk, x1.5 at night, x0.5 by car;
  - infected on the road: on foot, 10-25 damage, never below 10 health; by car, none;
  - or a detour: one more hour;
  - TimeSkip by the hours (the needs go down with it), a card, then travel.
  - The car stays where it was (WP-065). *Superseded at 0146 by D-159: the car goes too.*
- **The clock carries over.** Each region's scene saves its own time of day, so RegionManager now records the clock when leaving and sets it in the new region once it has loaded.
- **Taipei's roads out:**
  - west on Xinyi Road to the Fuhe Bridge and Yonghe (New Taipei), open after Act 2 (`a2_done`), 1.5 h on foot or 30 min by car;
  - east to Freeway 3 and Keelung: needs a vehicle, Act 4 (`a3_done`), closed until Keelung exists.
  - The signs are green gantries over the road.
- **New Taipei landing:** Yonghe at the foot of the Fuhe Bridge.
  - Yonghe Road with apartment blocks and shops, the riverside strip, the ramp and deck, the exit back.
  - Infected on the road; arrival connector `FuheBridgeEnd`.
  - It tells the player Act 3 is not built yet. WP-077 builds New Taipei out from here and keeps the connector.
- **Test harness:** the load test gives each parallel lane its own `user://`. The instances had shared the save slots, including the temp slot a scene transition writes and reads back.

### D-129 New Taipei, stage 1: Yonghe town and the Fu'an Temple quarter (WP-077)
- **Status:** ACCEPTED (checkpoint 0116) · **Date:** 2026-12-13
- **WP-077 in three stages** (an EPIC):
  1. Yonghe town and the temple quarter (0116, this decision).
  2. The Zhonghe industrial area to the west: warehouses, a fuel depot, a truck yard and a garage with engine parts. These hold the fuel, parts and vehicle chains of Act 3 (`a3_industrial`, WP-079, WP-088).
  3. To the south: a clinic and a school, the hillside settlement on Honglu Mountain (烘爐地) and the road tunnel.
  - Tamsui and the north coast (Captain Chen, `a3_tamsui`) and the expressway to Keelung (`a3_road`) are far from Yonghe. They come with WP-079, which decides whether each is a site in this scene or a region of its own.
- **Where:** west of the landing, x -296..-142, z -72..88.
  - The map is compressed, as in Taipei.
  - Yonghe Road and Zhulin Road are real Yonghe roads. The temple, the shops and every name on them are invented.
- **Built in the landing's scene:**
  - `YongheTown` is a child of `NewTaipeiLanding`. Its collision goes under the landing's navigation region, so one bake covers both (`NAV_BOUNDS`).
  - Two regions side by side would leave a gap of two agent radii at their seam, and the meshes would not join.
  - The scene keeps its name and the arrival connector `FuheBridgeEnd`.
- **Yonghe town:**
  - Yonghe Road west to a crossroads with Zhulin Road.
  - 32 walk-ups in five rows, with window cages, water tanks and scooters.
  - Seven open shops with loot: a breakfast shop and a pharmacy (an infected inside); a 柑仔店 grocery; an incense and joss-paper shop; a hardware store; a fireworks shop; a produce shop in the market lane.
  - A parking lot off Zhulin Road, cars on the roads, lamp posts.
- **The Fu'an Temple (福安宮) quarter**, the Temple Watch's ground (WP-078):
  - A paifang over the temple lane off Zhulin Road.
  - The Watch's barricade across the lane: sandbags, sheets, scooters and the banner 福安宮守望隊. In Taiwan a neighbourhood watch is a 守望相助隊.
  - The gate is a 2.4 m gap, the only way in.
  - The plaza:
    - the great censer and two offering tables;
    - the joss-paper furnace;
    - a banyan;
    - three lantern strings;
    - two fireworks hives (炮城) on carts, for Beehive Blast;
    - the Watch's camp (tarp, cots, stove, water).
  - The opera stage facing the temple, with seven steps up.
  - The main hall on a stone platform (three steps):
    - a porch of six columns, the middle two stone with dragons; the open main door; door gods' panels on the side doors;
    - inside, the shrine with three gods, the altar with oil lamps, the offering table, cushions and lanterns;
    - a steep glazed roof with swallowtail ridge ends, a pearl and two dragons.
  - Two wings and the back wall.
  - The market lane inside, closed at Yonghe Road by a barricade (閒人勿進).
- **The walls:** `YongheTown.inside_walls()` covers the plaza, the hall, the market lane and the lane inside the gate. No infected zone is inside them.
- **Infected:** six zones outside the walls: Yonghe Road west (4), Zhulin Road north and south (3 each), the parking lot (3), the temple gate (2 runners), the pharmacy (1).
- **Loot:** 21 containers, ids `yonghe/*`.
- **Points of interest:** `YongheTown.POIS` (9), for WP-064's map and free-roam teleports.
- **Closed ends:**
  - Yonghe Road west: a bus on its side and a hoarding; the sign points to the Zhonghe industrial area (stage 2).
  - Zhulin Road north and south: jams and hoardings; the south sign points to Honglu Mountain (stage 3).
  - The landing's open north and south edges get hoardings at z ±70.2.
- **The arrival hint** now names Zhulin Road and the Fu'an Temple instead of "Act 3 is not built yet".
- **Picture check:**
  - The hall faces -z, away from the sun all day. From the plaza its 19° roof was seen edge-on, a black band.
  - The hall is now 7 m high, with a 29° roof and a 3.8 m door. Lanterns hang on the porch, with warm lights at the porch and inside, and candles on the altar.
  - A 6 m strip of pavement crossed Yonghe Road between the crossroads and the landing's road; it is now asphalt.
- **Not done:** the Temple Watch's people and story (WP-078). The river bed beyond the bank railing is still open at the landing's ends (WP-063, recorded in WP-077's risks).

### D-130 New Taipei, stage 2: the Zhonghe industrial park (WP-077)
- **Status:** ACCEPTED (checkpoint 0117) · **Date:** 2026-12-13
- **Where:** west of Yonghe town, x -476..-296, z -72..88, along Jian 1st Road (建一路), which carries Yonghe Road's line on.
  - The real Zhonghe industrial area is south-west of Yonghe; the map is compressed.
  - Every company name is invented.
- **Yonghe Road opens west:**
  - the hoarding is gone;
  - the bus on its side lies on the north pavement;
  - a pole sign reads 往 中和工業區.
- **Built like the town:** `ZhongheIndustrial` is a child of `NewTaipeiLanding`. Its collision is under the landing's navigation region; `NAV_BOUNDS` grows to x -478..112.
- **North of the road:**
  - **Warehouse A** (永豐物流), open:
    - a 4.5 m roll-up door and a side door;
    - four rows of pallet racks (the bottom level solid);
    - a forklift in the main aisle, the office (low walls with glass, an open doorway), a workbench, oil drums;
    - skylights that cast no shadow, so daylight reaches the floor, and two fill lights.
  - **Warehouse B**, shut, a box truck backed up to its dock.
  - **The container yard**: about 50 shipping containers, some two high.
  - **Ta-Fa Auto Repair** (大發汽車修理廠): three bays (a car on a lift, an engine on a stand under a hoist, oil drums and tyres), tool cabinets and parts shelves.
  - Workshops (shut) and a scrap yard behind.
- **South of the road**, chain-link along the road with open gates, and fences between the lots:
  - **The diesel depot**:
    - two tanks inside a bund wall, its way in a 3 m gap;
    - the pump canopy with two pumps;
    - the pump house, whose locker always holds a fuel can.
  - **The truck yard**: six box trucks in two rows, two tractors with trailers, a container stack, a 20-foot container open with a bag inside, pallets, drums, the gatehouse.
  - **Hsin-Yi Precision Metal**'s factory, shut, with a sawtooth roof.
- **The edges:** the flood wall at the Tucheng end (往 土城 道路封閉) with a jam before it, and the north and south walls.
- **Story points for WP-079** (`STORY_POINTS`): the forklift, the diesel pump, a truck in the yard, the engine on its stand.
  - Each is on clear ground and reachable.
  - The quest items (diesel, the fuel pump, parts) and the `a3_industrial` lines are WP-079's, not this stage's.
- **Loot:** 16 containers, ids `zhonghe/*`. Two new tables from existing items:
  - `industrial`: tape, rags, batteries, wood, a crowbar, a pipe, butane, a little fuel;
  - `garage`: fuel, tape, batteries, rags, a crowbar, a pipe, a steering-wheel lock, rarely a nail gun.
- **Infected:** six zones (19):
  - the road (4);
  - warehouse A's main aisle (4);
  - the truck yard (4);
  - the depot's forecourt (2 brutes);
  - the garage (2);
  - the lane behind the warehouses (3 runners).
- **Points of interest:** `ZhongheIndustrial.POIS` (8).
- **Picture check:**
  - the office's glass band ran across its doorway (the walls rebuilt);
  - the truck yard was too sparse (a second row of trucks, another tractor and trailer, pallets, drums);
  - containers were ribbed on one side only.
- **Next:** stage 3, the south (past Zhulin Road's closed south end): a clinic, a school, the hillside settlement on Honglu Mountain, the road tunnel.

### D-131 New Taipei, stage 3: the south, and WP-077 complete
- **Status:** ACCEPTED (checkpoint 0118) · **Date:** 2026-12-13
- **Where:** south of Yonghe town, x -296..-60, z -216..-72, along Zhulin Road.
  - Zhulin Road's south end is open: the hoarding is gone, the jammed cars stay, and a pole sign reads 往 烘爐地.
  - Honglu Mountain (烘爐地), Nanshan Road (南山路) and the Nanshan Fude Temple (南山福德宮) with its giant Earth God are real places in Zhonghe, here compressed and built in blockout.
  - The school, the hospital and the tunnel's names are invented.
- **Built like the town and the industrial park:** `ZhongheSouth` is a child of the landing, its collision under the landing's navigation.
  - `NAV_BOUNDS` is now x -478..112, z -218..90, y -4..24.
  - Loading New Taipei and baking all of it takes 3.4 s headless.
- **Zhu-an Elementary School (竹安國小)**, west of the road:
  - the fence and gate on Zhulin Road;
  - two wings of three storeys with open corridors (slabs, columns, railings);
  - classroom A open (blackboard, the teacher's desk, 20 desks with chairs) and the nurse's room open (cot, medicine cabinet);
  - the platform (司令台) and the flagpole; the running track with its infield; a basketball court.
  - The gym is the district's evacuation shelter (避難收容處所), fallen:
    - 12 cots, Red Cross crates, the kitchen, the registration table, a whiteboard of names;
    - one door barricaded with tables;
    - 4 infected inside.
- **An-he Hospital (安和醫院)**, east of the road:
  - the lot's wall and driveway, the emergency canopy (急診), two ambulances, a triage tent, the car park;
  - inside, the emergency hall: reception, waiting benches, four beds behind curtains, red emergency lighting, and the pharmacy room;
  - 4 `patient` infected inside, 2 in the forecourt.
- **Honglu Mountain:**
  - Nanshan Road at the foot; three terraces at 4, 8 and 12 m behind retaining walls (moss, weep holes).
  - Five flights of 0.2 m steps join them; railings run along the edges, with gaps at the stairs' heads.
  - **The hillside settlement on terraces 1 and 2:** 20 houses, shacks and gardens.
    - The houses are all single-storey (平房), so their roofs stay below the next terrace's edge and the lanes and the lookout see over them. The picture check found two-storey houses walling off the lookout.
    - Three houses are open, with loot.
    - A lantern string runs along the lower lane.
  - **The summit:** the Fude Temple (an altar and a small Earth God, an offering drawer); the giant Earth God (seated, red robe, gold face, white beard, winged black hat, a gold ingot) with an incense burner; the lookout pavilion.
  - The hill's mass east of the terraces stands 16 m high, with trees.
- **The Honglu tunnel (烘爐地隧道):** Zhulin Road runs into the hill.
  - 49 m in, it ends at a burned bus and a collapse.
  - Inside: tiled walls, green exit signs, two working ceiling lights, red emergency light, cars (two boots), the emergency phone and the maintenance cabinet.
  - 4 crawlers.
- **The walls:** west, south, and the hospital lot's east wall carried on to the landing's south hoarding, so the strip behind it no longer leads to the river bank.
- **Totals:** 20 loot containers (`zhonghe_s/*`); 8 infected zones (23), each zone at its terrace's height; 10 points of interest; 12 signs. `ZhongheSouth.level_at()` gives the terrace height at a point.
- **Fixed in earlier stages:**
  - the opera stage's steps in Yonghe are now one slice per step (overlapping boxes shared faces, against the 5 mm rule);
  - the industrial warehouses' gables now have an inner face (`MeshKit.face` is one-sided, so they were see-through from inside);
  - the town's south sign moved to a pole.
- **Picture check:**
  - the gym's roof slopes ran the wrong way and its gables were see-through from inside;
  - the classroom was too dark (a fill light);
  - two-storey hillside houses blocked the lookout (all single-storey now);
  - two cameras moved.
- **WP-077 complete** (stages 1-3, D-129 to D-131). Tamsui, the north coast and the road to Keelung stay with WP-079.

### D-229 Per-item weapons (WP-160)
- **Status:** ACCEPTED (checkpoint 0211) · **Date:** 2026-12-22 · **WP-160 is complete; KI-034 resolved.**
- **Why:** the user asked the studio panel whether per-item durability was worth its cost (D-230). A probe showed KI-034 was far worse than recorded: all bats shared one wear value; wear one halfway and the next bat found was half worn; once one broke, every bat found afterwards had 0 durability and broke on its first hit. Loaded rounds were shared the same way.
- **The rule:** a melee weapon or firearm (never stackable) is its own copy (`ItemInstances`). `ItemDatabase.make_slot` copies it from a template loaded fresh from its file. A shared one (a scene's pickup, an old save's) becomes a copy, keeping its wear, before it is equipped, used or wielded. Nothing wears a shared one (a warning if it ever does). A copy is stored whole in a save.
- **Old saves:** after a load, the player's weapons settle as copies with the wear the save gave them, the wielded one swapped for its copy, and the shared resources go back to their files' values.
- **Testing:** test_eft_item_instances 9/9 and 18/18 under 3-way load; the 52 tests that touch weapons, slots or equipment pass, with no shared-wear warning.

### D-228 Taipei's streets and the play area after Act 1 (WP-159)
- **Status:** ACCEPTED (checkpoint 0210); the opening rule is for the user to confirm · **Date:** 2026-12-22 · **WP-159 is complete; KI-045 and KI-051 resolved.**
- **The test:** `test_eft_city_routes` loads Taipei in story mode, opens every door and bakes a player-size mesh (radius 0.3, 0.1 m cells) in 32 m tiles along the main roads and into each site's street (212 tiles, about 16 s), on a map of its own. Godot 4.2 has no `border_size`, so each tile is baked a metre wider and cut back to its square; the cut polygons drop repeated points. Paths run from Xinyi South to the six sites' street starts (test_eft_region_routes carries on inside), the three road exits and the four arrivals.
- **What it found (KI-051):** the play area's walls (D-029: x -193..68, z -126..192, 30 m high, on the player's layer) never came down. D-029 said the area widens as the story opens; nothing widened it. In story mode only the MRT entrance and the east plaza could be reached: the hospital, the lab, the night market, Anhe and all three exits stopped at the walls, so Act 2 could not be walked and Taipei could not be left on foot.
- **The fix:** `TaipeiStoryBoundary` opens when `a1_done` is set (Act 1's end): the walls stop colliding and the jersey barriers hide. It reads the flag on ready, on its change and when a save's flags arrive. Act 1 itself stays inside the walls. **The user can choose another rule** (for example, opening site by site).
- **Testing:** test_eft_city_routes 4/4 (12 of 12 places reached after Act 1), 18/18 under 3-way load; 14 related tests pass. **Full QA (D-096, D-198): import 0 errors, project check OK (802 scripts, 346 scenes, 427 resources), 17 scenes clean, 225/225 tests on the first run; test_eft_city_routes 18/18 under 3-way load.** Evidence: `documentation/progress/evidence/cp0210/`.

### D-227 Reachability (WP-158)
- **Status:** ACCEPTED (checkpoint 0209) · **Date:** 2026-12-22 · **WP-158 is complete; KI-038 and KI-040 resolved.**
- **KI-040, office floors:** the desk rows ran unbroken across each arm, and the meeting rooms' 1.0 m doorways (with a desk row 0.18 m outside) were too narrow for the infected's navmesh, so a floor split into islands. `T101Offices._workstations` now leaves every fifth desk position empty (`CROSS_AISLE_EVERY` 5, `CROSS_AISLE_AT` 2), meeting-room doorways are 1.6 m (`MEETING_DOOR`) and desks keep 2 m clear in front of them. The 12 pre-baked floor navmeshes were re-baked. On 33F, 37 of 38 floor-level spots in the spawn zones reach the fire-stair door (was 16 of 40); the one left is in an east-arm corner.
- **KI-038, containers:** since the four-side probe (WP-114), all 102 Xinyi South containers are proven reachable on the player-size navmesh; the test required only 85. It now requires every one and names any that fail.
- **Testing:** test_t101_infected_floors (90% of at least 30 floor-level spots) and test_eft_district_encounters (all containers) each 18/18 under 3-way load; all Taipei 101 tests pass, including test_t101_nav_cache.

### D-226 Small fixes (WP-157)
- **Status:** ACCEPTED (checkpoint 0208) · **Date:** 2026-12-22 · **WP-157 is complete; KI-024, KI-025, KI-036, KI-037 resolved.**
- **KI-024, door keys:** COGITO unlocked a door with its key and left it shut: a second press opened it. `CogitoDoor.check_for_key` now opens it 0.35 s after the unlock's click (`UNLOCK_TO_OPEN`), unless it was shut or locked again meanwhile (test_eft_doors relocks one at once).
- **KI-025, Taipei 101 in the dark:** its lobby, mall and offices kept their lights in the outbreak. The fill lights (`T101Fit.fill_light`) join a group and read `T101Fit.lights_on`; `T101Access` sets them from the generator's power on ready, on every change and on load, and puts `lights_on` back on leaving (the showcase is lit). Floors streamed in later read it. Starting the generator now lights the building (50 lights).
- **KI-037, the gamepad:** `InputBindings.objective_marker` (saved; on by default) is the marker's on/off; Options > Controls has "Objective marker on screen" and K toggles and saves the same option. The pause menu gets a **Journal** button under Resume (added by the StandingPanel): it closes the menu and turns the journal's page as J does (`StandingPanel.turn_page`, which J now calls too). CONTROLS.md and EFTControls say so.
- **KI-036, the intro panel:** `TaipeiRegion._show_controls` built a panel at the top left, under COGITO's hints, but nothing called it; the region's arrival text is a hint. Removed (and a picture script's guard for it).
- **Left for the user:** KI-034, one durability per kind of weapon. Each weapon would need its own item resource, but COGITO saves items by resource path (KI-011): a change to the save format and its migration.
- **Testing:** test_eft_small_fixes 5/5, 18/18 under 3-way load; 21 related tests pass.

### D-225 Arrivals clear of geometry (WP-156)
- **Status:** ACCEPTED (checkpoint 0207) · **Date:** 2026-12-22 · **WP-156 is complete; KI-046 resolved.**
- **Cause:** Keelung's connector FreewayWest (and the player's start node with it) stood at (-545, 1, 0), on the freeway's concrete median barrier (0.6 m wide, 0.9 m tall, all along z 0). A journey put Zhen's box inside it; the physics pushed him out sideways (0.6 m: half the barrier and half his box), and a save made meanwhile restored him inside it again.
- **Fixed:** the connector, the player's start and `KeelungRegion.ARRIVAL` moved to z 2.5, in the lane south of the barrier (the jam's nearest car is 25 m on).
- **The guard:** `test_eft_arrivals` (regions group): every connector of every region (10 in 5) has the player's box centred on it touching nothing and ground within 1.5 m below; in Keelung Zhen arrives on the spot, on his feet, and a save and load there puts him back 0.000 m away. Before the fix, FreewayWest was the only connector inside anything.
- **Left:** saves made at the old spot still load inside the barrier and are pushed aside (the save fixtures keep their 0.6 m tolerance).
- **Testing:** test_eft_arrivals 2/2, 18/18 under 3-way load; 13 related tests pass.

### D-224 Avoidance round a stopped agent (WP-155)
- **Status:** ACCEPTED (checkpoint 0206) · **Date:** 2026-12-22 · **WP-155 is complete; KI-022 resolved.**
- **Found** (test_eft_avoidance, two framework agents on Taipei's Lane A): agent A walked to a spot and stopped; it still reported (0, 0, -2) to the avoidance server, as AIAgent stopped feeding it once it had no target. Agent B, walking a path through A's spot, slowed from 2.7 m away, sidestepped at 0.17 m/s, touched A (0.70 m) and stopped there for good: with equal priorities the avoidance expects the other agent to step aside half the way.
- **Fixed in AIAgent:** with no target it still sets its velocity (slowing, then zero; the velocity_computed that follows is ignored, as before). Its avoidance priority is the top (1.0) standing still and at most 0.99 moving (its own otherwise), so walkers avoid it fully (`_set_priority` on move_to, stop and arrival; `set_base_priority` for variants: the infected's settings use it, brutes keep pushing through walkers).
- **Result:** B passes 0.80 m from A (the two avoidance radii) both ways and arrives; A is not shoved.
- **Left:** the framework's demo agents keep avoidance off (demo scenes, test_ai parks them).
- **Testing:** test_eft_avoidance 3/3 (failed before), 18/18 under 3-way load; 16 related tests pass.

### D-223 The records cleanup (WP-154)
- **Status:** ACCEPTED (checkpoint 0205) · **Date:** 2026-12-21 · **WP-154 is complete.**
- **Why:** the phase table had drifted: P1, P3-P10, P12, P15, P20 and P23 showed NOT STARTED or IN PROGRESS though every package in them (but WP-043) was complete; the roadmap's line said "P0 complete; P1 in progress". Some open issues had been fixed long ago. The user's plan (D-221).
- **The phases:** each row's status now follows its packages (their files' phase, the register's status): 27 complete, P10 in progress (WP-043, the user's playthrough), P28 in progress (release preparation), P21 and P22 cancelled.
- **The issues, checked against the code and tests:**
  - **resolved:** KI-005 (models, animations, arms: WP-004, WP-006, WP-007, WP-145, WP-153), KI-006 (arms, aim down sights, the melee sweep, weapon data: WP-007, WP-016-WP-019), KI-010 (every asset registered with its licence by WP-100; one residual risk kept in the register), KI-016 (test_cogito_kit runs a COGITO quest through save and load), KI-023 (rebinding, WP-121), KI-028 (3D text in the signage font; no UI text is Chinese);
  - **won't fix:** KI-008 (pedestrians and traffic only in the Taipei 101 showcase, a developer entry left out of builds);
  - **updated:** KI-015 (the 0201 build), KI-032 (the characters are Quaternius figures now).
- **The full QA (0205, D-198):** import 0 errors; project check OK (798 scripts, 346 scenes, 427 resources); 17 scenes clean; 220/221 tests on the first run; test_eft_records 18/18 under 3-way load. The one failure, test_eft_graphics_regions, was 0202-0203's: the two new stores' floors lay flush with the ground under them (0.0 mm, which flickers on a GPU). Both stores now stand 1 cm up, and the service area's asphalt (which also ran 5 m into the store's sales floor) stops at its front; test_eft_graphics_regions, both store tests, test_eft_keelung and test_eft_tamsui then pass.
- **The guard:** `test_eft_records` (core group): phases follow their packages; the register's count is the roadmap's total and every started package has its file; no open issue says a package fixed it. It failed on the 13 rows before the correction.

### D-222 Zhen's third-person body (WP-153)
- **Status:** ACCEPTED (checkpoint 0204) · **Date:** 2026-12-21 · **WP-153 is complete.**
- **Why:** WP-091's follow-up, chosen by the user (D-219). The game has no mirror or cutscene; its third-person view is free roam's (third person and orbit, D-024), where Zhen was the framework's capsule with a visor.
- **The body** (`ZhenBody`, `game/player/zhen_body.gd`): the survivor model the NPCs use (`character.humanoid_base`, Quaternius) under the player's `Body` node, whose capsule mesh is removed and visor hidden; so the camera controller still hides it in first person and draws it in third person and orbit, on the body's render layer (2). Feet at the standing box's foot (-0.8 m), facing as the player does (the model already looks down -Z); the weapons modelled into the character are hidden. `EFTPlayer.body`.
- **Clothing:** the model's one material is a 32 x 32 grid of flat colour cells; the body uses row 1. Each cell was painted a distinct colour and rendered to find the parts: 7 the shirt's body and shoulders, 6 the sleeve cuffs, 5 the forearms, 9 the gloves; 1 skin (shared with the face and fingers), 4 the vest, backpack and shoes. `zhen_body.gdshader` replaces cells from `Clothing.body_cells` (`BODY_CELLS`): the shirt and cuffs the top's colour (his dark T-shirt without one), the forearms the top's if long-sleeved else skin, the gloves the gloves' colour else skin. The same `Clothing.look` colours his first-person arms, so the two always agree. Redone on every equipment change.
- **Motion:** idle below 0.3 m/s, walk below 4.2, run above; the clip's speed follows his. Hidden (first person, all of story mode) its animation is paused.
- **Left out:** a model or face of Zhen's own (the model has a cap, a beard and a backpack; KI-032); bottoms, shoes and headwear (no slots); crouch and jump poses.
- **Testing:** test_eft_zhen_body 4/4, 18/18 under 3-way load; related tests pass. Pictures: three outfits from the front, the back, walking.

### D-221 The work while the Mac run waits (the user, at 0202)
- **Status:** ACCEPTED (checkpoint 0203) · **Date:** 2026-12-21.
- **Asked** whether anything but the playthrough was left; the answer listed WP-152 stage 2, WP-153, a records cleanup (the phase table shows phases P1-P23 not started or in progress though every package in them is complete; some issues are fixed but open) and the open issues that need no decision of the user's.
- **The user:** "do all of these as we wait for the Mac run through". **Order:** WP-152 stage 2 (0203), WP-153 (0204), the records cleanup with the full QA due at 0205, then one package per fix: AI avoidance (KI-022), Taipei's street navmesh (KI-045), loot and office reachability (KI-038, KI-040), the Keelung save drift (KI-046), the small ones (KI-024, KI-025, KI-034, KI-036, KI-037).
- Decisions only the user can take stay open: the names (KI-044), the credits, a real GPU, the playthroughs.

### D-220 The service area (WP-152 stage 2)
- **Status:** ACCEPTED (checkpoint 0203) · **Date:** 2026-12-21 · **WP-152 is complete.**
- **Where:** Keelung's freeway is the game's only freeway; its last kilometre is the arrival. The south sound barrier opens at x -516..-500 (a slip road) onto a car park (x -524..-448, z 14..58.5) walled in by barriers on its other three sides. Not a real service area (there is none in the freeway's last kilometre): a stop invented for the game.
- **The site** (`KeelungRegion._service_area`): asphalt with brick-paved margins; bays along the west and east sides; a tour bus nose-in at the west, three cars left in the east bays; two lamps; a green freeway sign on posts on the south shoulder 14 m before the slip road ("服務區 SERVICE AREA →"), facing the traffic from the west; an infected zone (3, after time). The store is `KeelungRegion.service_store` (the harbour store is still `store`).
- **The store** (`famiway_service_area.tres`): a FamiWay, 10 x 12 m, ceiling 3.3 m, freestanding, the door 2 m off centre and 2.4 m wide (stuck 0.7 open), its awning 2 m deep, facing north across the car park. **The variant** (`service_area`, `StoreBuilder._service_area_front`): three vending machines against the glass away from the door (blue, red, green; dark displays), the toilet block built on that side (4 x 6 m, solid, two dark doorways, "廁所 WC"), a picnic table on the door's side; no scooter bays. 51 draw calls.
- **Found: the signage font is a subset.** Characters not in it are drawn from a fallback font where one exists (it does in the picture environment, not necessarily on a player's machine). Stage 1's labels (列, 刻, 駛, →) and stage 2's (廁, the arrow ➜) were missing; the Keelung tests caught the arrow. `tools/fonts/make_signage_font.py` now adds the store variants' signs and the service-area sign (504 characters, 172 KB); the arrow is →. Both store tests check that every character of their signs is in the font.
- **Also:** Keelung has 20 infected zones (the three Keelung tests counted 19).
- **Testing:** test_eft_store_service_area 6/6, 18/18 under 3-way load; test_eft_store_station 6/6 (the font check added); the Keelung tests, every test that checks the signage font, every store test and the route tests pass. Pictures: the sign from the arrival, the car park, the front, the signs' glyphs.

### D-219 The next packages and the release candidate's version (the user, at 0201)
- **Status:** ACCEPTED (checkpoint 0202) · **Date:** 2026-12-21.
- **Asked** after WP-151, since only WP-101 was left and it waits on the user's Mac run: what next, and what the release candidate is called.
- **The user chose:** more store variants (WP-124's follow-up: a station store and a highway service area, WP-152) and clothing on the third-person body (WP-091's follow-up, WP-153). Not WP-101's preparation, and not waiting for the Mac run.
- **The release candidate's version: 1.0.0-rc1** (later fixes rc2, rc3...). Applied by WP-101: `application/config/version` and the menu's subtitle ("Pre-alpha" goes with it then). Until then the version stays 0.1.0.

### D-218 The station store (WP-152 stage 1)
- **Status:** ACCEPTED (checkpoint 0202) · **Date:** 2026-12-21 · WP-152 stage 1 of 2.
- **Where:** MRT Tamsui Station's front, at its west end (x 137..146), facing south across the plaza: Tamsui had no store from the kit (only a shelf in an old-street shophouse), and the station is the region's arrival. A FamiWay (Taipei has two 7GOs and a FamiWay, Yonghe a FamiWay, Keelung a 7GO).
- **The layout** (`famiway_station.tres`): 9 x 12 m, ceiling 3.2 m, in a building, the door 2 m east of centre and 2.4 m wide, stuck 0.7 open (a 2.0 m door at 0.6 left the navmesh 2.8 m short of the sales floor), seed 41, the suburban store's loot tables.
- **The station's body:** cut away over the store's footprint up to its roof (4.1 m), whole above and around it; the painted arches skip the store's front.
- **The variant** (`StoreLayout.variant = &"station"`, `StoreBuilder._station_front`):
  - no canopy or awning (the station's wall rises flush above the front); the band on the header and the foot of the glass;
  - a bank of coin lockers (3 x 4, some keys gone) against the glass away from the door;
  - an umbrella stand by the door, a few furled umbrellas in it;
  - the station's train-times screen on the door-side pier, dark, with a printed notice taped below it ("捷運停駛 MRT SERVICE SUSPENDED");
  - an exit sign ("出口 EXIT", the line's red stripe) beside the brand's sign on the door's side;
  - no pavement seating and no scooter bays (a station's plaza).
  - The kit's existing materials only (52 draw calls).
- **In Tamsui:** built under the navigation geometry in the outbreak state, the district "tamsui" (its kiosk prints the district's map), an outpost.
- **Testing:** test_eft_store_station 5/5, 18/18 under 3-way load; 18 related tests pass. Pictures: across the plaza, the front, inside.

### D-217 The build tooling restored (WP-151)
- **Status:** ACCEPTED (checkpoint 0201) · **Date:** 2026-12-21 · **WP-151 is complete.**
- **Why:** KI-050. The 0200 full QA found `tools/build/` missing: make_checkpoint.py had left out every directory named `build` since 0161, and the user had no copy ("we'll need to create them"). Builds are needed for the user's Mac run and the release candidate.
- **Rewritten from the records** (D-174, D-212, D-214, test_eft_macos), not recovered: what the decisions did not record is gone. `build.py --platform linux|windows|macos|all [--debug] [--no-smoke]`:
  - exports into `exports/<platform>/` (emptied first) and fails on a failed export;
  - **the pack:** lists it (format 2), checks every file's MD5, and fails on a left-out path (the demos, documentation, tools, `*.md`), a data file the game reads (json, csv, txt under a shipped folder) missing, no main scene or no `project.binary`. In Godot 4.2 a pack's entry offsets count from its file base (the flag for this is 4.3's);
  - CREDITS.md and LICENSE beside the build; `build_manifest.json` (game, version, checkpoint, commit with `-dirty`, platform, release or debug, Godot, the time, each file's size and SHA-256, the pack's size);
  - **smoke runs:** the Linux build headless with `-- --smoke-test`, and the Mac pack on the Linux template with `--main-pack`; SMOKE OK, exit 0 and no script errors are required (the engine's BoneAttachment3D lines are counted, KI-048);
  - **Windows:** the exe's six icons rewritten in place with pefile (16-128 px 32-bit bitmaps of the same byte count; the 256 px PNG fits without palette reduction), the icon group's sizes and the PE checksum updated, all six read back;
  - **macOS (`mac_check`):** one .app; Info.plist (the id, Games, 10.15, Retina, the version); the executable's mode; both slices of the universal binary (x86_64, arm64) with an embedded signature; every file sealed in `_CodeSignature/CodeResources` matching its SHA-256; `icon.icns` is the game's icon; then CREDITS.md, LICENSE and `READ ME FIRST - Mac.txt` added to the zip;
  - ends with `BUILD: OK` (exit 0) or `BUILD: FAILED` (exit 1).
- **The read-me** (`tools/build/mac_readme.txt`): install; the first open (Open Anyway in Privacy & Security on macOS 15, Control-click on 14 and earlier, `xattr -dr com.apple.quarantine` for "damaged"); the smoke command; the Mac keys and the two-finger scroll and pinch; Retina and the render scale; where saves are (`~/Library/Application Support/Godot/app_userdata/Escape from Taiwan/`); credits.
- **Also:** `tools/build/fetch_templates.py` takes only the needed templates from the 895 MB `.tpz` by HTTP ranges, CRC checked (the D-212 method, now a tool). `make_checkpoint.py` requires `export_presets.cfg`, `build.py` and the read-me, so a checkpoint without them fails verification.
- **Testing:** `build.py --platform all`: BUILD: OK in 73 s; SMOKE OK for Linux and the Mac pack (0 script errors); packs 4,151 files, 106 MB. Negative checks with a fake pack and tampered Mac zips are all caught. test_eft_macos passes (it failed at 0200), 18/18 under 3-way load; four related tests pass. The Linux build with a screen shows the menu.

### D-216 Reduced motion (WP-150)
- **Status:** ACCEPTED (checkpoint 0200) · **Date:** 2026-12-21 · **WP-150 is complete.**
- **Why:** WP-149 named a reduced-motion option as its follow-up, since the menu backdrop moves and nothing could still it. The user said "next".
- **One switch, not one per effect:** Accessibility > Effects > "Reduced motion" (`Accessibility.reduced_motion`, off by default, saved with the other options; `motion()` gives 0 or 1). A player who needs it wants everything still at once. The finer options stay where they were: the head bob slider in Controls (WP-121) and the camera shake switch.
- **What it stills:**
  - **the menu backdrop** (`MenuBackdrop.still`, `set_still`): the beam held at its arc's middle (-95 degrees), no drift, the rain shader's `motion` at 0 (the streaks frozen like a photograph). It follows `Accessibility.changed`, since the options menu opens over the backdrop;
  - **head bob:** `EFTPlayer.apply_headbob_comfort` scales the preset by the comfort value times `motion()`; `headbob_comfort` keeps the player's value, and the player re-applies on `Accessibility.changed`;
  - **weapon sway and bob** (`FPWeaponRig.motion()`);
  - **the camera shake when hit:** the existing project setting is now `camera_shake and not reduced_motion`. The shake switch keeps its own value and is greyed while reduced motion is on.
- **Left as it is:** the recoil's kick (it tells the player the shot went off); COGITO's short landing dip and free-look tilt (framework animation); the scooter's body lean (the camera does not lean with it); the infection's blur (its own switch).
- **Also at 0200 (checkpoint tooling, KI-050):** `make_checkpoint.py` leaves out `build/` and `exports/` at the project root only; by name anywhere it had dropped `tools/build/` from every checkpoint since 0161. WP-151 is registered (P0, before WP-101) to restore build.py and the Mac read-me.
- **Testing:** test_eft_reduced_motion, new, 5/5, 18/18 under 3-way load. Full QA: 216/217 (test_eft_macos, KI-050, pre-existing). Related tests pass. Picture check: with the switch on, two frames of the menu 2 s apart are identical (mean difference 0.000; 3.23 without it).

### D-215 The main menu's backdrop (WP-149)
- **Status:** ACCEPTED (checkpoint 0199) · **Date:** 2026-12-21 · **WP-149 is complete.**
- **Why:** the menu stood on the engine's grey; WP-148 named a backdrop as its follow-up, and the user said "next".
- **A picture, not a live scene:** a 3D view of Taipei behind the menu would load a region before the player chooses anything (seconds, and memory, on every return to the menu). A drawn picture costs one texture.
- **The picture** (`tools/branding/make_menu_backdrop.py`, cairo, fixed seed, 1920 x 1080, original): from across the river at night: the sky going to a fire-lit horizon, the hills, three skyline layers (the far one hazy, the middle one with scattered warm and cold windows, the near one black with a few signs), a tall tower of eight stacked blocks with a red warning light, smoke from three fires, the river's reflection broken into ripples, the near bank's railing. The left third is shaded so the menu reads.
- **The motion** (`MenuBackdrop`, behind the framework menu):
  - A searchlight from the far bank, an additive wedge at 70%, sweeping -128 to -62 degrees and back over 26 s: always in the sky right of the menu.
  - Rain: a shader of two layers of slanted streaks, each column with its own speed and phase, at 22%.
  - A drift in and out by 3.5% over 140 s.
- **Fit:** a stage the picture's size, scaled by max(w/1920, h/1080) about its centre, so the picture covers any window (tested at 16:9, 4:3, 21:9, 16:10 and portrait) and the beam keeps its place in the picture.
- **Input:** every part ignores the mouse; a click on Credits through it opens the credits.
- **Left out:** a reduced-motion switch for the menu (the game had none; the motion is slow). Added by WP-150 (D-216).
- **Testing:** test_eft_menu_backdrop, new, 4/4, 18/18 under 3-way load; eight related tests pass; the menu scene runs with no errors; the Linux build's smoke run passes.

### D-214 The game's icon and boot splash (WP-148)
- **Status:** ACCEPTED (checkpoint 0198) · **Date:** 2026-12-21 · **WP-148 is complete.**
- **Why:** KI-021, open since CP 0003: the window, the Mac app (in the Dock) and the menu's empty save slots showed COGITO's spiral, and the boot splash was COGITO's. The user has the Mac build now (WP-146) and said "next".
- **The artwork** (original, project-owned; `tools/branding/make_branding.py`, cairo): the island of Taiwan from 35 coastal points smoothed into a curve, pale on a night-blue tile; a red glow over Taipei, clipped to the land (the outbreak); a dashed white route from a teal ring at Keelung out to the north-east, ending in an arrowhead (the escape). No text in the icon.
  - `eft_icon.png` (1024 px, a rounded tile on transparency): the project icon, so the window, the Mac app (`icon.icns` is made from it) and the Windows exe.
  - `eft_splash.png` (1280 x 720): the mark and ESCAPE FROM TAIWAN in Montserrat over a red rule; shown full size on the same night blue.
  - `eft_slot_empty.png` (256 px): the island alone, dimmed, in an empty save slot.
- **The Windows exe:** Godot 4.2 sets an exe's icon only through rcedit, which needs Wine (it aborts here, WP-099), so the preset leaves resources alone. `build.py` now rewrites the template's six icons in place with pefile: 16-128 px bitmaps of the same size have the same byte count; the 256 px PNG is palette-reduced if needed to fit its old room; the sizes in the icon group and the data entries are updated. Read back, all six are the new icon. Not run on Windows (no Windows PC).
- **Kept:** COGITO's branding files stay (MIT, credited; the editor's node icons use them); no scene a player sees refers to them.
- **Issues:** KI-021 fixed; KI-033 (placeholder arms, no grip poses) closed, as WP-145 and WP-147 resolved it.
- **Testing:** test_eft_branding, new, 4/4, 18/18 under 3-way load; eight related tests pass; all three builds OK.

### D-213 Hand poses for each weapon (WP-147)
- **Status:** ACCEPTED (checkpoint 0197) · **Date:** 2026-12-20 · **WP-147 is complete.**
- **Why:** WP-145's one fist (round 1.8 cm) left gaps on the bat and the umbrella (1.5 cm), overlapped the pipe and the PVC cannon, and wrapped a pistol's upright grip as if it ran along the barrel. The user said "next"; this was WP-145's named follow-up.
- **The poses** (in `fp_arms.tscn`, generated): `Hand_R`/`Hand_L` (1.9 cm), `_thin` (1.35), `_thick` (2.6) for each hand; `Hand_R_grip` (all fingers round an upright 3 x 4.8 cm handle, the fingers on a superellipse so they clear its corners) and `Hand_R_trigger` (the index finger straight along the frame). Only one per hand is shown.
- **Reading the pose** (`HandPoses`): the smallest mesh part whose bounds (8 mm margin) hold the grip point is the handle. Its long axis along the weapon means a fist, the nearest size to its radius (a cylinder's; a box's mean half-side x 1.12); upright (within about 53 degrees) means the grip, or the trigger on a `RangedWieldable` other than the slingshot. No part at a gun's grip means the trigger (the stock's wrist: the shotgun). Bounds work for primitive and imported meshes and in headless runs, so no model needs marking up.
- **The left hand** is read the same way at its second grip (D-211); an item can name either pose (meta `fp_hand_pose`, `fp_hand_pose_l`). The rig reads the poses once per item and model; clothing colours all of them.
- **Results:** bat, nailed bat, umbrella, cleavers thin; spear, hammer, wok, wheel lock, extinguisher middle (the extinguisher's handle is not modelled); pipes and the PVC cannon thick; pistols, flare gun, nail gun, shotgun, speargun the trigger; the slingshot the grip.
- **Left out:** turning the hand to the handle's exact angle (the forearm would part from the wrist); finger animation.
- **Testing:** test_eft_hand_poses, new, 6/6, 18/18 under 3-way load; ten related tests pass.

### D-212 The macOS build; the hardware run moves to the Mac (WP-146)
- **Status:** ACCEPTED (checkpoint 0196) · **Date:** 2026-12-20 · **WP-146 is TESTED** (the user's Mac run completes it).
- **Why:** the user said they have no Windows PC, only a Mac, and asked to move on. WP-099 had built Windows and Linux and left macOS "decided later" (KI-015).
- **Decided:**
  - **The Windows run is deferred**, not dropped: WP-099 stays TESTED; the Windows build is still made by `build.py --platform all`.
  - **The release candidate's hardware run is on the Mac** (WP-101 now also depends on WP-146; FULL_GAME_TEST_PLAN section 8 says where).
  - **The build:** universal (Apple silicon and Intel), macOS 10.15 or later (MoltenVK's floor), Retina on, S3TC/BPTC textures (Apple silicon reads them on macOS 11+, as Godot requires for universal), bundle id `com.escapefromtaiwan.game`, category Games. Signed ad hoc by Godot's built-in codesign (both slices; Apple silicon will not run an unsigned binary); no Developer ID and no notarisation (a paid Apple account: the user's decision, needed only to hand the game to others). A zip (a .dmg needs macOS tools).
  - **First open:** Gatekeeper refuses an unnotarised download once; the read-me in the zip (`READ ME FIRST - Mac.txt`) gives Open Anyway in Privacy & Security, the Control-click route on macOS 14 and earlier, and `xattr -dr com.apple.quarantine` for "damaged".
  - **The template:** only `macos.zip` (96 MB) was taken from the 4.2.2 release's 895 MB templates, by HTTP range requests on the zip's directory; CRC checked.
- **build.py --platform macos:** exports; checks Info.plist (id, executable, category, 10.15, Retina, the version), both slices of the universal binary carrying a code signature, the executable bit, every sealed file's SHA-256 against `_CodeSignature/CodeResources`; lists the pack like the others; smoke-runs the Mac's pack on the Linux template (`--main-pack`: the pack is the same file everywhere, and the binary is Godot's own signed template); adds CREDITS.md, LICENSE and the read-me to the zip.
- **Mac fixes in the game:**
  - **Trackpad:** macOS sends a two-finger scroll as a pan gesture and a pinch as a magnify gesture, never as wheel clicks, so the camera's zoom (bound to the wheel) never fired. `TrackpadGestures` (added by InputBindings) counts unhandled vertical pans and pinches and sends zoom_in/zoom_out, one per wheel-sized step (pan 1.0, pinch 0.12; a 0.4 s pause starts again); lists in the GUI still scroll themselves. The credits scroll with two fingers.
  - **Retina:** with Retina on, 3D at the full backing resolution is four times the pixels. The render scale before the player sets one is now 1/screen scale (not below 0.5): the screen's point size, text still sharp. 1.0 elsewhere; the Options slider is unchanged.
  - Checked and left: no platform-specific code or paths; the keys (Control and C crouch, Option free look, Cmd+Q quits; the F keys are developer keys, fn on a laptop).
- **Not done here:** running the Mac binary (no macOS in the workspace); performance on the user's Mac (KI-004).
- **Testing:** test_eft_macos, new, 5/5, 18/18 under 3-way load; build.py for macOS and Linux: OK, SMOKE OK; the Mac pack run with a screen shows the main menu. Related tests pass.

### D-211 The first-person arms model (WP-145)
- **Status:** ACCEPTED (checkpoint 0195) · **Date:** 2026-12-20 · **WP-145 is complete.**
- **Why a new package:** the user asked for a new package after 0194, when everything else buildable was done; WP-091 had left "a real arms model" as its follow-up and the 0194 report offered it.
- **Before:** the arms were six primitives (a cylinder each for upper arm and forearm, a box for each hand; WP-004). Only the right arm showed on a two-handed bat; the left hung by the screen's edge.
- **The model** (`game/assets/models/fp_arms.tscn`, written by `tools/assets/make_fp_arms.gd`):
  - Swept tubes with parallel-transport frames (no twist), capped ends and smooth normals; about 2,300 triangles in 7 meshes; no shadows (a viewmodel).
  - Each side: a T-shirt sleeve with a turned-up hem, a forearm tapering to the wrist, and a fist round a handle along -Z (palm on the outer side, four curled fingers, the thumb closing under).
  - A cheap black watch on the left wrist.
  - Named parts: Sleeve_R/L, Forearm_R/L, Hand_R/L, Watch_L, in ArmR/ArmL groups. The sockets HandR and HandL stay where the placeholder had them, so every grip pose holds.
  - The catalog's `arms.first_person` points at it; the placeholder file stays for the generator's history.
- **Two hands** (`FPWeaponRig._reach_left`, `left_grip_point`):
  - The left arm shows only for two-handed items, as before; now it turns about its shoulder (a shortest-arc rotation) so its hand closes on a second grip, then slides the last few centimetres.
  - The second grip: the item's own meta `fp_grip_l` if it has one; otherwise 0.13 m along a melee weapon's grip-to-tip line (above the right hand on a bat, a spear, the extinguisher), or 45% of the way from the grip to a gun's muzzle (the shotgun's fore-end).
  - Redone every frame, so swings and recoil carry both hands.
- **Clothing:** `apply_clothing` colours the parts by name (`ARM_PARTS`), both arms; a long sleeve hides the watch.
- **Left out:** skinned, animated fingers; per-weapon hand poses (one fist for every item); a third-person body.
- **Testing:** test_eft_fp_arms, new, 5/5, 18/18 under 3-way load. It checks the model (parts, sockets, triangle budget), that each fist closes all round its handle line without entering the handle, the bat's two hands, the cleaver's one, the shotgun's fore-end, and clothing on both arms with the watch covered. The full QA ran with this checkpoint (D-198): import 0 errors, project check OK (779 scripts, 340 scenes, 425 resources), 17 scenes clean, 210/212 tests on the first run, test_eft_fp_arms 18/18 under 3-way load. The two failures were the graphics audits catching flickering faces at two stores from 0191 and 0193 (the night-market 7GO's floor level with the arcade paving; the harbour 7GO's parapet in the plane of the upper storey's front); the night-market store now stands 1 cm up and the harbour store 2 cm back, and both audits and nine store, market and Keelung tests pass on the rerun; the Taipei and Keelung scenes run with 0 errors.

### D-210 Clothing and the first-person look (WP-091)
- **Status:** ACCEPTED (checkpoint 0194) · **Date:** 2026-12-20 · **WP-091 is complete.**
- **Before:** six equipment slots (melee, long gun, sidearm, backpack, body armour, light; WP-013). The first-person arms (a placeholder model of upper arm, forearm and hand each side) were always a dark T-shirt and bare skin. The outline: arms, gloves and sleeves appearance, and clothing items as equipment with stats; full-body appearance only if a mirror or cutscene needs it.
- **Slots:** two more at the end of the list, so older saves keep their indices: **top** (clothing tagged "top") and **gloves** (tagged "hands"). The inventory screen shows them as "Top" and "Gloves".
- **Items** (`tools/items/make_clothing_items.py`, with icons):
  - **Leather Jacket:** 12% armour, added to a vest's (capped at 90%; `EFTPlayer._armour_for`).
  - **Field Jacket:** 2 more inventory slots and 2 kg more carried, through the equipment's existing carry bonus.
  - **Grey Hoodie:** no stats; a look only.
  - **Work Gloves:** melee blows 15% harder (`MeleeWieldable`).
  - **Nitrile Gloves:** medical items heal 20% more (`MedicalItemPD`).
  - The gloves' bonuses multiply the skills' (WP-090).
- **Where they turn up:** bedrooms and car boots (a nested `clothing_wear` table); nitrile gloves in medicine cabinets and clinic stores; work gloves in industrial stores.
- **The look** (`Clothing.look`, `FPWeaponRig.apply_clothing`):
  - **Upper arms:** the top's colour, or the T-shirt's without one.
  - **Forearms:** the top's colour when it has long sleeves (all three do), otherwise skin.
  - **Hands:** the gloves' colour, otherwise skin.
  - **When it updates:** on every equipment change, and on loading.
- **Persistence:** the clothes are equipment, saved with the player, so the look and the stats come back with a save.
- **Left out:** full-body appearance (no mirror or cutscene needs it yet); skin tone and other cosmetic choices with no item behind them.
- **Testing:**
  - test_eft_clothing, new, 5/5, 18/18 under 3-way load. It checks:
    - the five items and their loot;
    - bare arms, then the leather jacket and work gloves on the arms;
    - the slots taking the right items;
    - the stats: vest plus jacket 47%, melee ×1.15, +2 slots and +2 kg, a bandage healing 24 instead of 20;
    - all of it after a save and load.
  - test_eft_equipment and test_eft_inventory_ui updated for eight slots.
  - The loot check rolls from one random stream: tables rolled from consecutive seeds 0-399 almost never picked a nested table's first entry, because those seeds' first draws are correlated. Other tests' loot checks (the collectibles in test_eft_money ask only for four of eight) are unaffected.
  - Pictures: `tools/qa/shots/clothing_shots.tscn` (three sets of the arms: bare; leather jacket and work gloves; field jacket and nitrile gloves) in `documentation/progress/evidence/cp0194/`.
  - Related, all pass: test_eft_test_plan, test_eft_equipment, test_eft_inventory_ui, test_eft_items, test_eft_loot, test_eft_damage, test_eft_fp_weapon, test_eft_hero_models, test_eft_melee, test_eft_melee_arsenal, test_eft_weight, test_eft_injuries, test_eft_skills, test_eft_licensing, test_eft_save_full_1_write, test_eft_save_full_2_read, test_eft_money, test_eft_parcels.
- **Full QA:** not run (D-198: next with 0195).

### D-209 The harbour-front store (WP-124 stage 3); WP-124 complete
- **Status:** ACCEPTED (checkpoint 0193) · **Date:** 2026-12-20 · **WP-124 is complete; P30 (convenience stores) is complete.**
- **The layout** (`7go_harbour.tres`): a 7GO, variant `harbour`, 10 m wide and 12 m deep, in a building, its door (2.4 m) right of centre.
- **The builder** (`StoreBuilder._harbour_front`), on top of the brand's usual front (7GO's canopy): a fishing port's store braced for typhoons.
  - **Shutter:** a corrugated roller shutter half down (its box and slats above the doorway's head).
  - **Typhoon boards:** plywood over the glass on the side away from the door.
  - **Salt band:** a salt-stained band along the foot of the front.
  - **Fish boxes:** polystyrene fish boxes stacked at the boarded end.
  - **Freezer:** a chest freezer by the door with its "冰 ICE" sign.
  - It comes to 55 draw calls.
- **Its place** (`KeelungRegion`): the corner block on the harbour road (x -20..53, z 16..40) had a solid ground storey on its road face. The 7GO stands in it at x 20..30, front on the block's north face, facing north across the road to the Ocean Plaza and the water.
  - **The cut:** `_carved` cuts the store's footprint out of the block's ground storey. The storeys above are whole, and a slab closes the space between the store's roof and the first floor.
  - **The face:** the corner face's ground-floor windows give way to the store's front.
  - **Kit and state:** it sits under the navigation geometry and comes with its kiosk (Keelung's map), ATM, parcel locker (`7go_keelung_harbour`) and outpost. Keelung is only seen in the outbreak, so the store is in its outbreak state.
- **WP-124 in all (D-207 to D-209):** the night market's 7GO under an arcade (Taipei), the suburban FamiWay on a car park (New Taipei), the harbour 7GO in a shophouse block (Keelung). Each is generated from a layout with its variant's front, and each has its test and pictures.
- **Testing:**
  - test_eft_store_harbour, new, 5/5, 18/18 under 3-way load. Standalone it checks the layout, the front and its freezer module (55 draw calls), the containers and appliances. In Keelung it checks the place, facing, outbreak state, district and outpost; the floor; inside the door clear to the store's ceiling and roofed over; and the navmesh from the harbour road.
  - Pictures: `tools/qa/shots/store_harbour_shots.tscn` (from across the road; its front) in `documentation/progress/evidence/cp0193/`.
  - Related, all pass: test_eft_test_plan, test_eft_keelung, test_eft_keelung_port, test_eft_keelung_town, test_eft_act3_crew, test_eft_act3_authority, test_eft_act3_lastship, test_eft_act4_keelung, test_eft_region_routes, test_eft_store, test_eft_store_night_market, test_eft_store_suburban, test_eft_store_layout, test_eft_parcels, test_eft_power_regen, test_eft_outpost_travel, test_eft_trade_standing. The Keelung scene runs with 0 errors.
- **Full QA:** not run (D-198: next with 0195).

### D-208 The suburban store (WP-124 stage 2)
- **Status:** ACCEPTED (checkpoint 0192) · **Date:** 2026-12-20 · **WP-124 stage 2 of 3 done.**
- **The layout** (`famiway_suburban.tres`): a FamiWay, variant `suburban`, 11 m wide and 12 m deep, freestanding (its own roof and the roof's AC units), door 2.4 m wide at x 1.5, outbreak state with the door 90% open.
- **The builder** (`StoreBuilder._suburban_front`), on top of the brand's usual front (FamiWay's awning):
  - **Parking bays:** a forecourt of five bays (2.6 x 5 m) in painted lines, a little above a car park's own surface, with wheel stops. They are recorded as the store area `parking`.
  - **Bollards:** steel bollards along the glass, clear of the door.
  - **Pylon sign:** a post at the forecourt's corner, with a sign box 5.4 m up carrying the brand's lit sign on both faces.
  - It comes to 51 draw calls.
- **Its place** (`YongheTown`): the west end of Yonghe's parking lot, its back to the lot's west wall, facing east down the aisle between the two rows of cars. It sits under the landing's navigation geometry so the one bake covers it.
  - **Dressing:** two cars are left in its bays.
  - **The infected zone:** the lot's zone now starts east of the store.
  - **District:** the kiosk's map is Yonghe's.
  - **What comes with the kit:** an outpost to claim, its ATM, kiosk and parcel locker (`famiway_yonghe_lot`).
  - **Outbreak state:** New Taipei is only ever seen in the outbreak, so the store is built in its outbreak state. In Taipei that is read from the showcase switch, which New Taipei does not have; the first try left its door shut and the store off the navmesh.
- **Found while testing:**
  - **From 0191:** test_eft_region_routes walks to every store from its site's street. For the night market its start, the centre of the street's west end, lands on a food stall's top, an island in the navmesh. The new 7GO was the first night-market target the test could not pass as "beside the start". The start is now the street before the 7GO, and every night-market target is reached.
  - **Fixed before it shipped:** adding the suburban forecourt to the builder broke its if/elif chain for a moment, so the night-market store got a canopy as well. test_eft_store_night_market caught it (61 draw calls, a canopy over the arcade floor).
- **Testing:**
  - test_eft_store_suburban, new, 5/5, 18/18 under 3-way load. Standalone it checks the layout, the forecourt (five bays, the pylon over 5 m on both faces, under 60 draw calls), the containers and appliances. In New Taipei it checks the place, facing, outbreak state, district and outpost, that it is clear of the rows, its floor and forecourt, the two cars, the navmesh from the aisle onto its sales floor, and the zone.
  - Pictures: `tools/qa/shots/store_suburban_shots.tscn` (from the aisle; its forecourt) in `documentation/progress/evidence/cp0192/`.
  - Related, all pass: test_eft_test_plan, test_eft_yonghe_town, test_eft_act3_temple, test_eft_region_routes, test_eft_outpost, test_eft_outpost_travel, test_eft_store, test_eft_store_layout, test_eft_store_brands, test_eft_store_night_market, test_eft_kiosk, test_eft_parcels, test_eft_world_map, test_eft_regions, test_eft_zhonghe_south, test_eft_zhonghe_industrial, test_eft_power_sense. The New Taipei scene runs with 0 errors.
- **Full QA:** not run (D-198: next with 0195).

### D-207 Store variants: three stages; stage 1, the night-market store (WP-124)
- **Status:** ACCEPTED (checkpoint 0191) · **Date:** 2026-12-20 · **WP-124 is IN PROGRESS** (stage 1 of 3).
- **Before:** two kit stores, the FamiWay and the 7GO in Xinyi South (WP-033, WP-114). The night market's south row had a bare "mini-mart" room with three containers. The outline asks for more layouts from the kit: night market (narrow, heavy signage), suburban (New Taipei, parking), harbour-front (Keelung), one package per variant, each generated from data with brand, loot, test and screenshots.
- **Plan:** three stages in that order.
- **Stage 1, the night-market variant:**
  - **The layout** (`7go_night_market.tres`): a 7GO, variant `night_market`, 7.5 m wide and 11 m deep, door 2.4 m, no seating corner, outbreak state as the downtown 7GO's.
  - **The builder** (`StoreBuilder._night_market_front`), for this variant:
    - no canopy or awning, because the arcade covers the front;
    - the sign box lowered and slimmed to sit under the arcade's 3.6 m ceiling;
    - the brand band on the header;
    - two lit blade signs standing out into the arcade at the front's ends, the brand's sign turned on its side to read upwards;
    - the brand's posters enlarged into banners either side of the door;
    - a row of red lanterns.
  - It stays under 60 draw calls (58).
  - **In the market** (`NightMarket._kit_store_plot`): the 7GO stands centred on the old mini-mart plot (x -644..-632), front on the arcade, facing the street. The rest of the plot's ground storey is solid around it, with a slab between its roof and the arcade ceiling.
  - **Built under the market's navigation region:** the navmesh runs in through the door. A 2.0 m door left too little room; it is 2.4 m, as the downtown 7GO's.
  - **What comes with the kit:** twelve containers on store loot tables, the kiosk (the district map, `night_market`), the ATM, a parcel locker (`7go_linjiang`) and the outpost to claim.
  - **The plot's hanging sign** now reads "7GO 臨江店 / 7GO LINJIANG · 24 HOURS". The sign font is a subset, so the brand's own Chinese name is left to the store's sign texture.
  - **What went:** the three mini-mart containers.
- **Testing:**
  - test_eft_store_night_market, new, 5/5, 18/18 under 3-way load. Standalone it checks the layout, the front (no canopy, the sign under the arcade ceiling, four blade faces, the banners, under 60 draw calls) and the containers and appliances. In Taipei it checks the store's place, facing, outbreak state, district and outpost, the floor, the navmesh through the door and the hanging sign.
  - Pictures: `tools/qa/shots/store_night_market_shots.tscn` (from across the street; along the arcade with the power on) in `documentation/progress/evidence/cp0191/`.
  - Related, all pass: test_eft_test_plan, test_eft_night_market (its sign font check caught two characters the subset lacks; the sign was changed), test_eft_act2_market, test_eft_market_encounters, test_eft_store, test_eft_store_7go, test_eft_store_layout, test_eft_store_brands, test_eft_store_power, test_eft_kiosk, test_eft_outpost, test_eft_outpost_travel, test_eft_parcels, test_eft_money, test_eft_district_encounters, test_eft_world_map.
- **Full QA:** not run (D-198: next with 0195).

### D-206 Power upgrades and lab formulas (WP-109)
- **Status:** ACCEPTED (checkpoint 0190) · **Date:** 2026-12-20 · **WP-109 is complete; P29 (serum powers) is complete.**
- **Before:** nine powers (D-083, D-201 to D-205), each found as a syringe, with no progression after that. The outline: upgrade tiers bought with rare serum samples found at lab sites across regions; formulas as collectible research notes; tying power progression to exploration.
- **Tiers** (`PowerUpgrades`): two above the base.
  - **I, Refined:** costs 20% less serum and recharges a quarter faster. Needs the power's research note filed and 1 serum sample.
  - **II, Potent:** as Refined, and 30% stronger in the power's signature number. Needs 2 more samples.
  - **Signature numbers:** damage for Beehive Blast, Divine Slipper, Tapioca Vortex and Uncle Rage; how long the haze lasts (Lure Scream); the sense's reach (Hive Sense); the shove's reach (Brute Shove); the health mended (Regenerate); how long the hold lasts (Puppet).
  - **In play:** the HUD names the tier ("Regenerate II"). A cast uses the tier it was cast at (`PowerEffect.tier`, `potency()`; `PowerCaster.cost_of` / `cooldown_of`).
- **The serum bench** (`SerumBench`, `SerumBenchMenu`): a centrifuge rig on Lab A's first bench in the Nangang lab (Taipei). It is the one place to refine, so samples found in other regions are brought back to the lab.
  - On opening, every research note carried is filed (the note leaves the pocket).
  - A row per power Zhen has shows its tier, what the tier does, and a button to refine it. The button is disabled with the reason: no note, too few samples, or fully refined.
  - Samples are used up.
- **Items** (`tools/items/make_research_items.py`, with icons): the **serum sample** (stacks of 10) and nine **research notes**, one per power.
- **Where they are:**
  - The notes for the four signature powers and Lure Scream are in the lab's filing cabinet and Victor Tsai's desk.
  - Each later power's note, with a sample, is beside its syringe: An-he Hospital, the Tamsui chandler's, the Keelung road tunnel and the Songshan courier's bag.
  - Three more samples are in the lab's sample fridge and cold store.
  - Samples also turn up in medicine cabinets and clinic stores.
  - Fully refining all nine powers takes 27 samples; seven are placed and the rest come from searching.
- **State:** the global `power_upgrades` ({tiers, formulas}), saved with the game.
- **Left out:** benches outside the lab; a third tier; per-power special upgrades (new behaviour rather than stronger numbers).
- **Testing:**
  - test_eft_power_upgrades, new, 6/6, 18/18 under 3-way load (in the full QA's load lane). It checks:
    - the items and where they are placed, and samples rolling in medicine cabinets;
    - the bench filing a note, and refusing without samples or without a note;
    - Regenerate refined to I: 20 serum instead of 25, a 22.5 s recharge instead of 30, "Regenerate I" in the HUD;
    - refined to II: 65 healed instead of 50, then fully refined;
    - tiers and notes after a save and load.
  - Pictures: `tools/qa/shots/serum_bench_shots.tscn` (the bench in Lab A; its screen) in `documentation/progress/evidence/cp0190/`.
- **Found while testing:** the bench's interaction component needs the `object_state_updated` signal on its parent, as the lab's props have; a variable taken from a Variant needed its type.
- **Full QA (D-198):** import 0 errors, project check OK (767 scripts, 334 scenes, 416 resources), 17 scenes clean, 207/207 tests: the workspace restarted after 138, and the other 69 ran with `run_some.sh` (both parts in the evidence). test_eft_power_upgrades 18/18 under 3-way load.

### D-205 Puppet (WP-108 stage 5); WP-108 complete
- **Status:** ACCEPTED (checkpoint 0189) · **Date:** 2026-12-19 · **WP-108 is complete** (five powers, 0185-0189).
- **Puppet (傀儡)** (`effects/puppet.gd`): Zhen takes one infected by the strings.
  - **Who:** the nearest infected he looks at, within 14 m in a 40° wedge, with no wall between. It is his for 10 s and glows a faint violet.
  - **The puppet hunts:** every 0.25 s it picks the nearest living infected within 20 m, chases it and strikes it. While it is a puppet its blows hurt infected, and those it fights hurt it back. It never goes for Zhen.
  - **The others turn on it:** the infected within 20 m of it count it as prey (a "puppet" target category for the time), and its blows make them look its way.
  - **When it ends:** after 10 s, or if it dies, the strings go. It stands dazed for 1 s and is an ordinary infected again, and Zhen is then the nearest thing to bite. Its look, its senses and the others' targets are put back.
  - **Nobody to take:** "Nothing there to take hold of.", and the serum and the recharge are given back.
  - **Cost:** 30 serum, a 35 s recharge: the dearest of the five.
  - **The syringe** ("PB-7P", violet) is in a courier's bag left at Songshan Airport.
- **Framework changes:** the infected attack's hit check skipped every infected. It now lets a puppet and those it fights hurt each other, and no other infected. `EntityRegistry.unregister_from(entity, category)` takes a node out of one category only.
- **WP-108 in all (D-201 to D-205):** Lure Scream (Taipei, the lab), Hive Sense (New Taipei, An-he Hospital), Brute Shove (Tamsui), Regenerate (Keelung, the road tunnel) and Puppet (Songshan). Each has its own test and a different use: misdirect, scout, clear a way, heal at a price, set them on each other. Upgrades and lab formulas are WP-109.
- **Testing:**
  - test_eft_power_puppet, new, 6/6 (two runs), 18/18 under 3-way load. It checks: the resource and its syringe; a cast at nobody refunded; the puppet taken and violet, the others turned and 30 serum spent; the puppet chasing and striking the others (four hits) and never Zhen; the others going for it; after 10 s everything restored and the power recharging.
  - Pictures: `tools/qa/shots/power_puppet_shots.tscn` (the violet puppet on another infected in lane B) in `documentation/progress/evidence/cp0189/`.
  - Related, all pass: test_eft_test_plan, test_eft_powers, test_eft_power_lure, test_eft_power_shove, test_eft_infected_attack, test_eft_infected_base, test_eft_infected_fsm, test_eft_penglai_infected, test_eft_survivor, test_eft_songshan, test_eft_items, test_eft_licensing, test_ai.
- **Full QA:** not run (D-198: next with 0190).

### D-204 Regenerate (WP-108 stage 4)
- **Status:** ACCEPTED (checkpoint 0188) · **Date:** 2026-12-19 · **WP-108 stage 4 of 5 done.**
- **Regenerate (再生)** (`effects/regenerate.gd`): Zhen lets the virus mend him, at a price.
  - **At once:** any bleeding stops (treated), and 12 is added to his infection exposure (D-033). That can carry him into the next stage.
  - **Over 5 s:** health rises by 50 in even steps. He can move and fight meanwhile, and a hit does not interrupt it: the hit simply counts against the total.
  - **Seen and heard:** a dull green glow pulses at his feet. Nothing is heard.
  - **Cost:** 25 serum and a 30 s recharge, the most expensive of the five so far: it is the one that trades the long game (the infection) for the short (health).
  - **The syringe** ("PB-7R", pale green) is in the emergency cabinet of the Keelung road tunnel. Keelung's containers can now carry guaranteed items.
- **Testing:**
  - test_eft_power_regen, new, 4/4, 18/18 under 3-way load. It casts at 40 health, bleeding, exposure 10 and checks: the resource and its syringe; the bleeding stopped and the exposure at 22 (stage 1), the serum spent; health 40 to 65 after 2.5 s; 80 at the end, with a 10-point hit taken in the middle; the power recharging.
  - Pictures: `tools/qa/shots/power_regen_shots.tscn` (the HUD's health climbing, the glow at dusk) in `documentation/progress/evidence/cp0188/`.
  - Related, all pass: test_eft_test_plan, test_eft_powers, test_eft_power_shove, test_eft_infection, test_eft_injuries, test_eft_items, test_eft_licensing, test_eft_keelung, test_eft_parcels.
- **Found while testing:** a variable without a declared type would not parse (the attribute getter returns a Variant); it now has one.
- **Full QA:** not run (D-198: next with 0190).

### D-203 Brute Shove (WP-108 stage 3)
- **Status:** ACCEPTED (checkpoint 0187) · **Date:** 2026-12-19 · **WP-108 stage 3 of 5 done.**
- **Brute Shove (蠻力推)** (`effects/brute_shove.gd`): for one heartbeat Zhen has a brute's strength.
  - **Who is thrown:** after a 0.25 s wind-up, every infected within 5 m in a 110° wedge ahead, with no wall between, is thrown back.
  - **The throw:** the knockback arc (D-083) at 11 m/s with a low lift lands them about 7 m back. They are stunned while they get up.
  - **Damage:** 15 each. The shove clears a way; it does not kill.
  - **Objects:** loose objects (rigid bodies) in the wedge are pushed too.
  - **Untouched:** anything behind Zhen, off to his side or beyond 5 m.
  - **Seen and heard:** a pale wedge flashes ahead. The grunt and the thump carry 12 m.
  - **Cost:** 15 serum, a 10 s recharge.
  - **The syringe** ("PB-7B", milky yellow) is in a ship chandler's locker in Tamsui. Tamsui's containers can now carry guaranteed items.
- **Its place among the powers:** Uncle Rage spins 360° and hurts; Brute Shove pushes a crowd in front away. It is the way out of a corner, and the repelling half of the outline's Lure Scream.
- **Fixed on the way:** `Infected.fling` set the throw's velocity and then entered Stunned, which stops the body dead. So an infected that was not already stunned was thrown straight up. The signature powers did not show it because their damage staggers first; Brute Shove's light damage does not. The throw is now set after the state change. All power tests, the car's ram test and test_eft_car pass with it.
- **Testing:**
  - test_eft_power_shove, new, 4/4, 18/18 under 3-way load. It checks: the resource and its syringe; the two infected within 5 m ahead thrown more than 3 m, stunned and alive with light damage; the one 8.5 m ahead, the one behind and the one at 107° to the side untouched; a loose crate pushed, the 12 m thump, the serum spent and the power recharging. The test runs along lane B, where the ground is flat; the street north of it starts at a kerb.
  - Pictures: `tools/qa/shots/power_shove_shots.tscn` (three infected tumbling down lane B) in `documentation/progress/evidence/cp0187/`.
  - Related, all pass: test_eft_test_plan, test_eft_powers, the four signature power tests, test_eft_power_walls, test_eft_power_lure, test_eft_power_sense, test_eft_vehicle_ram, test_eft_car, test_eft_items, test_eft_licensing, test_eft_tamsui, test_eft_act3_tamsui. The Tamsui scene runs with 0 errors.
- **Full QA:** not run (D-198: next with 0190).

### D-202 Hive Sense (WP-108 stage 2)
- **Status:** ACCEPTED (checkpoint 0186) · **Date:** 2026-12-19 · **WP-108 stage 2 of 5 done.**
- **Hive Sense (蜂巢感)** (`effects/hive_sense.gd`): for 6 s Zhen feels the hive around him.
  - **What glows:** every living infected within 30 m of him glows red. The glow is a material overlay drawn without the depth test, so it shows through walls, floors and doors.
  - **Refresh:** every 0.5 s the set is checked again around where he stands now. One that leaves the radius or dies stops glowing; one that comes within it starts.
  - **Fade:** the glow fades in and out over 0.4 s, and a faint red ring spreads from him at the start.
  - **Information only:** the sense makes no sound and alerts nobody. Afterwards every body has its own overlay back.
  - **Cost:** 15 serum, a 25 s recharge.
  - **The syringe** ("PB-7H", dark red) is in An-he Hospital's dispensary cabinet (Zhonghe, New Taipei). Zhonghe's containers can now carry guaranteed items, as the lab's do.
- **Why it is allowed through walls:** the rule that powers never reach through walls (WP-128) is about harm. Sensing harms nobody.
- **Testing:**
  - test_eft_power_sense, new, 4/4, 18/18 under 3-way load. It checks: the resource and its syringe; one infected in the open and one behind a wall glowing, the wall confirmed by a ray, while one 45 m away and a dead one do not glow; one taken out of range losing the glow and one coming in gaining it; after 6 s every body restored, nobody alerted, no sound from Zhen, the power recharging.
  - Pictures: `tools/qa/shots/power_sense_shots.tscn` (infected glowing through the lane's walls) in `documentation/progress/evidence/cp0186/`.
  - Related, all pass: test_eft_test_plan, test_eft_powers, test_eft_power_lure, test_eft_power_walls, test_eft_items, test_eft_licensing, test_eft_zhonghe_south. The New Taipei scene runs with 0 errors.
- **Full QA:** not run (D-198: next with 0190).

### D-201 Additional powers: five stages; stage 1, Lure Scream (WP-108)
- **Status:** ACCEPTED (checkpoint 0185) · **Date:** 2026-12-19 · **WP-108 is IN PROGRESS** (stage 1 of 5 done).
- **Before:** four signature powers (Beehive Blast, Divine Slipper, Tapioca Vortex, Uncle Rage; WP-105 to WP-107, WP-128), each found as a syringe. The outline lists five more as an EPIC, one package per power: Lure Scream (a pheromone call that draws or repels infected), Hive Sense (see infected through walls briefly), Brute Shove (heavy knockback), Regenerate (heal at an exposure cost), Puppet (turn an infected against others for a while).
- **Plan:** five stages in the outline's order, one power each. Each is a `PowerDefinition` and a `PowerEffect`, with a syringe placed in a different region, a test and a picture. Upgrades and lab formulas stay with WP-109.
- **Stage 1, Lure Scream (誘嚎)** (`effects/lure_scream.gd`):
  - **The haze:** Zhen throws the call where he looks. A green haze settles on the first surface within 18 m along his view, or on the ground 18 m ahead.
  - **The call:** every infected within 26 m of the haze and more than 4 m from Zhen answers it.
    - Calm, investigating or searching ones go to look at the haze (its nearest walkable point).
    - Ones chasing him lose him: their awareness is wiped and they stand dazed for 0.8 s, then go to the haze.
    - Those within 4 m ignore it. It is a way past a crowd, not out of a fight.
  - **Pulses:** the haze calls again every 1.5 s for 9 s (a noise of 26 m), so more come and the strays come back. Zhen's own scream carries 5 m.
  - **Cost:** 20 serum, a 20 s recharge.
  - **The syringe** ("PB-7L", green) is in the Nangang lab's cold store (Taipei).
- **Repel:** left out. The outline's "draws or repels" is met by drawing, and Brute Shove (stage 3) pushes.
- **Testing:**
  - test_eft_power_lure, new, 5/5 (three runs in a row), 18/18 under 3-way load (in the full QA's load lane). It checks: the resource and its syringe; the haze where Zhen looks and the serum spent; calm infected turned, the chaser broken off and dazed, the close and the far ones not called; the chaser then going to the haze and a calm one reaching it; five pulses over 9 s, the haze gone, the power recharging. The test picks its direction from the navmesh: the lanes there are walled and cut by kerbs.
  - Pictures: `tools/qa/shots/power_lure_shots.tscn` in `documentation/progress/evidence/cp0185/`.
  - Related, all pass: test_eft_test_plan, test_eft_powers, the four power tests, test_eft_power_walls, test_eft_items, test_eft_nangang_lab, test_eft_act2_lab, test_eft_licensing.
- **Full QA (D-198):** import 0 errors, project check OK (750 scripts, 329 scenes, 398 resources), 17 scenes clean, 201/202 tests on the first run. The one failure, test_eft_district_encounters, came from 0184: it counts Xinyi South's loot containers and now met the two stores' parcel lockers. The test now leaves out parcel lockers, as it leaves out outposts, car boots and event crates, and passes. test_eft_power_lure 18/18 under 3-way load.

### D-200 Parcels and the parcel network (WP-117)
- **Status:** ACCEPTED (checkpoint 0184) · **Date:** 2026-12-19 · **WP-117 is complete.**
- **Before:** each store had a parcel shelf behind the counter with random loot (WP-033); the outposts' lockers share the safehouse chest, in Taipei only (WP-118). The outline asked for parcel shelves with random loot, tracking slips pointing to specific parcels (small quests) and sending items between restored stores, shared across outposts and regions.
- **Parcel lockers** (`ParcelLocker`, a LootContainer opening without a search): an orange bank of small doors with "PARCELS" on top.
  - In **every convenience store**, in the corner by the staff door, doors to the sales floor (built with the store). It works only while the store has power ("Parcel locker: no power.").
  - At the **Temple Watch's camp** in Yonghe (New Taipei), at the back by the stools, and in the **Harbour Crew's yard** in Keelung, between their locker and tool cabinet. These always work.
- **The network** (`ParcelNetwork`): every locker opens onto one shared store of 16 slots. Each opening fills it from the global state `parcels`, and every change is written back at once. So what Zhen leaves at the FamiWay is in the 7GO's locker, in Yonghe and in Keelung, and in the save.
- **Named parcels:** four tracking slips (new quest items with icons). Each names an addressee and the locker the parcel waits in:
  - TW-4471, Lee Mei-hua, the FamiWay: a first aid kit and 2 bandages;
  - TW-5208, Chen Wei, the 7GO: 2 batteries and 2 rolls of tape;
  - NT-0912, the Temple Watch, the camp in Yonghe: 3 tins and 2 bottles of water;
  - KL-3350, Ah-Kuan, the Crew's yard in Keelung: 4 shotgun shells and 2 painkillers.
  Opening that locker with the slip in the pocket hands the parcel over (a hint names it, the slip is used). Each parcel comes once, and a second copy of a slip opens nothing.
- **Where the slips turn up:** a new nested table `tracking_slips` on the stores' parcel shelves (so the shelves' random loot now includes slips), in office desks, bedrooms and car boots.
- **Left out:** lockers in Tamsui and at the other hubs; parcels that need delivering (the other way); a fee or delay for sending; more named parcels.
- **Testing:**
  - test_eft_parcels, new, 8/8, 18/18 under 3-way load. It covers: the slips and the shelves; the store lockers and power; parcel TW-4471 handed over; items sent from the FamiWay to the 7GO, where TW-5208 is collected; a second slip opening nothing; a save and load; travel to New Taipei (the camp's locker holds what was sent, NT-0912) and on to Keelung (KL-3350, everything sent still there).
  - Pictures: `tools/qa/shots/parcel_shots.tscn` (the three lockers) in `documentation/progress/evidence/cp0184/`.
  - Related, all pass: test_eft_test_plan, test_eft_items, test_eft_loot, test_eft_store (the locker drawn as one mesh keeps the stores under 60 draw calls), test_eft_store_7go, test_eft_store_power, test_eft_kiosk, test_eft_outpost, test_eft_outpost_travel, test_eft_xinyi_south, test_eft_money, test_eft_licensing, test_eft_act3_fireworks, test_eft_act3_crew, test_eft_act3_temple, test_eft_keelung, test_eft_yonghe_town. The Taipei, New Taipei and Keelung scenes run with 0 errors.
- **Full QA:** not run (D-198: next with 0185).

### D-199 ATM, cash, loyalty points and collectibles (WP-119)
- **Status:** ACCEPTED (checkpoint 0183) · **Date:** 2026-12-19 · **WP-119 is complete.**
- **Before:** every store had an ATM that said "not working yet"; trade was pure barter (D-133) though prices were in NT$; the outline asked for an ATM (a loud break-in, or quiet use with power and a bank card) giving cash for survivor traders, loyalty points from receipts redeemable at kiosks, and collectible magnet and sticker sets with rewards.
- **New items** (quest category, `tools/items/make_money_items.py` writes them and their icons): **NT$100 Notes** (`cash`, stacks of 50, tags trade and cash), **Bank Card**, **Store Receipt** (stacks of 20), and two sets of four: Landmark Magnets (the tower, hillside lanterns, lake at dawn, marble gorge) and Night Market Stickers (bubble tea, stinky tofu, pineapple cake, beef noodles). All original drawings.
- **Where they turn up:** notes in bedrooms, office desks, car boots, police lockers and store counters; bank cards in bedrooms, office desks and car boots; receipts on store counters, parcel shelves, office desks, car boots and in the Taipei 101 mall shops; collectibles (a new nested table, `collectibles.tres`) on store counters, in bedrooms and in the mall shops.
- **Cash at traders:** a note is taken and given at its face value (NT$100), whatever the trader's markup, buy rate or the player's standing (`Trader.is_cash`). Notes paid in join the trader's stock and come back as change on later trades. No new trader menu: notes appear among the goods like any tradeable item.
- **The ATM** (`StoreATM`, through the store's `StorePower`): each store's ATM pays once.
  - **Quiet:** the store has power and Zhen carries a bank card (kept) → NT$2,000 (20 notes).
  - **Loud:** with a crowbar (any pry tool), with or without power → NT$3,000 (30 notes), and an impact noise of 28 m.
  - Otherwise it says what it needs. Afterwards its prompt reads "ATM (empty)". The state is global (`atm/<store id>`).
- **Loyalty points** (`Money`, at any powered kiosk, new service "Loyalty points"): all receipts carried are scanned, 15 points each; the screen lists the rewards with a button each and Back: bottled water 25, canned coffee 30, plasters 40, a bento 50, batteries 60, painkillers 120. Points carry across regions (global `loyalty`).
- **Collector's album** (new kiosk service): files every new piece carried (a duplicate stays in the pocket); a complete set pays once: the magnets a first aid kit and 200 points, the stickers NT$1,000 and 200 points (global `collectibles`).
- **Also changed:** the kiosk's first button takes the focus only if it is still on screen (a quick second choice replaced the buttons and Godot logged an error).
- **Left out:** ATMs outside the convenience stores; card PINs and bank balances; cash-only traders; more sets; selling collectibles at a premium.
- **Testing:**
  - test_eft_money, new, 7/7, 18/18 under 3-way load: the items and their loot; cash at face value in a trade; the ATM refused, forced (loud) and withdrawn (quiet, card kept), then empty; receipts to points, a reward bought, one refused, Back; the album filing a set and paying once, a duplicate kept; everything after a save and load.
  - test_eft_kiosk updated for the two new services.
  - Pictures: `tools/qa/shots/money_shots.tscn` (the 7GO's ATM and kiosk; the album; the points page) and the new icons in `documentation/progress/evidence/cp0183/`.
  - Related, all pass: test_eft_test_plan, test_eft_kiosk, test_eft_trader, test_eft_trade_standing, test_eft_store, test_eft_store_power, test_eft_items, test_eft_loot, test_eft_store_clerk; the Taipei scene runs with 0 errors.
- **Full QA:** not run (D-198: next with 0185).

### D-198 Full QA every 5 packages (amends D-096)
- **Status:** ACCEPTED (checkpoint 0183) · **Date:** 2026-12-19 · **Decided by:** the user ("change the number of packages before full QA to 5 instead of 3").
- **QA:** the full QA suite and stress run (`tools/qa/qa_full.sh`) now run with every fifth checkpoint, at a milestone sign-off, or when the user asks. Every package still runs its own new test (including its 18-run load test), the tests of the systems it touches and the import check, and says in its report when the full run is due.
- **Trade-off:** a regression may be found up to five packages later. In the last twelve packages the full runs found four faults (all in tests or a leak at exit, each fixed the same day).
- **Next full QA:** with checkpoint 0185 (the last was 0180).

### D-197 Survivor clerks (WP-120)
- **Status:** ACCEPTED (checkpoint 0182) · **Date:** 2026-12-19 · **WP-120 is complete.**
- **Before:** the two stores in Xinyi South (the FamiWay, Zhen's, and the 7GO) were empty and could be claimed as outposts (WP-118); the outline asked for stores run by surviving clerks, with trading, rumours and quests, whose state follows world events.
- **Ah-Bing, the 7GO's night clerk** (`StoreClerk`, a Survivor placed by `StoreClerk.place` in the counter's staff gap, facing the sales floor; protected; in the 7GO's green). He is new to the cast: a minor character, not in the bible's list, as the outline asks for clerks. "Talk to Ah-Bing" opens a dialogue built each time:
  - **Trade:** the dialogue closes, then his trader opens (`seven_go_clerk.tres`: water, noodles, onigiri, tea eggs, batteries, bandages, painkillers, tape; he wants medicine; no faction).
  - **News:** a rumour, a new one each in-game day.
  - **A favour:** one at a time ([constant StoreClerk.REQUESTS], four in turn: batteries for tins, bandages for a box of 9 mm, water for painkillers, tape for batteries). The choice to hand them over appears only when Zhen carries them; the next favour comes the following day.
- **The store follows the world** (`catch_up` before each talk, and WorldEvents now records the hours of each region's last horde and supply drop):
  - each new day one of each item below his starting stock comes back on the shelf;
  - a supply drop in the region in the last day adds two bottles of water and two tins, once;
  - for 12 hours after a horde through the region, or while the region's threat is Extreme, the shutter is down ("Not today...").
- **Kept:** the clerk's day, favour and the last drop seen in the global `clerk/seven_go`; his stock in `trade/seven_go_clerk` (both saved).
- **Also changed:** a world event now tries every zone, in a random order, for a fitting spot (it tried eight random picks, and a supply drop could fail to find open sky).
- **Left out:** clerks in other regions' stores (there are none yet: WP-124); the clerk's own story; the 7GO claimed as an outpost changing his trade.
- **Testing:**
  - test_eft_store_clerk, new, 4/4 (three runs in a row), 18/18 under 3-way load: Ah-Bing behind the counter; the dialogue and the trade it opens, the daily news; a favour refused, met, and the next one a day later; the restock, the drop's share, the shutter after a horde; saved.
  - Pictures: `tools/qa/shots/store_clerk_shots.tscn` (Ah-Bing at his counter) in `documentation/progress/evidence/cp0182/`.
  - Related, all pass: test_eft_test_plan, test_eft_dialogue, test_eft_kiosk, test_eft_outpost, test_eft_outpost_travel, test_eft_store, test_eft_store_7go, test_eft_store_power, test_eft_survivor, test_eft_trader, test_eft_trade_standing, test_eft_world_events, test_eft_xinyi_south, test_eft_district_encounters, test_eft_hero_models; the Taipei scene runs with 0 errors.

### D-196 The household: roles and food (WP-054)
- **Status:** ACCEPTED (checkpoint 0181) · **Date:** 2026-12-19 · **WP-054 is complete.**
- **Before:** the companions join through the story (Ah-Hui after the Supply Run, Uncle Kao in the building, Maya after the market, Jun if he lives; Captain Chen stays by his boat) and live in or around the flat, but did nothing there. The outline asked for roles with passive benefits and needs.
- **Recruiting** stays with the story: a companion is a resident once their flags are set ([constant Household.PEOPLE]: `a1_hui_home`; `a1_kao`; `a2_maya_joined`; `a2_jun_alive` and `a2_hospital_done`). No new recruitable strangers.
- **Roles** (`Household`, a child of the SafehouseInterior; the board is the flat's whiteboard, "Household: who does what", `HouseholdMenu`): each resident has one; each starts in the bible's (Ah-Hui cook, Uncle Kao guard, Maya medic, Jun scavenger).
  | Role | Effect |
  |---|---|
  | Cook | after sleeping in the flat Zhen wakes with hunger and thirst +30 |
  | Medic | sleep in the flat heals 1.5 times as much (with the generator's 1.5, D-193); bleeding stopped on waking |
  | Guard | infected outside the flat no longer stop Zhen sleeping (as the barricades) |
  | Crafter | work at the bench takes 0.75 of the time (with the crafting skill, D-194) |
  | Scavenger | two useful things in the flat's storage each morning |
  | Mechanic | the district's vehicles' engines mended 20 a day |
  | Informant | the district's stores on the map; a rumour each day |
- **Food:** each new day every resident eats one thing (tins, noodles, bentos and the like) from the fridge or the chest. A day without makes them hungry; two in a row and their role does nothing until they eat. The board shows who is hungry and the food left.
- **Days** pass with the world's hours while the safehouse's region is loaded, and with sleep (the time-skip group). Roles, the day and the hunger are in the global state `household` (saved).
- **Left out:** loyalty and fates (the story's), leaving for hunger (it would change the endings), more than one person counting for a role, companions working outside Taipei.
- **Testing:**
  - test_eft_household, new, 6/6, 18/18 under 3-way load: the board before anyone joins; residents, starting roles, a role changed on the board; food and hunger stopping work; a fed day (the scavenger's finds, the mechanic's repair); the informant's map, the crafter's and medic's factors; the cook's breakfast and the guard's watch at the bed; the saved state.
  - test_eft_interior_layout, test_eft_safehouse and test_eft_safehouse_upgrades pass with the board on the whiteboard.
  - Pictures: `tools/qa/shots/household_shots.tscn` (the board; the menu with three residents, one hungry) in `documentation/progress/evidence/cp0181/`.
  - Related, all pass: test_eft_test_plan, test_eft_interior_layout, test_eft_safehouse, test_eft_safehouse_upgrades, test_eft_sleep, test_eft_crafting, test_eft_skills, test_eft_act1_end, test_eft_act2_market, test_eft_final_choice, test_eft_endings; the Taipei scene runs with 0 errors.

### D-195 The scooter (WP-060)
- **Status:** ACCEPTED (checkpoint 0180) · **Date:** 2026-12-19 · **WP-060 is complete.**
- **Before:** two bodies, the sedan and the delivery truck (WP-057, D-135); the outline asked for a two-wheeler with lean and a balance assist, a Taiwanese scooter.
- **The body** (`DrivableCar.BODIES[&"scooter"]`, `_build_scooter`): a 125 cc scooter in one of five city colours: apron, floorboard, the body under the seat, seat, handlebars with a headlight, a top box, tail light and plate (boxes, as the project's other placeholders). Two wheels to see on the centre line; four physics wheels set 0.24 m either side carry it.
- **Riding** (`_two_wheels`): a balance assist (a spring and damper on the frame's roll, scaled by its inertia) keeps the frame level, standing or moving; the body leans into a turn (up to 0.38 rad, with speed); the steering lock shrinks with speed (a scooter is steered by leaning: 0.42 rad standing, a third of that at 36 km/h); the suspension is stiff and the centre of mass low so the frame rolls under 12° in a hard turn. Brakes and handbrake are a fifth of a car's. 140 kg, pulls to about 28 km/h in 2 s.
- **Other numbers:** heard 18 m away driving, 7 m idling (a car 28 and 12); a 5 L petrol tank, 0.25 a km; ramming does 0.4 of a car's damage and costs it more speed; 4 slots under the seat ("Lift the seat"); "Ride".
- **In the open:** an infected within 1.5 m of a scooter going slower than 12 km/h drags the rider off (he is put at the nearest free exit).
- **Placed:** one in Xinyi South beside the car, a quarter of a tank. It travels between regions like the cars (Vehicles records its body).
- **Left out:** a pillion; falling off at speed; a motorcycle body; the rider's camera leaning.
- **Testing:**
  - test_eft_scooter, new, 4/4: the scooter in Xinyi South (Ride, two wheels, storage, upright); ridden (speed, upright, the turn, the lean); quieter than a car; dragged off when slow.
  - The car, vehicle, Xinyi South, district and safehouse tests pass with it parked there.
  - Pictures: `tools/qa/shots/scooter_shots.tscn` (from the side; from behind, leaning) in `documentation/progress/evidence/cp0180/`.
  - Related, all pass: test_eft_test_plan, test_eft_car, test_eft_vehicle_boot, test_eft_vehicle_damage, test_eft_vehicle_ram, test_eft_vehicle_travel, test_eft_xinyi_south, test_eft_district_encounters, test_eft_travel, test_eft_safehouse, test_eft_interior_layout.
  - Full QA (D-096): import 0 errors, project check OK (732 scripts, 324 scenes, 378 resources), 16 of 17 scenes clean, 196/197 tests on the first run. Both faults came from the scooter and are fixed: test_eft_hero_models took the last DrivableCar in Taipei (now the scooter) for the sedan, and the Taipei region scene leaked at exit the steering-wheel node a scooter never adds (now freed). After the fixes the Taipei scene runs with 0 errors and test_eft_hero_models passes; test_eft_scooter 18/18 under 3-way load.

### D-194 Skills (WP-090)
- **Status:** ACCEPTED (checkpoint 0179) · **Date:** 2026-12-19 · **WP-090 is complete.**
- **Before:** Zhen got no better at anything; the outline asked for small, noticeable effects.
- **Skills** (`game/systems/skills/skills.gd`): six skills, levels 1-5 at 40, 120, 260, 480 and 800 experience, kept in the global state `skills` (saved; a new game starts at nothing).
  | Skill | Grows by | Each level |
  |---|---|---|
  | Endurance | sprinting (1 a second) | stamina comes back 6% faster (a regeneration modifier) |
  | Scavenging | the first search of a container (8) | searches take 5% less time |
  | Weapon handling | each shot (1) | reloads take 5% less time |
  | Melee | each hit (4) | blows do 5% more damage |
  | Crafting | each thing made at the bench (12) | work takes 5% less time |
  | Medical | each medical item used (8) | healing items restore 5% more |
- A new level is told once ("Scavenging 2: you search faster."). The journal's Standing page lists the six with their experience ("Scavenging 2 (150/260)").
- **Where it acts:** `LootContainer` (search time, experience on the first search), `RangedWieldable` (reload time, experience per shot), `MeleeWieldable` (damage, experience per hit), `CraftingMenu` (work time) and `Workbench.craft` (experience), `MedicalItemPD.use` (healing, experience), and a child "Skills" of the EFT player (sprinting, the stamina modifier).
- **Left out:** choosing skills or perks; skills for driving, stealth and trading; losing experience.
- **Testing:**
  - test_eft_skills, new, 7/7, 18/18 under 3-way load: levels and factors, kept in the global state; a container searched sooner at scavenging 2; the melee factor; reload, crafting and healing factors, a bandage healing 5% more; the bench's work time; sprinting experience and the stamina modifier; the Standing page.
  - The weapon tests (melee, ranged, improvised, rare firearms, first-person weapon), loot, crafting, factions and infection still pass with the hooks in place: experience gained during a test does not change what they check.
  - Related, all pass: test_eft_test_plan, test_eft_crafting, test_eft_factions, test_eft_firearms_rare, test_eft_fp_weapon, test_eft_loot, test_eft_melee, test_eft_melee_arsenal, test_eft_ranged, test_eft_ranged_improvised, test_eft_infection, test_eft_trade_standing, test_eft_safehouse_upgrades, test_eft_world_events.

### D-193 Safehouse upgrades (WP-046)
- **Status:** ACCEPTED (checkpoint 0178) · **Date:** 2026-12-19 · **WP-046 is complete.**
- **Before:** the flat (WP-010, WP-044, WP-045) had a bed that saves, storage and a workbench; its door already could not be broken (D-010).
- **SafehouseUpgrades** (`game/world/safehouse/safehouse_upgrades.gd`, a child "Upgrades" of the SafehouseInterior): four build sites, each a taped outline with a plank, saying what it needs ("Build: Rain collector (2 wood planks, 1 duct tape, 2 cloth rags)"). Materials come from Zhen's pockets first, then the flat's chest and fridge (the workbench's rule, WP-045); building makes a little hammering noise. Built is a MissionManager flag `upgrade/<id>`; the water and the last treatment are in the global state `safehouse_upgrades`.
  - **Rain collector** (the balcony's east end; planks, tape, rags): while it rains, one bottle of water per 3 hours of full rain, at most 4 waiting; it fills during sleep too (it is in the time-skip group); "Take water" puts them in the pockets.
  - **Generator and lights** (the balcony; car parts, two butane canisters, two batteries): the lanterns become bright white lights, and sleep in the flat heals 1.5 times as much.
  - **Barricades** (the hall; planks, scrap wood, tape): boards across the hall window; infected outside the flat no longer stop Zhen sleeping (the bed's 20 m rule now counts only infected inside the safe zone).
  - **Medical station** (the living room; rags, two glass bottles, kaoliang): "Treat wounds" stops bleeding and restores 25 health, then needs 12 in-game hours.
- **Placed** clear of the flat's doorways and furniture (the balcony's glass doors need 0.9 m on both sides, so the balcony pieces sit at its east end), inside the safe zone.
- **Left out:** further tiers; upgrades for outposts (WP-117 has its own); the generator using fuel.
- **Testing:**
  - test_eft_safehouse_upgrades, new, 6/6, 18/18 under 3-way load: the four sites; building (refused, then built from pockets and the chest); the rain collector (rain, sleep, the cap, taking); the generator's lights and healing; the barricades (an infected below in the street, then one inside); the medical station and its wait.
  - test_eft_interior_layout and test_eft_safehouse (the walk in, the start on the balcony) pass with the sites in place.
  - Pictures: `tools/qa/shots/safehouse_upgrades_shots.tscn` (the sites, then all four built) in `documentation/progress/evidence/cp0178/`.
  - Related, all pass: test_eft_test_plan, test_eft_safehouse, test_eft_interior_layout, test_eft_sleep, test_eft_crafting, test_eft_weather, test_eft_music, test_eft_licensing.

### D-192 Music and the radio heard (WP-094)
- **Status:** ACCEPTED (checkpoint 0177) · **Date:** 2026-12-19 · **WP-094 is complete.**
- **Before:** no music in play (the Music bus carried only the end card); the radio (WP-070) and the mother's messages were text, though the voice script already had Lulu's ten radio lines and six messages from Mom, voiced (WP-142).
- **The music** (`tools/audio/make_music.py`, our own compositions, synthesised and seeded): calm (D minor pad and electric piano, 72 bpm), tense (drone, heartbeat bass, tremolo cluster, 90 bpm), combat (synth drums and a bass ostinato, 128 bpm), safe (F major pad and music box, 66 bpm); seamless loops, Ogg Vorbis, project-owned.
- **MusicDirector** (`game/audio/music_director.gd`, a child "Music" of the EFT player, Music bus), twice a second:
  - **combat:** an infected within 25 m chasing, attacking or breaking a door, or a gunshot within 35 m in the last 8 s; held 6 s.
  - **tense:** an infected within 40 m investigating, searching or chasing, or any within 12 m; held 4 s.
  - **safe:** inside a safe zone. **calm:** otherwise, and calm is mostly silence: one pass of its loop, then at least 3 minutes before the next.
  - Cross-fades (2 s in, 4 s out); 8 dB down while anything plays on the Voice bus. The infected are found with a physics query (there is no infected group).
- **The radio heard** (`RadioSchedule`, `RadioPlayback`): Midnight Taipei is now Lulu's ten voiced segments (`radio.01`-`radio.10`), unlocked through the story and heard **in order** (the next one after each is heard; the newest repeats when all are heard); after `radio.06` ("This next song goes out to...") the station plays its song (`radio_song`, band-limited like a radio). The emergency service keeps its newest-bulletin rule; its first bulletin is the voiced `kiosk.emergency_2`, and every bulletin starts with the attention tone (`ebs_tone`). Words come from the voice script, so subtitles and audio match. The custom Lulu texts of D-189 are replaced.
- **The mother** (`Discoveries`): her messages are the six voiced `phone_mum` lines, unlocked through the acts (the fever night, the tower, the studio, meeting Fei, the night held, the last night); each plays as it arrives, and again when chosen in the journal. D-189's three written messages are replaced.
- **The journal** plays what is on air when it opens (the segment it marked heard: the shown and the heard segment are the same) and any voiced entry Zhen chooses.
- **Left out:** music for the menus; stingers (a hit on discovery); the later emergency bulletins voiced (they would need new script lines and the voice tools).
- **Testing:**
  - test_eft_music, new, 5/5: the four looping streams; the mood (calm, safe, tense, combat, held, calm); combat's fade-in; the radio's order and words, the bulletin's voice and tone; the tone and bulletin on opening the journal, the song after radio.06, Mom's message on arrival. Ducking is not checked headless (no bus meters there): a listening item in AUDIO_CHECKLIST.
  - test_eft_discoveries updated to the voiced ids, and checks that the segment shown on opening is the one heard.
  - Evidence: spectrograms of the six files in `documentation/progress/evidence/cp0177/`.
  - Related, all pass: test_eft_discoveries, test_eft_test_plan, test_eft_licensing, test_eft_voice_lines, test_eft_audio_ambience, test_eft_audio_feedback, test_eft_dialogue, test_eft_routes, test_eft_factions, test_eft_world_events, test_eft_world_map.
  - Full QA (D-096): import 0 errors, project check OK (725 scripts, 322 scenes, 378 resources), 17 scenes clean, 194/194 tests on the first run; test_eft_music 18/18 under 3-way load.

### D-191 World events (WP-067)
- **Status:** ACCEPTED (checkpoint 0176) · **Date:** 2026-12-19 · **WP-067 is complete.**
- **Before:** the infected kept to their zones' budgets; nothing happened in a region unless the story or Zhen made it.
- **WorldEvents** (`game/systems/events/world_events.gd`, a child "WorldEvents" of the EFT player): counts in-game hours while the world runs (story mode, `GameTime`). Every 8 hours (`EVERY`), once the fever night is over (`a1_fever_done`), a 60% chance (`CHANCE`) of one event in the region Zhen is in:
  - **A supply drop:** a helicopter drops a crate in one of the region's infected zones, on its walkable ground and under the open sky (never in a safe zone or in a wall): two waters, two tins, a bandage, painkillers, 9 mm rounds. Told by direction and distance ("about 120 m to the north-east").
  - **A distress call:** a voice on FM 91.3 and a stash where the caller hid it (anywhere in a zone, indoors too): a bandage, a first-aid kit, shells, batteries, noodles.
  - **A horde:** eight infected come in at a zone at least 40 m from Zhen and walk (Investigate) to the zone farthest from there.
  - A crate waits a day (`DROP_HOURS`); the map marks it (WP-064); once searched it is off the map and gone after (whatever was left, others took).
- **Kept:** the hours, the next roll and the crates in the global state `world_events` (saved with the game, cleared by a new game); a crate still waiting is put back when its region loads.
- **Left out:** abandoned vehicles (a car with fuel and a boot) and distress calls that become missions; events in regions Zhen is not in.
- **Testing:**
  - test_eft_world_events, new, 6/6, 18/18 under 3-way load: a supply drop (on the walkable ground, under the open sky, on the map, its items); opening it; a stash expiring; a horde away from Zhen walking off; a crate put back on load; the schedule.
  - test_eft_district_encounters leaves event crates out of Xinyi South's container count, as it does outposts and boots.
  - Pictures: `tools/qa/shots/world_events_shots.tscn` (a crate in a lane; the map marking it) in `documentation/progress/evidence/cp0176/`.
  - Related, all pass: test_eft_test_plan, test_eft_world_map, test_eft_population, test_eft_district_encounters, test_eft_loot, test_eft_player, test_eft_save_fixtures, test_eft_regions_save_1_write, test_eft_regions_save_2_read, test_eft_region_threat, test_eft_licensing, test_eft_safehouse.

### D-190 Fog and storms (WP-066)
- **Status:** ACCEPTED (checkpoint 0175) · **Date:** 2026-12-19 · **WP-066 is complete.**
- **Before:** the weather (WP-131, D-092; every region since D-182) had clear, overcast and rain on a seeded chain of 3-hour blocks, with wet streets, rain masking quiet sounds and shortening sight.
- **Fog** (`Weather.State.FOG`): forms only in blocks starting 20:00-08:00 (by day the chain's fog is low cloud: overcast) and eases in and out more slowly than rain. The haze thickens a great deal (the lighting's fog and volumetric fog). Infected see 0.55 as far (`FOG_SIGHT_LOSS` 0.45); sounds carry as in clear weather.
- **Storm** (`Weather.State.STORM`, a typhoon's edge): follows rain (6%) or overcast (1%), never clear weather, and stays (50% a block). Full rain with `wind`: the drops are driven sideways and faster, the hiss is louder, the day darker and the sky slate. Quiet sounds carry 0.45 as far (`STORM_MASK` on top of the rain's), every other sound 0.8 (`STORM_MASK_ALL`); sight about 0.6, never below `MIN_SIGHT` 0.4.
- **The chain** is now 5 x 5 ([constant Weather.CHAIN]); over 2000 blocks about 2% fog and 3% storms, a storm about two blocks long. Plain rain has no wind: its effects are as before.
- **Told:** a story in progress hears once as a storm or fog comes ("A typhoon is coming in...", "Fog is rolling in...").
- **Saved:** fog and wind with the weather; the console's `weather` takes fog and storm.
- **Left out:** wind pushing the player or the car; damage from a storm; a typhoon warning on the radio.
- **Testing:**
  - test_eft_weather_extremes, new, 4/4, 18/18 under 3-way load: fog's haze and sight; a storm's rain, wind, sounds and sight; the chain over 2000 blocks; fog and wind saved.
  - test_eft_weather's chain check counts five states now (clear, overcast and rain still checked as before).
  - Pictures: `tools/qa/shots/weather_extremes_shots.tscn` (Keelung and Tamsui clear, in fog at 07:00, in a storm) in `documentation/progress/evidence/cp0175/`.
  - Related, all pass: test_eft_weather, test_eft_test_plan, test_eft_region_weather, test_eft_noise, test_eft_perception, test_eft_audio_ambience, test_eft_time_of_day, test_eft_act1_day1, test_eft_footsteps, test_eft_sleep, test_eft_region_looks.

### D-189 Notes, phones and the radio (WP-070)
- **Status:** ACCEPTED (checkpoint 0174) · **Date:** 2026-12-19 · **WP-070 is complete.**
- **Before:** the bible's section 10 (the radio, phones, notes) had the lobby guard's note and DJ Lulu's broadcast at the end; nothing kept what Zhen read, and the `journal` pages were Standing and Routes.
- **Discoveries** (`game/systems/discovery/discoveries.gd`): a catalogue of 17 entries in four kinds (notes and documents, phones, voice messages, evidence). Found once, kept as MissionManager flags `found/<id>` (saved with the missions).
  - **With a prop (9):** residents' notes, Penglai memos, a tide table, a fuel log, three abandoned phones, two in each region but Tamsui and Songshan (one each). `DiscoveryDirector` (a child "Discoveries" of the EFT player) places them when a region loads, near an anchor: a named node (the safehouse's street door), a store's sales floor, or a road out. A spot must be level ground, clear of anything, in the anchor's sight within 5 m, and outside every road out's zone (reading there would bring up the journey's offer).
  - **Reading** shows a card (title and text; it closes after a while, on Escape, or when Zhen walks away) and adds the entry. The flyer at the store's till offers the painkillers request (`board_medicine`).
  - **By the story (8):** Zhen's mother's three voice messages from Los Angeles (after the fever night, after Act 2, on the last night), the four pieces of evidence, the lobby guard's note: known when their flags are set ("A voice message got through").
- **RadioSchedule** (`radio_schedule.gd`): Zhen's phone has an FM tuner. Two channels by hour: FM 91.3, the emergency service (06:00-22:00, from the first day: four segments as the city falls), and FM 103.7, Midnight Taipei (22:00-03:00, once Lulu has answered on 89F: five segments). Each plays its newest segment whose flag is set; the director says once when something new is on air.
- **The journal's third page** (`JournalPanel`): J now turns Standing, Routes, the Journal, closed. The radio now (and what was heard), then each kind with its entries; the chosen entry in full. Opening it listens to the radio. The mouse is freed while it is open; the mission panel steps aside.
- **Left out:** spoken audio for the radio and the messages (WP-094, music and radio content); photos and videos on the phones; more props per region.
- **Testing:**
  - test_eft_discoveries, new, 6/6: Taipei's three props placed; reading the flyer (card, journal, mission offered); a voice message by the story; the radio by hour and story; the journal page by J; every other region places its props.
  - Pictures: `tools/qa/shots/discovery_shots.tscn` (a note by the safehouse door, a phone on the road, the card, the journal page) in `documentation/progress/evidence/cp0174/`.
  - Related, all pass: test_eft_test_plan, test_eft_factions, test_eft_routes, test_eft_player, test_eft_licensing, test_t101_missions, test_eft_mission_supply_run, test_eft_kiosk, test_eft_story_graph, test_eft_world_map, test_eft_act1_day1, test_eft_act1_end, test_eft_inventory_ui, test_eft_gamepad_ui, test_eft_travel, test_eft_safehouse, test_eft_save_fixtures.
  - Full QA (D-096): import 0 errors, project check OK (717 scripts, 320 scenes, 378 resources), 17 scenes clean, 191/191 tests on the first run; test_eft_discoveries 18/18 under 3-way load.

### D-188 The map (WP-064)
- **Status:** ACCEPTED (checkpoint 0173) · **Date:** 2026-12-18 · **WP-064 is complete.**
- **Before:** the `map` action (M, Back held on a pad) was bound and did nothing; `RegionDefinition.map_rect` and the kiosk's printed district map (flag `map/<district>`, WP-116) waited for it.
- **WorldMap** (`game/ui/map/world_map.gd`), a CanvasLayer child of the EFT player, in story mode and free roam:
  - **Here:** the region inside its `map_rect`, drawn as a height picture: rays straight down over a grid of at most 256 cells a side (2 m cells at least), coloured as water or nothing, low ground, street, low things, and buildings lighter the taller. The street level is a low quarter of a coarse 20 x 20 sample. Twelve rows are added a frame while the map is open; the finished picture is kept for the session, per region.
  - **Markers:** Zhen (an arrow with his heading), the roads out (`TravelExit`, named for where they go), the safehouse (`SafeZone`), claimed store outposts (by brand), the district's stores once its map has been printed at a kiosk, and the tracked mission's current objective (its `ObjectiveArea` or `ObjectiveTarget`).
  - **Greater Taipei:** the five regions, each visited or not, the one Zhen is in, and its threat level (`RegionThreat`, D-186); the title names the region and its danger.
  - M, Back or Escape closes it; the mouse is freed while it is open and given back as it was. The world keeps running (like the Standing screen).
- **Why a height picture and not the navigation meshes:** Taipei's streets have no navigation mesh (KI-045), so a map drawn from the meshes showed almost nothing there; rays read whatever has collision.
- **Left out:** zoom and pan; fog of war (the whole region shows on arrival); markers for points of interest without a node to find.
- **Testing:**
  - test_eft_world_map, new, 5/5, 18/18 under 3-way load: open and close, the height picture in Taipei's map_rect, the markers, the printed map's stores, the overview and the kept picture.
  - Pictures: `tools/qa/shots/world_map_shots.tscn` (Taipei with the district map printed, Keelung, Tamsui) in `documentation/progress/evidence/cp0173/`.
  - Related, all pass: test_eft_test_plan, test_eft_player, test_eft_input, test_eft_rebinding, test_eft_gamepad_ui, test_eft_kiosk, test_eft_outpost, test_eft_travel, test_eft_region_threat, test_eft_inventory_ui, test_eft_objectives, test_eft_mission_supply_run, test_eft_accessibility.

### D-187 Trading by standing (WP-056)
- **Status:** ACCEPTED (checkpoint 0172) · **Date:** 2026-12-18 · **WP-056 is complete.**
- **Before:** traders (WP-052: Sister Hsu, the Temple Watch's quartermaster) bartered by item value with a markup and a buying rate; a trade raised the faction's standing, but standing did not change the prices.
- **Prices by standing** (`Trader.TIER_PRICES`, `price_factors()`): a trader with a faction sells at 90% and buys at 110% when Zhen is Friendly with it, 80% and 120% when Trusted. Wary and Neutral keep the base prices (Hostile already refuses to trade). Selling prices round up, buying prices down, so a better standing never costs Zhen.
- **The menu** (`TraderMenu.standing_line`): under the trader's note, "Standing: Friendly. Prices 10% lower, and 10% more for what you bring." or "Standing: Neutral. Ordinary prices."
- **A second trader:** Ah-Kuan, the Harbour Crew's storekeeper (`game/systems/trade/traders/harbour_crew.tres`), at a crate stack beside the Crew's office in Keelung's port: rounds, shells, batteries, water, tins, noodles, tape; he wants food and medicine and pays their full value for them. His stores stay shut until Fei has met Zhen (`a3_fei_met`).
- **Left out:** prices that move with supply (a trader's stock refills only as WP-052 set); traders for the Port Authority and Penglai.
- **Testing:**
  - test_eft_trade_standing, new, 4/4, 18/18 under 3-way load: Sister Hsu's prices at four standings; the menu line; Ah-Kuan's stores shut until Fei knows Zhen; trades balanced by value and adding Crew standing.
  - Related, all pass: test_eft_test_plan, test_eft_trader, test_eft_act3_crew, test_eft_act3_authority, test_eft_act3_lastship, test_eft_act4_keelung, test_eft_keelung_port, test_eft_factions, test_eft_victor.

### D-186 Regional threat (WP-068)
- **Status:** ACCEPTED (checkpoint 0171) · **Date:** 2026-12-18 · **WP-068 is complete.**
- **Before:** every region had a fixed threat (`RegionDefinition.threat`: Taipei 1.0, New Taipei 1.2, Tamsui 1.3, Keelung and Songshan 1.4) that scaled its infected budget.
- **RegionThreat** (`game/systems/regions/region_threat.gd`): a region's threat now = its authored threat + the story's effects - the kills there, never below 0.3.
  - **The story** (flags, nothing to save):
    - Act 2 over (`a2_done`): Taipei +0.15 and New Taipei +0.1, as the city fills with the turned.
    - The Temple Watch's night held (`a3_night_held`): New Taipei -0.2.
    - The runway cleared (`a4_runway_cleared`): Songshan -0.3.
    - The last night begun (`a4_last_night_started`): Keelung +0.4 (Extreme); over (`a4_last_night_done`): -0.25.
  - **The kills:** each infected that dies in a region takes 0.004 off its threat, at most 0.25 (`RegionManager.kills`, saved with the region manager's data).
  - **Levels:** Low (under 0.9), Moderate (under 1.2), High (under 1.5), Extreme.
- **What it moves:**
  - **Spawns:** the population manager's budget as a region loads (unchanged code, now with the moving value).
  - **Travel:** the offer names the danger where the road goes ("Danger there: High.").
  - **Missions:** `MissionDefinition.required_threat_below` ({region: level}) blocks a mission until the region is below that level. No story mission uses it yet.
- **Left out:** loot by threat (each region keeps its authored loot scale), and a threat that recovers after culling.
- **Testing:**
  - test_eft_region_threat, new, 6/6: the authored values, the story's effects, Taipei's budget after Act 2 (14 = 12 x 1.15), the kills and their cap and save, a gated mission, the travel line.
  - Related, all pass: test_eft_test_plan, test_eft_regions, test_eft_travel, test_eft_population, test_eft_missions, test_eft_objectives.
  - Full QA (D-096): import 0 errors, project check OK (707 scripts, 318 scenes, 377 resources), 17 scenes clean, 187/188 tests on the first run (the one failure, test_eft_district_encounters, counted the 0170 car boot as a district container; fixed and passing). The run was cut off by a workspace restart after 80 tests; the other 108 ran with run_some.sh on the same tree, all passing. test_eft_region_threat 18/18 under 3-way load.

### D-185 The car's boot (WP-059)
- **Status:** ACCEPTED (checkpoint 0170) · **Date:** 2026-12-18 · **WP-059 is complete.**
- **Before:** vehicle positions and state were already saved, per region by the scene and across regions by Vehicles (WP-065 stage 2). There was no boot.
- **The boot** (`DrivableCar._add_boot`): a box at the car's back with the loot container script as player storage.
  - It opens without a search: 12 slots in a sedan, 20 in a delivery truck. The prompt reads "Open boot".
  - It is on the interactable layer and in the car's collision exceptions, so the car never collides with it.
  - Stowing the car takes it off the interactable layer; unstowing puts it back.
- **Contents that travel** (`Vehicles.boot_data`, `apply_boot`, `_follow_boot`):
  - A car never driven out keeps its boot in the scene's state, like any container.
  - A car driven to another region carries its boot in its record as [slot, item id, quantity, charge] (a weapon's rounds are its charge).
  - The record is written on departure, kept current as things go in and out (walking away and back finds them), saved with the game, and put back in the boot wherever the car is placed: arrived, adopted, spawned or returned.
- **The outposts' locker** finds the safehouse chest among player storage by its id, so the boots do not disturb it.
- **Testing:**
  - test_eft_vehicle_boot, new, 4/4:
    - the boot, its place and its kind;
    - a pistol with 5 rounds and 3 waters put in at Taipei arrive in New Taipei;
    - bandages added there are still there after walking to Taipei and back, and the stowed car's boot is closed;
    - a save and load gives the boot as saved.
  - 18/18 under 3-way load.
  - Related, all pass: test_eft_vehicle_travel, test_eft_car, test_eft_vehicle_damage, test_eft_fuel, test_eft_outpost_travel, test_eft_outpost, test_eft_safehouse, test_eft_vehicle_ram, test_eft_act3_road, test_eft_first_day, test_eft_save_fixtures, test_eft_regions_save_1_write, test_eft_regions_save_2_read, test_eft_act4_keelung, test_eft_tamsui, test_eft_inventory_ui, test_eft_test_plan.

### D-184 The car and the infected: ramming and the horn (WP-061)
- **Status:** ACCEPTED (checkpoint 0169) · **Date:** 2026-12-18 · **WP-061 is complete.**
- **Before:** the car treated infected and people as kinematic bodies: no crash, no damage. It stopped against them. Its engine already made noise while running.
- **Ramming** (`DrivableCar._ram_scan`, `_ram`):
  - **Detection:** each physics frame while the car moves faster than 2.5 m/s, a box round its body (0.3 m wider, 1.2 m taller, 0.8 m longer) looks for infected on the AI layer. The infected's kinematic bodies gave no usable contacts in `_integrate_forces`, so contacts are not used.
  - **The hit:** an infected moved towards faster than 2.5 m/s takes 14 damage per m/s above that (blunt, staggering), from the driver. A walker (100) dies at about 40 km/h; a brute (260) needs about 70.
    - It is thrown (`Infected.fling`) along the car's way at 0.7 of its speed and 2.5 m/s up, and bleeds (ImpactFx).
    - The car keeps 0.9 of its speed and takes no crash damage. A quieter crash sound plays and an impact noise goes out.
  - **Once per pass:** the same body is left alone for 1.5 s (it lands ahead of the car), and the dead are not hit again.
  - People (survivors, guards) are not rammed.
- **The horn** (`DrivableCar.honk`, sprint while driving): a 45 m vehicle noise at full loudness and a two-tone horn (`tools/audio/make_weapons.py`, which can now remake chosen sounds only: `Vehicles/horn`), at most every 0.8 s. CONTROLS.md and the audio checklist list it.
- **Left out:** infected clinging to the car or blocking it on purpose.
- **Testing:**
  - test_eft_vehicle_ram, new, 4/4:
    - a stunned walker on Xinyi Road run into at about 50 km/h dies, is thrown and bleeds; the car is undamaged and hits it once;
    - the car loses no more than it gains;
    - crept into, a walker is untouched;
    - the horn is heard 30 m away and does not sound twice at once.
  - 18/18 under 3-way load.
  - Related, all pass: test_eft_test_plan, test_eft_car, test_eft_vehicle_damage, test_eft_vehicle_travel, test_eft_fuel, test_eft_input, test_eft_audio_feedback, test_eft_impact_fx, test_eft_noise, test_eft_licensing, test_eft_first_day, test_eft_outpost_travel, test_eft_act3_road, test_eft_infected_base.

### D-183 Vault and climb (WP-008)
- **Status:** ACCEPTED (checkpoint 0168) · **Date:** 2026-12-18 · **WP-008 is complete.**
- **EFTVault** (`game/player/eft_vault.gd`), a child "Vault" of the EFT player, physics priority -1 (before the player's own). On a jump press on the floor it looks ahead along the body's facing:
  1. A ray at knee height (0.45 m) finds a face within 1 m of the body's front. A sloping face is ignored.
  2. A ray down just past the face finds the top, starting under a roof if there is one. The top's height above the feet decides:
     - 0.6 to 1.1 m: a vault;
     - 1.1 to 1.8 m: a climb;
     - anything else: the ordinary jump.
  3. The top's depth is stepped out in 10 cm steps. Another step within 0.6 m and less than 0.4 m higher means stairs, and the jump goes ahead as usual.
  4. **Vault:** the top is no deeper than 0.9 m and there is floor beyond it no higher than the top. The body goes up, over and down onto that floor. A deeper top (a crate, a wall's broad cap) is climbed onto instead.
  5. **Climb:** the body ends standing on the top, 0.45 m in from the face.
- **Room:** the body's box (a touch smaller than the standing box) must fit at every waypoint and be swept clear between them, with headroom to rise at the start. Otherwise nothing happens and the jump goes ahead.
- **The move:** scripted, 0.5 s for a vault and 0.85 s for a climb, eased per leg.
  - The player's physics is off meanwhile and back on after; the jump cooldown restarts, so a held key does not jump on landing.
  - The camera dips (12 cm) and rolls (0.07 rad) at the middle and comes back level.
  - The jump's stamina is spent; a jump noise as it starts and a landing noise as it ends.
- **Safety:** each frame the box is tested where it is going next. If anything has moved into the way (an infected, a falling body), the move stops and the player goes back to the start. It never ends inside geometry or passes through a thin wall.
- **Not while:** crouched, carrying, aiming, in a vehicle, paused, on a ladder, dead, airborne or out of stamina.
- **Deviations from the package:** a node of its own rather than code in `eft_player.gd`; the test builds its obstacle course above Taipei rather than in a scene of its own.
- **Testing:**
  - test_eft_vault, new, 7/7: the vault, the move, two climbs, six refusals (a kerb, a high wall, a thin wall, no room behind, a low roof, stairs), the blocked states, the jump key, an abort.
  - Related, all pass: test_eft_test_plan, test_player_movement, test_eft_player, test_eft_input, test_eft_rebinding, test_eft_weight, test_interaction, test_eft_car, test_eft_gamepad_ui, test_eft_ranged.
  - test_eft_vault 18/18 under 3-way load.
  - **Full QA (D-096): import 0 errors, project check OK (703 scripts, 318 scenes, 377 resources), 17 scenes clean, 185/185 tests on the first run.**

### D-182 Weather and the story clock in every region (WP-093 stage 4); WP-093 complete
- **Status:** ACCEPTED (checkpoint 0167) · **Date:** 2026-12-18 · **WP-093 is complete.**
- **Found:**
  - Every region scene already uses Taipei 101's lighting (`T101Lighting`), which reads a Weather for its sun, sky and haze. Every region's roads use the shared library materials that the weather wets.
  - What the other regions lacked was the Weather node itself, and a running clock. Only TaipeiRegion turned the lighting's day/night cycle on, so outside Taipei time stood still from arrival: the sky never changed, and survival needs ran on their fallback 20-minute day.
- **RegionWeather** (`game/systems/weather/region_weather.gd`), called by each of the four regions in story mode:
  - adds a Weather (not Taipei's scripted first evening) with puddles on the region's roads: Keelung's road, freeway and Aisi Road; Tamsui's Zhongzheng Road and promenade; Songshan's apron and taxiway; Yonghe Road and Zhulin Road;
  - runs the lighting on the story clock (48-minute days), on the same switch as Taipei (`TaipeiRegion.story_clock`, which the QA harness turns off).
- **On a journey:** RegionManager records the weather with the clock when leaving (`carried_weather`) and applies it in the next region with the time. The rain you leave is the rain you arrive in.
- **Tamsui's street lamps** were lamp posts with glowing heads and no light. Each now has a cool white light (the rain pictures showed the old street black at night).
- **Pictures:** `tools/qa/shots/region_weather_shots.tscn`: Keelung's road and Tamsui's old street, clear at noon, in rain at noon and in rain at 21:30 (`documentation/progress/screenshots/cp0167/`).
- **Testing:** test_eft_region_weather, new, 4/4:
  - the four regions have weather, puddles and the clock in story mode, and none in free roam;
  - rain in Keelung wets the asphalt, shows puddles, dims the sun and thickens the haze;
  - Keelung's clock runs;
  - Keelung's rain at 20:00 arrives in Tamsui at 20:00.
- 18/18 under 3-way load. Related, all pass: test_eft_weather, test_eft_time_of_day, test_eft_keelung, test_eft_keelung_port, test_eft_keelung_town, test_eft_tamsui, test_eft_act3_tamsui, test_eft_songshan, test_eft_yonghe_town, test_eft_zhonghe_industrial, test_eft_zhonghe_south, test_eft_travel, test_eft_vehicle_travel, test_eft_regions, test_eft_regions_save_1_write, test_eft_regions_save_2_read, test_eft_route_chains, test_eft_save_fixtures, test_eft_region_routes, test_eft_act4_keelung, test_eft_act4_plane, test_eft_act4_runway, test_eft_last_night, test_eft_act3_road, test_eft_perf_budgets, test_eft_perf_cells, test_eft_graphics_regions, test_eft_region_looks, test_eft_footsteps, test_eft_noise, test_eft_hunger_thirst.

### D-181 The regions' looks and the visual checklist (WP-093 stage 3); weather as stage 4
- **Status:** ACCEPTED (checkpoint 0166) · **Date:** 2026-12-18 · WP-093 IN PROGRESS (stages 1-3 of 4).
- **Pictures:** every region's shot tool was run with lavapipe (Keelung 12 views, Tamsui 12, Songshan 14, Yonghe 16; Taipei's look shots exist from WP-130). Contact sheets and before-and-after pictures are in `documentation/progress/screenshots/cp0166/`.
- **What they showed, against Taipei:**
  - Yonghe and Keelung hold together: lamps, signs, lanterns, window cages (Yonghe), floodlights, deck lights and Miaokou's lanterns (Keelung).
  - Tamsui's old street was the barest: flat facades with windows and nothing on them.
  - Songshan's apron was black at night: the airliners could not be seen.
  - Weather (rain, wet streets, the overcast look) exists only in Taipei, where it is tied to Taipei's lighting. The other regions use the framework's environment controller.
- **Fixes:**
  - **Tamsui:** iron window cages (鐵窗) over about 62 per cent of the old street's upper windows, built as Yonghe's (a shelf, a roof, bars, side frames; colours white, aluminium, green, rust), some with potted plants or laundry on a pole. 121 cages on 61 shophouses. A storey without one keeps its grille sill.
  - **Songshan:** four high-mast floodlights (20 m) on the apron's terminal side at x -130, -70, -10 and 60, clear of the parked airliners' wings and of the plane's way out of the hangar, each with a lit head and a spotlight aimed down and north over the apron.
- **The visual checklist** (`documentation/development/VISUAL_CHECKLIST.md`):
  - the automatic checks;
  - per region: its picture tool, light, weather, materials, street detail, models and audit, each marked done, basic or gap;
  - the effects;
  - five checks for the owner on a real GPU;
  - the follow-ups.
- **Stage 4 added:** weather in every region (rain, wet streets, the overcast look), which the outline's "weather visuals" asks for. WP-093 stays IN PROGRESS until then.
- **Testing:**
  - test_eft_region_looks, new, 3/3: the cages, the masts, and the checklist's coverage and picture tools. 18/18 under 3-way load.
  - Related, all pass: test_eft_songshan, test_eft_act4_plane, test_eft_act4_runway, test_eft_tamsui, test_eft_act3_tamsui, test_eft_graphics_regions, test_eft_region_routes, test_eft_route_chains, test_eft_last_night, test_eft_perf_budgets, test_eft_perf_cells, test_t101_streaming_perf, test_eft_test_plan.

### D-180 Combat effects: impacts, blood and marks (WP-093 stage 2)
- **Status:** ACCEPTED (checkpoint 0165) · **Date:** 2026-12-18.
- **ImpactFx** (`game/systems/combat/impact_fx.gd`, static), called by the ranged wieldable's hit (hitscan and projectiles) and the melee wieldable's hit:
  - **What was struck:** flesh is a hit zone, or anything whose Damageable belongs to a character. Anything else is classified by FootstepSurfaces at the point: a short ray through the hit gives the collision face's material key, an overlay or a body. Metal throws sparks, wood splinters, water splashes, dirt kicks up dirt, and concrete, asphalt, tile and the rest puff dust.
  - **Bursts:** one-shot CPU particles (billboard quads, sparks unshaded and glowing), 10-14 particles over 0.3-0.7 s, thrown off the surface's normal or along a blow. At most 16 are alive; more are skipped. Each frees itself when done.
  - **Marks:** Decals. A shot leaves a bullet hole on the world (not on water); flesh leaves a blood splat on the ground under the hit (0.5-0.9 m, turned at random); a blow leaves no hole. A mark on a moving body (a car, a rigid or animatable body) is its child. At most 48 marks; past that the oldest goes.
  - **Textures** (a hole, a splat) are drawn once in code, with mipmaps: no files to register.
- **Removed:** the ranged wieldable's white impact sphere.
- **Testing:**
  - test_eft_impact_fx, new, 6/6 (the kinds; a real pistol into Lane A and into an infected; a hit on the car's roof; a blow on flesh and on a wooden door; the caps and the textures); 18/18 under 3-way load.
  - Related, all pass: test_eft_ranged, test_eft_ranged_improvised, test_eft_melee, test_eft_melee_arsenal, test_eft_combat_feedback, test_eft_firearms_rare, test_eft_throwables, test_eft_audio_feedback, test_eft_fp_weapon, test_eft_penglai_guard, test_eft_licensing, test_eft_test_plan.
  - **Full QA (D-096): import 0 errors, project check OK (697 scripts, 317 scenes, 377 resources), 17 scenes clean, 182/182 tests on the first run.**

### D-179 The visual pass in three stages; stage 1, the graphics audit of every region (WP-093)
- **Status:** ACCEPTED (checkpoint 0164) · **Date:** 2026-12-18 · WP-093 IN PROGRESS (stage 1 of 3).
- **Where the visual pass starts:** the visual polish plan (WP-130 to WP-135, D-091) gave Taipei its time of day, weather, materials, street detail and hero models, and WP-140 audited Taipei for flicker, mipmaps and pop-in. The four regions built after it (New Taipei, Tamsui, Keelung, Songshan, 0116-0138) were never audited. There are no decals in the game, and a shot's impact is a plain white sphere.
- **The split:**
  1. The graphics audit of every region, and its fixes (this checkpoint).
  2. Combat effects: impacts by surface (sparks, dust, splinters, splashes), blood on flesh, pooled decals (bullet holes, blood).
  3. The regions' looks: fixed views of each region by day and night, their lighting and lit signs against Taipei's, and `documentation/development/VISUAL_CHECKLIST.md`, the package's acceptance.
- **test_eft_graphics_regions** (extends test_eft_graphics_audit): each of the four regions is loaded as a new game in story mode and run through the same three checks with the same limits (overlapping same-facing surfaces closer than 5 mm and visible, textures without mipmaps, anything over 1.5 m that disappears closer than 30 m). It lives in the test plan's regions group.
- **Found:** no mipmap or pop-in faults; **28 flickering pairs**, all coplanar faces in the builders:
  - **Keelung:**
    - The quays' paving ran over the harbour walls' tops and faces; so did the plaza's over the south wall. Both now stop at the walls' outer faces, so the walls' tops are the quay edges.
    - The fort terrace's stone block was sunk 0.25 m into the quay; it now stands on it.
    - The harbour road's and Aisi Road's kerbs were flush with the asphalt's edges; they now sit astride them.
  - **Tamsui:**
    - The land around the basin overlapped the basin walls; it is cut back to their outer faces.
    - The river's water started flush with the bank wall's face; it now starts 2 cm off.
    - The beach's ends were flush with the land's; it is now 2 cm shorter.
    - The grille sills and air conditioners were set into the facades, not out over the street (a placement fault: only a flickering face showed). They now stand out from the facade.
    - The shops' party walls ended in the back walls' outer faces; they now end at the inner faces.
    - The station plaza's terrazzo ran under the kerb.
  - **Songshan:** the terminal's floor ran into its end walls, and the hangar's floor into its walls.
  - **New Taipei:**
    - The Yonghe car park's asphalt ran under its walls.
    - The temple hall's ceiling was flush with the walls' tops and outer faces.
    - The compound's back-wall coping was flush with the wings' walls.
    - Zhonghe's fence rails were 5 mm from the chain mesh.
    - The warehouses' shut doors were coplanar with the plinth.
- **Testing:**
  - test_eft_graphics_regions, new, 3/3 after the fixes (about 87,000 triangles in New Taipei, 17,000 in Tamsui, 23,000 in Keelung, 6,000 in Songshan).
  - The region and story tests of the changed builders pass (listed in the development log).

### D-178 Weapons, the car, interface cues, volume sliders and the audio checklist (WP-092 stage 4)
- **Status:** ACCEPTED (checkpoint 0163) · **Date:** 2026-12-18 · **WP-092 is complete.**
- **Weapons** (`WeaponAudio`, a node on the EFT player bound to the wieldables' signals, as CombatFeedback is):
  - Melee: a light or heavy swing; the hit by what was struck (flesh: blunt or sharp by the weapon's damage type; a car: hard; anything else that takes damage, such as a door or a barricade: wood); a block; the extinguisher's spray.
  - Ranged: a shot per weapon by the definition's file name (`SHOTS`: pistols, shotgun, flare gun, PVC cannon, slingshot, speargun, nail gun; every ranged definition must have one); an empty click; the reload; where a shot hits nothing alive, a ricochet off the hard world or a soft thud. A hit that did damage keeps CombatFeedback's cue.
  - Four 3D voices on the World bus, so quick shots overlap and ring in the space they are fired in.
- **The car** (`VehicleAudio`, a child of every DrivableCar): the starter, then a seamless engine loop pitched by speed and throttle (0.85 at idle, capped at 2.6) and louder under throttle; a door on getting in and out; a crash on a damaging contact, louder the harder (a new signal, `DrivableCar.crashed(strength)`). Silent while the engine is off or the car is stowed.
- **Interface cues** (`UiAudio`, on the player, SFX bus, not positional): a panel opening and closing (`toggled_interface`), a mission starting, an objective done, a mission done or failed (MissionManager), a refused pickup (EFTInventoryPD.pickup_refused, rebound after a load). A burst inside 0.25 s plays once, except that a mission's end replaces the objective it completes.
- **Volume sliders:** Options > Audio gains Voice and Ambience after Music (`OptionsConstants.EXTRA_VOLUMES`), saved in options.cfg as voice_volume and ambience_volume and applied at start-up. (WP-142 left the voice slider to this package.)
- **Sounds:** `tools/audio/make_weapons.py` (19 weapon and 4 car sounds) and `tools/audio/make_ui.py` (7 cues), seeded; registered as `weapons_generated`, `vehicles_generated`, `ui_cues_generated`.
- **The audio checklist** (`documentation/development/AUDIO_CHECKLIST.md`): every bus and every sound event with its file, where it is heard, its code and its test, and what is still a placeholder (the confirmed-hit cues, COGITO's door and object sounds). This is WP-092's acceptance.
- **Testing:** test_eft_audio_feedback, new, 14/14 (the weapon signals and a real pistol, impacts, the car in, driving, crashing and out, the cues, the sliders). Related tests pass (see D-176).

### D-177 The infected's voices and steps (WP-092 stage 3)
- **Status:** ACCEPTED (checkpoint 0163) · **Date:** 2026-12-18.
- **InfectedVoice** (`game/characters/infected/infected_voice.gd`), added by `Infected._ready`: a mouth and a feet AudioStreamPlayer3D on the World bus.
  - A groan every 5-14 s at random while it idles, wanders, searches or feeds, never while it chases, attacks, is stunned or is dead.
  - A scream with `screamed`, a snarl with `attack_started`, a cry when damaged (at most every 0.6 s), a death rattle with `infected_died`; a scream or death cuts off what it was saying.
  - A footstep every `step_length` metres on the ground, by the surface under it (FootstepSurfaces), within 25 m of the camera; nothing said beyond 45 m; nothing at all unless the body is at full detail (`Infected.Lod.FULL`).
- **Variants** (`InfectedSettings` group "Voice (WP-092)"): `voice_pitch` and `step_length`: walker 1.0 / 0.75, brute 0.78 / 0.9, runner 1.12 / 1.1, crawler 0.92 / 0.45, patient 1.08 / 0.7.
- **Sounds:** `tools/audio/make_infected_voice.py`, 19 takes (groan 5, scream 3, snarl 4, hurt 4, death 3), played as no-repeat randomizers; registered as `infected_voice_generated`.
- **Found:** the four variant files first had the new values above their `script =` line, where Godot drops them (every variant played at 1.0); the test caught it.
- **Testing:** test_eft_infected_voice, new, 6/6. Related: test_eft_infected_base, test_eft_infected_attack, test_eft_infected_fsm, test_eft_groups, test_eft_population pass.

### D-176 Footsteps per surface (WP-092 stage 2)
- **Status:** ACCEPTED (checkpoint 0163) · **Date:** 2026-12-18.
- **Surfaces:** concrete, asphalt, tile, metal, wood, dirt, water, carpet; six steps (a no-repeat randomizer, a little pitch and level variation) and a landing each, by `tools/audio/make_footsteps.py` (`assets/Audio/Footsteps/`, registered as `footsteps_generated`).
- **FootstepSurfaces** (`game/systems/audio/footstep_surfaces.gd`), for a foot's ray down, in order:
  1. a rain puddle while the ground is wet (`Weather.puddle_at`);
  2. a ground overlay at the contact (within 0.25 m of its height): lanes, markings, rugs;
  3. the collision face's material key (MeshKit, by the ray's `face_index`);
  4. a body's own `footstep_surface` meta;
  5. a vehicle or rigid body: metal;
  6. else tile under a roof (AmbienceDirector.under_roof), concrete in the open.
  - A material key becomes a surface by the words in it (`KEY_RULES`, first match: asphalt and road markings, wood, steel, grass, tiles, concrete, and "floor" as tile last).
- **MeshKit** (`taipei101/core/mesh_kit.gd`): every collision triangle keeps its key (`surface_keys`, `surface_faces`; `mark_surfaces(body)` puts them on the body as meta, also for Taipei 101's lift cabs); every flat top larger than 0.04 m² is recorded with whether it collided, and those that get no collision become the MeshInstance's `surface_overlays` (group `surface_overlays`), indexed on an 8 m grid.
- **Found:** kits that switch `collide` off only after adding their pieces (the safehouse's detail kit) recorded no overlays at first; recording every flat top with its collide flag, and publishing the ones that end up without collision, fixed it.
- **The player:** the framework detector takes a `surface_resolver` (tried before its own ground lookup) and plays on the World bus; a landing faster than 3.5 m/s plays the surface's landing (`EFTPlayer._on_landed_sound`), a hop does not.
- **Testing:** test_eft_footsteps, new, 8/8 (the sounds, the key rules, MeshKit faces and overlays, Lane A, the FamiWay, the safehouse rug, a car roof, a puddle wet and dry, a 4 m drop, Keelung's freeway). Related, all pass: test_player_movement, test_t101_elevators, test_eft_weather, test_eft_safehouse, test_eft_store, test_eft_keelung_port, test_save_load.

### D-175 The audio pass in four stages; stage 1, ambience and spaces (WP-092)
- **Status:** ACCEPTED (checkpoint 0162) · **Date:** 2026-12-18 · WP-092 IN PROGRESS (stage 1 of 4).
- **The split** (WP-092 was an outline, L, EPIC):
  1. Ambience and spaces (this checkpoint).
  2. Footsteps per surface.
  3. Infected voices and steps.
  4. Weapons, the car, interface cues, and the audio checklist (`documentation/development/AUDIO_CHECKLIST.md`), which is the package's acceptance.
- **Sounds:** generated by seeded scripts under `tools/audio/` and owned by the project, like the earlier wind loop. Any file can later be replaced under the same name.
- **Buses** (`default_bus_layout.tres`; a bus can only send to a lower index in 4.2):
  - **Ambience** (4) sends to SFX, so the SFX volume setting covers it. Beds and rain.
  - **AmbienceMuffled** (5) sends to Ambience through a 700 Hz low-pass: the outside heard from a room.
  - **World** (6) sends to SFX through a reverb set by the space. Sounds placed in the world use it: the Xinyi South dressing's 3D players, the garbage truck's music, the Penglai guard's rifle.
- **AmbienceDirector** (`game/systems/audio/ambience_director.gd`, autoload), four times a second at the camera:
  - **Region bed:** Taipei and New Taipei the city, Tamsui and Keelung the harbour, Songshan the airport.
  - **Site bed:** a site is the class of a navigation baker's parent, within its bake bounds. MRT stations below street level (y < -1.5) the tunnel; Xinyi General and the Nangang lab indoors their own; the night market anywhere in it (its awnings do not make it a room).
  - **Under a roof** (five rays up, at the camera and 1.5 m around it, all hit something within 40 m; or inside Taipei 101): the interior bed, with the outdoor bed kept on quietly through AmbienceMuffled. In a tunnel nothing comes through from outside.
  - **Night** (19:00-05:30), outdoors: an insect layer.
  - **Space:** outdoor, interior or tunnel, setting the World reverb (room size, damping, wet, pre-delay).
  - Beds cross-fade over 2.5 s. Outside a region (menus, the prologue) only the room rule applies.
- **Beds** (`tools/audio/make_beds.py`, `assets/Audio/Ambience/beds/`): nine 24 s loops (city, night, harbour, airport, market, tunnel, interior, hospital, lab), cross-faded end into start so they loop without a seam. Registered as `ambience_beds_generated`.
- **Testing:**
  - test_eft_audio_ambience, new, 10/10, in a new test plan group "audio" (177 tests, 17 groups; 21 autoloads in the matrix).
  - Related, all pass: test_eft_licensing, test_eft_test_plan, test_eft_weather, test_eft_xinyi_south, test_eft_first_day, test_eft_penglai_guard.
  - test_eft_audio_ambience 18/18 under 3-way load.
  - **Full QA (D-096) with this stage:** import 0 errors, project check OK (686 scripts, 317 scenes, 377 resources), 17 scenes clean, 177/177 tests on the first run.
- **Not checked here:** what the beds sound like. The QA machine has no audio device, so the tests check streams, levels, buses and effects. A listening pass is the owner's (the audio checklist, at stage 4).

### D-174 Export pipelines and platform builds (WP-099)
- **Status:** ACCEPTED (checkpoint 0161) · **Date:** 2026-12-18 · WP-099 TESTED (the Windows build waits for a run on Windows).
- **Presets** (`export_presets.cfg`, now versioned: it holds no keys): Linux and Windows, x86_64, release, the pack beside the binary.
  - **Include filter:** `*.json, *.csv, *.txt`. The game reads those with FileAccess, and a default export would leave them out: the signage, the voice script and manifest, the asset register and licence texts, Taipei 101's floor plan.
  - **Exclude filter:** `demo/*`, `modules/cogito_kit/demo_scenes/*`, `documentation/*`, `docs/*`, `tools/*`, `taipei101/tools/*`, `*.md`.
  - No Windows resource editing and no console wrapper (both need tools that are not here).
- **`tools/build/build.py --platform linux|windows|all [--debug] [--no-smoke]`:**
  1. Exports with the preset, and lists the pack (Godot pack format 2).
  2. Fails if a left-out path is in the pack or a data file the game reads is missing.
  3. Copies `CREDITS.md` and `LICENSE` beside the binary, and writes `build_manifest.json`: version, checkpoint, commit, each file's size and SHA-256.
  4. Runs the Linux build headless with `--smoke-test`.
  - Output: `exports/<platform>/`, ignored by git and the checkpoint.
- **SmokeTest** (`game/core/smoke_test.gd`, started by the main menu on `--smoke-test`): checks the data files, the asset register and licence texts, the voice manifest, the missions and routes, the items, and then a new game in Taipei (the player in Xinyi South, its signs). It prints `SMOKE OK` and exits with 0; it exits with 1 on any failure.
- **Version:** `application/config/version="0.1.0"`, shown on the menu ("Pre-alpha · v0.1.0"). The build manifest adds the checkpoint and the commit.
- **The menu in an export** (`OS.has_feature("template")`):
  - The Taipei 101 showcase entry is dropped: its scene quits to the framework's demo menu, which is left out.
  - The framework demo has no scene in the build, so the framework now skips any extra entry whose scene does not exist.
  - Free Roam (debug) stays (D-024).
  - Also fixed: the framework main menu connected its button sounds twice for a re-added button (the same fault as the pause menu's, D-173).
- **Results:**
  - Both exports OK, about 16 s each: 3,690 files in the pack (102 MB), binaries 62 MB (Linux) and 70 MB (Windows).
  - The Linux build's smoke run: every step ok, 0 script errors.
  - Run with a screen (Xvfb, Vulkan on lavapipe): the menu shows "Pre-alpha · v0.1.0" and only Free Roam among the extra entries (picture: `documentation/progress/screenshots/cp0161/`).
- **Not done:** the Windows build was not run. Wine 9.0, installed for it, aborts in this container (`free(): invalid pointer` at wineboot). Running it on Windows is the user's step; KI-015 stays open for Windows.
- **Found:** the exported build logs about 600 engine errors per smoke run from BoneAttachment3D ("Attempt to disconnect a nonexistent connection ... bone_pose_changed" and "already connected"). Editor runs show none. Setting the bone after the attachment enters the tree made no difference (reverted). Recorded as KI-048.
- **Testing:** test_eft_export, new, 8/8; 18/18 under 3-way load. Related, all pass: test_menus_settings, test_eft_entry, test_eft_licensing, test_eft_gamepad_ui, test_eft_free_roam, test_eft_test_plan.

### D-173 Full-game test plan, stages 3b/3c: soak, chained endings, KI-042 (WP-097)
- **Status:** ACCEPTED (checkpoint 0160) · **Date:** 2026-12-18 · **WP-097 is complete.**
- **Chained playthroughs** (`test_eft_route_chains`): the Act 4 fixture (fx0159_act4: Keelung, Act 3 over, every route known, the freighter chosen) is loaded from the main menu ten times, twice per route. Each time:
  1. The choice is set back to none. A fixture holds one choice, so this is the one step a player cannot make.
  2. The route's region is reached by road (RegionManager), and its departure post is used:
     - the choice is offered and taken;
     - Zhen is held back while needs are unmet;
     - the needs are met (flags, items, standing, the hour, the last night over);
     - "Leave" is taken, and the final choice's first offer when two or more go.
  3. Zhen departs, the end card shows the ending, and the game is paused.
  - As the fixture stands (little kept), every route gives its bitter ending. With the people kept and the evidence with Lulu, every route gives its good one: all ten endings from one save.
- **The all-region soak** (`soak_runner.tscn -- <minutes> regions`): every 4 steps (about 40 s), the player travels on along a road tour (Taipei, New Taipei, Tamsui, back, Keelung, back, Songshan, back) as the exits send him. Each region's arrivals, posts and nearby mesh points become the steps. The 5-minute save and load land in whichever region he is in. The driver counts travels, regions visited and scene mismatches.
- **KI-042, found:** three of the test's own set-ups, none in the infected's logic.
  - **Pinned chaser (5 of 40 under 4-way load, with diagnostics):** the four chasers were spawned in a row 0.4 m apart, closer than their 0.7 m bodies. The overlap threw one 1.15 m west against Lane A's kerb, where it stayed pinned with its chase velocity and never moved. They now start as a 2 x 2 block 0.8 m apart. "Fan out" now means side by side, at least a body's width across: the old 1.0 m read the 1.2 m-wide row they started in.
  - **Thrown walkers (1 of 40):** the crowd's row of eight put two on the same snapped navmesh point at the kerb's end. Both were thrown about 440 m up. The test now uses two rows of four, on distinct points, and checks they are 0.9 m apart.
  - **The scream bound** (0156's other failure): the cap is 3 in any 4 s of wall time, and under load the eight can take longer than 4 s to see the player. The test counts the busiest 4 s window, and expects exactly 3 only when every alert came within 4 s.
- **KI-047 (fixed):** the same overlap could happen in play. The population manager now skips a spawn point within 0.9 m (`SPAWN_CLEARANCE`) of a live infected. Restoring a zone's stored count puts each body on a spot of its own; the rest stay stored (it put extras 0.3 m apart).
- **Testing:**
  - **New:** test_eft_route_chains 11/11 (about 45 s); 18/18 under 3-way load. (An earlier load run overlapped another and is discarded.)
  - **Changed:**
    - test_eft_groups: 40/40 under 4-way load, where it failed 5 of 40 before (with the diagnostics added); a later 4-way run had 39/40, the thrown pair, before the crowd fix.
    - test_eft_population (the clearance check; the infected calmed before the walk-away check, its two failures in 18 under load being, most likely, an infected that had spotted the player and rightly kept hunting him): 18/18 under 3-way load.
  - **Related, pass:** test_eft_district_encounters, test_eft_difficulty, test_eft_infected_base, test_eft_market_encounters, test_eft_hospital_dangers, test_eft_penglai_infected, test_t101_infected_floors.
  - **Soak:** 0 SCRIPT ERROR in 30 minutes: 45 road journeys through all five regions (New Taipei 12, Taipei 16, Tamsui 6, Keelung 6, Songshan 5), 6 saves and loads, 181 steps, no region mismatch. The pause menu's sound hookup logged "already connected" 90 times (a button re-added at every region change); fixed to connect once (framework, pause_menu_controller.gd), a 6-minute rerun had none. KI-041's dummy-renderer errors remain (known).

### D-172 Full-game test plan, stage 3a: save fixtures (WP-097)
- **Status:** ACCEPTED (checkpoint 0159) · **Date:** 2026-12-18
- **Stage 3 split:** 3a (0159) save compatibility with the full QA; 3b/3c (next) the all-region soak, chained playthroughs to every ending, KI-042.
- **Fixtures** (`tools/qa/fixtures/saves/<checkpoint>/<slot>/`):
  - Each is a slot's files as the game wrote them: the player state and every region's scene state. The screenshot is left out, so no media file enters the asset register.
  - Each has `expect.json` (`SaveFixture.snapshot`): the scene, position, flags, mission statuses, inventory, equipment, attributes, standings, routes known and chosen, the regions' states, the save version and the engine.
- **Set 0159** (`make_save_fixtures.gd`, run by the test runner with `FIXTURE_SET=0159`; refuses an existing set). Each save is built in story mode with the real systems and saved by CogitoSceneManager:
  - **act1:** Xinyi South, the Supply Run under way, the vest and the bat equipped, hurt and hungry, the safehouse chest stocked;
  - **act2:** Act 1's missions completed, a2_daan under way, a pistol;
  - **act3:** Act 2 done, by the road west into New Taipei (two regions' states), the Temple Watch's standing;
  - **act4:** Act 3 done, by the road east to Keelung (two regions' states), every route known, the freighter chosen.
  - 356 KB in all.
- **`test_eft_save_fixtures`:** every set is loaded from the main menu (the demo menu, as the save tests do), and the state that comes back is compared with what was saved:
  - the scene, and the position within 0.6 m;
  - every flag, mission, item, equipped item and standing;
  - the attributes within 1.5 (stamina left out: it regenerates);
  - the routes known and the one chosen;
  - every saved region's state carried into the game being played;
  - the save version: this build's, or older and migrated up to it.
  - The comparison is itself checked against a changed flag, count and missing key.
- **Rule:** a set is never rewritten. A failure means a change broke saves players already have: add a migration (TECHNICAL_ARCHITECTURE "Save format"). A later checkpoint that changes the save format writes a new set beside it.
- **Found on the way:**
  - **Region changes:** the writer first waited on the old scene, whose path matched the new game's (fixed: it waits for the scene to change).
  - **Keelung's arrival point:** saved there, a load put Zhen 0.6 m aside. He had stood 0.1 m up, on something at the arrival. The fixture saves off the point; recorded as KI-046.
- **Testing:** test_eft_save_fixtures, new, 6/6; 18/18 under 3-way load. test_eft_licensing and test_eft_test_plan pass. Full QA (D-096):
  - import 0 errors; project check OK (681 scripts, 317 scenes, 377 resources); 17 scenes clean;
  - 173/174 tests on the first run. test_eft_groups failed one check: of its four chasers, one had not closed 4 m within 15 s (closest 0.70 m, 2.7 m across); KI-042.
  - Alone afterwards: 3 of 3.

### D-171 Full-game test plan, stage 2: route tests per region (WP-097)
- **Status:** ACCEPTED (checkpoint 0158) · **Date:** 2026-12-18
- **`test_eft_region_routes`:** each of the five regions is started as a new story game. The test waits for every runtime navigation mesh (`NavigationAutoBaker`), and opens and unlocks every door (the door links follow).
- **Targets (54 at 0158):**
  - 10 arrivals (connectors) and 8 road exits (`TravelExit`);
  - 5 departure posts and 2 stores;
  - 2 outpost logbooks;
  - 27 objective markers built at load (the sites' own, the first mission's areas, the route posts').
- **How each target is checked:**
  - **Inside a site's mesh:** a path from the site's start must end at the target's nearest mesh point. The start is an arrival in the same mesh; Taipei's sites are islands, so for them it is the site's street, taken from the site's own constants (`XinyiHospital.SPAWN_ZONES[0]`, `MrtStation.ENTRANCE`, ...).
  - **Things on furniture** (the MRT crew's log on its workbench) count when the path ends beside them, within 1.8 m across.
  - **Outside every mesh** (Taipei's streets): solid ground within 3 m below.
- **Exceptions:** `UNWALKED` holds one: the safehouse arrival. The flat is a SafeZone behind a bolted door, kept off the infected's mesh on purpose; the player's walk to it is `test_eft_safehouse`'s. A stale entry fails.
- **Rescoped from the plan:**
  - **Director markers:** markers the story directors create as a stage begins (Boss Fei's table, the searchlight switch, ...) need their stage running, so they stay with the act tests.
  - **Taipei's streets:** they carry no mesh. A player-size bake of the whole city parsed in 0.3 s (2.4 M triangles) but did not finish within the runner's 240 s. Recorded as KI-045.
- **Result at 0158:** all five regions pass. 44 targets were walked to on 8 site meshes (one of them beside), and 9 stand on Taipei's streets.
- **Testing:** test_eft_region_routes, new, 7/7, about 30 s; 18/18 under 3-way load. test_eft_test_plan (the new test grouped, the matrix regenerated), test_eft_story_graph and test_eft_travel pass. Not a full QA (due with 0159).

### D-170 Full-game test plan, stage 1: the plan, its groups, coverage and the story audit (WP-097)
- **Status:** ACCEPTED (checkpoint 0157) · **Date:** 2026-12-18
- **Plan (WP-097, three stages):**
  - stage 1 (0157): the plan, the groups, the coverage matrix, the story wiring audit;
  - stage 2: route tests per region (navmesh from every arrival to every exit, departure post, store, outpost and mission marker; markers found at runtime);
  - stage 3: save fixtures frozen at 0157 and loaded by later builds, a soak across every region, chained playthroughs to each route's departure and ending, KI-042.
- **The plan** (`documentation/development/FULL_GAME_TEST_PLAN.md`):
  - the content inventory and the test layers;
  - the groups and when to run each;
  - the coverage rules and the audit;
  - the release regression run (the entry to WP-101) and the flaky-test rule (KI-042);
  - the manual playthroughs per route for the user;
  - the stages and a results log.
- **Groups** (`tools/qa/test_plan.json`): 16 groups (plan, framework, core, survival, combat, ai, taipei, t101, regions, missions, act1-act4, saves, playthroughs) hold all 172 suite tests, each exactly once. `zz_probe_thread` stays out of the suite (named, with its reason). `tools/qa/run_plan.sh <group>|all|--list|--groups` runs them through run_some.sh.
- **Coverage by naming** (`TestPlan`, `tools/qa/plan/test_plan.gd`): a test covers what it names.
  - **Mission:** its id, or a game class's or autoload's constant holding it (`Act4Songshan.RUNWAY_MISSION`, `LastNight.MISSION`).
  - **Region:** its scene path, or its root class (read from the scene's text).
  - **Region or site class:** its class name.
  - **Route:** `&"<id>"` with the word route nearby.
  - **Ending:** its title.
  - **Autoload:** its name.
  - The plan's own two tests are left out. Exemptions are listed with reasons: two framework/addon autoloads (MenuTemplateManager, Audio), and two classes covered through another test (TaipeiStoryBoundary by test_eft_xinyi_south, TruckSwitch by test_eft_first_day). The test fails if an exemption is no longer needed.
  - **The matrix** (`documentation/development/TEST_MATRIX.md`) is written by `tools/qa/plan/write_test_matrix.tscn`. It is a scene: with `--script` the region and dialogue scripts that name autoloads fail to compile. The test checks it is current.
  - Naming is not exercising; the matrix says where to look.
- **The story wiring audit** (`StoryAudit`, `tools/qa/plan/story_audit.gd`): every mission, route, dialogue resource and the endings, checked against every quoted string in `res://game` (.gd, .tres, .tscn, .json, .csv).
  - **Missions:** named, with objectives; prerequisites known, acyclic, never from a later act.
  - **Flags read are set somewhere:** a reward, or a string outside the readers (missions, routes, Ending). A format string (`"a4_wreck_%d"`) counts, and so does a prefix joined in code (`"a4_stays_" + id`, with the id named in the same file). Each flag of a route's `a|b` need counts on its own.
  - **Starters:** every mission is started from outside game/missions.
  - **Markers, targets and areas** are placed.
  - **Items, categories, factions, regions** and route missions are known.
  - **Dialogue links** resolve.
  - **Endings:** every route has its two endings.
  - **Proven against a broken set:** 17 kinds of fault are caught, and three legitimate forms are accepted.
  - **At 0157 the story is clean:** 36 missions, 5 routes, 2 dialogue resources, 28 ending flags, against 519 game files, 89 items and 4 factions.
  - **Information only:** the mission resources hold no prerequisite links (the act directors sequence the story from flags). 11 reward flags are named nowhere outside the missions; some are read through a pattern (Routes' `<mission>_done`).
- **Gap closed:** `test_eft_endings` reached all ten endings but compared only six titles; it now checks each route's good and bitter titles.
- **Picture check:** none; nothing visible changed.
- **Testing:**
  - New: test_eft_test_plan 14/14 and test_eft_story_graph 14/14; test_eft_endings passes with its new check. Each was 18/18 under 3-way load.
  - Related, all pass: test_eft_licensing, test_eft_missions, test_eft_routes; `run_plan.sh plan`.
  - Project check OK (677 scripts, 317 scenes, 377 resources).
  - Not a full QA (D-096: the next is due with 0159).

### D-169 Licensing and credits compliance (WP-100)
- **Status:** ACCEPTED (checkpoint 0156) · **Date:** 2026-12-17
- **The register** (`assets/licenses.json`): 26 entries, each with paths, source, author, licence, and a credit line where one is given or required.
  - Every media file in the project must belong to exactly one entry: models, textures, images, audio, fonts; 1,262 files at 0156.
  - Paths use folder-safe wildcards: `*` and `?` stay within one folder, and a last part `*` takes the folder's tree.
  - **Allowed licences:** CC0, CC BY, MIT, OFL, Apache-2.0 and project-owned. Anything else fails the test, as does a missing licence file, a CC BY entry without its credit, or an OFL font without its licence.
  - `assets/LICENSES.md` stays the readable list; every key is described there.
- **Fixed by the audit:**
  - Montserrat shipped without its licence: `OFL.txt` added, with the copyright line from the font files (v8.000).
  - Poyekhali's "Running Water" (freesound 241842) is CC BY 3.0: it is now credited.
  - 16 groups of files had no row in `LICENSES.md`: COGITO's bundled models, graphics, footsteps and sounds; the project's icons, glyphs, brands, voices, gunshot; the documentation pictures.
- **Credits** (`AssetRegister.credits_text`):
  - the project and a work-of-fiction disclaimer;
  - the assets by group;
  - the code (Godot, COGITO, Input Helper, QuickAudio);
  - the full MIT and OFL texts;
  - Godot's licence, its components and their licence texts, from the running engine.
- **Where the credits appear:**
  - **In game:** Credits on the main menu, above Quit (`CreditsScreen`). The text scrolls by itself; the d-pad or wheel takes over; Back is focused; B or Esc closes it.
  - **For builds:** `CREDITS.md`, written by `tools/licensing/write_credits.gd`; the test checks it is current.
- **The review** (`documentation/project/LEGAL_REVIEW.md`; not legal advice):
  - **Taipei 101:** a registered word mark and Taiwan's first 3D mark; its owner said it would charge for commercial use of its image. The highest risk.
  - **7GO:** a "7" name in 7-Eleven's three colours for the same service. The closest echo.
  - **FamiWay:** reads like one of FamilyMart's "Fami" brands.
  - **Penglai Biomedical:** low risk.
  - No other real brand appears in the game's data.
  - These are the owner's decisions; nothing was renamed.
- **Left for WP-099:** keep COGITO's demo scenes (the only users of the two freesound clips), `documentation/`, `docs/` and `tools/` out of builds; ship `CREDITS.md`.
- **Picture check:** the main menu with Credits; the credits' top (the disclaimer, assets); the code; the licence texts.
- **Testing:** test_eft_licensing, new, 7/7. Related, all pass with no script errors: test_menus_settings, test_eft_entry, test_eft_act1_prologue, test_eft_free_roam, test_eft_gamepad_ui. Full QA (D-096): import 0 errors; project check OK (672 scripts, 316 scenes, 377 resources); 17 scenes clean; 169/170 tests on the first run. test_eft_groups failed one check (its 4 chasers' group movement: the known intermittent AI timing failure, KI-042; nothing in this package touches the AI). Rerun: 2 of 3 alone, 17/18 under 3-way load (there a different check: 4 screams where the cap is 3 in 4 s). test_eft_licensing 18/18 under 3-way load.

### D-168 Accessibility, settings and controller support, stage 3: the gamepad and its glyphs (WP-098)
- **Status:** ACCEPTED (checkpoint 0155) · **Date:** 2026-12-17
- **Pad families** (`InputLabels.family_for_name`, from `Input.get_joy_name`, matched loosely because names differ by platform): Xbox ("Xbox", "XInput"), PlayStation ("Sony", "DualShock", "DualSense", "PS3/4/5", "Wireless Controller"), Nintendo ("Nintendo", "Switch", "Joy-Con", "Pro Controller"), else generic.
- **Names by family** (`InputLabels.BUTTON_NAMES`): the bottom face button is A, Cross, B or A (generic); triggers RT, R2, ZR, RT; and so on for every button. `InputLabels.pad(action)` names an action's pad binding; `label(action)` and `hint()` use the pad's names while a pad is in use, the keys otherwise. The Bindings tab's gamepad column follows the family.
- **Glyphs:** four sheets in `assets/Graphics/InputIcons/PadGlyphs_<family>.png`, drawn for the project by `tools/ui/make_pad_glyphs.py` (10x10 cells of 100 px, the frame being Godot's button number; 17/18 the triggers). The interaction prompts (`DynamicInputIcon`) take the family's sheet.
  - COGITO's own gamepad sheet stays in the project but is no longer used: its frames do not follow Godot's button numbers past 4 (its frame 9 is a stick, 10 is empty), so LB and RB showed the wrong icon. The generic sheet replaces it.
- **Controls > Button prompts:** automatic (the pad in use, else the first connected) or a fixed family; saved with the bindings (`InputBindings.button_prompts`), reset with them.
- **Focus for the gamepad:**
  - the inventory: COGITO focused the first slot while the EFT screen was still hidden (it shows a frame later), so the focus was lost and the d-pad did nothing; the screen now focuses the first slot when it shows;
  - the workbench: focus on the first recipe that can be made, else Close (and again after the list is rebuilt);
  - the end card: Next is focused, so A turns the page;
  - already focused: the dialogue and travel box, the sleep menu, the trader, the kiosk, the death screen, the main, pause and options menus (LB/RB change tabs).
- **The inventory's pad hints** name the bound buttons for the family (they were fixed Xbox letters).
- **Picture check:** the four sheets drawn by the engine; the Controls tab with PlayStation prompts; the bed's prompts with PlayStation and Xbox glyphs; the inventory with PlayStation hints and its first slot focused; the workbench and sleep menu with a focused button.
- **Testing:** test_eft_gamepad_ui, new, 9/9; 18/18 under 3-way load. Related, all pass with no script errors: test_eft_rebinding, test_eft_accessibility, test_eft_inventory_ui, test_eft_crafting, test_eft_sleep, test_eft_dialogue, test_eft_endings, test_eft_difficulty, test_eft_outpost_travel, test_eft_vehicle_travel. Project check OK.
- **Not tested here:** a real controller; the test sends Godot's gamepad events. Holding a real pad of each family is for the user (M1 checklist, KI-026).

### D-167 Accessibility, settings and controller support, stage 2: difficulty (WP-098)
- **Status:** ACCEPTED (checkpoint 0154) · **Date:** 2026-12-17
- **Difficulty** (in the Accessibility autoload and its settings file; the tab's first choice): easy, normal (default) or hard, changeable any time.

  | | Easy | Normal | Hard |
  |---|---|---|---|
  | Damage the player takes (`Damageable`, the player only) | x0.5 | x1 | x1.5 |
  | A region's infected budget (`PopulationManager`, with the region's threat; from the next region loaded) | x0.6 | x1 | x1.4 |
  | A container's loot rolls (`LootContainer.fill`, with the region's scale) | x1.4 | x1 | x0.7 |

- **Why these three:** they set how hard a run is without touching the story's own fights (scripted guards and bosses take and deal the same).
- Infected hit by anything, and NPCs, take full damage.
- **Not per save:** a setting like the others; the tab says the infected count changes from the next region.
- **Picture check:** the tab with the difficulty at its top.
- **Testing:** test_eft_difficulty, new, 5/5; 18/18 under 3-way load. Related, all pass with no script errors: test_eft_accessibility, test_eft_damage, test_eft_player, test_eft_melee, test_eft_ranged, test_eft_population, test_eft_loot, test_eft_store, test_eft_death, test_eft_infection, test_eft_combat_feedback, test_menus_settings, test_eft_rebinding. Project check OK.

### D-166 Accessibility, settings and controller support, stage 1: accessibility options (WP-098)
- **Status:** ACCEPTED (checkpoint 0153) · **Date:** 2026-12-17
- **Plan (WP-098, three stages):** stage 1 (0153) accessibility options; stage 2 difficulty options; stage 3 the gamepad through every menu and controller glyphs (KI-027).
- **The Accessibility autoload** (`game/systems/settings/accessibility.gd`, `user://accessibility.cfg`, applied at start-up; every change applied and saved at once, signal `changed`):
  - **subtitles:** on or off (a line is still recorded for the game when off); size small 18, medium 22, large 30 px;
  - **colour vision:** normal, deuteranopia, protanopia or tritanopia;
  - **effects:** camera shake when hit, the infection's blur and vignette (the existing project settings their systems read).
- **Palettes** (`Accessibility.PALETTES`, `colour(key)`): the six survival bars, the hit markers (body, head, kill), the hurt arc and the mission tracker (current, done).
  - The colour-vision sets were chosen by simulating each deficiency (Machado et al. 2009, full severity, linear RGB) for the widest smallest gap between the bars among colours that read on the dark HUD, then assigned by meaning (health red, stamina yellow, hunger orange...).
  - Smallest gaps, as each deficiency sees them: protanopia 0.425 (the normal palette 0.187), deuteranopia 0.383 (0.119), tritanopia 0.414 (0.282).
  - The first hand-picked palettes for protanopia and tritanopia were worse than the normal one; the test showed it.
- **Where they apply:**
  - the HUD's bars (`UI_AttributeComponent` recolours on change, each bar with its own style box);
  - the hit markers and hurt arc (`combat_feedback_hud.gd`);
  - the mission tracker;
  - the subtitle size.
- **The options menu's Accessibility tab** (`AccessibilityPanel`): the options, a swatch row of the chosen palette, a reset; listed for gamepad tab focus.
- **Subtitles grow upward:** a large two-line subtitle covered the HUD's bars (the picture check).
- **Picture check (accessibility_shots):** the tab with the deuteranopia swatches; the HUD under the normal, deuteranopia and tritanopia palettes with large subtitles (taken again after the fix).
- **Testing:** test_eft_accessibility, new, 5/5; its load test in the full QA. Full QA (D-096): import 0 errors, project check OK (664 scripts, 314 scenes, 377 resources), 17 scenes clean, 167/167 tests on the first run; the load test 18/18.

### D-165 Optimisation: Taipei within its budgets (WP-096)
- **Status:** ACCEPTED (checkpoint 0152) · **Date:** 2026-12-17 · **WP-096 is complete** (one stage).
- **Found (KI-043, `primitive_attribution` at Lane A x Lane B, 5.83 M primitives):**
  - parked cars (Taipei 101's Life layer) 2.38 M: one MultiMesh per colour over the whole site, so every car (about 2,000 triangles each) was drawn whenever one was in view;
  - the site's trees 1.51 M: 240 m cells, each drawn in full with its shadow while its middle was within 220 m;
  - the outbreak dressing's abandoned cars and fallen scooters about 0.7 M, built like the parked cars.
- **Decided:**
  - **`ChunkedMultiMesh`** (`taipei101/core/chunked_multimesh.gd`) splits copies into 60 m cells, each culled and distance-ranged on its own.
  - **Cars** (parked and abandoned): `build_fields` draws each colour's full Kenney car up to 90 m. Beyond, all colours of a cell are ONE MultiMesh of a tinted box car (222 triangles; its paint takes the copy's colour; `T101Parking.tinted_box_car_mesh`, `paint_colour`), up to 400 m (was 900 m; the haze hides them past that).
  - **Fallen scooters:** cells, to 150 m.
  - **Trees** (`T101SiteBuilder`): 120 m cells, full tree and shadow to 120 m, the cheap tree to 520 m.
  - **Draw calls:** smaller cells add draw calls (one try at 60 m cells with a far copy per colour reached 3,088). One tinted far mesh per cell and the shorter far range bring them back.
  - **The capture tool** takes `--only <region>`.
- **Result (`documentation/progress/perf/perf_0152_taipei.md`):** Taipei at its 8 views 1.10-1.73 M primitives (was 4.4-6.9 M) and 1,240-1,974 draw calls (was 954-1,795): **PERF: PASS**. The other regions do not use the changed code (their numbers at 0151 stand; also measured unchanged in a full run before the last tuning).
- **Not done here:** occlusion culling and pooling: no budget calls for them now. The times on the target GPU remain to be measured (`perf_regions -- <dir> --hardware`).
- **Picture check:** the same three views before and after (no visible change); long views (Xinyi Rd west, Songshou Rd, high over Xinyi South) where the far cars are the tinted boxes with their colours, and the trees.
- **Testing:** test_eft_perf_cells, new, 4/4; 18/18 under 3-way load. Related, all pass with no script errors: test_eft_outbreak_state (its scooter check now finds the cells), test_t101_life, test_eft_regions, test_eft_perf_budgets, test_eft_anhe_lanes, test_eft_dressing, test_eft_hero_models, test_eft_hospital, test_eft_mrt_station, test_eft_nangang_lab, test_eft_night_market. Project check OK.

### D-164 Profiling tools and performance budgets (WP-095)
- **Status:** ACCEPTED (checkpoint 0151) · **Date:** 2026-12-17
- **Budgets are data:** `tools/qa/perf/budgets.json`: draw calls 2,000, primitives 2 M, objects 3,000, nodes 60,000, static memory 1,500 MB, load 30 s (the VM; 5 s stays the target-hardware aim, TESTING_STRATEGY 5), and on hardware only frame 16.6 ms, physics 4 ms, AI 2 ms. `PerfBudgets` reads them and lists what a measured view breaks.
- **The capture** (`tools/qa/perf/perf_regions.tscn -- <dir> [--hardware]`):
  - a new game in Taipei, then each region by RegionManager (story mode, population on);
  - each region's load time (travel to the scene ready and its vehicles placed);
  - views: every connector of the region, looking the way it faces, plus WP-043's three Xinyi South views;
  - per view: draw calls, primitives, objects, nodes, static memory, frame and physics ms over 8 frames; the AI's share of physics (the same frames with the infected's physics off; the difference); a screenshot;
  - `perf.md`, `perf.json`; every view checked; "PERF: PASS" or "PERF: FAIL n of m views"; exit 0 or 1 (CI style).
  - On the VM it runs at 640x360: counts do not depend on resolution, and software rendering takes about 2 s a frame in Taipei.
- **The analysis helper** `tools/qa/perf/primitive_attribution.tscn` hides each part of Taipei in turn at a view and lists what it costs.
- **First capture (0151, `documentation/progress/perf/perf_0151.md`):**
  - New Taipei, Tamsui, Keelung and Songshan are within every budget (260-978 draw calls, 44 k-469 k primitives, loads 4.6-9.8 s).
  - **Taipei breaks the primitive budget at all 8 views: 4.4-6.9 M** (draw calls 954-1,795: within; load 13.1 s). At Lane A x Lane B the parts cost: Taipei 101's Life layer (its traffic and pedestrians) 2.4 M, the surrounding city 1.7 M, the outbreak dressing 0.75 M, Xinyi South 0.63 M, each infected about 31 k. WP-037/043's reference (0.89-1.17 M) predates most of these. Recorded as KI-043 for WP-096 (optimisation).
  - The AI's physics share with up to 12 infected: 0-1.9 ms on the VM (budget 2 ms on hardware).
- **Picture check:** the capture's own screenshots (8 views on the sheet).
- **Testing:** test_eft_perf_budgets, new, 3/3; 18/18 under 3-way load. The capture ran over all five regions (13 views) and failed on its budget, as it should: 8 Taipei views over the primitive budget.

### D-163 Store outposts, stage 2: fast travel and shared storage (WP-118)
- **Status:** ACCEPTED (checkpoint 0150) · **Date:** 2026-12-17 · **WP-118 is complete.**
- **Route maps** (`RouteMap`, `game/world/objects/route_map.gd`): the safehouse's whiteboard and a blue map beside each claimed outpost's logbook. F: "Travel (outposts, safehouse)" (no prompt while there is nowhere to go).
- **The journey** (`OutpostTravel`, `game/systems/travel/outpost_travel.gd`): the dialogue box lists the others with the time on foot.
  - **Time:** the straight distance at 400 m an hour (the city is compressed), at least a quarter of an hour (TimeSkip).
  - **Risk:** at night (19:00-05:30) infected on the way three times in ten: 10-20 damage, never below 10.
  - **On the way:** fade out, a card ("To the FamiWay outpost"), Zhen at the other end: in front of an outpost's counter facing it, or at the safehouse's own connector.
  - Within a region (outposts are only in Taipei so far).
- **Shared storage:** each outpost has a storage locker in its back room (against the back wall's middle; the stock racks to its left, boxes and the generator to its right). It shares the safehouse storage chest's inventory: one set of contents, reached from either. After every load (each got its own copy from the scene state) the locker takes the chest's again.
  - Built with the store and hidden until the claim (containers made after the HUD starts are not known to it, KI-029).
  - `StoreInstance.containers()` leaves persistent storage out, so the stores' loot (and its tests) do not count the lockers.
- **Picture check (route_shots, 6 views):** the safehouse whiteboard's travel prompt (the first take looked at the wall behind it); the choice; the card on the way; arrival at the FamiWay's counter with its map and logbook (F Rest, E Sleep); the locker in the back room; the locker open with what the safehouse chest holds.
- **Testing:** test_eft_outpost_travel, new, 6/6; its load test in the full QA. test_eft_outpost 8/8, test_eft_store and test_eft_store_7go (their container counts now leave the lockers out), test_eft_store_layout, _brands, _power, test_eft_safehouse, test_eft_kiosk, test_eft_loot pass with no script errors. Project check OK. Full QA (D-096): import 0 errors, project check OK (653 scripts, 310 scenes, 377 resources), 17 scenes clean, 162/164 tests on the first run; the load test 18/18. Both failures were this package's: test_eft_district_encounters counted the two new lockers as district loot (104 of 102: the test now leaves outpost lockers out) and test_eft_interior_layout found the whiteboard's route-map box 0.06 m into the wall (moved 0.09 m into the room). After the fixes both pass, 18/18 each under 3-way load, with test_eft_outpost, test_eft_outpost_travel and test_eft_safehouse; the travel pictures were taken again.

### D-162 Store outposts, stage 1: claiming a store (WP-118)
- **Status:** ACCEPTED (checkpoint 0149) · **Date:** 2026-12-17
- **Plan (WP-118, two stages):** stage 1 (0149) claiming a store, rest and save there; stage 2 fast travel between outposts and the safehouse, and storage shared between them.
- **`StoreOutpost`** (`game/world/stores/store_outpost.gd`): a red logbook at the customer's edge of every store's counter (both Xinyi South stores: the FamiWay on Lane A, the 7GO on Xinyi Road).
  - **"Claim this store as an outpost"** needs: no living infected inside (the floor and the back room); the power on (StorePower: the grid or the generator); the front secure (its doors whole, pried or boarded).
  - Interacting says what is missing ("Not yet. To hold this store you need: the power on, the smashed front boarded up (2 wood planks)."), or boards up a smashed front when that is all that is missing and Zhen carries 2 wood planks, or claims the store.
  - **Boarding up** (`StorePower.board_up`): the smashed leaves come back as plank panels, collide again and slide as pried doors do (by themselves while the store has power). Saved with the store (`boarded`).
  - **Claimed** (flag `outpost_<store id>`): a safe zone over the floor and back room (no spawns: the FamiWay's spawn zone lies inside; the player counts as safe), an OUTPOST sign over the counter, and the logbook works as a safehouse bed: F rests and saves, E opens the sleep menu.
  - **A FamiWay's seating** rests better: sleep there gives a quarter more rest. The 7GO downtown has no seating.
  - It is not in the "safehouse_bed" group: the safehouse's bed stays the one the respawn and the tests find.
- **Fixed before the checkpoint:** the logbook was not in the "interactable" group, so the player's interaction ray found it but no prompt appeared (the test had called it directly). Found by the picture check; the test now checks the logbook's interactions.
- **Picture check (outpost_shots, 4 views):** the logbook on the dark counter with its prompt; the refusal saying what is missing; the boarded front from the lane; the claimed outpost, lit, with its sign. Four retakes placed the logbook on the counter top in front of the register and the view at eye height within reach.
- **Testing:** test_eft_outpost, new, 8/8; 18/18 under 3-way load (run again after the fix below). Related, all pass with no script errors: test_eft_kiosk, test_eft_mvp_playthrough, test_eft_population, test_eft_safehouse, test_eft_sleep, test_eft_store, test_eft_store_7go, test_eft_store_brands, test_eft_store_layout, test_eft_store_power, test_eft_m2_playthrough, test_eft_save_full_1/2, test_eft_death. Project check OK.

### D-161 Vehicle fuel, damage and repair, stage 2: damage and repair (WP-058)
- **Status:** ACCEPTED (checkpoint 0148) · **Date:** 2026-12-17 · **WP-058 is complete.**
- **Damage** (`DrivableCar`): the engine, 0-100 %, and four tyres.
  - **Crashes:** a contact that takes more than 6 m/s off the car (contact impulse / mass) costs 4 % per m/s above that; above 12 m/s a tyre can go flat. Contacts with people and infected (kinematic bodies) do not count: hitting one is not a crash.
  - **Weapons:** the car has a `Damageable` child (`VehicleHit`) that hands hits to the car: bullets and blasts take 40 % of their damage off the engine and flatten a tyre 15 % of the time; blows take 10 %. It is not in the "damageable" group (nothing hunts cars).
- **Effects:** below 50 % the engine pulls less (down to 35 % of its force near 0); below 40 % it smokes; at 0 it will not run ("It needs car parts and a toolbox"). A flat tyre grips at 45 % and holds the car to 35 km/h. The dash's second line shows "ENGINE 30 %   FLAT x1"; getting in says so too.
- **Repairs** (E on the car, before refuelling):
  - a tyre repair kit fixes one flat (a quarter of an hour, TimeSkip);
  - car parts and a toolbox add 50 % to the engine (45 minutes); the parts are used, the toolbox kept; without a toolbox there is no engine repair.
- **New items:** car parts (material, 3 kg), toolbox (tool, 4 kg), tyre repair kit (tool, 1.2 kg); icons by `tools/items/make_vehicle_icons.py`. In loot: garage (all three), car boot (the kit, a toolbox seldom), industrial (parts, toolbox).
- **Starting state:** Xinyi South's car has an 85 % engine (an old car); the others are whole.
- **Saved:** engine and tyres with the car (scene state) and in a travelling vehicle's record.
- **Known limit:** as for other objects, an E prompt that becomes possible while Zhen is already looking at the car (a kit picked up) appears once he looks away and back.
- **Picture check (damage_shots, 4 views and the icons):** the smoking car; the flat tyre from its side (the first take looked at the other side); the dash with engine and flat; the repair prompt (the first take was out of the interaction's reach, then showed the prompts built before the kit: the view now looks away and back).
- **Testing:** test_eft_vehicle_damage, new, 9/9; 18/18 under 3-way load. Related, all pass with no script errors: test_eft_car, test_eft_fuel (its gauge check now allows the engine line), test_eft_vehicle_travel, test_eft_travel, test_eft_tamsui, test_eft_keelung, test_eft_act3_industrial, test_eft_m2_playthrough, test_eft_save_full_1/2, test_eft_items, test_eft_loot, test_eft_ranged, test_eft_damage, test_eft_store. Project check OK.

### D-160 Vehicle fuel, damage and repair, stage 1: fuel (WP-058)
- **Status:** ACCEPTED (checkpoint 0147) · **Date:** 2026-12-17
- **Plan (WP-058, two stages):** stage 1 (0147) fuel and pumps; stage 2 damage (engine, tyres) and repair with parts and tools.
- **Tanks** (`DrivableCar.BODIES`):
  - the sedan: 40 L of petrol, 1 L per km driven, 6 L per hour of a journey;
  - the delivery truck: 70 L of diesel, 1.6 L per km, 8 L per hour.
  - Driving burns fuel by the distance covered under throttle. An empty tank kills the engine ("The engine coughs and dies"), and the car will not pull.
- **Starting fuel:** Xinyi South's car 20 L; the Zhonghe yard truck 30 L (what was left in it; the story's diesel is still needed to make it run); Keelung's and Tamsui's stand-ins 25 L.
- **Journeys** (Travel): a road refuses a car without the fuel for it ("not enough fuel. The road takes about 3 L; the tank has 2 L."). By car the journey burns its hours' worth; the car arrives with what is left (the Vehicles record carries it).
- **Refuelling:**
  - **from a can** carried: E on the car, "Refuel (fuel can, 5 L)" (petrol) or "(diesel can, 20 L)", shown only while there is room in the tank;
  - **at a pump** (`FuelPump`, worked by hand, 80 L of petrol and 80 L of diesel under it): with a vehicle within 9 m it fills the tank; otherwise it fills a can Zhen does not carry (a fuel can, then a diesel can); its prompt says which. What is left in it is saved.
  - Pumps stand where a road back needs a vehicle: on Keelung's freeway shoulder by the arrival, and on the pavement by Tamsui's arrival. Fuel cans are also in car boots and garages; the Zhonghe depot's pump fills diesel cans (WP-079).
- **The gauge:** "FUEL 20 / 40 L" low in front of the driver while driving (drawn over the car's shell), red under 15 %; a hint with the fuel on getting in.
- **Saved:** the fuel with the car (scene state) and in a travelling vehicle's record (D-159).
- **Fixed (WP-057's car):** getting out at times threw the car several metres into the air. The player's body is kinematic: the server moves it from the seat to the door at the next physics step, and with its collision already back the move swept through the car. Its collision now comes back after that step. Found by this package's test; it happened without the package's changes too.
- **Picture check (fuel_shots, 5 views):** the dash gauge (the first take hid it inside the car's body model: moved and drawn on top); the refuel prompt with a can carried; the road west refusing a car short of fuel; Keelung's pump with the car brought up; Tamsui's pump.
- **Testing:** test_eft_fuel, new, 13/13; 18/18 under 3-way load. Related, all pass with no script errors: test_eft_car, test_eft_vehicle_travel, test_eft_travel, test_eft_tamsui, test_eft_keelung, test_eft_act3_industrial, test_eft_m2_playthrough, test_eft_save_full_1/2. Project check OK. Full QA (D-096): import 0 errors, project check OK (643 scripts, 307 scenes, 374 resources), 17 scenes clean, 161/161 tests on the first run; the load test 18/18.

### D-159 Cross-region persistence, stage 2: vehicles cross regions (WP-065)
- **Status:** ACCEPTED (checkpoint 0146) · **Date:** 2026-12-17 · **WP-065 is complete.** Supersedes D-128's "the car stays where it was".
- **The Vehicles autoload** (`game/systems/vehicles/vehicles.gd`, provider "vehicles"):
  - **Ids:** a vehicle's id is its `vehicle_id`, or "<region>/<node name>" for one a region placed (Xinyi South's car is `taipei/Car`).
  - **Departing:** driving one out (Travel, by car) records it: the region it went to and the connector it arrived at.
  - **Syncing:** on every region load and every loaded game the vehicles are placed from the records:
    - in the region left, a recorded vehicle is **stowed** (hidden, no collision, not interactable, not run; the node stays, so story scripts that hold it keep working);
    - in the region reached, the region's own node is brought back, or a new one is built (taken out of the scene's saved state: its record places it);
    - it stands where it was last left (the record's position, updated on every save and region change) or, just arrived, **parked beside the arrival**: the first of ten spots around the connector with flat ground and room for the body (a ray and a box query), facing the way Zhen faces.
  - **Stand-ins:** Keelung's car and Tamsui's truck ("the car Zhen came in") stay for a direct load. A vehicle that arrives takes the stand-in's place: the stand-in node itself if it has the same body, else the new vehicle parks where it stood and the stand-in is stowed.
- **Travel:** by car the choice reads "Go (drive)" (it read "Go (the car stays here)").
- **`DrivableCar`:** `vehicle_id`, `stand_in`, `stowed`, `stow()`, `unstow()`.
- **Fuel, damage and repair** stay WP-058.
- **Picture check (vehicles_shots, 5 views):** Taipei's car parked beside Zhen at the foot of the Fuhe Bridge; Xinyi South's lot without it (he walked back); the car back by Xinyi Road's west end; at Tamsui in the stand-in truck's place; at Songshan Airport's arrival. The first take looked from behind the arrival, so Zhen stood in the road exit and its prompts showed; the views now look from ahead.
- **Testing:** test_eft_vehicle_travel, new, 11/11 (two regions driven, a save and a load, Keelung's and Tamsui's stand-ins, a parking spot for both bodies at all eight road arrivals); 18/18 under 3-way load. Related, all pass with no script errors: test_eft_travel (its 'car stays' checks changed to 'the car goes too'), test_eft_tamsui, test_eft_keelung, test_eft_keelung_town, test_eft_keelung_port, test_eft_car, test_eft_act3_industrial, test_eft_act3_tamsui, test_eft_save_full_1/2, test_eft_regions_save_1/2, test_eft_regions, test_eft_m2_playthrough. Project check OK.

### D-158 Cross-region persistence, stage 1: every region in every save (WP-065)
- **Status:** ACCEPTED (checkpoint 0145) · **Date:** 2026-12-17
- **Plan (WP-065, two stages):**
  - stage 1 (0145): every region's state in every save;
  - stage 2: vehicles cross regions with the player (the car driven out arrives with Zhen and is gone from where it was; the stand-in vehicles at Keelung and Tamsui are replaced). Fuel and damage stay WP-058.
- **Found (inspection):**
  - A save held the player state and only the current scene's state. A region left earlier lived only in the temp slot, which is emptied when the game starts. After a restart (or loading a save from the menu), going back to a region left before the save found it as built: containers refilled, storage empty, doors shut. Its cleared spawn zones survived (they are player-state data).
  - A slot kept the scene states of whatever game was saved in it before, so a new game saved into a used slot could later find the old game's regions.
  - A new game kept the player state in memory (the slot read at start-up, or the game left), so region-scoped data of regions not yet visited (`population@<region>`, time of day) went into the new game's saves.
  - A dropped item came back from a save as its scene's default pickup: the generic pickup saved no item.
- **Decided (framework, `CogitoSceneManager`):**
  - **The temp slot is the game being played:** it holds the state of each scene left during it.
  - **Saving** to a slot replaces the slot's scene states with the temp slot's, then writes the current scene's (`copy_scene_states`).
  - **Loading** a slot replaces the temp slot's scene states with the slot's, so the loaded game's other regions come back with it and nothing of the session before it remains.
  - **A new game** starts a fresh player state.
  - `scene_states_in(slot)`, `slot_size(slot)`.
- **Dropped items:** `CogitoObject` saves what a pickup component below it carries (`pickup_slot`: item and quantity) and gives it back when the scene state re-creates the object.
- **Region-scoped data in the player state** (populations, time of day, store power) was already kept per region by key (D-106); stores' ids must stay unique across regions (only Taipei has stores so far).
- **Size:** a save with all five regions visited (`tools/qa/probes/save_size_probe.gd`) measured 98 KB: Taipei 61 KB, New Taipei 15 KB, Keelung 7 KB, Tamsui 4 KB, Songshan 3 KB, the player state 6 KB. Budget per slot: 2 MB, checked by the test.
- **Also fixed:** the mission tracker of a HUD taken out of the tree with its scene (a save loaded from inside a region) rebuilt itself while the loaded missions were applied (a script error each load). Found by the picture check.
- **Picture check (save_shots, 4 views):** a new game changed in Taipei and in the QA fixture region, saved there, a restart stood in for (the temp slot emptied, another game's Taipei put in it), the slot loaded: the bandages on the fixture region's floor; back in Taipei the street gate open, the storage chest, and its contents (duct tape x2).
- **Testing:** test_eft_regions_save_1_write and _2_read, new (separate processes), 4/4 and 5/5; 18/18 each under 3-way load (the pair run in each lane). Fails without the fix: the slot lacked Taipei, Taipei came back with the storage empty after a load, a new game kept the old game's regions and its population key. Related, all pass with no script errors: test_eft_items, test_save_load, test_save_restart_1/2, test_scene_transition, test_eft_save_full_1/2, test_eft_save_version, test_eft_regions, test_eft_travel, test_eft_death, test_eft_store, test_eft_safehouse, test_cogito_kit, test_eft_missions, test_eft_mission_supply_run. Project check OK.

### D-157 Rebinding and control options (WP-121)
- **Status:** ACCEPTED (checkpoint 0144) · **Date:** 2026-12-17
- **`InputBindings`** (autoload, `game/systems/input/input_bindings.gd`):
  - captures the project's InputMap at start-up as the defaults;
  - applies the player's file (`user://input_bindings.cfg`: changed bindings and the options) over them.
- **Rebinding** (`rebind`) replaces one action's keyboard/mouse binding (a key, by its physical code, or a mouse button) or gamepad binding (a button, or a stick or trigger pushed past half way).
  - **Refused**, naming the action that has it: a key or button another gameplay action (`EFTControls.GAMEPLAY`) already uses.
  - **Allowed:** the gamepad pairs the scheme shares on purpose (`EFTControls.GAMEPAD_SHARED`: interact/reload, interact2/flashlight, the power's tap/hold, inventory/map).
  - `reset`, `reset_all`, `save`, `load_file`.
- **Options:** crouch as a toggle, aiming as a toggle (`is_held`: the player's crouch and the weapon rig's aim read it; a toggled aim ends when the weapon is put away), the gamepad look sensitivity (0.5-2.0, scaling the stick's look), head bob (0-1, scaling the movement preset's bob through `EFTPlayer.apply_headbob_comfort`; `options_changed` applies it at once). Invert Y already was an upstream option in the Gameplay tab.
- **The Bindings tab** of the options menu (it said "Coming soon") is now "Controls" (`BindingsPanel`):
  - the options, then a row per action by group with its two bindings;
  - choosing one waits for the next input (Escape cancels) and says what it waits for; a refusal is shown in the tab;
  - "Reset all to defaults". Every change is saved at once.
- **On-screen hints** already read the live InputMap (`InputLabels`), so they follow.
- **Picture check (bindings_shots, 4 views):** the tab's top, waiting for a key, a refusal, further down.
  - **Fix:** the waiting text widened its row and scrolled the tab sideways; the buttons now clip and the instruction moved to the tab's note line.
- **Testing:** test_eft_rebinding, new, 7/7; 18/18 under 3-way load. test_eft_input, test_menus_settings, test_player_movement, test_eft_player, _fp_weapon, _ranged and _melee pass with no script errors. Project check OK. Full QA (D-096): import 0 errors, project check OK (633 scripts, 304 scenes, 374 resources), 17 scenes clean, 157/157 tests on the first run; the load test 18/18. A WP-065 edit was in the project folder for about a minute during the scene checks (before the tests ran) and was taken out; scene runs do not save, so it changed nothing they did.

### D-156 Endings and epilogues, stage 3: the evidence to DJ Lulu (WP-089)
- **Status:** ACCEPTED (checkpoint 0143) · **Date:** 2026-12-17 · **WP-089 is complete.**
- **`Broadcast`** (`game/story/broadcast.gd`) holds the four pieces (the bible's list):

  | Piece | Flag | Where |
  |---|---|---|
  | The payoff | `a1_evidence_1` | 33F |
  | The care-home report | `a2_evidence_2` | Xinyi General |
  | The trial schedule | `a2_evidence_3` | the Nangang lab |
  | Victor's own orders | `a4_evidence_4` | the last night |

- **Mission `a4_broadcast`, "Midnight Taipei",** begins with all four held:
  - from `LastNight` when Victor's orders are taken;
  - from `Act2Director` in Taipei, for a game loaded later.
- **The delivery:** Zhen at Lulu's desk (within 3.5 m, on her floor) with all four: she takes them (`a4_evidence_lulu`, two hints).
  - Penglai is then exposed in every ending (`Ending`, +2).
  - Her broadcast (`a4_endings.evidence_1-2`) plays at the end.
  - Staying can now end well.
- **Subtitles:** the ending card's recorded lines now show as subtitles (the subtitle layer sits above the card); the card clears them when it closes.
- **Picture check (broadcast_shots, 3 views):** Lulu at her desk from the door, the delivery, the ending's first page with its line subtitled.
  - **Fixes:** the delivery's text ran off the screen (two hints); the card's lines had no subtitles.
- **Testing:** test_eft_broadcast, new, 3/3; 18/18 under 3-way load. test_eft_endings, _final_choice, _route_departure, _victor, _act2_studio, _act2_lab and _act2_daan pass with no script errors. Project check OK (629 scripts, 303 scenes, 374 resources).

### D-155 Endings and epilogues, stage 2: the final choice at the dock (WP-089)
- **Status:** ACCEPTED (checkpoint 0142) · **Date:** 2026-12-17
- **`FinalChoice`** (`game/story/final_choice.gd`) runs at the departure post between "Leave" and the departure (`RouteDeparture.use`).
- **When it runs:** only if two or more of Zhen's people would go: Ah-Hui (and Jun) if home, Uncle Kao if met, Maya if she joined, Dr. Lin if protected, Captain Chen if he joined (never on his own boat). Never when staying, and once.
- **What is said:** Zhen says "one place too few" (`a4_final_choice.01`); then the offers of those who would volunteer (the bible's three): Uncle Kao (`.kao`), Dr. Lin (`.lin`), Captain Chen (`.chen`).
- **The choice** ("Who stays behind?"):

  | Option | Lines | Flags | The ending |
  |---|---|---|---|
  | Accept a volunteer's offer | `.accept` | `a4_stays_<id>`, `a4_final_volunteer` | +1 |
  | Leave someone else behind | | `a4_stays_<id>` | -2 |
  | Refuse: we all go (only when someone offered) | `.refuse` | `a4_final_refused` | bitter: one too many aboard |

  Then `a4_final_choice_done`.
- **The cards** say who stayed: Ah-Hui, Maya or Dr. Lin left on the dock, Dr. Lin staying as she asked, Captain Chen giving his place.
- **No new recorded lines:** the voice script had all six.
- **Picture check (final_shots, 4 views):** Leave at the Golden Harvest's post, the choice (Captain Chen not offered on his own boat), the ending, Dr. Lin's card. No changes needed.
- **Testing:** test_eft_final_choice, new, 5/5; 18/18 under 3-way load. test_eft_endings, _route_departure and _routes pass with no script errors. Project check OK (626 scripts, 302 scenes, 373 resources).

### D-154 Endings and epilogues, stage 1: the endings and the epilogue (WP-089)
- **Status:** ACCEPTED (checkpoint 0141) · **Date:** 2026-12-17
- **WP-089 detailed into three stages:**
  1. **The endings and the epilogue** (this checkpoint).
  2. **The final choice at the dock:** one place too few; who volunteers (Uncle Kao, Captain Chen, Dr. Lin; `a4_final_choice.*`) and who stays, feeding the endings and the cards.
  3. **The evidence to DJ Lulu:** all four pieces carried to her studio (`a4_evidence_lulu`), the source of "Penglai exposed".
- **`Ending.evaluate(tree, route)`** (`game/systems/endings/ending.gd`) returns the ending: the route, good or bitter, the score and its reasons, the title and text, the recorded lines and the cards. The bible's section 9 gives the factors; the weights are mine (the user may re-weigh them).
  - **Bitter, always:** Victor's deal (`a4_victor_deal`).
  - **Bitter for a route:** the plane if the infected reached it on the runway (`a4_runway_breached`, now set by `Act4Songshan` when `RunwayRaid.touched` > 0); staying unless Penglai was exposed ("the city goes quiet around the lab").
  - **Otherwise the score**, good at 3 or more:

    | Factor | Points |
    |---|---|
    | Ah-Hui home, Jun alive, Uncle Kao's pills, Maya with Zhen | +1 each |
    | Dr. Lin protected or a witness / given up | +1 / -2 |
    | Penglai exposed (`a4_evidence_lulu`, stage 3) / else three or more pieces held | +2 / +1 |
    | The infection at stage 0-1 / at 3 or more (a dose holding it) | +1 / -2 (-1) |
    | Two or more doses carried | +1 |
    | The route faction (ship: Port Authority; freighter: Harbour Crew; plane: Temple Watch) friendly or better / hostile | +1 / -2 |
    | Victor handed to Colonel Ho | +1 |

- **The ten endings** take the bible's table: the ship (The Last Ship / Through the Check), the freighter (The Orient Star, with Victor in chains in the hold or never aboard / Victor's Cargo), the boat (The Golden Harvest / Burial at Sea), the plane (Over Taipei 101 / After the Runway Fell), staying (The Cure / The Quiet City).
- **Lines:** if Penglai was exposed, DJ Lulu's broadcast (`a4_endings.evidence_1`, `.evidence_2`), then the route's own line (Colonel Ho's PA, Captain Chen, Amy Lo, Zhen's call to his mother; the freighter has none).
- **The epilogue cards,** one per person met:
  - Ah-Hui (and Jun), Uncle Kao (he never leaves his building), Maya, Captain Chen, Dr. Lin (by her fate), DJ Lulu, Amy Lo;
  - Penglai (exposed or not; Victor's fate) and Taiwan;
  - last, Zhen's mother: the arrivals hall at Los Angeles airport (good), a phone ringing (staying), a message never answered (bitter).
- **`EndCard`** (replacing the interim card) fades in the ending, plays its lines, then shows the cards one at a time (Next) and returns to the main menu; the game stays paused.
- **Picture check (endings_shots, 10 views):** a good boat with Penglai exposed (the ending, six of its cards) and Victor's deal on the freighter (its bitter ending, Penglai, the message never answered).
  - **Fixes:** the text was small (bigger now, in a centred container); the freighter's good text now follows Victor's fate.
- **Testing:** test_eft_endings, new, 8/8; 18/18 under 3-way load. test_eft_route_departure (the card) and _act4_runway (the breach flag) pass with no script errors. **Full QA (D-096, due):** import 0 errors; project check OK (623 scripts, 301 scenes, 373 resources); 17 scenes with 0 errors; 152 of 154 tests on the first run: test_ai and test_eft_population each failed once (the agent short of its target; one infected not despawned). Afterwards both passed alone 3/3 and 18/18 under 3-way load; the cause was not found (KI-042). test_eft_endings 18/18 under 3-way load in it.

### D-153 Keelung's final missions, stage 5b: Victor (WP-082)
- **Status:** ACCEPTED (checkpoint 0140) · **Date:** 2026-12-17 · **WP-082 is complete.**
- **After Ko falls** (`LastNight`, D-152):
  - Victor Tsai steps out of the SUV, in its headlights before the bonnet.
  - His men hold their fire and stand down ("Enough.").
  - Mission `a4_last_night` gains its second objective, "Victor Tsai: his offer, and his fate" (`a4_victor_done`, marker `a4_victor`).
- **The offer:** with Zhen within 8 m, Victor makes his offer (`a4_last_night.06`), then four choices:

  | Choice | Lines | Flag | Evidence 4 | What happens |
  |---|---|---|---|---|
  | Take his deal: your blood for a cabin | `.deal` | `a4_victor_deal` | no | his medic draws two pints; a sealed envelope, a cabin guaranteed; Victor, the SUV and his men leave. The bitter version of any ending (WP-089) |
  | Kill him | | `a4_victor_killed` | yes | one shot; his orders in his jacket |
  | Leave him to the infected | `.left` | `a4_victor_left` | yes | Zhen takes his keys, rifles and papers; the noise and the headlights bring three infected for him |
  | Hand him to Colonel Ho, with the evidence | `.arrest`, Ho on the radio `.arrest_ho` | `a4_victor_arrested` | yes | only with evidence 1-3 (`a1_evidence_1`, `a2_evidence_2`, `a2_evidence_3`) and a Port Authority not hostile; otherwise refused and offered again. The choice shows how many pieces Zhen has |

- **Evidence 4:** every fate but the deal gives Victor's own orders (`a4_evidence_4`; the bible's fourth piece). Then `a4_victor_done` and `a4_last_night_done`: the night is over and the routes may leave.
- **Walking away:**
  - Closing the offer: Victor makes it again when Zhen comes back.
  - A load before the choice: the SUV, the team and Victor come again the next night, without Ko (he stays dead).
- **What the deal buys** (the guaranteed cabin) and how each fate shapes the endings are WP-089's.
- **No new recorded lines** were needed: the voice script had all six.
- **Picture check (victor_shots, 4 views):** Victor stepping out, the offer and its choices, Colonel Ho refused, left to the infected.
  - **Fix:** the SUV was put without regard to the navigation mesh and stood in a wall, Victor beside it. Both are now on the mesh, Victor in the headlights.
- **Testing:** test_eft_victor, new, 6/6; 18/18 under 3-way load. test_eft_last_night updated (Ko's death now brings Victor; the night is not over before his fate) and passes, 18/18 under load; test_eft_routes, _route_departure and _act4_keelung pass; no script errors. Project check OK (620 scripts, 300 scenes, 373 resources).

### D-152 Keelung's final missions, stage 5a: the last night, the strike and Commander Ko (WP-082)
- **Status:** ACCEPTED (checkpoint 0139) · **Date:** 2026-12-17
- **Stage 5 split in two**, the fight and the choice each a checkpoint's work:
  - **5a, the strike and Commander Ko** (this checkpoint);
  - **5b, Victor's offer** (a4_last_night.06) and his fate: killed, left to the infected (.left), handed to Colonel Ho with the evidence (.arrest, .arrest_ho), or his deal taken (.deal: the bitter ending).
- **`LastNight`**, an autoload (story mode only; registered after `Routes`), checks once a second:
  1. **One way out:** when the chosen route's needs are met (all but those checked on leaving), Zhen says "One way out" (`a4_last_night.01`, once; `a4_way_out`).
  2. **The strike:** the first night (19:00 to 05:00) Zhen is in a region (the WorldRoot above the player) and out of dialogue, Penglai strikes "wherever the player is".
     - Penglai's black SUV pulls up, headlights on Zhen, 28-42 m away on the navigation mesh with a path to Zhen.
     - Commander Ko (`ko_senses`: three times a guard's health, darker) and four guards in a line abreast with him get out, hostile and told where Zhen is.
     - Mission `a4_last_night`, "The Last Night", begins (`a4_last_night_started`).
  3. **Ko:** within 25 m he speaks (`.02`-`.04`; "take him alive", but his guards shoot all the same, the standing decision); below a third of his health, `.05`; his lines stop if he dies mid-sentence. Ko dead: `a4_ko_down`, and in 5a the night is over (`a4_last_night_done`); 5b puts Victor between the two.
  4. **Leaving mid-strike** (travel, a load): the strike goes with its region and comes again the next night. Ko and his team are saved as dead like any guard (`penglai_dead_ln_*`).
- **`Routes.departure_gap`** holds every route until the night is over (`LAST_NIGHT_FLAG`, "the last night: Penglai has not come for Zhen yet"), after the route's own needs.
- **Tests that leave by a route** now set the night as over and switch the strike off (`LastNight.auto`).
- **Picture check (lastnight_shots, 4 views, at dusk inside the night's hours):** the strike arriving, the team, Ko speaking, Ko down.
  - **Fixes:**
    - The strike came out of the dark unseen (the SUV and its headlights).
    - Ko was thrown into the air by a guard spawned into him (the team now stands abreast, the SUV 9 m back); the test checks they stand on the ground.
    - The picture harness's current scene is not the region (`LastNight` now finds the region above the player).
- **Testing:** test_eft_last_night, new, 6/6; 18/18 under 3-way load (its first load run found the strike can wait a while for the navigation mesh under load: the test now checks as the autoload does, once a second). test_eft_routes, _route_departure and _act4_keelung updated (no route leaves before the last night; the strike off in them) and pass; test_eft_penglai_guard and _act2_lab pass; no script errors. Project check OK (618 scripts, 299 scenes, 373 resources).

### D-151 Keelung's final missions, stage 4c: the runway (WP-082)
- **Status:** ACCEPTED (checkpoint 0138) · **Date:** 2026-12-17 · Stage 4 (the plane) is complete.
- **Mission `a4_runway`, "Clear the Runway"**, begun by `Act4Songshan` once the plane is repaired (sequential):
  1. **The wreckage:** four wrecks down runway 10/28 (`WRECKS`: two cars, a baggage tug with three carts, a catering truck with its box raised), each pushed 34 m north onto the grass (`a4_wreck_<n>`; loud). All four: `a4_runway_wreckage`. A ray down the runway's middle then meets nothing.
  2. **The hold:** at the engine Zhen tells Amy; she climbs in and taxis (`RunwayRaid`, modelled on `TempleRaid`). Each of three waves (4, 6, 8 infected) starts the plane on its next leg (`LEGS`: the hangar to the taxiway, west along it, up the link, to runway 10's threshold); the engine's noise sounds from the plane and the infected come from around it (`SOURCES`). A wave ends when its infected are down and the plane has finished its leg. Then `a4_runway_cleared`: the plane at the threshold nose east (`THRESHOLD`), Amy and the departure post beside it.
- **Loads:**
  - During the hold, the plane is back in the hangar and the wrecks stay where they were pushed; the hold starts again.
  - After the hold, the plane waits at the threshold (`RunwayRaid.park`).
- **The plane** is now an `AnimatableBody3D` (it pushes what it meets as it taxis), not synced to physics: synced, a position set on a load did not hold. The engine's interaction box rides with it.
- **Breach:** `touched` = the most raid infected within 4 m of the plane at once (reported, not failed on, as the temple's raid).
- **Despawning:** the infected appear within the population manager's despawn distance of a Zhen who stays near the plane. One who walks away loses them, and their wave ends.
- **The plane route** is ready with two drums of avgas once the runway is cleared: stage 4 gives every need of the plane its source.
- **No recorded lines:** Amy's words are hints.
- **Picture check (act4rw_shots, 9 views):** the wrecks down the runway, one close up; pushed onto the grass; the runway clear; the plane taxiing out; on the taxiway; at the threshold with Amy and the post; down the runway; at night.
  - **Fix:** the wrecks read as crates; they now have car, tug-and-carts and truck shapes.
- **Testing:** test_eft_act4_runway, new, 7/7; 18/18 under 3-way load (its first runs found the plane would not stay where it was put, synced to physics, and that the real-speed check needs Zhen near the plane: fixed). test_eft_act4_plane, _songshan, _routes and _route_departure pass with no script errors. **Full QA (D-096, due):** import 0 errors; project check OK (615 scripts, 298 scenes, 371 resources); 17 scenes with 0 errors (Songshan's new among them); 151/151 tests on the first run; test_eft_act4_runway 18/18 under 3-way load in it.

### D-150 Keelung's final missions, stage 4b: the plane's needs (WP-082)
- **Status:** ACCEPTED (checkpoint 0137) · **Date:** 2026-12-16
- **`Act4Songshan`**, added by `SongshanRegion` in story mode; nothing happens before Act 3 is over. Mission `a4_plane`, "The Light Aircraft", is the plane route's mission (`RouteDefinition.mission`), so `Routes` begins it when Act 3 ends ("Amy Lo has gone ahead to Songshan Airport...").

  | Objective | Where | How | Flag |
  |---|---|---|---|
  | Amy Lo | by the plane's nose in the flight school's hangar (`AMY_SPOT`) | Zhen near her with no infected close: what the plane needs, as two hints | `a4_amy_hangar` |
  | Aviation fuel | the fuel farm's hand pump, on the pump stand's apron side (`PUMP`) | a drum (`avgas_drum`) at a time while Zhen carries fewer than two | `a4_avgas` (two carried) |
  | The parts | the padlocked parts cage in the hangar's south-west corner (`CAGE`) | a crowbar forces it; the hangar's tool cabinet always holds one (`guaranteed_items`) | `a4_cage_open` |
  | The repair | the engine (an invisible box before the propeller, `ENGINE`) | with the cage open, Amy fits the magneto and runs the engine up: loud; five infected come across the apron and taxiway (`runup`); when they are down, repaired. A load during the run-up starts it again | `a4_plane_repaired` |

- **Amy leaves Yonghe:** `Act3Director` no longer places her in the Temple Watch's camp once Act 3 is over.
- **The drums:** each now weighs 9 kg instead of 18. Two at 18 kg were over the 30 kg hard carry limit even with empty hands, so the route's need could never be met (found by the new test).
- **The route's needs:** after the repair, the plane lacks only the runway (`a4_runway_cleared`, stage 4c). The drums are taken when the plane leaves.
- **No recorded lines:** Amy's words are hints.
- **Picture check (act4pl_shots, 7 views):** Amy by the plane and her words; the hand pump; the cage, shut and forced; the run-up's infected on the taxiway; repaired.
  - **Fixes:** the pump hid behind its stand (moved to the apron side); Amy's words ran off the screen (two shorter hints); the cage was barely visible (a firmer mesh).
- **Testing:** test_eft_act4_plane, new, 9/9; 18/18 under 3-way load (its first run found the drums too heavy to carry two: fixed). test_eft_act4_boat_stay updated (the plane's mission begins too) and passes; test_eft_songshan, _routes, _route_departure, _act3_lastship and _act3_fireworks pass with no script errors. Project check OK (612 scripts, 297 scenes, 370 resources).

### D-149 Keelung's final missions, stage 4a: Songshan Airport (WP-082)
- **Status:** ACCEPTED (checkpoint 0136) · **Date:** 2026-12-16
- **Stage 4 split in three** (a new region and a set-piece are each a checkpoint's work, as WP-080 and WP-078 were):
  - **4a, Songshan Airport as a region** (this checkpoint), built empty of story;
  - **4b, the plane's needs:** Amy Lo at the hangar, aviation fuel (`avgas_drum`) from the fuel farm, the repair (`a4_plane_repaired`); the plane route's mission (`RouteDefinition.mission`);
  - **4c, the runway:** cleared and held against the infected (`a4_runway_cleared`).
- **The region** (`SongshanRegion`, `game/world/regions/songshan/`; x east, z south; the map compressed: the runway is 520 m):

  | Part | Where | What |
  |---|---|---|
  | Landside | z 28..110 | Minquan East Road along the airport; Dunhua North Road south to the exit (the arrival, `DunhuaNorth`); the forecourt under a canopy; the car park; cars, a bus |
  | The terminal | x -140..10, z 0..28 | one hall to walk through: three landside doors, two gate doors to the apron; check-in islands, seats, a convenience store, a pharmacy kiosk, the departures board; dim emergency lights |
  | Airside | z -150..0 | the apron with two airliners at their stands (an invented airline, Formosa Sky); the taxiway and three links; runway 10/28 with its paint (numbers, threshold bars, aiming points, edge lights); grass; the control tower |
  | The flight school | x 110..154, z -40..-4 | the hangar, open to the apron, work lights; Amy's four-seat plane, B-07216 (`PLANE`, its own StaticBody for stage 4b) |
  | The fuel farm | x 170..210, z -36..-6 | two avgas tanks in a bund, the office, a pump stand, a bowser |

  A chain-link fence divides landside from airside, with an open vehicle gate by the tower; hoardings close the edge; the Keelung River and Yangmingshan lie beyond.
- **Content:** 12 containers (the store, the pharmacy, airline counters, left luggage, the hangar's locker and tools, the fuel office, car boots); 8 infected zones (the terminal, the forecourt, the road, the apron, the hangar, the taxiway, the runway's two halves); 15 bilingual signs; points of interest.
- **Travel:**
  - **Taipei's exit north** on Keelung Road (x -520), on foot or by car. In story mode it opens once Amy Lo has told Zhen about the plane (`a3_amy_met`).
  - **The way back:** Dunhua North Road, arriving at Taipei's new connector `KeelungRdNorth`.
  - **The region:** `region.tres` (threat 1.4, loot 1.1); Taipei lists it as a neighbour.
- **The plane's departure post** (WP-088 waited for this) stands in the hangar in story mode; the route's region is now `songshan`.
- **The sign font** gains the new characters (`make_signage_font.py`: the signs, the road signs, the registration).
- **Picture check (14 views):** the arrival, the terminal's front, the hall, the store, the apron, the hangar, the plane from two sides, the fuel farm, runway 10, an overview, the tower, the apron and the hall at night.
  - **Fixes:** the hangar's roof showed sky between its three planes (now a roof and a ridge); the plane read black under the overhead lights (brighter work lights, and lamps on stands beside it); the AVGAS sign hid behind the tanks (now on the front tank).
- **Testing:** test_eft_songshan, new, 15/15; 18/18 under 3-way load. test_eft_regions, _routes, _route_departure, _travel, _tamsui and test_world_systems pass with no script errors. The region's scene runs with 0 errors and joins the full QA's list. Project check OK (609 scripts, 296 scenes, 369 resources).

### D-148 Keelung's final missions, stage 3: the boat's and staying's needs (WP-082)
- **Status:** ACCEPTED (checkpoint 0135) · **Date:** 2026-12-16
- **Act 4's missions begin with Act 3's end:** `RouteDefinition.mission` names the mission that gathers a route's needs. `Routes.begin_missions()` (every second, story mode) begins it once Act 3 is over and the route is known, unless it is active, completed or marked done (`<id>_done`), or a `mission_unless` flag is set.

  | Route | Mission | Unless |
  |---|---|---|
  | The evacuation ship | `a4_papers` (D-147) | |
  | The *Orient Star* | `a4_freighter` (D-147) | |
  | The *Golden Harvest* | `a4_pump`, "The Fuel Pump" | |
  | Staying for the cure | `a4_stay`, "Staying for the Cure" | `a2_lin_given` |
  | The plane | (stage 4) | |

  Keelung's director still begins its two itself; both are harmless together.
- **"The Fuel Pump"** (sequential):
  1. The spares crate in the Zhonghe diesel depot's pump house (`Act3Director.SPARES`, under a work light) gives a fuel pump (`fuel_pump`) once Act 3 is over, while Zhen carries none. The first opening (`a4_pump_found`) is loud: three infected come in from the depot's gate (`pump_infected`).
  2. Zhen near Captain Chen with it (`Act3Tamsui.pump_wait`): Chen looks it over (`a4_pump_shown`). The pump stays with Zhen; the route takes it when the boat sails.
- **"Staying for the Cure"** at the Nangang lab (any order, but the panel wants the generator first). Penglai's guards still hold the lab.
  - **The research:** a server terminal between the racks upstairs (`NangangLab.TERMINAL`) copies Dr. Lin's missing research (`lin_research`, `a4_research_copied`). If she was given up, it is "only numbers".
  - **The generator:** the bioreactor's own diesel generator outside the hall's south wall (`GENERATOR`; Penglai let it run dry when batch 14 went to Keelung). A fuel can (`a4_generator_fuelled`); it is heard 30 m away.
  - **The panel:** restarts the bioreactor (`a4_bioreactor_power`). A status lamp on it is green while the bioreactor runs (Penglai's, before Act 4; or restarted) and red without power. Before Act 4 the panel reads as in Act 2.
- **No recorded lines:** the people's words are hints.
- **Picture check (act4bs_shots, 10 views):** the crate, opened, the infected coming; Chen without and with the pump; the terminal, the research copied; the panel without power, the generator, the bioreactor running.
  - **Fixes:** the pump house was dark inside and the crate dark green: a work light over a wooden crate.
- **Testing:** test_eft_act4_boat_stay, new, 9/9; 18/18 under 3-way load. **Full QA (D-096, due):** import 0 errors; project check OK (606 scripts, 294 scenes, 368 resources); 16 scenes with 0 errors; 148/148 tests on the first run (every Act 3 and route test among them, with Routes now beginning missions); test_eft_act4_boat_stay 18/18 under 3-way load in it.

### D-147 Keelung's final missions, stage 2: the Keelung routes' needs (WP-082)
- **Status:** ACCEPTED (checkpoint 0134) · **Date:** 2026-12-16
- **Two Act 4 missions**, begun at Keelung once Act 3 is over (`a3_done`), in any order:

  | Mission | What | Where | Flags | Reward |
  |---|---|---|---|---|
  | `a4_papers`, "Papers for the Ship" | two first-aid kits for the terminal's infirmary, a fuel can for the generators (each taken when carried) | Colonel Ho's desk ("Ask Colonel Ho about papers") | `a4_ho_medicine`, `a4_ho_fuel`, then `a4_ship_papers` | +15 Port Authority |
  | `a4_freighter`, "Passage on the Orient Star" | Boss Fei's price: two fuel cans, two first-aid kits or two suppressant doses (Zhen picks; the counts carried are shown) | Fei's table by his office (`Act3Keelung.FEI_TABLE`) | `a4_fei_paid` | +10 Harbour Crew |
  | | the night way: the old fort's searchlight switched off, only at night (18:00-05:00) | the switch box at the searchlight's foot (`Act3Keelung.SWITCH`) | `a4_port_night_way` | -15 Port Authority if one of its guards sees it done |

- **No gold:** the game has no gold item, so Fei's price is paid in goods. The route's price text says so ("fuel, medicine or doses").
- **The freighter sails at night:** a new need on `2_freighter.tres`, HOURS "22-4", checked at departure.
- **The searchlight** (`KeelungRegion.searchlight`) stays out after a load. Its lens is now its own node under the light, so it goes dark too; the housing is unlit metal.
- **Prompts:** a prop's prompt is changed with `Act3Keelung._relabel` (the interaction component takes the text from `object_state_updated`); the HUD reads it again after the press.
- **No recorded lines:** the people's words are hints.
- **Picture check (act4kl_shots, 9 views):**
  - Ho's request, the papers given, Fei's three choices, the switch before and after, and the searchlight on and off at night (close up and over the water).
  - **Fixes:** the lens stayed lit when the light went out (it was part of the merged decoration mesh); the switch's prompt did not change.
- **Testing:** test_eft_act4_keelung, new, 7/7; 18/18 under 3-way load. test_eft_routes updated (the freighter has three needs) and passes; test_eft_route_departure, _act3_lastship, _act3_authority, _act3_crew, _act3_road, _act3_tamsui and _factions pass with no script errors. Project check OK (604 scripts, 293 scenes, 366 resources).

### D-146 Keelung's final missions, stage 1: Act 3 ends (WP-082)
- **Status:** ACCEPTED (checkpoint 0133) · **Date:** 2026-12-16
- **Detailed into five stages:**
  1. **Act 3 ends** (this checkpoint).
  2. **The Keelung routes' needs:** Colonel Ho's papers, Boss Fei's price paid at his office, the night way through the port.
  3. **The boat and staying:** the fuel pump in the Zhonghe industrial park; Dr. Lin's research and the bioreactor's power.
  4. **The plane:** Songshan airport as a region, aviation fuel, the repair, the runway's defence.
  5. **The last night:** Penglai strikes wherever Zhen is; Commander Ko, then Victor (killed, left to the infected, handed to Colonel Ho, or his deal taken).

  The final choice at the dock and the endings are WP-089's.
- **Mission a3_lastship, "Every Route in Sight"** (the bible's beat 6): begun in Keelung once "The Check" and "The Orient Star" are done. Four objectives in any order:

  | Objective | Line | Where | Set by | Flag |
  |---|---|---|---|---|
  | The harbour speakers | a3_lastship.01, `colonel_ho_pa`: "The last evacuation ship sails in seven days. Places are limited. Checks are strict." | anywhere in Keelung, at once | `Act3Keelung` | `a3_ho_announce` |
  | Boss Fei's price | .02: "The price just went up. Supply and demand, kid." | near Fei at his office | `Act3Keelung` | `a3_fei_price` |
  | Captain Chen | .03: "One more part. The fuel pump. Then she floats." | near Chen at the *Golden Harvest*, Tamsui | `Act3Tamsui`, once his mission is done | `a3_chen_pump` |
  | Amy Lo | .04: "I need a runway, Zhen. Two thousand metres with nothing on it. Easy, right?" | near Amy in the Temple Watch's camp, Yonghe | `Act3Director`, once the fireworks are done | `a3_amy_runway` |

  When all four are heard: flag `a3_done`. Act 3 is over ("Act 3 is over. Every route is in sight: choose one at its departure…").
- **The route choice waits for it:** `Routes.COMMIT_FLAG` (`a3_done`) gates `commit()`. Before it, a departure post says "Too soon to choose. When the last ship is announced, every way out will be in sight."
- **The helper** (`Act3LastShip.wait_and_say`) is a static coroutine run beside a director, which waits for the player near the person while the mission runs.
  - **Fix:** it resumed on a freed director after a region unloaded: a script error in test_eft_act3_tamsui, _fireworks and _industrial, whose checks still passed. Every resume now checks `is_instance_valid`.
- **Picture check (5 views):** the mission panel after the announcement, the "too soon" hint, Boss Fei, Act 3's end message, the choice offered. No changes needed.
- **Testing:**
  - test_eft_act3_lastship (new, 6/6; 18/18 under 3-way load) covers Keelung's two, Chen's, Amy's and Act 3's end, a load after, and the voiced lines.
  - After the fix, test_eft_act3_tamsui passes 18/18 under load.
  - test_eft_routes and test_eft_route_departure are updated (no choice before Act 3 ends); the related Act 3 tests pass with no script errors.

### D-145 The escape route system, stage 2: the departure points (WP-088)
- **Status:** ACCEPTED (checkpoint 0132) · **Date:** 2026-12-16
- **The posts** (`RouteDeparture`, story mode only): a dark post with a coloured cap and the route's name over it, turning to face the player.
  - **Keelung:** the evacuation ship's, by its gangway landing (`KeelungRegion.SHIP_DEPARTURE`); the *Orient Star*'s, on her quay between two cranes (`FREIGHTER_DEPARTURE`).
  - **Tamsui:** the *Golden Harvest*'s, on the sand by her stern quarter.
  - **Taipei:** staying for the cure, by the bioreactor's panel in the Nangang lab.
  - **The plane's** waits for Songshan, which has no region yet.
- **Using a post:**
  - **A route not known:** a hint ("Not a way off the island you know of yet").
  - **No route chosen yet:** "Choose this way off the island? Once chosen, the others are closed to you." Choosing commits (D-144: final), and a hint points to the journal. "Not yet" leaves it open.
  - **Another route chosen:** a hint naming it.
  - **The chosen route:** if a need is unmet, "Not yet: <the first unmet need>", the departure checks included (the gangway's fever check, the tide). Otherwise "Leave now? There is no coming back."
  - **Leaving:** consumed items are taken (`Routes.depart`), then the end card.
- **The end card** (`EndCard`, interim): the screen fades to black with the route's name, a line on how Zhen left, and "What came after is still being written." The game pauses; a button returns to the main menu (a reset load, as the pause menu's does). WP-089 replaces it with the endings.
- **Committing at the post:** this is where the choice is made for now. WP-082 or Act 4 may also offer it in dialogue, or hold it back until Act 3 ends.
- **Picture check (8 views):** a bare post did not say what it was, so the route's name now stands over it.
- **Testing:** test_eft_route_departure (new, 7/7; 18/18 under 3-way load, in the full QA) covers:
  - Keelung's posts; a route unknown, offered, "Not yet", chosen;
  - the other post silent; needs unmet; the fever at the gangway; leaving and the card; closing it;
  - Tamsui's post on the sand (none in free roam); the lab's.
- **Full QA (D-096, due):** import 0 errors; project check (599 scripts, 291 scenes, 363 resources); 16 scenes with 0 errors; 145/145 tests on the first run.
- **WP-088 is complete.** Next: WP-082, Keelung's final missions (Act 3's end), which also sources the routes' needs.

### D-144 The escape route system, stage 1 (WP-088)
- **Status:** ACCEPTED (checkpoint 0131) · **Date:** 2026-12-16
- **Detailed into two stages:**
  1. The system, the five routes and the journal's Routes page (this checkpoint).
  2. The departure points in the world: Keelung's berth and the *Orient Star*'s quay, Tamsui's *Golden Harvest*, the Nangang lab. Committing and leaving happen there, with the departure checks live and an interim end until WP-089. Songshan comes later; there is no region for it yet.
- **The pieces:**
  - **`RouteDefinition`** (`game/routes/`, numbered in the bible's order): title, where from, region, faction, the flags that make it known, seats, what makes it hard, and its needs.
  - **`RouteRequirement`:** a flag (or one of several, `a|b`), items (count; consumed or not), standing with a faction, no fever, or the hour (`from-to`, wrapping past midnight). The last two are marked `at_departure`: checked when leaving, not part of "ready".
  - **The `Routes` autoload:**
    - known (any known flag), each need's state, ready;
    - `commit` (once, to a known route; final, as the bible's Act 4 says);
    - `depart` (the chosen route, every need met; consumed items taken; WP-089 reads `departed`);
    - signals; hints when a route becomes known and when ready (checked every second);
    - a save "routes" at priority 25 (an old save does not repeat the hints for routes already known); a new-game reset.
- **The five routes in the game's terms** (needs that later packages provide are flags they will set):

  | Route | Known when | Needs |
  |---|---|---|
  | The evacuation ship (Keelung, the Port Authority) | `a3_authority_done` | friendly standing with the Port Authority; boarding papers (`a4_ship_papers`); at the gangway, no fever (a suppressant) or Colonel Ho's trust |
  | The freighter *Orient Star* (Keelung, the Harbour Crew) | `a3_fei_met` | Boss Fei's price paid (`a4_fei_paid`); a way through the port at night (`a4_port_night_way`) |
  | The fishing boat *Golden Harvest* (Tamsui) | `a3_route_boat` | Chen joined; diesel (consumed); the fuel pump (`fuel_pump`, new, consumed); at the departure, high tide (04:00–07:00) |
  | The light aircraft (Songshan; four seats) | `a3_amy_met` | Amy Lo; aviation fuel ×2 (`avgas_drum`, new, consumed); the plane repaired (`a4_plane_repaired`); the runway cleared and held (`a4_runway_cleared`) |
  | Stay for the cure (the Nangang lab) | `a2_lab_done` | Dr. Lin alive and free (`a2_lin_protect` or `a2_lin_witness`); her research (`lin_research`, new); the bioreactor powered (`a4_bioreactor_power`) |

- **New quest items, not yet placed** (WP-082 places them): the fuel pump, aviation fuel and Dr. Lin's research, each with an icon.
- **The journal's Routes page** (`RoutesPanel`): J now cycles Standing, Routes, closed.
  - The page lists the routes known in three columns: name and state (Ready, Chosen, Taken), where from (and seats), and each need, met or not (departure checks marked).
  - What makes a route hard is shown only for the route chosen.
  - The mission panel steps aside while it is open.
- **Picture check (4 views):** with five routes the page ran into the stats bars and the mission panel. It became three columns, the mission panel set aside, complications only for the chosen route.
- **Testing:** test_eft_routes (new, 8/8; 18/18 under 3-way load) covers:
  - the routes and items; known from the story with a hint; the boat readied; the hours;
  - the ship's standing, papers and the gangway check; Ho's trust; Dr. Lin's either-flag;
  - commit and depart; save, old save, new game; the journal's pages.

  Related tests pass with no script errors.

### D-143 Keelung's factions, stage 2: the Harbour Crew and Victor Tsai (WP-081)
- **Status:** ACCEPTED (checkpoint 0130) · **Date:** 2026-12-15
- **Mission a3_crew, "The Orient Star":** begun with "The Check" once the road is done; one loop in `Act3Keelung` runs both.
  1. Find Boss Fei.
  2. Look over the *Orient Star* at her quay.
  3. Victor's men: put them down or get clear.

  Done: +5 with the Harbour Crew, flag `a3_crew_done`.
- **Boss Fei** stands outside the Crew's office: a crane operator turned smuggler (a survivor in work clothes).
  - Within 10 m he says a3_keelung.03 ("You want the Orient Star? Everybody wants the Orient Star. Fuel, medicine, gold. Or those little doses I hear about.") and .04 ("I don't care who you are. I care what you pay.").
  - Flag `a3_fei_met`; the Crew's guards stand down.
- **The Harbour Crew's guards:** five, in orange work gear (`crew_guard_senses.tres`), faction `harbour_crew`, pass flag `a3_fei_met`.
  - **Posts:** one by the office, a patrol up the aisle, one at the cranes, one on the quay, a patrol up the east lane.
  - **Territory** (`CREW_SIDE`): the stacks and the quay south of the office (x 60..150, z −420..−62). The way in from the broken fence to Fei is open.
  - A stranger who goes deeper before Fei has had his say is shot (neutral: inside their territory, D-141).
- **Victor Tsai** waits by the *Orient Star*'s hull, in a dark suit, voiced as `victor_room`, with three Penglai guards.
  - **His men hold fire** (`PenglaiGuard.hold_fire`, new) whatever Penglai's standing, until the director lets go or the player provokes them.
  - **Before Fei:** coming near Victor brings nothing; his men only watch.
  - **After Fei, within 14 m:**
    - a3_keelung.05 ("Mr. Su. At last. You've been very hard to find.") and .06 (the cabin, papers, a hot meal: "All I need is a little of your blood.");
    - Zhen's .07 ("You killed this city.");
    - .08 ("I tried to save it. The city didn't cooperate.").
  - Then Victor walks up the gangway, the Crew raises it behind him, and his men are let loose.
  - **Ending the fight:** put them down (they stay dead) or get 60 m clear.
  - The Crew lit the quay for their buyer.
- **Loads:**
  - A load after Victor went aboard ends the scene: his men have gone with him.
  - The first version brought them back hunting, but the player loads at the arrival, 600 m away, and "escaped" at once. Measuring the escape only in the session that saw him is the fair rule.
  - A load after the mission: Fei and his guards, nothing said.
- **Left out:**
  - The Crew's back way into the port goes with the routes (WP-088), as a route requirement.
  - Boss Fei's raised price and Act 3's end belong to WP-082 (a3_lastship); trading with the Crew goes to WP-082 and WP-088.
- **Fix (pre-existing in the guard, found by this load test):** a guard checking its perception target during a scene change read a freed player, a script error in 4 of 18 runs; now guarded with `is_instance_valid`.
- **Picture check (9 views, 14:00 and 21:00):**
  - One camera stood in the tyres: moved.
  - Cameras inside Victor's range started his scene: kept 15 m out.
  - One of his men stood between him and the camera: moved aside.
  - His quay was dark at night: a light.
- **Testing:** test_eft_act3_crew (new, 10/10; 18/18 under 3-way load) covers:
  - the people; the way in; a stranger on the quay; Fei and the stand-down;
  - Victor before and after Fei; his men put down, and getting clear;
  - a load mid-scene and one after the mission; the voiced lines.

  test_eft_act3_authority passes 18/18 under load again. Related tests pass with no script errors.
- **WP-081 is complete.** Next: WP-088, the escape route system (WP-082, Keelung's final missions, depends on it).

### D-142 Keelung's factions, stage 1: the Port Authority (WP-081)
- **Status:** ACCEPTED (checkpoint 0129) · **Date:** 2026-12-15
- **Detailed into two stages:**
  1. **The Port Authority** (this checkpoint).
  2. **The Harbour Crew and Victor Tsai:** Boss Fei at the Crew's office (a3_keelung.03–04), the Crew's guards in the container terminal (faction `harbour_crew`), Victor at the *Orient Star* (a3_keelung.05–08, with Penglai's men), the Crew's back way into the port.

  Act 3's end (a3_lastship) remains WP-082's.
- **The people (story mode, once the road is done):**
  - **Colonel Ho** stands at a desk by the gate, outside the wall, with a thermal camera and a work lamp: coast-guard navy, not interactable (the desk is).
  - **Six Port Authority guards** are inside the wall: the guard's body (WP-144) in khaki (`port_guard_senses.tres`), faction `port_authority`, territory the Authority's side (`AUTHORITY_SIDE`: x −190..−60, z −420..−16), pass flag `a3_ho_pass`.
    - Two face each other across the gateway; one patrols the yard; one each holds the terminal's quay doors, the berth and the fort.
    - A dead one stays dead (flag `penglai_dead_<save id>`).
- **Mission a3_authority, "The Check":**
  1. **The gate:** within 14 m of Ho, he says a3_keelung.01 ("Halt. Port Authority. Everyone goes through the check. The infected do not board. No exceptions.").
  2. **The check, at his desk:** it passes when Zhen's infection is clear or held down by a suppressant (the bible's "a dose taken just before"), or when the Authority trusts him (TRUSTED).
     - Passed: a3_keelung.02 ("Places on the ship are limited…"), flag `a3_ho_pass`.
     - Refused: Ho's word as a hint, with the way round it (a suppressant before the check).
  3. **The berth:** the evacuation ship rides high, gangway up; a hint points east to Boss Fei and the *Orient Star*.

  Done: +10 with the Port Authority, flag `a3_authority_done`.
- **How the guards behave** (standing, D-141): the Authority starts neutral.
  - **Without the check:** its guards fight whoever comes inside the wall, and nobody outside it.
  - **With the pass:** they let Zhen be (`PenglaiGuard.pass_flag`). Any already after him stand down (`stand_down()`).
  - **The pass is lost** if he provokes them, or if hurting and killing them (−10, −15) turns the Authority hostile.
- **Guards' radio:** calls and "man down" go only to guards of the same faction, so Penglai's and the Authority's guards no longer call each other.
- **Placeholder barks:** the Authority's guards use Penglai's barks for now. Their own need the voice tools (WP-142's pipeline).
- **Fix (WP-055, found by this full QA):** `Factions` compared every flag change with `true`. A flag holding a number (the hospital's clock) made that a script error in test_eft_act2_hospital and _late.
  - At 0128 the hospital test had reported PASS on its checks with the error in its log.
  - Non-boolean flags are now ignored, and test_eft_factions checks it.
- **Picture check (8 views, 14:00 and 21:00):**
  - Ho wore a survivor's clothes: now coast-guard navy.
  - He was dark at night: a work lamp over the desk.
  - One camera was placed over the water: moved.
- **Testing:**
  - test_eft_act3_authority (new, 10/10; 18/18 under 3-way load) covers the people and the mission, the warning, the guards outside and inside the wall, the check refused and passed, the stand-down, the berth and the standing, a guard hurt and killed, a load, and the voiced lines.
  - The gate's guards first faced the wall and never saw who came through: now they face across the way.
  - **Full QA (D-096, due):** import 0 errors; project check (587 scripts, 287 scenes, 353 resources); 16 scenes with 0 errors; tests 140/142 on the first run (the two hospital tests, the fix above). After the fix both pass with no script error; test_eft_act2_hospital and test_eft_factions pass 18/18 under 3-way load.

### D-141 Factions and reputation (WP-055)
- **Status:** ACCEPTED (checkpoint 0128) · **Date:** 2026-12-15
- **Why now:** WP-081 (Keelung's factions at the port) depends on WP-055, still an outline. Before this there was no faction code. Penglai's guards were the only armed humans, with a territory rule and "provoked"; the Temple Watch's trader and missions knew nothing of standing.
- **The factions** (`FactionDefinition` in `res://game/factions/`; the bible's section 6):

  | Faction | Leader | Starts | Limits | Known from |
  |---|---|---|---|---|
  | The Temple Watch | Master Wang | −15, wary ("suspicious of outsiders") | −100..100 | `a3_temple` |
  | Penglai Security | Commander Ko | −80, hostile | −100..−50: always hostile ("offers nothing") | `t101_power` |
  | The Keelung Port Authority | Colonel Ho | 0, neutral | −100..100 | `a3_road` |
  | The Harbour Crew | Boss Fei | 0, neutral | −100..100 | `a3_road` |

- **Standing and tiers:** −100 to 100. Hostile ≤ −50, wary −49..−10, neutral −9..24, friendly 25..59, trusted ≥ 60. The `Factions` autoload keeps the standings and emits `standing_changed` and `tier_changed`. Each change shows as a hint ("The Temple Watch: standing up – now Friendly (Incense at the Gate)").
- **What moves it:**
  - **Missions:** `MissionDefinition.reward_standing`. The Temple Watch's three missions give +20 (`a3_temple`), +5 (`a3_trade`) and +25 (`a3_fireworks`): friendly after the fireworks, trusted with more.
  - **Choices:** `FactionDefinition.flag_changes`, applied once per flag. Dr. Lin as a witness (`a2_lin_witness`) gives the Port Authority +15, since the coast guard gets its witness. Giving her up (`a2_lin_given`) gives Penglai +30, to its cap at −50, still hostile. Protecting her (`a2_lin_protect`) gives Penglai −10.
  - **Dialogue:** `DialogueAction.CHANGE_STANDING`.
  - **Trades:** +1 each with the faction's trader (`TraderDefinition.faction`). Trading alone never lifts standing past 24; friendly takes missions and choices.
  - **Violence:** the player's first hit on a faction's guard costs `attack_penalty` (−10), a kill `kill_penalty` (−15). Penglai's are 0: it cannot fall further in any way that matters, and its fights would flood the hints.
- **What it changes:**
  - **Guards** (`PenglaiGuard.faction`, the same body for WP-081's factions): hostile, as before (inside their territory if they have one, else anywhere); wary or neutral, only inside their territory; friendly or trusted, only once provoked. Penglai never leaves hostile, so its guards behave exactly as before.
  - **Missions:** `MissionDefinition.required_standing` blocks a start ("needs standing 25 with The Keelung Port Authority").
  - **Traders:** a hostile faction's trader refuses ("The Temple Watch will not trade with you.").
  - **Dialogue:** `DialogueCondition.STANDING`, by tier name or number.
- **Save:** a provider "factions" at priority 20, after the missions, holding the standings, the flags applied and the factions touched.
  - A save from before WP-055 starts from the defaults and catches up quietly from the flags it holds and its completed missions' rewards.
  - Flags restored by a load emit nothing, so nothing applies twice. A new game resets everything.
- **The Standing screen** (`StandingPanel`, on the player): the "journal" action (J), bound until now to nothing, opens and closes it (Esc closes it too); it does not pause the game.
  - It shows two columns at the top centre with each faction met: name, a bar from −100 to 100 with the tier and number, the leader, and what they want and offer.
  - There is no gamepad route yet (KI-037 now covers it too).
- **Left for later:** the Port Authority's and the Harbour Crew's people and missions (WP-081), prices by standing (WP-056), endings by standing (WP-089), companions' trust (WP-054).
- **Picture check (4 views):** the screen covered the location banner and the hints, so it moved to the top centre. With four factions it then ran over the stats bars and the mission panel, so it became two narrower columns with the tier beside the bar.
- **Testing:** test_eft_factions (new, 11/11; 18/18 under 3-way load) covers:
  - the factions and tiers; changes, clamps and caps; a choice;
  - missions (blocked, then rewarded); dialogue; trading;
  - guards by tier with the player in plain sight; a hit and a kill;
  - a save round trip, an old save's catch-up and the new-game reset; the Standing screen.

### D-140 Keelung, stage 3: the hillside town (WP-080)
- **Status:** ACCEPTED (checkpoint 0127) · **Date:** 2026-12-14
- **Rensan Road opens:** stage 1's barricade (and its "CLOSED" sign) is gone. In its place is the market's arch, a red frame with the lit sign "基隆廟口 · MIAOKOU NIGHT MARKET". The three blocks of the town east of the alley became Miaokou.
- **Miaokou's night market (廟口夜市)** on Rensan Road (仁三路, `MARKET`, x 56–74, z 12–80):
  - **The stalls:** a double row down the street's middle, four groups of four carts a side with crossings between (32 carts). Each has a counter, a canopy, pots, stools and a bulb. Each hangs a yellow lantern with its number and its dish (鼎邊趖, 天婦羅, 泡泡冰…), as Miaokou's stalls do.
  - **The shophouses** either side, one to four storeys over their arcades (亭仔腳), 6 m fronts, shutters down. Five shops are open, each 8 m deep with a counter, shelves, a lamp, a container and a lit sign: a herbal pharmacy, a dingbiancuo kitchen, a tea shop, a corner shop and a tempura shop.
  - **The lane west** (`LANE_W`) to the alley (`ALLEY`) behind: crates and a string of lanterns.
- **Aisi Road (愛四路)** across the market's south end, with its lamps.
- **Dianji Temple (奠濟宮)** at the market's head across Aisi Road, open to the north:
  - the forecourt with the censer and stone lions; the porch's red pillars; three doorways (the middle one 8 m wide);
  - the hall (`TEMPLE`, 7 m): the god seated in his red niche on the altar, the offering table with candles and fruit, cushions, red lanterns;
  - the orange roof to an east–west ridge, its swallowtail ends, the pearl.
- **The stair streets:**
  - Two-storey shophouses line Aisi Road's south side (`SOUTH_BLOCKS`), with two lanes between them (`STAIR_LANES`) to the first flight.
  - Three terraces climb on retaining walls (`T1`–`T3`: y 4, 8, 12), joined by six flights of 0.2 m steps (`STAIRS`). The flights zigzag, with parapets beside those between houses.
  - Houses line the terraces' backs in 8 m plots: plaster and tile 平房 with water tanks, tin shacks, gardens. Two are entered, each with a container: the house on the steps (T1) and a hillside kitchen (T2).
  - See-through railings run along the terraces' edges (and on T1 behind the temple).
- **The lookout** (`LOOKOUT`) on T3: a green-roofed pavilion (涼亭), benches, a coin telescope and a drinks cooler, over the town and the harbour.
- **The hill:** it closes the terraces at both ends and behind T3 (26 m, wooded), with far hills beyond.
- **Zhongzheng Park's white Guanyin (中正公園):** stands on the brow of the sign's hill over the KEELUNG letters, seen from the harbour head and the lookout.
- **Counts now:** 26 containers (10 new), 19 infected zones (7 new: the market, the lane, Aisi Road, the temple, and one on each terrace at its level), 24 signs (8 new; the arch's replaced the closed one), 14 points of interest (4 new). The navigation bake grows to z 186 (722 × 612 m).
- **Technical:**
  - **The detail range is now 560 m** (was 400). The detail layer now spans about 720 × 600 m, and its limiter measures from each surface's middle (D-136). At 400 m the town's details would have vanished from parts of the port and the lookout.
  - **Lit signs:** a sign in the sign file can carry `"lit": true` (an emissive board). It is used for the arch, the temple and the market's shops. North-facing boards stood in shadow, and the arch's was unreadable.
  - **Doorways for the navigation:** the open houses' doorways are 1.8 × 2.6 m. At 1.4 × 2.0 m the bake (agent 0.4 m radius, 1.8 m tall: 2.0 m in 0.25 m voxels) left them closed, and the houses unreachable.
  - The bus shelter moved east, clear of the alley's mouth.
- **Picture check (16 views, 14:00 and 21:00):**
  - The arch's sign was dark on a shaded board: lit.
  - The corner façades read as office blocks: a shophouse front every 6 m.
  - The temple's roof was too flat to be seen from the forecourt: steeper (5 m over 11 m), and the censer is now bronze.
  - The market's carts got bulbs.
  - The terraces' bright concrete lanes became paving.
  - The lookout's railings hid the town: see-through.
  - The Guanyin was set back behind the hill's 60 m face: moved to its brow.
  - The court's side walls were blank: windows.
- **Testing:** test_eft_keelung_town (new, 6/6; 18/18 under 3-way load) checks the town is built, its ways open, its floors solid, its edges closed, and the navigation mesh reaching every part. test_eft_keelung (the barricade's check removed) and test_eft_keelung_port are updated for the counts, and their font checks skip line breaks.
- **WP-080 is complete.** Next: WP-081, the factions at the port, which depends on WP-055 (factions and reputation, an outline).

### D-139 Keelung, stage 2: the port (WP-080)
- **Status:** ACCEPTED (checkpoint 0126) · **Date:** 2026-12-14
- **What opens:** the wall and the fence of stage 1 had nothing behind them. Both now open onto the port, built empty of people: Colonel Ho, Boss Fei and Victor, and the guards and crew, are WP-081's (`a3_keelung`).
  - **The Port Authority's gate stands open:** the leaves swung in, posts and a beam over it, the sign "港務警備 · 檢查站" on the beam. Nobody holds it yet; closing it and its checkpoint (D-138's floodlit fortress) come with the Authority's people.
  - **The Harbour Crew's fence is broken open:** a 12 m length (x 98–110) lies flat; the rest is chain-link, see-through.
- **The Port Authority's side** (west quay, x east, z south):
  - **The yard** inside the gate: a sandbag chicane, field tents, crates, an army truck, a radio mast.
  - **The West Passenger Terminal** (80 × 80 m, `TERMINAL`): a hall 7 m high under its upper storey, entered from the quay (east) and from the yard (south). Inside: rows of seats, the ticket counter, the coast guard's processing desks by the east doors, twelve ceiling lights.
  - **The evacuation ship's boarding area** (`BERTH`, on the quay): yellow lines, a pen of queue rails, the gangway's landing; floodlights; the ship (a grey coast guard transport, "海巡 COAST GUARD") moored with its gangway raised against the hull, portholes lit.
  - **The old fort** at the harbour mouth (白米甕砲台): an 8 m stone terrace (`FORT_TERRACE`) up a ramp from the quay, old paving with grass in it, a parapet, three gun pits with cannon, the stone barracks (shut), and the coast guard's searchlight over the water.
- **The Harbour Crew's side** (east quay):
  - **The container terminal:** 240 stacks in two groups of blocks (one to four high) with aisles between; three quay cranes along the water (Boss Fei ran one); a straddle carrier; the Crew's portacabin office.
  - **The *Orient Star*** ("ORIENT STAR · 東方之星", "PANAMA") moored, its gangway raised.
- **The edges:** cliffs either side of the port; railings along the quays' edges and across the harbour mouth.
- **Counts now:** 16 containers (8 new: the ticket office, a coast guard locker, the yard's crates, a bag left in the queue, the fort's store, the Crew's locker and tool cabinet, parcels from a burst container), 12 infected zones (6 new; the fort's at its terrace's level, a sixth field), 15 signs (6 new), 10 points of interest (6 new). The navigation bake grows to 722 × 476 m.
- **Fonts:** the ships' names are outside the sign file, so `make_signage_font.py` adds their characters.
- **Picture check (14 views, 14:00 and 21:00):**
  - The containers were flat colours and read as blocks: corrugated steel, tinted.
  - The Crew's fence was a solid black sheet: chain-link.
  - The terminal's hall was dark past its east doors: twelve lights in a grid.
  - The fort's terrace was a bright green slab: old paving, with patches of grass.
  - At night the berth and the ship were black: floodlights over the berth, the portholes and deck lights lit, the searchlight on.
- **Testing:** test_eft_keelung_port (new, 6/6; 18/18 under 3-way load) checks the port is built, its ways open, its floors and the hall's ceiling solid, its edges closed, and the navigation mesh reaching every part. test_eft_keelung (stage 1) is updated for the open gate and the new counts. Full QA (D-096, due): import 0 errors, project check (578 scripts, 283 scenes, 347 resources), 16 scenes with 0 errors, 139/139 tests on the first run.

### D-138 Keelung, detailed; stage 1: the road and the harbour head (WP-080)
- **Status:** ACCEPTED (checkpoint 0125) · **Date:** 2026-12-14
- **WP-080 detailed** (an EPIC outline), in three stages:
  1. the road and the harbour head;
  2. the port: the Port Authority's terminal, its ship's berth and the fort; the Harbour Crew's container terminal and the *Orient Star*;
  3. the hillside town: the Miaokou night-market lanes by the temple, the stair streets.
  - The road beat (`a3_road`) comes here from WP-079 (D-135).
  - The people at the port (Colonel Ho, Boss Fei, Victor; `a3_keelung`) are WP-081's; Act 3's end (`a3_lastship`) is WP-082's.
- **Taipei's exit east opens with Act 3** (`a2_done`; it was `a3_done`, D-128). The bible's Act 3 reaches Keelung (beats 4-5), and "from Act 3 the player can travel freely between the three regions". It needs a vehicle (0.75 h by car; risk 0.5), arrives at `FreewayWest`, and the way back arrives at Taipei's new `EastFreeway`.
- **Stage 1, `KeelungRegion`** (`game/world/regions/keelung/`; threat 1.4, loot ×1.15), x east, z south:
  - **Freeway 3's last kilometre:** six lanes between sound barriers, a median with lamps; 23 abandoned cars, a bus, a jackknifed truck; the gantry "基隆 隧道 1 公里".
  - **The tunnel (基隆隧道)** through a 45 m hill: 140 m, tiled, every other lamp dead, cars left in it, crawlers.
  - **The harbour head:** the road from the tunnel to the KEELUNG sign's hill; the Ocean Plaza at the water's end; Keelung Station south of the road; the town's blocks.
  - **Across the water:**
    - the Port Authority's wall of containers along the west quay, with a shut gate ("港務警備 · 檢查站"), sandbags and seven floodlight masts: lit like a fortress, at night most of all;
    - the terminal behind it;
    - the Harbour Crew's chain-link fence on the east quay, with container stacks;
    - the evacuation ship and a freighter at the quays;
    - the hills round the harbour.
  - **KEELUNG** in white letters on its hill. Rensan Road into Miaokou is barricaded until stage 3.
  - **Counts:** 8 containers, 6 infected zones, 9 signs, 4 points of interest.
  - **The car Zhen came in** stands at the arrival, the stand-in for WP-065 (as Tamsui's truck, D-136).
- **The road's story** (`Act3Keelung`, story mode, from the end of Act 2): mission `a3_road`, "The Road to Keelung".
  - A few seconds onto the freeway: Zhen's `a3_road.01` ("Every car in Taipei tried to leave on the same day.").
  - Out of the tunnel's east mouth (area `a3_tunnel_east`): `a3_road.03` ("Keelung. Lit up like a fortress."), and a hint naming the Authority and the Crew.
  - At the plaza (`a3_harbour`): done, `a3_road_done` and `a3_keelung_reached`.
  - Amy's `a3_road.02` waits for companions travelling with Zhen (WP-054).
- **A fix found on the way:** Taipei's `WestXinyiRd` marker (the arrival back from New Taipei) faced out of the city, the row-order slip of D-136. It now faces east, and test_eft_travel checks it.
- **Found by the load test:** the road's director, after waiting, touched `get_tree()` when a load had already removed it (3 runs in 18 with script errors). It now returns once out of the tree, and so does `Act3Tamsui`.
- **Picture check (12 views, 15:00 and 20:30):**
  - The KEELUNG sign's G was lost at a distance, then hidden behind the town: bigger letters, raised and moved over the quays.
  - The wall was dim at night: stronger floodlights and a wash of light.

### D-137 Act 3's missions, stage 3: Captain Chen and the Golden Harvest (WP-079)
- **Status:** ACCEPTED (checkpoint 0124) · **Date:** 2026-12-14
- **Tamsui's own director, `Act3Tamsui`** (`game/story/act3_tamsui.gd`):
  - `TamsuiRegion` adds it in story mode, as `NewTaipeiLanding` adds `Act3Director`. It runs from the flags, so a load resumes; tests turn `auto_run` off.
  - From the end of Act 2, Captain Chen works on the sand by the *Golden Harvest*'s bow, facing the hull, with his red toolbox beside him.
- **Mission `a3_tamsui`, "The Golden Harvest":**
  1. **Meeting him** (marker on Chen): with Zhen within 5 m and no infected within 10 m, Chen says `a3_tamsui.01` (the wrench), `.02` (thirty years at sea), `.03` (his crew turned: the beach's infected) and `.04` (diesel and a fuel pump; "anywhere the sea goes. Japan, even."). Flag `a3_chen_met`.
  2. **The diesel** (marker on the toolbox): "Give Captain Chen the diesel" takes a jerry can (`diesel_can`, from the Zhonghe depot's pump, which refills). Before the meeting, or without a can, it only says so. Flag `a3_chen_diesel`; Chen sings (`.05`).
  - **Rewards:** `a3_tamsui_done`; `a3_chen_joined`; `a3_route_boat`.
- **"He joins"** means he is on Zhen's side. He stays by his boat; companions who follow Zhen across regions are WP-054's.
- **The fishing-boat route opens** (`a3_route_boat`). The bible lists its needs: Chen on side and diesel (both met now), the engine part (the fuel pump) and a high tide. WP-088 tracks the rest. The fuel pump stays missing, as `a3_lastship.03` ("One more part. The fuel pump.") says at Act 3's end (WP-082).
- **The plank:** the south bulwark has a 1.4 m gap amidships, and a plank runs straight down from it to the sand (1.8 m up at 26°, low edge boards). The deck can be boarded, in free roam too.
- **Picture check:**
  - Chen first wore the young, blue-haired survivor model; he is now the capped, weathered one, blue-grey, a figure no one else in Act 3 uses.
  - The plank's first side panels, 0.9 m tall, made it look like a chute: now low edge boards.
- **WP-079 is complete.** Next: WP-080, Keelung, which takes the road there (`a3_road`, D-135).

### D-136 Act 3's missions, stage 2: Tamsui (WP-079)
- **Status:** ACCEPTED (checkpoint 0123) · **Date:** 2026-12-13
- **A region of its own** (`tamsui`, `game/world/regions/tamsui/`, WP-062's pattern):
  - `region.tres`: threat 1.3, loot ×1.1, one connector (`TamsuiStation`), its neighbour New Taipei;
  - `tamsui_region.tscn`, a `WorldRoot` with lighting, population, the player;
  - `TamsuiRegion` builds it all under one navigation bake: 528 × 210 m, with the sand and the ferry pier.
- **The layout** (x east, z south; the river south of z 58, the sea west of x −235):
  - **Zhongzheng Road and the old street:** 61 arcaded shophouses (亭仔腳) either side, two to four storeys over a 2.5 m arcade, lanes between.
    - Six are open shops with their containers: the pharmacy, the a-gei, the iron eggs, the fish balls, the convenience store with its drinks fridge, and the cake shop.
    - The rest are shuttered. Plain blocks of the town stand behind.
  - **The riverside promenade:** banyans, benches, lamps, kiosks, the ferry pier with the ferry tied up; bus bays at its east end.
  - **MRT Tamsui Station:** a cream hall under a red-tiled roof, arched along its front; the plaza with planters, a bus shelter and a kiosk.
  - **Fort San Domingo (紅毛城):** a red, crenellated fort on a 6 m terrace, up a ramped lane from the old street; a gift-shop kiosk.
  - **Fisherman's Wharf (漁人碼頭):** the harbour basin at the sea's level, with boats in it; Lover's Bridge (情人橋) across it, a white pylon and its stays; the wharf hall with a ship chandler and a tackle shop; a car park.
  - **The beach:** sand sloping 1.94 m into the sea, driftwood, a breakwater of tetrapods.
    - The *Golden Harvest* (金滿漁號, Keelung-registered) lies beached on it, bow to the land, listing: blue hull, white wheelhouse, a mast, squid lamps, nets.
    - Its deck is solid, and it has its own node, for stage 3.
  - **Across the river:** the far shore and Guanyin Mountain (觀音山, 616 m, 3 km off).
  - **Counts:** 14 containers, 8 infected zones (the fort's on the terrace, the beach's on the sand), 18 signs, 6 points of interest.
- **The road there and back** (D-128's exits):
  - New Taipei: `exit_tamsui` at Zhulin Road's north end (z 57–69, short of the jam), "往 淡水 To Tamsui".
  - Tamsui: `ExitToYonghe` on the road east past the station.
  - Both need a vehicle: an hour by car, 0.35 risk. On foot, Zhen is refused.
  - Arrivals: `TamsuiStation` in Tamsui (facing into town); `ZhulinRoadNorth` in New Taipei, by the temple lane (facing down Zhulin Road).
- **The truck goes with Zhen (a stand-in):** vehicles do not cross regions yet (WP-065). Without one, Tamsui's road back, which needs a vehicle, would strand him.
  - So a box truck stands at Tamsui's arrival (`TamsuiRegion.truck`) as the one he came in. New Taipei's stays where he left it, at the exit.
  - Each is saved with its region. WP-065 replaces this with one vehicle that travels.
- **Picture check:**
  - Nothing in the detail layer showed (no asphalt, trees, windows or water). Its visibility limiter measures from the middle of its bounds, and Guanyin Mountain and the open sea pulled that middle hundreds of metres away. The water and the far landscape now have their own layer (`far`), not range-limited.
  - Guanyin Mountain first stood 760 m off as a pale pyramid; it is now 3 km off, 616 m high.
  - The station first came out dark stone; it is now cream plaster.
- **A fix found on the way:** in scene files the basis is written row by row. New Taipei's arrival from Taipei (`FuheBridgeEnd`) faced east, toward the bridge, though its hint says "The bridge back to Taipei is behind you". It now faces west into Yonghe, and test_eft_travel checks it.
- **Fonts:** the Golden Harvest's name boards are outside the sign files, so `make_signage_font.py` adds their characters.
- **Testing:** test_eft_tamsui 16/16 (18/18 under 3-way load). The full QA found its navigation check running before the server had synced the new mesh; it now waits for a path.

### D-135 Act 3's missions, detailed; stage 1: the shopping list (WP-079)
- **Status:** ACCEPTED (checkpoint 0122) · **Date:** 2026-12-13
- **WP-079 detailed** (it was an outline: "vehicle-related missions and complex encounters"). It covers Act 3's beats 2 and 3 (bible section 7), in three stages:
  1. **The shopping list** in the Zhonghe industrial park: fuel, engine parts, a truck that starts (the park's story points, D-130).
  2. **Tamsui**, a region of its own. Tamsui is 20 km north of Yonghe, too far to be a site in this scene. The truck takes Zhen there, through a new exit at Zhulin Road's north end that needs a vehicle (D-128's rules).
  3. **Captain Chen** and the beached *Golden Harvest* (`a3_tamsui.01-05`): diesel; he joins; the fishing-boat route opens.
- **Moved out:**
  - The road to Keelung (`a3_road`) goes to WP-080. Taipei's exit east already waits for Keelung's region (D-128), and the expressway, the jam and the tunnel are that region's arrival.
  - Maya's `a3_industrial.02` waits for a companion who travels with Zhen (WP-054).
  - The fuel pump that Chen also needs stays missing at Act 3's end (`a3_lastship.03`, "One more part"): it is Act 4's (WP-088).
- **Stage 1, mission `a3_industrial`, "The Shopping List":**
  - It starts once the fireworks night is over (`a3_fireworks_done`), with a hint from Master Wang.
  - It runs alongside `Act3Director`'s main beats (its own `ind_stage`), and its objectives can be done in any order.
  - **The park** (area `a3_park` at the gantry): Zhen's `a3_industrial.01` ("Fuel, engine parts, a truck that starts.").
  - **Diesel:** the depot's hand pump fills a jerry can (`diesel_can`, 9.5 kg). It gives one at a time, as often as wanted: Chen wants diesel too.
  - **The engine parts** (`truck_parts`) lie on Ta-Fa Auto Repair's floor.
  - **The battery:**
    - A red crate sits on the top beam of warehouse A's rack, in the first bay of the east run of the z 46 row, which is kept clear of boxes.
    - The forklift's keys (`forklift_keys`) are on the office desk. Picking them up plays Zhen's `a3_industrial.03` ("Somebody left in a hurry.").
    - With the keys, "Use the forklift" brings the crate down to the aisle floor. The forklift is not driven: the crate comes down in a short animation.
    - The battery (`truck_battery`, 8.5 kg) lies in front of the crate.
  - **The truck:**
    - The yard's box truck (`ZhongheIndustrial.truck`, nose north to the yard's gate) is locked in story mode from the start of Act 3: "Look at the truck".
    - Looking at it fits whatever parts Zhen carries (flags `a3_truck_diesel`, `a3_truck_parts`, `a3_truck_battery`) and says what is still missing.
    - With all three it runs (`a3_truck_ready`, "Drive"). Getting in completes the mission (`a3_truck_started`, then `a3_industrial_done`).
- **DrivableCar:**
  - **Body layouts** (`BODIES`): `sedan` (unchanged) and `delivery`, the Kenney delivery van as a box truck, 2600 kg. Each layout holds its model and size, colliders, wheel positions, the driver's eye, exits, dashboard, mass and suspension.
  - The truck's suspension is stiffer (100 against 40), so it rides at the sedan's height. On the sedan's springs it sat 10 cm low.
  - **`lock(text, action)` / `unlock()`:** a locked car shows the prompt and runs the action instead of letting the player in.
  - In free roam the truck simply drives.
- **Lights:** the warehouse office's tube light and the garage bays' work lights (the keys and the parts were lost in the dark).
- **Quest items** lie in the world once (`_spawn_once`): not if Zhen carries one, not if one lies there already.

### D-134 The Temple Watch, stage 3: the night of the fireworks and Amy Lo (WP-078)
- **Status:** ACCEPTED (checkpoint 0121) · **Date:** 2026-12-13
- **Mission `a3_fireworks`, "The Night of the Fireworks"** (four objectives, flags): starts once Zhen is in (`a3_temple_in`); reward flag `a3_fireworks_done`.
  1. **Dusk** (`a3_dusk`): the hives are lit after dark, from 18:00 to 05:00 (`Act3Director.is_dusk`). By day a hint points to the cot, whose "Sleep until evening" brings 18:00.
  2. **The hives** (`a3_hives_lit`; area `a3_hives`):
     - At dusk Wang walks out between the two hives (`YongheTown.RACKS`).
     - With Zhen there, and no infected close: `a3_temple.04`.
     - The Watch lights both hives. They fire south across the plaza toward the opera stage: two `BeehiveBlast` effects stand at the racks already built (new `at_rack`: no rack of their own is built).
     - Then `a3_temple.05` ("Stand close and you will feel it.").
     - **Beehive Blast is unlocked by the story here**, as Acts 1 and 2 unlock theirs (the question left at D-132). The syringe in Xinyi South's clinic stays where it is: an early find, and free roam's.
  3. **The raid** (`a3_night_held`; area `a3_gate_hold`):
     - The noise carried. `TempleRaid` (modelled on the night market's `MarketRaid`) sends three waves (4, 6, 8) from Zhulin Road north and south of the lane and from the crossroads with Yonghe Road.
     - They come through the paifang and down the temple lane to the gate, kept coming by a relayed alert just outside it.
     - `breach` counts raiders inside the walls; it is reported, not failed on.
     - A load mid-raid starts the raid again, with nothing said.
  4. **Amy Lo** (`a3_amy_met`; marker `a3_amy`): in the Watch's camp after the raid. With Zhen close: `a3_temple.07-10` (the light aircraft at Songshan; four seats). She stays in the camp, placed on a load too.
- **Spawn points within the despawn distance:** the first plan put one on Yonghe Road 110 m from the hives, where the raid starts. That is beyond the population manager's 100 m despawn distance, so its raider went straight back to the pool. All three are now 35-55 m from the gate and within 100 m of the hives.
- **Lights for the night** (`YongheTown`):
  - a bulb under the camp's tarp (the camp was pitch dark: Amy a silhouette);
  - a work lamp hung from the beam over the Watch's gate (the lane was unreadable at night).
- **Tests:** `test_eft_act3_temple` and `test_eft_trader` waited for the director to stop at `temple_in`; it now goes on to stage 3 (`dusk_wait` by day), so they wait for that.
- **WP-078 is complete.** Recruitment stays with WP-054. Next: WP-079, Act 3's missions.

### D-133 The Temple Watch, stage 2: the trading outpost (WP-078)
- **Status:** ACCEPTED (checkpoint 0120) · **Date:** 2026-12-13
- **The first trader in the game.** Items already carried a trade value (`EFTItemData.value`, NT$, "used by traders"); nothing used it.
- **TraderDefinition** (`game/systems/trade/trader_definition.gd`, a Resource): id, display name, a note shown in the menu, starting stock (item id -> count), and the rates:
  - `sell_markup` 1.25: the trader sells at 1.25 x value, rounded up;
  - `buy_rate` 0.6: it pays 0.6 x value, rounded down;
  - `wanted_rate` 1.0 for what it wants (`wanted_ids`, `wanted_categories`).
- **Trader** (`game/systems/trade/trader.gd`, RefCounted):
  - Prices, `tradeable()` (worth something; not a quest item unless tagged `trade`, as the incense is), `wants()`.
  - **Barter, no money.** A trade goes through when what Zhen gives is worth at least what he takes. There is no change: any surplus is a gift, and the menu says so.
  - **Refusals:** too little given ("Not enough: they want NT$n more."), more than Zhen has, more than the trader has.
  - **Stock is saved:** kept in the game's global state under `trade/<id>` (saved with the game); the definition's stock is the start. What the trader buys joins its stock and is sold back at its price.
  - Taken goods go to the pack one at a time; any that would go past the carry limit drop at Zhen's feet (`StoryKit.give`).
- **TraderMenu** (`game/ui/trade/trader_menu.gd`, a CanvasLayer built in code, as the sleep menu):
  - Their goods on the left, Zhen's on the right: name, price ("wanted" marked), count, and - / + per row.
  - Running totals, the reason a trade is refused, and Trade (off until the trade balances) and Close (or Escape).
  - Movement pauses and the mouse shows while it is open. The world behind is dimmed.
- **The Watch's quartermaster, Sister Hsu** (`game/systems/trade/traders/temple_watch.tres`):
  - A stall at the market lane's mouth in the plaza (`YongheTown.STALL`): a table under an orange tarp, the stores on it, rice sacks, a chalked price board, a bulb.
  - She is there once Zhen is inside the walls (`a3_temple_in`); "Trade with Sister Hsu" on the table opens the menu.
  - **Stock:** food, water, tea, tea eggs, incense, firecracker strings, a little medicine, rags, butane, kaoliang.
  - **Wants:** medicine (any), fuel cans, batteries and tape, at full value.
- **Mission `a3_trade`, "The Watch's Stores":** one objective, the first trade (flag `a3_first_trade`, marker on the stall); reward flag `a3_trade_done`. It starts with a hint when Sister Hsu appears.
- **Incense is tradeable:** `incense_sticks` keeps its quest category and gains the tag `trade`.
- **Picture check:**
  - the stall stood in the plaza wall's shadow: the tarp was a black slab and Hsu a silhouette (now a bulb and a warm light under the tarp);
  - the menu was see-through and the mission tracker showed through it (now an opaque panel over a dimmed world).
- **Testing:** test_eft_trader 15/15 (18/18 under 3-way load). The full QA found that test_eft_act3_temple (0119) left a save in the default slot "A" and so failed test_eft_death; that test now uses its own slot.

### D-132 The Temple Watch, stage 1: incense at the gate (WP-078)
- **Status:** ACCEPTED (checkpoint 0119) · **Date:** 2026-12-13
- **WP-078 in three stages:**
  1. The Watch's gate and sanctuary (0119, this decision).
  2. The trading outpost: a barter trader using the items' trade values (`EFTItemData.value`, "used by traders"; no trader exists yet).
  3. The night of the fireworks (Beehive Blast, `a3_temple.04-05`) and Amy Lo (`.07-.10`, the plane at Songshan).
- **Recruitment is left to WP-054.** The roadmap gives WP-078 the dependency WP-054 (survivor recruitment and safehouse roles), still an outline. The user was asked at 0118 and said "next", which took the offered default: build what needs no recruitment, and leave the Watch's recruitable survivors to WP-054.
- **Act3Director** (`game/story/act3_director.gd`):
  - added by `NewTaipeiLanding` in story mode;
  - waits for `a2_done`, then runs from the flags, so a load resumes where it was;
  - `auto_run` is off in the QA runner, as for Acts 1 and 2.
- **Mission `a3_temple`, "Incense at the Gate"** (`game/missions/act3/`), six objectives:
  1. Find whoever keeps the Fu'an Temple (a marker at the gate). A hint on arrival: smoke over the roofs, someone keeping a temple.
  2. At the gate, once no infected are within 10 m, Master Wang speaks through the bars: `a3_temple.01-03` ("Light some incense. Then we talk."). Flag `a3_wang_met`.
  3. Find incense: a bundle of three `incense_sticks` (new quest item, NT$40 each) on the floor of Fu-long Incense, under the shop's red altar lamp. Flag `a3_has_incense`.
  4. Light it at the Watch's altar for strangers, outside the gate (`YongheTown.ALTAR`).
     - Without incense: a hint.
     - With it: one stick taken (`StoryKit.take`, new); three glowing tips and a thread of smoke; flag `a3_incense`.
     - Wang says `.06` ("the gods are watching"); the gate slides open; flag `a3_gate_open`.
  5. Go in: the plaza. Wang walks in to the great censer.
  6. Rest on the cot the Watch keeps for Zhen (`a3_rested`). Reward flag `a3_temple_in`.
- **The gate:** a barred sliding gate across the 2.4 m gap in the Watch's barricade. It is solid to walk into, and Wang can be seen through its bars.
  - It exists only once Act 3 is running. Before it, and in free roam, the WP-077 ground is as it was.
  - It is not baked into the navigation: the gap stays in the mesh and the bars hold bodies back.
  - Open, it sits behind the north sandbags.
- **The Watch:** Master Wang (voice `master_wang`), two guards at the gate, four of the Watch in the compound (the camp, the furnace, the stage). All are story extras who cannot be hurt.
- **Sanctuary:** the cot is a `SafehouseBed` over the camp's east cot.
  - Rest saves the game; sleep works with no infected within 20 m (there is no door to bolt).
  - Death still returns Zhen to the Taipei safehouse (respawn across regions is WP-065's).
- **Picture check:**
  - a solid sheet would have hidden Wang behind the gate (now bars);
  - the bundle was a dark box on a dark floor (the shop's altar lamp now lights it);
  - the smoke was too thick (thinned).

### D-230 The studio review and the owner's answers
- **Status:** ACCEPTED (checkpoint 0211) · **Date:** 2026-12-22 · **Raised by:** the user, who asked for a full studio review (a 19-specialist panel) and answered the open questions.
- **The owner's answers:** Taipei 101, 7GO and FamiWay stay as they are (KI-044 closed: the owner's decision; the in-game disclaimer stays). The credits keep a placeholder. The walls and durability questions went to the panel.
- **The panel:** the Taipei walls open all at once after Act 1 (D-228 kept; signposting if players get lost). Per-item durability is critical and was done (D-229).
- **The review** (a doc for the user, `Escape from Taiwan: studio review 1`): average score 5.4 of 10; identity, story and engineering 7-8; art, feel and audio 3-4. Roadmap: Sprint 1 the owner's Mac playthrough with five play measures and frame times in five places; Sprint 2 a fix round and tuning; Sprint 3 visual and audio (a grim stylised style, characters reworked in code, a dressing kit, richer synthesised sounds, directed AI voices; D-231); Sprint 4 UI, UX and accessibility (KI-026, KI-029, a sprint toggle); Sprint 5 optimisation (KI-035, KI-048); Sprint 6 the other four routes and 1.0.0-rc1. A feature freeze until 1.0, except accessibility, measurement and fixes. Open: the commercial plan; whether the free third-party models stay (D-231).

### D-231 AI creation only
- **Status:** ACCEPTED (after checkpoint 0211) · **Date:** 2026-12-22 · **Raised by:** the user: the game is limited to AI creation only.
- **What it means:** every asset is made by AI: code; geometry, textures and props built in code; sounds synthesised by scripts (`tools/audio/`); voices from the local text-to-speech model (D-107); all story text. No human artists, voice actors, composers, contractors or paid packs. The owner directs, decides, plays, looks and listens: the only human check on looks, sound and feel.
- **Assumed (asked in the review doc):** the free third-party models already in the game (Quaternius, KayKit) stay; no new human-made assets.
- **Consequences for the roadmap (D-230):** realism is out of reach, so the look is grim stylised, made in code; the cartoon characters are reworked in code (bone scaling, repainted clothing, infected wear by shader), not replaced; voices stay synthetic and are directed better (a voice per lead, pacing, filters); sounds get richer synthesis. On Steam, the store page would disclose the AI-made art, sound, voices and text.

### D-232 The plan from studio review 1
- **Status:** ACCEPTED (after checkpoint 0211; planning only, no game code changed) · **Date:** 2026-12-22 · **Raised by:** the user, who asked a technical production board to turn the review into work packages in the project's own system.
- **Findings:** 31 actionable findings from the review (RF-01 to RF-31), each with source, evidence, basis and scores (A-G), in `documentation/progress/REVIEW_FINDINGS.md` (new: the smallest addition for traceability). Two were already done (RF-01 WP-160, RF-02 WP-159); three are existing packages (RF-03 WP-043/WP-146, RF-31 WP-101); three are decisions (RF-28 owner, RF-29 D-230, RF-30 D-230); two merged into WP-166; four deferred to after 1.0.
- **Independent of the review:** RF-14 (voices) was smaller than the review said: every character already has its own voice, speed and filter (voice_cast.csv); the package covers per-line direction only. RF-04 is a real gap: release exports have no frame-time display (DevTools is off in exports).
- **Priority mapping:** the board's P0/P1 → the register's P0; P2 → P1; P3 → P2; P4 → P3; P5 off the register (backlog in MASTER_ROADMAP).
- **Packages:** WP-161 frame-time display (P0); WP-162 play log (P1); WP-163 shared-state audit (P0); WP-164 KI-029 (P1); WP-165 fix round (P0, BLOCKED); WP-166 tuning (P0, BLOCKED); WP-167 style sheet, Gate B (P1); WP-168 characters (P1, BLOCKED); WP-169 dressing (P1, BLOCKED); WP-170 points of interest (P2, BLOCKED); WP-171 voice direction (P2); WP-172 sounds (P1); WP-173 accessibility (P2); WP-174 KI-035 (P1, BLOCKED); WP-175 KI-048 (P2); WP-176 independent check (P1); WP-177 end card (P3); WP-178 KI-041 (P3).
- **Order and gates:** MASTER_ROADMAP.md, "Release plan from studio review 1". WP-101 (the release candidate) now depends on WP-161, WP-163, WP-165 and WP-166.

### D-253 Look sweep (WP-182)
- **Status:** ACCEPTED (checkpoint 0233) · **Date:** 2026-12-22 · **WP-182 is complete.**
- **Decision:** `tools/qa/shots/look_sweep.tscn` renders fixed views across every region at one hour as `look_sweep.jpg` with `look_sweep.txt` naming each cell; `qa_full.sh` runs it after the load test (skipped, and said so, without a virtual display). The checker who did not make the changes (WP-176, D-237) compares the sheet with the last one and writes what changed and anything wrong in DEVELOPMENT_LOG.md; a fault becomes a KI. FULL_GAME_TEST_PLAN section 5f; AI_SESSION_PROTOCOL step E.
- **Why:** R2-M3: Taipei's lane cars stood across their lanes for 177 checkpoints and only a render showed it.
- **Not chosen:** pixel diffs, which every intended change would fail.
- **Rollback:** remove the step from qa_full.sh.

### D-308 Four graphics levels (WP-239)
- **Decision:** Medium keeps soft shading in corners and haze, and gives up indirect light (SSIL), screen reflections and light through the skin. The old Medium is High, the old High is Ultra. Options files from before options version 2 lose a render scale of 100 % where the screen's default is lower.
- **Why:** on the owner's M1 the old Medium made about 40 frames a second in Taipei, with his saved options 15 to 20. The three effects cost about 5 ms a frame, and the pictures side by side hardly differ.
- **Instead of:** fewer things in the streets (seen at once), a lower render scale (text and edges suffer), choosing by the graphics card (nothing to measure it with but the Mac).

### D-331 The review's open questions answered (WP-279, WP-280)

**Decision (the owner, 2027-01-01):** the recommendations on all five open questions; REVIEW_FIX_PLAN.md, last section. No voices by people: WP-277 is removed and its number is not used again. The voice tools are set up on his Mac, in `~/tts`.

### D-311 Fighting hand to hand feels right (WP-244)

How fighting by hand works from 0274 on (package 2 of the first playthrough plan):

- **Clicks.** One click during a blow is remembered and follows it at once; held down it becomes a heavy blow. A guard that was up comes up again after the blow.
- **Breath.** Without breath he still strikes, slower and weaker (0.6 of the damage), and is told so. Before, the click did nothing.
- **Heavy blows** do about 2.5 times the damage of a light one for twice the breath, and drive a walker back about half a metre. With every weapon they kill at least as soon as light ones.
- **Aim.** The part of the body under the crosshair is hit. A head counts only if he aims at it.
- **Styles.** Swing, chop, knife, spear, poke and ram; light blows go from one side and then the other.
- **Danger.** Quick blows no longer hold a whole group: walkers, patients and runners need a quick blow of 34 (a good hit on the head) to be stopped by it. Shots, thrown things and cars stop them as before. Walkers and patients rest 1.3 s between attacks. A brute is thrown out of its stride once, then not for 3 s.

### D-312 A shove, and bare hands (WP-245)

What Zhen can do with nothing but his hands (package 3 of the first playthrough plan):

- **The shove** (V, right stick click) works with anything or nothing in hand. Whoever is right before him, three at most, gives about 1.5 m of ground and loses its footing for 1.1 s; he can squeeze past it meanwhile. It does no harm and costs 6 of his 30 breath.
- **Not a way to fight.** For 3.5 s after it has its footing back a shove only moves it a little and does not stop its attack. Without breath every shove is like that. A brute always keeps its footing. A guard takes a shove as an attack.
- **Fists.** With nothing in hand the attack button strikes left and right; held, a wide blow. They are weaker than anything he can pick up.
- **With a weapon in hand** the left hand shoves and the weapon stays in the right. A shove breaks off reloading. What he carries or pushes is set down first.

### D-313 A torch (WP-246)

Light in the dark (package 4 of the first playthrough plan; no batteries is the owner's choice):

- **Where:** it hangs by the flat's front door, and a second one in Songshou station for who left without it. He is told when he comes near without one. Taken, it goes straight to the bag's Light place; both hands stay free. Saves made before this version get it on loading if they are past the first morning.
- **The key:** T, or Y on a gamepad when nothing in front wants that button. It is off while he drives.
- **The price:** in the dark his light counts as daylight on him, infected and guards see it from 1.6 times as far, and from twice as far when they look into the beam. One it falls on from behind within 12 m turns round to look. By day it changes nothing.
- **Below the street it is always night:** in the station's tunnels the hour outside no longer matters for how well he is seen.

### D-314 The first ten minutes (WP-247)

The opening (package 5 of the first playthrough plan):

- **No tutorial level.** A control gets one short line with its key when it is first of use ("[F] use what you look at" with the tea in front of him, "[Left click] hit" when the porter gets up). It stays until the player has done it once and does not come again in that game. A fight goes before the rest. The keys are the player's own. Options, Accessibility: "Show a control when it is first needed". None in free roam; a save from after the first supply run knows everything.
- **The first thing to do is to serve Mr. Wu.** Who does nothing sees him take the tea himself after 20 seconds.
- **The porter is after Zhen and nobody else,** wherever he stands, until one of them is down. He has 70 health, so that hitting, hitting hard, blocking and shoving can each be tried on him.
- **Hunger, thirst and rest stand still during the shift** and have no bars; serum has one from the first power on.
- **How hard it should be is asked before a new game** (Normal is chosen to begin with). It stays one setting for the whole game, not one for each save.

### D-315 A clear view (WP-248)

Package 6 of the first playthrough plan:

- **Lower left, and nothing in the middle:** the quick slots, over them the power, his health, his breath, and upwards from there hunger, thirst, rest and serum.
- **A bar is there when it has something to say.** Health always. Breath while it is not full. The others for four seconds when they jump (a meal, a cast) or pass a quarter, and for as long as they are low (30 %, serum 15 %; the number is red). A slow decline shows nothing. All of them are always in the bag.
- **Messages:** four at the most, and never down to the bars. The oldest makes room.
- **Subtitles** stand at the lower edge, between the corner and what he holds. The task stands in the upper right corner, under what ails him.
- **Nothing of the HUD shows through a screen,** whichever it is: the bag, the map, the journal, the pause menu, a workbench, a talk, the death screen, the test menu.
- **The bag's box tells what the chosen thing does**, read from the thing itself: damage, reach, blocking, condition, rounds, how far it is heard, food, water, rest, health, what it ends, what it is needed for. It says Food, Water and Rest, not Hunger and Thirst: more is better in all of them.

### D-316 Sound that does not hurt (WP-249)

Package 7 of the first playthrough plan:

- **Speech is the measure** (-18 LUFS). The street lies 10 dB under it, rain 6 and a storm 2; an infected near him 2 dB over it, a blow about the same, a shot 4 to 5 dB over it. While somebody speaks the world gives way by about 6 dB.
- **Nothing over the top.** The Master bus ends in a limiter (-3 dB, with a hard ceiling at -1 dB behind it).
- **A sound has its level beside the ear too** (Ear). A shotgun is louder than a pistol, a pistol than a bat, a bat than its swing, a hard crash than a scratch.
- **Walls count.** What is behind one is 8 dB quieter and dull: an infected in the next room does not sound as if it stood in this one.
- **Who hunts is heard.** An infected that hunts growls every two or three seconds and its feet are louder. Of a crowd two or three voices and as many steps are heard at once, the near ones first.
- **The garbage truck** is heard in its street and not in the whole district. Its noise for the infected has not changed.

### D-317 Danger with a rhythm (WP-250)

Package 8 of the first playthrough plan; the owner chose "tense":

- **Something happens** every 60 to 90 seconds on foot under the open sky: a group of two to four who come for him, mostly from two sides, with a cry first; or somebody who stands in a doorway ahead and has not seen him; or something that falls over round a corner, with whoever knocked it over. Any encounter counts, also one the director had no hand in.
- **Then it is quiet** for 30 to 45 seconds at least: no zone sends anybody within 45 m, those who have not noticed him see and hear less, and some wander off unseen.
- **Never** during a talk or a scene, in a safehouse, in a vehicle, in a building, with a menu open, during a raid, below 35 % health, or in free roam. From the end of the fever night on. Two in a group in Act 1, up to three in Act 2, up to four from Act 3 on; the difficulty shifts both.
- **Nobody is added.** The number alive at once is as before. If it is used up, somebody far off and out of sight goes.
- **Nobody appears before his eyes**, or nearer than about 20 m.
- **Taipei's streets are streets.** Infected can be on all of them and follow him from one place into the next.
- **The brute** is bent over for 1.4 s after its blow. Then it takes a quarter more harm, does not turn, and can be thrown out of its stride.
- **Breath** starts to come back after 1.4 s (before 2) and comes 30 % faster.

### D-318 Things worth searching for (WP-251)

Package 9 of the first playthrough plan:

- **Food:** everything searched, there is enough for about 33 in-game days in the five regions together (126 before). A playthrough takes 12 to 19 days, so who searches about half of what he passes never goes hungry, and who searches nothing does. How fast he gets hungry, and how little it harms him, stays as it was.
- **Every sort of place is the best one for something:** kitchens for cleavers, stalls for gas, corner shops for tins, offices for batteries, bedrooms for clothes and bats, bags for money and bank cards, pharmacies for what holds the infection back, clinics for first aid kits, medicine cabinets for bandages, workshops for nails, garages for tyre kits, back rooms for planks, parcel shelves for anything at all, police lockers for rounds.
- **Good finds:** 20 places that are hard to get to (locked flats, the end of the tunnel, roofs, the hospital's dark floor, the end of the pier, the fort over the harbour) hold one good thing more, in every game: a first aid kit, a serum vial, an injector, a stab vest, a box of rounds, a wad of notes. The stab vest is found nowhere else.
- **The rare guns stay rare:** the police pistol, the shotgun and its shells only with the police, the worn pistol only with the gang.

### D-319 A second look round (WP-252)

Package 10 of the first playthrough plan. What was measured is in the development log; what was decided:

- **Sneaking:** one who crouches is seen from less far by those who have noticed nobody (60 % of the distance: suspected at 9 m instead of 16 by day). A blow on somebody who knows of nobody counts double, a heavy one three times: it kills a walker with any real weapon. A brute takes two. Once noticed, nothing of this holds.
- **Guns:** the view climbs with every shot and sinks back within about half a second. What the player pulls down himself is not taken twice.
- **Beehive Blast:** the rack's landing throws whoever is on him out before it, unhurt, and the rockets meet them there.
- **Gamepad:** the stick answers finely near its middle and turns him faster at the rim (230 degrees a second, 174 before). It is slower while he aims and while somebody hostile is under the crosshair. With a mouse nothing changes.
- **Driving is taught** by two lines like the other controls: that a car is worth it when the way is long, and the handbrake, the horn and the way out.

### D-320 Something to walk to (WP-253)

Package 11 of the first playthrough plan. What was measured is in the development log; what was decided:

- **Few and large** instead of much small litter: 21 groups in Keelung, Songshan, Tamsui and Taipei, each readable from across the yard and each telling one thing (a field hospital, the luggage nobody could take on board, a crashed trainer, a tour group's meeting point, the wall of the missing by the tower).
- **Light from dusk to dawn:** each group has a floodlight, a lantern or a fire. A lamp far off has a ring of light round it, so one sees it before one sees what it lights. These fires hurt nobody.
- **The runway and the taxiway stay free** and unlit: the story's take-off needs them, and the power is off there.
- **Groups give nothing:** no finds, no infected and no tasks of their own. What is worth searching for was settled in D-318.
- **The sign letters** are made with smaller copies of themselves (mipmaps), so that strokes do not break up and signs do not sparkle while one walks.

### D-321 Settings (WP-254)

Package 12 of the first playthrough plan:

- **Field of view:** 75 for a new player, 65 to 100 to choose from (up and down; 75 is about 107 from side to side on a wide screen). It acts at once. Aimed weapons show what they always did, and the hands keep their look at every setting.
- **The options page takes the whole window.** At its right stands what the chosen setting does, and for the field of view, in the game, a picture of what one would see. With a large interface there is no room for that: the same words come up under the mouse.
- **"Back" under the page** closes it, for whoever has only the mouse.
- **Free roam, the Taipei 101 showcase and the framework's demo** are in the test menu, under Places. A finished build has free roam only, as before (D-174).

### D-322 The last shift is work, not a conversation to watch (WP-258)

The review (fix 6) found about 84 seconds of the opening with nothing to do. The shop's work now lies under the same lines, in the same order:

- **Four jobs of his own choice** once Mr. Wu has his tea: a sign on the broken coffee machine, the wet floor by the door, the back door, the noodle shelf. Then his own umbrella into the stand, two tea eggs for Ah-Hui, the telephone, the big umbrella.
- **No job is needed.** The story does not wait for them; it waits at most eight seconds for the eggs. Whoever does nothing still meets the porter, with the big umbrella in his hand.
- **How it is built:** a mission's step can say from which step and until which step it exists (`from_step`, `until_step`). Such jobs stand indented under the step they belong to, without "(optional)", and the marker shows the nearest thing to do. They close by themselves when their part of the mission is over.
- **Nothing gives the porter away** any more: the mission's text and its steps name him only when he has turned.
- No line is new, and none has changed.

### D-330 The critical review's 20 fixes (WP-256 to WP-278)

**Decision (the owner, 2027-01-01):** "Approve all 20 fixes, turn them into work packages." The list, the order and what is still open: `documentation/design/REVIEW_FIX_PLAN.md`.

**Changes to earlier decisions, each when its package is built:** the infection still never kills (D-060), but a dose falls due every three story days, and dying no longer lowers it (WP-260). Endings are decided by choices and no longer by the score of D-154 and D-155 (WP-270). Uncle Kao offers to stay only if he came along (WP-266). Keelung opens after the night of the fireworks (WP-264).

**Changes to the owner's story text:** the lines in WP-256 and WP-265. `documentation/design/story_pack/` stays as he wrote it; where the game differs, the packages say so. New lines go to him before they are voiced.

**Left open then:** the review's other line rewrites and four questions, answered in D-331.

### D-310 Mishaps (WP-242)

**Decision:** in a region without a safehouse he wakes at the nearest way in that is at least 25 m from where he fell (the same one if there is no other), the zones' infected within 25 m taken away. Items of the category "quest", cash excepted, stay with him. AwayPause opens the pause menu when another program comes to the front, or holds the world if a page is open.

**Why:** a journey back to Taipei's safehouse could break what the story is doing in the region. A bag replaced by the next one must not hold a key. Adds to D-056, whose penalty stays as it is.

**Consequence:** infected placed by the story itself are left alone where he wakes: a hold may be counting them.

### D-309 Links near the player, one warm-up for every region (WP-240)

**Decision:** NearLinks takes navigation links farther than 120 m from the player off the server's map and puts them back within 90 m; T101FloorPopulation joins only the levels next to the player's. Every region calls ShaderWarmup.begin() last.

**Why:** Godot 4.2 searches every polygon for both ends of every link whenever anything on the map changes; with the mall loaded that was 40 of 55 ms. Warm-up was only in Taipei.

**Consequence:** nobody far from the player finds a way over a far link; the game moves nobody there. A test that needs one calls NearLinks.all_back().

### D-307 Full QA and packages only on request (WP-237)
- **Decision (the owner, 2026-12-31):** since the work moved from the chat to Claude Code on his Mac, a session ends with a commit and a push. The checkpoint ZIP and the Mac app are built, and the full QA runs, only when he asks. Replaces the rhythm of D-096 and D-198.
- **What every package still runs:** `qa.sh quick` with its own tests, its group's and those of what uses the changed code.
- **The price:** a fault far from the change is found later (KI-097 and KI-098 were found by a full QA). So the report says when the last one ran, and one is suggested before a build that goes to players.

### D-306 Room to stand (WP-236, KI-075)
- **Status:** ACCEPTED (checkpoint 0266) · **Date:** 2026-12-31
- **Why:** the controller asked one ray above the body's middle. Beside a shelf's edge or under a railing the body stood up into it: shoved 20 cm aside, or, with a wall on the other side, stuck with the head inside.
- **Decision:** `PlayerController._low_overhead`: the upper half of the standing shape, a little smaller, against fixed things only (StaticBody3D). Crouched he stays down at once; standing he goes down after 8 physics frames. In the framework, as it holds for any game.

### D-305 A Mac to develop on
- **Status:** ACCEPTED (checkpoint 0266) · **Date:** 2026-12-31
- **Decision:** `tools/qa/data_folder.sh` gives each run its own HOME on a Mac (user:// hangs on it there), so that no test touches the owner's saves. `tools/qa/visual/drawn.sh` draws in a small window out of the way on a Mac, on a virtual screen on Linux. The Mac app is built and tried on the Mac itself; only `macos.zip` of the templates is needed for it.
- **Rule:** a model import is never `--headless` (KI-083): `tools/build/import_project.sh`.

### D-304 Cloth and hair that swing (WP-235)
- **Status:** ACCEPTED (checkpoint 0266) · **Date:** 2026-12-31
- **Decision:** `tools/assets/people/swing.py` puts eight bones round the hips of who wears a skirt, gown, coat or apron (five for an apron), five round the head for long hair, one in a tail, into the finished models, and writes which limbs each hem goes with. `BodySwing` moves them after the animation and the feet: a spring for each hem, never further in than the limbs allow. Long cloth is heavier.
- **Learned:** cloth between two bones is a straight line while a thigh is round: a leg away from its place at rest is given more room, and what swings sideways moves out too. What nobody saw before may be seen when an apron flies up: the trousers beneath had been cut away.
- **Not chosen:** cloth simulation (cost, and it trembles).

### D-303 Lips that move with the words (WP-234)
- **Status:** ACCEPTED (checkpoint 0266) · **Date:** 2026-12-31
- **Decision:** `tools/assets/people/lips.py` lays seven shapes (open, bare, wide, round, purse, press, tuck) on face and teeth from the scans' expressions; `tools/voice/make_lips.py` makes a track for each line with Rhubarb Lip Sync 1.14 from the sound and the text; `LipSync` follows the player that sounds, so a line cut off shuts the mouth. A new voice line needs a new track (`make_lips.py --check` says so, test_eft_lips fails).
- **Not chosen:** opening the mouth by loudness alone: m, b and p would stay open.

### D-302 The test menu (WP-233)
- **Status:** ACCEPTED (checkpoint 0265) · **Date:** 2026-12-30
- **Why:** the owner tries the game out on a Mac; the console wanted typing and F keys, and what he saw had to be described in words.
- **Decision (opening):** the key left of 1 whatever is printed on it (` ~ § ±), Cmd+T, the pause menu, the title. B or Cmd+B goes straight to the report. No F key.
- **Decision (chapters):** beginning at a mission loads the save the campaign's bots made as that mission began (game/debug/chapters.zip, tools/qa/bots/make_chapters.sh): Zhen has what a player has by then. It is played in slots of its own ("test", "test_autosave"); the player's saves are left alone.
- **Decision (floors):** after a jump (a save loaded, somebody set down elsewhere) the player's own storey of Taipei 101 is built at once, not on the thread (T101FloorStreamer._catch).
- **Decision (reports):** one file on the desktop: the picture from before the menu opened, the spot, what is looked at, the mission, the state, a save, the log's end. tools/qa/open_report.sh says what is in it and draws the same view from the same save. Nothing is sent by the game.
- **Decision (sold game):** all of it hangs on escape_from_taiwan/debug/enabled, as the console does.

### D-301 Taipei from above (WP-232)
- **Status:** ACCEPTED (checkpoint 0265) · **Date:** 2026-12-30
- **Why:** from the observatory the city was a beige plain with strewn boxes in white haze, the hills cut off.
- **Decision (city):** the basin is planned once by a tool (roads, rivers, parks, the airport, blocks, hills), its houses are rows whose roofs and windows a shader draws, its ground one painted picture. It is shown only while the camera is above 34 m; below, the city of before.
- **Decision (what happened there):** twelve blocks burn, a column of smoke over each by day and night (seen faintly from the street too); by night their glow lies on the houses round them, and there is light only where somebody has power: the old government quarter, the airport, Neihu's data halls, a hospital quarter. 5,342 points of light in one draw.
- **Decision (haze):** it thins from 40 m to 300 m of height; the sky under the horizon turns to haze up there.
- **Decision (floors):** 33F is Penglai Biomedical; 35F, 88F, 89F, 91F, 101F and the roof are furnished; big pictures have a sheet of their own (tower_prints). Lamps burn only with the building's power; battery lamps when it is out.
- **Decision (well):** 88F, 89F and 91F are loaded and shown together: one looks from each into the others.

### D-300 Bodies on the ground (WP-231)
- **Status:** ACCEPTED (checkpoint 0265) · **Date:** 2026-12-30
- **Why:** measured on a bare floor, the foot that carries slid by 12 to 33 of 100 of the way, soles sank up to 3 cm into the floor or hung as far over it, blows landed when the clip pleased, bodies fell through walls. Now 0 to 2 of 100.
- **Decision (clips):** tools/assets/people/settle.py sets every clip on the floor; shambles.py makes the walks for the speeds they go.
- **Decision (feet):** BodyGround runs after the animation for whoever is within 15 m of the camera (8 m when ten or more are): two bones a leg, one ray a foot; hips down as far as the lower foot asks; sideways and backwards the hips turn and the back turns the shoulders on.
- **Decision (blows, hits, falls):** a blow's clip is played so fast that it lands when the attack says; hits and blows move only what is above the hips of one who walks; a body turns to where there is room and lies along the ground.
- **Decision (doors):** they gather way and come to rest.

### D-299 The interface as a lit exit sign (WP-230)
- **Status:** ACCEPTED (checkpoint 0264) · **Date:** 2026-12-30
- **Why:** the sweep of 0263 found small letters, plain lists of buttons and the framework's demo look; "Pre-alpha v0.1.0" stood under the title.
- **Decision (subject):** the green, white and dark of the exit signs over every door in Taiwan: that is what the game is about. The title is such a sign, 逃離台灣 ESCAPE FROM TAIWAN, with one tube that stutters now and then (steady with reduced motion). Behind it Zhen at a railing above the game's own Taipei, by night.
- **Decision (letters):** Overpass (OFL), drawn after the letters of road signs; Chinese from Noto Sans TC. Nothing smaller than 15 at the interface's own size.
- **Decision (one theme):** tools/ui/make_theme.py writes Cogito_Theme_A.tres and its icons; the autoload InterfaceTheme merges it into the engine's default theme, so that what is made in code has the look too. A theme named in the project settings breaks a first import in Godot 4.2.
- **Decision (pages):** UILook makes rows, cards, heads, tags and pages; the journal, the standing and the ways out share one head and one size.
- **Not changed:** what the pages say and do, keys and focus.

### D-298 Rooms, open ground and shops that are lived in (WP-226, WP-229)
- **Status:** ACCEPTED (checkpoint 0264) · **Date:** 2026-12-30
- **Why:** rooms too big for their furniture, plazas and quays like bare plates, one shelf 369 times in every kind of shop.
- **Decision (rooms):** RoomKit.fill_room furnishes thirteen kinds of room along the walls and in rows, 0.75 m kept free before each thing, and off doors, stairs, loot and people's places. Windows get low things only.
- **Decision (ground):** StreetKit.scatter places groups that belong together (GROUPS), never single things at random.
- **Decision (shops):** FITTINGS gives each trade shelves and counters of its own, with labels one can read; no two trades share them all.
- **Decision (names):** a table that names a part which is not there reports it (it drew nothing before, and said nothing); test_eft_finer_things reads all tables.

### D-297 Leaves, materials and round things (WP-225, WP-227, WP-228)
- **Status:** ACCEPTED (checkpoint 0264) · **Date:** 2026-12-30
- **Why:** trees of balls, plastic-looking wood and steel, corners on round things, cars with black glass.
- **Decision (plants):** one sheet of leaves from photographed twigs (EZ-Tree, MIT) and scanned plants (Poly Haven, CC0); light comes through them, wind moves them outdoors only.
- **Decision (materials):** kinds.py gives every corner of a part the number of what it is made of; grain.gdshaderinc lays that material's grain, relief and shine on it out of one picture array: no part costs a draw more.
- **Decision (round):** build_street.py gives a round thing as many sides as keep its corners under three pixels at the nearest a person stands; the far versions stay light.
- **Decision (vehicles):** the cabin behind a parked car's glass is worked out in the glass's shader (VehicleModels.CABIN), not built.

### D-296 The powers looked at closely (WP-223)
- **Status:** ACCEPTED (checkpoint 0263) · **Date:** 2026-12-29
- **Why:** the owner asked to examine the powers with the same level of detail as the people. Photographed one by one on a small stage they showed smoke like soap bubbles, rings as a compass draws them, a stool that glowed, two bodies cut out of coloured paper and a green rubber glove.
- **Decision (matter):** clouds.py works out every puff, drop, splash, chip and scrap of paper as a thing with a volume or a height; the sheet carries its normal, how much light gets in and its thickness, and the particle shader lights it. Smoke thins from its edges inwards, paper turns over, drops and chips stay whole and shrink away.
- **Decision (blows):** everything that strikes uses PowerParticles.blow: white for a blink, light and grit flung on the way of the blow, a torn front in the air.
- **Decision (air and sight):** PowerFx.push (a bowl of thick air), PowerFx.veil (what a power does to his own sight), hive, taken and thread.gdshader. What bends the picture is drawn before all that is seen through.
- **Decision (from outside):** ZhenBodyArms puts the arms of his body where PowerHands or the weapon rig would hold them; the shader global viewmodel_third turns what is in his hands into things in the world.
- **Decision (limits):** no number of any power was changed. Under reduced motion the air does not bend and the heart does not beat in his sight.

### D-295 Faces that bear a close look (WP-222)
- **Status:** ACCEPTED (checkpoint 0263) · **Date:** 2026-12-29
- **Why:** the owner looked at the pictures of WP-220 and asked whether the heads were up to the level of detail we expect. They were not: hair like a painted helmet, wax skin, flat eyes, one face for all.
- **Decision (heads):** the shapes of ICT-FaceKit Light (USC ICT, MIT) laid on the MakeHuman body; heads.py is the casting list. Skin with pores, veins, moles, wrinkles by age and stubble; irises of many browns; the infected with sores and dead eyes.
- **Decision (hair):** grown from the scalp in locks (grow.py), cut, combed, tied or permed, with a material of its own.
- **Decision (cloth):** inner garments stay inside by rule (LAYERS), long coats and aprons hang in one line, collars, vests, caps and the respirator fit; tracksuits are matte.
- **Decision (cost):** up to 60,000 triangles a person near by; far.py makes three lighter versions (about 14,000, 5,000 and 2,400) that take over from 4, 9 and 20 m. The regions cost less than before.
- **Decision (imports):** Godot 4.2 leaves out levels of detail when it imports with --headless (KI-083). tools/build/import_project.sh imports with a virtual screen; build.py refuses a build without them.

### D-294 The bare places (WP-221)
- **Status:** ACCEPTED (checkpoint 0262) · **Date:** 2026-12-28
- **Why:** the owner asked to go through the pictures being taken for unfinished assets and visual faults. The shot grid showed wide quays, an airport's hall and apron, the ground behind New Taipei's houses, hillsides and the backs of two shops as flat colours.
- **Decision:** each place is filled with what it was for in its last weeks (KeelungYards, KeelungHall, SongshanLeft, LandingBacks, StoreOutside), by the parts that exist; big floors are cast slabs (StreetKit.slabs), hills have woods and houses standing on them.
- **Decision (limits):** ways of three metres stay free; nothing in an infected's zone or on a story's place; the drawing budget of each region holds; a store that stands by itself may cost twelve draws more than one in a building.

### D-293 People from real bodies, hands that hold (WP-220)
- **Status:** ACCEPTED (checkpoint 0262) · **Date:** 2026-12-28
- **Why:** the owner asked whether the character models needed further improvement and then to do them at once. They were game characters with big heads, painted eyes and a wedge for a nose, and looked like dolls in a city that had become real.
- **Decision (bodies):** tools/assets/people/build_people.py builds everybody from MakeHuman's body and clothes (CC0): cast.py says who they are, wardrobe.py and extras.py cut the clothes, paint.py paints skin, cloth and badges texel by texel, hairtex.py the hair. 12,000 to 15,000 triangles near by, simpler at a distance. Changed only there, never by hand.
- **Decision (movements):** retarget.py carries every movement over, the rifles' holds with it, and shares a hand's turn along the forearm.
- **Decision (cloth):** the skin under cloth sinks 13 mm and what is deep inside is left out; a shirt sinks under what is worn over it; a collar stays the shirt's. So nothing comes through when an arm goes back or somebody sits down.
- **Decision (hands):** ZhenArms (the arms of WP-218) hold every weapon: fit_grips.py bends the fingers round bars of 10 to 75 mm, a pistol's grip and a trigger, and the rig takes the handle's own thickness. What is held uses item_held.gdshader (InHand): never cut by a wall, never behind the fingers.
- **Decision (weapons):** the kitchen knife (Officer Kao's gift) and the crowbar are weapons; both had been things without use.
- **Decision (imports):** the engine imports a two-part model again only when its .gltf changes. Whoever writes one stamps the fingerprint of the .bin into it; test_eft_people checks.

### D-292 Small faults with common causes (WP-219)
- **Status:** ACCEPTED (checkpoint 0261) · **Date:** 2026-12-28
- **Why:** five known issues left open by the visual reviews (KI-053, KI-063, KI-066, KI-069, KI-073). Each looked like a place to be mended; most had one cause that many places shared.
- **Decision (rain):** Weather.in_room: a roof over the camera and walls or panes within 12 m on six sides of eight (an arcade is a roof, not a room). T101Lighting.shelter eases the haze out in 0.8 s. The rain's shine on floors is a matter of the material: room_tiles and boards are indoors, pavements are not.
- **Decision (sun):** the framework set a clear day's sun on every frame and the weather's only when the hour had moved (once in 2.4 s): in a running game rain had full sunlight and hard shadows, and flickered. The light is worked out on every frame now. Full cloud leaves a tenth of it, with soft shadows, and the sky gives a fifth more.
- **Decision (mirrors):** the convex mirrors at the corners and those on walls are drawn by the part shader from two all-round pictures taken in the game (tools/qa/shots/mirror_panorama.gd, tools/assets/street/mirror_world.py): Lane A's corner by day and by night, a tiled bathroom. Nothing is drawn twice. One does not see oneself in them.
- **Decision (edges):** CityFabric.beyond lays out Taipei's rows of houses round a region, flat pictures only, in squares of 640 m, with pavements, trees and the roads that go on. New Taipei has the river with both banks, the bridge all the way over, hills and Taipei 101; Tamsui its town, the beach going on north and the Datun mountains; Songshan the city on three sides. Keelung was closed by its hills since WP-208.
- **Decision (trees):** cells of 40 m instead of 120, the full tree to 90 m: none nearer than 62 m is the simple one.
- **Decision (wires):** a wire from a pole to a house is hung once the houses are solid, to the wall it meets, or not at all (StreetKit._hang).

### D-291 The powers in Zhen's hands (WP-218)
- **Status:** ACCEPTED (checkpoint 0260) · **Date:** 2026-12-28
- **Why:** the owner asked what had become of the powers. They were still the primitives of 0052 to 0061, and silent. He approved rebuilding the four from his own document, "in great detail", with the hands in view, and taking the early syringes out.
- **Decision (hands):** PowerHands, a child of the camera: two arms (assets/powers/arm_r.glb, arm_l.glb) with a bone in every finger joint. A move is a list of keys (when, where, turned how, which fingers, how it gets there); the left hand's are written as a right hand's and mirrored. The stool carries the hands instead (GRIP), and the angle it is swung by is the angle the blows are read from: what is seen is what hits. While they are up the weapon goes down and does not fire (meta hands_busy, FPWeaponRig.put_down). A move that waits for its power gives up after 3 s, so nothing can leave him without his weapon.
- **Decision (story in the hands):** 高伯 is written on the stool's seat in marker pen; the slipper's bed has thirty years of one foot in it; the bandage over the bite shows at the right cuff, in the story only; the watch tells the game's time.
- **Decision (models):** each thing is one signed distance field, turned into triangles, thinned, and painted texel by texel from functions of the place on it (tools/assets/powers/sdf_lib.py); the stool and the rack from exact profiles.
- **Decision (particles):** PowerParticles: two MultiMeshes, light and matter. An instance is written once, at its birth or before it; drag and gravity have a closed form in the vertex shader. 264 rockets cost the processor only their launching.
- **Decision (what is true):** 48 rockets hit, as before; the other 216 are for the eye and the ear, and every one of the 264 is seen to leave its place in the rack.
- **Decision (racks that stand there):** BeehiveRack is a node of its own: Beehive Blast calls one up, the Temple Watch has two in its plaza (they stay empty once the story has fired them), and the bride's rocket rack on Tamsui's pier comes down and ends in the river. A rocket's way begins 1.1 m before a rack that is solid, or before a railing.
- **Decision (syringes):** XinyiSouth.FREE_ROAM_POWERS. In the story each power comes with its scene. The survivor in Lane B, who said "It was my mother's. She would want it to fight back" over a syringe, now says it over a kitchen cleaver (DialogueAction.only_in).
- **Decision (gamepad):** the left shoulder casts on a tap and switches when it is held. The scheme had said so since WP-105; nothing did it, and a gamepad could not change powers at all.

### D-290 Six easy errands, five Easter eggs (WP-216)
- **Status:** ACCEPTED (checkpoint 0259) · **Date:** 2026-12-27
- **Why:** the owner's story pack, part E, built as written. With it every line of the pack is in the game.
- **Decision (what they change):** Reek (stinky tofu): the dead do not see or hear whoever smells of it, the living keep away. New window screens (SafehouseUpgrades.screened): nothing breaks in there, what one does at home is heard half as far. The mended streetlamp: that zone of the lane sends nobody at night. The oil in the market: its three nearest zones are quiet after dark. Mr. Hung's report: who is within sixty metres is on the map until noon.
- **Decision (the roach):** it always flies at one's face, only the Divine Slipper hits it, and until it is found nobody sleeps in the flat. MusicDirector.forced plays the raid's music for it.
- **Decision (dice):** A-Tu's dice are his. What they do depends on who needs it, not on chance; honest ones are honest for her as well.
- **Decision (Easter eggs):** none is in the journal, none is explained: SmallJokes, SignalMan, PopMachine, the noodles' second way to be eaten.
- **Decision (the envelope):** it can be left lying for the whole game. Nothing marks it.

### D-289 The north's five side stories: all ten are built (WP-215)
- **Status:** ACCEPTED (checkpoint 0258) · **Date:** 2026-12-27
- **Why:** the owner's story pack, part B, stories 6 to 10, built as written; and what was left of part D: the umbrella's way back, the snack at the studio, the green bags of the north.
- **Decision (A-gei for One):** Mrs. Yeh's is the one lit shop on Tamsui's old street, with a stair and a room over it. The tray is carried in both hands ([InHands], as the jar and the General's basket).
- **Decision (Two Tickets):** the crossing is rowed, in the dark, with the light on the other bank to steer by (RowAcross), or Captain Chen's boat does it. The wedding has one round table with whoever Zhen knows by then.
- **Decision (A Table for the Hungry):** the twenty who come at midnight see nobody who sits still. They are the story's (like the forty of One Last Song), on their way to the water.
- **Decision (The Ferry):** the list on the wall has a line that can be struck out and written again; stall 56 is a stall that opens.
- **Decision (There's Rice):** thirteen places at two tables, and one empty until Hao sits in it. What they say on Lulu's programme afterwards depends on the choice.
- **Decision (scenes and things):** SideStory._playing calls sync() itself when a scene ends: what is offered always fits what has happened.
- **Decision (put on the ground):** StoryKit.npc and SideStory.somebody remember where they put somebody; test_eft_people_stand sees whether he is still there, and not up on a chair.

### D-288 Order 2291, Class 3-2, One Last Song; the dead walk in every region again (WP-215)
- **Status:** ACCEPTED (checkpoint 0257) · **Date:** 2026-12-27
- **Why:** the owner's story pack, part B, stories 3 to 5, built as written. While they were tested a side story looked for Keelung's market zone and found that the manager knew none: outside Xinyi South no zone had ever been taken in, so the hospital, the metro, the lanes round Lulu's studio, the lab, New Taipei, Tamsui, Keelung and Songshan had only the story's own dead.
- **Decision (Order 2291):** A-Jie's telephone still gets letters; three notes on three doors; five floors up to his mother, who has laid for two. No. 21 of Lane 78 has a stair and one room.
- **Decision (Class 3-2):** Yonghe High with its court, its stair, one corridor and one classroom. A register read out by a tape keeps thirty-one dead pupils in their seats; the living nine know that it is a tape. Side A, and side B.
- **Decision (One Last Song):** the old houses of Zhonghe: a lane, two houses, a roof, a yard. Forty of the dead go where the loudspeaker is. They are held by the story (still, drawn, going, standing, swaying), not by their own senses.
- **Decision (zones, KI-079):** PopulationManager registers a zone whenever it enters the tree. hush(on) empties the street of whoever is not seen and not after Zhen, and keeps it so: for Commander Ko's talk.
- **Decision (what outlives a region):** LastNight is always there. A wait begun in one life of a region never ends in the next.
- **Decision (bots):** BOT_SPAWN=1 lets the mission bots play with everybody else who walks the streets. Until now they and all tests had the spawning off, which is why nobody noticed.

### D-287 The first two side stories, the talks at home, the small local things, the sounds in their places (WP-214, WP-215, WP-216, WP-217)
- **Status:** ACCEPTED (checkpoint 0256) · **Date:** 2026-12-27
- **Why:** the owner's story pack, parts B, C and D: ten side stories, twelve talks at home, seven small things everybody in Taiwan knows. Built as written; nothing is cut and every room is there.
- **Decision (side stories):** game/story/side/side_story.gd is the base: can_start, sync (what stands where, from the flags), tick, rows for the small scenes. SideStories starts one at a time, twenty minutes of play after the last, not during the hospital's clock, in the lab, a raid or the last night. It goes into the journal, not onto the screen, unless nothing else is there.
- **Decision (both hands):** a cat in a shopping basket, later a loudspeaker: InHands. No weapon and no sprint while it is carried, put down with the same key, and it stands where it was put down.
- **Decision (Old Lu's Post):** three patrol boxes hang on a wall that is really there (measured when the floor is streamed in), the guards' room stands in B2. The lie and the truth both end the story; Uncle Kao hears about it again from the radio.
- **Decision (the talks at home):** two of them, both in the flat and not hungry, sixty quiet seconds, one a visit. Uncle Kao comes up for his now and then; he gets past whoever stands in the kitchen's doorway.
- **Decision (the sounds):** NearCity is a table: which sound, where, at what hour, in what weather, how often. The siren is far off and heard three times in the whole story. Cicadas stop when something loud happens.

### D-286 Acts 1 and 2, the evening collection, the owner's sounds (WP-213, WP-172, WP-186)
- **Status:** ACCEPTED (checkpoint 0255) · **Date:** 2026-12-27
- **Why:** the storyline (D-281): the bite is a secret that everybody nearly finds out, and the hospital's clock was hidden. The words are the owner's, written with another chat and brought back as a pack (documentation/design/story_pack); nothing of it is left out or said differently.
- **Decision (the small scenes):** game/story/small_scenes.gd is a table: who has to be there, what must have happened, what is said. One plays when nobody is speaking, no big scene is on and nothing is after Zhen; walked away from, it is played again another time. Uncle Kao comes up to the flat for what is said there and goes down again when nobody sees it. What they leave behind stands about the house while the flags say so (home_things.gd): the cup with the tape, the bowl with the red thread, Jun's place, the stool in two pieces.
- **Decision (the hospital's clock):** forty minutes from Lulu's news, on the screen, red in the last five; it stops when Zhen has found Jun. When it runs out the lights go, and Jun is not alive.
- **Decision (the evening collection):** with one can of petrol the garbage truck at the end of Lane A drives, no faster than 27 km/h, playing Für Elise out of tune. Up to thirty of the dead come out of the lanes and run after it on a path of their own (the wide roads are not in the navmesh). It must not be hurried and it breaks if it is driven like a car. Commander Ko says that there is no collection on Wednesdays. In the yard his men have their hands full and leave Zhen alone unless he starts it. Going in quietly stays as good a way; Dr. Lin's friends remember which it was.
- **Decision (Uncle Kao):** he says nothing at all between the raid and "Somebody passed", and not "Nobody passes" again until Old Lu's Post is done. After that he can go with Zhen, in every region and in whatever Zhen drives (kao_along.gd).
- **Decision (the sounds):** the owner has listened to every one. Hits, shots and swings have three takes, steps eight; an infected is one of five people (big, a woman, young, old, wet) and keeps two or three takes of its own. The sounds of Taiwan are in the project; WP-217 puts them in their places.
- **Decision (larger text):** at 1.33 and 1.5 the inventory and the journal keep their text large and give up decoration instead (UIFit.text_scale).
- **Decision (what is left):** the pack's part D (small local things) and part E (six easy quests, five Easter eggs) are WP-216; its ten side stories stay WP-215, its talks at home WP-214.

### D-285 Act 4 and the endings (WP-212, stage 3)
- **Status:** ACCEPTED (checkpoint 0254) · **Date:** 2026-12-27
- **Why:** the storyline (D-281): act 4 was errands, and the endings were text.
- **Decision (the ship):** Colonel Ho does not write papers from a list any more. Zhen is of use in the terminal's infirmary until morning (NightDuty): two first-aid kits, a can of petrol, and Chen Mei-hui in bed nine, who drove the 103, wears a blue band and knows that it is her tenth day. She says her stops and does not come to the last. Flags `a4_ho_asked`, `a4_maya_met`, `a4_night_ready`, `a4_night_stayed` or `a4_night_out`, `a4_night_done`; the old ones keep their names.
- **Decision (the plane):** the wrecks drove after the last flight out, and Amy had been on it. In the catering truck is Hao, whom Lulu has asked for every night since week one (`a4_hao_found`).
- **Decision (the cure):** Dr. Lin says on the phone what the bioreactor is for: forty by Friday, three hundred and forty in nine days.
- **Decision (the call):** once the way out is ready the phone rings in a quiet minute (LastNight.call_home; `a4_mum_told`, `a4_mum_lied`); a strike that is due waits up to a minute and a half for it. What Zhen's mother says on the last card depends on it.
- **Decision (the last night):** Commander Ko comes to talk first, his men's fire held. A-Ming's band and Penglai's own schedule together turn him round (`a4_ko_left`); either alone, or silence, or a shot, is a fight. Victor counts his days before Zhen chooses; a minute without a choice and he turns (`a4_victor_turned`). Handed over, he is given a dose.
- **Decision (the endings):** ten films of half a minute to a minute, each on a set of its own in a viewport over the game, with who came along and what was done: the deck, the tenth night, the Orient Star, the Golden Harvest (sung, silent, or with her hold shut), over the tower, the mirror, the shutter, the lab, the night shift. They can be skipped; with reduced motion the camera stands still. The ship is always bitter if nobody was told about the bands.
- **Decision (the sixth ending):** "I stay", offered with the other answers when there is one place too few: The Night Shift. It has one version, which Victor's deal spoils.
- **Decision (staging):** nothing is shown of how Mei-hui dies. Who holds a guard's fire back lets him stand down too (a guard once provoked used to go on shooting while Victor talked). A wireless, a car or a truck that somebody speaks out of does not turn to face the player.

### D-284 The blue band in the open (WP-212, stages 1 and 2)
- **Status:** ACCEPTED (checkpoint 0253) · **Date:** 2026-12-26
- **Why:** the storyline's second idea (D-281): batch 14 hides the fever and the bite for ten days. Until now it was a report in a drawer.
- **Decision (Yonghe):** the Night of the Fireworks is the story's turning point. A-Ming, Master Wang's son, keeps the gate with a blue band on his wrist; after the first wave he breaks off in the middle of a sentence. Then somebody asks who else has something under his sleeve. Zhen owns up (`a3_bite_told`, +10 with the Temple Watch) or Ting says it for him (`a3_bite_outed`, -20; he holds the lane alone outside the shut gate, and Master Wang opens it, `a3_gate_back`, +10). Either way he is given the band (`a3_blue_band`).
- **Decision (Keelung):** two lines in the terminal's hall, the short one for blue bands; in it Mr. Wu, who may be told, helped or told that he looks well. Boss Fei's brother has one too: said or not said, it is Fei's price in act 4. Victor wears one himself.
- **Decision (the end of act 3):** the round trip "Every Route in Sight" becomes "The Blue Line": the speakers call the blue bands to the front for the last ship. Zhen tells the whole island over the terminal's radio (some turn there and then: a fight among the counters), or Colonel Ho alone, or nobody. Flags `a3_line_island`, `a3_line_ho`, `a3_line_nobody`; `a3_done` stays the end of the act. What Fei, Captain Chen and Amy still need they say when Zhen next meets them.
- **Decision (things):** what a mission puts down is laid on top of whatever is there (`StoryKit.on_top`), and its test looks from sixteen sides whether a hand can take it: the forklift's keys had fallen through a desk.
- **Decision (checking):** a mission written anew is played by the mission bot from its start to the end of its act, saves and loads included, before its checkpoint.

### D-283 The Golden Harvest as the pattern for the new storyline (WP-210)
- **Status:** ACCEPTED (checkpoint 0252) · **Date:** 2026-12-26
- **Why:** the owner read the storyline and said go; one mission was to be rebuilt first, to show what the rest will be like.
- **Decision (the story):** Captain Chen hammers so that nobody hears his crew and his son in the hold. Three errands, each one thing more, until the player finds out (with the radio, or by going up to look). Then a choice at the hatch: open it together, or leave it shut; Zhen may show him his own bite first. New flags (`a3_chen_rope`, `a3_chen_told`, `a3_chen_knows`, `a3_chen_hold_open`, `a3_chen_hold_shut`, `a3_chen_decided`, `a3_chen_buried`, `a3_chen_hold_done`); the old ones keep their names and their meaning, so an older save still has its way out, and can still listen at the hatch.
- **Decision (what it changes):** the fuel pump's lines, his reason to stay behind (`FinalChoice.offer_of`), his remarks (`Remarks`: "flag:x"), and the boat's ending: with the hold shut it is always the bitter one, "The Hold".
- **Decision (staging):** nothing of A-Hai's end is seen; the player is asked to turn away, and the scene waits until he does. While the dead are in question nobody jokes: the director joins `story_sequence`, which silences the remarks, and `quiet_scene`, which hides the mission tracker.
- **Decision (the song):** Captain Chen's song is this project's own, words and tune. `tools/voice/sing.py` makes the placeholder voice sing it (WORLD vocoder); its lines stand as "recorded" in the script, so the generator leaves them alone.
- **Decision (the tracker):** of a sequence's finished steps it shows only the last; the journal has them all.

### D-282 One voice between scenes; people act while they talk (WP-211, WP-214)
- **Status:** ACCEPTED (checkpoint 0251) · **Date:** 2026-12-26
- **Why:** 66 recorded lines were never played, act 4 spoke in pop-ups, and people stood still while they talked (WP-209's review).
- **Decision:** `Remarks` is the only thing that speaks outside a scene. Its table gives each kind its lines, its pause, the quiet it wants before it and its chance; a scene (group `story_sequence`), a conversation, a message or an open page silences it. `test_eft_remarks` fails on a recorded line nothing plays and on a pop-up that quotes somebody.
- **Decision (acting):** `StorySequence` turns the speaker to whoever spoke before (or to Zhen), the others to the speaker, and gives the speaker's hands the talking movement (`HumanoidCharacter.set_pose`); `DialogueBox` and `Remarks` do the same.

### D-281 The story may be changed; the owner reads the storyline first (WP-209 to WP-215)
- **Status:** ACCEPTED (checkpoint 0250) · **Date:** 2026-12-26
- **Why:** the owner asked for a plan to review and improve the story and the missions as was done with the graphics, approved it, left the changes free ("you can change it, just give me the summary after so I know the storyline and we can adjust"), and put it next after 0250.
- **First reading:** 339 recorded lines and 38 missions. Lines per act: 107, 81, 33, 22. Some 60 recorded lines never play (Zhen's remarks, the companions at home, Victor's and Dr. Lin's calls). Songshan's chapter and most of act 4 speak in text only. Act 4 is mostly deliveries. People stand still while they talk; the endings are cards.
- **Decision:** a review with a score for every mission and a plain storyline (WP-209); one sample mission before and after (WP-210, Captain Chen); recorded lines heard and act 4 voiced (WP-211); then acts 3 and 4 with the endings (WP-212), acts 1 and 2 (WP-213), people who act, talk and remember (WP-214), and side stories (WP-215). The voices stay the ones the project makes itself.

### D-280 Rooms and things from parts; locks (WP-204)
- **Status:** ACCEPTED (checkpoint 0250) · **Date:** 2026-12-26
- **Why:** the streets had been rebuilt from modelled parts, and behind their doors stood boxes.
- **Decision:** rooms are lined by `StreetKit.line_room` and furnished with `HomeKit`, `RoomKit`, `StoreBuilder` or the region's own list, from parts in `tools/assets/street`. A thing the story lets one use is made by `StoryKit.prop(parent, name, at, text, target, action, part, size)`; its part is its box's size. `test_eft_rooms` goes through the five regions and fails on a usable thing that is a plain box.
- **Decision (freeze):** Taipei 101's floors are built on another thread. `StreetKit._hold()` takes the shared lock; the main thread runs the drawing server's orders while it waits, because the builder may be waiting for those. Before, the game could stand still for good when the player entered the tower. A test without a screen cannot show this: the picture tour of Taipei is the check.
- **Learned:** in GDScript an array of numbers taken out of another array is the same array, not a copy: the first shop's colours were laid on the stored model, and every later shop had them.

### D-279 Effects and blood (WP-206)
- **Status:** ACCEPTED (checkpoint 0250) · **Date:** 2026-12-26
- **Decision:** blood is shown in full, less (no walls, no pools, half the size) or not at all (a puff says that a hit landed): an accessibility option. Marks are pooled (64) and bursts capped (16). Night and menu music are open loops, credited; the owner listens and may send them back.

### D-278 Both hands on the gun (WP-203)
- **Status:** ACCEPTED (checkpoint 0249) · **Date:** 2026-12-25
- **Why:** no free library has rifle clips on this skeleton, and Godot 4.2 has no hook to bend bones after the animation without cost for every person every frame.
- **Decision:** `tools/assets/people/holds.py` makes the clips from the existing ones: the rifle is set against the chest, each arm bent to it. `held` in the asset catalogue (place, turn, size, muzzle) and HELD_POS in the tool are one number in two places: change both.
- **Decision:** guards change magazines after 30 shots (2.1 s), a moment for the player.

### D-277 The approved look; streets from parts (WP-167, WP-208)
- **Status:** ACCEPTED (checkpoint 0249), the owner's word on the sample lane's pictures of 2026-12-24 · **Date:** 2026-12-25
- **Why:** the city was boxes with flat colours; the owner sent eight photographs of real streets and asked for real Taiwanese aesthetics.
- **Decision:** a region describes its plots and lanes; `StreetKit` lays out fronts, roofs, ground floors, signs, cables, plants and road paint from modelled parts, the same way every time from a seed. Walls are tiles, plaster, sheet or concrete drawn by one shader at world scale, streaked where rain runs. Rooms are furnished with `RoomKit`.
- **Decision:** all shops, brands and signs are invented; real place and road names stay (7GO and FamiWay stay as they are, the owner, 2026-12-22).
- **Decision:** Taipei's other blocks are 19 kinds of row (`CityStamps`), set out by `CityFabric`: drawn in full within 88 m, beyond that flat faces with the rows' own photographs (`tools/assets/city`), day and night. After a change to a row, photograph again.
- **Decision (what is drawn, KI-078):** a part has a full drawing to 32 m (23 m when it is heavy) and a simple one after that, the simple ones of a 26 m cell joined into one mesh; a thing throws the sun's shadow only as far as 20 times its height, at least 60 m (`DrawReach`); large opaque walls hide what is behind them from the renderer (`MeshKit.hides`). Nothing wider than 40 m and nobody alive or dead is ever hidden that way: Godot 4.2 guesses the depth of wide things wrongly. An occluder has at most 100 boxes: above 1,024 corners the engine can lock up while loading.
- **Supersedes:** the generic city boxes and the open packs' facades for WP-201.

### D-276 Settings and saves (WP-207)
- **Status:** ACCEPTED (checkpoint 0249) · **Date:** 2026-12-25
- **Decision:** one place holds the options' names, defaults and limits (`options_constants.gd`); each control acts and is written at once. Saves go to a new file that then takes the old one's place, and the one before is kept until it has. "Continue" goes on with the newest save, the autosave included.

### D-275 Items look like what they are (WP-200)
- **Status:** ACCEPTED (checkpoint 0249) · **Date:** 2026-12-25
- **Decision:** items are modelled in code (`tools/assets/items`) rather than taken from the open packs, whose flat colours and toy sizes did not fit beside the new people; one shared material; the icon is a picture of the model (`render_icons.gd`), never drawn by hand.

### D-274 Vehicles of our own (WP-202)
- **Status:** ACCEPTED (checkpoint 0249) · **Date:** 2026-12-25
- **Decision:** the kit cars were toys beside the new people and streets. Vehicles are built by `tools/assets/cars` with a near and a far version, placed by `VehicleModels`; a car that can be driven is the same model with its wheels apart.

### D-273 Three tiers of checks (WP-199)
- **Status:** ACCEPTED (checkpoint 0249) · **Date:** 2026-12-25
- **Why:** the full QA takes hours on this machine; most faults a package makes show in minutes if the right few checks run.
- **Decision:** `tools/qa/qa.sh quick` at every checkpoint (the rules that hold whatever changed, and the tests of what changed), `periodic` every fifth package or after a wide change (the full QA), `release` before a release (the bots, every place pictured, every region's performance).
- **Rule:** a fixed finding becomes a number read from a scene or material where it can, a picture check where it cannot.

### D-272 What a new player starts with (WP-198)
- **Status:** ACCEPTED (checkpoint 0249) · **Date:** 2026-12-25
- **Why:** the options screen saved its controls' first values over the real ones the first time it opened: ambience silent, look upside down, no v-sync. And with 2x MSAA the engine's screen-space effects lost nearly all soft light, so rooms by day were almost black; off and 4x are fine.
- **Decision:** the default is quick smoothing (FXAA), and 2x is no longer offered. An options file from before (no version number) has those values put right once, then keeps what the player chooses.
- **Also:** the sun's shadow bias is 0.03 (0.1 let daylight through roofs onto the top of walls).

### D-271 The game's people (WP-168)
- **Status:** ACCEPTED (checkpoint 0249), the owner's word on the pictures of 2026-12-24 · **Date:** 2026-12-25
- **Decision:** every character has a body of its own, built by `tools/assets/people/cast.py` and named in the asset catalogue; all share the clips in `assets/people/clips/`. The walker's four looks are picked once a body. Rifles are held in one hand until WP-203.
- **Decision:** the Zombie Apocalypse characters and the KayKit characters are deleted; one zombie file stays with the tools for its crawl.
- **Supersedes:** D-097's infected and survivor models.

### D-270 Where the open assets live (WP-179)
- **Status:** ACCEPTED (checkpoint 0248) · **Date:** 2026-12-24
- **Why:** the upload is 800 MB; the game needs a tenth of it, and the ten packages that use it must find the same files with the same names.
- **Decision:** `tools/assets/intake.py` is the only way in: a list says what is taken, how far it is thinned and for which package; running it again gives the same files. Models with pictures are `.gltf` with the pictures beside them (Godot writes a `.glb`'s pictures out again: twice the size). Flat-coloured packs have their colours on the vertices and one material: fewer draw calls, and they no longer read black.
- **Decision, people:** `tools/assets/people/cast.py` has one function a character: which parts, which colours, the face, the details on the clothes. The result is one mesh and one material on the packs' skeleton, 7,000 to 14,000 triangles, with their 24 clips. The owner sees every character before it goes in (D-267).
- **Rule:** what no package has used by the release comes out again.

### D-269 The mission bots, and what a load is (WP-197)
- **Status:** ACCEPTED (checkpoint 0247) · **Date:** 2026-12-24
- **Why:** each act's tests began from flags set by hand and called what a player would press. No test had carried one game from its start to its end, or gone back to an earlier save.
- **Decision, loading:** a load from play builds the region anew, as a load from the menu does (`CogitoSceneManager.reload_on_load`). Putting the state onto the running region would need every story director, area and person to rewind itself; one path for both is the one that is tested. It costs a loading screen after a death or a load. No save is written while a game is loading.
- **Decision, scenes left half-way:** they play again from their start with their mission (`MissionManager.restart`), not failed and begun.
- **Decision, markers:** `ObjectivePlaces` answers where an objective is: the live node, else its known place in Taipei, else the exit towards its region. The tracker looks again every second.
- **Decision, the journal:** two short missions between the acts (`a3_crossing`, `a3_roads`), a first step for Uncle Kao's errand and for the raid, and the missions under way at the top of the journal: the one chosen is on the screen and the map, and a save keeps it.
- **Decision, one key press:** whatever a key press opens does not also hear that press (the dialogue box, the car).
- **Limit:** the bot moves between spots without walking (the movement sweep's matter), puts down the dead by damage, and is given everyday supplies in Act 4; it does not judge pace or difficulty.

### D-268 The movement sweep and the world's edge (WP-196)
- **Status:** ACCEPTED (checkpoint 0246) · **Date:** 2026-12-24
- **Why:** the route tests walk set paths; players do not. Nothing checked where a body can get to, or that it can get back.
- **Decision, the sweeps:** the player's own physics step is called many times a frame from every spot it has reached (no copy of the movement code); each finding names the start, heading and action. The body is returned to where the physics server last saw it before each engine frame: a teleported kinematic body is swept across the whole way and its tests then look at half the city. test_eft_world_sweep runs at a constant step faster than the clock (`## QA_ARGS: --fixed-fps 60`); loads are waited for by the clock.
- **Decision, the game:** `WorldEdge` in every region: unseen walls at its bounds (their hits make no sparks), a cordon of barriers and chain-link round Taipei with gaps at the exit roads, and a rescue: in the water over the knees for 0.7 s, or below the world, the player is brought back to where they last stood on dry ground, out of breath, unhurt; a car likewise. Climbing out by ladders was the alternative; it needs steps modelled at every quay and does not cover falls.
- **Decision, collision:** MeshKit splits collision triangles longer than 40 m (the picture's stay): on faces hundreds of metres long the engine's distances are too coarse.
- **Decision, infected:** an agent making no headway for 0.8 s plans anew with close waypoints, steps back on the mesh if it was pushed off it, then goes along what blocks it, further each time. PopulationManager gives each spawned infected its own place.
- **Left to WP-168:** sliding feet and limbs through walls, checked on the new people.

### D-267 The new people, approved
- **Status:** ACCEPTED (after checkpoint 0245) · **Date:** 2026-12-24
- **Why:** shown today's models beside a mock-up from the modular packs (evidence/assets_1224/people_before_after.jpg), the owner said yes to replacing everyone.
- **Decision:** WP-168 builds every character from the packs and no longer waits for the style sheet. The owner sees the finished characters before they go into the game. The rest of the look (streets, materials, light) is still WP-167's to propose and the owner's to approve.

### D-266 Credited assets, and the people
- **Status:** ACCEPTED (after checkpoint 0245) · **Date:** 2026-12-24
- **Why:** the owner: packs that require a credit are no problem, use them if they are better. The owner also sent the two modular people packs.
- **Decision:** CC-BY assets are chosen on quality alone and entered in assets/licenses.json with their credit, which the credits screen shows. Non-commercial, no-derivatives and share-alike terms stay out. Ultimate Modular Men and Women are the candidate for every character in WP-167 and WP-168; the owner approves the look first (Gate B).

### D-265 The last asset round (WP-204 to WP-206)
- **Status:** ACCEPTED (after checkpoint 0244) · **Date:** 2026-12-24
- **Why:** the owner asked for everything useful at once, so no further manual work is needed after this round.
- **Decision:** the round is planned from a sweep of the whole game, not from the known issues alone (ASSET_CHECK.md). What it lacks after this is made in code; no package may wait on another download.
- **Corrects D-264:** two-handed gun clips exist, in the KayKit characters already in the project; WP-203 retargets them.

### D-264 The asset plan (WP-179, WP-167 to WP-169, WP-172, WP-186, WP-200 to WP-203)
- **Status:** ACCEPTED (checkpoint 0244) · **Date:** 2026-12-24
- **Why:** the owner sent the open-licence assets and asked for them to be checked and their packages queued once the polish packages in hand are finished.
- **Decision:** the quality plan (WP-196 to WP-199) first, then the intake and the packages in the order of the roadmap's asset plan. What needs no look approved (cars, firearms, items, holds) goes before the style sheet, so Gate B holds up as little as possible.
- **Found:** every automatic download is right; the browser downloads were missing, and so were decals. fetch_open_assets.py --missing asks only for those. No free rifle animation exists in the two libraries: the hold is made in code (WP-203). The car kit had been in the project all along: WP-202 never needed the download.

### D-263 The interaction and screen sweeps (WP-195)
- **Status:** ACCEPTED (checkpoint 0243) · **Date:** 2026-12-24
- **Why:** tests call objects directly (`interact(null)`), so an object no player can reach or use passes them. The coverage map (D-262) showed 90% of things named by no test.
- **Decision:** test_eft_interaction_sweep uses every interactable in every region through the player's interaction ray, prompt and input, and checks a result and that Escape gives the game back; test_eft_screen_sweep clicks every button on 14 in-game screens at its centre and checks the view does not turn behind a page. Set aside, and listed: switched off, not shown, moved by an earlier action, every action off here. An object out of reach mid-sweep is retried once in a fresh region. The self-check (three planted faults) runs in the full QA.
- **Fixes it led to:** store shelves without an interaction (109), survivors and the clerk on a layer the ray did not see, the household board behind the route map, notes under or on furniture and on top of each other, the Anhe cat, Songshan's boot inside its car, Taipei 101's upper shuttle cab through its hoistway walls, the lift call button's silence when the lift is there, the journal's hidden box over the pause menu, the view turning behind open pages.

### D-262 The coverage-first quality plan (WP-194 to WP-199)
- **Status:** ACCEPTED (checkpoint 0242) · **Date:** 2026-12-23
- **Why:** WP-192 and WP-193 found faults where nobody had looked. Before more sweeps, a map of what exists and what is checked.
- **Decision:** WP-194 the coverage map (done: COVERAGE_MAP.md, regenerated in each full QA); WP-195 the interaction sweep; WP-196 the movement sweep; WP-197 the mission bots; WP-198 the dense visual sweep; WP-199 findings into tests and three check tiers. This machine (2 cores, no GPU) does headless runs, stills and short clips with agent review; the full-story video and real-GPU pictures are for the owner's Mac.
- **Counting:** a test covers a thing when it names it; a picture when a shot-grid view within 25 m looks at it. Name matching is a floor: tests that reach things through helpers are missed.

### D-261 The visual audit (WP-193)
- **Status:** ACCEPTED (checkpoint 0241) · **Date:** 2026-12-23
- **Decision:** tools/qa/visual/ holds the audit's tools. The scene audit joins every full QA (about 3 minutes, counts in the stress log); the shot grid (about an hour), clips, turntables and UI sizes run before a release and after a visual change, followed by a review from someone who did not make the change. The Mac capture (`bash tools/qa/visual/mac_capture.sh`) gives real-GPU pictures for that review.
- **Fade:** RangeFade.enabled is false: the self-fade drew nothing on the software renderer (trees and lamps gone at High, their shadows left). It comes back only if the owner's Mac capture shows it working.
- **Findings not fixed** are KI-063 to KI-073 (the map-edge void from raised places, dark daytime interiors, wall-ceiling light leaks, the untextured art, the options layout and others).
- **Rollback:** each fix is separate.

### D-260 The deep bug hunt (after WP-187 to WP-191)
- **Status:** ACCEPTED (checkpoint 0240) · **Date:** 2026-12-23
- **Why:** the suite passed while the logs held errors no test failed on, and no test looked for leaks, save drift or input in an odd order.
- **Decision:** four tests join the suite (test_eft_leak_watch, test_eft_leak_watch_taipei, test_eft_save_roundtrip, test_eft_monkey; the monkey's seed is fixed at 1234, MONKEY_SEED explores others). Each was proven on a planted fault. A region change frees the old scene before the new one enters (loading_screen.gd). The menu key closes an open page (group eft_overlay_page) before it pauses, and closes the pause menu it opened. In tests, a wait lambda compares instance ids, never a node that a scene change frees.
- **Tools considered:** gdtoolkit (gdlint, run), Godot's language server (analyzer warnings, run), Godot's own monitors and orphan report (used by the leak watch). Not added: gdUnit4 and GUT (the suite's own runner already covers what they offer here), GodotE2E and godot-autosim (Python drivers and Godot 4.6+), RenderDoc and Tracy (need a GPU: the owner's machine).
- **Rollback:** each fix is separate; the tests can be dropped from test_plan.json.

### D-259 Painted hillsides (WP-191)
- **Status:** ACCEPTED (checkpoint 0239) · **Date:** 2026-12-23 · **WP-191 is complete.**
- **Finding:** the "grey walls" were hills, so the fix is a hillside, not a city card. Keelung is the only region with box hills in view of its roads.
- **Decision:** `assets/textures/Hillside/` (generated, project-owned) and `HillsideMaterial`; emission with the multiply operator so only the windows glow.
- **Not done:** the hills' flat tops (a ragged tree line) wait for the downloaded tree models (WP-179).
- **Rollback:** the old flat material is the fallback when the texture is missing.

### D-258 Smoothness (WP-190)
- **Status:** ACCEPTED (checkpoint 0238) · **Date:** 2026-12-23 · **WP-190 is complete.**
- **Hitches:** in Godot 4.2 the navigation map re-matches every free edge on each region change when its edge connections are on; Taipei's map has them off (TaipeiRegion, restored at exit). The three worst hitch sources found: that (fixed), and the soak's teleports into the tower (about 100 ms left, a test artefact: a lift streams floors one at a time).
- **Draw calls:** T101Elevators hides the cars when the player is outside the tower and over 45 m from its middle; InteriorCull gives fixtures, goods, furniture and detail an 80 m draw distance (Shell, signs and lights excluded).
- **Pop-in:** RangeFade on ChunkedMultiMesh cells, the site's props, route dressing litter and glass and interior meshes: FADE_SELF with margins on High, nothing on Low and Medium. Not measured on a GPU (KI-004).
- **Snags:** test_eft_snag_sweep; discovery notes by a road exit are placed on the region's side.
- **QA:** qa_full.sh runs Taipei's perf capture; tests can declare `## QA_TIMEOUT: <s>`.
- **Rollback:** per part.

### D-257 Motion and streets (WP-189)
- **Status:** ACCEPTED (checkpoint 0237) · **Date:** 2026-12-23 · **WP-189 is complete, with two parts moved on.**
- **Streets:** askew cars move out by (W cos a + L |sin a| - W) / 2 so their inner corner stays at a parallel car's; a kerb-mounted car rolls about its length so the kerb side rides up; if either meets something it parks plainly. Glass lies within the car's own band.
- **Feet:** playback already followed ground speed (HumanoidCharacter, WP-006); now × model_scale. Measuring the chibi clips' planted-foot speed was not reliable enough to retune clip_speeds; with WP-179's characters, measure by eye on renders.
- **Trees:** the cause is the cell-middle range (KI-053); the fix waits for lighter trees.
- **Rollback:** per part.

### D-256 Sound mix (WP-188)
- **Status:** ACCEPTED (checkpoint 0236) · **Date:** 2026-12-23 · **WP-188 is complete.**
- **Decision:** targets in AUDIO_CHECKLIST.md ("Loudness targets"). Voices and ambience beds are levelled to a target because the game plays them at one volume; infected, vehicles, music and the truck's tune keep their file level, because the game sets theirs in code, and only their peaks are fixed; short sounds are judged by peak, with a floor so no click is inaudible. A limiter at -2 dBFS after the gain (a saturated source overshoots again when re-encoded).
- **Guard:** `loudness.py check` in run_checks.sh; the report goes to .qa_logs (not imported).
- **Rollback:** the original files are in git.

### D-255 First-hour fixes (WP-187)
- **Status:** ACCEPTED (checkpoint 0235) · **Date:** 2026-12-23 · **WP-187 is complete.**
- **Kiosk news:** a feed of the story's own words (the voiced kiosk lines and the emergency bulletins), each shown from its story flag, newest first, three at a time.
- **Hit sounds:** body, head, kill and hurt synthesised by tools/audio/make_hits.py; their peaks are -0.6 to -1.0 dBFS after encoding, levelled with everything else in WP-188.
- **Wording:** sentence case for prompts, labels and hints; mission titles keep title case (they are chapter headings, like the 31 story missions); one-character ellipses; item counts as "Name ×N". Development notes (package, decision, milestone numbers) never reach a player. The voice script is exempt (the speech engine reads it).
- **Clean exit:** MissionManager stops its watchers in _exit_tree (a watcher and the inventory it counts held each other through a signal); the menu manager frees its input-map helper.
- **Rollback:** per part.

### D-254 Polish before new detail (WP-187 to WP-191)
- **Status:** ACCEPTED (checkpoint 0234) · **Date:** 2026-12-23 · **Owner's call.**
- **Context:** with every package waiting on the owner (D-248's gates), the owner asked for a brainstorm of quality details ("details are everything"), then: polish first, new things allowed but after.
- **Decision:** five polish packages, built in this order, one checkpoint each (WP-190 likely two): WP-187 first-hour fixes (kiosk news showing "[PLACEHOLDER]", stock hit sounds, prompt wording, a clean exit); WP-188 the sound mix (loudness targets and a check); WP-189 motion and streets (foot sliding, kerb cars, trees seeded by position); WP-190 smoothness (hitches, pop-in fades, a snag sweep with the player's capsule); WP-191 painted skylines. Each item's evidence was measured at 0233 and is in the doc.
- **New detail:** the doc's new ideas (48 buildable now) are registered as packages only after the polish, in the doc's order; D-230's freeze is relaxed for detail of that kind, not for new systems.
- **Owner items:** names still waiting on story input and the hands-on checks ride with the playthrough (Gate A).
### D-252 Taipei outer route dressing (WP-181)
- **Status:** ACCEPTED (checkpoint 0232) · **Date:** 2026-12-22 · **WP-181 is complete.**
- **Decision:** `TaipeiRegion.outer_roads()` gives each road's pieces lying wholly beyond 450 m (the road edge nearest the tower decides where the piece starts), Keelung Road whole; `outer_exclusions()` keeps the three exits (45 m) and the turn-offs to the night market, Anhe's lane, Anhe station and the lab's street (26 m) clear. RouteDressing adds its own junction, door, exit and container exclusions. Built after the sites and before the shader warm-up, outbreak only.
- **Why:** beyond 450 m Taipei's roads were empty while every other region showed the outbreak (R2-M1).
- **Rollback:** remove the call in TaipeiRegion._ready.

### D-251 Fewer null-mesh errors (WP-184)
- **Status:** ACCEPTED (checkpoint 0231) · **Date:** 2026-12-22 · **WP-184 is complete.**
- **Cause of the rest (after D-241):** nodes built off the tree (a floor, store, prefab or model built to be measured, then freed) never entered the tree, so HeadlessMeshKeeper never held their meshes; and the floor streamer freed a floor it had built on the worker thread but not attached (when the streamer closed mid-build).
- **Decision:** `HeadlessMeshKeeper.free_offtree(node)` takes the meshes off (MeshInstance3D, MultiMeshInstance3D; CSG hidden) and frees; tests use it in place of `free()` for off-tree builds. In the game, `T101FloorStreamer.discard(node)` does the same for an unattached floor: harmless on a real renderer.
- **Result:** 639 errors over the suite at 0225 to about 14; `run_checks.sh` warns above 50 so new ones are seen.
- **Rollback:** revert the calls to `free()`.

### D-250 Lighter evidence (WP-183)
- **Status:** ACCEPTED (checkpoint 0230) · **Date:** 2026-12-22 · **WP-183 is complete.**
- **Decision:** screenshots kept as evidence are JPEG at quality 85 when over 200 KB; PNGs with transparency stay PNG. `tools/checkpoint/evidence_jpeg.py` converts and updates the references in the project's text files. `make_checkpoint.py` prints the checkpoint's own evidence size, warning above 1 MB, and warns about PNGs over 200 KB anywhere in documentation/.
- **Result:** 186 images, 135.7 MB to 21.5 MB.
- **Why:** every checkpoint ZIP carried about 130 MB of PNG screenshots; the ZIP is what the owner downloads and uploads.
- **Rollback:** the PNGs are in git history.

### D-249 Save-path guard (WP-180)
- **Status:** ACCEPTED (checkpoint 0229) · **Date:** 2026-12-22 · **WP-180 is complete.**
- **Decision:** KI-011 (saves hold item resource paths) stays a rule, now enforced by `test_eft_save_paths`: it loads every save fixture under `tools/qa/fixtures/saves`, collects every `res://` path (dependencies plus a walk over the loaded values) and checks each exists; and it compares every item the ItemDatabase lists with `tools/qa/fixtures/item_paths.txt`.
- **Why:** the asset intake (WP-179) will add and replace files; a moved item file would silently empty a slot in every existing save.
- **Rule:** a new item adds its line to item_paths.txt; a moved or renamed item needs a path alias or save migration, then the list update, in the same change.
- **Rollback:** delete the test and the list.

### D-248 Studio review 2's packages
- **Status:** ACCEPTED (checkpoint 0228) · **Date:** 2026-12-22 · **Raised by:** the owner: "put all new items as proper work packages in the docs so we track correctly and then start doing everything that doesn't need me right now, then run the full QA".
- **Packages:** R2-H1 → WP-180, R2-M1 → WP-181, R2-M3 → WP-182, R2-L1 → WP-183, R2-L2 → WP-184 (Sprint 1, NOT STARTED, phases P25 and P27); R2-M6 → WP-185 (BLOCKED on the owner's Mac screenshots); R2-L3 → WP-186 (BLOCKED on WP-167, Gate B). R2-A1 (the download list) was done at 0227 and is part of WP-179's context.
- **Order:** WP-180, WP-183, WP-184, WP-181, WP-182, one checkpoint each, then the full QA with the first look sweep. The full QA due with 0230 (D-198) moves to the end of the sprint, at the owner's request.

### D-247 Studio review 2
- **Status:** ACCEPTED (checkpoint 0227) · **Date:** 2026-12-22 · **Raised by:** the owner: "run that full review prompt again making note of things that are still pending my asset download".
- **The review:** the doc `Escape from Taiwan: studio review 2` (the same panel and phases as review 1); findings in REVIEW_FINDINGS.md (R2-*).
- **Decided:** Sprint 1 next (it needs nothing from the owner). Waiting: the owner's playthrough, five frame times, the voice verdict and RF-28 (Gate A); the asset download (Gate B). Disagreements kept open: whether the dark interiors are real (real-GPU shots decide) and how much of the cartoon cast survives Gate B (the style sheet's comparison decides).
- **The download list** (`tools/assets/fetch_open_assets.py`): Poly Haven street-prop models (up to 24, glTF 1k), ambientCG stains, peeling paint, cardboard and fabric, Kenney Interface Sounds, and Freesound CC0 searches for city ambience and the infected's voices (Freesound needs a free account). Nothing else needs the owner: voice models, fonts and engine templates come from GitHub.

### D-246 Taipei 101's lifts and wind saved (KI-014)
- **Status:** ACCEPTED (checkpoint 0226) · **Date:** 2026-12-22 · **KI-014 resolved** (review 1's RF-24, moved forward from the backlog by the owner).
- **Found:** a load put every Taipei 101 lift back at its lowest stop and the 88F wind simulator back at "breezy". The time of day was already saved by the region's environment (test_eft_save_full).
- **What:** `T101Elevators` saves each public lift's floor (`lift_floors`; a lift moving when saved is restored at the floor it was going to) and parks them on load (`T101Elevator.park_at`: idle, doors shut, nothing queued). `T101Damper` saves `wind_level`. Both are static nodes of the Taipei region scene, so COGITO's scene state restores them by path; an older save without the keys loads as before.

### D-245 Outbreak dressing along the main roads (WP-169, stage 1)
- **Status:** ACCEPTED (checkpoint 0224) · **Date:** 2026-12-22 · **WP-169 stays BLOCKED for stage 2 (the style sheet's materials, WP-167/WP-179).**
- **Why:** outside Taipei's 450 m the outbreak barely showed: Songshan had no dressing and the other regions little (studio review 1, RF-12). The props already in the game (the cars, the scooter, litter) are enough for the layout; the look comes with the style sheet.
- **What:** `RouteDressing` (game/world/dressing/route_dressing.gd), given a region's roads (Rect2s) and exclusions: cars abandoned against the kerbs (both sides when a 6 m corridor still stays open, one side on a narrower road, none on a narrow one), scooters knocked over at the kerb, litter along both edges; nothing within 6 m of a junction, 20 m of an arrival, or 4.5 m of a door, exit or container; a box query skips anywhere the region already built. Seeded; colliders under the navigation geometry before the bake, so the navmesh steps round the cars.
- **Where:** Songshan (Minquan East and Dunhua North Roads), Keelung (the harbour road, Aisi Road; the freeway is jammed already), Tamsui (Zhongzheng Road, few cars), New Taipei (Yonghe, Zhulin, Nanshan and Jian 1st Roads).
- **Also:** Taipei's abandoned lane cars stood across their lanes (the car model is long in z and the yaw was swapped); they now run along them.
- **Stage 2:** the style sheet's grime, leaks and road wear (WP-167, WP-179); Taipei beyond 450 m along the WP-159 routes.

### D-244 The horde profile (WP-174, stage 1)
- **Status:** ACCEPTED (checkpoint 0223) · **Date:** 2026-12-22 · **WP-174 stays BLOCKED on the owner's number (stage 1 done).**
- **Profile (perf_0223_horde.md):** headless, 40 infected chasing cost about 10-12 ms of physics over an empty scene, spread over the humanoid's animation (~2.5), hit-zone areas (~1.9), body collision (~1.5), bone followers (~1.2), move_and_slide (~1.1), the navigation agent (~0.8), perception (~0.6) and the state machine (~0.3). Far infected (REDUCED) cost ~0.06 ms each. Headless timing varies by up to 3 ms between runs, so savings are judged by alternating rounds.
- **Kept:** an AIAgent (and an infected corpse) standing still on fixed ground (a StaticBody3D, not an AnimatableBody3D, no platform velocity) skips move_and_slide, checking the floor again every 20 frames; about 0.4 ms per 40 standing or dead. `AIAgent.rest_skip` turns it off for measuring.
- **Tried and undone:** animating far infected every 2nd or 4th frame: no saving the measurement could show.
- **Next:** the owner's frame time at the night-market raid. If it holds the target, WP-174 closes; if not, cuts across several parts, measured on the Mac.

### D-243 Voice direction (WP-171)
- **Status:** ACCEPTED (checkpoint 0222) · **Date:** 2026-12-22 · **WP-171 is TESTED: the owner's listening decides which directed lines stay.**
- **Why:** the four leads read every line at one pace (studio review 1, RF-14). Synthetic voices stay (D-231).
- **What:** `voice_lines.csv` has a new last column, `speed` (blank: the character's from voice_cast.csv; 0.6 to 1.6). Pauses come from punctuation in `tts_text` ("..." and full stops). `generate_voice.py` and `VoiceLibrary.line_hash` hash the line's own speed, so a blank one keeps every old hash. `--script-md` shows each line's direction in VOICE_SCRIPT.md.
- **Directed (24 lines):** Zhen slower at the bite, the fever, "You knew", the hospital badge, "So I'm the cure now", the last choice and the call home; Ah-Hui quicker when she scolds and slower over Jun's badge; Dr. Lin's confession and "you're the only person alive who might be" slower, the dose call quicker; Lulu's evidence broadcast and sign-off slower. Two directions that hurt recognition were undone.
- **Rollback:** blank the column (and the tts_text pauses) and run the generator.

### D-242 Containers made while playing (WP-164)
- **Status:** ACCEPTED (checkpoint 0221) · **Date:** 2026-12-22 · **WP-164 is complete; KI-029 resolved.**
- **Found:** COGITO's InventoryPlayerHud connected containers (group external_inventory) only when it started and after a load, so a container made later (the bag after a death, an outpost locker) opened nothing when searched, and freeing the open container left the screen holding a freed node.
- **What (inventory_player_hud.gd, marked EFT):** the HUD listens to the tree's `node_added` from entering the tree and connects each new container after its `_ready` (its group is set there). While a container is open the HUD watches its `tree_exiting`: the screen closes while the container is still valid; if the HUD itself has left the tree (a scene change; a level's nodes leave after the HUD), it only lets go. COGITO's behaviour for scene containers is unchanged.
- **Independent check (D-237):** pass with notes; fixed: the scene-change path, a HUD put back in the tree, a typed deferred argument; the test now runs the real death flow.

### D-241 Headless error noise (WP-178)
- **Status:** ACCEPTED (checkpoint 0220) · **Date:** 2026-12-22 · **WP-178 is complete; KI-041 resolved.**
- **Cause (a probe):** Godot 4.2's headless renderer keeps no dependency between a mesh and the render instances drawing it. A MeshInstance3D or CSG shape holding the last reference to its mesh frees the mesh first, then its instance; freeing the instance asks the freed mesh for its surface count, and the dummy storage prints `Parameter "m" is null`. A real renderer clears the instance's mesh when the mesh goes, so rendered runs and the game print none. Every district or Taipei 101 node freed printed one (unloading a region, rebuilding, the warm-up quads, COGITO's shader precompiler).
- **Fix, for QA runs only:** `HeadlessMeshKeeper` (tools/qa/headless_mesh_keeper.gd), added by the test runner and the soak runner when the display is headless, holds each mesh a MeshInstance3D or CSG shape uses and lets go a second after the node is gone; before quitting it takes the meshes off live nodes. `run_checks.sh` prints the count left over all tests: 625 at 0220, all from nodes freed without ever entering the tree (the keeper cannot see those). The game's code is unchanged.

### D-240 Export engine errors (WP-175)
- **Status:** ACCEPTED (checkpoint 0219) · **Date:** 2026-12-22 · **WP-175 is complete; KI-048 resolved.**
- **Found:** with Godot 4.2.2's release templates every BoneAttachment3D logs "Attempt to disconnect a nonexistent connection ... bone_pose_changed" (editor and project runs do not). They came from the infected's and guards' hit zones, the catalog's sockets, and the props the imported characters carry (the Quaternius and KayKit characters each have about ten: weapons, hats, capes, mostly hidden).
- **What:** `BoneFollow` (game/characters/bone_follow.gd): one per skeleton, on the skeleton's `pose_updated`, sets each follower's transform to its bone's pose (as a BoneAttachment3D does); a follower is a plain Node3D child of the skeleton with meta `bone_name`; hidden followers are not moved. `AssetCatalog.instantiate` turns each imported BoneAttachment3D into a follower with the same name, visibility and children. The build's smoke run lists engine errors by kind.
- **Left in the smoke log:** the headless renderer's null-mesh errors (KI-041; a windowed game has none) and one exit notice.

### D-239 Sprint toggle and the GUI scale (WP-173)
- **Status:** ACCEPTED (checkpoint 0218) · **Date:** 2026-12-22 · **WP-173 is complete.**
- **Why:** holding a key to sprint strains hands, and nobody had checked the screens at the largest GUI scale (studio review 1, RF-16).
- **Sprint:** InputBindings gains `sprint_toggle` (saved, reset), next to crouch and aim. When on, a tap starts sprinting and it holds until tapped again or Zhen stops moving (the player controller releases it when the move input ends). Controls → "Sprint toggles".
- **GUI scale:** the Options slider (0.25 to 1.5) multiplies the canvas scale, so at 1.5 a 16:9 window has an 853 x 480 canvas. The inventory (laid out for 720) and the journal (96 below the top, 489 tall) reached past it. `UIFit` (game/ui/ui_fit.gd): `fit_full` lays a full-screen root out on a larger rectangle and scales it down; `fit_box` scales a placed box down and moves it inside. Only what would not fit shrinks, and only as far as needed; at GUI scale 1 nothing changes. The inventory refits as its container column opens or closes.

### D-238 The routes not taken (WP-177)
- **Status:** ACCEPTED (checkpoint 0217) · **Date:** 2026-12-22 · **WP-177 is complete.**
- **Why:** five ways out and ten endings, but the end card showed only the one reached, so a player could not tell there was more (studio review 1, RF-17).
- **What:** after the epilogue cards (Zhen's mother last), a page "The other ways out" lists every route from `Routes.ids()` with "taken: the good ending", "taken: the bitter ending" or "not taken", and "Each way out has a good and a bitter ending." It names routes only; no spoilers of what each holds. Nothing is unlocked or saved (a gallery is out of scope).

### D-237 The independent check (WP-176)
- **Status:** ACCEPTED (checkpoint 0216) · **Date:** 2026-12-22 · **WP-176 is complete.**
- **Why:** the same AI writes the game and its tests, so its blind spots repeat (studio review 1, RF-19): KI-051 (Taipei's walls) and KI-034 (wear) passed tests written with the code.
- **What:** AI_SESSION_PROTOCOL step E.8. Before a **P0** package, or one that changes a player journey (story flags, region travel, saves, items, death), is marked COMPLETE, a fresh subagent with only the package file, the diff and the test logs marks each acceptance criterion proven, unproven or contradicted, walks one journey the change touches, and lists what is untested. Findings are fixed or recorded as KIs first. The report goes in the package's DEVELOPMENT_LOG entry under "Independent check". Without a subagent, the session re-reads the work as an outsider and says so. The template's completion record asks for it.
- **First use (WP-163):** pass with notes. It found two known-issue numbers used twice (fixed: KI-051, KI-052; test_eft_records now fails on a reused number), starting inventory slots still shared, silent skips in test_eft_shared_state (now strict), and the per-instance rule missing from TECHNICAL_ARCHITECTURE (written, with the audit's write sites and verdicts).

### D-236 The play log (WP-162)
- **Status:** ACCEPTED (checkpoint 0215) · **Date:** 2026-12-22 · **WP-162 is complete.**
- **Why:** tuning (WP-166) needs numbers from the owner's runs, not memory (studio review 1, RF-05). A measurement tool (D-230).
- **What:** `PlayLog` (autoload) writes `user://playlogs/<date-time>.jsonl` from each new game (or a game continued from the menu): `new_game` (mode, difficulty, version), `region`, `act_end` (a1_done, a2_done, a3_done), `mission_done`, `mission_failed`, `death` (region, place, cause, by), `save`, `load`, `ending` (route, good, score; from EndCard), `to_menu` and `quit` (last region and place). Each line carries play seconds: counted while a player is in the world and the game runs, at most 0.25 s a frame (a region's build blocks for seconds). It follows the scene manager's current player. Nothing leaves the computer.
- **Options:** Accessibility → "Keep a play log" (on by default; reset turns it on) and "Open the play-log folder". On a Mac: `~/Library/Application Support/Godot/app_userdata/Escape from Taiwan/playlogs/`. FULL_GAME_TEST_PLAN section 8 asks for the run's file.

### D-235 The shared-state audit (WP-163)
- **Status:** ACCEPTED (checkpoint 0214) · **Date:** 2026-12-22 · **WP-163 is complete; KI-052 found and resolved.**
- **How:** `test_eft_shared_state` loads every .tres under res://game and the inventory and wieldables modules (302), records their stored properties, runs ordinary play in story mode (eat, heal, wield and wear a bat, reload and fire a pistol, let the world run, save and load) and compares. framework and taipei101 resources (settings and level data) are left out: loading them all exceeded the test's time.
- **Found (KI-052):** `game/player/eft_player_inventory.tres` is local to scene, but Godot copies a resource's arrays by reference, so every player instance shared one slot array: a New Game after playing, without quitting, began with the last game's items (10 in the test). Fix: `InventoryPlayer._enter_tree` takes a deep copy before anything binds to it.
- **Checked and clean:** weapons (WP-160); mission definitions keep no progress (MissionManager holds it); loot containers make their own inventories; the equipment makes its own data; a melee weapon's spray charges live on its copy (now warned if ever shared); `is_being_wielded` is written only on COGITO's demo flashlight among shared items, which the game does not use.

### D-234 The frame-rate readout (WP-161)
- **Status:** ACCEPTED (checkpoint 0213) · **Date:** 2026-12-22 · **WP-161 is complete.**
- **Why:** no frame rate has been measured on a real GPU (KI-004), and the Mac build cannot show one: DevTools' overlay is off in release exports. A measurement tool, allowed under the feature freeze (D-230).
- **What:** `FrameTimeOverlay` (an autoload CanvasLayer at layer 120) shows "60 fps · avg 16.4 ms · worst 22.1 ms": frames per second and the average and worst frame of the last second, refreshed four times a second, top right (subtitles are at the bottom). `Accessibility.show_frame_rate` (saved; off by default; reset clears it); the Accessibility tab's "Performance" switch. Hidden, it does not measure.
- **The five places** (FULL_GAME_TEST_PLAN section 8): Xinyi Rd facing Taipei 101, Taipei 101's lobby, the night market, the night market raid (a horde), outside at night in the rain; plus the Mac's model, resolution and graphics preset.

### D-233 Open-licence assets first where they are better
- **Status:** ACCEPTED (after checkpoint 0211) · **Date:** 2026-12-22 · **Raised by:** the user: "if we can find open sourced replacements that are better than we can make with AI let's prioritize those"; the user will download and upload what the workspace cannot reach.
- **Rule:** for every asset need, a free open-licence asset that beats the AI-made one is used first. CC0 is preferred; another licence only if it allows commercial use, and it is recorded in assets/licenses.json with its credit. No paid assets. AI makes what no open asset covers (voices for this script, the game's own signage and buildings).
- **Getting them:** the workspace reaches only package registries and GitHub (KI-019). `tools/assets/fetch_open_assets.py` (Python 3, no extra packages) downloads the CC0 candidates on the owner's computer and zips them with a MANIFEST.json (URL, licence, SHA-256 per file); it lists the packs that need a manual click. The owner could instead allow the hosts in claude.ai's Settings > Capabilities.
- **Candidates (all CC0, as their pages state):** Quaternius Universal Base Characters (adult base bodies, Regular proportions) and Universal Animation Library 1 and 2 (one humanoid rig; UAL 2 has zombie locomotion); ambientCG and Poly Haven materials and HDRIs; Kenney Impact Sounds and RPG Audio.
- **Packages:** WP-179 (intake: licences, import, renders) added, BLOCKED on the upload; WP-167 (style sheet) now compares open candidates with code-made ones and waits on WP-179; WP-168 (characters), WP-169 (dressing materials) and WP-172 (sounds) prefer the open assets.
