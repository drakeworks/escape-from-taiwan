"""KI-088: hands at rest and running arms.
relax: the pack's people stood and walked with straight fingers spread wide: here they hang half closed, the little finger most, the fingers side by side, the thumb by the first one.
runs: the infected's run had two arms held out stiff. Four ways instead, the arms going against the legs: Zombie_Run: both reach, one after the other; _B: the left reaches, the right hangs and swings;
_C: low and wide, thrown to and fro; _D: the right reaches high, the head on one side. Blender's axes: z up, the people look to -y, their left is +x."""
import math
from mathutils import Matrix, Vector
from holds import rot
V = Vector
CURL = {'Index': (16, 22, 14), 'Middle': (22, 28, 17), 'Ring': (27, 33, 20), 'Pinky': (31, 36, 22)}
RESTS = {'Idle': 'LR', 'Idle_Neutral': 'LR', 'Walk': 'LR', 'Death': 'LR', 'HitRecieve': 'LR', 'HitRecieve_2': 'LR', 'Interact': 'L', 'Wave': 'L', 'Gun_Shoot': 'L', 'Idle_Gun': 'L', 'Idle_Gun_Pointing': 'L', 'Idle_Gun_Shoot': 'L', 'Idle_Sword': 'L', 'Sword_Slash': 'L', 'Idle_Loop': 'LR'}


def palm_of(body, X, s): return (X['Wrist.' + s].to_3x3() @ body.T['Wrist.' + s].to_3x3().inverted()) @ V((0, 0, -1))
def turned(X, b, axis, deg): t = X[b].translation.copy(); X[b] = Matrix.Translation(t) @ (Matrix.Rotation(math.radians(deg), 3, axis.normalized()) @ X[b].to_3x3()).to_4x4()


def relax(body, X, s, k=1.0, together=.75, thumb=(12, 10, 14)):
    """The hand [s] of the pose X half closed ([k]: how much of it)."""
    T = body.T; palm = palm_of(body, X, s).normalized(); flat = lambda b: (lambda y: (y - palm * y.dot(palm)).normalized())(X[b].to_3x3() @ V((0, 1, 0)))
    for f in ('Middle', 'Index', 'Ring', 'Pinky', 'Thumb'):
        ax = None
        for i in (1, 2, 3, 4):
            b = '%s%d.%s' % (f, i, s)
            if b not in T: continue
            p = body.parent[b]; X[b] = X[p] @ (T[p].inverted() @ T[b])
            if f == 'Thumb':
                if i <= 3:
                    to = flat('Middle1.' + s); y = flat(b); a = math.degrees(math.acos(max(-1, min(1, y.dot(to))))); turned(X, b, y.cross(to), min(thumb[i - 1] * k, a)) if a > 1 else None
                    y = (X[b].to_3x3() @ V((0, 1, 0))).normalized(); turned(X, b, y.cross(palm), (6, 8, 10)[i - 1] * k)
                continue
            if i == 1: continue
            if i == 2:                                   # side by side
                y, to = flat(b), flat('Middle1.' + s); a = math.degrees(math.acos(max(-1, min(1, y.dot(to)))))
                if a > .5: turned(X, b, y.cross(to), a * together)
                y = (X[b].to_3x3() @ V((0, 1, 0))).normalized(); ax = y.cross(palm).normalized()
            turned(X, b, ax, CURL[f][i - 2] * k)
    return X


def beat(own):
    """For each frame of a run: how far the left foot is before the right (1: the most, -1: the right one)."""
    d = [W['Foot.R'].translation.y - W['Foot.L'].translation.y for W in own]; lo, hi = min(d), max(d); return [2 * (x - lo) / (hi - lo) - 1 for x in d]
def runs(body, own):
    from stances import hand, flip
    w = beat(own); n = len(own) - 1; at = lambda i, late=0: w[(i - late) % n]; out = {k: [] for k in ('Zombie_Run', 'Zombie_Run_B', 'Zombie_Run_C', 'Zombie_Run_D')}; claw = (22, 40, 30)
    LEAN = {'Abdomen': 14, 'Torso': 10, 'Chest': 8, 'Neck': -14, 'Head': -16}
    def lean(W, i, twist, more={}):
        t = {b: rot('X', a) for b, a in LEAN.items()}; q = at(i, 1) * twist              # the shoulders against the hips
        t['Torso'] = rot('Z', q * .5) @ t['Torso']; t['Chest'] = rot('Z', q * .5) @ t['Chest']; t['Neck'] = rot('Z', -q * .6) @ t['Neck']
        for b, m in more.items(): t[b] = m @ t[b]
        return body.spine(W, t)
    def reach(X, s, i, up=0.0, far=0.0, late=2):
        k = 1 if s == 'L' else -1; q = -k * at(i, late); c = X['UpperArm.' + s].translation         # (the left arm goes forward with the right foot)
        hand(body, X, s, c + V((k * (.02 - .05 * q), -.40 - .10 * q - far, .01 + .10 * q + up)), flip((-.12, -.92, .10 + .42 * q), k), flip((-.35, -.20 + .3 * q, -.9), k), flip((.9, .25, -.75), k), claw)
    def swing(X, s, i, wide=0.0, high=0.0, late=2):
        k = 1 if s == 'L' else -1; q = -k * at(i, late); c = X['UpperArm.' + s].translation
        hand(body, X, s, c + V((k * (.10 + wide - .05 * q), -.05 - .27 * q, -.42 + high + .12 * q * q + .06 * q)), flip((.05, -.35 - .45 * q, -.80 + .35 * q), k), flip((-.95, 0, -.1), k), flip((.55, .95, .1), k), (20, 32, 22))
    for i, W in enumerate(own):
        X = lean(W, i, 16); reach(X, 'L', i); reach(X, 'R', i, up=-.05); out['Zombie_Run'].append(X)
        X = lean(W, i, 20, {'Chest': rot('Z', -8), 'Head': rot('Y', 8)}); reach(X, 'L', i, up=.03, far=.04); swing(X, 'R', i); out['Zombie_Run_B'].append(X)
        X = lean(W, i, 26, {'Torso': rot('X', 5), 'Head': rot('X', -5)}); swing(X, 'L', i, wide=.10, high=.07); swing(X, 'R', i, wide=.13, high=.04); out['Zombie_Run_C'].append(X)
        X = lean(W, i, 18, {'Chest': rot('Z', 9), 'Neck': rot('Y', -8), 'Head': rot('Y', -14)}); reach(X, 'R', i, up=.10, far=.03); swing(X, 'L', i, wide=.05, high=.03); out['Zombie_Run_D'].append(X)
    return out
