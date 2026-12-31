class_name RegionWeather
extends RefCounted
## WP-093 stage 4 (D-182): the story clock and the weather in every region, not only Taipei.
## Every region scene uses Taipei 101's lighting (T101Lighting), which already reads a Weather for its sun, sky and
## haze, and every region's roads use the shared library materials the weather wets. What the other regions lacked:
## - a Weather node (rain round the camera, wet streets, puddles on their own roads, the rain's sound);
## - a running clock: their lighting's day/night cycle was off, so time stood still outside Taipei (survival ran on
##   its fallback day, the sky never changed).
## [method setup] gives a region both, in story mode only, as TaipeiRegion does (the same switch,
## TaipeiRegion.story_clock, which the QA harness turns off). The weather carries over a journey with the clock
## (RegionManager.carried_weather).

const PUDDLE_DY := 0.036   # puddles over the ground, as Taipei's (XinyiSouthBuilder.PUDDLE_Y)


## Adds the weather to [param region] (a child of the region scene's root) with puddles over [param puddles]
## (Rect2 in x/z) at ground height [param ground]; starts the root's lighting on the story clock. Null outside story mode.
static func setup(region: Node3D, puddles: Array, ground: float) -> Weather:
	if !GameMode.is_story():
		return null
	var root : Node = region.owner if region.owner else region
	var w := Weather.new()
	w.name = "Weather"
	w.running = TaipeiRegion.story_clock
	w.opening = false   # Taipei's scripted first evening is Taipei's
	region.add_child(w)
	if !puddles.is_empty():
		w.add_puddles(puddles, ground + PUDDLE_DY)
	if TaipeiRegion.story_clock:
		var lighting := root.get_node_or_null(^"Lighting")
		if lighting:
			lighting.set("day_length_minutes", TaipeiRegion.STORY_DAY_MINUTES)
			lighting.set("day_night_cycle", true)
	return w
