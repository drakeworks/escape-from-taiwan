"""WP-203: both hands on a long gun. From the poses of a clip (world matrices of every bone, a frame each) makes the same clip with a rifle held low
across the body, up before the chest at a run, or shouldered: the gun is set against the chest, then each arm is bent to it (shoulder, elbow, wrist),
the hands are turned to the grip and the handguard and the fingers closed. The gun hangs on Wrist.R by HELD, as the asset catalogue's `held` says.
Blender's axes: z up, the people look to -y, their right is -x. Metres of the unscaled skeleton."""
import math
from mathutils import Matrix, Vector, Quaternion
V = Vector
F5 = ('Index', 'Middle', 'Ring', 'Pinky', 'Thumb')
GUN = 0.16                                   # the packs' rifles, to metres
HELD_POS, HELD_ROT = V((-0.006, 0.100, -0.034)), 90.0        # pos and turn about z of the gun in Wrist.R (asset_catalog.tres, held)
FORE = V((1.32, 0.46, 0.0)) * GUN            # where the left palm meets the handguard, in the gun's own metres (x to the muzzle, y up)
BUTT = V((-1.56, 0.50, 0.0)) * GUN


def rot(axis, deg): return Matrix.Rotation(math.radians(deg), 4, axis)
def frame(x, y):
    """A turn whose x is [x] and whose y is as near [y] as can be."""
    x = x.normalized(); z = x.cross(y).normalized(); y = z.cross(x); return Matrix((x, y, z)).transposed()
def basis(a, b): """Columns a, b made square to a, a x b."""; a = a.normalized(); b = (b - a * a.dot(b)).normalized(); return Matrix((a, b, a.cross(b))).transposed()


class Body:
    def __init__(self, T, parent, order): self.T, self.parent, self.order = T, parent, order

    def follow(self, X, W, b):
        """Bone [b] where its parent puts it, turned as in [W] relative to that parent."""
        p = self.parent[b]; X[b] = X[p] @ (W[p].inverted() @ W[b]); return X[b]

    def spine(self, W, turns):
        """The pose [W] with extra turns (bone -> Matrix, in the world, about the joint), everything above following."""
        X = {}
        for b in self.order:
            p = self.parent[b]
            if p is None: X[b] = W[b].copy()
            else: self.follow(X, W, b)
            if b in turns: t = X[b].translation.copy(); X[b] = Matrix.Translation(t) @ turns[b] @ Matrix.Translation(-t) @ X[b]
        return X

    def arm(self, X, s, wrist, pole):
        """Bends arm [s] so that Wrist.[s] is at the matrix [wrist]; the elbow towards [pole]."""
        T = self.T; U, L, H = 'UpperArm.' + s, 'LowerArm.' + s, 'Wrist.' + s; a = X[U].translation; c = wrist.translation
        l1 = (T[L].translation - T[U].translation).length; l2 = (T[H].translation - T[L].translation).length; d = (c - a); D = min(d.length, (l1 + l2) * 0.998); d.normalize()
        k = (l1 * l1 - l2 * l2 + D * D) / (2 * D); h = math.sqrt(max(l1 * l1 - k * k, 0)); p = (pole - d * d.dot(pole)).normalized(); e = a + d * k + p * h; end = a + d * D
        hinge0 = (T[L].translation - T[U].translation).cross(V((0, -1, 0))); hinge = (e - a).cross(end - e)
        for b, x, y in ((U, a, e), (L, e, end)):
            q = {U: L, L: H}[b]; R = basis(y - x, hinge) @ basis(T[q].translation - T[b].translation, hinge0).transposed(); X[b] = Matrix.Translation(x) @ (R @ T[b].to_3x3()).to_4x4()
        X[H] = Matrix.Translation(end) @ wrist.to_3x3().to_4x4()
        return (c - a).length / (l1 + l2)

    def fingers(self, X, s, palm, curl, thumb=(20, 25), first=None):
        """Closes the fingers of hand [s] towards [palm] (the way the palm looks, world): [curl] degrees at the knuckle and the two joints after it (bone 1 is
        the bone in the palm), [first] for the first finger if it does something else."""
        T = self.T
        for f in F5:
            for i in (1, 2, 3, 4):
                b = '%s%d.%s' % (f, i, s)
                if b not in T: continue
                p = self.parent[b]; X[b] = X[p] @ (T[p].inverted() @ T[b]); y = (X[b].to_3x3() @ V((0, 1, 0))).normalized(); ax = y.cross(palm)
                deg = ((0,) + thumb + (0,))[i - 1] if f == 'Thumb' else ((0,) + (first if first and f == 'Index' else curl))[i - 1]
                if deg == 0 or ax.length < 1e-4: continue
                if i > 2: ax = ax if ax.dot(last) > 0 else -ax   # past a right angle the way to the palm turns round
                last = ax; t = X[b].translation.copy(); X[b] = Matrix.Translation(t) @ Matrix.Rotation(math.radians(deg), 4, ax.normalized()) @ X[b].to_3x3().to_4x4()

    def hold(self, W, style, kick=0.0, away=0.0, to=None):
        """One pose [W] with the rifle: [style] 'low', 'run' or 'aim'; [kick] metres back (a shot); the left hand [away] (0..1) from the handguard on its way to [to]
        ('mag' or 'belt')."""
        T = self.T; Z = V((0, 0, 1)); fwd = V((0, -1, 0)); left = V((1, 0, 0))
        if style == 'aim':
            X = self.spine(W, {'Abdomen': rot('Z', -9) @ rot('X', 3), 'Torso': rot('Z', -12) @ rot('X', 3), 'Chest': rot('Z', -10) @ rot('X', 2), 'Neck': rot('Z', 15) @ rot('X', 2), 'Head': rot('Z', 14) @ rot('Y', -10) @ rot('X', -6)})
            sh = X['UpperArm.R'].translation; aim = fwd; up = Z; G = frame(aim, up); o = sh + left * 0.045 + fwd * 0.075 + Z * 0.005 - G @ BUTT + V((0, kick, kick * 0.25)); poles = (V((-0.75, 0.15, -0.9)), V((0.45, 0.10, -1.0)))
            if kick: G = Matrix.Rotation(-kick * 1.6, 3, 'X') @ G
        else:
            X = self.spine(W, {}); R = X['Chest'].to_3x3() @ T['Chest'].to_3x3().inverted(); c = X['Chest'].translation
            if style == 'low': d, u, o = V((0.62, -0.46, -0.58)), V((0.34, -0.45, 0.75)), V((-0.105, -0.205, -0.125))
            else: d, u, o = V((0.62, -0.30, 0.62)), V((-0.45, -0.45, 0.6)), V((-0.095, -0.215, -0.165))
            G = R @ frame(d, u); o = c + R @ o; poles = (R @ V((-0.9, 0.35, -0.6)), R @ V((1.0, 0.10, -0.55)))
        gun = Matrix.Translation(o) @ G.to_4x4()
        held = Matrix.Translation(HELD_POS) @ rot('Z', HELD_ROT); reach = [self.arm(X, 'R', gun @ held.inverted(), poles[0])]
        # the left hand: under the handguard, its fingers up the far side
        gx, gy, gz = [G.col[k].copy() for k in range(3)]; H = 'Wrist.L'; d0 = (T['Middle1.L'].translation - T[H].translation).normalized(); p0 = V((0, 0, -1)); out = X['UpperArm.R'].translation - o if style == 'aim' else X['Chest'].to_3x3() @ T['Chest'].to_3x3().inverted() @ fwd; far = gz if gz.dot(out) > 0 else -gz
        along, over = {'aim': (0.80, 0.62), 'low': (0.25, 0.97), 'run': (0.35, 0.94)}[style]; d = (gx * along + far * over - gy * 0.05).normalized(); palm = (gy + far * 0.10 - gx * 0.05).normalized(); R = basis(d, palm) @ basis(d0, p0).transposed(); M = (R @ T[H].to_3x3()).to_4x4()
        at = gun @ (FORE - V((0.025 if style != 'aim' else 0, 0, 0))); M.translation = at - d * 0.100 - palm * 0.024
        if away > 0:   # to the magazine, or down to the belt for another
            goal = gun @ (V((0.92, -0.30, 0.0)) * GUN) - d * 0.085 - palm * 0.05 if to == 'mag' else X['Hips'].translation + V((0.17, -0.10, 0.06)); M.translation = M.translation.lerp(goal, away)
        reach.append(self.arm(X, 'L', M, poles[1])); self.fingers(X, 'L', palm, (58, 66, 40), (18, 25))
        # the right: round the grip, the first finger along the guard
        pr = (X['Wrist.R'].to_3x3() @ T['Wrist.R'].to_3x3().inverted()) @ V((0, 0, -1)); self.fingers(X, 'R', pr, (72, 84, 50), (25, 35), (34, 38, 15))
        self.reach = reach; self.gun = gun
        return X


