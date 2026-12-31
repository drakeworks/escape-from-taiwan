"""WP-220: how different people stand and shamble: made from the clips there are, by turning backs and bending arms (holds.Body). Blender's axes: z up, the people look to -y, their left is +x.
Idle_Old, Walk_Old: a back that has carried things for seventy years; Idle_Back: hands clasped behind; Idle_Front: before; Idle_Hip: one on the hip; ..._Old: with the bent back.
Zombie_Walk_B, _Idle_B: twisted, one arm dead; Zombie_Walk_C, _Idle_C: reaching."""
import math
from mathutils import Matrix, Vector
from holds import basis, rot
V = Vector
STOOP = {'Abdomen': rot('X', 5), 'Torso': rot('X', 8), 'Chest': rot('X', 9), 'Neck': rot('X', 5), 'Head': rot('X', -15)}


def legs(body, X, feet, pole=V((0, -1, 0))):
    """Bends the legs so that the feet stay at [feet] when the hips have moved."""
    T = body.T
    for s in ('L', 'R'):
        U, L, F = 'UpperLeg.' + s, 'LowerLeg.' + s, 'Foot.' + s; h, a = X[U].translation.copy(), feet[F].translation; l1, l2 = (T[L].translation - T[U].translation).length, (T[F].translation - T[L].translation).length; d = a - h; D = min(d.length, (l1 + l2) * .9995); d.normalize(); k = (l1 * l1 - l2 * l2 + D * D) / (2 * D); q = math.sqrt(max(l1 * l1 - k * k, 0)); p = (pole - d * d.dot(pole)).normalized(); kn = h + d * k + p * q; en = h + d * D
        for b, x, y, c in ((U, h, kn, L), (L, kn, en, F)): R = X[b].to_3x3(); now = R @ (T[b].inverted() @ T[c].translation); X[b] = Matrix.Translation(x) @ (now.rotation_difference(y - x).to_matrix() @ R).to_4x4()
        X[F] = Matrix.Translation(en) @ feet[F].to_3x3().to_4x4()
    return X
def sink(body, W, d):
    X = {b: m.copy() for b, m in W.items()}
    for b in X:
        if b not in ('Root', 'Foot.L', 'Foot.R', 'PT.L', 'PT.R'): X[b].translation += d
    return legs(body, X, W)
def old(body, W, k=1.0): X = body.spine(sink(body, W, V((0, .012, -.016)) * k), STOOP); return X
def hand(body, X, s, at, d, palm, pole, curl=(22, 28, 18)):
    T = body.T; H = 'Wrist.' + s; d, palm = V(d).normalized(), V(palm).normalized(); d0 = (T['Middle1.' + s].translation - T[H].translation).normalized(); R = basis(d, palm) @ basis(d0, V((0, 0, -1))).transposed(); body.arm(X, s, Matrix.Translation(at) @ (R @ T[H].to_3x3()).to_4x4(), V(pole)); body.fingers(X, s, palm, curl, (12, 18)); return X
def flip(v, k): return V((v[0] * k, v[1], v[2]))
def behind(body, W, X=None):
    X = X or {b: m.copy() for b, m in W.items()}; o = X['Hips'].translation
    for s, k in (('L', 1), ('R', -1)): hand(body, X, s, o + V((k * .085, .175 + (.022 if k < 0 else 0), .055 - (.018 if k < 0 else 0))), flip((-.92, .05, -.38), k), (0, 1, 0), flip((.95, .55, -.30), k), (34, 40, 26))
    return X
def before(body, W, X=None):
    X = X or {b: m.copy() for b, m in W.items()}; o = X['Hips'].translation
    for s, k in (('L', 1), ('R', -1)): hand(body, X, s, o + V((k * .088, -.225 - (.020 if k > 0 else 0), .035 + (.012 if k > 0 else 0))), flip((-.80, .02, -.60), k), (0, 1, -.1), flip((.95, .40, -.45), k), (26, 34, 22))
    return X
def on_hip(body, W, X=None):
    X = X or {b: m.copy() for b, m in W.items()}; o = X['Hips'].translation; return hand(body, X, 'R', o + V((-.205, .045, .150)), (.42, -.84, -.34), (1, .1, 0), (-1, .45, .05), (18, 30, 20))
def dead_arm(body, X, s='L'):
    k = 1 if s == 'L' else -1; a = X['UpperArm.' + s].translation; l = (body.T['LowerArm.' + s].translation - body.T['UpperArm.' + s].translation).length + (body.T['Wrist.' + s].translation - body.T['LowerArm.' + s].translation).length
    return hand(body, X, s, a + V((k * .14, -.05, -1)).normalized() * l * .985, (k * .05, -.05, -1), (-k, .2, 0), (k * .4, 1, 0), (18, 24, 16))
def twisted(body, W): X = body.spine(W, {'Abdomen': rot('Y', 6), 'Torso': rot('Z', 14) @ rot('Y', 9), 'Chest': rot('Y', 7) @ rot('X', 6), 'Neck': rot('Y', -14), 'Head': rot('Y', -20) @ rot('X', 8)}); return dead_arm(body, X)
def reaching(body, W, t):
    X = body.spine(W, {'Torso': rot('X', 4), 'Head': rot('X', -4) @ rot('Y', 5)}); c = X['Chest'].translation
    for s, k in (('L', 1), ('R', -1)): w = math.sin(t * 6.2832 + (0 if k > 0 else 2.1)); hand(body, X, s, c + V((k * (.17 + .02 * w), -.50 - .035 * w, .06 + .05 * w + (.05 if k > 0 else -.03))), (-k * .10, -.95, .18 - .25 * w), (-k * .25, .0, -1), (k * .8, .1, -.9), (30, 42, 26))
    return X


def clips(body, sample, made):
    """[sample](clip): the frames of one of the pack's own; [made]: name -> frames of those carried over."""
    LOOK = {'Neck': rot('X', -12), 'Head': rot('X', -26)}   # the library's shamble looks at its feet: these look where they are going
    for k in ('Zombie_Idle_Loop', 'Zombie_Walk_Fwd_Loop'): made[k][:] = [body.spine(W, LOOK) for W in made[k]]
    st, wk = sample('Idle_Neutral'), sample('Walk'); zi, zw = made['Zombie_Idle_Loop'], made['Zombie_Walk_Fwd_Loop']; tk = made.get('Idle_Talking_Loop'); n = len(zw) - 1; m = len(zi) - 1
    o = {'Idle_Old': [old(body, W) for W in st], 'Walk_Old': [old(body, W) for W in wk], 'Idle_Back': [behind(body, W) for W in st], 'Idle_Front': [before(body, W) for W in st], 'Idle_Hip': [on_hip(body, W) for W in st]}
    o['Idle_Back_Old'] = [behind(body, None, old(body, W, .8)) for W in st]; o['Idle_Front_Old'] = [before(body, None, old(body, W, .8)) for W in st]; o['Talk_Old'] = [old(body, W, .8) for W in tk]
    o['Zombie_Walk_B'] = [twisted(body, W) for W in zw]; o['Zombie_Idle_B'] = [twisted(body, W) for W in zi]; o['Zombie_Walk_C'] = [reaching(body, W, i / n) for i, W in enumerate(zw)]; o['Zombie_Idle_C'] = [reaching(body, W, i / m) for i, W in enumerate(zi)]
    return o
