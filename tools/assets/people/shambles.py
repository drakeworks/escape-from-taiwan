"""WP-231: how the infected strike, take a blow and crawl: key poses between which a body goes, the feet planted while it does (stances.legs), and the crawl put right.
Blender's axes: z up, the people look to -y, their left is +x. 24 poses a second.
Zombie_Slam: the brute's two fists, down at SLAM_AT. Zombie_Bite: rears, falls forward with both arms round what it wants, head first, and tears; the teeth close at BITE_AT seconds. Zombie_Hit, Zombie_Stagger: jerked back out of the
hunch, not up into the stance of a boxer; staggered it steps back and comes on again. Each of the three for each way of standing ("", "_B" twisted, "_C" reaching).
Death_Fwd: struck from behind: knees, then the face. Air: a jump.
Crawl: its hips lay in the floor and its knee went through it: hips a hand high, the pushing leg drawn up at the side. Crawl_Idle: propped on both forearms. Crawl_Attack: an arm
flung at one's legs, it closes at CLAW_AT seconds; Crawl_Hit; Crawl_Death: chest, then head go down."""
import math
from mathutils import Matrix, Vector, Quaternion
from holds import rot
from stances import hand, flip, legs
V = Vector
FPS = 24.0
BITE_AT, CLAW_AT, SLAM_AT = 0.54, 0.42, 0.62


def smooth(k): k = max(0.0, min(1.0, k)); return k * k * (3 - 2 * k)
def ways(keys, t):
    """[(time, pose number)...] -> (from, to, how far)"""
    for (a, p), (b, q) in zip(keys, keys[1:]):
        if t <= b: return p, q, smooth((t - a) / max(b - a, 1e-6))
    return keys[-1][1], keys[-1][1], 1.0
def between(body, A, B, k):
    """The pose [k] of the way from A to B: every bone turned within its parent."""
    X = {}
    for b in body.order:
        p = body.parent[b]
        if p is None: X[b] = A[b].lerp(B[b], k); continue
        a, c = A[p].inverted() @ A[b], B[p].inverted() @ B[b]; q = a.to_quaternion(); r = c.to_quaternion(); (r.negate() if q.dot(r) < 0 else None)
        X[b] = X[p] @ (Matrix.Translation(a.translation.lerp(c.translation, k)) @ q.slerp(r, k).to_matrix().to_4x4())
    return X
def moved(X, d):
    Y = {b: m.copy() for b, m in X.items()}
    for b in Y:
        if b not in ('Root', 'Foot.L', 'Foot.R', 'PT.L', 'PT.R'): Y[b].translation += V(d)
    return Y
def feet_of(W, at={}): return {f: Matrix.Translation(W[f].translation + V(at.get(f, (0, 0, 0)))) @ W[f].to_3x3().to_4x4() for f in ('Foot.L', 'Foot.R')}


def bite(body, W):
    """Poses of a lunge from the standing pose W."""
    P0 = W; c = lambda X: X['Chest'].translation
    P1 = body.spine(moved(W, (0, .05, .02)), {'Abdomen': rot('X', -7), 'Torso': rot('X', -9), 'Chest': rot('X', -6), 'Neck': rot('X', 4), 'Head': rot('X', 6)})
    for s, k in (('L', 1), ('R', -1)): hand(body, P1, s, c(P1) + V((k * .27, -.34, .10)), flip((.25, -.75, .55), k), flip((-.5, -.6, -.5), k), flip((.9, .5, -.6), k), (24, 34, 22))
    P2 = body.spine(moved(W, (0, -.21, -.02)), {'Abdomen': rot('X', 0), 'Torso': rot('X', 1), 'Chest': rot('X', 2), 'Neck': rot('X', 14), 'Head': rot('X', -4)})
    for s, k in (('L', 1), ('R', -1)): hand(body, P2, s, c(P2) + V((k * .16, -.40, -.12)), flip((-.50, -.85, .10), k), flip((-.85, .45, -.2), k), flip((.95, .2, -.5), k), (40, 52, 34))
    out = []; keys = [(0, 0), (.30, 1), (BITE_AT, 2), (.86, 2), (1.30, 0)]; Ps = (P0, P1, P2); n = int(1.30 * FPS)
    for i in range(n + 1):
        t = i / FPS; a, b, k = ways(keys, t); X = between(body, Ps[a], Ps[b], k)
        w = max(0.0, 1 - abs(t - .70) / .17); X = body.spine(X, {'Neck': rot('Z', 9 * w * math.sin(t * 50)), 'Head': rot('Z', 13 * w * math.sin(t * 50 + .5)) @ rot('Y', 8 * w * math.sin(t * 50))}) if w > 0 else X
        out.append(legs(body, X, feet_of(W)))
    return out
