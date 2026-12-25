"""Hair. Every lock is a volume of its own that starts at the parting, follows the skull and falls free of the body.
All measures are in heads: 0 is the middle of the head and one unit is H metres."""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from form import *
from figure import skull,torso,neck_,LON
S=.0058;CORE=V(0,-.02,-.012)
STRAND,COIL,ROPE,TIE,BUZZ=range(5)
rng=np.random.default_rng
# The hair is made to lie outside a rather broad face, so that round cheeks never come through it.
ROOMY=dict(sq=.45,cheek=.020)
# The hairline, right round: from the middle of the forehead to the nape.
LINE=((0,.35,.62,.86,1.02,1.14,1.22,1.30,1.44,1.75,2.1,2.6,pi),(.172,.172,.163,.138,.095,.038,-.012,-.050,.004,.006,-.084,-.137,-.152))
# Hair beside the face keeps clear of the eyes: how far out it has to be at each height.
CLEAR=((-.30,-.20,-.12,-.05,.01,.055,.100,.155),(.0,.095,.156,.180,.184,.176,.128,.0))
def way(lon,lat):lon,lat=np.broadcast_arrays(np.asarray(lon,float),np.asarray(lat,float));return np.stack([np.sin(lon)*np.cos(lat),-np.cos(lon)*np.cos(lat),np.sin(lat)],-1)
def lonlat(P):q=P-CORE;return np.arctan2(q[...,0],-q[...,1]),np.arctan2(q[...,2],np.hypot(q[...,0],q[...,1]))
def scalp(D,off=0.):
 """Where a ray from the middle of the head meets the skin, and a little beyond."""
 D=unit(np.asarray(D,float).reshape(-1,3));r=np.full(len(D),.45);o=np.broadcast_to(np.asarray(off,float),(len(D),))
 for _ in range(46):r=r-skull(CORE+D*r[:,None],ROOMY,{})*.85
 return CORE+D*(r+o)[:,None]
def lineat(lon,line=LINE):return np.interp(np.abs(lon),*line)
def body(P):
 Q=HC+P*H+V(0,0,.044)*(1-.62*step(-.20,-.42,P[:,2]))[:,None];return np.minimum(torso(Q,.030),np.minimum(neck_(Q)-.004,np.minimum(*[rod(Q,ARM[n][0],ARM[n][1],.062,.052) for n in 'RL'])))/H
def slerp(a,b,t):
 a,b=unit(a),unit(b);w=np.arccos(np.clip(a@b,-1,1));t=np.asarray(t,float)[:,None]
 return a+(b-a)*t if w<1e-3 else (np.sin((1-t)*w)*a+np.sin(t*w)*b)/np.sin(w)
def curve(P,n):
 """A smooth line through the points."""
 P=np.asarray(P,float)
 if len(P)<3:return P[0]+(P[-1]-P[0])*np.linspace(0,1,n)[:,None]
 Q=np.concatenate([[2*P[0]-P[1]],P,[2*P[-1]-P[-2]]]);u=np.linspace(0,len(P)-1-1e-9,n);i=u.astype(int);t=(u-i)[:,None];a,b,c,d=Q[i],Q[i+1],Q[i+2],Q[i+3];return .5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)
_lattice={}
def lattice():
 """The skull on a fixed grid, worked out once."""
 if not _lattice:
  # Kept between runs, and thrown away when the shape of the head is changed.
  import hashlib,inspect,tempfile;mark=hashlib.md5((inspect.getsource(skull)+inspect.getsource(__import__('figure').lowerface)+str([getattr(__import__('figure'),k) for k in('DOWN','SLIM','SQUARE','FRONT','BACK','CHINZ','CROWN','EYEX','EYEZ')])+str(ROOMY)+str(S)+str(__import__('figure').FACE)+str(__import__('figure').NOSE)).encode()).hexdigest()[:12];kept=os.path.join(tempfile.gettempdir(),'paw_skull_%s.npy'%mark)
  lo=np.floor(V(-.33,-.36,-.33)/S)*S;n=np.ceil(V(.66,.70,.66)/S).astype(int);G=np.stack(np.meshgrid(*[lo[i]+np.arange(n[i])*S for i in range(3)],indexing='ij'),-1);d=np.load(kept) if os.path.exists(kept) else chunk(lambda q:skull(q,ROOMY,{}),G.reshape(-1,3)).reshape(n).astype(np.float32);_lattice.update(lo=lo,n=n,G=G.astype(np.float32),d=d)
  if not os.path.exists(kept):np.save(kept[:-4]+'_%d.npy'%os.getpid(),d);os.replace(kept[:-4]+'_%d.npy'%os.getpid(),kept)
 return _lattice
