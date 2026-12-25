"""Shared hands for the figures: smooth volumes, a mesher, the skeleton, and the file writer.
Every surface is found from a formula and gets its shading from the same formula, so nothing is lumpy however few
triangles it has. Z is up and the face looks towards -Y here; the file is written the way Godot wants it."""
import bpy,json,struct,os,sys
import numpy as np
from math import sin,cos,pi
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'));OUT=os.path.join(ROOT,'client/art/avatar')
V=lambda *a:np.array(a,float)
norm=lambda a:np.sqrt((a*a).sum(-1))
unit=lambda a:a/(norm(a)[...,None]+1e-12)
def step(a,b,x):
 t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def mix(a,b,t):return a+(b-a)*t
# ------------------------------------------------------------------ volumes, all as distance
def ell(P,c,r,R=None):
 q=P-np.asarray(c,float);r=np.asarray(r,float)
 if R is not None:q=q@R
 k=norm(q/r);return k*(k-1)/np.maximum(norm(q/r**2),1e-6)
def rod(P,a,b,ra,rb,flat=None):
 """A tapered rod. flat squeezes it along x, y and z."""
 a=np.asarray(a,float);b=np.asarray(b,float);k=1.
 if flat is not None:f=np.asarray(flat,float);P=P/f;a=a/f;b=b/f;k=f.min()
 ab=b-a;d=P-a;t=np.clip((d@ab)/max(ab@ab,1e-12),0,1);return (norm(d-t[...,None]*ab)-(ra+(rb-ra)*t))*k
def path(P,pts,rr,flat=None,k=0):
 """Rods through several points."""
 out=None
 for i in range(len(pts)-1):
  d=rod(P,pts[i],pts[i+1],rr[i],rr[i+1],flat);out=d if out is None else (smin(out,d,k) if k else np.minimum(out,d))
 return out
def box(P,c,r,e=.004,R=None):
 q=P-np.asarray(c,float)
 if R is not None:q=q@R
 q=np.abs(q)-(np.asarray(r,float)-e);return norm(np.maximum(q,0))+np.minimum(q.max(-1),0)-e
def torus(P,c,R_,r,axis=2,flat=1.):
 q=P-np.asarray(c,float);i=[a for a in range(3) if a!=axis];return np.sqrt((norm(q[...,i])-R_)**2+(q[...,axis]/flat)**2)-r
def smin(a,b,k):
 h=np.clip(.5+.5*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h)
def smax(a,b,k):return -smin(-a,-b,k)
def both(*d,k=.03):
 o=d[0]
 for x in d[1:]:o=smin(o,x,k)
 return o
def turn(x=0,y=0,z=0):
 X=np.array([[1,0,0],[0,cos(x),-sin(x)],[0,sin(x),cos(x)]]);Y=np.array([[cos(y),0,sin(y)],[0,1,0],[-sin(y),0,cos(y)]]);Z=np.array([[cos(z),-sin(z),0],[sin(z),cos(z),0],[0,0,1]]);return Z@Y@X
def noise(P,f,seed=0):
 q=P*f+1000;i=np.floor(q).astype(np.int64);t=q-i;t=t*t*(3-2*t);r=0
 for a in(0,1):
  for b in(0,1):
   for c in(0,1):
    j=i+np.array([a,b,c]);h=(j[:,0]*374761393+j[:,1]*668265263+j[:,2]*2147483647+seed*974634777)&0xffffffff;h=((h^(h>>13))*1274126177)&0xffffffff
    r=r+((h^(h>>16))&0xffff)/65535*(t[:,0] if a else 1-t[:,0])*(t[:,1] if b else 1-t[:,1])*(t[:,2] if c else 1-t[:,2])
 return r
