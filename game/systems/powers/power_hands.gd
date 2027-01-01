class_name PowerHands
extends ZhenArms
## WP-218 (D-291): Zhen's own two hands while he uses a power: they take the slipper off his foot and throw it, swing Uncle Kao's stool right round him,
## turn a cup of milk tea into a whirlpool, light the fuse and go to his ears. A child of the player's camera, made by the PowerCaster; nothing is drawn and
## nothing runs between two powers.
## - The arms (assets/powers/arm_r.glb, arm_l.glb) have a bone in every joint of every finger. A move ([constant MOVES]) is a list of keys for each hand:
##   where it is, how it is turned, what the fingers do ([constant POSES]); between two keys everything glides. The left hand's keys are written as if it
##   were a right one, and mirrored.
## - Whatever is in the hands hangs from the hand ([method hold]), or, for the stool, carries both hands with it ([constant GRIP]).
## - While they are up the weapon is put down (FPWeaponRig.put_down) and does not fire (meta "hands_busy" on the player).
## - Seen from outside (free roam's other cameras) it is his body that does all this (ZhenBodyArms), and what he holds is a thing in the world (WP-223).
## - They wear what Zhen wears (Clothing.look); a watch with the game's time on the left; the bandage over the bite on the right, in the story.

signal finished(move: StringName)