SHOT = (0.0, 0.026, 0.030, 0.021, 0.013, 0.008, 0.004, 0.0015, 0.0)
def reload_path(t):
    """The left hand over a change of magazines, [t] 0..1: (how far away, where to)."""
    ease = lambda x: x * x * (3 - 2 * x)
    if t < 0.16: return ease(t / 0.16), 'mag'
    if t < 0.24: return 1.0, 'mag'
    if t < 0.42: return ease((t - 0.24) / 0.18), 'belt'
    if t < 0.50: return 1.0, 'belt'
    if t < 0.68: return 1.0 - ease((t - 0.50) / 0.18), 'belt'
    if t < 0.80: return 1.0, 'mag'
    return 1.0 - ease((t - 0.80) / 0.20), 'mag'


def clips(body, sample):
    """name -> frames: what a rifleman does. [sample](clip) gives a clip's frames."""
    out = {'Rifle_Idle': [body.hold(W, 'low') for W in sample('Idle_Neutral')], 'Rifle_Walk': [body.hold(W, 'low') for W in sample('Walk')], 'Rifle_Run': [body.hold(W, 'run') for W in sample('Run')],
        'Rifle_Hit': [body.hold(W, 'low') for W in sample('HitRecieve')], 'Rifle_Stagger': [body.hold(W, 'low') for W in sample('HitRecieve_2')]}
    stand = sample('Idle_Gun_Pointing'); out['Rifle_Aim'] = [body.hold(W, 'aim') for W in stand]; out['Rifle_Aim_Walk'] = [body.hold(W, 'aim') for W in sample('Walk')]
    out['Rifle_Shot'] = [body.hold(stand[0], 'aim', kick=k) for k in SHOT]; n = 44
    out['Rifle_Reload'] = [body.hold(stand[i % len(stand)], 'aim', 0.0, *reload_path(i / n)) for i in range(n + 1)]
    return out
