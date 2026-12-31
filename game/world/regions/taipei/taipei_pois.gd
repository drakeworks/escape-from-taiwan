class_name TaipeiPOIs
extends RefCounted
## Points of interest in the Taipei region, used by free-roam teleports (WP-104) and the `tp <poi>`
## console command (WP-003).
##
## Positions are computed from the Taipei 101 specification (T101Spec etc.) rather than stored in a
## .tres file, so they follow any change to the tower data. Each entry:
## { id, label, pos: Vector3 (player origin, ~0.95 m above the floor), look: Vector3, keys: Array }.
## `keys` are T101FloorStreamer keys that must be built before the player is moved there.

## The starting safehouse balcony (WP-035, SafehouseInterior.START).
const SAFEHOUSE_POS := Vector3(-18, 10.3, 156.05)
## Lane A in front of the safehouse building (the WP-001 placeholder start).
const LANE_A_POS := Vector3(-40, 1.15, 150)


static func all() -> Array[Dictionary]:
	var list : Array[Dictionary] = []
	var y35 := T101Spec.elevation(35)
	var y88 := T101Spec.elevation(88)
	var y89 := T101Spec.elevation(89)
	var y91 := T101Spec.elevation(91)
	var y101 := T101Spec.elevation(101)
	var yb3 := T101Spec.elevation(-3)
	var foot := T101UpperFloors.STAIR_89_FOOT
	var run := roundi(T101Spec.storey_height(88) / T101Stairs.RISER) * T101Stairs.TREAD
	var s101 := T101UpperFloors.STAIR_101
	var lane := s101.position.x + 1.1
	var deck := T101Spec.SKYLINE_460_DECK
	list.append(_poi("safehouse", "Xinyi South – safehouse (4F balcony)", SAFEHOUSE_POS, Vector3(0, 10.3, 0), []))
	list.append(_poi("lane_a", "Xinyi South – Lane A", LANE_A_POS, Vector3(0, 1.15, 0), []))
	list.append(_poi("xinyi_rd", "Xinyi Rd Sec. 5", Vector3(-40, 1.0, 75), Vector3(0, 1.0, 75), []))
	list.append(_poi("anhe_lanes", "Anhe lanes (Daan) – Lane 78 from Keelung Rd", Vector3(-542, 1.15, 153), Vector3(-600, 1.15, 153), []))
	list.append(_poi("anhe_station", "Anhe lanes – Xinyi Anhe station exit 2", Vector3(-556, 1.15, 98), Vector3(-556, 1.15, 110), []))
	list.append(_poi("lab_gate", "Nangang lab – Penglai Biotech main gate, Songren Rd", Vector3(338, 1.15, -25), Vector3(360, 1.15, -25), []))
	list.append(_poi("lab_breach", "Nangang lab – the breach in the north wall", Vector3(457, 1.15, -100), Vector3(457, 1.15, -85), []))
	list.append(_poi("lab_dock", "Nangang lab – the loading dock", Vector3(428, 1.15, 30), Vector3(428, 1.15, -38), []))
	list.append(_poi("hospital", "Xinyi General Hospital – entrance", Vector3(-157, 1.15, 203), Vector3(-157, 1.15, 220), []))
	list.append(_poi("hospital_8f", "Xinyi General Hospital – 8F trial ward", Vector3(-150, 26.45, 229), Vector3(-160, 26.45, 229), []))
	list.append(_poi("night_market", "Linjiang night market – gate", Vector3(-541, 1.15, -10), Vector3(-600, 1.15, -10), []))
	list.append(_poi("market_camp", "Linjiang night market – survivors' camp", Vector3(-660, 1.15, -9), Vector3(-690, 1.15, -10), []))
	list.append(_poi("plaza", "Taipei 101 east plaza", Vector3(56, 1.0, 0), Vector3(0, 1.0, 0), []))
	list.append(_poi("mall", "Mall atrium 1F", Vector3(-120, 0.9, -20), Vector3(-100, 0.9, -20), ["P:1", "T:1"]))
	list.append(_poi("parking_b3", "Parking B3", Vector3(-60, yb3 + 0.9, 8.6), Vector3(-30, yb3 + 0.9, 8.6), ["K:-3"]))
	list.append(_poi("sky_lobby_35", "35F sky lobby", Vector3(T101Spec.CORE_HALF + 2.0, y35 + 0.95, 0), Vector3(30, y35 + 0.95, 0), ["T:35"]))
	list.append(_poi("observatory_89", "89F observatory", Vector3(foot.x, y89 + 0.95, foot.z - run - 1.2), Vector3(foot.x, y89 + 0.95, foot.z + 10.0), ["T:88", "T:89"]))
	list.append(_poi("deck_91", "91F outdoor deck (inside the door)", Vector3(0, y91 + 0.95, -9.0), Vector3(0, y91 + 0.95, -30.0), ["T:89", "T:91"]))
	list.append(_poi("floor_101", "101F", Vector3(lane, y101 + 0.95, s101.end.y - 1.0), Vector3(lane, y101 + 0.95, s101.position.y - 10.0), ["T:101", "T:102"]))
	list.append(_poi("skyline_460", "Skyline 460 roof terrace", Vector3(0, deck + 0.95, 4.5), Vector3(0, deck + 0.95, 20.0), ["T:101", "T:102"]))
	return list


static func get_poi(id: String) -> Dictionary:
	for p in all():
		if p.id == id:
			return p
	return {}


static func _poi(id: String, label: String, pos: Vector3, look: Vector3, keys: Array) -> Dictionary:
	return {"id": id, "label": label, "pos": pos, "look": look, "keys": keys}
