# Controls

**Purpose:** the Escape from Taiwan control scheme: every input action, its default bindings and its group. It was settled in WP-002 (checkpoint 0007).

**Sources of truth:**
- `project.godot` holds the bindings (the input map).
- `game/core/controls.gd` (`EFTControls`) holds the groups and the documented gamepad sharing.
- `tools/qa/tests/test_eft_input.gd` checks the bindings against both.

**Adding an action:** add it to all three places and to this file; otherwise the test fails.

**Rebinding (WP-121, D-157):** the options menu's Bindings tab ("Controls") rebinds every gameplay and camera action, keyboard/mouse and gamepad, by group (Movement, Combat, Interaction, Screens, Quick slots, Camera). A key or mouse button another gameplay action has is refused, naming it; so is a gamepad button, except the pairs shared on purpose (`GAMEPAD_SHARED` below). "Reset all to defaults" restores the project's bindings. Options: crouch and aiming as toggles, the gamepad look sensitivity (0.5-2.0), head bob (comfort, 0-1; invert Y stays in the Gameplay tab). Saved at once to `user://input_bindings.cfg` (the `InputBindings` autoload, `game/systems/input/input_bindings.gd`) and applied at start-up.

**On-screen hints:** hints read the live binding through `InputLabels.key(action)` (`framework/input/input_labels.gd`), so they follow rebinding. Do not hard-code key names in UI text.

**Gamepad buttons** use Xbox names; Godot button indices are in brackets.

## Gameplay (first person)

| Action | Meaning | Keyboard / mouse | Gamepad | Behaviour exists? |
|---|---|---|---|---|
| `forward` `back` `left` `right` | Move | W S A D | Left stick | Yes |
| (look) | Look | Mouse | Right stick | Yes |
| `jump` | Jump; with an obstacle ahead, vault over it (0.6-1.1 m) or climb onto it (up to 1.8 m), WP-008 | Space | A (0) | Yes |
| `crouch` | Crouch | C, Left Ctrl | B (1) | Yes (hold) |
| `sprint` | Sprint | Left Shift | Left stick click (7) | Yes |
| `action_primary` | Attack / fire the held weapon (held down and let go: a heavy blow); with nothing in hand he strikes with his fists (WP-245) | LMB | RT | Yes (COGITO wieldables) |
| `action_secondary` | Aim down sights / block | RMB | LT | Yes (COGITO wieldables; ADS in WP-007) |
| `reload` | Reload | R | X (2), shared – see below | Yes (wieldables) |
| `melee` | Shove whoever is right before him, with anything or nothing in hand: it loses its footing and about 1.5 m of ground, no harm done; costs breath (WP-245, D-312) | V | Right stick click (8) | Yes |
| `throw` | Throw the selected throwable | G | RB (10) | WP-111 |
| `interact` | Use / activate (doors, switches, lift buttons) | F | X (2), shared | Yes |
| `interact2` | Pick up / carry; on a door: barricade (planks) or force open (crowbar), WP-010; on the safehouse bed: sleep, WP-044 | E | Y (3), shared | Yes |
| `power_use` | Cast the serum power (left hand) | Q | LB (9), tap | WP-105 |
| `power_cycle` | Next power / power wheel | Z | LB (9), hold | WP-105 |
| `flashlight` | Torch on/off: the one worn in the bag's Light place (on the wall by the flat's front door, another in Songshou station); no batteries; in the dark the infected see it from much further off (WP-246, D-313) | T | Y (3), shared | Yes |
| `inventory` | Inventory | Tab | Back (4), tap | Yes |
| `map` | Map | M | Back (4), hold | The map (WP-064): the region from above with Zhen, the roads out, the safehouse, outposts and the objective; Greater Taipei with each region's danger. M, Back or Escape closes it |
| `journal` | Journal / quests | J | Pause menu > Journal (each press turns the page, as J does; WP-157) | The journal's pages in turn: Standing (WP-055), Routes (WP-088), the Journal of notes, phones, voice messages, evidence and the radio (WP-070; the mouse is freed there), closed. Escape closes any page |
| `objective_marker` | Show / hide the objective marker | K | Options > Controls > Objective marker on screen (WP-157; the K toggle is saved too) | Yes (WP-039) |
| `menu` | Pause menu | Esc | Start (6) | Yes |
| `quickslot_1` `quickslot_2` `quickslot_3` `quickslot_4` | Quick slots | 1 2 3 4 | D-pad left (13), up (11), right (14), down (12) | Yes (COGITO hotbar) |

### Gamepad buttons shared by two actions (documented in `EFTControls.GAMEPAD_SHARED`)

| Button | Rule | Implemented by |
|---|---|---|
| X | `interact` when something is targeted, otherwise `reload` | COGITO default (already) |
| Y | `interact2` when something is targeted, otherwise `flashlight` | `Torch._press` (WP-246) |
| LB | tap = `power_use`, hold = `power_cycle` (power wheel) | WP-105 |
| Back | tap = `inventory`, hold = `map` | the map (WP-064) |

**Note:** until each rule is implemented, both actions fire on that button. Each implementing package must add the rule and a test for it.

