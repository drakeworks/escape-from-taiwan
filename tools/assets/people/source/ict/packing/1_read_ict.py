import numpy as np, sys, os, json
D='/home/claude/dl/heads/ict/FaceXModel/'
def load(f, faces=False):
    v,vt,q,uq=[],[],[],[]
    for l in open(D+f):
        if l.startswith('v '): v.append([float(x) for x in l.split()[1:4]])
        elif faces and l.startswith('vt '): vt.append([float(x) for x in l.split()[1:3]])
        elif faces and l.startswith('f '):
            w=[x.split('/') for x in l.split()[1:]]; q.append([int(x[0])-1 for x in w]); uq.append([int(x[1])-1 for x in w])
    return (np.array(v),np.array(vt),q,uq) if faces else np.array(v)
v,vt,q,uq=load('generic_neutral_mesh.obj',True); print(v.shape,vt.shape,len(q),set(map(len,q)),v.min(0),v.max(0))
q=np.array([(a+a[-1:])[:4] for a in q]);uq=np.array([(a+a[-1:])[:4] for a in uq])
I=np.stack([load('identity%03d.obj'%i)-v for i in range(100)]).astype(np.float32); print('id',I.shape,np.abs(I).max((1,2))[:12],np.sqrt((I**2).mean((1,2)))[[0,1,2,5,10,20,50,99]])
names=sorted(f[:-4] for f in os.listdir(D) if f.endswith('.obj') and not f.startswith(('identity','generic')))
X=np.stack([load(n+'.obj')-v for n in names]).astype(np.float32)
np.savez('/home/claude/dl/heads/work/ict.npz',v=v,vt=vt,q=q,uq=uq,I=I,X=X,names=np.array(names)); print(len(names))
