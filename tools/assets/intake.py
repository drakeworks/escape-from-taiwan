#!/usr/bin/env python3
"""WP-179: the open-licence packs, taken into the project.

    python3 -I tools/assets/intake.py <unpacked folder> [what...]     what: props guns gear food vehicles materials decals sounds effects skies anim

Reads the owner's unpacked upload (fetch_open_assets.py's folders) and writes assets/open/: models as .gltf with their pictures beside them, flat-coloured ones as .glb (a picture inside a .glb
is written out again by Godot: twice the size) (joined, thinned to
a budget, textures at 512, flat-coloured packs with their colours on the vertices and one material), materials as colour,
normal and roughness .jpg, sounds as .ogg, and index.json (size in metres as the pack has it, triangles, source, the package
that wants it). Only what a planned package will use; the rest stays in the upload. Needs bpy and Pillow (pip), ffmpeg."""
import json, os, shutil, subprocess, sys, glob
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
OUT = os.path.join(ROOT, 'assets', 'open')
SRC = os.path.abspath(sys.argv[1]); WHAT = sys.argv[2:]
A, B = SRC + '/open_assets_1224/polyhaven', SRC + '/open_assets_1224b/polyhaven'
GUNS = SRC + '/x/ultimate_gun_pack/Ultimate Gun Pack - July 2019/FBX'
GEAR = SRC + '/x/lowpoly_survival_pack/Survival Pack - Sept 2020/FBX'
FOOD = SRC + '/x2/kenney_food_kit/Models/GLB format'
CARS = SRC + '/x2/low_poly_vehicles/Free Low Poly Vehicles Pack by Rgsdev'
BOATS = SRC + '/x2/kenney_watercraft_kit/Models/GLB format'
# Poly Haven: name -> [triangles at most, package]
PROPS = {
 **{n: [1800, 'WP-204'] for n in ('exterior_aircon_unit rollershutter_window_01 rollershutter_window_02 rollershutter_window_03 fire_alarm security_camera_01 '
   'security_camera_02 security_light utility_box_01 korean_public_payphone_01 korean_fire_extinguisher_01 metal_stool_03 wooden_stool_01 desk_lamp_arm_01 '
   'binder_notebook classic_laptop medical_tape multi_cleaner_5_litre plastic_bottle_gallon wooden_ladder wooden_broom long_life_food vintage_suitcase').split()},
 **{n: [3000, 'WP-204'] for n in ('wheelchair_01 vintage_crutches_01 steel_frame_shelves_01 worn_metal_rack wooden_display_shelves_01 tool_cart Television_01 '
   'SchoolDesk_01 bench_vice_01 ammo_box metal_jerrycan_green propane_tank industrial_pastic_container trashbag potted_plant_02 potted_plant_04 concrete_road_barrier '
   'concrete_road_barrier_02 fire_hydrant covered_car street_rat rusted_wheel_rim_01 modular_street_seating').split()},
 **{n: [6000, 'WP-204'] for n in ('modular_urban_apartments_facade modular_factory_facade modular_fire_escape modular_chainlink_fence modular_metal_gutter modular_pipes modular_industrial_pipes_01').split()},
 **{n: [2500, 'WP-169'] for n in ('Barrel_01 Barrel_02 barrel_03 metal_trash_can cardboard_box_01 wooden_crate_01 plastic_monobloc_chair_01 outdoor_table_chair_set_01 WetFloorSign_01 '
   'old_tyre utility_box_02 power_box_01 boombox Drill_01 CoffeeCart_01 SchoolChair_01').split()},
 **{n: [1800, 'WP-200'] for n in 'crowbar_01 baseball_bat machete sledgehammer_01 wooden_hammer_01 wooden_axe_02 pipe_wrench rusted_spade_01'.split()},
}
for n, most in {'fire_hydrant': 7000, 'industrial_pastic_container': 7000, 'modular_urban_apartments_facade': 60000, 'modular_factory_facade': 60000, 'modular_pipes': 20000, 'modular_street_seating': 8000, 'modular_chainlink_fence': 16000}.items():
    PROPS[n][0] = most   # fell apart at less (the facades and pipes are sets: a building uses a few pieces)
