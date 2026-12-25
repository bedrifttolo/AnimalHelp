"""Tops, dresses, jackets, trousers, skirts and socks. Each is the body made a little larger, cut where the cloth ends,
with bands, collars, pockets and buttons laid on the same surface. Colours and prints come later, in the game.
Layers: 0 the cloth, 1 its trimming, 2 metal and buttons, 3 what is inside, 4 a third colour."""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from form import *
from figure import torso,sleeve,trouser,neck_,nude,arms,legs
import shapes as SH
CLOTH,TRIM,METAL,INSIDE,THIRD=range(5)
class Piece:
 def __init__(s):s.parts=[];s.nets=[]
 def add(s,f,slot=CLOTH,tris=2400,res=.0105,kind=None,w=None,ao=1.,bounds=None):s.parts.append((f,slot,tris,res,kind,w,ao,bounds));return s
 def build(s,name,fold=''):
  # What hangs over the waist throws its own shade there, in the game.
  below=SH.S.get(name,{}).get('slot')=='low';m=Mesh();fs=[p[0] for p in s.parts];world=lambda q:np.minimum(np.minimum.reduce([f(q) for f in fs]+[np.full(len(q),9.)]),nude(q))
  for f,slot,tris,res,kind,w,ao,b in s.parts:
   P,T,N=solid(f,res,int(tris*(1.7 if tris<900 else 1.3)) if tris>=150 else tris,b);o=np.clip(1-(1-shade(P,N,world))*.95*ao,.05,1);o=calm(np.maximum(o,step(.50,.56,P[:,2])*.96) if below else o,P,T,2);m.add(P,T,N,slot,kind or topkind,.10+.90*o,w)
  for P,T,N,slot,ao,w in s.nets:m.add(P,T,N,slot,none,ao,w)
  write('c_'+name,{name:(m,None)})
# ------------------------------------------------------------------ help with places
def armd(P):return np.minimum(*[np.minimum(rod(P,ARM[n][0]+(ARM[n][1]-ARM[n][0])*.16,ARM[n][1],.05,.045),rod(P,ARM[n][1],ARM[n][2],.045,.04)) for n in 'RL'])
def _sleeve(P):
 """Negative where the cloth belongs to a sleeve."""
 return np.maximum(np.maximum(armd(P)-torso(P)-.004,np.clip(.140+(.95-P[:,2])*.19,.140,.24)-np.abs(P[:,0])),.60-P[:,2])
def topkind(P):return np.where(_sleeve(P)<0,1,0)
topkind.borders=(_sleeve,)
def lowkind(P):return np.where(P[:,2]<.560,2,0)
lowkind.borders=(lambda P:P[:,2]-.560,)
none=lambda P:np.full(len(P),0)
none.arm=lambda P:np.maximum(_sleeve(P),armd(P)-.055)
def plane(n,to):
 """The cut across a sleeve: positive beyond it."""
 a,e,f,q=ARM[n]
 if to<=1:w=unit(e-a);end=a+(e-a)*to
 else:w=unit(f-e);end=e+(f-e)*(to-1)
 return lambda P:(P-end)@w
def lplane(to):z=(.60-.265*to if to<=1 else .335-.26*(to-1));return lambda P:z-P[:,2]
def legz(to):return .60-.265*to if to<=1 else .335-.26*(to-1)
def on(f,x,z,side=-1):
 """The place on the cloth in front (or behind) at this height."""
 p=np.array([[x,side*.42,z]],float)
 for _ in range(60):p[0,1]-=side*float(f(p)[0])*.7
 return p[0],unit(grad(f,p,.004))[0]
def folds(P,a=.0045):
 """Cloth is never quite still: soft creases at the elbow, the waist and under the arm."""
 o=a*(noise(P*V(1,1,.42),17,3)-.5)
 for n in 'RL':
  A,e,f,q=ARM[n];w=unit(f-A);t=(P-e)@w;near=np.exp(-(t/.050)**2)*step(.10,.05,rod(P,A,f,.03,.03));o=o+near*a*.9*np.sin(t*150+3*np.sin((P[:,0]+P[:,1])*22))
 return o
def ring(S,cut,wide=.012,out=.0035,deep=.016):
 """A band on the cloth S along the edge where it is cut."""
 return lambda P:smax(np.abs(cut(P)+wide)-wide,smax(S(P)-out,-(S(P)+deep),.003),.0025)