# ------------------------------------------------------------------ the skeleton everybody shares
H=1.07
HIP=V(0,0,.63);SPINE=V(0,0,.78);CHEST=V(0,0,.95);NECK=V(0,.004,1.115);HC=V(0,-.008,1.115+.226*H)
J={'hips':(HIP,None),'spine':(SPINE,'hips'),'chest':(CHEST,'spine'),'neck':(NECK,'chest'),'head':(NECK+V(0,-.004,.055*H),'neck')}
ARM={};LEG={}
for q,n in((-1,'R'),(1,'L')):
 a=V(q*.168,.004,1.045);e=a+V(q*sin(.34),0,-cos(.34))*.215;f=e+V(q*sin(.24),-.10,-cos(.24))*.195;ARM[n]=(a,e,f,q);J['au'+n]=(a,'chest');J['al'+n]=(e,'au'+n);J['ha'+n]=(f,'al'+n)
 x=q*.083;t=V(x,0,.60);k=V(x*1.02,-.012,.335);an=V(x*1.02,.008,.075);LEG[n]=(t,k,an,q);J['lu'+n]=(t,'hips');J['ll'+n]=(k,'lu'+n);J['fo'+n]=(an,'ll'+n)
JOINTS=list(J)
def head(x,y,z):return HC+V(x,y,z)*H
def rods():
 """What each bone carries: from, to, the two radii, the bone and the one it slides over to."""
 r=[(HIP,SPINE,.15,.15,'hips','spine'),(SPINE,CHEST,.15,.155,'spine','chest'),(CHEST,V(0,0,1.03),.155,.13,'chest',None),(V(0,.004,1.045),NECK+V(0,0,.03),.075,.062,'chest','neck'),(NECK+V(0,0,.03),NECK+V(0,0,.075),.062,.06,'neck','head'),(NECK+V(0,0,.10),HC+V(0,0,.05),.10,.20,'head',None)]
 for n in 'RL':
  a,e,f,q=ARM[n];r+=[(V(q*.09,.004,1.03),a+(e-a)*.10,.075,.062,'chest','au'+n),(a+(e-a)*.10,a+(e-a)*.82,.062,.052,'au'+n,None),(a+(e-a)*.82,e+(f-e)*.18,.052,.048,'au'+n,'al'+n),(e+(f-e)*.18,e+(f-e)*.86,.048,.036,'al'+n,None),(e+(f-e)*.86,f+(f-e)*.10,.036,.034,'al'+n,'ha'+n),(f+(f-e)*.10,f+(f-e)*.72,.036,.036,'ha'+n,None)]
  t,k,an,q=LEG[n];r+=[(V(t[0]*.8,0,.665),t+V(0,0,-.045),.095,.085,'hips','lu'+n),(t+V(0,0,-.045),t+(k-t)*.80,.085,.062,'lu'+n,None),(t+(k-t)*.80,k+(an-k)*.20,.062,.056,'lu'+n,'ll'+n),(k+(an-k)*.20,an+V(0,0,.030),.056,.044,'ll'+n,None),(an+V(0,0,.030),an+V(0,-.01,-.035),.044,.046,'ll'+n,'fo'+n),(an+V(0,-.0,-.045),an+V(0,-.10,-.045),.05,.05,'fo'+n,None)]
 return r
RODS=rods()
# Clothes with sleeves are cut with the arms held out, so that there is cloth all the way round the arm and up under it.
# Afterwards the arms are lowered to the way the skeleton rests.
ARM0=dict(ARM);HELD=[0.]
def hold(angle):
 HELD[0]=angle
 for n,(a,e,f,q) in ARM0.items():R=turn(0,-q*angle,0);ARM[n]=(a,a+R@(e-a),a+R@(f-a),q)
 RODS[:]=rods()
def lowered(P,N,W):
 if not HELD[0]:return P,N
 P,N=P.copy(),N.copy()
 for n,(a,_,_,q) in ARM0.items():
  w=W[:,[JOINTS.index(j+n) for j in('au','al','ha')]].sum(1);use=w>1e-4
  if use.any():A=np.eye(3)[None]*(1-w[use])[:,None,None]+turn(0,-q*HELD[0],0)[None]*w[use][:,None,None];P[use]=a+np.linalg.solve(A,(P[use]-a)[...,None])[...,0];N[use]=unit(np.einsum('nji,nj->ni',A,N[use]))
 return P,N
