"""WP-224: which model files show corners where the real thing is round, seen from as near as one gets (1920 pixels across, 75 degrees).
  python3 tools/qa/visual/parts_measure.py "assets/street/*.gltf" 60"""
import sys,json,os,glob,base64,numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from shape_report import pieces, measure
CT={5120:np.int8,5121:np.uint8,5122:np.int16,5123:np.uint16,5125:np.uint32,5126:np.float32}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def acc(g,bufs,i):
    a=g['accessors'][i]; v=g['bufferViews'][a['bufferView']]; t=CT[a['componentType']]; n=NC[a['type']]
    o=v.get('byteOffset',0)+a.get('byteOffset',0); st=v.get('byteStride',0); sz=np.dtype(t).itemsize*n
    b=bufs[v['buffer']]
    if st and st!=sz: return np.stack([np.frombuffer(b,t,n,o+k*st) for k in range(a['count'])])
    return np.frombuffer(b,t,a['count']*n,o).reshape(-1,n)
rows=[]
for f in sorted(glob.glob(sys.argv[1])):
    n=os.path.basename(f)[:-5]
    if '_far' in n or '_shade' in n: continue
    g=json.load(open(f)); bufs=[]
    for b in g['buffers']:
        u=b['uri']; bufs.append(base64.b64decode(u.split(',',1)[1]) if u.startswith('data:') else open(os.path.join(os.path.dirname(f),u),'rb').read())
    tris=0; best=0; ncoarse=0; npiece=0; nbox=0; cols=set(); size=0
    P=[];I=[];o=0
    for m in g['meshes']:
        for p in m['primitives']:
            v=acc(g,bufs,p['attributes']['POSITION']).astype(float); ix=acc(g,bufs,p['indices']).reshape(-1,3).astype(int) if 'indices' in p else np.arange(len(v)).reshape(-1,3)
            P.append(v); I.append(ix+o); o+=len(v)
            if 'COLOR_0' in p['attributes']: 
                c=acc(g,bufs,p['attributes']['COLOR_0']); cols|=set(map(tuple,(c[:,:3]//(16 if c.dtype==np.uint8 else 4096) if c.dtype!=np.float32 else (c[:,:3]*16).astype(int)).tolist()))
    P=np.concatenate(P); I=np.concatenate(I); W,T,lab,_=pieces(P,I); u,lab=np.unique(lab,return_inverse=True); k=len(u)
    lo,hi,tr,ar,sag,ang,box=measure(W,T,lab,k); s=(hi-lo).max(1)
    dist=np.maximum(.6,s*1.2)             # how near one gets to see a piece of this size
    px=sag/dist/ (np.radians(75)/1920)    # corner on a 1920 screen, pixels
    full=(P.max(0)-P.min(0)).max()
    rows.append((float((px*(s>.04)).max()) if k else 0, n,len(T),k,int(((px>3)&(s>.04)).sum()),float(sag.max()*1000),float(full),float(box.mean()),len(cols)))
rows.sort(reverse=True)
print(len(rows),'models; corners over 3 px:',sum(r[0]>3 for r in rows),' over 6 px:',sum(r[0]>6 for r in rows),' median tris',int(np.median([r[2] for r in rows])),' under 300 tris:',sum(r[2]<300 for r in rows))
for r in rows[:int(sys.argv[2])]: print('%5.1fpx %-20s tris %5d pieces %4d coarse %4d sag %5.1fmm size %5.2f boxes %.0f%%'%(r[0],r[1],r[2],r[3],r[4],r[5],r[6],r[7]*100))
