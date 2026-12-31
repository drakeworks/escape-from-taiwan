class_name GameTime
## In-game time helpers (WP-115): one place for "in-game hours per real second" for systems that are not
## on the player (stores, world). The EnvironmentController's day length when its cycle runs, else the
## survival fallback (20 minutes per in-game day), like SurvivalNeeds.

const FALLBACK_DAY_MINUTES := 20.0


static func hours_per_second(tree: SceneTree) -> float:
	var env := tree.get_first_node_in_group(&"environment_controller") if tree else null
	var minutes := FALLBACK_DAY_MINUTES
	if env and env.get("day_night_cycle") and float(env.get("day_length_minutes")) > 0.0:
		minutes = float(env.get("day_length_minutes"))
	return 24.0 / (minutes * 60.0)


## True between 19:00 and 06:00 on the environment's clock (noon without one) (WP-122).
static func is_night(tree: SceneTree) -> bool:
	var env := tree.get_first_node_in_group(&"environment_controller") if tree else null
	var h := float(env.get("time_of_day")) if env and env.get("time_of_day") != null else 12.0
	return h >= 19.0 or h < 6.0


## True when world simulation should run (not paused, story mode).
static func running(tree: SceneTree) -> bool:
	return tree != null and !tree.paused and !GameMode.is_free_roam()