def weights(P,soft=.016):
 """How much of every bone a place follows. Skin and all clothes use the same answer, so they move as one."""
 D=np.stack([rod(P,q[0],q[1],q[2],q[3]) for q in RODS],1);side=np.array([0 if q[4][-1] not in 'RL' and (q[5] or 'x')[-1] not in 'RL' else (-1 if (q[4] if q[4][-1] in 'RL' else q[5])[-1]=='R' else 1) for q in RODS])
 D=D+.5*np.maximum(0,-side[None,:]*P[:,:1]-.004)*(side!=0);e=np.exp(-np.clip(D-D.min(1,keepdims=True),0,1)/soft);W=np.zeros((len(P),len(JOINTS)))
 for i,(a,b,_,_,one,two) in enumerate(RODS):
  if two:u=step(0,1,np.clip(((P-a)@(b-a))/((b-a)@(b-a)),0,1));W[:,JOINTS.index(one)]+=e[:,i]*(1-u);W[:,JOINTS.index(two)]+=e[:,i]*u
  else:W[:,JOINTS.index(one)]+=e[:,i]
 return W/W.sum(1,keepdims=True)
def all_of(P):return weights(P)
all_of.own=True # gloves: the hand and nothing else decides
def only(bone):
 def w(P):
  W=np.zeros((len(P),len(JOINTS)));W[:,JOINTS.index(bone)]=1;return W
 w.own=True;return w
def skirt(top,low,follow):
 """Cloth round both legs: still at the waist, following the nearest leg further down."""
 def w(P):
  W=np.zeros((len(P),len(JOINTS)));s=follow*step(top,mix(top,low,.75),P[:,2]);l=step(-.075,.075,P[:,0]);W[:,JOINTS.index('hips')]=1-s;W[:,JOINTS.index('luL')]=s*l;W[:,JOINTS.index('luR')]=s*(1-l);up=step(top,top+.12,P[:,2])
  return W*(1-up[:,None])+weights(P)*up[:,None]
 return w
def bulk(P):
 """Where a rounder or a stronger body grows: belly and hips, and shoulders and limbs."""
 z=P[:,2];ax=np.abs(P[:,0]);arm=np.zeros(len(P))
 for n in 'RL':a,e,f,q=ARM0[n];arm=np.maximum(arm,step(.02,-.03,np.minimum(rod(P,a,e,.075,.07),rod(P,e,f,.07,.045))-.02)*step(.13,.20,ax)*step(f[2]-.01,f[2]+.06,z))
 torso=np.exp(-((z-.745)/.135)**2)*(1-arm)*step(.50,.60,z)*(1+.35*step(.05,-.1,P[:,1]));leg=step(.09,.20,z)*step(.70,.58,z)
 return np.clip(torso+.55*leg*step(.30,.6,z),0,1),np.clip(arm+.55*step(.92,1.04,z)*step(1.13,1.07,z)*step(.05,.15,ax)+.5*leg,0,1)
def figure_of(P):
 """What tells a man's figure from a woman's, from -1 to 1: over 0 is broader on him, under 0 broader on her. It lies
 hidden in the part number, so everything that is worn follows the body under it."""
 z=P[:,2];ax=np.abs(P[:,0]);arm=np.zeros(len(P))
 for n in 'RL':a,e,f,q=ARM0[n];arm=np.maximum(arm,step(.03,-.02,np.minimum(rod(P,a,e,.06,.06),rod(P,e,f,.06,.04))-.01)*step(.12,.19,ax)*step(f[2]+.02,e[2]+.08,z))
 g=lambda c,w:np.exp(-((z-c)/w)**2);trunk=1.0*g(1.035,.075)+.80*g(.815,.075)-.95*g(.640,.085)
 leg=step(.30,.58,z)*step(.64,.56,z);body=trunk*(1-arm)*(1-leg)-.95*g(.640,.085)*leg*(1-arm)
 return np.clip(body*step(1.145,1.10,z)+arm*.55,-1,1)*step(1.16,1.12,z)
# ------------------------------------------------------------------ from formula to mesh
def grad(f,P,e=.0012):
 g=np.empty_like(P)
 for i in range(3):d=np.zeros(3);d[i]=e;g[:,i]=f(P+d)-f(P-d)
 return g/(2*e)
def chunk(f,P,n=60000):return np.concatenate([f(P[i:i+n]) for i in range(0,len(P),n)]) if len(P) else np.zeros(0)
def settle(f,P,times=3,most=.01):
 for _ in range(times):
  d=chunk(f,P);g=grad(f,P);m=np.clip(d/np.maximum((g*g).sum(1),.05),-most,most);P=P-g*m[:,None]
 return P