## Menus and inventory screens

These actions are only used on menu and inventory screens, so they may share keys with gameplay actions.

| Action | Meaning | Keyboard / mouse | Gamepad |
|---|---|---|---|
| `ui_next_tab` / `ui_prev_tab` | Next / previous tab | E / Q | RB (10) / LB (9) |
| `inventory_move_item` | Move an item | LMB | B (1) |
| `inventory_use_item` | Use an item | RMB | A (0) |
| `inventory_drop_item` | Drop an item | – | Y (3) |
| (Godot `ui_*`) | Navigate, accept, cancel | Arrows, Enter, Esc | D-pad, A, B |

## Dialogue (WP-053)

| Action | Keyboard | Gamepad |
|---|---|---|
| Pick a reply | 1-9, or Up / Down and Enter / F | D-pad and A (`ui_up`, `ui_down`, `ui_accept`) |
| Continue a line | Enter or F | A |
| Leave the conversation | Esc | B (`ui_cancel`) or Start (`menu`) |

## Driving (WP-057)

Driving reuses the gameplay actions; it adds none. The scooter (WP-060) is ridden with the same actions ("Ride"):
it steers less the faster it goes, its brakes are gentler, and an infected that reaches it at low speed pulls the
rider off.

| Action | While driving |
|---|---|
| `interact` | Get in (looking at the car) / get out |
| `forward` | Throttle |
| `back` | Brake, then reverse once nearly stopped |
| `left` / `right` | Steer |
| `jump` | Handbrake |
| `sprint` | Horn: a loud noise that carries 45 m (WP-061) |

Mouse and right-stick look stay free. Weapons and powers are off while seated.

## Camera extras

| Action | Meaning | Keyboard / mouse | Gamepad |
|---|---|---|---|
| `free_look` | Hold to look around without turning the body | Left Alt | – |
| `zoom_in` / `zoom_out` | Orbit camera zoom (free roam) | Mouse wheel | – |

## Developer keys

**The test menu (WP-233)** has everything for trying the game out, to be clicked: the story's chapters, places in every region, Zhen, the infected, time and weather, the view, and a report of something wrong. No F key is needed for any of it:

| To do | Keys | Or |
|---|---|---|
| Open or close the test menu (`dev_menu`) | The key left of 1: `` ` `` or `~` (American keyboard), `§` or `±` (European Mac); Cmd+T | "Test menu" in the pause menu and at the foot of the title |
| Report something wrong (`dev_report`) | B, or Cmd+B | "Something's wrong" in the test menu |
| Free camera (from the menu's View page) | W A S D and the mouse; Space up, C down; Shift faster; the wheel sets the pace; F: Zhen comes here; Esc back | |

A report is one file, `EFT-report-<date>.zip`, on the desktop (and in `reports` in the game's data folder): the picture, the exact spot, the mission, the state of the game, a save from that moment. Beginning from a chapter uses save slots of its own (`test`, `test_autosave`); the player's saves are not touched. The chapters are saves the campaign's bots made: `tools/qa/bots/make_chapters.sh` makes them again. All of it is off when `escape_from_taiwan/debug/enabled` is false.

The other developer keys are keyboard only, on F keys or N, and never on a gameplay key. They are active in free roam and the Taipei 101 showcase.

| Action | Meaning | Key |
|---|---|---|
| (WP-003) | Developer console | F1 |
| `dev_teleport` | Teleport panel (free roam) | F2 |
| (WP-003) | Debug overlay | F3 |
| `camera_toggle` | Cycle first person / third person / orbit (free roam and showcase only; story mode is first person) | F5 |
| `t101_time_next` | Next time-of-day preset | F6 |
| `t101_time_cycle` | Day/night cycle on/off | F7 |
| `t101_skip` | Fast-forward a lift ride | F8 |
| `dev_loot_reroll` | Reroll all loot containers (free roam) | F9 |
| `dev_noise_overlay` | AI debug overlay: a fading sphere per noise (WP-017), infected sight cones and awareness labels (WP-022); debug builds, any mode | F11 |
| `dev_god_mode` | God mode: the player ignores all damage (debug builds, any mode; WP-016) | F10 |
| `dev_console` | Developer console: help, tp, god, noclip, time, give, spawn, kill_all, mode, and commands other systems register (WP-003); off when `escape_from_taiwan/debug/enabled` is false | F1 |
| `dev_overlay` | Debug overlay: FPS, frame time, draw calls, objects, primitives, position, movement state, scene, floor, game mode (WP-003) | F3 |
| `dev_noclip` | Noclip flight (free roam) | N |

## Changes from the COGITO defaults (WP-002)

- **New actions:** `melee`, `throw`, `power_use`, `power_cycle`, `flashlight`, `map`, `journal`.
- **Crouch:** Left Ctrl added as a second key.
- **`free_look`:** bound to Left Alt (it had no binding).
- **Developer keys moved off gameplay keys:**
  - `camera_toggle`: V → F5, and its gamepad binding (right stick click) was removed;
  - time of day: T → F6, Y → F7;
  - lift skip: X → F8.