def slam(body, W):
    """The big one's: both fists up over the head, and down on whatever stands there."""
    c = lambda X: X['Chest'].translation; P1 = body.spine(moved(W, (0, .07, .05)), {'Abdomen': rot('X', -12), 'Torso': rot('X', -15), 'Chest': rot('X', -12), 'Neck': rot('X', 6), 'Head': rot('X', 14)})
    for s, k in (('L', 1), ('R', -1)): hand(body, P1, s, c(P1) + V((k * .13, .02, .62)), flip((-.3, .35, .88), k), flip((-.9, -.2, -.1), k), flip((.9, -.5, .1), k), (66, 80, 50))
    P2 = body.spine(moved(W, (0, -.20, -.10)), {'Abdomen': rot('X', 6), 'Torso': rot('X', 9), 'Chest': rot('X', 8), 'Neck': rot('X', -4), 'Head': rot('X', -14)})
    for s, k in (('L', 1), ('R', -1)): hand(body, P2, s, c(P2) + V((k * .10, -.42, -.40)), flip((-.15, -.62, -.76), k), flip((-.9, 0, -.2), k), flip((.95, .1, .1), k), (66, 80, 50))
    out = []; keys = [(0, 0), (.40, 1), (.48, 1), (SLAM_AT, 2), (.84, 2), (1.40, 0)]; Ps = (W, P1, P2)
    for i in range(int(1.40 * FPS) + 1): a, b, k = ways(keys, i / FPS); out.append(legs(body, between(body, Ps[a], Ps[b], k * k if b == 2 and a == 1 else k), feet_of(W)))
    return out
def hit(body, W):
    P1 = body.spine(moved(W, (0, .05, .01)), {'Abdomen': rot('X', -8) @ rot('Z', 5), 'Torso': rot('X', -12) @ rot('Z', 9), 'Chest': rot('X', -10) @ rot('Z', 8), 'Neck': rot('X', 0), 'Head': rot('X', -6) @ rot('Z', -14), 'UpperArm.L': rot('Y', -16) @ rot('X', 22), 'UpperArm.R': rot('Y', 22) @ rot('X', 34)})
    return [legs(body, between(body, W, P1, smooth(t / .07) if t < .07 else 1 - smooth((t - .10) / .36)), feet_of(W)) for t in (i / FPS for i in range(12))]
def stagger(body, W):
    P1 = body.spine(moved(W, (.03, .20, .0)), {'Abdomen': rot('X', -12) @ rot('Z', -8), 'Torso': rot('X', -18) @ rot('Z', -14), 'Chest': rot('X', -14) @ rot('Z', -10), 'Neck': rot('X', -2), 'Head': rot('X', -8) @ rot('Z', 18), 'UpperArm.L': rot('Y', -48) @ rot('X', 20), 'UpperArm.R': rot('Y', 30) @ rot('X', 46)})
    P2 = body.spine(moved(W, (0, .24, -.07)), {'Abdomen': rot('X', 5), 'Torso': rot('X', 8) @ rot('Z', 8), 'Chest': rot('X', 5), 'Head': rot('X', 10), 'UpperArm.L': rot('Y', -20), 'UpperArm.R': rot('Y', 12) @ rot('X', 14)})
    out = []; keys = [(0, 0), (.12, 1), (.46, 2), (1.0, 0)]; Ps = (W, P1, P2)
    def step(t, a, b, d, h):          # where a foot is that goes [d] back between [a] and [b], lifted [h]
        k = smooth((t - a) / (b - a)); return V((0, d * k, h * math.sin(math.pi * max(0, min(1, (t - a) / (b - a))))))
    for i in range(int(1.0 * FPS) + 1):
        t = i / FPS; a, b, k = ways(keys, t); X = between(body, Ps[a], Ps[b], k)
        r = step(t, .06, .26, .30, .07) - step(t, .72, .94, .30, 0) + V((0, 0, .06 * math.sin(math.pi * max(0, min(1, (t - .72) / .22))))); l = step(t, .30, .46, .10, .04) - step(t, .54, .70, .10, 0) + V((0, 0, .04 * math.sin(math.pi * max(0, min(1, (t - .54) / .16)))))
        out.append(legs(body, X, feet_of(W, {'Foot.L': l, 'Foot.R': r})))
    return out