def around(f,lo=(-.95,-.55,-.02),hi=(.95,.62,1.95),s=.035):
 ax=[np.arange(lo[i],hi[i]+s,s) for i in range(3)];G=np.stack(np.meshgrid(*ax,indexing='ij'),-1).reshape(-1,3);d=chunk(f,G);q=G[d<s*1.05]
 assert len(q),'nothing here';return q.min(0)-s*1.1,q.max(0)+s*1.1
def nets(f,lo,hi,s):
 """One point in every cell the surface passes through, put where the planes of the surface meet. So a hem, a cuff or
 the edge of a pocket becomes a clean line, however coarse the grid is."""
 n=np.ceil((hi-lo)/s).astype(int)+1;ax=[lo[i]+np.arange(n[i])*s for i in range(3)];G=np.stack(np.meshgrid(*ax,indexing='ij'),-1);d=chunk(f,G.reshape(-1,3)).reshape(n);P,F=skinned(d,lo,s)
 cell=np.full(tuple(n-1),-1);at=skinned.cells;cell[tuple(at.T)]=np.arange(len(at));A=np.zeros((len(P),3,3));b=np.zeros((len(P),3));I=d<0
 for k in range(3):
  up=[slice(None)]*3;dn=[slice(None)]*3;up[k]=slice(1,None);dn[k]=slice(None,-1);da,db=d[tuple(dn)],d[tuple(up)];e=np.stack(np.nonzero(I[tuple(dn)]!=I[tuple(up)]),1)
  if not len(e):continue
  u,v=da[tuple(e.T)],db[tuple(e.T)];w=np.clip(u/(u-v),0,1);X=lo+e*s;ends=X.copy();ends[:,k]+=s;Y=X+(ends-X)*w[:,None];m=chunk(f,Y);side=(m<0)==(u<0);w=np.where(side,w+(1-w)*np.clip(m/np.where(m-v==0,1,m-v),0,1),w*np.clip(u/np.where(u-m==0,1,u-m),0,1));Y=X+(ends-X)*w[:,None];g=np.concatenate([unit(grad(f,Y[q:q+60000],.0005)) for q in range(0,len(Y),60000)]);o=[q for q in range(3) if q!=k];nn=g[:,:,None]*g[:,None,:];nd=g*((g*Y).sum(1))[:,None]
  for a in(0,-1):
   for c in(0,-1):
    q=e.copy();q[:,o[0]]+=a;q[:,o[1]]+=c;ok=((q>=0)&(q<n-1)).all(1);ci=np.full(len(q),-1);ci[ok]=cell[tuple(q[ok].T)];ok=ci>=0;np.add.at(A,ci[ok],nn[ok]);np.add.at(b,ci[ok],nd[ok])
 w,U=np.linalg.eigh(A);big=w>w[:,-1:]*.085;inv=np.where(big,1/np.where(big,w,1),0);r=b-np.einsum('nij,nj->ni',A,P);move=np.einsum('nij,nj->ni',U,inv*np.einsum('nji,nj->ni',U,r));Q=P+move;l=lo+at*s;return np.clip(Q,l-s*.15,l+s*1.15),F
def skinned(d,lo,s):
 """The surface of a block of distances."""
 I=d<0;n=d.shape
 c=[(a,b,e) for a in(0,1) for b in(0,1) for e in(0,1)];sl=lambda k:tuple(slice(k[i],n[i]-1+k[i]) for i in range(3));count=sum(I[sl(k)].astype(int) for k in c);cell=(count>0)&(count<8);acc=np.zeros(cell.shape+(3,));num=np.zeros(cell.shape)
 for i,a in enumerate(c):
  for b in c[i+1:]:
   if sum(abs(a[k]-b[k]) for k in range(3))!=1:continue
   da,db=d[sl(a)],d[sl(b)];hit=(da<0)!=(db<0);t=np.where(hit,da/np.where(hit,da-db,1),0)
   for k in range(3):acc[...,k]+=np.where(hit,a[k]+(b[k]-a[k])*t,0)
   num+=hit
 at=np.stack(np.nonzero(cell),1);skinned.cells=at;P=lo+(at+acc[cell]/num[cell][:,None])*s;ix=np.full(cell.shape,-1);ix[cell]=np.arange(len(at));F=[]
 for k in range(3):
  o=[i for i in range(3) if i!=k];A=np.moveaxis(I,k,0);X=np.moveaxis(ix,(k,o[0],o[1]),(0,1,2));e=A[:-1,1:-1,1:-1]!=A[1:,1:-1,1:-1];i,j,l=np.nonzero(e);q=np.stack([X[i,j,l],X[i,j+1,l],X[i,j+1,l+1],X[i,j,l+1]],1);flip=A[:-1,1:-1,1:-1][e]
  if k==1:flip=~flip
  q[~flip]=q[~flip][:,::-1];F.append(q)
 return P,np.concatenate(F)
