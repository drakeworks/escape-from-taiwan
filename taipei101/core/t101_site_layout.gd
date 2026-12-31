class_name T101SiteLayout
## Street and block layout around Taipei 101 (Xinyi District), in level coordinates
## (origin = tower centre, +X east, -Z north).
##
## Positions of named neighbours are converted from their published coordinates (V). Road centrelines and
## widths, block outlines and building footprints are estimated (E) to agree with those positions and with
## published addresses (e.g. the metro station under Xinyi Road south-west of the tower; Taipei 101 on the
## north side of Xinyi Road Sec. 5, between Shifu Road (west) and Songzhi Road (east)).

const SIDEWALK_HEIGHT := 0.15

## Roads: name -> {axis: "x" (runs east-west) or "z" (runs north-south), centre, width, lanes}
const ROADS := {
	"Xinyi Rd Sec. 5": {"axis": "x", "centre": 75.0, "width": 40.0, "lanes": 8},
	"Songshou Rd":     {"axis": "x", "centre": -125.0, "width": 28.0, "lanes": 6},
	"Shifu Rd":        {"axis": "z", "centre": -205.0, "width": 28.0, "lanes": 6},
	"Songzhi Rd":      {"axis": "z", "centre": 80.0, "width": 28.0, "lanes": 6},
	"Songren Rd":      {"axis": "z", "centre": 315.0, "width": 28.0, "lanes": 6},
	"Keelung Rd":      {"axis": "z", "centre": -520.0, "width": 40.0, "lanes": 8},
}

## Extent of the modelled area (metres from the tower).
const EXTENT := 700.0

## The Taipei 101 block (between the four roads above).
const BLOCK_101 := Rect2(-191.0, -111.0, 257.0, 166.0) # x, z, width, depth

## Podium (Taipei 101 Mall) footprint, E: west of the tower base, 5 storeys + roof.
const PODIUM := Rect2(-176.0, -82.0, 146.0, 124.0)
const PODIUM_HEIGHT := 31.5          # 5 x 6.3 m retail storeys (V storey height)
const PODIUM_ROOF_RISE := 7.0        # E: arched ruyi-inspired roof

## Main tower entrance plaza (east, toward Songzhi Rd) and the tower lobby door centre.
const TOWER_EAST_DOOR := Vector3(33.0, 0.0, 0.0)
const TOWER_SOUTH_DOOR := Vector3(0.0, 0.0, 33.0)
const MALL_SOUTH_ENTRANCE := Vector3(-100.0, 0.0, 42.0)
const MALL_WEST_ENTRANCE := Vector3(-176.0, 0.0, -20.0)

## Basement vehicle ramp (E): from Songshou Rd side down to B2.
const RAMP := Rect2(-140.0, -111.0, 9.0, 62.0)

## Named neighbours (V position from published coordinates; E footprint and massing details).
const NEIGHBOURS := {
	"Taipei Nan Shan Plaza": {"pos": Vector2(203, -84), "height": 272.0, "floors": 48},
	"TWTC Exhibition Hall 1": {"pos": Vector2(-285, -15), "height": 26.0, "floors": 4},
	"TWTC International Trade Building": {"pos": Vector2(-375, -86), "height": 142.9, "floors": 34},
	"Grand Hyatt Taipei": {"pos": Vector2(-290, -202), "height": 104.0, "floors": 27},
	"Taipei International Convention Center": {"pos": Vector2(-436, 26), "height": 49.0, "floors": 6},
}


static func road_rect(name: String) -> Rect2:
	var r : Dictionary = ROADS[name]
	if r["axis"] == "x":
		return Rect2(-EXTENT, r["centre"] - r["width"] * 0.5, EXTENT * 2.0, r["width"])
	return Rect2(r["centre"] - r["width"] * 0.5, -EXTENT, r["width"], EXTENT * 2.0)


## Blocks between roads (sorted road edges along each axis).
static func blocks() -> Array[Rect2]:
	var xs : Array = [-EXTENT]
	var zs : Array = [-EXTENT]
	for name in ROADS:
		var r : Dictionary = ROADS[name]
		var a : float = r["centre"] - r["width"] * 0.5
		var b : float = r["centre"] + r["width"] * 0.5
		if r["axis"] == "z":
			xs.append_array([a, b])
		else:
			zs.append_array([a, b])
	xs.append(EXTENT)
	zs.append(EXTENT)
	xs.sort()
	zs.sort()
	var result : Array[Rect2] = []
	for i in range(0, xs.size() - 1, 2):
		for j in range(0, zs.size() - 1, 2):
			result.append(Rect2(xs[i], zs[j], xs[i + 1] - xs[i], zs[j + 1] - zs[j]))
	return result


## Intersections (centres) of x-roads and z-roads.
static func intersections() -> Array[Vector2]:
	var result : Array[Vector2] = []
	for a in ROADS:
		for b in ROADS:
			if ROADS[a]["axis"] == "z" and ROADS[b]["axis"] == "x":
				result.append(Vector2(ROADS[a]["centre"], ROADS[b]["centre"]))
	return result