class Mane:
 def __init__(s,seed=1):s.locks=[];s.caps=[];s.r=rng(seed);s.balls=[];s.solids=[];s.sheets=[]
 def lock(s,P,R,flat=.55,kind=STRAND,n=None,clear=True,tone=0.,out=None,soft=.0035):
  """R: thickness at even steps along the lock."""
  L=norm(np.diff(np.asarray(P),axis=0)).sum();n=n or int(np.clip(L/.026,6,26));P=curve(P,n);R=np.interp(np.linspace(0,1,n),np.linspace(0,1,len(R)),R)
  if clear:
   low=P[:,2]<-.13
   for _ in range(7):
    if not low.any():break
    d=body(P[low])-(R[low]*flat+.012);g=unit(grad(body,P[low],.004));P[low]-=g*np.minimum(d,0)[:,None]*.9
  N=unit(P-CORE)
  if out is not None:N=np.asarray(out,float);N=curve(N,n) if N.ndim==2 and len(N)!=n else N
  if out is None:k=step(-.02,-.16,P[:,2])[:,None];flatN=(P-V(0,-.01,0))*V(1,1,0);N=unit(N*(1-k)+unit(flatN)*k)
  s.locks.append(dict(P=P,R=np.maximum(R,.0016),N=np.broadcast_to(N,P.shape),flat=flat,kind=kind,seed=s.r.random(),tone=tone,soft=soft));return s

 # ---------------------------------------------------------------- hair as one calm mass with a few folds
 def sheet(s,cols,U,folds=7,depth=.008,thick=.012,hem=.0,tone=0.,wrap=False,clear=True,rows=20,front=True,back=False,early=.25,out=None,root=.10,grade=1.12,curly=0.):
  """cols: a line of points for every place U (0..1) round the head. The mass is smooth; creases run some of the way along
  it, never evenly, and the hem ends in a few points."""
  n=len(cols);R=s.r;U=np.asarray(U,float);w=1/folds
  edge=np.concatenate([[0],np.cumsum(R.uniform(.62,1.45,folds))]);edge=edge/edge[-1]*(U[-1]-U[0])+U[0];mid=(edge[1:]+edge[:-1])/2
  # The hem: every fold is longest in its middle and leans a little.
  k=np.clip(np.searchsorted(edge,U,side='right')-1,0,folds-1);f=(U-edge[k])/(edge[k+1]-edge[k]);lean=R.uniform(.35,.65,folds)[k];d=np.where(f<lean,1-f/lean,(f-lean)/(1-lean));longer=R.uniform(-.35,.35,folds)[k];cut=hem*(1-np.clip(d,0,1)**1.35*1.25+longer)
  G=np.zeros((rows,n,3));t=np.linspace(0,1,rows)**grade
  for i,c in enumerate(cols):
   c=np.asarray(c,float);L=np.concatenate([[0],np.cumsum(norm(np.diff(c,axis=0)))]);D=curve(c,60);l=np.concatenate([[0],np.cumsum(norm(np.diff(D,axis=0)))]);end=l[-1]
   if hem:e=unit(D[-1]-D[-3]);e=unit(e*.35+V(0,0,-.65)) if D[-1][2]<-.10 else e;D=np.concatenate([D,D[-1]+e*hem*1.6*np.array([[.5],[1.]])]);l=np.concatenate([l,[l[-1]+hem*.8,l[-1]+hem*1.6]]);end=max(end*.5,end+cut[i]-hem*.3)
   x=t*end;G[:,i]=np.stack([np.interp(x,l,D[:,a]) for a in range(3)],1)
  # Outwards: from the middle of the head, and straight out from the body further down.
  k_=step(.0,-.16,G[...,2:]);N=unit(unit(G-CORE)*(1-k_)+unit((G-V(0,-.01,0))*V(1,1,0)+1e-9)*k_)
  if out is not None:N=unit(np.stack([np.stack([np.interp(t,np.linspace(0,1,len(o)),np.asarray(o)[:,a]) for a in range(3)],1) for o in out],1))
  # Creases: sharp at the bottom, soft at the rims, each with its own beginning and end.
  cr=np.zeros((rows,n))
  for e in (edge if wrap else edge[1:-1]):
   a0=R.uniform(-.1,early);a1=R.uniform(.75,1.6);str_=R.uniform(.55,1.);dr=R.uniform(-.25,.25)*w;ph=R.uniform(0,6);x=np.abs(U[None]-(e+dr*(t[:,None]-.5)+(.10*w*np.sin(t[:,None]*5+ph) if not curly else .30*w*step(.12,.3,t[:,None])*np.sin(t[:,None]*curly*2*pi+ph))))
   if wrap:x=np.minimum(x,np.abs(U[-1]-U[0]+2*(U[1]-U[0])-x))
   cr=np.maximum(cr,str_*step(a0,a0+.22,t[:,None])*(1-step(a1-.25,a1,t[:,None]))*np.exp(-(x/(.30*w))**1.05))
  for m in mid:
   # Finer ones between them.
   a0=R.uniform(0,.7);a1=a0+R.uniform(.25,.6);x=np.abs(U[None]-m-R.uniform(-.25,.25)*w*(t[:,None]));cr=np.maximum(cr,.45*step(a0,a0+.18,t[:,None])*(1-step(a1-.15,a1,t[:,None]))*np.exp(-(x/(.18*w))**1.05))
  swell=thick*(root+(1-root)*np.minimum(1,t/.14)**.6)*(1-.62*step(.72,1.,t));bulge=0.
  if curly:
   ph_=R.uniform(0,2*pi,folds)[k];lift_=step(.10,.34,t)[:,None];bulge=depth*1.25*lift_*np.sin(t[:,None]*curly*2*pi+ph_[None]);bulge=(bulge+np.roll(bulge,1,1)+np.roll(bulge,-1,1))/3;cr=np.maximum(cr,.55*lift_*step(-.55,-1.,np.sin(t[:,None]*curly*2*pi+ph_[None]-.5)))
  # Beside the parting the mass begins at nothing, so that nobody looks in under its edge.
  thin=np.ones(n) if wrap or not front else step(.0,.16,U-U[0]);fat=swell[:,None]*(1-(1-thin)*(1-step(.0,.22,t))[:,None]);O=G+N*(fat-depth*cr*np.minimum(1,t/.10)[:,None]*(fat/np.maximum(swell[:,None],1e-6))+bulge)[...,None]
  # The edge beside the face is rolled in, thick and round.
  roll=np.ones(n) if wrap else np.minimum(1,np.minimum((U-U[0]) if front else 9,(U[-1]-U) if back else 9)/(.30*w));roll=np.sqrt(np.clip(1-(1-roll)**2,0,1));rl=np.broadcast_to(roll[None,:],(rows,n)) if not wrap else np.ones((rows,n));O=G+(O-G)*rl[...,None]-N*((1-rl)*thick*.25)[...,None]
  if clear:
   for _ in range(9):
    q=O.reshape(-1,3);low=np.nonzero(q[:,2]<-.12)[0]
    if not len(low):break
    dd=body(q[low])-.013;push=np.zeros_like(q)
    if not (dd<0).any():break
    bad=dd<0;push[low[bad]]=-unit(grad(body,q[low[bad]],.004))*dd[bad][:,None];push=push.reshape(O.shape);soft_=push
    for _ in range(2):z_=np.pad(soft_,((1,1),(1,1),(0,0)),mode='edge');soft_=(z_[1:-1,1:-1]*2+z_[:-2,1:-1]+z_[2:,1:-1]+z_[1:-1,:-2]+z_[1:-1,2:])/6
    O=O+np.where(norm(soft_)[...,None]>norm(push)[...,None],soft_,push)
  # Along the edge beside the face it runs in one even line.
  even=np.concatenate([[0],np.ones(rows-2),[0]])[:,None]*(1-step(.10,.30,U-U[0]) if front and not wrap else np.zeros(n))[None]
  for _ in range(4):O=O+(np.pad(O,((1,1),(0,0),(0,0)),mode='edge')[:-2]*.5+np.pad(O,((1,1),(0,0),(0,0)),mode='edge')[2:]*.5-O)*(even*.6)[...,None]
  I=O-N*(fat*1.55*(1-.35*step(.75,1.,t))[:,None]*rl)[...,None]
  s.sheets.append(dict(O=O,I=I,N=N,cr=cr,U=U,t=t,wrap=wrap,tone=tone,front=front));return s
 def fabric(s,h):
  """The mesh of a sheet: outside, inside, and closed round the edges."""
  if 'P' in h:return h
  # More rows where the mass bends, on the same curve, so that its outline is round when seen from near.
  near=getattr(s,'near',(.22,.8))
  for _ in range(2):
   O=h['O'];d=unit(np.diff(O,axis=0));bend=np.arccos(np.clip((d[1:]*d[:-1]).sum(-1),-1,1));bend=np.concatenate([[0],np.quantile(bend,near[1],axis=1),[0]]);far=np.quantile(norm(np.diff(O,axis=0)),.8,axis=1)
   at=[i for i in range(len(O)-1) if max(bend[i],bend[i+1])>near[0] and far[i]>.006 and h['t'][i]<.86]
   if not at:break
   def finer(A):
    Q=np.concatenate([2*A[:1]-A[1:2],A,2*A[-1:]-A[-2:-1]]);new=(9*(Q[1:-2]+Q[2:-1])-Q[:-3]-Q[3:])/16;return np.insert(A,np.array(at)+1,new[at],axis=0)
   h=dict(h,O=finer(O),I=finer(h['I']),N=unit(finer(h['N'])),cr=np.clip(finer(h['cr']),0,1),t=finer(np.asarray(h['t'])))
  O,I,U,t,cr=h['O'],h['I'],h['U'],h['t'],h['cr'];m,n=len(t),len(U);id_=np.arange(m*n).reshape(m,n);F=[]
  def quad(a,b,c,d):F.append(np.stack([a.ravel(),b.ravel(),c.ravel()],1));F.append(np.stack([a.ravel(),c.ravel(),d.ravel()],1))
  J=id_ if not h['wrap'] else np.concatenate([id_,id_[:,:1]],1);quad(J[:-1,:-1],J[:-1,1:],J[1:,1:],J[1:,:-1]);K=J+m*n;quad(K[:-1,:-1],K[1:,:-1],K[1:,1:],K[:-1,1:]);quad(J[-1,:-1],J[-1,1:],K[-1,1:],K[-1,:-1]);quad(J[0,:-1],J[0,1:],K[0,1:],K[0,:-1])
  P=np.concatenate([O.reshape(-1,3),I.reshape(-1,3)]);F=np.concatenate(F);A=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]);W=np.concatenate([h['N'].reshape(-1,3),-h['N'].reshape(-1,3)])
  F=F[norm(A)>1e-10];A=A[norm(A)>1e-10] if False else np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]);bad=(A*W[F].sum(1)).sum(1)<0;F[bad]=F[bad][:,::-1];N=soft_normals(P,F);L=norm(np.diff(O,axis=0)).sum(0).mean();wide=norm(np.diff(O[m//2],axis=0)).sum()
  uv=np.stack([np.broadcast_to((U-U[0])/(U[-1]-U[0])*wide/.030,(m,n)),np.broadcast_to(t[:,None],(m,n))],-1).reshape(-1,2);c=np.concatenate([cr.ravel(),0*cr.ravel()]);inner=np.concatenate([np.zeros(m*n),np.ones(m*n)])
  return dict(P=P,T=F,N=N,uv=np.concatenate([uv,uv]),kind=np.zeros(len(P)),seed=np.full(len(P),.5),tone=np.full(len(P),h['tone']),dim=(1-.74*c)*(1-.45*inner))
 # ---------------------------------------------------------------- the crown
 def cap(s,off=.012,line=LINE,kind=STRAND,side=None,rise=0.,ridge=0.,rows=26,fade=None,upto=None):
  """A close layer over the whole scalp. side: thinner over the ears. rise: more height on top."""
  s.caps.append(dict(off=off,line=line,kind=kind,side=side,rise=rise,ridge=ridge,rows=rows,fade=fade,upto=upto));return s
 def comb(s,part=0.,n=15,off=.018,length=-.02,r=.026,tip=.35,turn_in=0.,flare=0.,wave=0.,waves=2.,curl=0.,back=None,first=.80,crown=(.03,.16),mess=.12,flat=.46,front=None,flip=0.,layers=1,kind=STRAND,skip=None,body_=1.,curly=0.):
  """Locks from a parting, down both sides and round the back. length: how far down they reach."""
  if kind==STRAND:return s.combed(part,n,off,length,r,tip,turn_in,flare,wave,waves,back,first,crown,mess,front,flip,layers,skip,body_,curly)
  A=way(part,1.04);B=unit(V(crown[0]*(1 if part>=0 else -1),crown[1],.30))
  for layer in range(layers):
   for q in(-1,1):
    last=None
    for i in range(n):
     u=(i+.5+(.5 if layer else 0))/n;lam=first+(pi-first)*u**.92;S0=slerp(A,B,[np.clip(u*1.25,0,1)])[0];z=lineat(lam);L=length(q*lam) if callable(length) else length
     if L<z-.03 and z<-.012:z=-.012
     if skip and skip(q*lam):continue
     lat=np.arctan2(z+.012-CORE[2],.185);E=way(q*lam,lat);j=lambda k:(s.r.random()-.5)*k;lift=off*(1+.25*layer);D=slerp(S0,E,np.array([.0,.12,.34,.60,.82,1.]));P=scalp(D,lift*np.array([.10,.95,1.25,1.20,1.10,1.]))
     if front is not None and u<.16:L=front
     L=L*(1-.10*layer)+j(mess*.35)*min(1,abs(L)*3);e=P[-1];rad=unit(e*V(1,1,0));tan=V(-rad[1],rad[0],0)*q;fall=max(0,e[2]-L);m=max(2,int(fall/.055))if fall>.02 else 0;pts=[p for p in P];ph=j(.35)+lam*.6
     for k in range(1,m+1):
      t=k/m;zz=e[2]-fall*t;w=np.sin(t*waves*2*pi+ph)*wave*min(1,t*3);c=e+rad*(flare*t+w*.75+.012*t-turn_in*step(.55,1,t)*(1 if back is None else back)+flip*step(.7,1,t))+tan*(w*.55+j(.012)*mess*4+(1-i%3)*(pi-first)/n*.150*min(1,fall/.12)*t**1.6);pts.append(V(c[0],c[1],zz))
     th=r*body_*(1+j(.24));A_=np.array(pts);out=np.interp(A_[:,2],*CLEAR,left=0,right=0)+th*.62;near=step(.03,-.03,A_[:,1]);A_[:,0]+=q*np.maximum(0,out-q*A_[:,0])*near;s.lock(A_,[th*.35,th*.85,th*1.05,th*1.10,th*1.06,th*.94,th*max(tip,.26 if i%3==1 else .16)],flat,kind,tone=layer*.5,soft=.0085 if kind==STRAND else .0035)
     # Behind the gap to the next lock lies another, so that nobody sees through.
     if last is not None and kind==STRAND and len(last)>7 and len(A_)>7:c=curve(A_,12)*.5+curve(last,12)*.5;s.lock(c-unit((c-V(0,0,-.05))*V(1,1,0))*th*.38,[th*.35,th*.85,th*1.05,th*1.05,th*.95,th*.7,th*tip*.5],flat,kind,tone=.5,soft=.0085)
     last=A_
  return s
 def combed(s,part,n,off,length,r,tip,turn_in,flare,wave,waves,back,first,crown,mess,front,flip,layers,skip,body_,curly=0.):
  # Under the parting the hair begins a little lower, so that no skin shows between the two halves.
  for c in s.caps:
   if c['line'] is LINE:c['line']=(LINE[0],tuple(z-.016 if i<3 else z for i,z in enumerate(LINE[1])))
  sgn=1 if part>=0 else -1;A=way(part,float(np.arctan2(lineat(part)+.022-CORE[2],.185)));B=unit(V(crown[0]*sgn,crown[1],.30));wob=s.r.uniform(0,6,4)
  def column(q,u,layer):
   lam=first+(pi-first)*u**.92;S0=slerp(A,B,[np.clip(u*1.15,0,1)])[0];z=lineat(lam);L=length(q*lam) if callable(length) else length
   if L<z+.02 and z<-.012:z=-.012
   lat=np.arctan2(z+.010-CORE[2],.185);E=way(q*lam,lat);lift=off*(1+.55*layer)*(.30+.70*step(.0,.09,u));D=slerp(S0,E,np.array([.0,.10,.30,.55,.80,1.]));lo,la=lonlat(CORE+D);hug=step(.30,.0,u)
   if hug>0:la=la+(np.arctan2(np.array([lineat(x) for x in lo])+.018+u*.26-CORE[2],.185)-la)*hug*np.array([1,1,1,1,1,0.]);D=way(lo,la)
   P=scalp(D,lift*np.array([.25,.95,1.30,1.22,1.08,.95]))
   if front is not None and u<.16:L=front
   L=L+(.30 if L<-.25 else .16)*(-L if L<0 else 0)*layer+mess*.06*np.sin(u*9+wob[0]+q);e=P[-1];rad=unit(e*V(1,1,0));tan=V(-rad[1],rad[0],0)*q;fall=max(0,e[2]-L);m=max(3,int(fall/.045)) if fall>.02 else 0;pts=[p for p in P];ph=wob[1]+u*2.6+q*.4
   for k in range(1,m+1):
    t=k/m;zz=e[2]-fall*t;w=np.sin(t*waves*2*pi+ph)*wave*min(1,t*3);c=e+rad*(flare*t+w*.75+.012*t-turn_in*step(.55,1,t)*(1 if back is None else back)*(1-.75*step(1.7,2.5,lam))+flip*step(.7,1,t))+tan*(w*.55*np.cos(u*2));pts.append(V(c[0],c[1],zz))
   A_=np.array(pts);out=np.interp(A_[:,2],*CLEAR,left=0,right=0);near=step(.03,-.03,A_[:,1]);A_[:,0]+=q*np.maximum(0,out-q*A_[:,0])*near;return A_
  for layer in range(layers):
   for q in(-1,1):
    U=np.linspace(0,1,46)**1.35;run=[u for u in U if not(skip and skip(q*(first+(pi-first)*u**.92)))]
    if len(run)<6:continue
    long_=[length(q*(first+(pi-first)*u**.92)) if callable(length) else length for u in run];hangs=min(long_)<-.10;sharp=1-min(1,tip/.8);hem=(.010+.050*sharp+.03*mess) if hangs else (.006+.026*sharp)
    s.sheet([column(q,u,layer) for u in run],run,folds=max(4,int(n*.42)),depth=r*body_*.36,thick=r*body_*.62,hem=hem,root=.35,tone=layer*.4,rows=(30 if curly else 22) if hangs else 13,curly=curly)
    # A few locks have come loose and lie on top.
    for i in range(0 if tip>=.72 else 2 if not hangs else 4):
     u=float(np.clip((i+.35+.5*s.r.random())/(2 if not hangs else 4),.02,.97))
     if u<max(run[0],.17) or u>run[-1]:continue
     C=column(q,u,layer);o=unit(np.where(C[:,2:]>-.02,C-CORE,C*V(1,1,0)));k=np.linspace(0,1,len(C))[:,None];C=C+o*(r*.62*np.minimum(1,k*4)+.004*k);C[-1]+=unit(C[-1]-C[-2])*(.012+.03*sharp)*(1 if hangs else .3);th=r*body_*.78;s.lock(C,[th*.3,th*.8,th*1.0,th*1.05,th*.95,th*.7,th*.12],.34,tone=.2)
  return s
 def swept(s,wide=.72,up=.07,over=.10,back=.62,folds=7,r=.024,off=.016,hem=.03,side=0.,roll=.5,start=None):
  """From the hairline up, over and back: a quiff, a pompadour or hair combed back. up: how high it stands, over: how far
  forward it leans before it turns, back: how far it reaches towards the crown (0..1)."""
  U=np.linspace(0,1,44);cols=[];outs=[];T=unit(V(.0,.26,.97))
  for u in U:
   x=u*2-1;lon=x*wide;z=lineat(lon) if start is None else start;E=way(lon,np.arctan2(z+.004-CORE[2],.186));F=slerp(E,unit(T+V(x*.55+side*.4,0,0)*.9),np.linspace(0,1,9)*back);P=scalp(F,off*np.array([.0,.9,1.15,1.2,1.15,1.05,1,.8,.35]));k=np.linspace(0,1,9);h=up*(1-abs(x)**2.6);b=np.sin(np.minimum(1,k*1.12)*pi)**.75;P=P+V(0,0,1)*(h*b)[:,None]+V(0,-1,0)*(over*(1-x*x)*np.sin(np.minimum(1,k*2.6)*pi)*.5)[:,None]+V(1,0,0)*(side*b*.35)[:,None];cols.append(P)
  s.sheet(cols,U,folds=folds,depth=r*.40,thick=r*.62,hem=hem,back=True,rows=17,clear=False,early=.10,root=.0,grade=1.25);return s
 def bangs(s,style='straight',n=9,z=.094,r=.020,off=.020,sweep=0.,wide=.66,tip=.45,flat=.42,start=1.10):
  """Hair over the forehead."""
  # They end in a few broad points, not in a row of teeth: every third lock is longest and its neighbours lean towards it.
  if style in('straight','side','swoop'):n=max(6,int(n*.85));r=r*1.22;tip=max(tip,.62)
  else:r=r*1.15;tip=max(tip,.24)
  for i in range(n):
   u=(i+.5)/n*2-1;j=lambda k:(s.r.random()-.5)*k;g=(i%3)-1;toe=(.0075 if style=='straight' else .013)*(1-abs(g))
   if style=='straight':A=way(u*.75,start);lon=u*wide-g*.30*wide/n;zz=z+abs(u)**3*-.012+j(.003)-toe
   elif style=='side':A=way(-.50*np.sign(sweep)-.10*u,start+.12);lon=np.sign(sweep)*(-.42+1.30*(u+1)/2-g*.035);zz=z+.040*(1-(u+1)/2)**1.4-.055*((u+1)/2)**2+j(.003)-toe
   elif style=='curtain':A=way(.05*np.sign(u),start+.10);lon=np.sign(u)*(.16+.80*abs(u));zz=z+.038-.115*abs(u)**1.7+j(.004)
   elif style=='wispy':A=way(u*.6,start);lon=u*wide-g*.32*wide/n;zz=z+j(.006)-toe*1.2
   elif style=='swoop':A=way(np.sign(sweep)*-.70+.1*u,start-.02);lon=np.sign(sweep)*(-.55+1.50*(u+1)/2);zz=.128-.030*((u+1)/2)+j(.003)-toe*.5
   lat=np.arctan2(zz-CORE[2],.200);D=slerp(A,way(lon,lat),np.linspace(0,1,7));P=scalp(D,off*np.array([.4,1.0,1.30,1.32,1.2,1.0,.70]));s.lock(P,[r*.6,r*1.02,r*1.14,r*1.12,r*1.06,r*.94,r*tip],flat,clear=False,soft=.007)
  return s
 def clumps(s,n,length,lift,r,flow,above,off,grow,mess,line,rise):
  """Tousled hair is one skin too: it is drawn out into a few thick locks that lean over each other, and between them it
  stays down on the head. So no lock ever begins anywhere: they all grow out of the hair beside them."""
  NL,NT=136,30;lon=np.linspace(-pi,pi,NL+1)[:-1];low_=(above if above is not None else .035)-.012;ring=(tuple(np.linspace(0,pi,40)),tuple(np.maximum(lineat(np.linspace(0,pi,40),line)+.004,low_+.030*np.cos(np.linspace(0,pi,40)*2.))));line=ring;z0=lineat(lon,line)+.002;lat=np.arctan2(z0-CORE[2],.185)
  for _ in range(6):lat=lat+(z0-scalp(way(lon,lat))[:,2])/.19*.8
  t=np.linspace(0,1,NT);A,B=np.meshgrid(lon,t);la=lat[None]+(pi/2-lat)[None]*B;D=way(A.ravel(),la.ravel());B_=scalp(D);lon_=A.ravel();rim=np.clip((B_[:,2]-lineat(lon_,line))/.030,0,1)
  g=(1+5**.5)/2;C=[]
  for i in range(n):
   z=1-1.42*(i+.5)/n;a=2*pi*i/g+(s.r.random()-.5)*.5;d=V(np.sin(a)*np.sqrt(max(0,1-z*z)),-np.cos(a)*np.sqrt(max(0,1-z*z)),z);c=scalp(d)[0];lo=float(lonlat(c)[0])
   if c[2]<float(lineat(lo,line))+.026:continue
   up=step(.08,.19,c[2]);f=flow(c,lo,up) if callable(flow) else {'down':V(c[0]*1.2,-.02-(.5 if c[1]<.05 else -.7)*up,-1.0),'forward':V(c[0]*.6,-1.,-.35-.8*(1-up)),'back':V(c[0]*.4,1.,.12-.95*(1-up)),'side':V(-1.,-.25,.0-.6*(1-up)),'up':V(c[0]*1.1,c[1]*.9,1.3)}[flow]
   N=unit(c-CORE);f=unit(unit(f)+(s.r.random(3)-.5)*mess);T=unit(f-N*(f@N));stand=max(0.,f@N);out=1. if above is None else .22+.78*step(above-.045,above+.030,c[2]);k=(grow(c,lo,up) if grow else 1.)*(.82+.36*s.r.random());L=length*k*(.35+.65*out);h=lift*(rise(c,lo,up) if rise else 1.)*out*(.8+.4*s.r.random())
   e=c+T*L*(1-.55*stand);de=unit(e-CORE);tip=scalp(de)[0]+de*(off+h*(1+.9*stand)+.004);mid=c+T*L*.30+N*(off+h*1.15+r*.75);C.append((c-T*r*.60,T,np.cross(N,T),mid,tip,L))
  c=np.array([q[0] for q in C]);T=np.array([q[1] for q in C]);X=np.array([q[2] for q in C]);M_=np.array([q[3] for q in C]);E=np.array([q[4] for q in C]);d=B_[:,None]-c[None];along=(d*T[None]).sum(-1);across=(d*X[None]).sum(-1);R2=np.maximum(0,(d*d).sum(-1)-along**2-across**2);dist=np.sqrt((along/2.0)**2+across**2+R2)
  o=np.argsort(dist,1)[:,:2];d1=np.take_along_axis(dist,o[:,:1],1)[:,0];d2=np.take_along_axis(dist,o[:,1:2],1)[:,0];own=o[:,0];w=(d2-d1)/(d2+d1+1e-9)
  # The vertex nearest to the middle of a lock becomes its point.
  for j in range(len(C)):
   m=np.nonzero(own==j)[0]
   if len(m):w[m]=np.clip(w[m]/max(w[m].max(),1e-3),0,1)
  peak=w>=1.;W2=w.reshape(NT,NL)
  for _ in range(2):Z=np.pad(W2,((1,1),(0,0)),mode='edge');W2=W2*.5+(Z[:-2]+Z[2:]+np.roll(W2,1,1)+np.roll(W2,-1,1))*.125
  w=np.minimum(W2.ravel()*1.02,.97)
  for j in range(len(C)):
   m=np.nonzero(own==j)[0];q=m[peak[m]]
   if len(q)and len(m)>len(q):w[q]=min(1.,np.sort(w[m[~peak[m]]])[-3:].mean()*1.10)
  w=1-(1-np.clip(w,0,1))**1.45;rise_=step(0,1,rim)
  s_=np.clip(w,0,1)*rise_;base=B_+D*(off*(.25+.75*np.sqrt(rim)))[:,None];c0=c+unit(c-CORE)*off;ax=c0[own]*((1-s_)**2)[:,None]+M_[own]*(2*s_*(1-s_))[:,None]+E[own]*(s_**2)[:,None]
  # A lock keeps its breadth most of the way and comes to its point at the end.
  P=ax+(base-c0[own])*(1-s_**1.7)[:,None];P=np.where((rim<=0)[:,None],B_+D*.001,P)
  i=np.arange(NL);F=[]
  for k in range(NT-1):q=k*NL;v=q+NL;F+=[np.stack([q+i,q+(i+1)%NL,v+(i+1)%NL],1),np.stack([q+i,v+(i+1)%NL,v+i],1)]
  F=np.concatenate(F);F=F[norm(np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]))>1e-9];N=soft_normals(P,F);seed=np.array([s.r.random() for _ in C])[own]
  s.sheets.append(dict(least=.52,P=P,T=F,N=N,out=N,uv=np.stack([np.abs(np.take_along_axis(across,o[:,:1],1)[:,0])/.030,np.clip(.12+.88*s_,0,1)],1),kind=np.zeros(len(P)),seed=np.full(len(P),.5),tone=seed*.45*np.clip(s_*1.6,0,1),dim=np.where(rim>.2,.50+.50*np.clip(w/.30,0,1)**.8,1.)));return s
 def tufts(s,n=120,length=.09,lift=.024,r=.017,flow='down',top=None,tip=.15,above=None,flat=.50,off=.015,grow=None,kind=STRAND,mess=.35,line=LINE,rise=None):
  """Short overlapping locks all over the scalp. flow: which way they are combed. They are broad, begin inside the hair
  that is there and only come out of it with their points, like tiles on a roof."""
  g=(1+5**.5)/2;calm=lift<=.032
  if kind==STRAND and lift<=.024:n=0
  if kind==STRAND and lift>.024:
   # The sides and the nape are combed; only what is on top stands about.
   if above is None or above<.10:s.tufts(0,length,.012,r,flow,above=above)
   for c in s.caps:off=max(off,c['off']+c['rise']+.002)
   return s.clumps(int(np.clip(n*.30,24,46)),length*(1.35 if calm else 1.1),lift*(.40 if calm else .66),r,flow,above if above is not None else .035,off,grow,mess,line,rise)
  if kind==ROPE:r*=.62;length*=1.15
  tiled=calm and kind==STRAND;wild=not calm and kind==STRAND
  if tiled or wild:
   for c in s.caps:off=max(off,c['off']+c['rise']+.002)
   m=76;C0=unit(V(.02,.13,.30));lons=[-pi+2*pi*(i+.5)/m for i in range(m)];end=lambda l:max(float(lineat(l,line)),above if above is not None else -9)
   def column(l):
    z=end(l);E=way(l,np.arctan2(z+.006-CORE[2],.186));k=np.linspace(0,1,9);D=slerp(C0,E,k);P=scalp(D,off*(.55+.55*np.sin(np.minimum(1,k*1.15)*pi*.55))*(1-.80*step(.78,1.,k)));return P
   U=(np.array(lons)-lons[0])/(2*pi);s.sheet([column(l) for l in lons],U,folds=max(11,int(26-r*420)),depth=r*.34,thick=r*.52,wrap=True,rows=15,clear=False,hem=.010+.010*(tip<.3)+.008*wild,early=.55)
   above=max(above if above is not None else -9,.060 if tiled else .035);n=int(n*.72) if wild else int(n*.50) if grow is None and lift>.016 else 0
  n=int(n*(.80 if calm else .78));r=r*(1.42 if calm else 1.40);mess=mess*(.55 if calm else .70);length=length*(1.55 if calm else 1.12)
  for i in range(n):
   z=1-1.52*(i+.5)/n;a=2*pi*i/g+(s.r.random()-.5)*.35;D=V(np.sin(a)*np.sqrt(max(0,1-z*z)),-np.cos(a)*np.sqrt(max(0,1-z*z)),z);p=scalp(D)[0];lon,lat=lonlat(p);lon=float(lon);b=float(lineat(lon,line))
   if p[2]<b+.004 or (above is not None and p[2]<above) or tiled and p[1]>.07:continue
   up=step(.08,.19,p[2]);f=flow(p,lon,up) if callable(flow) else {'down':V(p[0]*1.2,-.02-(.5 if p[1]<.05 else -.7)*up,-1.0),'forward':V(p[0]*.6,-1.,-.35-.8*(1-up)),'back':V(p[0]*.4,1.,.12-.95*(1-up)),'side':V(-1.,-.25,.0-.6*(1-up)),'up':V(p[0]*1.1,p[1]*.9,1.3)}[flow]
   j=(s.r.random(3)-.5)*mess;N=unit(p-CORE);f=unit(f+j);t=unit(f-N*(f@N));k=grow(p,lon,up) if grow else 1.;L=length*k*(.85+.3*s.r.random());li=lift*(rise(p,lon,up) if rise else 1.);Q=[p-t*L*.18+N*off*.10]
   for u in(.20,.42,.64,.84,1.):
    c=p+t*L*u;d=unit(c-CORE);q=scalp(d)[0];h=off*1.0+r*(-.12+.98*u)+li*.12*u if tiled else off*(.30+.62*u)+(li*.42*u if calm else li*np.sin(min(1,u*1.05)*pi*.5)*(.55+.45*u));Q.append(q+d*h)
   th=r*(.90+.3*s.r.random())*(.80+.20*min(1.6,k));s.lock(Q,[th*.55,th*.95,th*1.12,th*1.02,th*.62,th*.05] if calm else [th*1.0,th*1.05,th*1.05,th*1.0,th*.92,th*.62] if kind==ROPE else [th*1.30,th*1.42,th*1.22,th*.90,th*.50,th*.05],flat*(.60 if calm else .85),kind,n=12,clear=False,tone=s.r.random()*.4,soft=.0045)
  return s
 def gather(s,tie,n=22,off=.016,r=.024,only_=None,line=LINE,flat=.36,k=1.,front=0.,top=True):
  """All hair drawn to one place."""
  tie=np.asarray(tie,float);T=unit(tie-CORE);m=72;lons=[-pi+2*pi*(i+.5)/m for i in range(m)];keep=[l for l in lons if not only_ or only_(l)];wrap=len(keep)==m
  def column(lon):
   z=lineat(lon,line);E=way(lon,np.arctan2(z+.003-CORE[2],.186));t=np.linspace(0,1,8);D=slerp(E,T,t);P=scalp(D,off*np.array([.0,.95,1.10,1.10,1.05,1.,1.,1.])+front*np.sin(t*pi)*max(0,np.cos(lon)));P[-1]=P[-1]*.35+tie*.65;return P
  # The gap may lie at the back, where the numbers run over from half a turn to minus half a turn.
  if not wrap:g=int(np.argmax(np.diff(keep+[keep[0]+2*pi])));keep=keep[g+1:]+[l+2*pi for l in keep[:g+1]]
  for c in s.caps:c['off']=min(c['off'],.0055);c['side']=None if c['side'] is None else min(c['side'],.004)
  U=(np.array(keep)-keep[0])/(keep[-1]-keep[0]);s.sheet([column((l+pi)%(2*pi)-pi) for l in keep],U,folds=max(5,int(n*.55*len(keep)/m+.5)),depth=r*.30,thick=r*.42,wrap=wrap,rows=14,clear=False,back=True,early=.45,root=.0,grade=1.45);return s
  for i in range(n):
   lon=-pi+2*pi*(i+.5)/n;z=lineat(lon,line)
   if only_ and not only_(lon):continue
   E=way(lon,np.arctan2(z+.034-CORE[2],.20)+.06*step(1.2,.6,abs(lon)));a=np.arccos(np.clip(E@T,-1,1));t=np.linspace(0,1,7);D=slerp(E,T,t);P=scalp(D,off*np.array([-1.1,.45,1.0,1.1,1.05,1.,1.])+front*np.sin(t*pi)*max(0,np.cos(lon)));P[-1]=P[-1]*.35+tie*.65;w=r*min(1.25,.55+a*.5);s.lock(P,[w*1.25,w*1.30,w*1.18,w,w*.8,w*.62,w*.5],flat,clear=False,soft=.010)
  return s
 # ---------------------------------------------------------------- what is tied, plaited and rolled
 def tie(s,c,r,axis,thick=.0085):
  ax=unit(np.asarray(axis,float));x=unit(np.cross(ax,V(.3,1,.2)));y=np.cross(ax,x);a=np.linspace(0,2*pi,17)[:,None];P=np.asarray(c)+(np.cos(a)*x+np.sin(a)*y)*r;s.lock(P,[thick,thick],1.,TIE,n=17,clear=False,out=unit(P-c));return s
 def tail(s,c,way_,length=.42,r=.055,n=11,wave=.0,waves=1.6,spread=1.,tip=.30,drop=1.,curl=0.,seed=0,kind=STRAND,curly=0.):
  """A bundle that leaves the band, swells and falls."""
  c=np.asarray(c,float);d=unit(np.asarray(way_,float));x=unit(np.cross(d,V(0,0,1)) if abs(d[2])<.95 else V(1,0,0));y=np.cross(x,d);m=30;f=s.r.uniform(0,6);T_=np.linspace(0,1,11);cols=[];outs=[]
  mid=[c+d*np.sin(min(1,t*2.1)*pi*.5)*length*.24+V(0,0,-1)*length*max(0,t-.10)**1.25*.92*drop+d*(1-drop)*length*t*.75+(x+y*.4)*np.sin(t*waves*2*pi+f)*wave*min(1,t*3) for t in T_];mid=np.array(mid);g=unit(np.gradient(mid,axis=0))
  for i in range(m):
   a=2*pi*(i+.5)/m;pts=[];o_=[]
   for k,t in enumerate(T_):
    # The ring turns with the bundle, so that it is as thick where it falls as where it leaves.
    X=unit(x-g[k]*(x@g[k]));Y=np.cross(g[k],X);o=np.cos(a)*X-np.sin(a)*Y;sw=.30+.62*np.sin(min(1,t*1.9)*pi*.5)-.50*max(0,t-.42)**1.3*1.7;cu=curl*V(np.cos(t*9+a),np.sin(t*9+a),0)*t;pts.append(mid[k]+o*r*max(.10,sw)*spread+cu);o_.append(o)
   cols.append(np.array(pts));outs.append(np.array(o_))
  s.sheet(cols,(np.arange(m)+.0)/m,folds=max(5,int(n*.6)),depth=r*.17,thick=r*.20,hem=length*(.05+.13*(1-min(1,tip/.8))),wrap=True,rows=26 if curly else 18,out=outs,early=.30,root=.8,curly=curly)
  return s
 def bun(s,c,r,n=9,axis=(0,.4,1),flat=.92,messy=0.):
  """A rolled knot: arcs wound round a ball."""
  c=np.asarray(c,float);ax=unit(np.asarray(axis,float));x=unit(np.cross(ax,V(1,.2,.1)));y=np.cross(ax,x);s.balls.append((c,r*.80,STRAND))
  for i in range(n):
   a0=2*pi*i/n;t=np.linspace(-.12,1.05,8);th=t*pi*.60;a=a0+t*2.3+(s.r.random()-.5)*messy;P=c+(np.cos(th)[:,None]*ax*flat+np.sin(th)[:,None]*(np.cos(a)[:,None]*x+np.sin(a)[:,None]*y))*(r*.80*(1+(s.r.random()-.5)*messy*.5));w=r*.36;s.lock(P,[w*.4,w*.9,w*1.05,w,w*.55],.62,clear=False,out=unit(P-c))
  return s
 def braid(s,P,r=.030,end=.06,turns=None,tone=0.,tied=True,out=None):
  """Three strands laid over each other, seen as teeth from both sides."""
  L=norm(np.diff(curve(P,40),axis=0)).sum();n=turns or int(L/(r*.80));C=curve(P,n*4+1);low=C[:,2]<-.13
  for _ in range(2):
   if not low.any():break
   d=body(C[low])-(r*.9+.012);C[low]-=unit(grad(body,C[low],.004))*np.minimum(d,0)[:,None]*.9
  N=unit(C-CORE) if out is None else np.broadcast_to(np.asarray(out,float),C.shape);k=step(-.02,-.16,C[:,2])[:,None];N=unit(N*(1-k)+unit(C*V(1,1,0)+V(0,.012,0))*k)
  for i in range(n):
   m=i*4+2;d=unit(C[min(m+2,len(C)-1)]-C[max(0,m-2)]);nn=unit(N[m]-d*(N[m]@d));x=np.cross(d,nn);q=1 if i%2 else -1;c=C[m];g=1-.42*(i/n)**1.6
   for face in(1,-1):s.lock([c+x*q*r*.98*g-d*r*1.05*g+nn*face*r*.10,c+x*q*r*.74*g-d*r*.10*g+nn*face*r*.36*g,c+x*q*r*.16*g+d*r*.72*g+nn*face*r*.34*g,c-x*q*r*.30*g+d*r*1.25*g+nn*face*r*.10],[r*.30*g,r*.60*g,r*.56*g,r*.22*g],.80,n=6,clear=False,out=nn*face,tone=tone)
  e=C[-1];d=unit(C[-1]-C[-4]);s.lock(C,[r*.52,r*.52,r*.34],1.,ROPE,n=max(8,n),clear=False,tone=1.)
  if tied:s.tie(e,r*.42,d,.0075)
  if end:
   for a in np.linspace(0,2*pi,5)[:-1]:o=V(cos(a),sin(a),0)*r*.30;s.lock([e,e+o+d*end*.5,e+o*.5+d*end],[r*.32,r*.44,r*.10],.8,n=6,clear=False)
  return s
 def balls_(s,n=120,r=.032,shell=.030,above=None,line=LINE,mess=.30,grow=None,low=-1.52,kind=COIL):
  """Curls: small round clusters close together."""
  g=(1+5**.5)/2
  for i in range(n):
   z=np.clip(1+low*(i+.5)/n+(s.r.random()-.5)*.12,-1,1);a=2*pi*i/g+(s.r.random()-.5)*3.2/np.sqrt(n);D=V(np.sin(a)*np.sqrt(max(0,1-z*z)),-np.cos(a)*np.sqrt(max(0,1-z*z)),z);p=scalp(D)[0];lon=float(lonlat(p)[0]);k=(grow(p,lon) if grow else 1.)*(.45+.55*step(.0,.075,p[2]-lineat(lon,line)) if shell>.05 else 1.)
   if p[2]<lineat(lon,line)-.004 or k<=0:continue
   c=p+unit(p-CORE)*shell*k*(1+(s.r.random()-.5)*mess);s.balls.append((c,r*(.86+.28*s.r.random())*min(1.25,.5+.5*k),kind))
  return s
 def ringlet(s,P,r=.022,thick=.0125,turns=5.,grow=.5,n=None):
  C=curve(P,40);d=unit(np.gradient(C,axis=0));x=unit(np.cross(d,V(.2,1,.1)));y=np.cross(d,x);t=np.linspace(0,1,40)[:,None];a=t*turns*2*pi+s.r.random()*6;R=r*(1-grow+grow*np.minimum(1,t*2.5))*(1-.25*t);Q=C+(np.cos(a)*x+np.sin(a)*y)*R;s.lock(Q,[thick*.6,thick,thick,thick*.9,thick*.35],.85,n=int(turns*9),out=unit(Q-C));return s
 def rope(s,P,r=.0125,kind=ROPE,tip=.6):s.lock(P,[r*.8,r,r,r,r*tip],1.,kind,soft=.002);return s
 # ---------------------------------------------------------------- clouds of curls: one soft surface
 def cloud(s,tris):
  crumb=6e-5 # Bits that hang in the air by themselves are left out.
  L=lattice();lo=np.array(L['lo']);hi=lo+(np.array(L['n'])-1)*S
  for l in s.locks:r=l['R'].max()+.03;lo=np.minimum(lo,l['P'].min(0)-r);hi=np.maximum(hi,l['P'].max(0)+r)
  for f,c,r,k in s.solids:lo=np.minimum(lo,np.asarray(c)-r-.03);hi=np.maximum(hi,np.asarray(c)+r+.03)
  for c,r,k in s.balls:lo=np.minimum(lo,c-r-.03);hi=np.maximum(hi,c+r+.03)
  lo=np.floor(lo/S)*S;n=np.ceil((hi-lo)/S).astype(int)+1;D=np.full(n,.05,np.float32);i0=np.round((L['lo']-lo)/S).astype(int);B=tuple(slice(i0[k],i0[k]+L['n'][k]) for k in range(3));G=L['G'];sk=L['d'];full=np.full(n,.3,np.float32);full[B]=sk;lon,lat=lonlat(G)
  for c in s.caps:
   z=G[...,2];off=np.full(z.shape,c['off'])
   if c['side'] is not None:off=c['side']+(c['off']-c['side'])*step(*(c['fade'] or (.06,.13)),z)
   off=off+c['rise']*step(.10,.21,z)
   if c['off']>.03:off=off*(.30+.70*step(.0,.085,z-lineat(lon,c['line'])))
   if c['ridge']:off=off*(1+c['ridge']*np.cos(lon*c['rows']))
   d=smax(sk-off,(lineat(lon,c['line'])-z)*.85,.010)
   if c['kind']==COIL and c['off']>.03:
    # Tight curls stand out all over it, right to the edge.
    near=np.abs(d)<.035;Q=G[near].astype(float);k=np.sin(Q[:,0]*92+3*np.sin(Q[:,2]*31))*np.sin(Q[:,1]*88+3*np.sin(Q[:,0]*29))*np.sin(Q[:,2]*95+3*np.sin(Q[:,1]*33));d=d.copy();d[near]-=.0105*np.tanh(k*2.4)
   if c['upto'] is not None:d=smax(d+c['off']*1.2*step(c['upto']-.075,c['upto'],z),(z-c['upto'])*.9,.012)
   D[B]=smin(D[B],d,.004)
  at=lambda c:[lo[k]+np.arange(n[k])*S for k in range(3)][c]
  def into(P,R,f,soft):
   m=np.max(R)+.022;a=np.maximum(0,np.floor((P.min(0)-m-lo)/S).astype(int));b=np.minimum(n,np.ceil((P.max(0)+m-lo)/S).astype(int)+1);sl=tuple(slice(a[k],b[k]) for k in range(3));Q=np.stack(np.meshgrid(*[lo[k]+np.arange(a[k],b[k])*S for k in range(3)],indexing='ij'),-1);D[sl]=smin(D[sl],f(Q.reshape(-1,3)).reshape(Q.shape[:3]),soft)
  def cells(p,m):a=np.maximum(0,np.floor((p.min(0)-m-lo)/S).astype(int));b=np.minimum(n,np.ceil((p.max(0)+m-lo)/S).astype(int)+1);return a,b
  axes=[(lo[k]+np.arange(n[k])*S).astype(np.float32) for k in range(3)]
  for l in s.locks:
   # Each stretch of a lock only looks at the cells around itself.
   a0,b0=cells(l['P'],l['R'].max()+.014);box=np.full(b0-a0,.05,np.float32)
   for i in range(len(l['P'])-1):
    a,b=cells(l['P'][i:i+2],l['R'][i:i+2].max()+.014);Q=np.stack(np.meshgrid(*[axes[k][a[k]:b[k]] for k in range(3)],indexing='ij'),-1).reshape(-1,3);sl=tuple(slice(a[k]-a0[k],b[k]-a0[k]) for k in range(3));box[sl]=np.minimum(box[sl],stretch(l,i,Q)[0].reshape(b-a))
   sl=tuple(slice(a0[k],b0[k]) for k in range(3));D[sl]=smin(D[sl],box,l['soft'])
  for f,c,r,k in s.solids:c=np.asarray(c,float);into(np.stack([c-r,c+r]),V(0),f,.012)
  for c,r,k in s.balls:into(c[None],r,lambda q:norm(q-c)-r,.007)
  tri=lambda A,p:sample(A,(p-lo)/S)
  # Where many locks cross there can be holes finer than the net. Then it cannot be made simpler evenly, so they are closed.
  for turn_ in range(5):
   P,F=skinned(D,lo,S);g=np.stack(np.gradient(D,S),-1);normal=lambda p:unit(np.stack([tri(g[...,k],p) for k in range(3)],1))
   # What lies inside the head is never seen.
   deep=tri(full,P);F=F[~(deep[F]<-.010).all(1)];F=whole(P,F,crumb);use=np.unique(F);re=np.full(len(P),-1);re[use]=np.arange(len(use));P,T=thin(P[use],re[F],tris);N=normal(P)
   ar=np.sort(norm(np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]])))[::-1]
   if len(T)<tris*1.03 and ar[:len(ar)//50].sum()<.28*ar.sum():break
   for k in range(3):q=np.moveaxis(D,k,0).copy();q[1:-1]=q[:-2]*.25+q[1:-1]*.5+q[2:]*.25;D=np.moveaxis(q,0,k)
   D=D-.0006
  for _ in range(2):P=P-N*np.clip(tri(D,P),-S,S)[:,None]
  N=normal(P);A=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]])
  if ((A*N[T].mean(1)).sum(1)<0).mean()>.5:T=T[:,::-1]
  T=T[norm(A)>1e-10]
  # Which lock is this, how far along it, and how far across.
  best=np.full(len(P),9.);lon,lat=lonlat(P);uv=np.stack([lon*2.6,np.clip((.22-P[:,2])/.45,0,.45)],1);kind=np.full(len(P),float(s.caps[0]['kind'] if s.caps else 0));seed=np.full(len(P),.5);tone=np.zeros(len(P))
  if s.caps:
   cl=np.maximum(lineat(lon)-P[:,2],0);tone=np.clip(1-(tri(full,P)-.0025)/.0065,0,1);best=np.maximum(np.abs(tri(full,P)-s.caps[0]['off']),0)+.004+cl*.2
  for c,r,k in s.balls:
   q=P-c;d=np.abs(norm(q)-r);hit=d<best;best=np.where(hit,d,best);uv[hit]=np.stack([np.arctan2(q[hit,0],q[hit,2]+q[hit,1]*.5)*1.2+norm(q[hit][:,:2])/r*2,np.clip((.22-P[hit,2])/.6,0,1)],1);kind[hit]=k;seed[hit]=hash(tuple(np.round(c,3)))%97/97
  for l in s.locks:
   m=l['R'].max()+.01;near=((P>l['P'].min(0)-m)&(P<l['P'].max(0)+m)).all(1);ix=np.nonzero(near)[0]
   if not len(ix):continue
   d,u,v=lockat(l,P[ix]);d=np.abs(d);hit=d<best[ix];j=ix[hit];best[j]=d[hit];uv[j]=np.stack([u[hit],v[hit]],1);kind[j]=l['kind'];seed[j]=l['seed'];tone[j]=l['tone']
  return dict(P=P,T=T,N=N,uv=uv,kind=kind,seed=seed,tone=tone)
 # ---------------------------------------------------------------- every lock is a blade of its own
 def shell(s,c):
  """The close layer: a skin of its own over the scalp, thin at the hairline and as thick as it should be further in."""
  n,m=(64,15) if c['kind']!=COIL else (72,20);lon=np.linspace(-pi,pi,n+1)[:-1];z=lineat(lon,c['line']);lat=np.arctan2(z-CORE[2],.185)
  for _ in range(6):lat=lat+(z-scalp(way(lon,lat))[:,2])/.19*.8
  high=np.full(n,pi/2)
  if c['upto'] is not None:
   high=np.arctan2(np.maximum(c['upto'],z+.002)-CORE[2],.185)
   for _ in range(6):high=high+(np.maximum(c['upto'],z+.002)-scalp(way(lon,high))[:,2])/.19*.8
  t=np.linspace(0,1,m)**1.25;L,A=np.meshgrid(lon,t);B=lat[None]+(high-lat)[None]*A;D=way(L.ravel(),B.ravel());sk=scalp(D);zz=sk[:,2];off=np.full(len(sk),float(c['off']))
  if c['side'] is not None:off=c['side']+(c['off']-c['side'])*step(*(c['fade'] or (.06,.13)),zz)
  off=off+c['rise']*step(.10,.21,zz);keep=np.ones(len(sk),bool)
  if c['upto'] is not None:off=off*step(c['upto']+.001,c['upto']-.045,zz)-.001*(zz>c['upto']-.004)
  edge=step(-.02,1.,np.clip((zz-lineat(L.ravel(),c['line']))/max(.012,c['off']*1.3),0,1));off=off*(.02+.98*np.sqrt(np.clip(edge,0,1)))-.0012*(1-edge);P=sk+D*off[:,None];i=np.arange(n);F=[]
  for k in range(m-1):q=k*n;r=q+n;F+=[np.stack([q+i,q+(i+1)%n,r+(i+1)%n],1),np.stack([q+i,r+(i+1)%n,r+i],1)]
  F=np.concatenate(F);F=F[keep[F].all(1)];F=F[norm(np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]))>1e-9];N=soft_normals(P,F);N=unit(N*np.sign((N*D).sum(1))[:,None]*.7+D*.3);th=np.clip(1-(off-.0025)/.0065,0,1)
  return dict(P=P,T=F,N=N,uv=np.stack([L.ravel()*7.,np.clip((.22-P[:,2])/.45,0,.45)],1),kind=np.full(len(P),float(c['kind'])),seed=np.full(len(P),.5),tone=th)
 def blade(s,l):
  """One lock: full in the middle, thin at both edges and pointed at the end."""
  P,R,H0,Nn=l['P'],l['R'],l['flat'],l['N'];d=norm(np.diff(P,axis=0));far=np.concatenate([[0],np.cumsum(d)]);L=far[-1];w=unit(np.diff(P,axis=0));bend=np.arccos(np.clip((w[1:]*w[:-1]).sum(1),-1,1)).sum();big=R.max();round_=H0>.70 or l['kind'] in(ROPE,TIE);loop=norm(P[0]-P[-1])<1e-6
  n=int(np.clip(max(L/(.075 if big>.02 else .055),bend/.34)+2,5,26 if l['kind']!=ROPE else 34));t=np.linspace(0,1,n)
  if not loop and not round_:t=np.sort(np.concatenate([t[:-1],[1-.45/n,1.]]))
  g=lambda A:np.stack([np.interp(t*L,far,A[:,k]) for k in range(3)],1);C=curve_at(P,far,t*L);r=np.interp(t*L,far,R);N=unit(g(Nn))
  if not loop and not round_:
   # Cut on a slant, so that a row of ends is never a row of teeth.
   end=step(1-min(.30,.055/max(L,.02)),1.,t);side=1 if l['seed']>.5 else -1;blunt=min(1,R[-1]/max(R.max(),1e-6)*1.2);r=r*(1-end**1.7*(1-.04))
  n=len(t);T=unit(np.gradient(C,axis=0)) if not loop else unit(np.roll(C[:-1],-1,0)-np.roll(C[:-1],1,0))[np.r_[0:n-1,0]];N=unit(N-T*(N*T).sum(1)[:,None]);X=np.cross(T,N)
  if not loop and not round_:C=C+X*(side*end*blunt*R.max()*.55)[:,None]
  if round_:
   k=8 if big>.010 else 6;a=np.linspace(0,2*pi,k+1)[:-1];u=np.cos(a);v=np.sin(a)*max(H0,.8);un=u;vn=np.sin(a);us=a/pi-1
  else:
   top=7 if big>.0185 else 5;a=np.linspace(pi,0,top);u=np.r_[np.cos(a),.5,-.5];v=np.r_[np.sin(a)**.85,-.30,-.30]*H0;v[0]=v[top-1]=0;un=np.r_[np.cos(a)*.80*H0/.5,.3,-.3];vn=np.r_[np.sin(a)*.9+.25,-1,-1];us=u;k=len(u)
  V_=(C[:,None]+X[:,None]*(u[None]*r[:,None])[...,None]+N[:,None]*(v[None]*r[:,None])[...,None]).reshape(-1,3);NN=unit(X[:,None]*un[None,:,None]+N[:,None]*vn[None,:,None]).reshape(-1,3);i=np.arange(k);F=[]
  for q in range(n-1):q0=q*k;q1=q0+k;j=(i+1)%k;F+=[np.stack([q0+i,q1+j,q0+j],1),np.stack([q0+i,q1+i,q1+j],1)]
  F=np.concatenate(F);A=np.cross(V_[F[:,1]]-V_[F[:,0]],V_[F[:,2]]-V_[F[:,0]])
  if ((A*NN[F].sum(1)).sum(1)>0).mean()<.5:F=F[:,::-1]
  F=F[norm(A)>1e-10];un_=np.tile(us,n)*(np.repeat(r,k)/.026 if not round_ else 1.);vv=np.repeat(t*L if l['kind']==ROPE else t,k);kd=float(l['kind']);return dict(P=V_,T=F,N=NN,uv=np.stack([un_,vv],1),kind=np.full(len(V_),kd),seed=np.full(len(V_),l['seed']),tone=np.full(len(V_),l['tone']),out=np.repeat(N,k,0))
 def knob(s,c,r,k):
  """A plain ball inside a knot."""
  a=np.linspace(0,2*pi,13)[:-1];b=np.linspace(-pi/2,pi/2,8);A,B=np.meshgrid(a,b);D=np.stack([np.cos(A)*np.cos(B),np.sin(A)*np.cos(B),np.sin(B)],-1).reshape(-1,3);i=np.arange(12);F=np.concatenate([np.concatenate([np.stack([q*12+i,q*12+(i+1)%12,q*12+12+(i+1)%12],1),np.stack([q*12+i,q*12+12+(i+1)%12,q*12+12+i],1)]) for q in range(7)]);P=c+D*r;F=F[norm(np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]))>1e-10]
  return dict(P=P,T=F,N=D,uv=np.stack([A.ravel()*2,B.ravel()/pi+.5],1),kind=np.full(len(P),float(k)),seed=np.full(len(P),.4),tone=np.zeros(len(P)))
 def build(s,name,tris=6200):
  parts=[];curly=[c for c in s.caps if c['kind']==COIL and c['off']>.03];cl=Mane();cl.caps=curly;cl.balls=[b for b in s.balls if b[2]==COIL];cl.solids=s.solids
  if curly or cl.balls or s.solids:
   # A thin close layer is enough under a cloud of curls.
   parts.append(cl.cloud(tris if not s.locks else max(3200,int(tris*.7))))
  soft_=sum(len(q['P']) for q in parts)
  parts+=[s.shell(c) for c in s.caps if not(c['kind']==COIL and c['off']>.03)]
  parts+=[s.fabric(h) for h in s.sheets]+[s.knob(c,r,k) for c,r,k in s.balls if k!=COIL]+[s.blade(l) for l in s.locks]
  n=0;T=[]
  for q in parts:T.append(q['T']+n);n+=len(q['P'])
  J=lambda k:np.concatenate([q[k] for q in parts]);P,T,N,uv,kind,seed,tone=J('P'),np.concatenate(T),J('N'),J('uv'),J('kind'),J('seed'),J('tone');out=np.concatenate([q.get('out',q['N']) for q in parts])
  N=unit(N*.55+out*.45*np.sign((N*out).sum(1)+1e-6)[:,None]);dim=np.concatenate([q.get('dim',np.ones(len(q['P']))) for q in parts]);ao=lit(P,T,N);hid=(ao<.012)&(np.arange(len(ao))>=soft_);ao=np.maximum(ao,np.concatenate([np.full(len(q['P']),q.get('least',0.)) for q in parts]))*dim;use=T[~hid[T].all(1)];ids=np.unique(use);re=np.full(len(P),-1);re[ids]=np.arange(len(ids));T=re[use];P,N,uv,kind,seed,tone,ao=[x[ids] for x in(P,N,uv,kind,seed,tone,ao)]
  W=np.zeros((len(P),len(JOINTS)));t=step(-.20,-.42,P[:,2])*.62;W[:,JOINTS.index('head')]=1-t;W[:,JOINTS.index('chest')]=t;col=np.stack([kind/8+.0001,ao,seed,np.clip(tone,0,1)],1);m=Mesh();m.add(HC+P*H,T,N,0,'none',ao,W,uv,np.stack([np.clip(P[:,0]*2+.5,0,1),np.clip((.22-P[:,2])/.9,0,1)],1),colour=col);over=[covered(P,T,V(q*.206,.012,-.004),V(q,0,0)) for q in(-1,1)];print('HAIR',name,len(T),flush=True);write(name,{name+('_over' if all(over) else ''):(m,None)});return all(over)
