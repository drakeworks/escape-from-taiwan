# Audio checklist (WP-092, D-175 to D-178; music and radio WP-094, D-192)

Every sound event in the game, where it comes from and what checks it. Use this list for a listening pass in a
playthrough: each row should be heard where the "Where" column says. Generated sounds are rebuilt by the scripts
under `tools/audio/` (seeded, so the same files come out each time); every audio folder is registered in
`assets/licenses.json` and checked by `test_eft_licensing`.

## Buses

| Bus | Sends to | Effects | Carries |
|---|---|---|---|
| Master | — | limiter: "Hold" (-3 dB), then "Top" (-1 dB) (WP-249) | everything |
| SFX | Master | — | the interface cues, the menus' button sounds, combat feedback, everything played through `Audio.play_sound` |
| Music | Master | — | the music director's loops, the end card |
| Voice | Master | — | dialogue voices, the radio (voices, the tone, the song), the mother's messages |
| Ambience | SFX | — | ambience beds, rain |
| AmbienceMuffled | Ambience | low-pass 700 Hz | the outside heard from indoors |
| World | SFX | reverb, set per space by AmbienceDirector; gives way by about 6 dB while the Voice bus sounds (WP-249) | footsteps, infected, weapons, cars, things in the world |

The options' Audio tab has a slider for SFX, Music, Voice and Ambience (Voice and Ambience added by WP-092). The SFX slider
therefore also scales ambience and the world; the Ambience slider sets the beds and rain on their own.

## How loud (WP-249, D-316)

Measured with `tools/qa/mix_meter.gd` on the running game, in LUFS; `tools/qa/probes/sound_probe.gd` prints the table for every situation, `test_eft_sound_mix` guards it.

| What | At his ear |
|---|---|
| Somebody speaking | -18 |
| A shotgun, a pistol | -13, -14 to -16 (the limiter holds them) |
| A blow, a heavy one; a swing | -17, -16; -25 |
| A groan, a growl, a snarl within 10 m; a scream | -15 to -18; -12 |
| Running feet of an infected within 10 m | -20 to -26 |
| His own steps: walking, running | -28 to -35, about -23 |
| A car idling, at full throttle; its horn | -26, -18; -10 |
| The street, a room; rain; a storm | -28 to -31; -24; -20 |
| The main menu's music | -25 to -27 |

**A new sound in the world** gets its level from `Ear` and not from `volume_db` alone: Godot adds the nearness first and cuts at `max_db` afterwards, so beside the ear every
`volume_db` is the same. `Ear.level(player, db)` for what stays where it is, `Ear.heard(player, db)` for what starts now (distance and walls), `Ear.follow()` ten times a second for
what goes on and matters behind a wall.

## Ambience and spaces (stage 1, D-175)

| Event | Sound | Where | Code | Test |
|---|---|---|---|---|
| Region bed | `Ambience/beds/city`, `harbour`, `airport` | Taipei and New Taipei; Tamsui and Keelung; Songshan | `AmbienceDirector.REGION_BEDS` | `test_eft_audio_ambience` |
| Site bed | `tunnel`, `hospital`, `lab`, `market` | below an MRT station; inside Xinyi Hospital or Nangang Lab; anywhere in the night market | `AmbienceDirector.SITE_BEDS` | same |
| Indoors | `interior` bed, the outside muffled | under a roof | `AmbienceDirector.under_roof` | same |
| Night layer | `night` | after dark | `AmbienceDirector` | same |
| Reverb by space | World bus reverb | outdoors, rooms, tunnels, halls | `AmbienceDirector.SPACES` | same |
| Rain | weather loop on Ambience | rain | `Weather` | `test_eft_weather` |

## Footsteps (stage 2, D-176)

| Event | Sound | Where | Code | Test |
|---|---|---|---|---|
| Player step | `Footsteps/<surface>_0..7`, no repeats | eight surfaces: concrete, asphalt, tile, metal, wood, dirt (grass, soil, gravel), water, carpet | `FootstepSurfaces`, `FootstepSurfaceDetector.surface_resolver` | `test_eft_footsteps` |
| Surface by face | mesh kit faces keyed by their material | Taipei 101, the safehouse, kit-built rooms and lifts | `MeshKit.mark_surfaces` | same |
| Surface by overlay | rugs, mats and other flat dressing | kit-built rooms | `MeshKit.overlays`, `FootstepSurfaces.overlay_at` | same |
| Puddle | `water` | in rain, on puddles | `Weather.puddle_at` | same |
| Vehicles and props | `metal` | standing on a car or a rigid body | `FootstepSurfaces.surface_of` | same |
| Landing | `Footsteps/<surface>_land` | a drop faster than 3.5 m/s | `EFTPlayer._on_landed_sound` | same |

## Infected (stage 3, D-177)