## The fingers: how far each joint is bent (degrees: knuckle, middle, tip), how far spread, how turned about itself; index, middle, ring, little, thumb.
const POSES := {
	&"relax": [[18, 22, 12, -3, 0], [24, 28, 16, 0, 0], [30, 32, 18, 3, 0], [34, 34, 18, 6, 0], [8, 8, 10, 0, 0]],
	&"open": [[-6, 4, 3, 3, 0], [-8, 4, 3, 0, 0], [-6, 6, 4, -3, 0], [-4, 8, 4, -8, 0], [-10, -6, -4, 10, 0]],
	&"fist": [[78, 92, 48, -6, 0], [82, 96, 50, -1, 0], [84, 96, 50, 5, 0], [84, 92, 48, 12, 0], [30, 28, 40, -4, 0]],
	&"point": [[2, 6, 4, -4, 0], [76, 94, 50, -1, 0], [82, 96, 50, 5, 0], [84, 92, 48, 12, 0], [32, 30, 38, -8, 0]],
	&"bar": [[62, 66, 34, -5, 0], [64, 70, 36, -1, 0], [66, 70, 36, 4, 0], [66, 66, 34, 10, 0], [26, 30, 26, -6, 0]],
	&"slab": [[10, 16, 14, 1, 0], [8, 16, 14, 0, 0], [10, 18, 16, -1, 0], [12, 22, 18, -3, 0], [34, 8, 6, -8, 20]],
	&"cup": [[16, 26, 16, 5, 0], [14, 26, 16, 0, 0], [16, 28, 18, -4, 0], [20, 30, 20, -10, 0], [12, 6, 10, 10, 0]],
	&"hold": [[34, 44, 30, 6, 0], [32, 46, 30, 0, 0], [34, 48, 32, -5, 0], [38, 48, 30, -11, 0], [26, 22, 18, 4, 14]],
	&"claw": [[-2, 48, 34, 6, 0], [-4, 50, 36, 0, 0], [0, 52, 36, -5, 0], [6, 50, 34, -12, 0], [4, 24, 30, 12, 0]],
	&"pinch": [[52, 46, 22, -3, 0], [58, 52, 26, 0, 0], [70, 74, 40, 3, 0], [76, 78, 42, 8, 0], [34, 22, 16, -10, 10]],
	&"two": [[4, 8, 5, -3, 0], [4, 8, 5, 2, 0], [80, 94, 50, 5, 0], [84, 92, 48, 12, 0], [34, 34, 40, -8, 0]],
	&"strings_a": [[44, 34, 18, 6, 0], [30, 30, 16, 0, 0], [48, 36, 18, -5, 0], [36, 30, 16, -12, 0], [22, 14, 10, 8, 0]],
	&"strings_b": [[24, 30, 16, 7, 0], [50, 34, 18, 0, 0], [28, 32, 16, -6, 0], [52, 34, 18, -13, 0], [10, 14, 10, 12, 0]],
	&"ear": [[4, 8, 6, -5, 0], [2, 8, 6, 0, 0], [4, 10, 6, 5, 0], [8, 12, 8, 11, 0], [6, 10, 10, -6, 0]],
}
## How long a move that waits for its power ("stay") waits at most (s).
const WAIT := 3.0
## Below the view, where every move begins and ends.
const AWAY := [Vector3(0.30, -0.78, -0.34), Vector3(-40, 10, -40), &"relax"]
## His fists up before him, and where their elbows are (WP-245).
const FIST_R := [Vector3(0.170, -0.235, -0.44), Vector3(44, 12, -60)]
const FIST_L := [Vector3(0.145, -0.215, -0.50), Vector3(40, 14, -58)]
const FIST_ELBOW := Vector3(0.40, -0.52, -0.06)
## Only the hands and what they hold are on this layer: a small light of their own reaches nothing else, so the slipper is seen on the darkest night.
const LAYER := 1 << 18
## The moves: "len" (s), per hand keys of [when, where (m, from the eye), turned (degrees), fingers, how: "" glide, "in" gathering speed, "out" losing it,
## "back" a little too far and back, "stay"], and where the elbow is. "R"/"L" missing: that hand stays away.
const MOVES := {
	# Down to his foot, up with the slipper, back beside the ear while the other hand picks out who is meant; and the arm comes over.
	&"slipper_raise": {"len": 0.70, "stay": true, "elbow": Vector3(0.44, -0.40, -0.06),
		"R": [[0.10, Vector3(0.27, -0.66, -0.42), Vector3(-30, 6, -30), &"slab", "out"], [0.30, Vector3(0.31, -0.18, -0.54), Vector3(66, 8, -2), &"slab", "out"], [0.44, Vector3(0.33, -0.12, -0.50), Vector3(92, 4, 10), &"slab", ""], [0.58, Vector3(0.355, -0.115, -0.45), Vector3(110, 0, 16), &"slab", ""], [0.70, Vector3(0.19, 0.00, -0.66), Vector3(22, 12, 4), &"slab", "in"]],
		"L": [[0.22, Vector3(0.28, -0.60, -0.40), Vector3(-10, 0, -60), &"point", ""], [0.42, Vector3(0.13, -0.155, -0.47), Vector3(6, 4, -48), &"point", "back"], [0.60, Vector3(0.13, -0.15, -0.48), Vector3(7, 4, -48), &"point", ""], [0.70, Vector3(0.24, -0.32, -0.44), Vector3(0, 0, -60), &"fist", ""]]},
	&"slipper_follow": {"len": 0.42, "elbow": Vector3(0.40, -0.42, -0.05),
		"R": [[0.05, Vector3(0.14, -0.04, -0.70), Vector3(-6, 18, -4), &"open", "out"], [0.17, Vector3(0.00, -0.24, -0.58), Vector3(-46, 32, -20), &"open", ""], [0.42, Vector3(0.12, -0.80, -0.40), Vector3(-60, 20, -30), &"relax", ""]],
		"L": [[0.30, Vector3(0.30, -0.78, -0.30), Vector3(-30, 0, -60), &"relax", ""]]},
	# WP-240, a thing thrown (Throwing): up beside his head and held there as long as he aims; the arm comes over; or down again.
	&"throw_raise": {"len": 0.28, "stay": true, "wait": INF, "elbow": Vector3(0.44, -0.40, -0.06),
		"R": [[0.28, Vector3(0.27, -0.16, -0.50), Vector3(72, 8, 6), &"hold", "out"]]},
	&"throw_follow": {"len": 0.46, "elbow": Vector3(0.42, -0.42, -0.05),
		"R": [[0.06, Vector3(0.17, -0.02, -0.66), Vector3(20, 14, 2), &"open", "in"], [0.18, Vector3(0.02, -0.24, -0.58), Vector3(-46, 30, -18), &"open", ""], [0.46, Vector3(0.12, -0.80, -0.40), Vector3(-60, 20, -30), &"relax", ""]]},
	&"throw_lower": {"len": 0.30, "elbow": Vector3(0.44, -0.40, -0.06),
		"R": [[0.30, Vector3(0.28, -0.80, -0.36), Vector3(-10, 8, -20), &"hold", "in"]]},
	&"slipper_reach": {"len": 0.16, "stay": true, "elbow": Vector3(0.40, -0.42, -0.02),
		"R": [[0.16, Vector3(0.25, -0.12, -0.60), Vector3(66, 6, -14), &"open", "out"]]},
	&"slipper_catch": {"len": 0.75, "elbow": Vector3(0.42, -0.42, -0.04),
		"R": [[0.0, Vector3(0.25, -0.12, -0.60), Vector3(66, 6, -14), &"slab", "stay"], [0.07, Vector3(0.29, -0.06, -0.46), Vector3(96, 0, -4), &"slab", "out"], [0.30, Vector3(0.27, -0.12, -0.54), Vector3(72, 6, -10), &"slab", ""], [0.44, Vector3(0.27, -0.13, -0.54), Vector3(68, 6, -10), &"slab", ""], [0.75, Vector3(0.24, -0.86, -0.36), Vector3(-30, 6, -26), &"slab", "in"]]},
	# A whirl of tea between his palms; drawn back; pushed out; held against the pull.
	&"vortex_raise": {"len": 1.95, "elbow": Vector3(0.40, -0.48, -0.10), "tremble": [1.0, 1.7, 0.0035],
		"R": [[0.22, Vector3(0.170, -0.185, -0.425), Vector3(36, 22, -74), &"cup", "back"], [0.42, Vector3(0.150, -0.150, -0.45), Vector3(48, 24, -60), &"cup", ""], [0.60, Vector3(0.170, -0.175, -0.42), Vector3(30, 20, -80), &"cup", ""], [0.74, Vector3(0.195, -0.130, -0.35), Vector3(58, 10, -48), &"claw", ""], [0.88, Vector3(0.130, -0.075, -0.60), Vector3(76, 6, -20), &"open", "in"], [1.20, Vector3(0.170, -0.115, -0.52), Vector3(70, 10, -26), &"claw", ""], [1.65, Vector3(0.185, -0.140, -0.47), Vector3(64, 12, -30), &"claw", ""], [1.95, AWAY[0], AWAY[1], &"relax", "in"]],
		"L": [[0.22, Vector3(0.170, -0.195, -0.425), Vector3(30, 20, -80), &"cup", "back"], [0.42, Vector3(0.170, -0.185, -0.42), Vector3(28, 20, -82), &"cup", ""], [0.60, Vector3(0.150, -0.150, -0.45), Vector3(46, 24, -62), &"cup", ""], [0.74, Vector3(0.195, -0.130, -0.35), Vector3(58, 10, -48), &"claw", ""], [0.88, Vector3(0.130, -0.075, -0.60), Vector3(76, 6, -20), &"open", "in"], [1.20, Vector3(0.170, -0.115, -0.52), Vector3(70, 10, -26), &"claw", ""], [1.65, Vector3(0.185, -0.140, -0.47), Vector3(64, 12, -30), &"claw", ""], [1.95, AWAY[0], AWAY[1], &"relax", "in"]]},
	&"vortex_burst": {"len": 0.80, "elbow": Vector3(0.44, -0.46, -0.08),
		"R": [[0.12, Vector3(0.10, -0.14, -0.62), Vector3(66, 14, -40), &"claw", "out"], [0.24, Vector3(0.42, -0.02, -0.56), Vector3(74, -26, 10), &"open", "in"], [0.48, Vector3(0.44, -0.03, -0.54), Vector3(74, -28, 12), &"open", ""], [0.80, Vector3(0.42, -0.80, -0.34), Vector3(-30, 0, -20), &"relax", "in"]],
		"L": [[0.12, Vector3(0.10, -0.14, -0.62), Vector3(66, 14, -40), &"claw", "out"], [0.24, Vector3(0.42, -0.02, -0.56), Vector3(74, -26, 10), &"open", "in"], [0.48, Vector3(0.44, -0.03, -0.54), Vector3(74, -28, 12), &"open", ""], [0.80, Vector3(0.42, -0.80, -0.34), Vector3(-30, 0, -20), &"relax", "in"]]},
	# Three sticks of incense to the fuse at his feet; a step back; both hands over his ears.
	&"hive_light": {"len": 2.95, "elbow": Vector3(0.42, -0.46, -0.02), "tremble": [1.22, 2.55, 0.0045],
		"R": [[0.24, Vector3(0.17, -0.17, -0.55), Vector3(16, 14, -68), &"pinch", "back"], [0.40, Vector3(0.18, -0.16, -0.53), Vector3(20, 14, -66), &"pinch", ""], [0.58, Vector3(0.10, -0.31, -0.74), Vector3(-34, 10, -50), &"pinch", ""], [0.74, Vector3(0.10, -0.315, -0.745), Vector3(-36, 10, -50), &"pinch", ""], [0.92, Vector3(0.24, -0.20, -0.48), Vector3(20, 6, -60), &"relax", "out"], [1.16, Vector3(0.345, -0.075, -0.235), Vector3(98, -20, -80), &"ear", "out"], [2.50, Vector3(0.340, -0.075, -0.235), Vector3(98, -20, -80), &"ear", ""], [2.95, AWAY[0], AWAY[1], &"relax", "in"]],
		"L": [[0.26, Vector3(0.115, -0.285, -0.56), Vector3(-4, 24, -46), &"pinch", "out"], [0.72, Vector3(0.110, -0.290, -0.57), Vector3(-6, 24, -46), &"pinch", ""], [0.90, Vector3(0.26, -0.22, -0.46), Vector3(26, 8, -60), &"open", "out"], [1.16, Vector3(0.345, -0.075, -0.235), Vector3(98, -20, -80), &"ear", "out"], [2.50, Vector3(0.340, -0.075, -0.235), Vector3(98, -20, -80), &"ear", ""], [2.95, AWAY[0], AWAY[1], &"relax", "in"]]},
	# The five that came with the virus. Both palms, with a brute's strength behind them.
	&"shove_push": {"len": 0.95, "elbow": Vector3(0.38, -0.46, -0.02),
		"R": [[0.16, Vector3(0.175, -0.185, -0.30), Vector3(66, 10, -34), &"claw", "out"], [0.25, Vector3(0.135, -0.080, -0.72), Vector3(84, 4, -10), &"open", "in"], [0.48, Vector3(0.140, -0.085, -0.69), Vector3(82, 4, -10), &"open", ""], [0.95, AWAY[0], AWAY[1], &"relax", "in"]],
		"L": [[0.16, Vector3(0.175, -0.185, -0.30), Vector3(66, 10, -34), &"claw", "out"], [0.25, Vector3(0.135, -0.080, -0.72), Vector3(84, 4, -10), &"open", "in"], [0.48, Vector3(0.140, -0.085, -0.69), Vector3(82, 4, -10), &"open", ""], [0.95, AWAY[0], AWAY[1], &"relax", "in"]]},
	# Hands to his mouth, and out with it.
	&"lure_call": {"len": 1.45, "elbow": Vector3(0.40, -0.50, 0.0), "tremble": [0.28, 1.05, 0.004],
		"R": [[0.24, Vector3(0.135, -0.215, -0.235), Vector3(58, 34, -72), &"cup", "out"], [0.34, Vector3(0.150, -0.200, -0.290), Vector3(54, 26, -66), &"cup", "back"], [1.05, Vector3(0.150, -0.200, -0.285), Vector3(54, 26, -66), &"cup", ""], [1.45, AWAY[0], AWAY[1], &"relax", "in"]],
		"L": [[0.24, Vector3(0.135, -0.215, -0.235), Vector3(58, 34, -72), &"cup", "out"], [0.34, Vector3(0.150, -0.200, -0.290), Vector3(54, 26, -66), &"cup", "back"], [1.05, Vector3(0.150, -0.200, -0.285), Vector3(54, 26, -66), &"cup", ""], [1.45, AWAY[0], AWAY[1], &"relax", "in"]]},
	# Two fingers to his temple: he listens.
	&"sense_listen": {"len": 1.60, "elbow": Vector3(0.44, -0.36, 0.02),
		"R": [[0.26, Vector3(0.300, -0.090, -0.260), Vector3(84, 26, -66), &"two", "out"], [1.20, Vector3(0.292, -0.084, -0.260), Vector3(86, 28, -66), &"two", ""], [1.60, AWAY[0], AWAY[1], &"relax", "in"]]},
	# A hand out over it, the fingers down like the bars of a puppeteer's cross: a jerk, and it is his.
	&"puppet_take": {"len": 1.70, "elbow": Vector3(0.40, -0.40, -0.04),
		"R": [[0.24, Vector3(0.120, -0.090, -0.62), Vector3(14, 6, -8), &"strings_a", "out"], [0.36, Vector3(0.120, -0.115, -0.63), Vector3(8, 6, -8), &"strings_a", ""], [0.46, Vector3(0.125, 0.010, -0.56), Vector3(30, 6, -6), &"strings_b", "out"], [0.72, Vector3(0.122, -0.030, -0.58), Vector3(20, 4, -12), &"strings_a", ""], [0.96, Vector3(0.126, -0.005, -0.57), Vector3(26, 8, -2), &"strings_b", ""], [1.24, Vector3(0.122, -0.030, -0.58), Vector3(20, 6, -8), &"strings_a", ""], [1.70, AWAY[0], AWAY[1], &"relax", "in"]]},
	# He looks at his own arm: the fist closes, and something green runs under the skin.
	&"regen_clench": {"len": 2.30, "elbow": Vector3(0.36, -0.52, -0.10), "tremble": [0.45, 1.55, 0.0025],
		"R": [[0.34, Vector3(0.170, -0.190, -0.44), Vector3(52, 40, -150), &"relax", "out"], [0.62, Vector3(0.165, -0.180, -0.43), Vector3(54, 40, -152), &"fist", ""], [0.95, Vector3(0.168, -0.184, -0.43), Vector3(54, 40, -150), &"cup", ""], [1.30, Vector3(0.165, -0.180, -0.43), Vector3(54, 40, -152), &"fist", ""], [1.75, Vector3(0.170, -0.186, -0.44), Vector3(52, 40, -150), &"open", ""], [2.30, AWAY[0], AWAY[1], &"relax", "in"]]},
	# WP-245, his own strength (BareHands). Both palms; or only the left, past what he holds in the right.
	&"push": {"len": 0.50, "elbow": Vector3(0.38, -0.46, -0.02),
		"R": [[0.05, Vector3(0.175, -0.200, -0.36), Vector3(62, 10, -34), &"claw", "out"], [0.11, Vector3(0.135, -0.105, -0.72), Vector3(80, 4, -12), &"open", "in"], [0.24, Vector3(0.140, -0.110, -0.70), Vector3(78, 4, -12), &"open", ""], [0.50, AWAY[0], AWAY[1], &"relax", "in"]],
		"L": [[0.05, Vector3(0.175, -0.200, -0.36), Vector3(62, 10, -34), &"claw", "out"], [0.11, Vector3(0.135, -0.105, -0.72), Vector3(80, 4, -12), &"open", "in"], [0.24, Vector3(0.140, -0.110, -0.70), Vector3(78, 4, -12), &"open", ""], [0.50, AWAY[0], AWAY[1], &"relax", "in"]]},
	&"push_off": {"len": 0.48, "elbow": Vector3(0.40, -0.44, -0.02),
		"L": [[0.05, Vector3(0.190, -0.220, -0.38), Vector3(58, 10, -34), &"claw", "out"], [0.11, Vector3(0.075, -0.105, -0.74), Vector3(80, 2, -14), &"open", "in"], [0.23, Vector3(0.080, -0.110, -0.72), Vector3(78, 2, -14), &"open", ""], [0.48, AWAY[0], AWAY[1], &"relax", "in"]]},
	# His fists: drawn back while the button is down (and for the wide one, on behind the shoulder), out, and up before him again.
	&"fist_draw_jab": {"len": 0.34, "stay": true, "wait": INF, "elbow": FIST_ELBOW,
		"R": [[0.12, FIST_R[0], FIST_R[1], &"fist", "out"], [0.34, Vector3(0.33, -0.17, -0.30), Vector3(58, -6, -50), &"fist", ""]],
		"L": [[0.10, Vector3(0.185, -0.235, -0.35), Vector3(50, 8, -60), &"fist", "out"], [0.34, FIST_L[0], FIST_L[1], &"fist", ""]]},
	&"fist_draw_cross": {"len": 0.34, "stay": true, "wait": INF, "elbow": FIST_ELBOW,
		"R": [[0.10, Vector3(0.205, -0.235, -0.35), Vector3(50, 8, -60), &"fist", "out"], [0.34, Vector3(0.33, -0.17, -0.30), Vector3(58, -6, -50), &"fist", ""]],
		"L": [[0.12, FIST_L[0], FIST_L[1], &"fist", "out"]]},
	&"fist_jab": {"len": 0.42, "stay": true, "elbow": FIST_ELBOW,
		"R": [[0.12, FIST_R[0], FIST_R[1], &"fist", "out"]],
		"L": [[0.06, Vector3(0.185, -0.225, -0.35), Vector3(46, 8, -58), &"fist", "out"], [0.145, Vector3(0.045, -0.105, -0.76), Vector3(6, 6, -14), &"fist", "in"], [0.20, Vector3(0.048, -0.110, -0.74), Vector3(6, 6, -14), &"fist", ""], [0.40, FIST_L[0], FIST_L[1], &"fist", ""]]},
	&"fist_cross": {"len": 0.42, "stay": true, "elbow": FIST_ELBOW,
		"R": [[0.06, Vector3(0.205, -0.225, -0.35), Vector3(46, 8, -58), &"fist", "out"], [0.145, Vector3(0.045, -0.100, -0.78), Vector3(4, 8, -10), &"fist", "in"], [0.20, Vector3(0.048, -0.105, -0.76), Vector3(4, 8, -10), &"fist", ""], [0.40, FIST_R[0], FIST_R[1], &"fist", ""]],
		"L": [[0.12, FIST_L[0], FIST_L[1], &"fist", "out"]]},
	&"fist_haymaker": {"len": 0.62, "stay": true, "elbow": Vector3(0.52, -0.34, -0.06),
		"R": [[0.05, Vector3(0.35, -0.15, -0.30), Vector3(56, -10, -46), &"fist", "out"], [0.155, Vector3(0.030, -0.095, -0.74), Vector3(2, 46, -8), &"fist", "in"], [0.26, Vector3(-0.130, -0.170, -0.60), Vector3(-10, 70, -10), &"fist", "out"], [0.58, FIST_R[0], FIST_R[1], &"fist", ""]],
		"L": [[0.12, FIST_L[0], FIST_L[1], &"fist", "out"]]},
	&"fist_down": {"len": 0.28, "elbow": FIST_ELBOW,
		"R": [[0.28, AWAY[0], AWAY[1], &"relax", "in"]],
		"L": [[0.28, AWAY[0], AWAY[1], &"relax", "in"]]},
	# The stool carries the hands (GRIP): snatched up, shaken at them, wound back to the right.
	&"stool_wind": {"len": 1.00, "stay": true, "tremble": [0.22, 0.60, 0.007],
		"T": [[0.0, Vector3(0.0, -1.15, -0.80), Vector3(20, 0, 0), ""], [0.24, Vector3(0.0, -0.23, -0.96), Vector3(58, 0, 0), "back"], [0.50, Vector3(0.0, -0.21, -0.94), Vector3(56, 0, 0), ""], [0.68, Vector3(1.35, -0.62, -0.42), Vector3(20, -60, -40), "in"], [0.681, -30.0, 0.0, "stay"], [0.80, 4.0, 0.0, "out"], [1.0, -7.0, 0.0, ""]]},
	&"stool_down": {"len": 0.75,
		"T": [[0.0, 360.0, 0.0, "stay"], [0.10, 352.0, 0.0, "out"], [0.101, Vector3(1.1, -0.95, -0.55), Vector3(20, -50, -30), "stay"], [0.32, Vector3(0.0, -0.58, -0.92), Vector3(10, 0, 0), "out"], [0.42, Vector3(0.0, -0.60, -0.92), Vector3(12, 0, 0), ""], [0.75, Vector3(0.0, -1.25, -0.80), Vector3(24, 0, 0), "in"]]},
}
## The right hand on the stool's leg (from the stool; the left is its mirror image): fist round the leg, thumb towards the seat, the arm from the player's side.
const GRIP := Transform3D(Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0.2055, 0.135, 0.084))
## And while it is held out level to swing: the other way about, thumbs towards him, the arms from below. He takes it anew where nobody sees it.
const GRIP_LEVEL := Transform3D(Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(-0.2055, 0.132, 0.084))
## The stool swung out level, its legs in his fists and its seat away from him; turned about the eye by the degrees of a "T" key (0: wound back, right of him).
const SWING := Transform3D(Vector3(-1, 0, 0), Vector3(0, -0.156, -0.988), Vector3(0, -0.988, 0.156), Vector3(0, -0.215, -0.40))
## The slipper in the right hand: the heel in the palm, the fingers over the bed, the thumb under the sole.
const SLIPPER := Transform3D(Basis.IDENTITY, Vector3(0.002, -0.0135, -0.215))
## Three sticks of incense between thumb and finger.
const INCENSE := Transform3D(Vector3(0.45, 0.62, 0.64), Vector3(-0.80, -0.05, -0.60), Vector3(-0.34, 0.78, -0.52), Vector3(-0.040, -0.052, -0.112))
## Where thumb and first finger meet in the pose "pinch" (from the wrist; the left hand's own side).
const PINCH_R := Vector3(-0.040, -0.052, -0.112)
const PINCH_L := Vector3(0.040, -0.052, -0.112)
const WOUND := -64.0      # degrees: where the swing begins, right of straight ahead