# ------------------------------------------------------------------ the upper body
def bodice(o=.016,low=.60,flare=.006,arm=None,r=(.064,.056,.050),slack=0.,crease=.0045,shoulder=.0,bumps=None,puffs=None,wide=None):
 """Chest, sleeves and hem, still without a hole for the neck. bumps(P, on a sleeve): quilting. wide: the skirt of a long
 coat or the legs of a suit."""
 def trunk(P):
  d=both(torso(P,o),rod(P,V(0,.002,.86),V(0,.004,low-.04),.128+o+slack,.146+o+slack+flare,(1,.80,1)),k=.03);d=smin(d,np.minimum(*[rod(P,V(q*.045,.006,1.082),V(q*.155,.004,1.047),.040+o*.7,.050+o+shoulder) for q in(-1,1)]),.03)
  if wide:d=smin(np.where(P[:,2]>.50,d,d+(.50-P[:,2])*2) if low<.52 else d,wide(P),.03)
  return d+(bumps(P,False) if bumps else 0)
 def arms_(P):s=np.minimum(*[sleeve(P,n,*r,to=arm+.6 if arm<1 else min(2.35,arm+.35)) for n in 'RL']);s=smin(s,puffs(P),.02) if puffs else s;return s+(bumps(P,True) if bumps else 0)
 def f(P):
  d=trunk(P)
  if arm:d=smin(d,arms_(P),.026)
  return d+folds(P,crease)
 if arm:f.trunk=lambda P:trunk(P)+folds(P,crease)
 return f
HOLE=dict(crew=(V(0,-.010,1.128),V(.073,.070,.060)),wide=(V(0,-.012,1.128),V(.092,.080,.068)),scoop=(V(0,-.045,1.120),V(.082,.090,.098)),high=(V(0,-.002,1.165),V(.080,.078,.062)))
def hole(kind='crew'):
 if kind=='v':return lambda P:smin(ell(P,*HOLE['crew']),smax(smax(np.abs(P[:,0])-(P[:,2]-.985)*.52,P[:,1]+.0,.01),-(P[:,2]-.985),.005)*.9,.012)
 if kind=='wrap':return lambda P:smin(ell(P,*HOLE['crew']),smax(np.abs(P[:,0]+.006)-(P[:,2]-.955)*.50,P[:,1],.01)*.9,.012)
 if kind=='square':return lambda P:smin(ell(P,*HOLE['crew']),box(P,V(0,-.10,1.095),V(.078,.10,.062),.012),.01)
 if kind=='straps':return lambda P:np.minimum(smax(1.005+.10*np.abs(P[:,0])-P[:,2],0*P[:,0]-1,.01),9)
 if kind=='boat':return lambda P:ell(P,V(0,0,1.135),V(.118,.080,.055))
 return lambda P:ell(P,*HOLE[kind])
def armside(P,q):
 """On the arm's side of the gap between arm and body."""
 return (P[:,0]*q>np.clip(.150+(.95-P[:,2])*.17,.130,.22))&(armd(P)<.17)
def outer(P,n):
 """How far forward of the seam along the outside of a sleeve, and how far out from the bone."""
 a,e,f,q=ARM[n];best=np.full(len(P),9.);y=np.zeros(len(P));o=np.zeros(len(P))
 for s,t in((a,e),(e,f)):
  ab=t-s;w=unit(ab);k=np.clip((P-s)@w/norm(ab),-.3,1.3);R=P-s-k[:,None]*ab;d=norm(R);out=unit(np.cross(w,V(0,1,0)*q));hit=d<best;best=np.where(hit,d,best);y=np.where(hit,R[:,1],y);o=np.where(hit,R@out,o)
 return y,o
def cutout(S,low,arm=None,neck=None,armhole=None,wall=0,edge=.005):
 """The finished cloth, cut at the hem, the wrists, the neck and the armholes."""
 cuts=[plane(n,arm) for n in 'RL'] if arm else []
 def f(P):
  d=smax(S(P),low(P) if callable(low) else low-P[:,2],edge)
  ax=P[:,0]
  for c,q in zip(cuts,(-1,1)):
   d=smax(d,np.where(armside(P,q),c(P),-9),edge)
  if armhole is not None:d=smax(d,-armhole(P),edge)
  if neck is not None:d=smax(d,-neck(P),edge)
  return d
 return f
