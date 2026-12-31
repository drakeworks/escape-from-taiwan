"""WP-168, WP-220: python3 tools/assets/people/set_imports.py: the import settings of assets/people (after a first
`bash tools/build/import_project.sh`): pictures compressed for the graphics card with mipmaps, normal maps as such; the clips keep
every track (a bone without one would stay as the last clip left it); the people go through far.gd (their levels of detail)."""
import glob, os, re
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/people')
for f in glob.glob(R + '/*.import') + glob.glob(R + '/hair/*.import') + glob.glob(R + '/clips/*.import'):
    s = open(f).read(); o = s
    if '.jpg' in f or '.png' in f:
        for k, v in (('compress/mode', 2), ('mipmaps/generate', 'true'), ('detect_3d/compress_to', 0), ('compress/normal_map', 1 if '_normal' in f or '_n.jpg' in f else 2)): s = re.sub(r'(?m)^%s=.*$' % re.escape(k), '%s=%s' % (k, v), s)
    if '.gltf' in f and '/clips/' not in f:
        for k, v in (('meshes/generate_lods', 'false'), ('meshes/create_shadow_meshes', 'false'), ('import_script/path', '"res://tools/assets/people/far.gd"')): s = re.sub(r'(?m)^%s=.*$' % re.escape(k), lambda m: '%s=%s' % (k, v), s)          # (the lighter versions come with the model: far.py, far.gd)
    if '/clips/' in f: s = s.replace('animation/remove_immutable_tracks=true', 'animation/remove_immutable_tracks=false')
    if s != o: open(f, 'w').write(s); print('set', os.path.basename(f))
