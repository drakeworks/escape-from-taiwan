"""Fits the scanned head's template (the mean of our Taiwanese draws) to MakeHuman's average head: once, for everybody."""
import numpy as np
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix, identity, diags
from scipy.sparse.linalg import factorized
d=np.load('/home/claude/dl/heads/work/ict.npz'); v,q,I=d['v'],d['q'],d['I']; A=np.load('/tmp/hd/mean.npz'); T=v+np.tensordot((A['m']+A['w'])/2*1.4,I,1); T=T*.01
m=np.load('/tmp/hd/mh_men.npz'); J=m['J']; hv=m['v']-J; bt=m['bt']; bc=hv[bt].mean(1); buv=m['vt'][m['buv']].mean(1); ht0=bt[m['head']]; ht=bt[m['head']|((bc[:,1]<.0)&(bc[:,1]>-.34)&(np.abs(bc[:,0])<.26)&~((buv[:,1]<.14)&(buv[:,0]>.755)))]
def norms(v,t): a=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]); n=np.zeros_like(v); [np.add.at(n,t[:,k],a) for k in range(3)]; return n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-12)
def cast(o,dr,v,t):   # first hit
    a,b,c=v[t[:,0]],v[t[:,1]],v[t[:,2]]; e1,e2=b-a,c-a; p=np.cross(dr,e2); D=(e1*p).sum(1); D=np.where(np.abs(D)<1e-12,1e-12,D); s=o-a; u=(s*p).sum(1)/D; qq=np.cross(s,e1); w=(qq@dr)/D; h=(e2*qq).sum(1)/D; ok=(u>=0)&(w>=0)&(u+w<=1)&(h>1e-6); return o+dr*h[ok].min() if ok.any() else None
def front(x,y): r=cast(np.array([(x-560)*.00025,.06-(y-560)*.00025,.4]),np.array([0,0,-1.]),hv,ht); assert r is not None,(x,y); return r
L68=[1225,1888,1052,367,1719,1722,2199,1447,966,3661,4390,3927,3924,2608,3272,4088,3443,268,493,1914,2044,1401,3615,4240,4114,2734,2509,978,4527,4942,4857,1140,2075,1147,4269,3360,1507,1542,1537,1528,1518,1511,3742,3751,3756,3721,3725,3732,5708,5695,2081,0,4275,6200,6213,6346,6461,5518,5957,5841,5702,5711,5533,6216,6207,6470,5517,5966]
P=[]   # (ICT vertex, MH point)
def both(i,j,x,y): a=front(x,y); P.append((L68[i],a)); P.append((L68[j],a*[-1,1,1]))
both(36,45,374,600); both(39,42,471,619); both(37,44,404,588); both(38,43,438,587); both(41,46,404,622); both(40,47,438,618)
both(48,54,466,934); both(49,53,492,908); both(50,52,528,893); both(59,55,492,952); both(58,56,528,972); P.append((L68[51],front(560,896))); P.append((L68[57],front(560,976))); P.append((L68[62],front(560,921))); P.append((L68[66],front(560,936)))
P.append((L68[30],front(560,770))); P.append((L68[33],front(560,818))); both(32,34,534,820); P.append((L68[27],front(560,606))); P.append((L68[28],front(560,660))); P.append((L68[29],front(560,716)))
P.append((L68[8],front(560,1092)))
# extremes that are easy to find on both: top, back, sides, the ears' tips
print('T box',T.min(0),T.max(0),'eyes',T[L68[36]],'mh',P[0][1])
def ext(v,f,mask): i=np.nonzero(mask)[0]; return i[np.argmax(f(v[i]))]
F=np.arange(len(T))<11248; hm=np.zeros(len(hv),bool); hm[np.unique(ht0)]=True
ic,mh=np.array([a for a,_ in P]),np.array([b for _,b in P])
def sim(a,b):
    ca,cb=a.mean(0),b.mean(0); H=(a-ca).T@(b-cb); U,S,Vt=np.linalg.svd(H); D=np.diag([1,1,np.sign(np.linalg.det(Vt.T@U.T))]); R=Vt.T@D@U.T; s=np.trace(D@np.diag(S))/((a-ca)**2).sum(); return s,R,cb-s*R@ca
s,R,t=sim(T[ic],mh); X=s*T@R.T+t; print('scale',s,'rms',np.sqrt(((X[ic]-mh)**2).sum(1).mean())*1000,'mm')
for nm,f,mk in (('top',lambda p:p[:,1],lambda p:p[:,1]>-9),('back',lambda p:-p[:,2],lambda p:p[:,1]>.03)):
    for nn,vv,mm in (('ict',X,F),('mh',hv,hm)): i=ext(vv,f,mm&mk(vv)); print(nm,nn,vv[i].round(4))
