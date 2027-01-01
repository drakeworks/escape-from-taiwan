class_name WeaponDefinition
extends Resource
## Data for one weapon (WP-018, D-048): melee and ranged (WP-019, D-057); throwables (WP-111) will use
## the same resource.

enum Kind { MELEE, RANGED, THROWABLE }

@export var kind : Kind = Kind.MELEE
## Catalog model (AssetCatalog weapon.* entry with grip/tip sockets).
@export var catalog_model_id : StringName = &"weapon.steel_pipe"
@export var two_handed := false
@export var damage_type : DamageInfo.Type = DamageInfo.Type.BLUNT

## How it is swung (MeleeMoves.STYLES, WP-244): swing, chop, knife, spear, poke, ram.
@export var style : StringName = &"swing"

## Stamina costs are against the player's 30-point stamina pool.
@export_group("Light attack")
@export var light_damage := 18.0
## Whole swing (s); the hit window is a fraction of it.
@export var light_time := 0.55
@export var light_stamina := 4.0
@export var light_stagger := false

@export_group("Heavy attack (hold)")
@export var heavy_damage := 32.0
@export var heavy_time := 0.8
@export var heavy_stamina := 10.0
@export var heavy_stagger := true
## Holding primary at least this long makes the release a heavy attack.
@export var heavy_hold := 0.35

@export_group("Hit")
## Fraction of the swing during which hits count.
@export var active_start := 0.3
@export var active_end := 0.65
## The same for a heavy blow: it is drawn back already while the button is held.
@export var heavy_active_start := 0.12
@export var heavy_active_end := 0.45
@export var reach := 1.6
@export var sweep_radius := 0.25

@export_group("Durability")
@export var durability := 60.0
@export var durability_per_hit := 1.0

@export_group("Block")
@export var can_block := true
## Fraction of blunt / sharp / bite damage from the front removed while blocking.
@export_range(0.0, 1.0) var block_reduction := 0.6
@export var block_stamina := 4.0
@export var block_durability := 1.0

@export_group("Secondary")
## What holding secondary does with a melee weapon (WP-110): block (can_block) or spray a cone.
enum Secondary { BLOCK, SPRAY }
@export var secondary : Secondary = Secondary.BLOCK
## Damage types the block stops (DamageInfo.Type); empty = blunt, sharp and bite.
@export var block_types : Array[int] = []
## Spray (fire extinguisher): cone length (m), half-angle, stun time (s), uses per item, noise (m).
@export var spray_range := 4.0
@export var spray_angle_deg := 30.0
@export var spray_stun := 3.0
@export var spray_charges := 6
@export var spray_noise := 10.0

@export_group("Noise")
## Radius of the impact noise (m) when a swing hits something.
@export var noise_radius := 7.0

@export_group("Ranged")
enum FireMode { HITSCAN, PROJECTILE }
@export var fire_mode : FireMode = FireMode.HITSCAN
@export var ranged_damage := 25.0
## Seconds between shots.
@export var fire_interval := 0.3
## Rounds per magazine (the item's charge_max).
@export var magazine := 10
## Inventory item loaded by reloading.
@export var ammo_item_id : StringName = &""
@export var reload_time := 1.5
## Reload by itself after the last shot when ammo is carried (slingshot).
@export var auto_reload := false
## Cone half-angle of the spread (degrees) from the hip and aiming down sights.
@export var spread_hip_deg := 3.0
@export var spread_ads_deg := 0.8
## Camera kick per shot (degrees up).
@export var recoil_deg := 1.5
## Field of view while aiming down sights; 0 = no ADS.
@export var ads_fov := 0.0
## Hitscan reach / projectile lifetime limit (m).
@export var max_range := 40.0
## Full damage up to falloff_start; linear down to falloff_min x damage at max_range.
@export var falloff_start := 15.0
@export_range(0.0, 1.0) var falloff_min := 0.5
## Noise at the muzzle per shot (m; 0 = silent) and at the impact point (m).
@export var shot_noise_radius := 20.0
@export var impact_noise_radius := 0.0
@export var projectile_speed := 30.0
## Shots per trigger pull, each with its own spread (WP-122 firework volley, WP-123 shotgun pellets).
@export var pellets := 1
@export_subgroup("On impact (WP-122)")
## A fire where a projectile lands (ThrowEffects.fire): radius (0 = none), damage per second, seconds.
@export var impact_fire_radius := 0.0
@export var impact_fire_dps := 0.0
@export var impact_fire_time := 0.0
## The fire is a flare: bright, red, and it draws infected (a lure; stronger at night).
@export var impact_flare := false
## Stuns an infected it hits (no brute: max health up to pin_max_health) for this many seconds.
@export var pin_time := 0.0
@export var pin_max_health := 150.0
## Leaves this item as a pickup where the projectile lands (a spear to recover).
@export var recover_item_id : StringName = &""
@export var projectile_gravity := 9.8