def whole(P,F,least=None):
 """Leaves out closed hollows inside the shape and crumbs that hang in the air."""
 l=np.arange(len(P))
 while 1:
  m=l[F].min(1);k=l.copy();np.minimum.at(k,F.ravel(),np.repeat(m,F.shape[1]));k=k[k]
  if (k==l).all():break
  l=k
 T=np.concatenate([F[:,[0,1,2]],F[:,[0,2,3]]]);c=l[T[:,0]];v=np.bincount(c,(P[T[:,0]]*np.cross(P[T[:,1]],P[T[:,2]])).sum(1)/6,len(P));big=v[np.argmax(np.abs(v))];return F[(v*np.sign(big))[l[F[:,0]]]>(np.abs(big)*.05 if least is None else least)]
def thin(P,F,want):
 """Fewer triangles where the surface is flat."""
 T=np.concatenate([F[:,[0,1,2]],F[:,[0,2,3]]]) if F.shape[1]==4 else F
 if len(T)<=want:return P,T
 me=bpy.data.meshes.new('t');me.from_pydata(P.tolist(),[],T.tolist());o=bpy.data.objects.new('t',me);bpy.context.collection.objects.link(o);bpy.context.view_layer.objects.active=o;m=o.modifiers.new('d','DECIMATE');m.ratio=want/len(T);bpy.ops.object.modifier_apply(modifier='d');me=o.data;me.calc_loop_triangles()
 P=np.empty(len(me.vertices)*3);me.vertices.foreach_get('co',P);T=np.empty(len(me.loop_triangles)*3,int);me.loop_triangles.foreach_get('vertices',T);bpy.data.objects.remove(o);bpy.data.meshes.remove(me);return P.reshape(-1,3),T.reshape(-1,3)
def solid(f,s=.011,tris=3000,bounds=None,edges=.80):
 lo,hi=bounds or around(f);P,F=nets(f,np.asarray(lo,float),np.asarray(hi,float),s)
 if tris>=1200:F=whole(P,F);use=np.unique(F);re=np.full(len(P),-1);re[use]=np.arange(len(use));P,F=P[use],re[F]
 P=settle(f,P,2,s);P,T=thin(P,F,tris);P=settle(f,P,2,s*.6);A=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]);T=T[norm(A)>1e-9];N=unit(grad(f,P));A=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]])
 if ((A*N[T].mean(1)).sum(1)<0).mean()>.5:T=T[:,::-1]
 # A fold the thinning left behind would be a hole in the skin: it is turned the right way out.
 P,T,N=facets(f,P,T,edges);A=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]);bad=(A*N[T].sum(1)).sum(1)<0;T[bad]=T[bad][:,::-1]
 return P,T,N
def facets(f,P,T,limit=.80):
 """Smooth where the surface is smooth, and two or three normals where it turns a corner."""
 X=P[T];c=X.mean(1,keepdims=True);d=c-X;L=norm(d)[...,None];Y=X+d*np.minimum(.42,.0045/np.maximum(L,1e-9));n=unit(grad(f,Y.reshape(-1,3),.0009));v=T.ravel();s=np.zeros_like(P);np.add.at(s,v,n);m=unit(s);hard=np.zeros(len(P),bool);np.logical_or.at(hard,v,(n*m[v]).sum(1)<limit);R=T.ravel().copy();newP=[];newN=[];k=len(P);N=m
 order=np.argsort(v,kind='stable');vs=v[order];start=np.searchsorted(vs,np.arange(len(P)));end=np.searchsorted(vs,np.arange(len(P)),side='right')
 for i in np.nonzero(hard)[0]:
  ix=order[start[i]:end[i]];groups=[]
  for q in ix:
   for g in groups:
    if n[q]@unit(g[0])>.72:g[0]=g[0]+n[q];g[1].append(q);break
   else:groups.append([n[q].copy(),[q]])
  N[i]=unit(groups[0][0])
  for g in groups[1:]:R[g[1]]=k;k+=1;newP.append(P[i]);newN.append(unit(g[0]))
 if newP:P=np.concatenate([P,np.array(newP)]);N=np.concatenate([N,np.array(newN)])
 return P,R.reshape(-1,3),N
