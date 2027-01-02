class_name InfectedSettings
extends AIBehaviourSettings
## Tuning for one infected variant (WP-021, D-043). Movement values come from AIBehaviourSettings;
## perception (WP-022/023) and attack (WP-024) values are stored here so variants are one resource.

@export_group("Variant")
@export var variant_id : StringName = &"walker"
@export var catalog_id : StringName = &"character.infected_base"
## WP-168: other looks for the same kind of infected; each body takes one of these or [member catalog_id] by chance.
@export var other_looks : Array[StringName] = []
@export var model_scale := 1.0
@export var tint := Color.WHITE
## Body collider (capsule); 0 = the scene's (1.7 m x 0.35 m). Crawlers are low enough to pass under
## obstacles that stop a standing body (WP-026).
@export var collider_height := 0.0
@export var collider_radius := 0.0

@export_group("Health and damage")
@export var max_health := 100.0
## Head: general multiplier and the bullet multiplier (headshots).
@export var head_multiplier := 1.5
@export var head_bullet_multiplier := 2.5
@export var limb_multiplier := 0.6
## Health removed by one hit that makes it stagger instead of flinch.
@export var stagger_damage := 25.0
## The same for quick blows by hand, which come one after the other and would hold it for good (WP-244); 0 = as above.
@export var stagger_quick_damage := 0.0
## A hit flagged to stagger (heavy melee) only staggers if it removed at least this much; brutes shrug
## off light staggering hits (WP-026). 0 = every flagged hit staggers.
@export var stagger_min_damage := 0.0
## A shove of his hands (WP-245) drives it this far of what it drives a walker; below 0.5 it does not lose its footing by it.
@export var shove_give := 1.0
## After a stagger no other for so many seconds (WP-244: heavy blows one after the other held a brute for good).
@export var stagger_rest := 0.0

@export_group("Regrowth (WP-074, D-115)")
## PB-7's regrowth: health back per second once nothing has hurt it for [member regen_delay] s
## (the trial patients); 0 = none.
@export var regen_per_sec := 0.0
@export var regen_delay := 4.0

@export_group("Attack (WP-024, D-046)")
## Swipe damage (blunt).
@export var attack_damage := 15.0
@export var attack_range := 1.4
## Seconds from one impact to the next attack's start.
@export var attack_cooldown := 1.6
## Seconds from the start of an attack to the hit check (the player can step out of reach).
@export var attack_windup := 0.6
## Seconds after the impact before it can move again.
@export var attack_recovery := 0.5
## Hit check: a sphere this big, this far in front of the body, at this height.
@export var attack_hit_radius := 0.6
@export var attack_reach := 1.0
@export var attack_height := 1.1
## Chance that an attack is a bite (damage type bite, infection exposure) instead of a swipe.
@export_range(0.0, 1.0) var bite_chance := 0.35
@export var bite_damage := 18.0
## Infection exposure per landed bite (consumed by WP-031).
@export var bite_exposure := 0.2
## Speed (m/s) a landed swipe pushes the target away with (brute, WP-026); 0 = none.
@export var attack_knockback := 0.0
## The weak moment after its own blow, landed or not (WP-250): for so many seconds it stands bent over, does not turn to him, takes spent_damage times the harm,
## and a heavy blow takes its footing even if it has just had it back. 0: none.
@export var spent_time := 0.0
@export var spent_damage := 1.6

@export_group("Perception (WP-022, D-044)")
@export var sight_range := 18.0
@export var sight_fov_deg := 110.0
## Noticed regardless of facing inside this distance (feels / hears breathing).
@export var sight_proximity := 1.5
@export var eye_height := 1.5
## Seconds between sight checks (each infected starts at a random phase).
@export var perception_interval := 0.2
## Awareness per second at full visibility; decay per second while unseen.
@export var awareness_gain := 1.4
@export var awareness_decay := 0.12
@export var suspicious_threshold := 0.3
@export var alerted_threshold := 0.8
## Visibility multipliers: crouching, sprinting, darkness (at daylight 0).
@export var crouch_visibility := 0.5
## WP-252: who has not noticed anybody yet sees one who crouches only this share as far.
@export var crouch_sight := 0.6
@export var sprint_visibility := 1.3
@export var dark_visibility := 0.35
## His torch in the dark (WP-246): the sight range grows by this for who sees its light, and by this for who looks into the beam.
@export var torch_sight := 1.6
@export var torch_dazzle := 2.0
## A beam on the back is noticed this near (m), awareness per second.
@export var torch_behind := 12.0
@export var torch_behind_gain := 0.35
## Hearing radius multiplier (NoiseListener.hearing) and the most awareness one noise can add.
@export var hearing := 1.0
@export var hearing_awareness := 0.6

@export_group("Behaviour (WP-023, D-045)")
## Seconds between path updates while chasing.
@export var chase_repath_interval := 0.4
## Seconds spent looking around at an investigated spot.
@export var investigate_linger := 3.0
## Noises below this confidence are ignored while calm.
@export var investigate_min_confidence := 0.2
## Search around the last known position for this long, within this radius.
@export var search_time := 10.0
@export var search_radius := 5.0
## Stop after a heavy hit (stagger) for this long.
@export var stun_time := 0.9
## Chasing stops this far from home (leash); 0 = no leash.
@export var leash_distance := 45.0
## Seconds without progress while chasing before path_blocked is emitted (door hook, WP-010/024).
@export var blocked_time := 1.5

@export_group("Group behaviour (WP-027, D-064)")
## Scream radius when it spots the player (alerts infected that hear it); 0 = silent (crawlers).
@export var scream_radius := 16.0
@export var scream_loudness := 0.9
## Seconds before the same infected can scream again.
@export var scream_cooldown := 20.0
## Sideways spread (m) of its chase path while far from the target, so a group fans out; 0 = none.
@export var flock_spread := 1.2
## Keeps this far from other infected while chasing far from the target.
@export var separation_radius := 1.6
## Navigation avoidance priority (0..1): higher pushes through, lower yields (brute > walker > crawler).
@export_range(0.0, 1.0) var avoidance_priority := 0.5

@export_group("Voice (WP-092)")
## The voice's pitch (InfectedVoice): below 1 deeper (the brute), above 1 thinner (the runner).
@export_range(0.5, 1.6) var voice_pitch := 1.0
## Metres between footsteps (a shuffle is short, a run long).
@export var step_length := 0.75

@export_group("Death")
## Seconds after death until the corpse stops blocking movement and weapons.
@export var collision_off_delay := 1.2
## Seconds the corpse stays before it is returned to its pool (or freed).
@export var corpse_time := 30.0
