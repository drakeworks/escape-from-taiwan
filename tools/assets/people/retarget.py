"""WP-168: python3 tools/assets/people/retarget.py [out folder]: writes anim_men.glb and anim_women.glb: the new people's
skeletons with every clip the game needs ([men] or [women] after the folder: only those; the two can be made side by side), their own packs' 24 and those carried over from the Universal Animation
Libraries (assets/open/animations) and the old infected's crawl. The files hold one invisible triangle, so that the
skeleton comes in as one. Each carried-over bone takes the source bone's turn from its rest, after the two rests are laid
in line; the hips' travel is scaled by leg length; the feet go where the shins put them."""
import bpy, math, os, sys, json
from mathutils import Matrix, Vector, Quaternion
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); import holds, hands, settle, shambles, numpy as np, skeleton as SK; ROOT = os.path.abspath(HERE + '/../../..'); OUT = sys.argv[1] if len(sys.argv) > 1 else ROOT + '/assets/people/clips'
SIDE = ('L', 'R'); F5 = ('Index', 'Middle', 'Ring', 'Pinky', 'Thumb')

def ual1():
    m = {'Body': 'DEF-hips', 'Hips': 'DEF-hips', 'Abdomen': 'DEF-spine.001', 'Torso': 'DEF-spine.002', 'Chest': 'DEF-spine.003', 'Neck': 'DEF-neck', 'Head': 'DEF-head'}
    for s in SIDE:
        m.update({'Shoulder.' + s: 'DEF-shoulder.' + s, 'UpperArm.' + s: 'DEF-upper_arm.' + s, 'LowerArm.' + s: 'DEF-forearm.' + s, 'Wrist.' + s: 'DEF-hand.' + s, 'UpperLeg.' + s: 'DEF-thigh.' + s, 'LowerLeg.' + s: 'DEF-shin.' + s, 'Foot.' + s: 'DEF-foot.' + s})
        for f in F5:
            for i in (1, 2, 3): m['%s%d.%s' % (f, i, s)] = 'DEF-%s.0%d.%s' % ('thumb' if f == 'Thumb' else 'f_' + f.lower(), i, s)
    return m
def ual2():
    m = {'Body': 'pelvis', 'Hips': 'pelvis', 'Abdomen': 'spine_01', 'Torso': 'spine_02', 'Chest': 'spine_03', 'Neck': 'neck_01', 'Head': 'Head'}
    for s in SIDE:
        t = s.lower(); m.update({'Shoulder.' + s: 'clavicle_' + t, 'UpperArm.' + s: 'upperarm_' + t, 'LowerArm.' + s: 'lowerarm_' + t, 'Wrist.' + s: 'hand_' + t, 'UpperLeg.' + s: 'thigh_' + t, 'LowerLeg.' + s: 'calf_' + t, 'Foot.' + s: 'foot_' + t})
        for f in F5:
            for i in (1, 2, 3): m['%s%d.%s' % (f, i, s)] = '%s_0%d_%s' % (f.lower(), i, t)
    return m
def old():
    m = {k: k for k in ('Body', 'Hips', 'Abdomen', 'Torso', 'Neck', 'Head')}; m['Chest'] = 'Torso'
    for s in SIDE: m.update({k + s: k + s for k in ('Shoulder.', 'UpperArm.', 'LowerArm.', 'UpperLeg.', 'LowerLeg.', 'Foot.')})
    return m
SOURCES = [('assets/open/animations/universal_1.glb', ual1(), ['Crouch_Idle_Loop', 'Crouch_Fwd_Loop', 'Death01', 'Fixing_Kneeling', 'Hit_Chest', 'Hit_Head', 'Idle_Loop', 'Idle_Talking_Loop', 'PickUp_Table', 'Punch_Cross', 'Push_Loop', 'Sitting_Idle_Loop', 'Sitting_Talking_Loop', 'Sitting_Enter', 'Sitting_Exit', 'Pistol_Reload', 'Driving_Loop']),
    ('assets/open/animations/universal_2.glb', ual2(), ['Zombie_Idle_Loop', 'Zombie_Walk_Fwd_Loop', 'Zombie_Scratch', 'Hit_Knockback', 'LayToIdle', 'Idle_FoldArms_Loop', 'Idle_TalkingPhone_Loop', 'Walk_Carry_Loop', 'Yes', 'TreeChopping_Loop', 'Sword_Regular_B']),
    ('tools/assets/people/source/old/Zombie_Basic.gltf', old(), ['Crawl', 'Run_Arms', 'Run_Attack'])]