SCALE = {'steel_frame_shelves_01': 0.1}   # its file is ten times too big
SETS = ('steel_frame_shelves_01', 'Barrel_01', 'potted_plant_04', 'fire_hydrant', 'outdoor_table_chair_set_01')   # several things in one file
if os.environ.get('ONLY'): PROPS = {k: v for k, v in PROPS.items() if k in os.environ['ONLY'].split(',')}
FOODS = ('rice-ball bowl-broth bowl-soup bowl can can-small can-open carton carton-small soda-can soda-can-crushed soda-bottle bottle-oil bag bag-flat candy-bar chocolate cookie bread loaf '
  'styrofoam styrofoam-dinner sushi-egg sushi-salmon maki-salmon chinese dim-sum steamer egg-cooked egg pudding frappe soda cup cup-coffee cup-tea mug instant plate pan pot '
  'pizza-box sandwich apple banana orange watermelon tomato cabbage fish meat-raw cooking-knife cooking-knife-chopping utensil-spoon chopstick chopstic-decorative cutting-board').split()
VEHICLES = ['Ambulance', 'Bus', 'Firetruck', 'Truck', 'Van', 'Pickup', 'Taxi', 'Police Sedan', 'Hatchback', 'Sedan', 'SUV']
WATER = 'boat-fishing-small boat-tug-a boat-tug-b boat-tow-a boat-row-small buoy buoy-flag cargo-container-a cargo-container-b cargo-container-c cargo-pile-a ship-cargo-a ship-cargo-b ship-large ship-small'.split()
MATS = {   # folder in assets/open/materials -> [source folder, package]
 **{n: ['%s/x/%s_1K-JPG' % (SRC, n), p] for n, p in (('Asphalt033', 'WP-201'), ('Bricks105', 'WP-201'), ('Bricks113A', 'WP-201'), ('Concrete048', 'WP-201'), ('Concrete049', 'WP-201'),
   ('CorrugatedSteel008C', 'WP-201'), ('CorrugatedSteel009', 'WP-201'), ('Fabric087', 'WP-204'), ('Facade021A', 'WP-201'), ('Facade022A', 'WP-201'), ('Facade023A', 'WP-201'), ('Facade024A', 'WP-201'),
   ('Ground054', 'WP-201'), ('Ground080', 'WP-201'), ('Metal063', 'WP-201'), ('Metal064', 'WP-201'), ('MetalPlates006', 'WP-201'), ('Paper005', 'WP-204'), ('Road012A', 'WP-201'), ('Sign031A', 'WP-201'),
   ('Tiles141', 'WP-201'), ('Tiles143', 'WP-201'))},
 **{n: ['%s/textures/%s' % (A, n), 'WP-201'] for n in 'aerial_beach_01 beige_wall_001 concrete_floor_worn_001 red_brick_03 wood_table_worn'.split()},
 **{n: ['%s/textures/%s' % (B, n), 'WP-201'] for n in 'ceiling_interior corrugated_iron corrugated_iron_02 floor_tiles_06 granite_tile green_metal_rust grey_plaster old_linoleum_flooring_01 painted_plaster_wall pavement_02 pavement_03 roof_09 rust_coarse_01 stone_tiles_02 white_plaster_02'.split()},
}
DECALS = {n: ['%s/x2/%s_1K-PNG' % (SRC, n), 'WP-201'] for n in 'AsphaltDamageSet001 AsphaltDamageSet002 GraffitiSet001 Leaking012A Leaking013A Leaking019C ManholeCover010 ManholeCover011'.split()}
index = json.load(open(OUT + '/index.json')) if os.path.exists(OUT + '/index.json') else {}


def note(path, **kw):
    index[os.path.relpath(path, OUT)] = kw


