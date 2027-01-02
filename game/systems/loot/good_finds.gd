class_name GoodFinds
extends RefCounted
## WP-251 (D-318): what waits where hardly anybody gets to. A container in one of [constant PLACES] holds one good thing more than its table gives
## ([constant TABLE]): a first aid kit, a serum vial, a stab vest, a box of rounds, a wad of notes. So that it pays to go up to the last roof, to the end of
## the tunnel, behind the locked door.

const TABLE := "res://game/items/loot_tables/good_find.tres"
## Container id -> what makes it hard to get to.
const PLACES := {
	&"apartment/3W/bedside": "a locked flat (its key is next door)",
	&"apartment/4E/wardrobe": "a locked flat (its key is in a bag downstairs)",
	&"apartment/5W/wardrobe": "a locked flat at the top (its key is a floor below)",
	&"mrt/train_cab_bag": "the cab of the dead train",
	&"mrt/tunnel_bag_1": "the far end of the tunnel",
	&"anhe/garage_camp_bag": "the camp on the garage's third deck",
	&"anhe/garage_car_3": "the garage's roof",
	&"anhe/walkup_roof_bag": "the walk-up's roof",
	&"hospital/8f_staff_locker": "the dark eighth floor of the hospital",
	&"hospital/8f_treatment": "the dark eighth floor of the hospital",
	&"lab/cold_2": "the lab's cold store",
	&"zhonghe/pump_house": "the pump house, past the yard",
	&"zhonghe_s/house_2": "the top floor of the gang's house",
	&"zhonghe_s/tunnel_cabinet": "the road tunnel",
	&"ts_pier_case": "the end of the pier",
	&"ts_fort_chest": "behind the fort on the hill",
	&"kl_fort_store": "the fort over the harbour",
	&"kl_hill_kitchen": "the top of the steps",
	&"kl_berth_bag": "the end of the berth",
	&"ss_hangar_locker": "the hangar across the runway",
}


static func has(id: String) -> bool:
	return PLACES.has(StringName(id))


## What lies there: [[item, how many]].
static func roll(rng: RandomNumberGenerator) -> Array:
	return (load(TABLE) as LootTable).roll(rng)