var move : StringName = &""
var t := 0.0
## The stool's turn during the swing (degrees from where it was wound), set by the power: hands and blows are the same swing.
var swing := NAN
## What hangs in the right hand and in both ([method hold]).
var held : Node3D
var carried : Node3D
var _acc : Node
var outside := false             # he is seen from outside now
## The hands stop in what they met for so long (s; BareHands), and how fast the move goes.
var still := 0.0
var pace := 1.0
var _body : ZhenBodyArms


func _ready() -> void:
	name = "PowerHands"
	visible = false
	set_process(false)
	_acc = get_node_or_null(^"/root/Accessibility")
	build()
	for side in arms:
		arms[side].now = _key(AWAY)
	dress()
	for l in [[Vector3(-0.35, 0.45, 0.10), Color(0.80, 0.88, 1.0), 0.55, 2.2], [Vector3(0.55, 0.05, -0.55), Color(1.0, 0.86, 0.68), 0.22, 1.4]]:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_color = l[1]
		o.light_energy = l[2]
		o.omni_range = l[3]
		o.omni_attenuation = 0.8
		o.light_cull_mask = LAYER
		o.light_specular = 0.6
		o.shadow_enabled = false
		add_child(o)
	_on_layer(self)


## Puts everything under [param n] on the hands' own layer as well.
static func _on_layer(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).layers |= LAYER
	for c in n.get_children():
		_on_layer(c)