def curve_at(P,far,u):
 """The smooth line through the points, read at chosen distances."""
 x=np.interp(u,far,np.arange(len(P)));Q=np.concatenate([[2*P[0]-P[1]],P,[2*P[-1]-P[-2]]]);i=np.minimum(x.astype(int),len(P)-2);t=(x-i)[:,None];a,b,c,d=Q[i],Q[i+1],Q[i+2],Q[i+3];return .5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)
def soft_normals(P,T):
 A=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]);N=np.zeros_like(P)
 for k in range(3):np.add.at(N,T[:,k],A)
 return unit(N)
def tree(P,T):
 from mathutils.bvhtree import BVHTree
 return BVHTree.FromPolygons([tuple(p) for p in P.tolist()],[tuple(t) for t in T.tolist()],all_triangles=True)
_head=[]
def lit(P,T,N):
 """How open every point lies: some rays outwards, and how far they come before other hair or the head is in the way."""
 from mathutils import Vector
 if not _head:lon=np.linspace(-pi,pi,41);lat=np.linspace(-1.45,1.5,22);A,B=np.meshgrid(lon,lat);S_=scalp(way(A.ravel(),B.ravel()));i=np.arange(40);_head.append((S_,np.concatenate([np.concatenate([np.stack([q*41+i,q*41+i+1,q*41+42+i],1),np.stack([q*41+i,q*41+42+i,q*41+41+i],1)]) for q in range(21)])))
 S_,F=_head[0];b=tree(np.concatenate([P,S_]),np.concatenate([T,F+len(P)]));g=(1+5**.5)/2;k=11;D=[V(0,0,1)]+[V(np.cos(2*pi*i/g)*np.sqrt(1-z*z),np.sin(2*pi*i/g)*np.sqrt(1-z*z),z) for i,z in enumerate(np.linspace(.90,.22,k-1))];ao=np.zeros(len(P));far=.10
 x=unit(np.cross(N,np.where(np.abs(N[:,2:])<.9,V(0,0,1),V(1,0,0))));y=np.cross(N,x);w=0
 for d in D:
  W=x*d[0]+y*d[1]+N*d[2];o=P+N*.0022+W*.0008;e=.35+d[2];w+=e
  for i in range(len(P)):
   h=b.ray_cast(Vector(o[i].tolist()),Vector(W[i].tolist()),far)[3];ao[i]+=e*(1. if h is None else (h/far)**.8*.92)
 return np.clip((ao/w)*1.12,0,1)
