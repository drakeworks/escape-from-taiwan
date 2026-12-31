"""WP-208: python3 tools/assets/street/set_imports.py: assets/street's and assets/store's pictures compressed for the graphics card, with mipmaps. After the first
import; import once more after it."""
import glob, os, re
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../..'); n = 0
for f in glob.glob(R + '/assets/street/**/*.import', recursive=True) + glob.glob(R + '/assets/store/*.import'):
    s = open(f).read(); o = s
    if f.endswith('grain.png.import'): continue      # sixteen squares: a Texture2DArray (its own importer)
    if f.endswith(('.png.import', '.webp.import')):
        rel = '_relief' in f
        for k, v in (('compress/mode', 2), ('mipmaps/generate', 'true'), ('detect_3d/compress_to', 0), ('process/fix_alpha_border', 'false'), ('compress/normal_map', 1 if rel else 2), ('compress/high_quality', 'true' if 'signs.png' in f or 'leaves.png' in f or 'city_far' in f or 'goods.png' in f else 'false')): s = re.sub(r'(?m)^%s=.*$' % re.escape(k), '%s=%s' % (k, v), s)
    else: s = s.replace('animation/import=true', 'animation/import=false').replace('meshes/light_baking=1', 'meshes/light_baking=0').replace('meshes/ensure_tangents=true', 'meshes/ensure_tangents=false')
    if s != o: open(f, 'w').write(s); n += 1; [os.remove(d) for d in glob.glob(R + '/.godot/imported/' + os.path.basename(f)[:-7] + '-*')]
print('set', n)
