import numpy as np
from scipy.spatial import cKDTree
d=np.load('/home/claude/dl/heads/work/ict.npz'); z=np.load('/tmp/hd/reg0.npz'); m=np.load('/tmp/hd/mh_men.npz'); hv=m['v']-m['J']; ht=z['ht']; Z=z['Z']; A=np.load('/tmp/hd/mean.npz')
# every point of the head: where it lies on MakeHuman's skin (triangle, corners' shares, how far off)
def near(P,v,t):
    a,b,c=v[t[:,0]],v[t[:,1]],v[t[:,2]]; kd=cKDTree((a+b+c)/3); _,ii=kd.query(P,k=24,workers=2); best=np.full(len(P),9.); I=np.zeros(len(P),int); W=np.zeros((len(P),3))
    for k in range(24):
        f=ii[:,k]; A,B,C=a[f],b[f],c[f]; e0,e1,w=B-A,C-A,P-A; d00,d01,d11,d20,d21=[(x*y).sum(1) for x,y in ((e0,e0),(e0,e1),(e1,e1),(w,e0),(w,e1))]; q=d00*d11-d01*d01+1e-18; y=(d11*d20-d01*d21)/q; x=(d00*d21-d01*d20)/q; W0=np.clip(np.stack([1-y-x,y,x],1),0,1); W0/=W0.sum(1,keepdims=True); p=A*W0[:,:1]+B*W0[:,1:2]+C*W0[:,2:]; dd=np.linalg.norm(p-P,axis=1); g=dd<best; best[g],I[g],W[g]=dd[g],f[g],W0[g]
    return I,W,best
I,W,dd=near(Z,hv,ht); print('off',dd[:11248].mean()*1000,dd[:11248].max()*1000)
allt=m['bt']; key={tuple(t):i for i,t in enumerate(allt)}; gi=np.array([key[tuple(t)] for t in ht]); uv=np.einsum('ij,ijk->ik',W,m['vt'][m['buv'][gi[I]]])
def q16(a): s=np.abs(a).reshape(len(a),-1).max(1)/32000+1e-12; return np.round(a/s[:,None,None]).astype(np.int16),s.astype(np.float32)
Id,Is=q16(d['I'][:70]); names=[str(n) for n in d['names']]; keep=[i for i,n in enumerate(names) if not n.startswith(('eyeLook','Pupil'))]; Xd,Xs=q16(d['X'][keep])
out='/home/claude/wt219/tools/assets/people/source/ict/head.npz'
np.savez_compressed(out,v=d['v'].astype('f4'),vt=d['vt'].astype('f4'),q=d['q'].astype('u2'),uq=d['uq'].astype('u2'),I=Id,Is=Is,X=Xd,Xs=Xs,xn=np.array([names[i] for i in keep]),men=A['m'].astype('f4')[:70],women=A['w'].astype('f4')[:70],s=z['s'],R=z['R'],t=z['t'],Z=Z.astype('f4'),mt=ht[I].astype('u2'),mw=W.astype('f4'),muv=uv.astype('f4'),hv=hv[np.unique(ht)].astype('f4'),hi=np.unique(ht).astype('u2'))
import os; print(os.path.getsize(out)/1e6,'MB'); print([names[i] for i in keep])
