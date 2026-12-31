"""WP-222: the casting table: whose face each person has (a man 'm' or a woman 'w' of the scans' casting sheet: faces.who), how it is held, how the hair is cut and what the skin has seen. What they
wear, their colours and their age are said in cast.py; the mood given there is kept, [mood] here adds to it. [n]: how many locks (1: somebody one talks to at length)."""
import numpy as np
import grow, faces, skeleton as K
from person import rgb
from extras import skull
N2, N3 = .55, .42          # supporting people, passers-by


def cap_line(p, dy=0.0):
    """How high hair may stand under a cap (canon y)."""
    return skull(p)['top'] - p.J['Head'][1] - .066 + dy + K.build('men')['J']['Head'][1]
def crop(cap=False, dy=0.0, lash=.6, lash_col=(.05, .045, .04), **k): return lambda p, h, n: (grow.crop(p, h, seed=p.seed, n=n, under=cap_line(p, dy) if cap else None, **k), grow.lashes(p, lash, False, lash_col, 2))
def grey_crop(**k): return crop(**dict(dict(lash=.5, lash_col=(.16, .14, .12)), **k))
def tied(cap=False, dy=0.0, lash=.85, **k): return lambda p, h, n: (grow.drawn_back(p, h, seed=p.seed, n=n, under=cap_line(p, dy) if cap else None, **k), grow.lashes(p, lash, False))
def down(cap=False, lash=.85, **k): return lambda p, h, n: (grow.hang(p, h, seed=p.seed, n=n, under=cap_line(p) if cap else None, **k), grow.lashes(p, lash, False))
def permed(lash=.7, lash_col=(.08, .07, .06), **k): return lambda p, h, n: (grow.curls(p, h, seed=p.seed, n=n, **k), grow.lashes(p, lash, False, lash_col, 2))
def bald(**k): return lambda p, h, n: (setattr(p, 'bald', True), grow.lashes(p, .5, False, (.16, .14, .12), 2))
CROWN = lambda k=1.0: (lambda q: np.clip(k * 1.25 * np.exp(-(np.hypot(q[:, 0] / .050, (q[:, 2] + .010) / .062)) ** 2 * 1.1) * (q[:, 1] > .11), 0, .97))     # thin on top
BROW = lambda **k: k