#region What he wears (ZhenArms.dress)
## REGENERATE: the virus lights his veins in [param c] for [param sec], beating with his heart, and the claw marks on the inside of his right forearm draw
## together (WP-223). Gloves and a long sleeve hide what they hide.
func glow(c: Color, sec: float) -> void:
	var ms := []
	var zb := player.get_node_or_null(^"Body/ZhenBody") as ZhenBody if player else null
	var body : ShaderMaterial = zb.material if zb else null
	if body:
		body.set_shader_parameter(&"glow", c)
	for side in arms:
		for n in ["Hand", "Forearm"]:
			var mi := arms[side].root.find_child(n, true, false) as MeshInstance3D
			if n == "Hand" and look.hand != Clothing.SKIN:
				continue
			var m := (mi.get_active_material(0) as ShaderMaterial).duplicate() as ShaderMaterial
			m.set_shader_parameter(&"glow", c)
			m.set_shader_parameter(&"glow_by", 0.0)
			m.set_shader_parameter(&"veins", load("res://assets/powers/zhen_veins.png"))
			mi.set_surface_override_material(0, m)
			ms.append([m, side > 0])
	var tw := create_tween()
	tw.tween_method(func(k: float):
		var on := smoothstep(0.0, 0.16, k) * (1.0 - smoothstep(0.80, 1.0, k))
		if body:
			body.set_shader_parameter(&"alive", on)
		for m in ms:
			m[0].set_shader_parameter(&"alive", on)
			m[0].set_shader_parameter(&"beat", PowerFx.heart(get_tree(), k * sec))
			if m[1]:
				m[0].set_shader_parameter(&"cut", 1.0 - smoothstep(0.22, 0.66, k))
				m[0].set_shader_parameter(&"scar", smoothstep(0.4, 0.66, k)), 0.0, 1.0, sec)