HIP, ANKLE = .125, .062
def low_legs(body, X, feet):
    """Legs that lie on the ground: the knee goes out at the side, a thigh's thickness high."""
    for s, k in (('L', 1), ('R', -1)): Y = legs(body, X, feet, V((k, -.15, .16))); [X.__setitem__(b, Y[b]) for b in ('UpperLeg.' + s, 'LowerLeg.' + s, 'Foot.' + s)]
    return X
def prone_feet(W):
    """The feet of a body on its belly: soles up and back, toes on the ground."""
    F = {}
    for f in ('Foot.L', 'Foot.R'): m = W[f].copy(); m.translation.z = ANKLE; F[f] = m
    return F
def crawl(body, frames):
    out = []
    for W in frames:
        X = {b: m.copy() for b, m in W.items()}; d = HIP - W['UpperLeg.L'].translation.z
        for b in X:
            if b not in ('Root', 'PT.L', 'PT.R'): X[b].translation.z += d
        F = prone_feet(X)
        for s in ('L', 'R'):                                   # no foot nearer the hips than a knee drawn right up allows
            h = X['UpperLeg.' + s].translation; f = F['Foot.' + s]; f.translation.y = max(f.translation.y, h.y + .30)
        out.append(low_legs(body, X, F))
    return out
def prop(body, W, sway=0.0, up=1.0):
    """Lying on its belly, chest up on both forearms."""
    X = {b: m.copy() for b, m in W.items()}; F = prone_feet(X); h = X['UpperLeg.L'].translation
    F['Foot.L'].translation = V((.15, h.y + .80, ANKLE)); F['Foot.R'].translation = V((-.17, h.y + .62, ANKLE)); X = low_legs(body, X, F); c = X['Chest'].translation
    for s, k in (('L', 1), ('R', -1)): hand(body, X, s, V((k * (.13 + .02 * sway), c.y - .30 - .03 * k, .045)), flip((-.35, -.93, -.05), k), (0, .1, -1), flip((.75, .8, -.15), k), (24, 30, 20))
    return X


def fall_on_the_face(body, W, D):
    """Struck from behind: down on both knees, then forward on the chest, to lie as D lies, his feet about where they stood."""
    L = moved(D, (0, 0, 0)); d = V((0, W['Body'].translation.y - .78 - L['UpperLeg.L'].translation.y, 0))
    for b in L: L[b].translation += d
    K = body.spine(moved(W, (0, -.16, .50 - W['UpperLeg.L'].translation.z)), {'Abdomen': rot('X', 2), 'Torso': rot('X', 4), 'Neck': rot('X', 14), 'Head': rot('X', 20), 'UpperArm.L': rot('Y', -10), 'UpperArm.R': rot('Y', 10)})
    out = []; keys = [(0, 0), (.34, 1), (.42, 1), (.80, 2), (1.3, 2)]; Ps = (W, K, L)
    for i in range(int(1.3 * FPS) + 1):
        t = i / FPS; a, b, k = ways(keys, t); k = k * (.35 + .65 * k) if b == 2 and a == 1 else k; X = between(body, Ps[a], Ps[b], k); m = 0 if b < 2 else k; F = {}
        for s in 'LR':
            f = 'Foot.' + s; g = max(0, min(1, t / .34)); A = W[f].copy(); A.translation = V((W[f].translation.x * (1 - .3 * g), W['Body'].translation.y + .24 * g + W[f].translation.y * (1 - g), W[f].translation.z + .02 * g)); Q = A.to_quaternion().slerp(L[f].to_quaternion(), max(g * .6, m)); F[f] = Matrix.Translation(A.translation.lerp(L[f].translation, m)) @ Q.to_matrix().to_4x4()
        out.append(legs(body, X, F, V((0, -1, -.35 * (1 - m) + .1 * m))))
    return out
def in_the_air(body, W):
    """Off the ground: the legs drawn up a little, one before the other, the arms out."""
    P = body.spine(moved(W, (0, 0, .02)), {'Torso': rot('X', 5), 'Head': rot('X', -4), 'UpperArm.L': rot('Y', -26) @ rot('X', 8), 'UpperArm.R': rot('Y', 26) @ rot('X', -10)}); F = feet_of(W, {'Foot.L': (0, -.16, .20), 'Foot.R': (0, .20, .13)})
    for f, a in (('Foot.L', 14), ('Foot.R', 38)): F[f] = Matrix.Translation(F[f].translation) @ rot('X', a) @ F[f].to_3x3().to_4x4()
    legs(body, P, F); return [{b: m.copy() for b, m in P.items()} for _ in range(5)]


