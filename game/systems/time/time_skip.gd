class_name TimeSkip
## Skips in-game time in one place (WP-044, D-070): sleeping in the safehouse. The EnvironmentController
## clock moves on, then every node in the group "time_skip" gets on_time_skip(hours, real_seconds),
## where real_seconds is how long that much in-game time takes in play. Systems advance themselves the
## same way they do in their own update, so a skip is consistent: needs, fatigue, infection, status
## effects, the population's respawn clock, store fuel and spoilage.

const GROUP := &"time_skip"


## Returns the real seconds the skip stands for.
static func skip(tree: SceneTree, hours: float) -> float:
	if hours <= 0.0:
		return 0.0
	var real_seconds := hours / GameTime.hours_per_second(tree)
	var env := tree.get_first_node_in_group(&"environment_controller")
	if env and env.has_method("set_time_of_day"):
		env.set_time_of_day(fmod(float(env.time_of_day) + hours, 24.0))
	for n in tree.get_nodes_in_group(GROUP):
		if n.has_method("on_time_skip"):
			n.on_time_skip(hours, real_seconds)
	return real_seconds


## Hours from [param now] (0-24) until the clock next shows [param target] (0-24); a full day if equal.
static func hours_until(now: float, target: float) -> float:
	var h := fmod(target - now + 48.0, 24.0)
	return h if h > 0.01 else 24.0


static func clock_text(hour: float) -> String:
	var h := int(hour) % 24
	return "%02d:%02d" % [h, int((hour - floor(hour)) * 60.0)]