func colours() -> Array:            # sleeve, hand (for the tests)
	var out := []
	for n in ["Sleeve", "Hand"]:
		out.append(((arms[1].root.find_child(n, true, false) as MeshInstance3D).get_surface_override_material(0) as ShaderMaterial).get_shader_parameter(&"tint"))
	return out
#endregion


#region Moves
func is_up() -> bool:
	return visible


## Nobody's power or throw has them: put away, or doing what he does by his own strength (BareHands).
func is_free() -> bool:
	return !visible or _own(move)


static func _own(m: StringName) -> bool:
	return m in [&"push", &"push_off"] or String(m).begins_with("fist_")


## Begins [param m] from wherever the hands are.
func play(m: StringName, how_fast := 1.0) -> void:
	if !MOVES.has(m):
		return
	if !visible:
		dress()
		_clock_left = 0.0
		for side in arms:
			arms[side].now = _key(AWAY)
	move = m
	t = 0.0
	pace = how_fast
	still = 0.0
	swing = NAN
	for side in arms:
		arms[side].from = arms[side].now
	visible = true
	set_process(true)
	if player:
		_mark(&"hands_busy", !_own(m) or m == &"push")
		_mark(&"off_hand", m == &"push_off")      # the weapon stays in the right hand
	_look_from()
	_pose(0.0)


