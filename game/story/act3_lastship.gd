class_name Act3LastShip
## Act 3 ends (the bible's section 7, beat 6; WP-082 stage 1, D-146; written anew in WP-212). Mission a3_lastship, "The Blue
## Line", begun by Act3Keelung once "The Check" and "The Orient Star" are done: the harbour's speakers call the blue bands to
## the front of the line for the last ship (flag a3_ho_announce), and Zhen, who knows what the bands are, does something about
## it, or does not (a3_line_decided, a3_line_done: BlueLine). Then a3_done: act 3 is over and the route choice opens
## (Routes.COMMIT_FLAG).
## What the others still need was a round trip that ended the act; now they say it when Zhen next meets them ([method
## wait_and_say]): Boss Fei's price (a3_fei_price, Act3Keelung), Captain Chen's one more part (a3_chen_pump, Act3Tamsui),
## Amy Lo's runway (a3_amy_runway, Act3Director, Act4Songshan).

const MISSION := &"a3_lastship"
const RANGE := 5.0


## Runs beside [param director] (which has _say(steps) and is in the tree) until [param done_flag] is set or Act 3
## is over: while the mission is active and the player is within RANGE of [param npc], says [param line].
static func wait_and_say(director: Node, npc: Node3D, line: String, done_flag: String) -> void:
	var mm := director.get_node_or_null(^"/root/MissionManager")
	if mm == null:
		return
	# is_instance_valid first: this static loop outlives its director when the region unloads (a script error in
	# three tests before the check was added).
	while is_instance_valid(director) and director.is_inside_tree() and !mm.has_flag(done_flag):
		if (mm.is_active(MISSION) or mm.has_flag("a3_done")) and is_instance_valid(npc):
			var p := StoryKit.player(director.get_tree()) as Node3D
			if p and p.global_position.distance_to(npc.global_position) < RANGE:
				StoryKit.face(npc, p.global_position)
				await director._say([line])
				if !is_instance_valid(director) or !director.is_inside_tree():
					return
				mm.set_flag(done_flag, true)
				return
		var tree := director.get_tree()
		await tree.create_timer(0.4).timeout