def armholes(r=.058,at=.158,tilt=.0):return lambda P:np.minimum(*[rod(P,V(q*(at-.010),.004,1.02),V(q*(at+.16),.004,1.02),r,r+.05,(1,.95,1.15)) for q in(-1,1)])
def cuffs(p,S,arm,wide=.020,slot=TRIM,out=.003,tris=260,**k):
 for n,q in(('R',-1),('L',1)):c=plane(n,arm);p.add(lambda P,c=c,q=q:np.where(armside(P,q),ring(S,c,wide,out)(P),.2),slot,tris,.0085,**k)
 return p
def hem(p,S,low,wide=.018,slot=TRIM,out=.0035,tris=420,**k):
 S=getattr(S,'trunk',S);return p.add(ring(S,lambda P:low-P[:,2],wide,out),slot,tris,.010,**k)
def neckband(p,S,h,wide=.010,slot=TRIM,out=.0035,tris=420,**k):return p.add(ring(S,lambda P:-h(P),wide,out),slot,tris,.0085,**k)
def buttons(p,S,zs,x=0.,r=.0085,slot=METAL,tris=60):
 for z in zs:c,n=on(S,x,z);p.add(lambda P,c=c,n=n:smax(ell(P,c,V(r,r,r)),np.abs((P-c)@n)-.0045,.002),slot,tris,.0042,kind=none,ao=.5)
 return p
def zipper(p,S,z0,z1,x=0.,slot=METAL):
 c,n=on(S,x,z1-.025);p.add(lambda P:smax(smax(np.abs(P[:,0]-x)-.0052,S(P)-.0035,.002),smax(np.abs(P[:,2]-(z0+z1)/2)-(z1-z0)/2,smax(P[:,1],-S(P)-.012,.002),.002),.002),slot,260,.0065,ao=.5);return p.add(lambda P:box(P,c+n*.006+V(0,0,-.008),V(.0045,.003,.012),.002),slot,60,.0042,kind=none,ao=.4)
def patch(p,S,x,z,wide,h,slot=TRIM,out=.0045,round_=.010,side=-1,tris=150,flap=False,**k):
 """A pocket sewn on."""
 d=lambda P:smax(smax(np.abs(P[:,0]-x)-wide,np.abs(P[:,2]-z)-h,round_),smax(smax(S(P)-out,-S(P)-.010,.002),side*-P[:,1],.002),.002);p.add(d,slot,tris,.0070,**k)
 if flap:p.add(lambda P:smax(smax(np.abs(P[:,0]-x)-wide-.003,np.abs(P[:,2]-z-h*.72)-h*.30,.006),smax(smax(S(P)-out-.0035,-S(P)-.010,.002),side*-P[:,1],.002),.002),slot,120,.0068,**k)
 return p
def collar(p,slot=TRIM,r=(.071,.112),z=(1.136,1.070),point=.55,gap=.008,thick=.0072,open_=.46,o=0.,tris=900):
 """A turned-down collar with two points."""
 def f(P):
  Q=P-V(0,.002,0);rr=np.hypot(Q[:,0],Q[:,1]*1.04);ph=np.abs(np.arctan2(Q[:,0],-Q[:,1]));e=1+point*np.exp(-(ph/.62)**2);a0,a1=r[0]+o*.4,r[0]+o*.4+(r[1]-r[0]+o)*e;z0,z1=z[0]+.020*step(.8,2.6,ph),z[0]-(z[0]-z[1])*e;ex,ez=a1-a0,z1-z0;t=np.clip(((rr-a0)*ex+(P[:,2]-z0)*ez)/(ex*ex+ez*ez),0,1);d=np.hypot(rr-a0-ex*t,P[:,2]-z0-ez*t)-thick
  inner=np.hypot(rr-a0,np.maximum(np.abs(P[:,2]-(z0+z[1]+.012)/2)-(z0-z[1]-.012)/2,0))-thick*.8;d=smin(d,inner,.006);return np.where(P[:,1]<.02,smax(d,(gap+np.maximum(0,z[0]+.004-P[:,2])*open_-np.abs(P[:,0]))*.88,.003),d)
 return p.add(f,slot,tris,.0060,kind=none)
def lapels(p,S,z0,slot=TRIM,wide=.052,out=.0065,tris=520,notch=True,top=1.115):
 """Folded fronts of a jacket, from the neck down to z0."""
 def f(P):
  t=np.clip((P[:,2]-z0)/(1.10-z0),0,1);x=np.abs(P[:,0]);edge=.004+t*.052;w=wide*np.sin(np.clip(t*1.15,0,1)*pi*.62)
  if notch:w=w*(1-.42*step(.022,.004,np.abs(P[:,2]-1.012)))
  return smax(smax(np.abs(x-edge-w*.5)-w*.5,smax(z0-P[:,2],P[:,2]-top,.004),.003),smax(smax(S(P)-out,-S(P)-.011,.002),P[:,1]-.0,.002),.0025)
 return p.add(f,slot,tris,.0062,kind=none)