func _mark(what: StringName, on: bool) -> void:
	if on:
		player.set_meta(what, true)
	elif player.has_meta(what):
		player.remove_meta(what)


## Whose eyes the picture is seen through: his own, or the camera's behind him.
func _look_from() -> void:
	_body = ZhenBodyArms.of(player)
	var out := _body != null
	if out == outside:
		return
	outside = out
	for side in arms:
		(arms[side].root as Node3D).visible = !out
	for l in get_children():
		if l is OmniLight3D:
			(l as OmniLight3D).visible = !out


## Puts the hands away at once.
func stop() -> void:
	visible = false
	set_process(false)
	move = &""
	drop()
	if player:
		_mark(&"hands_busy", false)
		_mark(&"off_hand", false)


## Puts [param n] in the right hand, [param at] from it.
func hold(n: Node3D, at: Transform3D) -> void:
	drop()
	held = n
	add_child(n)
	n.set_meta(&"at", at)
	_on_layer(n)
	_hang()


## Puts [param n] (the stool) in both.
func carry(n: Node3D) -> void:
	drop()
	carried = n
	add_child(n)
	_on_layer(n)


func drop() -> void:
	for n in [held, carried]:
		if is_instance_valid(n):
			n.queue_free()
	held = null
	carried = null


## Where the right hand's thing is in the world, though it is drawn with the weapons' own angle of view.
func in_world(local: Transform3D) -> Transform3D:
	var cam := get_viewport().get_camera_3d()
	var k := 1.0
	if cam and !outside:
		k = tan(deg_to_rad(cam.fov) * 0.5) / tan(deg_to_rad(float(ProjectSettings.get_setting("shader_globals/viewmodel_fov", {"value": 75.0}).value)) * 0.5)
	return global_transform * Transform3D(local.basis, Vector3(local.origin.x * k, local.origin.y * k, local.origin.z))


