"""WP-220: python3 tools/assets/people/look.py <out.png> face|body|half <turn> names... : a look at the built files as they are modelled (arms half down). DIR: where they are."""
import bpy, sys, math, os
from mathutils import Vector
out, mode, turn, who = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4:]; D = os.environ.get('DIR', os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/people')); bpy.ops.wm.read_factory_settings(use_empty=True); W = {'face': .34, 'half': .75, 'body': 1.12, 'hand': .3}[mode]
for i, n in enumerate(who):
    b4 = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath='%s/%s.gltf' % (D, n))
    for o in [o for o in bpy.data.objects if o not in b4]:
        if o.type == 'MESH' and o.name.startswith('Body'): o.modifiers.clear(); o.parent = None; o.matrix_world.identity(); o.rotation_mode = 'XYZ'; o.rotation_euler = (0, 0, math.radians(turn)); o.location = (i * W, 0, 0)
        else: bpy.data.objects.remove(o)
sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.samples = int(os.environ.get('N', '20')); sc.cycles.use_denoising = True; sc.cycles.max_bounces = 3; sc.cycles.transparent_max_bounces = 48; n = len(who)
PX = {'face': (400, 480), 'half': (480, 640), 'body': (400, 700), 'hand': (500, 400)}[mode]; sc.render.resolution_x, sc.render.resolution_y = PX[0] * n, PX[1]
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.62, .70, .80, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .75
l = bpy.data.lights.new('l', 'SUN'); l.energy = 2.6; l.angle = .05; l.color = (1, .95, .88); lo = bpy.data.objects.new('l', l); lo.rotation_euler = (math.radians(52), 0, math.radians(-38)); sc.collection.objects.link(lo)
c = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', c); c.type = 'ORTHO'; H = W * PX[1] / PX[0]; c.ortho_scale = max(W * n, H); z = float(os.environ.get('Z', {'face': 1.70, 'half': 1.42, 'body': .93, 'hand': 1.05}[mode])); co.location = (W * (n - 1) / 2 + float(os.environ.get('OX', '0')), -5, z); co.rotation_euler = (math.pi / 2, 0, 0); sc.collection.objects.link(co); sc.camera = co; sc.view_settings.view_transform = 'Standard'; sc.render.filepath = out; bpy.ops.render.render(write_still=True)