def models():
    import bpy
    from mathutils import Matrix
    def load(p):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        if p.endswith('.fbx'): bpy.ops.import_scene.fbx(filepath=p, use_anim=False)
        else: bpy.ops.import_scene.gltf(filepath=p)
        return [o for o in bpy.context.scene.objects if o.type == 'MESH' and len(o.data.polygons)]
    def run(src, dst, most, pkg, credit, flat=False, tex=512, whole=True):
        # whole=False: a set of modules keeps its pieces (each thinned to its share)
        if not os.path.exists(src): print('MISSING', src); return
        obs = load(src)
        f = SCALE.get(os.path.basename(os.path.dirname(src)), 1.0)
        for o in obs:   # out of their parents, transforms applied
            m = o.matrix_world.copy(); o.parent = None; o.matrix_world = Matrix.Scale(f, 4) @ m
            if o.data.users > 1: o.data = o.data.copy()
            if o.data.shape_keys: o.shape_key_clear()
            for md in list(o.modifiers): o.modifiers.remove(md)
        bpy.ops.object.select_all(action='DESELECT')
        for o in obs: o.select_set(True)
        bpy.context.view_layer.objects.active = obs[0]
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        if not whole:
            total = sum(len(f.vertices) - 2 for o in obs for f in o.data.polygons); k = min(1.0, most / max(1, total)); tris = 0; pieces = {}
            for x in list(bpy.data.objects):
                if x not in obs: bpy.data.objects.remove(x, do_unlink=True)
            for o in obs:
                n = sum(len(f.vertices) - 2 for f in o.data.polygons)
                if k < 1 and n > 60:
                    bpy.context.view_layer.objects.active = o; d = o.modifiers.new('thin', 'DECIMATE'); d.ratio = max(k, 60 / n); bpy.ops.object.modifier_apply(modifier='thin')
                n = sum(len(f.vertices) - 2 for f in o.data.polygons); tris += n
                pieces[o.name] = [round(max(c[i] for c in o.bound_box) - min(c[i] for c in o.bound_box), 2) for i in (0, 2, 1)] + [n]
            for im in bpy.data.images:
                if im.size[0] > 1024: im.scale(1024, 1024)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            bpy.ops.export_scene.gltf(filepath=dst, export_format='GLTF_SEPARATE', export_texture_dir='textures', use_selection=True, export_animations=False, export_yup=True, export_jpeg_quality=82, export_vertex_color='NONE')
            note(dst, triangles=tris, was=total, pieces=pieces, source=credit, package=pkg); print('MODEL', os.path.relpath(dst, OUT), total, '->', tris, len(pieces), 'pieces', os.path.getsize(dst) // 1024, 'KB', flush=True); return
        if len(obs) > 1: bpy.ops.object.join()
        o = bpy.context.view_layer.objects.active; me = o.data
        for x in list(bpy.data.objects):
            if x is not o: bpy.data.objects.remove(x, do_unlink=True)
        tris = sum(len(f.vertices) - 2 for f in me.polygons); was = tris
        if tris > most:
            d = o.modifiers.new('thin', 'DECIMATE'); d.ratio = most / tris; bpy.ops.object.modifier_apply(modifier='thin')
            tris = sum(len(f.vertices) - 2 for f in me.polygons)
        if flat:
            at = me.color_attributes.get('Col') or me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
            cols = []
            for m in me.materials:
                b = m.node_tree.nodes.get('Principled BSDF') if m and m.use_nodes else None
                cols.append(tuple(b.inputs['Base Color'].default_value) if b else (tuple(m.diffuse_color) if m else (.6, .6, .6, 1)))
            for f in me.polygons:
                c = cols[f.material_index] if cols else (.6, .6, .6, 1)
                for li in f.loop_indices: at.data[li].color = (c[0], c[1], c[2], 1)
            me.materials.clear(); m = bpy.data.materials.new('painted'); m.use_nodes = True; nt = m.node_tree; b = nt.nodes['Principled BSDF']; b.inputs['Roughness'].default_value = 0.7
            a = nt.nodes.new('ShaderNodeVertexColor'); a.layer_name = 'Col'; nt.links.new(a.outputs['Color'], b.inputs['Base Color']); me.materials.append(m)
            for f in me.polygons: f.material_index = 0
            me.color_attributes.active_color_index = me.color_attributes.find('Col')
            while me.uv_layers: me.uv_layers.remove(me.uv_layers[0])
        for im in bpy.data.images:
            if im.size[0] > tex: im.scale(tex, max(1, int(im.size[1] * tex / im.size[0])))
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        o.name = os.path.basename(dst).rsplit('.', 1)[0]; o.select_set(True)
        bpy.ops.export_scene.gltf(filepath=dst, export_format='GLB' if flat else 'GLTF_SEPARATE', export_texture_dir='textures', use_selection=True, export_animations=False, export_yup=True, export_image_format='AUTO', export_jpeg_quality=82,
            **({'export_vertex_color': 'ACTIVE'} if flat else {'export_vertex_color': 'NONE'}))
        s = [max(c[i] for c in o.bound_box) - min(c[i] for c in o.bound_box) for i in range(3)]
        note(dst, triangles=tris, was=was, size=[round(s[0], 3), round(s[2], 3), round(s[1], 3)], source=credit, package=pkg)
        print('MODEL', os.path.relpath(dst, OUT), was, '->', tris, os.path.getsize(dst) // 1024, 'KB', flush=True)
    if 'props' in WHAT:
        for n, (most, pkg) in PROPS.items():
            g = glob.glob('%s/models/%s/*.gltf' % (A, n)) + glob.glob('%s/models/%s/*.gltf' % (B, n))
            if g: run(g[0], '%s/props/%s.gltf' % (OUT, n.lower()), most, pkg, 'polyhaven', whole=not (n.startswith('modular_') or n in SETS))
            else: print('MISSING', n)
    if 'guns' in WHAT:
        for p in sorted(glob.glob(GUNS + '/*.fbx')): run(p, '%s/guns/%s.glb' % (OUT, os.path.basename(p)[:-4].lower()), 4000, 'WP-200', 'quaternius_guns', True)
        for p in sorted(glob.glob(GUNS + '/Accessories/*.fbx')): run(p, '%s/guns/parts/%s.glb' % (OUT, os.path.basename(p)[:-4].lower()), 1500, 'WP-200', 'quaternius_guns', True)
    if 'gear' in WHAT:
        for p in sorted(glob.glob(GEAR + '/*.fbx')):
            n = os.path.basename(p)[:-4]
            if not n.startswith(('Pistol', 'Revolver', 'Shotgun', 'Bonfire', 'Raft', 'BearTrap', 'WoodenTorch')): run(p, '%s/gear/%s.glb' % (OUT, n.lower()), 2500, 'WP-200', 'quaternius_survival', True)
    if 'food' in WHAT:
        for n in FOODS: run('%s/%s.glb' % (FOOD, n), '%s/food/%s.gltf' % (OUT, n.replace('-', '_')), 1200, 'WP-200', 'kenney_food', tex=128)
    if 'vehicles' in WHAT:
        for n in VEHICLES: run('%s/%s/%s.fbx' % (CARS, n, n), '%s/vehicles/%s.glb' % (OUT, n.lower().replace(' ', '_')), 5000, 'WP-205' if n in ('Bus', 'Truck', 'Van') else 'WP-202', 'rgsdev', True)
        for n in WATER: run('%s/%s.glb' % (BOATS, n), '%s/boats/%s.gltf' % (OUT, n.replace('-', '_')), 4000, 'WP-205', 'kenney_watercraft', tex=128)


def pictures():
    from PIL import Image
    def save(src, dst, mode='RGB', size=1024, q=84):
        im = Image.open(src).convert(mode)
        if im.size[0] > size: im = im.resize((size, im.size[1] * size // im.size[0]), Image.LANCZOS)
        os.makedirs(os.path.dirname(dst), exist_ok=True); im.save(dst, quality=q)
    kinds = (('color', ('_Color.', '_Diffuse_', '_diff_')), ('normal', ('_NormalGL.', '_nor_gl_')), ('rough', ('_Roughness.', '_Rough_')), ('metal', ('_Metalness.',)), ('glow', ('_Emission.',)), ('alpha', ('_Opacity.',)))
    def folder(name, src, pkg, base, credit, decal):
        got = {}
        for f in sorted(glob.glob(src + '/*')):
            for k, tags in kinds:
                if any(t in f for t in tags) and k not in got: got[k] = f
        if 'color' not in got: print('MISSING colour', name, os.listdir(src) if os.path.isdir(src) else 'no folder'); return
        d = '%s/%s/%s/' % (OUT, base, name.lower())
        if decal:   # one picture with its own see-through part
            c = Image.open(got['color']).convert('RGB')
            if 'alpha' in got: c.putalpha(Image.open(got['alpha']).convert('L').resize(c.size))
            elif Image.open(got['color']).mode == 'L':   # a leak sheet: light is clean, dark is the stain
                g = Image.open(got['color']); lo, hi = g.getextrema(); g = g.point(lambda v: int(min(255, max(0, (hi - 12 - v) * 255 / max(1, hi - 12 - lo)))))
                c = Image.new('RGB', g.size, (58, 47, 36)); c.putalpha(g)
            os.makedirs(d, exist_ok=True); c.save(d + name.lower() + '_color.png')
        else: save(got['color'], d + name.lower() + '_color.jpg')
        for k in ('normal', 'rough', 'metal', 'glow'):
            if k in got and not (decal and k in ('metal', 'rough')): save(got[k], d + '%s_%s.jpg' % (name.lower(), k), 'RGB' if k in ('normal', 'glow') else 'L', 1024 if k != 'metal' else 512)
        note(d, maps=sorted(got), source=credit, package=pkg); print('MATERIAL', name, sorted(got), flush=True)
    if 'materials' in WHAT:
        for n, (s, p) in MATS.items(): folder(n, s, p, 'materials', 'polyhaven' if 'polyhaven' in s else 'ambientcg', False)
    if 'decals' in WHAT:
        for n, (s, p) in DECALS.items(): folder(n, s, p, 'decals', 'ambientcg', True)
    if 'effects' in WHAT:
        P = SRC + '/x2/kenney_particle_pack/PNG'
        for f in sorted(glob.glob(P + '/*.png')):
            n = os.path.basename(f)
            if n.startswith(('muzzle', 'smoke', 'spark', 'dirt', 'scorch', 'flame', 'light_01', 'circle_05', 'trace_01')):
                os.makedirs(OUT + '/effects', exist_ok=True); im = Image.open(f).convert('RGBA').resize((256, 256), Image.LANCZOS); im.save('%s/effects/%s' % (OUT, n)); note('%s/effects/%s' % (OUT, n), source='kenney_particles', package='WP-206')
        g = sorted(glob.glob(SRC + '/x2/grunge_and_splatters/increased_opacity/**/*.png', recursive=True))
        for i, f in enumerate(g[:: max(1, len(g) // 14)][:14]):
            im = Image.open(f).convert('RGBA'); im.thumbnail((512, 512)); d = '%s/effects/splat_%02d.png' % (OUT, i); im.save(d); note(d, source='splatters', package='WP-206', was=os.path.basename(f))
        shutil.copy(SRC + '/open_assets_1224b/effects/blood_overlay.png', OUT + '/effects/blood_overlay.png'); note(OUT + '/effects/blood_overlay.png', source='blood_overlay', package='WP-206')


def slim():
    """The models' pictures: .jpg at quality 82 (a .png only where something is seen through), surface maps of sets at 512."""
    from PIL import Image
    import json as J
    for d in ('props',):
        swap = {}
        for f in sorted(glob.glob('%s/%s/textures/*.*g' % (OUT, d))):
            im = Image.open(f); im.load(); top = 1024 if os.path.basename(f).startswith('modular_') and '_diff_' in f else 512
            clear = im.mode in ('RGBA', 'LA') and im.getchannel('A').getextrema()[0] < 250
            if im.size[0] > top: im = im.resize((top, im.size[1] * top // im.size[0]), Image.LANCZOS)
            if clear: im.save(f, optimize=True); continue
            j = f.rsplit('.', 1)[0] + '.jpg'; im.convert('RGB').save(j, quality=82)
            if j != f: os.remove(f); swap[os.path.basename(f)] = os.path.basename(j)
        for g in glob.glob('%s/%s/*.gltf' % (OUT, d)):
            t = J.load(open(g))
            for i in t.get('images', []):
                b = i.get('uri', '').rsplit('/', 1)[-1]
                if b in swap: i['uri'] = 'textures/' + swap[b]; i['mimeType'] = 'image/jpeg'
            J.dump(t, open(g, 'w'))


def sounds():
    S = SRC + '/open_assets_1224b/sounds'
    todo = []
    for f in sorted(glob.glob(SRC + '/x2/heavy_impacts/Impacts/*.wav')): todo.append((f, 'impacts/' + os.path.basename(f)[:-4], 'heavy_impacts', 'WP-172'))
    for f in sorted(glob.glob(SRC + '/x2/zombies_sound_pack/zombies/*.wav')): todo.append((f, 'infected/' + os.path.basename(f)[:-4], 'zombies_pack', 'WP-172'))
    for f in sorted(glob.glob(SRC + '/x2/zombie_noises_and_moans/*.ogg')): todo.append((f, 'infected/' + os.path.basename(f)[:-4], 'zombie_noises', 'WP-172'))
    todo.append((S + '/zombie_moans.ogg', 'infected/moans', 'zombie_moans', 'WP-172'))
    for f in sorted(glob.glob(SRC + '/x2/gunshots_pistol_rifle_shotgun/sounds/*.wav')): todo.append((f, 'guns/sevedge_' + os.path.basename(f)[:-4], 'sevedge', 'WP-172'))
    todo.append((S + '/gunshot_22_pistol.wav', 'guns/pistol_22', 'gunshot_22', 'WP-172'))
    for f in sorted(glob.glob(SRC + '/x2/100_cc0_sfx_2/*.ogg')):
        if any(k in f for k in ('door', 'footstep', 'glass', 'metal', 'wood', 'stones', 'switch', 'thunder', 'lock', 'highway', 'machine', 'water')): todo.append((f, 'hits/' + os.path.basename(f)[:-4], 'rubberduck_1', 'WP-172'))
    for f in sorted(glob.glob(SRC + '/x2/100_metal_and_wood/*.ogg')):
        if 'misc' not in f: todo.append((f, 'hits/mw_' + os.path.basename(f)[:-4], 'rubberduck_2', 'WP-172'))
    for f in sorted(glob.glob(SRC + '/x2/75_breaking_falling_hit/*.ogg')):
        if 'misc' not in f: todo.append((f, 'hits/' + os.path.basename(f)[:-4], 'rubberduck_3', 'WP-172'))
    for f in sorted(glob.glob(SRC + '/x2/kenney_rpg_audio/OGG/*.ogg')): todo.append((f, 'handling/' + os.path.basename(f)[:-4], 'kenney_rpg', 'WP-172'))
    for n in ('1', '2', '3', '4'): todo.append((SRC + '/x2/rain_loops_ogg/%s.ogg' % n, 'weather/rain_%s' % n, 'rain_loops', 'WP-172'))
    todo += [(S + '/storm_and_siren_loop.ogg', 'weather/storm_and_siren', 'storm_siren', 'WP-206'), (S + '/helicopter.mp3', 'outbreak/helicopter', 'helicopter', 'WP-206'), (S + '/sirens_and_alarms.mp3', 'outbreak/sirens', 'sirens', 'WP-206'),
        (SRC + '/x2/horror_loop/horror_loop.mp3', 'music/horror_loop', 'horror_loop', 'WP-206')]
    todo += [(f, 'music/ambient_horror', 'ambient_horror', 'WP-206') for f in sorted(glob.glob(SRC + '/x2/ambient_horror_track_01/**/*.*', recursive=True)) if f.lower().endswith(('.wav', '.ogg', '.mp3'))][:1]
    for f, d, credit, pkg in todo:
        if not os.path.exists(f): print('MISSING', f); continue
        o = '%s/sounds/%s.ogg' % (OUT, d.lower().replace(' ', '_').replace('-', '_')); os.makedirs(os.path.dirname(o), exist_ok=True)
        r = subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', f, '-map', '0:a', '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', '4', o], capture_output=True, text=True)
        if r.returncode: print('FAILED', f, r.stderr[:200]); continue
        note(o, source=credit, package=pkg)
    print('SOUNDS', len(todo))


if any(w in WHAT for w in ('props', 'guns', 'gear', 'food', 'vehicles')): models()
if 'props' in WHAT or 'slim' in WHAT: slim()
if any(w in WHAT for w in ('materials', 'decals', 'effects')): pictures()
if 'sounds' in WHAT: sounds()
def sky(src, dst):   # 1024 wide: these light a scene; they are not looked at up close
    import cv2
    cv2.imwrite(dst, cv2.resize(cv2.imread(src, cv2.IMREAD_ANYDEPTH | cv2.IMREAD_COLOR), (1024, 512), interpolation=cv2.INTER_AREA))


if 'skies' in WHAT:
    for s, n in ((A + '/hdris/moonless_golf_2k.hdr', 'moonless'), (A + '/hdris/overcast_soil_puresky_2k.hdr', 'overcast'), (B + '/hdris/the_sky_is_on_fire_2k.hdr', 'dusk'), (B + '/hdris/urban_street_01_2k.hdr', 'urban_night')):
        os.makedirs(OUT + '/skies', exist_ok=True); sky(s, '%s/skies/%s.hdr' % (OUT, n)); note('%s/skies/%s.hdr' % (OUT, n), source='polyhaven', package='WP-167')
if 'anim' in WHAT:
    for s, n in ((SRC + '/x/universal_animation_library_standard/Animation Library[Standard]/Godot/AnimationLibrary_Godot_Standard.glb', 'universal_1'), (SRC + '/x/universal_animation_library_2_standard/Universal Animation Library 2 [Standard]/Unreal-Godot/UAL2_Standard.glb', 'universal_2')):
        os.makedirs(OUT + '/animations', exist_ok=True); shutil.copy(s, '%s/animations/%s.glb' % (OUT, n)); note('%s/animations/%s.glb' % (OUT, n), source='quaternius_animations', package='WP-168, WP-203')
had = json.load(open(OUT + '/index.json')) if os.path.exists(OUT + '/index.json') else {}
had.update(index)   # (two runs side by side)
had = {k: v for k, v in had.items() if os.path.exists(OUT + '/' + k)}
json.dump(dict(sorted(had.items())), open(OUT + '/index.json', 'w'), indent=1)