def shade(P,N,world):
 """How open the sky is above each point, from the same formulas."""
 o=np.zeros(len(P))
 for h,w in((.010,.30),(.024,.28),(.05,.24),(.09,.18)):o+=w*np.clip(1-chunk(world,P+N*h)/h,0,1)
 return np.clip(1-o,0,1)
def calm(a,P,T,times=3):
 """A shade that changes too fast for the net shows its triangles. Neighbours share it."""
 _,i=np.unique(np.round(P*2e4).astype(int),axis=0,return_inverse=True);i=i.ravel();n=i.max()+1;c=np.maximum(np.bincount(i,minlength=n),1);b=np.bincount(i,a,n)/c;F=i[T];u=np.concatenate([F[:,0],F[:,1],F[:,2]]);v=np.concatenate([F[:,1],F[:,2],F[:,0]]);u,v=np.concatenate([u,v]),np.concatenate([v,u]);k=np.maximum(np.bincount(u,minlength=n),1)
 for _ in range(times):b=.45*b+.55*np.bincount(u,b[v],n)/k
 return b[i]
# ------------------------------------------------------------------ the chart: where a pattern lies on the cloth, in metres
ROUND={'torso':1.,'arm':.4,'leg':.6,'none':1.}
KIND={'torso':0.,'arm':1.,'leg':2.,'none':3.}
def limb(P,a,e,f,q,ahead=V(0,-1,0)):
 """Along and around an arm or a leg."""
 best=np.full(len(P),9.);u=np.zeros(len(P));v=np.zeros(len(P));l0=0
 for s,t in((a,e),(e,f)):
  ab=t-s;l=norm(ab);w=ab/l;k=np.clip((P-s)@w,-.15,l+.15);R=P-s-k[:,None]*w;d=norm(P-s-np.clip(k,0,l)[:,None]*w);x=unit(ahead-w*(ahead@w));y=np.cross(w,x);hit=d<best;best=np.minimum(best,d);u=np.where(hit,np.arctan2(R@y,R@x)*q,u);v=np.where(hit,l0+k,v);l0+=l
 return u/(2*pi),v,l0
def chart(P,kind):
 if kind=='arm' or kind=='leg':
  L=limb(P,*(ARM if kind=='arm' else LEG)['L']);R=limb(P,*(ARM if kind=='arm' else LEG)['R']);l=P[:,0]>0;u=np.where(l,L[0],R[0]);v=np.where(l,L[1],R[1]);return u*ROUND[kind],1.05-v if kind=='arm' else .60-v,v/L[2]
 return np.arctan2(P[:,0],-P[:,1])/(2*pi)*ROUND['torso'],P[:,2].copy(),np.zeros(len(P))
def divided(P,T,N,ao,fn):
 """Triangles that lie across the line fn=0 are cut there, so that a border between two parts is a clean line."""
 g=fn(P);g=np.where(np.abs(g)<1e-6,1e-6,g);s=g[T]>0;mix=s.any(1)&~s.all(1);new=[];made={};E=[];k=len(P)
 def cross(a,b):
  q=(min(a,b),max(a,b))
  if q not in made:made[q]=k+len(E);E.append((q[0],q[1],g[q[0]]/(g[q[0]]-g[q[1]])))
  return made[q]
 for tri,sg in zip(T[mix],s[mix]):
  j=int(np.argmax(sg)) if sg.sum()==1 else int(np.argmin(sg));a,b,c=np.roll(tri,-j);x=cross(a,b);y=cross(a,c);new+=[(a,x,y),(x,b,c),(x,c,y)]
 if not E:return P,T,N,ao
 i,j,w=np.array([e[0] for e in E]),np.array([e[1] for e in E]),np.array([e[2] for e in E]);cut=lambda A:np.concatenate([A,A[i]*(1-w[:,None])+A[j]*w[:,None]])
 return cut(P),np.concatenate([T[~mix],np.array(new,int)]),unit(cut(N)),cut(ao[:,None])[:,0]