def opening(S,D,z0,gap=lambda z:.012+0*z):
 """A front that stands open. The slit goes all the way in to the shirt, so its edges are as thick as the cloth is loose.
 A thin wall here would be finer than the net the piece is built on, and leave holes."""
 def f(P):x=np.abs(P[:,0]);return smax(D(P),-smax(x-gap(P[:,2]),P[:,1]-.02,.006),.004)
 return f
def hood(p,o=0.,slot=CLOTH,inner=INSIDE,up=0.,fur=0):
 """A hood lying on the back."""
 c=V(0,.060+o*.5,1.080+up);R=turn(-.52,0,0)
 def f(P):Q=(P-c)@R;d=both(torus(Q*V(1,1.02,1),(0,0,.010),.096+o*.6,.027+o*.3),ell(P,V(0,.118+o,1.045+up),V(.092+o*.5,.044,.088)),k=.035);d=smax(d,-ell(P,V(0,.020,1.135+up),V(.078,.086,.070)),.012);return d+.004*(noise(P,24,4)-.5)
 p.add(f,slot,900,.0095,kind=none)
 if fur:p.add(lambda P:torus((P-c)@R*V(1,1.02,1),(0,-.004,.030),.098+o*.6,.019)+.012*(noise(P,55,7)-.5),TRIM,900,.0085,kind=none)
 return p
def strings(p,S,z=1.045,l=.10,slot=TRIM,x=.030):
 for q in(-1,1):
  pts=[on(S,q*(x+.008*np.sin(i*1.4)*q),z-l*i/4)[0]+V(0,-.004,0) for i in range(5)];p.add(lambda P,pts=pts:path(P,pts,[.0042]*5),slot,120,.0050,kind=none,ao=.5);e=pts[-1];p.add(lambda P,e=e:rod(P,e,e+V(0,-.001,-.013),.0052,.0052),METAL,40,.0048,kind=none,ao=.4)
 return p
def belt(p,S,z,slot=TRIM,h=.013,out=.0055,buckle=True):
 S=getattr(S,'trunk',S)
 p.add(lambda P:smax(np.abs(P[:,2]-z)-h,smax(S(P)-out,-S(P)-.012,.002),.003),slot,460,.0095,kind=none)
 if buckle:c,n=on(S,0,z);p.add(lambda P:smax(box(P,c+V(0,-.006,0),V(.020,.0045,.016),.004),-box(P,c+V(0,-.006,0),V(.0125,.02,.0090),.002),.002),METAL,140,.0048,kind=none,ao=.4)
 return p
# ------------------------------------------------------------------ skirts: a net woven round, so pleats stay sharp
def coneR(r0,r1,pleats=0,deep=.0,curve_=1.,wave=0.,waves=9):
 def R(ph,t):
  o=r0+(r1-r0)*np.clip(t,0,1)**curve_
  if pleats:u=(ph*pleats/(2*pi))%1;o=o+deep*(np.minimum(u/.72,(1-u)/.28)-.5)*(.22+.78*t)
  if wave:o=o+wave*np.sin(ph*waves+.6*np.sin(ph*3))*np.clip(t,0,1)**1.2
  return o
 return R
def cone(top,low,r0,r1,sq=1.13,**k):
 """The same skirt as a distance, for what is laid on it."""
 R=coneR(r0,r1,**k);return lambda P:(np.hypot(P[:,0],P[:,1]*sq)-R(np.arctan2(P[:,0],-P[:,1]),(top-P[:,2])/(top-low)))*.86