def clips(body, made):
    out = {}
    for n in ('', '_B', '_C'):
        W = made['Zombie_Idle' + n if n else 'Zombie_Idle_Loop'][0]
        out['Zombie_Bite' + n] = bite(body, W); out['Zombie_Hit' + n] = hit(body, W); out['Zombie_Stagger' + n] = stagger(body, W)
    out['Zombie_Slam'] = slam(body, made['Zombie_Idle_Loop'][0])
    cr = crawl(body, made['Crawl']); out['Crawl'] = cr; base = min(cr, key=lambda W: abs(W['Wrist.L'].translation.y - W['Wrist.R'].translation.y))
    lvl = body.spine(base, {}); P = prop(body, lvl); idle = []; n = int(2.6 * FPS)
    for i in range(n + 1):
        a = i / n * 2 * math.pi; X = body.spine(P, {'Torso': rot('X', 1.6 * math.sin(a)), 'Neck': rot('Z', 5 * math.sin(a)) @ rot('X', 2 * math.sin(2 * a)), 'Head': rot('Z', 9 * math.sin(a + .6)) @ rot('Y', 6 * math.sin(a))}); c = X['Chest'].translation
        for s in 'LR': body.arm(X, s, P['Wrist.' + s], flip((.75, .8, -.15), 1 if s == 'L' else -1)); [body.follow(X, P, b) for b in body.order if b[-1] == s and b[:-3] in ('Index', 'Middle', 'Ring', 'Pinky', 'Thumb')]
        idle.append(X)
    out['Crawl_Idle'] = idle; W = idle[0]; c = W['Chest'].translation
    up = body.spine(W, {'Torso': rot('X', -10) @ rot('Z', 12), 'Chest': rot('X', -8) @ rot('Z', 12), 'Head': rot('X', -6)}); hand(body, up, 'R', up['UpperArm.R'].translation + V((-.26, -.10, .34)), (-.2, -.3, .93), (0, -1, .1), (-.8, .4, -.3), (30, 40, 26))
    far = body.spine(W, {'Torso': rot('X', 6) @ rot('Z', -16), 'Chest': rot('X', 6) @ rot('Z', -14), 'Head': rot('X', -12) @ rot('Z', 14)}); hand(body, far, 'R', far['UpperArm.R'].translation + V((.10, -.56, -.12)), (.25, -.95, -.15), (.5, 0, -.85), (-.8, .2, .3), (44, 56, 36))
    keys = [(0, 0), (.24, 1), (CLAW_AT, 2), (.62, 2), (1.1, 0)]; Ps = (W, up, far); out['Crawl_Attack'] = []
    for i in range(int(1.1 * FPS) + 1): a, b, k = ways(keys, i / FPS); X = between(body, Ps[a], Ps[b], k); body.arm(X, 'L', W['Wrist.L'], V((.75, .8, -.15))); [body.follow(X, W, q) for q in body.order if q[-1] == 'L' and q[:-3] in ('Index', 'Middle', 'Ring', 'Pinky', 'Thumb')]; out['Crawl_Attack'].append(X)
    H = body.spine(W, {'Torso': rot('X', 7) @ rot('Z', -8), 'Chest': rot('X', 9) @ rot('Z', -8), 'Neck': rot('X', 14), 'Head': rot('X', 16) @ rot('Z', 14)}); out['Crawl_Hit'] = [between(body, W, H, smooth(t / .08) if t < .08 else 1 - smooth((t - .12) / .4)) for t in (i / FPS for i in range(13))]
    D = body.spine(W, {'Abdomen': rot('X', 8), 'Torso': rot('X', 14), 'Chest': rot('X', 16), 'Neck': rot('X', 22), 'Head': rot('X', 20) @ rot('Z', 30)}); c = D['Chest'].translation
    hand(body, D, 'L', V((.30, c.y - .42, .04)), (.2, -.98, 0), (0, 0, -1), (.9, .3, .1), (20, 28, 18)); hand(body, D, 'R', V((-.34, c.y + .10, .04)), (-.5, .86, 0), (0, 0, -1), (-.9, -.2, .15), (28, 36, 22)); out['Crawl_Death'] = []
    J = body.spine(W, {'Torso': rot('X', -6), 'Chest': rot('X', -8), 'Neck': rot('X', -10), 'Head': rot('X', -14)})
    for i in range(int(1.0 * FPS) + 1): a, b, k = ways([(0, 0), (.12, 1), (.55, 2), (1.0, 2)], i / FPS); out['Crawl_Death'].append(between(body, (W, J, D)[a], (W, J, D)[b], k * k if b == 2 else k))
    out['Death_Fwd'] = fall_on_the_face(body, made['Zombie_Idle_Loop'][0], out['Crawl_Death'][-1]); out['Air'] = in_the_air(body, made['Idle_Neutral'][0])
    return out