class Mesh:
 """Collects parts with everything a point has to know."""
 def __init__(s):s.v=[]
 def add(s,P,T,N,slot=0,kind='none',ao=None,w=None,uv=None,uv2=None,colour=None,morph=None):
  ao=np.ones(len(P)) if ao is None else ao;parts=uv is None and callable(kind)
  if parts and not isinstance(w,np.ndarray) and np.isscalar(slot):
   for fn in getattr(kind,'borders',()):P,T,N,ao=divided(P,T,N,ao,fn)
  n=len(P);W=(w or weights)(P) if not isinstance(w,np.ndarray) else w;down,turned=lowered(P,N,W);b,m=bulk(down)
  if uv is None and callable(kind):
   t=kind(P[T].mean(1)) if len(T) else np.zeros(0,int)
   if not isinstance(w,np.ndarray) and len(T) and not HELD[0] and not getattr(w,'own',False):
    # The side of a shirt lies close to the arm but does not go with it when the arm is lifted.
    use=np.unique(T[t==0]);arm=[JOINTS.index(x+q) for x in('au','al','ha') for q in 'RL']
    if hasattr(kind,'arm') and w is None and len(use):use=use[kind.arm(P[use])>=0] # buttons and stripes on a sleeve
    if len(use):rest=weights(P[use]*V(.62,1,1));rest[:,arm]=0;rest/=rest.sum(1,keepdims=True)+1e-12;mine=W[use].copy();mine[:,arm]*=step(.875,.975,P[use][:,2])[:,None];W=W.copy();W[use]=mine+rest*(1-mine.sum(1,keepdims=True))
  else:t=np.full(len(T),int(KIND[kind] if uv is None else 3))
  # A corner belongs to its triangle: at the seam down the back, and where a sleeve begins, points are doubled.
  rows=[];index=[];count=0
  for z,name in enumerate(('torso','arm','leg','none')):
   Q=T[t==z]
   if not len(Q):continue
   if uv is None:
    u,v,along=chart(P,name);U=u[Q];r=ROUND[name];U=np.where(U.max(1,keepdims=True)-U>r/2,U+r,U);key=np.stack([Q.ravel(),np.round(U.ravel()*1e4).astype(np.int64)],1);qk,inv=np.unique(key,axis=0,return_inverse=True);inv=inv.ravel();vi=qk[:,0];one=np.zeros(len(qk));one[inv]=U.ravel();A=np.stack([one,v[vi]],1);B=np.stack([np.full(len(vi),float(z)),along[vi]],1)
   else:vi,inv=np.unique(Q.ravel(),return_inverse=True);A=uv[vi];B=uv2[vi] if uv2 is not None else np.stack([np.full(len(vi),3.),np.zeros(len(vi))],1)
   C=np.stack([np.full(len(vi),slot/8+.0001) if np.isscalar(slot) else slot[vi]/8,ao[vi],b[vi],m[vi]],1) if colour is None else colour[vi]
   rows.append((down[vi],turned[vi],A,B,C,W[vi],[(dp[vi],dn[vi]) for dp,dn in morph] if morph else None));index.append(inv.reshape(-1,3)+count);count+=len(vi)
  for r in rows:r[3][:,0]+=.4*figure_of(r[0])
  s.v.append((rows,np.concatenate(index),count));return s
 def packed(s):
  R=[r for q in s.v for r in q[0]];out=[];o=0
  for rows,ix,c in s.v:out.append(ix+o);o+=c
  a=[np.concatenate([r[i] for r in R]) for i in range(6)];M=None
  if any(r[6] for r in R):
   k=max(len(r[6]) for r in R if r[6]);M=[(np.concatenate([r[6][i][0] if r[6] else np.zeros_like(r[0]) for r in R]),np.concatenate([r[6][i][1] if r[6] else np.zeros_like(r[0]) for r in R])) for i in range(k)]
  return a+[np.concatenate(out),M]
