class_name StoreLayout
extends Resource
## Data for one convenience store (WP-033, D-036). StoreBuilder turns a layout + StoreBrand into a
## StoreInstance. Local frame: the shop front is the plane z = 0 facing +Z (the street), the store
## extends to z = -depth, x runs from -width/2 to +width/2. Origin at pavement level.

## Stable id; loot container ids and seeds derive from it.
@export var store_id : String = "store"
@export var brand : StoreBrand
## Residential, downtown... informational, except &"night_market" (WP-124 stage 1, D-207): a store under a
## shophouse arcade. No canopy (the arcade covers the front), the sign lowered under the arcade ceiling, and heavy
## signage: two lit vertical blade signs, promo banners across the glass, a row of red lanterns.
## &"suburban" (WP-124 stage 2, D-208): a freestanding store on a car park: painted parking bays with wheel stops
## in front, steel bollards guarding the glass, and a tall pylon sign at the corner of its forecourt.
## &"harbour" (WP-124 stage 3, D-209): a harbour-front store in a shophouse block facing the quay road: a roller
## shutter half down over its front, typhoon boards over one window, salt stains along the foot of its walls,
## stacks of polystyrene fish boxes and a chest freezer selling ice by the door.
## &"station" (WP-152 stage 1, D-218): a store in a railway or MRT station's front, facing its plaza. No canopy or
## awning (the station's wall rises flush above it), the band on the header; coin lockers against the glass, an
## umbrella stand by the door, the station's dark train-times screen with a printed notice taped beside it, and an
## exit sign; no pavement seating and no scooter bays.
## &"service_area" (WP-152 stage 2, D-220): a freeway service area's store, freestanding on its car park: the
## brand's usual front, a bank of vending machines against the glass, the toilet block built on beside it with its
## sign, a picnic table by the door; no scooter bays.
@export var variant : StringName = &"residential"
@export_range(7.0, 11.0) var width : float = 9.0
@export_range(10.0, 16.0) var depth : float = 12.0
@export_range(3.2, 3.5) var ceiling_height : float = 3.3
## Depth of the staff/back room at the rear.
@export var back_room_depth : float = 3.0
## Shop-front door centre along x (from the centre line).
@export var door_x : float = 2.9
@export var door_width : float = 2.0
## Depth of the covered front (canopy or awning) over the pavement.
@export var front_depth : float = 1.6
## Adds a pavement slab under the covered front (for tests, or plots without a pavement).
@export var with_apron : bool = false
## Share of shelf product slots filled (1 = fully stocked; the outbreak state uses less).
@export_range(0.0, 1.0) var stock : float = 1.0
## Loot table per area (StoreBrand.AREAS). Missing areas get no containers.
@export var loot_tables : Dictionary = {}
## Seed for decoration choices (poster placement, missing stock).
@export var seed : int = 1
## Built inside another building's ground floor (WP-033b): no roof units.
@export var in_building : bool = false
## Downtown stores (WP-114) get the window seating corner whatever the brand's seating density.
@export var seating_corner : bool = false
## A shelf module (rows from the -x side, modules from the front, the two sides) whose lowest board is left empty, to be filled in the story
## (WP-258); where the board is: the store's meta "bare_shelf". -1: none.
@export var bare_shelf : int = -1

@export_group("Outbreak state")
## Stock share when built in the outbreak state.
@export_range(0.0, 1.0) var outbreak_stock : float = 0.35
## Share of loot containers already looted (empty, searched).
@export_range(0.0, 1.0) var looted_share : float = 0.35
## Shelf modules knocked over.
@export var fallen_shelves : int = 2
## How far the dead sliding doors are stuck open (0-1); 0.6 leaves a 1.1 m gap.
@export_range(0.0, 1.0) var stuck_door_open : float = 0.6
## Products scattered on the floor.
@export var litter : int = 40
