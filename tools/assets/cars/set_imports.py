"""WP-202: python3 tools/assets/cars/set_imports.py: assets/vehicles' pictures compressed for the graphics card, with mipmaps."""
import glob, os, re
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/vehicles')
for f in glob.glob(R + '/*.png.import'):
    s = open(f).read(); o = s
    for k, v in (('compress/mode', 2), ('mipmaps/generate', 'true'), ('detect_3d/compress_to', 0), ('process/fix_alpha_border', 'false'), ('compress/normal_map', 1 if '_normal' in f else 2)): s = re.sub(r'(?m)^%s=.*$' % re.escape(k), '%s=%s' % (k, v), s)
    if s != o: open(f, 'w').write(s); print('set', os.path.basename(f))
for n in ('semi', 'lorry', 'lorry_plain', 'lorry_army'):   # built of boxes: the importer's simplifying garbles their ribs
    f = R + '/%s.gltf.import' % n; s = open(f).read(); open(f, 'w').write(s.replace('meshes/generate_lods=true', 'meshes/generate_lods=false'))
