"""WP-200: python3 tools/assets/items/set_imports.py: the items take their one shared material, and their label sheet and icons get
mipmaps. After the first import; import once more after it."""
import glob, os, re
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../..'); n = 0
for f in glob.glob(R + '/assets/items/*.gltf.import'):
    s = open(f).read(); o = s; s = re.sub(r'(?s)_subresources=\{.*?\n\}\n|_subresources=\{\}\n', '_subresources={\n"materials": {\n"item": {\n"use_external/enabled": true,\n"use_external/path": "res://assets/items/item.tres"\n}\n}\n}\n', s)
    s = s.replace('animation/import=true', 'animation/import=false').replace('meshes/light_baking=1', 'meshes/light_baking=0')
    if s != o: open(f, 'w').write(s); n += 1
for f, kv in [(R + '/assets/items/labels.png.import', (('compress/mode', 2), ('mipmaps/generate', 'true'), ('detect_3d/compress_to', 0), ('process/fix_alpha_border', 'false')))] + [(f, (('compress/mode', 0), ('mipmaps/generate', 'true'), ('detect_3d/compress_to', 0))) for f in glob.glob(R + '/game/items/icons/*.png.import')]:
    s = open(f).read(); o = s
    for k, v in kv: s = re.sub(r'(?m)^%s=.*$' % re.escape(k), '%s=%s' % (k, v), s)
    if s != o: open(f, 'w').write(s); n += 1
print('set', n)
# Changed settings alone do not make the engine import again: take away what it had made.
for f in glob.glob(R + '/assets/items/*.import'):
    for d in glob.glob(R + '/.godot/imported/' + os.path.basename(f)[:-7] + '-*'): os.remove(d)