def covered(P,T,p,d):
 from mathutils import Vector
 return tree(P,T).ray_cast(Vector(p.tolist()),Vector(d.tolist()),.12)[0] is not None
def stretch(l,i,Q):
 """How far it is to one stretch of a lock, which is flat towards the head."""
 P,R,N=l['P'],l['R'],l['N'];a=P[i];ab=P[i+1]-a;L2=max(ab@ab,1e-10);w=ab/np.sqrt(L2);n=N[i]+N[i+1];n=n-w*(n@w);n=n/max(np.sqrt(n@n),1e-9);d=(Q-a).astype(np.float32);t=np.clip(d@(ab/L2),0,1);c=d-t[:,None]*ab;r=R[i]+(R[i+1]-R[i])*t;h=r*l['flat'];dn=c@n;rr=np.maximum((c*c).sum(1)-dn*dn,0);A=1/(r*r);B=1/(h*h);k0=np.sqrt(rr*A+dn*dn*B);return k0*(k0-1)/np.maximum(np.sqrt(rr*A*A+dn*dn*B*B),1e-9),c,dn,np.cross(w,n),r,t
def lockat(l,Q):
 best=np.full(len(Q),9.);U=np.zeros(len(Q));Vv=np.zeros(len(Q));m=len(l['P'])-1;far=np.concatenate([[0],np.cumsum(norm(np.diff(l['P'],axis=0)))])
 for i in range(m):dd,c,dn,x,r,t=stretch(l,i,Q);hit=dd<best;U=np.where(hit,np.arctan2(c@x,dn+1e-9)*.32 if l['flat']>.7 else np.clip(c@x/r,-1.2,1.2),U);Vv=np.where(hit,(far[i]+t*(far[i+1]-far[i])) if l['kind']==ROPE else (i+t)/m,Vv);best=np.minimum(best,dd)
 return best,U,Vv
def sample(A,q):
 n=np.array(A.shape);q=np.clip(q,0,n-1.001);i=q.astype(int);t=q-i;r=0
 for a in(0,1):
  for b in(0,1):
   for c in(0,1):r=r+A[i[:,0]+a,i[:,1]+b,i[:,2]+c]*(t[:,0] if a else 1-t[:,0])*(t[:,1] if b else 1-t[:,1])*(t[:,2] if c else 1-t[:,2])
 return r