# ------------------------------------------------------------------ the file
def write(name,meshes,folder=OUT,bare=False):
 """meshes: {name: (Mesh, names of its shapes or None)}. One skeleton for all of them."""
 os.makedirs(folder,exist_ok=True);blob=bytearray();views=[];acc=[];G=lambda P:np.stack([P[:,0],P[:,2],-P[:,1]],1)
 def put(a,comp,kind,target=None,bounds=False,normal=False):
  while len(blob)%4:blob.append(0)
  views.append({'buffer':0,'byteOffset':len(blob),'byteLength':a.nbytes,**({'target':target} if target else {})});blob.extend(a.tobytes());d={'bufferView':len(views)-1,'componentType':comp,'count':len(a),'type':kind}
  if bounds:d['min'],d['max']=[float(x) for x in a.min(0)],[float(x) for x in a.max(0)]
  if normal:d['normalized']=True
  acc.append(d);return len(acc)-1
 f32=lambda a:np.ascontiguousarray(a,np.float32);nodes=[];out=[];total=0
 for i,k in enumerate(JOINTS):
  p,par=J[k];d=p-(J[par][0] if par else V(0,0,0));nodes.append({'name':k,'translation':[float(d[0]),float(d[2]),float(-d[1])]})
 for i,k in enumerate(JOINTS):
  if J[k][1]:nodes[JOINTS.index(J[k][1])].setdefault('children',[]).append(i)
 bind=np.tile(np.eye(4,dtype=np.float32),(len(JOINTS),1,1))
 for i,k in enumerate(JOINTS):p=J[k][0];bind[i,3,:3]=[-p[0],-p[2],p[1]]
 skin=put(bind.reshape(-1,16),5126,'MAT4');roots=[JOINTS.index('hips')]
 for n,(m,shapes) in meshes.items():
  P,N,A,B,C,W,T,M=m.packed();top=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,top,1);w[w<.012]=0;w/=w.sum(1,keepdims=True);top=np.where(w>0,top,0);w8=np.round(w*255).astype(int);w8[:,0]+=255-w8.sum(1)
  prim={'attributes':{'POSITION':put(f32(G(P)),5126,'VEC3',34962,True),'NORMAL':put(f32(G(unit(N))),5126,'VEC3',34962),'TEXCOORD_0':put(f32(A),5126,'VEC2',34962),'TEXCOORD_1':put(f32(B),5126,'VEC2',34962),'COLOR_0':put(np.ascontiguousarray(np.clip(np.round(C*255),0,255),np.uint8),5121,'VEC4',34962,normal=True),'JOINTS_0':put(np.ascontiguousarray(top,np.uint8),5121,'VEC4',34962),'WEIGHTS_0':put(np.ascontiguousarray(w8,np.uint8),5121,'VEC4',34962,normal=True)},'indices':put(np.ascontiguousarray(T.ravel(),np.uint32 if len(P)>65535 else np.uint16),5125 if len(P)>65535 else 5123,'SCALAR',34963)}
  mesh={'name':n,'primitives':[prim]}
  if M:prim['targets']=[{'POSITION':put(f32(G(a)),5126,'VEC3',34962,True),**({} if bare else {'NORMAL':put(f32(G(b)),5126,'VEC3',34962)})} for a,b in M];mesh['weights']=[0.]*len(M);mesh['extras']={'targetNames':shapes}
  out.append(mesh);nodes.append({'name':n,'mesh':len(out)-1,'skin':0});roots.append(len(nodes)-1);total+=len(T)
 nodes.append({'name':'rig','children':roots});doc={'asset':{'version':'2.0','generator':'Paw Rescue'},'scene':0,'scenes':[{'nodes':[len(nodes)-1]}],'nodes':nodes,'meshes':out,'skins':[{'joints':list(range(len(JOINTS))),'inverseBindMatrices':skin,'skeleton':JOINTS.index('hips')}],'accessors':acc,'bufferViews':views,'buffers':[{'byteLength':len(blob)}]}
 while len(blob)%4:blob.append(0)
 j=json.dumps(doc,separators=(',',':')).encode();j+=b' '*(-len(j)%4);data=struct.pack('<4sII',b'glTF',2,28+len(j)+len(blob))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(blob),b'BIN\0')+bytes(blob);open(os.path.join(folder,name+'.glb'),'wb').write(data);print('PIECE',name,total,'triangles',len(data)//1024,'kB',flush=True)
