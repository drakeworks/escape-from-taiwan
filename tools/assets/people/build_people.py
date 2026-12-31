"""WP-220: python3 tools/assets/people/build_people.py [--out folder] [--hair] [who...]: builds the people into assets/people: <who>.gltf and .bin, _color, _normal and _rough .jpg beside
it, on the skeleton of skeleton.py (retarget.py writes the clips, once a skeleton). --hair: the picture of single hairs first (hair/strands.png). The people with a picture of 2048, the infected 1024."""
import os, subprocess, sys, time, traceback; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); ROOT = os.path.abspath(HERE + '/../../..')
if not os.path.exists(HERE + '/fast.so') or os.path.getmtime(HERE + '/fast.so') < os.path.getmtime(HERE + '/fast.c'): subprocess.check_call(['gcc', '-O3', '-march=native', '-ffast-math', '-shared', '-fPIC', '-fopenmp', HERE + '/fast.c', '-o', HERE + '/fast.so', '-lm'])
args = sys.argv[1:]; out = args[args.index('--out') + 1] if '--out' in args else ROOT + '/assets/people'; hair = '--hair' in args; who = [a for i, a in enumerate(args) if not a.startswith('--') and (i == 0 or args[i - 1] != '--out')]; os.environ['HAIR'] = out + '/hair'
if hair:
    import grow; os.makedirs(out + '/hair', exist_ok=True); grow.write(out + '/hair')
import bpy, cast, person as P
bad = []
for n in who or ([] if hair and not who else cast.PEOPLE + cast.INFECTED):
    t = time.time(); dead = n in cast.INFECTED
    try: bpy.ops.wm.read_factory_settings(use_empty=True); p = getattr(cast, n)(); k = p.bake(1024 if dead else 2048); P.save(p, out, tex=1024 if dead else 2048, ntex=1024); P.zhen_mask(p, out) if n == 'zhen' else None; print('BUILT', n, '%d + %d triangles' % k, round(p.px), 'texels a metre', '%.1f s' % (time.time() - t), flush=True)
    except Exception: traceback.print_exc(); bad.append(n); print('FAILED', n, flush=True)
sys.exit(1 if bad else 0)
