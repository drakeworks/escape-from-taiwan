"""The menus' typeface (WP-230): Overpass (Red Hat / Delve Fonts, OFL 1.1), drawn after the letters of road signs. Joins the latin and latin-ext cuts of the npm
package @fontsource/overpass into one .ttf a weight.  python3 -I tools/ui/make_fonts.py <the unpacked package's folder>"""
import os, sys
from fontTools import merge
from fontTools.ttLib import TTFont
SRC = sys.argv[1]; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/Fonts/Overpass')
for name, w in (('Regular', 400), ('SemiBold', 600), ('Bold', 700), ('ExtraBold', 800)):
    parts = []
    for cut in ('latin', 'latin-ext'):
        f = TTFont('%s/files/overpass-%s-%d-normal.woff2' % (SRC, cut, w)); f.flavor = None
        for t in ('GSUB', 'GPOS', 'GDEF', 'DSIG', 'gasp') if cut == 'latin-ext' else ('DSIG', 'GDEF'):      # (its GDEF calls the middle dot an accent: no width)
            if t in f: del f[t]
        p = '/tmp/_%s_%d.ttf' % (cut, w); f.save(p); parts.append(p)
    m = merge.Merger().merge(parts)
    for r in m['name'].names:
        if r.nameID in (4, 6): r.string = ('Overpass ' if r.nameID == 4 else 'Overpass-') + name
    m['OS/2'].usWeightClass = w; m.save('%s/Overpass-%s.ttf' % (OUT, name)); [os.remove(p) for p in parts]
    print(name, os.path.getsize('%s/Overpass-%s.ttf' % (OUT, name)), len(m.getBestCmap()), 'signs')