| Event | Sound | Where | Code | Test |
|---|---|---|---|---|
| Idle groan | `Infected/groan_0..7`, timed; each infected keeps to two or three takes of its own (big, a woman, young, old, wet) | wandering, idle, searching | `InfectedVoice` | `test_eft_infected_voice` |
| Scream | `scream_0..4` | on seeing the player (the scream that calls others) | same | same |
| Snarl | `snarl_0..5` | an attack | same | same |
| Growl | the snarls, lower (WP-249) | every 1.6 to 3.4 s while it hunts | same | `test_eft_sound_mix` |
| A crowd | two or three voices of a kind and two steps at once (WP-249) | near him | `InfectedVoice.AT_ONCE` | same |
| Hurt | `hurt_0..5`, at most every 0.6 s | taking damage | same | same |
| Death | `death_0..4` | dying | same | same |
| Steps | the surface's footsteps | walking and running, within 25 m, full detail only | same | same |
| Variant pitch | voice and step length | brute low and heavy, runner high and quick, crawler, patient | `InfectedSettings.voice_pitch`, `step_length` | same |

## Weapons, cars and interface (stage 4, D-178)

| Event | Sound | Where | Code | Test |
|---|---|---|---|---|
| Melee swing | `Weapons/swing_light_0..2`, `swing_heavy_0..2` | every swing | `WeaponAudio` | `test_eft_audio_feedback` |
| Melee hit (three takes each) | `hit_blunt`, `hit_sharp` (flesh by damage type), `hit_hard` (a car), `hit_wood` (doors, barricades) | every hit | `WeaponAudio.melee_hit_sound` | same |
| Block | `block` | a blocked attack | `WeaponAudio` | same |
| Spray | `spray` | the fire extinguisher | same | same |
| Shot (three takes each) | `shot_pistol` (gang and police pistols), `shot_shotgun`, `shot_flare`, `shot_pneumatic` (PVC cannon), `shot_slingshot`, `shot_speargun`, `shot_nailgun` | every shot | `WeaponAudio.SHOTS` | same (every ranged definition must have one) |
| Empty | `dry` | firing an empty weapon | `WeaponAudio` | same |
| Reload | `reload` | starting a reload | same | same |
| Shot impact | `ricochet` (the hard world), `impact_soft` | a shot that hits nothing alive | same | same |
| Hit confirmed | Kenney impact placeholders | a hit that did damage (body, head, kill), taking damage | `CombatFeedback` | `test_eft_combat_feedback` |
| Car starter, engine | `Vehicles/start`, then `engine` looped, pitched by speed and throttle | getting in with fuel and a working engine | `VehicleAudio` | `test_eft_audio_feedback` |
| Car door | `door` | getting in and out | same | same |
| Car crash | `crash`, louder the harder | a damaging contact; quieter, an infected run into (WP-061) | `DrivableCar.crashed`, `DrivableCar._ram` | same; `test_eft_vehicle_ram` |
| Car horn | `Vehicles/horn` | sprint while driving (WP-061) | `DrivableCar.honk` | `test_eft_vehicle_ram` |
| Panel | `UI/ui_open`, `ui_close` | the inventory, crafting and containers | `UiAudio` | same |
| Missions | `mission_start`, `objective`, `mission_done`, `mission_failed` | the mission manager's signals | same | same |
| Refusal | `refuse` | a pickup that is too heavy | same | same |
| Volume sliders | Voice and Ambience after Music in Options > Audio, applied at start-up | the options menu | `OptionsTabMenu._add_volume_sliders`, `OptionsConstants.EXTRA_VOLUMES` | same |
| Penglai guard's rifle | `Generated/rifle_shot` | the guard firing | `PenglaiGuard` | `test_eft_penglai_guard` |
| Menu buttons | the menus' button sounds | main and pause menus | COGITO menu controllers | manual |

## Music and radio (WP-094, D-192)

| Event | Sound | Where | Code | Test |
|---|---|---|---|---|
| Calm | `Music/calm` (D minor pad and electric piano, 72 bpm) | once now and then in the street with nothing near (3 minutes apart at least) | `MusicDirector` | `test_eft_music` |
| Tense | `Music/tense` (drone, heartbeat, tremolo) | an infected alerted within 40 m, or any within 12 m | same | same |
| Combat | `Music/combat` (drums, bass ostinato, 128 bpm) | an infected chasing or attacking within 25 m, a gunshot within 35 m; held 6 s | same | same |
| Safe | `Music/safe` (F major pad and music box) | in the safehouse or a claimed outpost | same | same |
| Ducking | the music 8 dB down | while anything plays on the Voice bus | `MusicDirector._mix` | manual (headless runs have no bus meters) |
| Emergency bulletin | `Music/ebs_tone`, then `kiosk.emergency_2` (voiced) or the text | the journal at 06:00-22:00 | `RadioSchedule`, `RadioPlayback` | `test_eft_music` |
| Midnight Taipei | Lulu's `radio.01`-`radio.10`, one at a time in order; `Music/radio_song` after `radio.06` | the journal at 22:00-03:00 once Lulu has answered | same | same |
| Mom's messages | `phone_mum.01`-`06` | as each arrives, and when chosen in the journal | `DiscoveryDirector`, `JournalPanel` | same |

## Loudness targets (WP-188, D-256)

`tools/audio/loudness.py` measures every sound (integrated loudness in LUFS, sample peak in dBFS) and the QA runs its `check` (run_checks.sh, "loudness"). `fix` gains a file outside its range (a limiter at -2 dBFS keeps the peak). No sample peak above **-1 dBFS** anywhere.

