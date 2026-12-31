"""WP-222: python3 tools/assets/people/close.py <out.png> <turns, 0,40,90> names... : heads close to, as they are modelled, in the light of a clear morning. DIR: where they are; W: metres across; Z, X: where to look from the head; N: samples; SHADE=1: no sun."""
import bpy, sys, math, os, json, struct
E = os.environ.get; out, turns, who = sys.argv[1], [float(x) for x in sys.argv[2].split(',')], sys.argv[3:]; D = E('DIR', os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/people')); bpy.ops.wm.read_factory_settings(use_empty=True); W = float(E('W', '.30')); sc = bpy.context.scene; col = sc.collection; k = 0; cz = []
for n in who:
    for tn in turns:
        b4 = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath='%s/%s.gltf' % (D, n)); new = [o for o in bpy.data.objects if o not in b4]; arm = [o for o in new if o.type == 'ARMATURE'][0]; h = arm.matrix_world @ arm.data.bones['Head'].head_local
        for o in new:
            if o.type == 'MESH' and o.name.startswith('Body'):
                o.modifiers.clear(); mw = o.matrix_world.copy(); o.parent = None; o.rotation_mode = 'XYZ'; o.rotation_euler = (0, 0, math.radians(tn)); a = math.radians(tn); hx, hy = h.x * math.cos(a) - h.y * math.sin(a), h.x * math.sin(a) + h.y * math.cos(a); o.location = (k * W * 1.0 - hx * 0 - (0), 0, -h.z); o.location.y = -hy; o.location.x = k * W - hx + float(E('X', '0'))
                for m in o.data.materials:
                    b = m.node_tree.nodes.get('Principled BSDF')
                    if m.name.startswith('Strands') and b and not m.get('done'):
                        m['done'] = 1; nt = m.node_tree; ca = nt.nodes.new('ShaderNodeVertexColor'); ca.layer_name = o.data.color_attributes[0].name; sp = nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(ca.outputs[0], sp.inputs[0]); mm = nt.nodes.new('ShaderNodeMath'); mm.operation = 'MULTIPLY_ADD'; mm.inputs[1].default_value = .6; mm.inputs[2].default_value = .7; nt.links.new(sp.outputs[1], mm.inputs[0]); m2 = nt.nodes.new('ShaderNodeMath'); m2.operation = 'MULTIPLY'; nt.links.new(mm.outputs[0], m2.inputs[0]); nt.links.new(sp.outputs[0], m2.inputs[1]); src = b.inputs['Base Color'].links[0].from_socket; mx = nt.nodes.new('ShaderNodeVectorMath'); mx.operation = 'SCALE'; nt.links.new(src, mx.inputs[0]); nt.links.new(m2.outputs[0], mx.inputs[3]); nt.links.new(mx.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .38
                    if m.name.startswith('Head') and b: b.inputs['Subsurface Weight'].default_value = .16; b.inputs['Subsurface Radius'].default_value = (1, .30, .16); b.inputs['Subsurface Scale'].default_value = .006
            else: bpy.data.objects.remove(o)
        k += 1
PX = int(E('PX', '900')); sc.render.engine = 'CYCLES'; sc.cycles.samples = int(E('N', '24')); sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4; sc.cycles.transparent_max_bounces = 64; sc.render.resolution_x, sc.render.resolution_y = PX * k, int(PX * float(E('ASP', '1.15')))
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.60, .69, .80, 1); w.node_tree.nodes['Background'].inputs[1].default_value = .75
if E('SHADE') != '1': l = bpy.data.lights.new('l', 'SUN'); l.energy = 2.6; l.angle = .03; l.color = (1, .95, .88); lo = bpy.data.objects.new('l', l); lo.rotation_euler = (math.radians(50), 0, math.radians(-40)); col.objects.link(lo)
c = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', c); c.type = 'ORTHO'; c.ortho_scale = max(W * k, W * float(E('ASP', '1.15'))); co.location = (W * (k - 1) / 2, -3, float(E('Z', '.045'))); co.rotation_euler = (math.pi / 2, 0, 0); col.objects.link(co); sc.camera = co; sc.view_settings.view_transform = 'Standard'; sc.render.filepath = out; bpy.ops.render.render(write_still=True)
