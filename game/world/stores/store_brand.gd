class_name StoreBrand
extends Resource
## A convenience-store chain as data (WP-113, D-035). The store kit (WP-033) builds any store from a
## StoreBrand, so swapping the resource re-brands a store without code changes. Brand rules:
## documentation/project/CONVENIENCE_STORES.md section 2.4 (original identities only).

enum SignStyle { STRIPES, AWNING }

## Area names used by the store kit and loot (WP-033).
const AREAS : Array[StringName] = [&"drinks", &"fresh", &"snacks_household", &"counter", &"back_room", &"parcel_shelf"]

@export var id : StringName
@export var display_name : String
## Chinese name shown on signs (baked into the sign texture).
@export var display_name_zh : String
@export var slogan : String
@export var slogan_zh : String

@export_group("Palette")
@export var primary : Color
@export var secondary : Color
@export var accent : Color
@export var base : Color

@export_group("Materials")
@export var wall_material : Material
## Facade band: chevron stripes (7GO) or wave band (FamiWay).
@export var band_material : Material
## Only for [enum SignStyle] AWNING.
@export var awning_material : Material
## Illuminated sign face (emissive).
@export var sign_material : Material
@export var shelf_label_material : Material
@export var floor_material : Material
@export var ceiling_accent_material : Material

@export_group("Graphics")
@export var sign_style : SignStyle = SignStyle.STRIPES
@export var logo : Texture2D
@export var hours_sign : Texture2D
@export var posters : Array[Texture2D] = []
## Invented product labels for MultiMesh shelf fill.
@export var product_labels : Array[Texture2D] = []

@export_group("Lighting")
@export var light_color : Color = Color.WHITE
@export var light_energy : float = 1.0
@export var sign_light_energy : float = 1.0
## How far a powered store's glow is noticed at night (m); infected attraction later.
@export var exterior_glow_range : float = 30.0

@export_group("Audio")
## Door chime, original melody, under 4 s.
@export var chime : AudioStream

@export_group("Gameplay")
## Loot multiplier per store area (keys from AREAS).
@export var area_loot_weights : Dictionary = {}
## Weight multiplier per item tag (e.g. hot_meal, noodles, dessert, fresh) for store loot tables.
@export var food_focus : Dictionary = {}
## Name of the kiosk screen (WP-116): "GO Station", "FamiWay Hub".
@export var kiosk_name : String = ""
## Kiosk services offered (WP-116).
@export var kiosk_services : PackedStringArray = []
## 0-1: how much seating a layout gets.
@export_range(0.0, 1.0) var seating_density : float = 0.5
## 0-1: how tightly shelves are packed.
@export_range(0.0, 1.0) var shelf_density : float = 0.5


## Missing or invalid fields; empty = complete.
func validate() -> PackedStringArray:
	var errs := PackedStringArray()
	if id == &"" or display_name == "" or display_name_zh == "" or slogan == "":
		errs.append("%s: name, Chinese name or slogan missing" % id)
	for f in ["wall_material", "band_material", "sign_material", "shelf_label_material", "floor_material", "ceiling_accent_material", "logo", "hours_sign", "chime"]:
		if get(f) == null:
			errs.append("%s: %s not set" % [id, f])
	if sign_style == SignStyle.AWNING and awning_material == null:
		errs.append("%s: awning style without an awning material" % id)
	if product_labels.size() < 5:
		errs.append("%s: only %d product labels (5-10 required)" % [id, product_labels.size()])
	if posters.is_empty():
		errs.append("%s: no posters" % id)
	for a in AREAS:
		if !area_loot_weights.has(a):
			errs.append("%s: no loot weight for area %s" % [id, a])
	return errs