| Category | Files | Target | Levelled by `fix` |
|---|---|---|---|
| Voices heard in the room | `game/audio/voice/lines/<speaker>/` | -18 ±2 LUFS | yes |
| Voices through a radio, phone, loudhailer or speakers (voice_cast.csv `filter`) | same | -20 ±2 LUFS | yes |
| Ambience beds | `assets/Audio/Ambience/beds/` | -27 ±4 LUFS | yes |
| Other ambience; the garbage truck's tune | `assets/Audio/Ambience/` | -22 ±4; -9 ±3 LUFS | peaks only (the game sets their level) |
| Music | `assets/Audio/Music/` | -21 ±6.5 LUFS | peaks only |
| Infected | `assets/Audio/Infected/` | -8 ±4.5 LUFS | peaks only (3D, attenuated) |
| Vehicles | `assets/Audio/Vehicles/` | -14 ±9 LUFS | peaks only |
| Weapons, combat cues, footsteps, UI, Kenney | | peak only, with a floor (weapons -12, combat -8, footsteps -24, UI -24, others -30 dBFS) | gain to the floor |

Sounds under 0.4 s are judged by peak only. `tools/voice/generate_voice.py` levels a filtered voice again after its filter (-20 LUFS), so regenerated lines land in range.

**At 0236:** 520 files; 145 were outside before the pass (Commander Ko's lines -25 to -27 LUFS, the radio and speaker voices -22, 19 infected sounds and 15 weapon sounds clipping at 0 dBFS, the main menu's click peaking at -31 dBFS); after it, none.

## Still placeholders or missing (for the owner's listening pass)

- The confirmed-hit cues (`CombatFeedback.SOUNDS`) are still Kenney impacts; they read as markers, not as hits.
- Doors, switches and carried objects use COGITO's own sounds.
- Dialogue voices are generated by `tools/voice/generate_voice.py` (WP-142, D-107) on the Voice bus; a cast's recording pass would replace them.
- The music is our own synthesised composition (`tools/audio/make_music.py`): it sets the moods, but a composer's
  pass would make it memorable. The emergency bulletins after the first one are text only.
- All generated sounds are synthesised: good enough to place and balance, not final. A sound designer's pass can
  replace any file under the same name without code changes.

## The owner's sounds (WP-172, 0255)

The owner made 205 sounds with another chat and listened to each: 145 weightier hits, shots, swings, steps and infected voices in place of the old ones, and 58 sounds of Taiwan (`assets/Audio/Taiwan`, `assets/Audio/Ambience/*truck*`, `maidens_prayer*`): two garbage-truck tunes near and far, geckos, cicadas and how they stop, shutters, a wok, mahjong through a wall, moon blocks, the MRT's chimes. What they are made of: [AUDIO_SOURCES_WP172.md](AUDIO_SOURCES_WP172.md). The Taiwan sounds are put in their places by WP-217.

**Where they are (WP-217, 0256).** `game/systems/audio/near_city.gd` (NearCity, a child of AmbienceDirector):

| When and where | Sounds |
|---|---|
| Now and then, near by, by region, hour and rain (`ROWS`) | geckos, frogs, a dripping air conditioner, shutters in the wind, a scooter or a three-wheeler two streets off, a scooter's alarm, a door buzzer, firecrackers, temple drums, two vendors' tapes (window screens by day, rice dumplings by night) |
| At one spot, by hour and story (`PLACES`) | the camp's wok, frying, tea and mahjong; mahjong behind a wall in Anhe; the air conditioner of Lulu's studio; Zhen's rice cooker; the station's announcement for a train that will not come; the Watch's wooden fish and gong; Keelung's temple |
| By day, wherever there are trees | cicadas, which stop when something loud happens |
| Three nights in the story | the air-raid siren, very far off |
| On a roof of tin, in a typhoon | the rain, the wind |
| Things | the building's iron doors and their lock (`InteriorKit.iron`), the night market's shutters when they burst up, a scooter's engine and a starter that does not catch (VehicleAudio) |

The vendors' two calls are the game's own voices through `tools/audio/vendor_speaker.py`. Not in use yet: the claw machine, the moon blocks, the crossing's beep (WP-216, 0259), the ceiling fan (Class 3-2), the phones' warning, the near siren and its all-clear.

**The powers (WP-218, 0260).** Until 0260 they were silent: only the infected "heard" them. `tools/audio/make_powers.py` makes 47 sounds in `assets/Audio/Powers/`: the slipper (off the foot, thrown, turning in the air, four slaps each a tone higher along the chain, a temple's wooden fish that asks "...you?" when it sees the next one, caught, put on), the stool (Uncle Kao's three shouts in his own voice, the wind-up, the swing, four cracks of hollow plastic, the ground, set down again), the milk tea (ice in a shaker, the opening, three seconds of suction, the last slurp, the burst), the beehive (fuse, the rack landing, drums and gong streets away, the storm, whistles, bangs, its fall), and the five others. Played by `PowerFx.sound` on the World bus.