ears=[]
for sg in (1,-1):
    for nm,f in (('ear out',lambda p:p[:,0]*sg),('ear top',lambda p:p[:,1]),('ear low',lambda p:-p[:,1])):
        r=[]
        for nn,vv,mm in (('ict',X,F),('mh',hv,hm)):
            side=mm&(vv[:,0]*sg>(.078 if nn=='mh' else .082))&(np.abs(vv[:,2])<.05)&(vv[:,1]<.075)&(vv[:,1]>-.02) if nm!='ear out' else mm&(vv[:,1]<.07)&(vv[:,1]>-.02); i=ext(vv,f,side); r.append(i); print(nm,sg,nn,vv[i].round(4))
        ears.append(r)

from scipy.interpolate import RBFInterpolator
xi=[X[i] for i in ic]+[X[r[0]] for r in ears]; yi=[p for p in mh]+[hv[r[1]] for r in ears]
for vv0,yy in (((lambda p:p[:,1]),None),((lambda p:-p[:,2]),None)):
    mk=(lambda p:p[:,1]>.03); a=ext(X,vv0,F&mk(X)); b=ext(hv,vv0,hm&mk(hv)); xi.append(X[a]*[0,1,1]); yi.append(hv[b]*[0,1,1])
xi,yi=np.array(xi),np.array(yi); _,k=np.unique(np.round(xi,4),axis=0,return_index=True); xi,yi=xi[k],yi[k]
Y=X+RBFInterpolator(xi,yi-xi,kernel='thin_plate_spline',smoothing=1e-7,degree=1)(X)
# then the surface itself, gently: every point to the nearest of the other's with the same way out; stiff at first
fq=q[:11144]; tt=np.concatenate([fq[:,[0,1,2]],fq[:,[0,2,3]]]); tt=tt[(tt[:,0]!=tt[:,1])&(tt[:,1]!=tt[:,2])&(tt[:,0]!=tt[:,2])]
e=np.unique(np.sort(np.concatenate([tt[:,[0,1]],tt[:,[1,2]],tt[:,[2,0]]]),1),axis=0); n=11248; Ladj=coo_matrix((np.ones(len(e)*2),(np.r_[e[:,0],e[:,1]],np.r_[e[:,1],e[:,0]])),(n,n)).tocsr(); Lap=diags(np.asarray(Ladj.sum(1)).ravel())-Ladj
# dense points on MakeHuman's head
rs=np.random.RandomState(0); a,b,c=hv[ht[:,0]],hv[ht[:,1]],hv[ht[:,2]]; ar=np.linalg.norm(np.cross(b-a,c-a),axis=1); fi=rs.choice(len(ht),400000,p=ar/ar.sum()); u,w=rs.rand(2,400000); fl=u+w>1; u[fl],w[fl]=1-u[fl],1-w[fl]; hp=a[fi]+(b-a)[fi]*u[:,None]+(c-a)[fi]*w[:,None]; hnv=norms(hv,ht); hn=hnv[ht[fi,0]]*(1-u-w)[:,None]+hnv[ht[fi,1]]*u[:,None]+hnv[ht[fi,2]]*w[:,None]; hn/=np.linalg.norm(hn,axis=1,keepdims=True)+1e-9
tree=cKDTree(np.concatenate([hp,hn*.02],1)); y=Y[:n].copy(); y0=y.copy()
for it,st in enumerate([300,300,200,200,120,120,100,100]):
    N=norms(y,tt); dd,ii=tree.query(np.concatenate([y,N*.02],1),workers=2); p=hp[ii]; ok=(np.linalg.norm(p-y,axis=1)<.014)&((hn[ii]*N).sum(1)>.6); W=ok.astype(float)*1.0
    solve=factorized((diags(W+1e-3)+st*.05*Lap).tocsc()); D=np.stack([solve(W*(p-y)[:,c]) for c in range(3)],1); y=y+D; print(it,'fit',np.linalg.norm((p-y)[ok],axis=1).mean()*1000,ok.mean())
# the inner parts (eyes, mouth, lashes) go with the skin next to them
D=y-X[:n]; kd=cKDTree(X[:n]); dd,ii=kd.query(X[n:],k=12); w=1/(dd+1e-4)**2; w/=w.sum(1,keepdims=True); Z=np.concatenate([y,X[n:]+(D[ii]*w[:,:,None]).sum(1)])
np.savez('/tmp/hd/reg0.npz',X=X,s=s,R=R,t=t,T=T,Z=Z,tt=tt,ht=ht); print('chin',Z[966],'nose',Z[4857])
