"""WP-218: python3 tools/assets/powers/set_imports.py: the import settings of assets/powers (after a first `bash tools/build/import_project.sh`): pictures compressed for the
graphics card with mipmaps, the relief ones as normal maps; the two sheets of particles with the better compression, the
other pictures of effects keep their greys (lossless, mipmaps)."""
import glob, os, re
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/powers')
for f in glob.glob(R + '/*.png.import') + glob.glob(R + '/fx/*.png.import'):
    s = o = open(f).read(); fine = 'sheet_' in f; sheet = '/fx/' in f and 'tea' not in f and not fine
    for k, v in (('compress/mode', 0 if sheet else 2), ('compress/high_quality', 'true' if fine else 'false'), ('mipmaps/generate', 'true'), ('detect_3d/compress_to', 0), ('compress/normal_map', 1 if f.endswith('_n.png.import') else 2)): s = re.sub(r'(?m)^%s=.*$' % re.escape(k), '%s=%s' % (k, v), s)
    if s != o: open(f, 'w').write(s); print('set', os.path.basename(f))