H = dict(
    # --- the story ---
    zhen=dict(scan=('m', 15), n=1.0, mood=dict(mouthPress_L=.35, mouthPress_R=.35, smile=.13, brows=.12), hair=crop(sweep=.75, top=.043, fringe=.044, mess=.15), skin=dict(stubble=.35, lip='#b86f5c')),
    maya=dict(scan=('w', 35), n=1.0, mood=dict(mouthPress_L=.25, mouthPress_R=.25, smile=.14, squint=.18, eyeBlink_L=.05, eyeBlink_R=.05), hair=tied(), skin=dict(lip_a=.6, blush=.10), brow=BROW(thick=.95, arch=.5, dens=.95), eye=dict(iris='#22120a')),
    kao=dict(scan=('m', 3), n=1.0, only=dict(wide=.22, mouthPress_L=.3, mouthPress_R=.3, stern=.10), hair=grey_crop(cap=True, dy=.002, top=.018, side=.012, fringe=.012, high=.004, mess=.12), hair_col=.62, skin=dict(stubble=.28, crease=.4, bags=.5), brow=BROW(thick=1.15, wild=.8, a=.95), brow_grey=.45),
    lu=dict(scan=('m', 29), n=.7, mood=dict(brows=.15), hair=grey_crop(top=.022, side=.012, fringe=.020, back=.9, high=.008, mess=.10, lift=.25), hair_col=.66, skin=dict(stubble=.22, bags=.4), brow=BROW(thick=1.0, wild=.6, a=.9), brow_grey=.45),
    ah_hui=dict(scan=('w', 11), n=.62, mood=dict(smile=.14, squint=.15), hair=down(to=-.055, fringe=None, part=.022, volume=1.15, turn_in=1.0), brow=BROW(thick=.9, dens=.8, arch=.5), skin=dict(crease=.8, bags=.3, lip_a=.42)),
    captain_chen=dict(scan=('m', 36), n=.75, hair=grey_crop(cap=True, top=.020, side=.012, fringe=.012, mess=.14), hair_col=.58, skin=dict(stubble=.85, bags=.5, freckle=.5, moles=6), brow=BROW(thick=1.3, wild=1.0), brow_grey=.40, eye=dict(iris='#2b190f', white='#cfc4b2')),
    dr_lin=dict(scan=('w', 19), n=.68, mood=dict(mouthPress_L=.2, mouthPress_R=.2), hair=down(to=-.062, part=-.024, turn_in=.8, volume=.95), brow=BROW(thick=.9, arch=.4), skin=dict(bags=.6)),
    lulu=dict(scan=('w', 31), n=.66, mood=dict(smile=.10), hair=down(to=-.085, fringe=.076, part=.0, turn_in=.7, streak=('#7d3a96', .030, .075), lash=1.0), brow=BROW(thick=.9, arch=.6), skin=dict(lip_a=.55, crease=1.0), eye=dict(iris='#3a2010')),
    amy=dict(scan=('w', 58), n=.75, hair=tied(cap=True, bun=1.45, tie=(.0, .020, -.098), wisps=0), brow=BROW(thick=.9, arch=.5), skin=dict(lip_a=.6)),
    jun=dict(scan=('m', 11), n=.75, mood=dict(brows=.10), hair=crop(top=.052, side=.016, fringe=.050, sweep=.95, mess=.20), brow=BROW(thick=1.0), skin=dict(stubble=.30, bags=.5)),
    ho=dict(scan=('m', 32), n=.6, hair=grey_crop(cap=True, top=.018, side=.012, fringe=.012), hair_col=.35, skin=dict(stubble=.25), brow=BROW(thick=1.2), brow_grey=.15),
    fei=dict(scan=('m', 21), n=.8, hair=crop(top=.040, side=.010, fringe=.038, back=1.0, mess=.10, lift=.30, gloss=.22), brow=BROW(thick=1.25, arch=.3), skin=dict(stubble=.6, moles=4)),
    victor=dict(scan=('m', 57), n=.85, mood=dict(mouthSmile_R=.10), hair=crop(top=.050, side=.018, fringe=.048, part=-.030, back=.35, mess=.05, lift=.20, gloss=.25), hair_col=.22, brow=BROW(thick=.95, arch=.4), skin=dict(stubble=.12)),
    wang=dict(scan=('m', 58), n=.8, hair=lambda p, h, n: (grey_crop(top=.050, side=.020, fringe=.048, back=1.0, high=.010, mess=.08, lift=.22)(p, h, n), grow.beard(p, h, long=.042, seed=3, n=n)), hair_col=.96, skin=dict(stubble=.5, stub_col='#cfcac0', bags=.4), brow=BROW(thick=1.3, wild=1.4, long=1.1, dens=1.1), brow_grey=.85),
    sister_hsu=dict(scan=('w', 71), n=.6, hair=down(to=-.038, part=.020, turn_in=.6, volume=.95), brow=BROW(thick=.85, dens=.75), skin=dict(bags=.4)),
    ting=dict(scan=('w', 25), n=.68, mood=dict(wide=.15), hair=down(to=-.215, fringe=.074, part=.0, wild=.05, layers=.02, lash=.95), brow=BROW(thick=.85, dens=.85), skin=dict(crease=.9, freckle=.25), eye=dict(iris='#33200f')),
    mr_wu=dict(scan=('m', 14), n=.65, hair=grey_crop(top=.040, side=.015, fringe=.040, part=-.028, back=.25, high=.010, mess=.07, lift=.16), hair_col=.30, brow=BROW(thick=.95, dens=.9), skin=dict(stubble=.22, bags=.5)),
    porter=dict(scan=('m', 23), n=.55, hair=crop(top=.020, side=.009, fringe=.018, mess=.16, lift=.6), brow=BROW(thick=1.1), skin=dict(stubble=.5, bags=.5)),
    clerk=dict(scan=('m', 60), n=.65, hair=crop(top=.050, side=.014, fringe=.056, sweep=.5, mess=.12, lift=.35), brow=BROW(thick=.95), skin=dict(stubble=.08, freckle=.2)),
    neighbour=dict(scan=('m', 30), n=.5, hair=crop(top=.034, side=.018, fringe=.032, mess=.32, sweep=.2), brow=BROW(thick=1.0, wild=.5), skin=dict(stubble=.6, bags=.7)),
    neighbour_woman=dict(scan=('w', 34), n=.5, hair=down(to=-.074, part=.015, turn_in=.3, wild=.07), brow=BROW(thick=.9, dens=.85), skin=dict(bags=.6)),
    watch_man=dict(scan=('m', 17), n=.5, hair=crop(top=.022, side=.010, fringe=.020, mess=.18, lift=.55), brow=BROW(thick=1.15), skin=dict(stubble=.6)),
    watch_woman=dict(scan=('w', 16), n=.5, hair=tied(tail=.20, wisps=.8, loose=.1), brow=BROW(thick=.95)),
    # --- the side stories ---
    a_ming=dict(scan=('m', 5), n=.85, hair=crop(top=.034, side=.012, fringe=.030, sweep=.15, mess=.28, lift=.55), brow=BROW(thick=1.05), skin=dict(stubble=.22, moles=4)),
    hao=dict(scan=('m', 33), n=.6, hair=crop(cap=True, top=.024, side=.016, fringe=.02, mess=.22), brow=BROW(thick=1.0), skin=dict(stubble=.65, bags=.6)),
    mei_hui=dict(scan=('w', 59), n=.65, hair=permed(), brow=BROW(thick=.85, dens=.7), skin=dict(bags=.4)),
    mother=dict(scan=('w', 64), n=.75, hair=down(to=-.066, part=.024, turn_in=1.0, volume=1.05, gloss=.22), brow=BROW(thick=.85, arch=.6, dens=.85), skin=dict(lip_a=.62)),
    fang=dict(scan=('w', 20), n=.6, hair=tied(bun=1.5, tie=(.0, .060, -.106), wisps=.5, lash=.6), hair_col=.80, brow=BROW(thick=.8, dens=.65, a=.85), brow_grey=.5, skin=dict(bags=.6)),
    pei_shan=dict(scan=('w', 33), n=.7, hair=tied(tail=.22, wisps=.6), brow=BROW(thick=.9, dens=.9), skin=dict(moles=2)),
    pupil_girl=dict(scan=('w', 65), n=.6, hair=down(to=-.072, fringe=.074, part=.0, turn_in=.8), brow=BROW(thick=.85, dens=.85)),
    pupil_boy=dict(scan=('m', 18), n=.6, hair=crop(top=.036, side=.012, fringe=.036, sweep=.3, mess=.22, lift=.45), brow=BROW(thick=.95), skin=dict(freckle=.3)),
    pupil_boy2=dict(scan=('m', 22), n=.55, hair=crop(top=.044, side=.016, fringe=.050, sweep=.2, mess=.14), brow=BROW(thick=1.0)),
    mrs_tseng=dict(scan=('w', 57), n=.65, hair=permed(thick=.024, size=.0058, long=.050), brow=BROW(thick=.75, arch=1.0, dens=1.0), skin=dict(lip_a=.62, bags=.3)),
    bao=dict(scan=('m', 49), n=.6, hair=grey_crop(top=.036, side=.015, fringe=.034, part=.026, back=.3, high=.012, mess=.07, lift=.14, thin=CROWN(.7)), hair_col=.55, brow=BROW(thick=1.05), brow_grey=.35, skin=dict(stubble=.25, bags=.6)),
    mrs_yeh=dict(scan=('w', 67), n=.6, hair=tied(bun=1.4, tie=(.0, .056, -.106), wisps=.7, loose=.08, lash=.55), hair_col=.90, brow=BROW(thick=.8, dens=.55, a=.8), brow_grey=.6, skin=dict(bags=.6, blush=.35)),
    mr_yeh=dict(scan=('m', 34), n=.6, hair=grey_crop(top=.026, side=.014, fringe=.024, back=.9, high=.016, mess=.10, lift=.14, thin=CROWN(.9)), hair_col=.94, brow=BROW(thick=1.15, wild=1.2, a=.9), brow_grey=.75, skin=dict(stubble=.18, bags=.6)),
    bride=dict(scan=('w', 6), n=.8, hair=tied(bun=1.7, tie=(.0, .085, -.100), wisps=1.0, lash=1.05), brow=BROW(thick=.9, arch=.6), skin=dict(lip_a=.75, crease=1.0), eye=dict(iris='#33200f')),
    bride_rain=dict(scan=('w', 6), n=.7, hair=tied(bun=1.6, tie=(.0, .085, -.100), wisps=1.6, loose=.12, lash=1.0), brow=BROW(thick=.9, arch=.6), skin=dict(lip_a=.55, crease=1.0), eye=dict(iris='#33200f')),
    groom=dict(scan=('m', 10), n=.65, hair=crop(top=.044, side=.014, fringe=.042, part=-.026, back=.3, mess=.14, lift=.25), brow=BROW(thick=1.05), skin=dict(stubble=.5)),
    hsieh=dict(scan=('m', 19), n=.6, hair=grey_crop(top=.018, side=.010, fringe=.016, high=.012, mess=.10, lift=.45), hair_col=.86, brow=BROW(thick=1.1, wild=.9), brow_grey=.6, skin=dict(stubble=.3, bags=.5)),
    a_zhu=dict(scan=('w', 49), n=.55, hair=tied(tie=(.0, .050, -.104), tail=.16, wisps=1.4, loose=.12), brow=BROW(thick=.85, dens=.8), skin=dict(bags=.9)),
    grandma_lin=dict(scan=('w', 3), n=1.0, only=dict(smile=.55, squint=.25), hair=permed(lash=.5, lash_col=(.20, .17, .15)), hair_col='#e0ddd7', skin=dict(blush=.30, bags=.6, lip='#a8604f', lip_a=.45), brow=BROW(thick=.8, dens=.55, a=.75, arch=.4), brow_grey=.55, root_grey=1.0, eye=dict(iris='#2b1c14', white='#d3c9ba')),
    guest=dict(scan=('m', 2), n=.5, hair=crop(top=.040, side=.016, fringe=.038, part=.028, back=.2, mess=.22, lift=.2), brow=BROW(thick=1.0), skin=dict(stubble=.5, bags=.6)),
    mr_liao=dict(scan=('m', 25), n=.55, hair=grey_crop(top=.022, side=.016, fringe=.016, back=.8, high=.030, mess=.10, lift=.10, thin=CROWN(1.0)), hair_col=.96, brow=BROW(thick=1.1, wild=1.2, a=.9), brow_grey=.8, skin=dict(stubble=.15, bags=.7)),
    mrs_liao=dict(scan=('w', 43), n=.6, hair=permed(thick=.018, size=.0050, long=.042, lash=.5, lash_col=(.20, .17, .15)), hair_col=.92, brow=BROW(thick=.75, dens=.5, a=.75), brow_grey=.6, skin=dict(bags=.6)),
    chiu=dict(scan=('m', 48), n=.6, hair=grey_crop(top=.032, side=.014, fringe=.030, mess=.22, lift=.45, high=.008), hair_col=.45, brow=BROW(thick=1.1, wild=.8), brow_grey=.3, skin=dict(stubble=.5, freckle=.5, bags=.4)),
    kuei=dict(scan=('w', 12), n=.65, mood=dict(cheekPuff_L=.06, cheekPuff_R=.06), hair=permed(thick=.023, size=.0056, long=.050), brow=BROW(thick=.9, dens=.8, arch=.6), skin=dict(blush=.4)),
    hung=dict(scan=('m', 16), n=.6, hair=crop(top=.046, side=.015, fringe=.044, part=-.030, back=.45, mess=.04, lift=.16, gloss=.2), hair_col=.12, brow=BROW(thick=1.1), skin=dict(stubble=.10)),
    a_tu=dict(scan=('m', 46), n=.55, hair=crop(cap=True, top=.018, side=.011, fringe=.012), hair_col=.25, brow=BROW(thick=1.2, wild=.4), skin=dict(stubble=.45, freckle=.4)),
    penglai_guard=dict(scan=('m', 31), n=.3, hair=crop(cap=True, dy=-.030, top=.012, side=.009, fringe=.01), brow=BROW(thick=1.05), skin=dict(stubble=.2)),
    port_guard=dict(scan=('m', 35), n=.45, hair=crop(cap=True, top=.016, side=.009, fringe=.012), brow=BROW(thick=1.0), skin=dict(stubble=.2)),
    crew_guard=dict(scan=('m', 55), n=.5, hair=crop(top=.024, side=.010, fringe=.022, mess=.26, lift=.55), brow=BROW(thick=1.25, wild=.4), skin=dict(stubble=.75, moles=4)),
    ko=dict(scan=('m', 24), n=.85, hair=crop(top=.011, side=.007, fringe=.010, mess=.10, lift=.30), brow=BROW(thick=1.15, arch=-.2), skin=dict(stubble=.65)),
    # --- the infected ---
    infected=dict(scan=('m', 26), n=.40, mood=dict(noseSneer_L=.5, noseSneer_R=.25, jawLeft=.4, mouthUpperUp_L=.5), hair=crop(top=.040, side=.018, fringe=.040, sweep=.4, mess=.50, lift=.30, gloss=.15), skin=dict(stubble=.5)),
    inf_dress=dict(scan=('w', 26), n=.55, mood=dict(noseSneer_R=.5, mouthLowerDown_L=.5, jawRight=.4), hair=down(to=-.235, part=.030, wild=.10, layers=.10, gloss=.12, volume=.9), skin=dict()),
    inf_vendor=dict(scan=('w', 45), n=.40, mood=dict(mouthLowerDown_L=.5, mouthLowerDown_R=.4, noseSneer_L=.3), hair=down(cap=True, to=-.050, wild=.22, layers=.03, gloss=.15), skin=dict()),
    inf_runner=dict(scan=('m', 13), n=.40, mood=dict(noseSneer_L=.6, noseSneer_R=.6, mouthUpperUp_L=.4, mouthUpperUp_R=.5), hair=crop(top=.036, side=.012, fringe=.034, mess=.45, lift=.35, gloss=.15), skin=dict(stubble=.25)),
    inf_brute=dict(scan=('m', 20), n=.30, mood=dict(noseSneer_L=.5, noseSneer_R=.5, browDown_L=.4, browDown_R=.4), hair=crop(cap=True, top=.012, side=.009, fringe=.01), skin=dict(stubble=.7), own=.8),
    inf_patient=dict(scan=('m', 9), n=.3, mood=dict(jawLeft=.6, mouthLeft=.4), hair=bald(), skin=dict(stubble=.3)),
    inf_crawler=dict(scan=('m', 27), n=.40, mood=dict(noseSneer_L=.6, mouthStretch_L=.5, mouthStretch_R=.4), hair=crop(top=.038, side=.018, fringe=.044, mess=.50, lift=.25, gloss=.12), skin=dict(stubble=.35)),
    inf_ming=dict(scan=('m', 5), n=.55, mood=dict(noseSneer_L=.15), hair=crop(top=.034, side=.012, fringe=.030, sweep=.15, mess=.45, lift=.40, gloss=.18), skin=dict(stubble=.3)),
    inf_victor=dict(scan=('m', 57), n=.55, mood=dict(noseSneer_R=.4, jawRight=.3), hair=crop(top=.050, side=.018, fringe=.050, part=-.030, mess=.32, lift=.20, gloss=.18), skin=dict(stubble=.3)),
    inf_student=dict(scan=('m', 50), n=.40, mood=dict(mouthUpperUp_R=.6, noseSneer_R=.6, jawLeft=.3), hair=crop(top=.046, side=.016, fringe=.050, mess=.45, lift=.25, gloss=.15), skin=dict()),
)


GREY = lambda k, dark='#241d19', light='#dcd9d2': '#%02x%02x%02x' % tuple(int(x * 255) for x in rgb(dark) * (1 - k) + rgb(light) * k)
def colour(x, h): return h if x is None else x if isinstance(x, str) else GREY(x)
def hair_of(p, h):
    """The hair of a person with a scanned head, once; [h]: its colour in cast.py."""
    if getattr(p, 'haired', False): return []
    e = H[p.name]; p.haired = True; p.hair_col = colour(e.get('hair_col'), h); n = e.get('n', .5); grow.WIDE = float(np.clip(n, .3, 1) ** -.42); e['hair'](p, p.hair_col, n); grow.WIDE = 1.0; return [q for q in p.hair]
def mood_of(name, raw):
    e = H[name]
    if 'only' in e: return e['only']
    k = dict(smile=.95, sad=.75, stern=.80, brows=.60, tired=.45, wide=.5, open_=1.0); m = {a: b * k[a] for a, b in raw.items() if b}
    for a, b in e.get('mood', {}).items(): m[a] = m.get(a, 0) + b
    return m