def weave(p,R,top,low,slot=CLOTH,follow=.62,n=72,rows=12,out=0.,wall=.007,span=None,t0=0.,t1=1.,sq=1.13,hemline=None,edge=True,wz=None):
 """span: from and to round the body; the whole way when it is left out."""
 full=span is None;ph=np.linspace(-pi,pi,n+1) if full else np.linspace(span[0],span[1],n+1);t=np.linspace(t0,t1,rows+1);lo=np.full(n+1,low,float) if hemline is None else hemline(ph)
 def layer(d,ts):
  a,b=np.meshgrid(ph,ts);r=R(a,b)+d;return np.stack([r*np.sin(a),-r*np.cos(a)/sq,top+(lo[None,:]-top)*b],-1)
 tin=np.linspace(t1,max(t0,t1-.45),5);L=[layer(out,t)]+([layer(out-wall,tin)] if edge else []);G=np.concatenate(L);k,m=G.shape[:2]
 def nor(A,back=False):
  du=np.gradient(A,axis=1)
  if full:du[:,0]=du[:,-1]=A[:,1]-A[:,-2]
  N=unit(np.cross(du,-np.gradient(A,axis=0)));s=np.sign((N*A*V(1,1,0)).sum(-1,keepdims=True)+1e-9);return N*s*(-1 if back else 1)
 N=np.concatenate([nor(L[0])]+([nor(L[1],True)] if edge else []));P=G.reshape(-1,3);N=N.reshape(-1,3);i,j=np.meshgrid(np.arange(k-1),np.arange(m-1),indexing='ij');q=(i*m+j).ravel();T=np.concatenate([np.stack([q,q+m,q+1],1),np.stack([q+1,q+m,q+m+1],1)])
 A=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]);bad=(A*N[T].mean(1)).sum(1)<0;T[bad]=T[bad][:,::-1];a,b=np.meshgrid(ph,t);mean=np.linspace(0,2*pi,24,endpoint=False);r=R(a,b);mid=np.mean([R(a+x*.12,b) for x in np.linspace(-1,1,9)],0);ao=np.clip(.84+(r-mid)*22,.35,1)*(1-.18*np.exp(-((b-t0)/.10)**2));ao=np.concatenate([ao.ravel()]+([np.full(5*m,.22)] if edge else []));p.nets.append((P,T,N,slot,ao,skirt(wz or .66,low,follow)));return p
def skirtpiece(p,top,low,r0,r1,slot=CLOTH,tris=0,waist=.030,waistslot=TRIM,follow=.62,hemline=None,sq=1.13,out=0.,**k):
 n=max(72,int(k.get('pleats',0))*8,int(k.get('waves',0) if k.get('wave') else 0)*8);h=None if hemline is None else lambda ph:hemline(np.stack([np.sin(ph)*r1,-np.cos(ph)*r1,0*ph],1));weave(p,coneR(r0,r1,**k),top,low,slot,follow,n,max(8,int((top-low)/.045)),out,sq=sq,hemline=h)
 if waist:p.add(lambda P:smax(np.abs(P[:,2]-top+waist*.5)-waist*.5,smax(torso(P,.0175),-torso(P,.002),.002),.003),waistslot,360,.0095,kind=none)
 return p
# ------------------------------------------------------------------ trousers
def pants(o=.014,r=(.092,.066,.054),to=1.93,crease=.004,top=.742,seat=.0):
 def S(P):
  d=both(ell(P,V(0,.006,.655),V(.139+o,.106+o+seat,.085+o)),rod(P,V(0,.003,.80),V(0,.004,.665),.122+o,.134+o,(1,.77,1)),k=.03);L=np.minimum(*[smin(trouser(P,n,*r,to=min(2.15,to+.3)),ell(P,LEG[n][1]+V(0,.004,.0),V(r[1]*.98,r[1]*.98,.085)),.03) for n in 'RL']);L=smax(L,np.minimum(.0058-np.abs(P[:,0]),.500-P[:,2]),.003);d=smin(d,L,.028);knee=0
  for n in 'RL':k=LEG[n][1];knee=knee+np.exp(-((P[:,2]-k[2]-.01)/.035)**2)*step(.10,.06,np.abs(P[:,0]-k[0]))*np.sin(P[:,2]*140+6*P[:,0])*crease*.25
  return d+crease*(noise(P*V(1,1,.45),17,6)-.5)+knee
 return S
def trousers(p,S,to,top=.742,slot=CLOTH,band=True,tris=2600,bandslot=CLOTH,w=None):
 cut=lplane(to)
 def f(P):return smax(smax(S(P),cut(P),.005),P[:,2]-top,.006)
 p.add(f,slot,tris,.0100,kind=lowkind)
 if band:p.add(lambda P:smax(np.abs(P[:,2]-top+.014)-.015,smax(S(P)-.003,-S(P)-.010,.002),.003),bandslot,360,.0095,kind=none)
 return p
def bothlegs(f):return lambda P:np.minimum(f(P,'R'),f(P,'L'))