func held_in_world() -> Transform3D:
	return in_world(held.transform) if held else global_transform


## A hand (from the eye): where it is, how it is turned.
func hand(side: int) -> Transform3D:
	if outside and arms[side].has("real"):
		return arms[side].real
	return Transform3D(Basis(arms[side].now.turn), arms[side].now.at)


func _process(delta: float) -> void:
	if still > 0.0:
		still -= delta
		return
	t += delta * pace
	_look_from()
	_pose(t)
	tick(delta)
	var d : Dictionary = MOVES[move]
	if t > float(d.len) + float(d.get("wait", WAIT)):      # whatever they waited for is not coming (the power was cut short): never leave him without his weapon
		stop()
		return
	if t >= float(d.len) and !d.get("stay", false) and is_nan(swing):
		var m := move
		stop()
		finished.emit(m)


static func _key(k: Array) -> Dictionary:
	return {"at": k[0], "turn": Quaternion.from_euler(Vector3(deg_to_rad(k[1].x), deg_to_rad(k[1].y), deg_to_rad(k[1].z))), "fingers": POSES[k[2]]}


static func _ease(x: float, how: String) -> float:
	match how:
		"in": return x * x * x
		"out": return 1.0 - pow(1.0 - x, 3.0)
		"back": return 1.0 + 2.2 * pow(x - 1.0, 3.0) + 1.2 * pow(x - 1.0, 2.0)
		"stay": return 1.0
	return x * x * (3.0 - 2.0 * x)