def load(f):
    b4 = set(bpy.data.objects); a4 = set(bpy.data.actions); bpy.ops.import_scene.gltf(filepath=f); new = [o for o in bpy.data.objects if o not in b4]
    arm = [o for o in new if o.type == 'ARMATURE'][0]; acts = {a.name.split('.')[0]: a for a in bpy.data.actions if a not in a4}
    for t in (arm.animation_data.nla_tracks if arm.animation_data else []): t.mute = True
    return arm, acts, new
def assign(arm, act):
    arm.animation_data_create(); arm.animation_data.action = act
    if hasattr(arm.animation_data, 'action_slot') and act and len(act.slots): arm.animation_data.action_slot = act.slots[0]

def build(kind):
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
    old, acts, new = load('%s/source/%s/clips.glb' % (HERE, kind))
    for o in new:
        if o is not old: bpy.data.objects.remove(o, do_unlink=True)
    T0 = {b.name: old.matrix_world @ b.matrix_local for b in old.data.bones}; k0 = SK.LIKE[kind]; order = [b.name for b in old.data.bones]; speeds = {}
    # our own skeleton: the pack's bones and turns with a real body's lengths (skeleton.py)
    ax = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))); N = SK.build(kind)['T']; arm = old.copy(); arm.data = old.data.copy(); sc.collection.objects.link(arm); arm.animation_data_clear(); arm.matrix_world = Matrix(); old.name = 'Old'; arm.name = 'Rig'
    T = {b: Matrix.Translation(ax @ Vector(N[b][:3, 3])) @ T0[b].to_3x3().normalized().to_4x4() for b in order}; bpy.context.view_layer.objects.active = arm; bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.ops.object.mode_set(mode='EDIT')
    for eb in arm.data.edit_bones: eb.use_connect = False
    for b in order: eb = arm.data.edit_bones[b]; l = eb.length; eb.matrix = T[b]; eb.length = l
    bpy.ops.object.mode_set(mode='OBJECT'); worst = max((T[b].translation - (arm.matrix_world @ arm.data.bones[b].matrix_local).translation).length + (T[b].to_quaternion().rotation_difference((arm.matrix_world @ arm.data.bones[b].matrix_local).to_quaternion())).angle % 6.28318 for b in order); print('rest off by', round(worst, 5)); T = {b.name: arm.matrix_world @ b.matrix_local for b in arm.data.bones}
    par_ = {b.name: (b.parent.name if b.parent else None) for b in arm.data.bones}
    def tw(a, b): return a.rotation_difference(b).to_matrix()
    def carry(P):
        """A pose of the pack's own skeleton (world matrices) on ours: every turn kept, the feet where they were, the knees bent to suit."""
        W = {}
        for b in order:
            p = par_[b]; R = P[b].to_3x3().normalized()
            if b in ('Root', 'Body') or b.startswith('PT'): pos = P[b].translation * k0
            elif b.startswith('Foot'): pos = P[b].translation * k0 + R @ T0[b].to_3x3().normalized().transposed() @ (T[b].translation - T0[b].translation * k0)
            else: pos = W[p] @ (T[p].inverted() @ T[b].translation)
            W[b] = Matrix.Translation(pos) @ R.to_4x4()
        for s in SIDE:
            U, L, F_ = 'UpperLeg.' + s, 'LowerLeg.' + s, 'Foot.' + s; h, a = W[U].translation.copy(), W[F_].translation.copy(); l1, l2 = (T[L].translation - T[U].translation).length, (T[F_].translation - T[L].translation).length; d = a - h; D = min(d.length, (l1 + l2) * .9995); d.normalize(); kx = (l1 * l1 - l2 * l2 + D * D) / (2 * D); hh = math.sqrt(max(l1 * l1 - kx * kx, 0))
            pole = P[L].translation * k0 - (P[U].translation * k0 + P[F_].translation * k0) / 2; pole = pole - d * d.dot(pole)
            if pole.length < 1e-3: pole = Vector((0, -1, 0)) - d * d.dot(Vector((0, -1, 0)))
            kn = h + d * kx + pole.normalized() * hh; en = h + d * D
            for b, x, y, c in ((U, h, kn, L), (L, kn, en, F_)): R = W[b].to_3x3(); now = R @ (T[b].inverted() @ T[c].translation); W[b] = Matrix.Translation(x) @ (tw(now, y - x) @ R).to_4x4()
            W[F_] = Matrix.Translation(en) @ W[F_].to_3x3().to_4x4()
        return W
    def poses(act):
        assign(old, act); a, b_ = [int(round(v)) for v in act.frame_range]; out = []
        for f in range(a, b_ + 1): sc.frame_set(f); out.append(carry({b: old.matrix_world @ old.pose.bones[b].matrix for b in order}))
        return out
    def dirs(M, b): return (M[b].to_3x3() @ Vector((0, 1, 0))).normalized()
    made = {}; owned = {n: poses(a) for n, a in acts.items()}
    for n, sides in hands.RESTS.items(): [hands.relax(holds.Body(T, par_, order), W, s) for W in owned.get(n, []) for s in sides]      # no fingers spread wide (KI-088)
    for path, mp, want in SOURCES:
        sarm, sacts, snew = load(ROOT + '/' + path); S = {b.name: sarm.matrix_world @ b.matrix_local for b in sarm.data.bones}; mp = {k: v for k, v in mp.items() if v in S and k in T}
        child = {'UpperArm.': 'LowerArm.', 'LowerArm.': 'Wrist.', 'UpperLeg.': 'LowerLeg.', 'LowerLeg.': 'Foot.', 'Shoulder.': 'UpperArm.'}; align = {}
        for b in mp:   # lay the target's rest bone along the source's: by joints for the limbs, the same turn for hands and fingers
            q = Matrix.Identity(4)
            pre = b[:-1]
            if pre in child and child[pre] + b[-1] in mp:
                c = child[pre] + b[-1]; dt = T[c].translation - T[b].translation; ds = S[mp[c]].translation - S[mp[b]].translation; q = dt.rotation_difference(ds).to_matrix().to_4x4()
            elif b[-2:] in ('.L', '.R') and not b.startswith('Foot'): q = align.get('LowerArm.' + b[-1], q)
            align[b] = q
        ratio = (T['UpperLeg.L'].translation.z) / max(0.01, S[mp['UpperLeg.L']].translation.z); inv = arm.matrix_world.inverted()
        for name in want:
            if name not in sacts: print('MISSING', name, [k for k in sacts][:5]); continue
            assign(sarm, sacts[name]); f0, f1 = [int(round(v)) for v in sacts[name].frame_range]; act = bpy.data.actions.new(name); act.use_fake_user = True; frames = []
            base = None
            for f in range(f0, f1 + 1):
                sc.frame_set(f); P = {b: sarm.matrix_world @ sarm.pose.bones[mp[b]].matrix for b in mp}; W = {}
                for b in order:
                    par = arm.data.bones[b].parent
                    if b in mp:
                        R = (P[b].to_3x3().normalized() @ S[mp[b]].to_3x3().normalized().inverted()).to_4x4() @ align[b] @ T[b].to_3x3().normalized().to_4x4()
                        if b == 'Body': pos = T[b].translation + (P[b].translation - S[mp[b]].translation) * ratio
                        elif b.startswith('Foot'): sh = 'LowerLeg.' + b[-1]; pos = W[sh] @ (T[sh].inverted() @ T[b].translation)
                        else: pos = W[par.name] @ (T[par.name].inverted() @ T[b].translation)
                        W[b] = Matrix.Translation(pos) @ R
                    else: W[b] = (W[par.name] @ T[par.name].inverted() @ T[b]) if par else T[b].copy()
                frames.append(W)
            low = min(min(W['Foot.L'].translation.z, W['Foot.R'].translation.z) for W in frames); rest = T['Foot.L'].translation.z
            made[name] = (act, frames, f0)
        assign(sarm, None)
        for o in snew: bpy.data.objects.remove(o, do_unlink=True)
    def about(R, a):
        """How far [R] turns about the axis [a], in radians."""
        q = R.to_quaternion(); return (2 * math.atan2(q.x * a.x + q.y * a.y + q.z * a.z, q.w) + math.pi) % (2 * math.pi) - math.pi
    def wring(frames):
        """The turn of a hand about its forearm shared out along it, as the two bones in there do: all of it at the wrist wrung the forearm thin (WP-220). The hand stays where it is."""
        most = 0
        for s in SIDE:
            U, L, H = 'UpperArm.' + s, 'LowerArm.' + s, 'Wrist.' + s; was = None
            for W in frames:
                a = (W[H].translation - W[L].translation).normalized(); R = lambda b: W[b].to_3x3().normalized(); t = lambda b: T[b].to_3x3().normalized()
                elbow = about(R(L) @ (R(U) @ t(U).inverted() @ t(L)).inverted(), a); wrist = about(R(H) @ (R(L) @ t(L).inverted() @ t(H)).inverted(), a); all_ = elbow + wrist
                all_ = (all_ + math.pi) % (2 * math.pi) - math.pi if was is None else was + (all_ - was + math.pi) % (2 * math.pi) - math.pi; was = all_; most = max(most, abs(all_))
                W[L] = Matrix.Translation(W[L].translation) @ (Matrix.Rotation(all_ * .46 - elbow, 3, a) @ R(L)).to_4x4()
        return most
    def write(act, frames):
        w = wring(frames); w > 2.3 and print('  a hand turned %d degrees in %s' % (math.degrees(w), act.name))
        assign(arm, act)
        for i, W in enumerate(frames):
            for b in order:
                pb = arm.pose.bones[b]; par = pb.parent; L = T[par.name].inverted() @ T[b] if par else T[b]; M = (W[par.name] @ L).inverted() @ W[b] if par else T[b].inverted() @ W[b]
                q = M.to_quaternion(); pb.rotation_mode = 'QUATERNION'
                if i and q.dot(prev[b]) < 0: q.negate()
                if i == 0 and b == order[0]: pass
                prev[b] = q; pb.rotation_quaternion = q; pb.location = M.translation; pb.scale = (1, 1, 1); pb.keyframe_insert('rotation_quaternion', frame=i); 
                if b in ('Body', 'Foot.L', 'Foot.R', 'Hips'): pb.keyframe_insert('location', frame=i)
    prev = {}
    for n, frames in hands.runs(holds.Body(T, par_, order), owned['Run']).items(): act = bpy.data.actions.new(n); act.use_fake_user = True; made[n] = (act, frames, 0)      # the infected's runs: a person's legs, arms that reach and swing (KI-088)
    if 'Idle_Loop' in made: [hands.relax(holds.Body(T, par_, order), W, s) for W in made['Idle_Loop'][1] for s in SIDE]
    stand = owned['Idle_Neutral']
    LEGS = [b for b in order if b in ('Root', 'Body', 'Hips') or b[:-2] in ('UpperLeg', 'LowerLeg', 'Foot', 'PT')]
    for n in ('Idle_Talking_Loop', 'Idle_TalkingPhone_Loop', 'Idle_FoldArms_Loop', 'Yes', 'PickUp_Table'):   # the libraries stand with their feet wide apart: their own legs under those
        if n not in made: continue
        act, frames, f0 = made[n]; k = len(frames)
        for i, W in enumerate(frames):
            L = stand[(i if i < len(stand) else i) % (len(stand) - 1)]; X = {}
            for b in order:
                par = arm.data.bones[b].parent
                X[b] = L[b] if b in LEGS else Matrix.Translation(X[par.name] @ (T[par.name].inverted() @ T[b].translation)) @ W[b].to_3x3().to_4x4()
            frames[i] = X
    if 'Crawl' in made:   # what a crawler dies of: from its crawl, chest and head down on the ground
        w0 = made['Crawl'][1][0]; frames = []
        for i in range(19):
            k = min(1.0, i / 12.0); k = k * k * (3 - 2 * k); X = dict(w0)
            for b in order:
                par = arm.data.bones[b].parent
                if b in ('Abdomen', 'Torso', 'Chest', 'Neck', 'Head') or any(b.startswith(q) for q in ('Shoulder', 'UpperArm', 'LowerArm', 'Wrist') + F5):
                    turn = {'Abdomen': 10, 'Torso': 24, 'Chest': 34, 'Neck': 44, 'Head': 58}.get(b, 40 if 'Shoulder' in b else 52 if 'UpperArm' in b else 30) * k
                    X[b] = Matrix.Translation(X[par.name] @ (T[par.name].inverted() @ T[b].translation)) @ (Quaternion((1, 0, 0), math.radians(turn)).to_matrix().to_4x4() @ w0[b].to_3x3().to_4x4())
            frames.append(X)
        act = bpy.data.actions.new('Crawl_Death'); act.use_fake_user = True; made['Crawl_Death'] = (act, frames, 0)
    def sample(n): return owned[n]
    for n, frames in holds.clips(holds.Body(T, {b.name: (b.parent.name if b.parent else None) for b in arm.data.bones}, order), sample).items():   # both hands on a rifle (WP-203)
        act = bpy.data.actions.new(n); act.use_fake_user = True; made[n] = (act, frames, 0)
    import stances
    for n, frames in stances.clips(holds.Body(T, par_, order), sample, {k: v[1] for k, v in made.items()}).items(): act = bpy.data.actions.new(n); act.use_fake_user = True; made[n] = (act, frames, 0)   # how different people stand (WP-220)
    for n, frames in owned.items(): a = acts[n]; a.name = 'was_' + n; act = bpy.data.actions.new(n); act.use_fake_user = True; made[n] = (act, frames, 0)
    for n, frames in shambles.clips(holds.Body(T, par_, order), {k: v[1] for k, v in made.items()}).items(): act = made[n][0] if n in made else bpy.data.actions.new(n); act.use_fake_user = True; made[n] = (act, frames, 0)   # how the infected strike, take a blow and crawl (WP-231)
    flesh = settle.Flesh(ROOT + ('/assets/people/zhen.gltf' if kind == 'men' else '/assets/people/ah_hui.gltf'))
    for n, (act, frames, f0) in made.items(): a, b_ = settle.settle(n, frames, holds.Body(T, par_, order), flesh); max(abs(a), abs(b_)) > .03 and print('  settled %-22s %+.3f to %+.3f m' % (n, a, b_))
    for n, (act, frames, f0) in made.items(): prev.clear(); write(act, frames)
    bpy.data.objects.remove(old, do_unlink=True)
    # how fast each moving clip's feet go over the ground: the sweep of the foot that is down
    allacts = {n: v[0] for n, v in made.items()}
    for n in ('Walk', 'Run', 'Zombie_Walk_Fwd_Loop', 'Zombie_Run', 'Crawl', 'Crouch_Fwd_Loop', 'Walk_Carry_Loop', 'Sprint_Loop'):
        if n not in allacts: continue
        assign(arm, allacts[n]); a, b_ = [int(round(v)) for v in allacts[n].frame_range]; pts = []
        for f in range(a, b_ + 1): sc.frame_set(f); pts.append([(arm.matrix_world @ arm.pose.bones['Foot.' + s].matrix).translation.copy() for s in SIDE])
        d = []; low = [min(p[k].z for p in pts) for k in (0, 1)]
        for i in range(1, len(pts)):
            for k in (0, 1):
                if pts[i][k].z < low[k] + 0.02 and pts[i - 1][k].z < low[k] + 0.02: d.append((pts[i][k].y - pts[i - 1][k].y) * sc.render.fps)
        d = sorted(x for x in d if x > 0.05); speeds[n] = round(d[len(d) // 2], 2) if d else 0   # the middle one, of a foot on the ground
    assign(arm, None)
    for pb in arm.pose.bones: pb.matrix_basis = Matrix()
    me = bpy.data.meshes.new('dot'); me.from_pydata([(0, 0, 0), (0.001, 0, 0), (0, 0.001, 0)], [], [(0, 1, 2)]); o = bpy.data.objects.new('Dot', me); sc.collection.objects.link(o); o.parent = arm
    for b in order: o.vertex_groups.new(name=b)
    o.vertex_groups['Root'].add([0, 1, 2], 1, 'REPLACE'); o.modifiers.new('A', 'ARMATURE').object = arm
    for a in list(bpy.data.actions):
        if a.name not in [x.name for x in allacts.values()]: bpy.data.actions.remove(a)
    for n, a in allacts.items(): a.name = 'Idle_Stand' if n == 'Idle_Loop' else n.replace('_Loop', '')   # (Godot drops '_Loop' from names)
    arm.animation_data.action = None
    for t in list(arm.animation_data.nla_tracks): arm.animation_data.nla_tracks.remove(t)
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); o.select_set(True); bpy.context.view_layer.objects.active = arm; f = '%s/anim_%s.glb' % (OUT, kind)
    bpy.ops.export_scene.gltf(filepath=f, use_selection=True, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS', export_yup=True, export_force_sampling=True, export_optimize_animation_size=False)
    print('EXPORT', kind, os.path.getsize(f) // 1024, 'KB', len(allacts), 'clips', json.dumps(speeds))
os.makedirs(OUT, exist_ok=True)
for k in (sys.argv[2:] or ('men', 'women')): build(k)