func _pose(at: float) -> void:
	var d : Dictionary = MOVES[move]
	var shake := Vector3.ZERO
	var tr : Array = d.get("tremble", [])
	if !tr.is_empty() and at > tr[0] and at < tr[1] and (_acc == null or _acc.motion() > 0.0):
		var a := float(tr[2]) * minf(minf((at - tr[0]) * 8.0, (tr[1] - at) * 8.0), 1.0)
		shake = Vector3(sin(at * 91.0), sin(at * 113.0 + 1.0), sin(at * 77.0 + 2.0)) * a
	if d.has("T"):
		_carry_pose(d, at, shake)
	else:
		for side in arms:
			var keys : Array = d.get("R" if side > 0 else "L", [])
			var now : Dictionary = _between(arms[side].from, keys, at) if !keys.is_empty() else _between(arms[side].from, [[0.25] + AWAY + [""]], at)
			arms[side].now = now
			_set_arm(side, now.at + shake * Vector3(side, 1, 1), Basis(now.turn), now.fingers, d.elbow, 0.0)
	if outside:
		_by_body(d.has("T"))
	_hang()


## His body's arms go where these are; the stool is where his fists are.
func _by_body(with_stool: bool) -> void:
	if !is_instance_valid(_body) or !_body.skel.is_inside_tree():
		return
	var eye := global_transform.orthonormalized()
	var off := Vector3.ZERO
	for side in arms:
		var h : Transform3D = arms[side].hand
		if h.origin.y < -0.60 and !with_stool:           # it hangs at his side
			arms[side].erase("real")
			continue
		var got := _body.reach(side, eye * h, arms[side].now.fingers, eye.basis * Vector3(0.45 * side, -0.85, 0.30))
		arms[side].real = eye.affine_inverse() * got
		off += (arms[side].real as Transform3D).origin - h.origin
	if with_stool and carried:
		carried.position += off * 0.5


## The hand's place, turn and fingers at [param at], coming from [param from].
func _between(from: Dictionary, keys: Array, at: float) -> Dictionary:
	var a := from
	var ta := 0.0
	for k in keys:
		var b := _key(k.slice(1, 4))
		if at < k[0]:
			var x := _ease(clampf((at - ta) / maxf(k[0] - ta, 0.001), 0.0, 1.0), k[4])
			var f := []
			for i in 5:
				var row := []
				for j in 5:
					row.append(lerpf(a.fingers[i][j], b.fingers[i][j], x))
				f.append(row)
			var pa : Vector3 = a.at
			return {"at": pa.lerp(b.at, x), "turn": (a.turn as Quaternion).slerp(b.turn, x), "fingers": f}
		a = b
		ta = k[0]
	return a


## The stool at [param at], and both hands on it.
func _carry_pose(d: Dictionary, at: float, shake: Vector3) -> void:
	var x := _stool_key(d["T"][0])
	var level : bool = !(d["T"][0][1] is Vector3)
	if !is_nan(swing):
		x = _swung(swing)
		level = true
	else:
		var ta := 0.0
		for k in d["T"]:
			if at < k[0]:
				var e := _ease(clampf((at - ta) / maxf(k[0] - ta, 0.001), 0.0, 1.0), k[3])
				var y := _stool_key(k)
				x = Transform3D(Basis(x.basis.get_rotation_quaternion().slerp(y.basis.get_rotation_quaternion(), e)), x.origin.lerp(y.origin, e))
				break
			x = _stool_key(k)
			level = !(k[1] is Vector3)
			ta = k[0]
	x.origin += shake
	if carried:
		carried.transform = x
	for side in arms:
		var g := GRIP_LEVEL if level else GRIP
		var h := x * (g if side > 0 else _mirror(g))
		arms[side].now = {"at": h.origin, "turn": h.basis.get_rotation_quaternion(), "fingers": POSES[&"bar"]}
		_set_arm(side, h.origin, h.basis, POSES[&"bar"], Vector3.INF, x.basis.get_euler().y)


func _stool_key(k: Array) -> Transform3D:
	if k[1] is Vector3:
		return Transform3D(Basis.from_euler(Vector3(deg_to_rad(k[2].x), deg_to_rad(k[2].y), deg_to_rad(k[2].z))), k[1])
	return _swung(k[1] + k[2])


## The stool swung [param deg] degrees on from where it was wound back.
static func _swung(deg: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(WOUND + deg)), Vector3.ZERO) * SWING


func _hang() -> void:
	if held and arms[1].has("hand"):
		held.transform = (hand(1) if outside else arms[1].hand) * (held.get_meta(&"at") as Transform3D)
#endregion
