"""Dogs and cats. Every breed is one soft body sculpted from simple volumes, with a skeleton whose joints all
rest without rotation, and a painted coat. Blender Z up, nose towards -Y. Breeds come from content/pets.json."""
import bpy,bmesh,json,math,sys,os
import numpy as np
from math import sin,cos,pi
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
HERE=os.path.dirname(os.path.abspath(__file__));ROOT=os.path.join(HERE,'..','..');OUT=os.path.join(ROOT,'client/art/pets')
SIZE=512
def rgb(h):return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)])
V=lambda *a:np.array(a,float)
# ------------------------------------------------------------------ smooth noise, the same on every run
def hash3(i,seed):
 h=(i[:,0]*374761393+i[:,1]*668265263+i[:,2]*2147483647+seed*974634777)&0xffffffff
 h=((h^(h>>13))*1274126177)&0xffffffff
 return ((h^(h>>16))&0xffff)/65535.0
def noise(p,f,seed=0):
 q=p*f+1000;i=np.floor(q).astype(np.int64);t=q-i;t=t*t*(3-2*t);r=0
 for a in(0,1):
  for b in(0,1):
   for c in(0,1):
    r=r+hash3(i+np.array([a,b,c]),seed)*(t[:,0] if a else 1-t[:,0])*(t[:,1] if b else 1-t[:,1])*(t[:,2] if c else 1-t[:,2])
 return r
def step(a,b,x):
 t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
# ------------------------------------------------------------------ volumes
def ball(n,m):
 """Unit ball as plain triangles, copied for every volume."""
 v=[(0,0,-1)]+[(cos(-pi/2+pi*i/m)*cos(2*pi*j/n),cos(-pi/2+pi*i/m)*sin(2*pi*j/n),sin(-pi/2+pi*i/m)) for i in range(1,m) for j in range(n)]+[(0,0,1)];f=[(0,1+(j+1)%n,1+j) for j in range(n)]
 for i in range(m-2):
  for j in range(n):a,b,c,d=1+i*n+j,1+i*n+(j+1)%n,1+(i+1)*n+(j+1)%n,1+(i+1)*n+j;f+=[(a,b,c),(a,c,d)]
 k=1+(m-2)*n;return np.array(v,float),np.array(f+[(k+j,k+(j+1)%n,len(v)-1) for j in range(n)])
BIG=ball(18,12);SMALL=ball(12,8)
class Body:
 def __init__(s):s.parts=[];s.joints={}
 def joint(s,name,p,parent):s.joints[name]=(V(*p),parent)
 # Tapered rod between two points; flat squeezes it along x, y and z in its own space.
 def rod(s,a,b,ra,rb,bone,tag,flat=(1,1,1),bone2=None):s.parts.append(('rod',V(*a),V(*b),ra,rb,bone,tag,V(*flat),bone2))
 def egg(s,p,r,bone,tag,rot=(0,0,0)):s.parts.append(('egg',V(*p),V(*r),np.array(Matrix.Rotation(rot[2],3,'Z')@Matrix.Rotation(rot[1],3,'Y')@Matrix.Rotation(rot[0],3,'X')),0,bone,tag,None,None))
 def distance(s,q,P):
  if q[0]=='egg':
   L=(P-q[1])@q[3];k=np.linalg.norm(L/q[2],axis=1);return (k-1)*q[2].min()*.6+(k-1)*q[2].mean()*.4
  a,b,ra,rb,flat=q[1],q[2],q[3],q[4],q[7];d=(P-a)/flat;ab=(b-a)/flat;t=np.clip((d@ab)/max(1e-9,ab@ab),0,1)
  return np.linalg.norm(d-t[:,None]*ab,axis=1)-(ra+(rb-ra)*t)
 def mesh(s,voxel,smooth=7):
  vs=[];fs=[];n0=0
  def put(ball,M_,at):
   nonlocal n0
   v,f=ball;vs.append(v@np.asarray(M_).T+at);fs.append(f+n0);n0+=len(v)
  for q in s.parts:
   if q[0]=='egg':put(BIG,q[3]@np.diag(q[2]),q[1])
   else:
    a,b,ra,rb,flat=q[1],q[2],q[3],q[4],q[7];n=max(2,int(np.linalg.norm(b-a)/max(.012,min(ra,rb)*.45))+1)
    for i in range(n+1):t=i/n;put(SMALL,np.diag((ra+(rb-ra)*t)*flat),a+(b-a)*t)
  me=bpy.data.meshes.new('body');me.from_pydata(np.concatenate(vs).tolist(),[],np.concatenate(fs).tolist());o=bpy.data.objects.new('body',me);bpy.context.collection.objects.link(o)
  bpy.context.view_layer.objects.active=o;o.select_set(True)
  r=o.modifiers.new('r','REMESH');r.mode='VOXEL';r.voxel_size=voxel;r.use_smooth_shade=True
  m=o.modifiers.new('s','SMOOTH');m.factor=.5;m.iterations=smooth
  bpy.ops.object.modifier_apply(modifier='r');bpy.ops.object.modifier_apply(modifier='s');return o
D=dict(cat=False,size=1.,leg=.34,long=.56,chest=(.165,.20),waist=.135,neck=.13,head=.205,wide=1.,muzzle=.15,snout=.085,ear='flop',ears=1.,tail='up',tails=1.,fluff=0,ruff=0,thick=1.,eye=1.,brow=0,beard=0,curly=0,jowl=0,skirt=0,veil=0)
def sculpt(k):
 B=Body();c=k['cat'];L=k['long'];leg=k['leg'];cx,cz=k['chest'];w=k['waist'];hr=k['head'];th=k['thick'];F=k['fluff']
 y0=-L/2;y1=L/2;z=leg+cz*.62
 cx*=1+F*.12;cz2=cz*(1+F*.10)
 hip=V(0,y1-.05,z-.005);mid=V(0,.02,z-.005);che=V(0,y0+.06,z+.012)
 B.joint('pelvis',hip,None);B.joint('spine',mid,'pelvis');B.joint('chest',che,'spine')
 B.egg(che,(cx,.185,cz2),'chest','body');B.egg(mid+V(0,0,.005),(w*1.08*(1+F*.15),.2,cz*.86*(1+F*.1)),'spine','body');B.egg(hip,(w*1.14*(1+F*.15),.165,cz*.86),'pelvis','body')
 B.egg(che+V(0,-.075,-.015),(cx*.82,.12,cz*.86),'chest','body')
 # One rod through the whole trunk, so long backs stay smooth.
 B.rod(che+V(0,0,-.004),mid,cx*.93,w*1.06*(1+F*.13),'chest','body',(1,1,cz/max(cx,w)*.94),'spine');B.rod(mid,hip,w*1.06*(1+F*.13),w*1.08*(1+F*.13),'spine','body',(1,1,cz*.88/w),'pelvis')
 # Neck and head
 hc=V(0,y0-.075-k['neck']*.45,z+cz*.55+k['neck']+hr*.55);nb=che+V(0,-.06,cz*.5)
 B.joint('neck',nb,'chest');B.joint('head',hc+V(0,.05,-hr*.45),'neck')
 B.rod(nb,hc+V(0,.05,-.05),cx*.74*(1+F*.2),hr*.62,'neck','neck',bone2='head')
 W=k['wide'];B.egg(hc,(hr*1.04*W,hr*.98,hr*.93),'head','head')
 for s in(-1,1):B.egg(hc+V(s*hr*.46*W,-hr*.36,-hr*.30),(hr*.50*W,hr*.50,hr*.43),'head','cheek')
 B.egg(hc+V(0,-hr*.42,hr*.22),(hr*.72*W,hr*.55,hr*.56),'head','head')
 m=k['muzzle'];sn=k['snout'];mz=hc+V(0,-hr*.74,-hr*.36);tip=mz+V(0,-m,-.004)
 if c:
  for s in(-1,1):B.egg(mz+V(s*sn*.62,-m*.55,-.004),(sn*.82,sn*.78,sn*.68),'head','muzzle')
  B.egg(mz+V(0,-m*.32,-sn*.62),(sn*.72,sn*.72,sn*.5),'head','chin');B.egg(mz+V(0,-m*.25,sn*.55),(sn*.55,sn*1.0,sn*.62),'head','bridge')
 else:
  B.rod(mz,tip,sn*1.16,sn*.94,'head','muzzle',(1.06,1,.86))
  for s in(-1,1):B.egg(tip+V(s*sn*.45,sn*.35,-sn*.18*(1+k['jowl'])),(sn*.66,sn*.98,sn*.68*(1+k['jowl']*.6)),'head','muzzle')
  B.rod(mz+V(0,.02,-sn*.72),tip+V(0,sn*.6,-sn*.78),sn*.72,sn*.55,'head','chin')
 B.joint('jaw',mz+V(0,.03,-sn*.6),'head')
 # The long egg-shaped face of a bull terrier.
 if k.get('egg'):B.rod(hc+V(0,-hr*.40,hr*.36),tip+V(0,sn*.25,sn*.30),hr*.50,sn*.72,'head','bridge',(.92,1,1))
 nose=tip+V(0,-sn*(.72 if not c else .10)-(m*.62 if c else 0)*0,sn*.42) if not c else mz+V(0,-m*.55-sn*.70,sn*.40)
 # Ears
 e=k['ears']*hr
 for s,n in((-1,'R'),(1,'L')):
  if k['ear'] in('prick','cat','round','bat','tuft','curl'):
   base=hc+V(s*hr*.60*W,hr*.06,hr*.66);h={'prick':.86,'cat':.78,'round':.55,'bat':1.05,'tuft':.80,'curl':.66}[k['ear']]*e;out={'prick':.22,'cat':.30,'round':.42,'bat':.34,'tuft':.26,'curl':.20}[k['ear']]
   B.joint('ear'+n,base,'head');wd={'round':.44,'bat':.46,'cat':.44}.get(k['ear'],.38)*e
   up=base+V(s*h*out,h*.02,h)
   for i in range(9):
    t=i/8;r=wd*(1-t**(1.15 if k['ear']!='round' else 2.6))*.98+.012;p=base*(1-t)+up*t+(V(0,h*.62*t*t,-h*.10*t*t) if k['ear']=='curl' else 0)
    B.egg(p,(r*1.02,max(.017,r*.34),max(.024,r*.62)),'ear'+n,'ear',(0,s*out*.8,-s*.30))
   if k['ear']=='tuft':B.rod(up-V(0,0,.02),up+V(s*.012,0,e*.30),.014,.004,'ear'+n,'ear')
  else:
   base=hc+V(s*hr*.86*W,hr*.08,hr*(.42 if k['ear']!='rose' else .62));B.joint('ear'+n,base,'head')
   if k['id']=='mixed':path=[(0,-.08,.13),(.21,-.12,-.05),(.32,-.18,-.40),(.35,-.31,-.76),(.26,-.38,-1.01)];rr=[.30,.37,.45,.48,.34]
   elif k['ear']=='flop':path=[(0,0,.05),(.24,-.05,-.12),(.34,-.12,-.44),(.33,-.18,-.78),(.27,-.20,-1.02)];rr=[.26,.34,.40,.38,.24]
   elif k['ear']=='long':path=[(0,0,-.02),(.22,-.02,-.22),(.32,-.06,-.62),(.33,-.10,-1.06),(.29,-.12,-1.42)];rr=[.24,.32,.40,.44,.30]
   elif k['ear']=='button':path=[(-.08,0,.26),(.12,-.05,.36),(.24,-.26,.22),(.25,-.42,-.04)];rr=[.25,.29,.25,.13]
   else:path=[(-.08,.02,.08),(.06,.10,.24),(.18,.26,.17),(.24,.40,-.04)];rr=[.24,.23,.18,.09]
   for i in range(len(path)-1):
    a=base+V(path[i][0]*s,path[i][1],path[i][2])*e;b=base+V(path[i+1][0]*s,path[i+1][1],path[i+1][2])*e
    fl=(.36,1,1) if k['ear'] in('flop','long') else (.8,.55,.8);B.rod(a,b,rr[i]*e,rr[i+1]*e,'ear'+n,'ear',fl)
 # Legs: shoulder, elbow, wrist and paw; hip, knee, hock and paw.
 r=.052*th*(1+F*.15);pw=.062*th*(1.1 if not c else .92)
 for s,n in((-1,'R'),(1,'L')):
  x=s*cx*.62;a=V(x,y0+.05,leg+.045);el=V(x,y0+.075,leg*.56);wr=V(x,y0+.045,.075)
  B.joint('fu'+n,a,'chest');B.joint('fl'+n,el,'fu'+n);B.joint('fp'+n,wr,'fl'+n)
  B.egg(a+V(-s*.012,0,.03),(.062*th,.085,.11),'fu'+n,'leg');B.rod(a,el,r*1.35,r*1.08,'fu'+n,'leg');B.rod(el,wr,r*1.05,r*.92,'fl'+n,'leg');B.rod(wr,V(x,y0+.025,.045),r*.98,pw*.8,'fp'+n,'paw')
  B.egg((x,y0+.004,.043),(pw,pw*1.24,.043),'fp'+n,'paw');[B.egg((x+q*pw*.56,y0-pw*.86,.034),(pw*.36,pw*.46,.031),'fp'+n,'paw') for q in(-1,0,1)]
  x=s*w*.74;a=V(x,y1-.075,leg+.055);kn=V(x*1.05,y1-.105,leg*.60);ho=V(x*1.05,y1+.045,leg*.30+.03);ft=V(x*1.05,y1+.015,.05)
  B.joint('hu'+n,a,'pelvis');B.joint('hl'+n,kn,'hu'+n);B.joint('hp'+n,V(x*1.05,y1+.03,.085),'hl'+n)
  B.egg(a+V(s*.004,.015,-.02),(.074*th,.112*(1+F*.1),.125),'hu'+n,'leg',(.25,0,0));B.rod(a,kn,r*1.7,r*1.25,'hu'+n,'leg');B.rod(kn,ho,r*1.2,r*.9,'hl'+n,'leg');B.rod(ho,ft,r*.88,r*.9,'hl'+n,'leg')
  B.egg((x*1.05,y1-.018,.043),(pw,pw*1.3,.043),'hp'+n,'paw');[B.egg((x*1.05+q*pw*.56,y1-.018-pw*.92,.034),(pw*.36,pw*.46,.031),'hp'+n,'paw') for q in(-1,0,1)]
 # Tail
 tb=hip+V(0,.12,cz*.42);T=k['tails'];tr=.032*(1+F*.9)
 path={'up':[(0,0),(.09,.05),(.16,.14),(.20,.25)],'curl':[(0,0),(.05,.10),(-.01,.20),(-.10,.18)],'down':[(0,0),(.09,-.02),(.15,-.12),(.17,-.24)],'stub':[(0,0),(.025,.012),(.045,.03),(.055,.045)],
  'plume':[(0,0),(.10,.05),(.20,.09),(.30,.07)],'cat':[(0,0),(.11,.00),(.20,.10),(.22,.25)],'whip':[(0,0),(.10,-.03),(.19,-.05),(.27,.0)]}[k['tail']]
 rr={'plume':[1.1,1.45,1.55,.85],'curl':[1,1.3,1.35,.7],'stub':[1.1,1.1,1,.8],'cat':[.95,.95,.95,.75],'whip':[1,.75,.55,.35],'up':[1.05,.95,.8,.5],'down':[1.05,1.2,1.2,.6]}[k['tail']]
 pts=[tb+V(0,p[0]*T,p[1]*T) for p in path]
 for i,p in enumerate(pts):B.joint('tail%d'%(i+1),p,'tail%d'%i if i else 'pelvis')
 B.rod(tb-V(0,.05,.01),tb,tr*1.2,tr*1.1,'pelvis','tail')
 for i in range(3):B.rod(pts[i],pts[i+1],tr*rr[i]*(1+F*.35),tr*rr[i+1]*(1+F*.35),'tail%d'%(i+1),'tail')
 B.tailend=pts[-1]
 rng=np.random.RandomState(4)
 def lock(p,d,l,r,bone,tag):B.rod(p,V(*p)+V(*d)*l,r*1.05,r*.42,bone,tag)
 # Long coats get locks that break the outline: chest, cheeks, tail, legs and belly.
 if k['ruff']:
  q=k['ruff']
  for i in range(7):
   a=pi*(i/6)-pi/2;lock(che+V(sin(a)*cx*.82,-.085-cos(a)*.055,.05),(sin(a)*.4,-.30,-.85),.12*q,.066*q,'chest','bib')
  for i in range(5):
   a=pi*(i/4)-pi/2;lock(che+V(sin(a)*cx*.55,-.12,-.03),(sin(a)*.25,-.2,-.95),.10*q,.060*q,'chest','bib')
  for s in(-1,1):
   for i in range(4):lock(hc+V(s*hr*.78*W,-hr*.02+i*.02,-hr*(.12+i*.2)),(s*.75,.2,-.6),hr*.52*q,hr*.21,'head','cheek')
 if F>.3:
  for i in range(3):
   for j in range(5):
    a=j*2*pi/5+i;d=pts[i+1]-pts[i];d=d/np.linalg.norm(d);R=tr*(rr[i]+rr[i+1])/2*(1+F*.35)*.72;p=pts[i]*.45+pts[i+1]*.55;x_=V(1,0,0);y_=np.cross(d,x_);o=x_*cos(a)+y_*sin(a);lock(p+o*R,o*.30+d+V(0,0,-.12),(.125 if i<2 else .070)*F,.050*F,'tail%d'%(i+1),'tail')
  d=pts[3]-pts[2];d=d/np.linalg.norm(d);lock(pts[3]-d*tr*.3,d+V(0,0,-.10),.15*F,tr*rr[3]*(1+F*.35)*1.05,'tail3','tail')
  for s,n in((-1,'R'),(1,'L')):
   for i in range(3):lock((s*w*.86,y1+.03,leg*(.9-i*.16)),(s*.15,.65,-.75),.09*F*min(1,leg/.32),.040*F*min(1,leg/.28),'hu'+n,'leg');lock((s*cx*.62,y0+.10,leg*(.80-i*.2)),(0,.6,-.8),.07*F*min(1,leg/.32),.030*F*min(1,leg/.28),'fl'+n if i else 'fu'+n,'leg')
 if k['skirt']:
  for s in(-1,1):
   for i in range(8):lock((s*w*1.0,y0+.06+i*L*.125,z-.05),(s*.12,.05,-1),k['skirt']*.8*leg,.05,'chest' if i<3 else 'spine' if i<6 else 'pelvis','body')
 if k['curly']:
  q=k['curly']
  for i in range(60):
   a=rng.uniform(0,2*pi);t=rng.uniform(-.9,.9);p=mid+V(cos(a)*w*1.12,t*L*.48,sin(a)*cz*.92);B.egg(p,(.040*q,.040*q,.040*q),'chest' if t<-.3 else 'spine' if t<.4 else 'pelvis','body')
  for i in range(26):
   a=rng.uniform(0,2*pi);b=rng.uniform(.25,1.4);B.egg(hc+V(cos(a)*cos(b)*hr*.9,sin(a)*cos(b)*hr*.6+hr*.14,sin(b)*hr*1.0+.01),(.042*q,.042*q,.042*q),'head','head')
  for s,n in((-1,'R'),(1,'L')):
   for i in range(5):B.egg((s*cx*.62+rng.uniform(-.02,.02),y0+.06+rng.uniform(-.02,.03),leg*(.25+i*.15)),(.046*q,.046*q,.046*q),('fl' if i<3 else 'fu')+n,'leg');B.egg((s*w*.78+rng.uniform(-.02,.02),y1+rng.uniform(-.05,.02),leg*(.3+i*.17)),(.05*q,.05*q,.05*q),('hl' if i<2 else 'hu')+n,'leg')
  if not c:B.egg(B.tailend,(.062*q,.062*q,.062*q),'tail3','tail')
 if k['beard']:
  q=k['beard']
  for s in(-1,1):
   for i in range(4):lock(tip+V(s*sn*(.3+.22*min(i,2)),sn*.1+i*max(sn*.5,m*.30),-sn*(.5+.06*i)),(s*.08,.10*i,-.9),.074*q*(1-.17*i),.036*min(1.15,.55+sn*6),'head','muzzle')
   for i in range(3):lock(hc+V(s*hr*(.24+.16*i),-hr*(.84-.04*i),hr*(.47-.055*i)),(s*.62,-.42,-.16),.038*min(q,1.1),.019,'head','brow')
 # Silky hair that falls from the crown down past the cheeks.
 if k['veil']:
  q=k['veil']
  for s in(-1,1):
   for i in range(5):lock(hc+V(s*hr*W*(.70+.10*sin(i*.9)),-hr*(.40-.21*i),hr*(.02-.05*i)),(s*.20,-.10+.05*i,-1),hr*(1.05+.12*i)*q,hr*.25,'head','cheek')
 ey=hc+V(0,-hr*.84,hr*(.02 if not c else .0));ex=hr*(.42 if not c else .45)*W;er=hr*.235*k['eye']*(1 if not c else 1.12)
 return B,dict(hc=hc,hr=hr,nose=nose,sn=sn,mz=mz,tip=tip,ey=ey,ex=ex,er=er,che=che,mid=mid,hip=hip,y0=y0,y1=y1,leg=leg,z=z,cz=cz,cx=cx)
# ------------------------------------------------------------------ coat
def coat(k,g,P,N,tag,tailt):
 """Colour for every point. tag: share of each region. Edges follow noise so nothing looks cut out."""
 b,m,l=[rgb(x) for x in k['coat'][:3]];n=P.shape[0];w1=noise(P,9,1)-.5;w2=noise(P,24,2)-.5;q=P+np.stack([w1,w2,noise(P,11,3)-.5],1)*.035
 x,y,z=q[:,0],q[:,1],q[:,2];C=np.tile(b,(n,1));on=lambda a,c:C.__setitem__(slice(None),C*(1-a[:,None])+c*a[:,None])
 up=np.clip((z-(g['z']-g['cz']))/(2*g['cz']),0,1);hz=(z-g['hc'][2])/g['hr'];hy=-(y-g['hc'][1])/g['hr'];hx=np.abs(x)/g['hr'];H=tag['head']+tag['cheek']+tag['muzzle']+tag['chin']+tag.get('bridge',0)+tag.get('brow',0);H=np.clip(H,0,1);E=tag['ear'];Bd=np.clip(tag['body']+tag['neck']+tag['bib'],0,1);Lg=tag['leg'];Pw=tag['paw'];Tl=tag['tail'];Mz=np.clip(tag['muzzle']+tag['chin'],0,1)
 low=step(.42,.12,up)*Bd
 on(low*.55*k.get('pale',1),l if k.get('pale',1)>0 else b)
 lowleg=step(g['leg']*.62,g['leg']*.38,z)*np.clip(Lg+Pw,0,1)
 blaze=step(.20,.12,hx-.10*np.clip(hy-.7,0,1)-(.05 if k.get('blaze',1)>1 else 0))*H*step(.0,.35,hy)
 front=step(-.02,-.09,y-g['che'][1])*Bd*step(.9,.6,up)
 for p in k['marks']:
  if p=='ears':on(E*.92,m)
  elif p=='muzzle':on(np.clip(Mz*1.3,0,1)*.95,l)
  elif p=='darkmuzzle':on(np.clip(Mz*1.2+step(.55,.25,hx)*step(-.0,-.3,hz)*H*step(.5,.8,hy),0,1)*.9,m)
  elif p=='white':on(np.clip(blaze+Mz*1.2+front*1.1+lowleg+tag['bib']*.7,0,1),l);on(Tl*step(.72,.86,tailt),l)
  elif p=='socks':on(lowleg,l)
  elif p=='chest':on(np.clip(front+tag['bib']*.8,0,1),l)
  elif p=='collar':on(np.clip(tag['neck']*1.3*step(.1,.25,up)+step(.03,-.02,np.abs(y-g['y0']-.02)-.06)*Bd,0,1),l)
  elif p=='tip':on(Tl*step(.68,.84,tailt),l)
  elif p=='darktip':on(Tl*step(.62,.86,tailt),m)
  elif p=='saddle':on(np.clip(Bd*step(.40,.62,up+.12*w1)+Tl*.85,0,1),m);on(H*step(.30,.62,hz-hy*.25)*.75,m)
  elif p=='coat':on(np.clip(Bd*step(.18,.34,up+.14*w1)+Tl+Lg*step(g['leg']*.75,g['leg']*1.05,z)+E,0,1),m);on(H*step(.02,.22,hz-hy*.12+w1*.2),m)
  elif p=='steel':on(np.clip(Bd*step(.24,.42,up+.12*w1)*(1-.95*front)*step(-.13,-.06,y-g['y0'])+Tl+H*step(-.10,-.45,hy)*step(-.35,.05,hz),0,1),m)
  elif p=='mask':on(H*np.clip(step(.42,.75,hz)+step(.62,.9,hx+.14*hz),0,1)*.95,m)
  elif p=='points':on(np.clip(E+Tl+step(g['leg']*.9,g['leg']*.35,z)*np.clip(Lg+Pw,0,1)+H*step(1.12,.50,np.sqrt((hx*1.0)**2+(hz+.22)**2)+.18*(1-hy)),0,1)*.93,m)
  elif p=='tan':
   on(np.clip(Mz*step(.02,-.12,hz+.30),0,1),l);on(lowleg,l);on(step(.075,.05,np.sqrt((np.abs(P[:,0])-g['ex']*.95)**2+(P[:,2]-g['ey'][2]-g['er']*1.45)**2))*H*step(.4,.7,hy),l);on(step(.05,.02,np.abs(np.abs(x)-.07)-.02)*front*step(.2,.35,up)*step(.75,.6,up),l);on(H*step(-.25,-.42,hz)*.9*step(.2,.5,hy),l)
  elif p=='tan2':on(np.clip(Mz*step(.02,-.12,hz+.30)+step(g['leg']*.95,g['leg']*.75,z)*np.clip(Lg+Pw,0,1),0,1),m);on(step(.075,.05,np.sqrt((np.abs(P[:,0])-g['ex']*.95)**2+(P[:,2]-g['ey'][2]-g['er']*1.45)**2))*H*step(.4,.7,hy),m);on(H*step(-.12,-.3,hz)*step(.3,.6,hy),m)
  elif p=='back':on(np.clip(Bd*step(.62,.86,up+.1*w1)+H*step(.55,.8,hz)*.7+Tl*.5,0,1)*.85,m)
  elif p=='fore':on(np.clip(H+tag['neck']*1.2+tag['bib']+step(.06,-.04,y-g['mid'][1])*(Bd+Lg)+Pw+E,0,1),l)
  elif p=='ridge':on(step(.020,.008,np.abs(P[:,0]))*step(.80,.95,up)*Bd*.9,m);on(Mz*.55,m)
  elif p=='liverhead':on(H,m);on(step(.55,.63,noise(P,5,3))*Bd,m)
  elif p=='van':on(np.clip(Tl+H*step(.16,.42,hz)*step(.06,.16,hx)+E*.9,0,1)*.95,m)
  elif p=='tabby':
   ribs=sin_(y*62+w1*5+up*2.5)*Bd*step(.16,.42,up);bands=sin_(tailt*30)*Tl;leg_=sin_(z*88+w1*3)*(Lg+Pw*0)*step(.09,.13,z);crown=sin_(x*150)*H*step(.36,.5,hz);side=sin_(hz*17+hx*5)*H*step(.72,.9,hx);on(np.clip(np.maximum.reduce([ribs*1.0,bands,leg_*.85,crown,side]),0,1)*.86,m)
   on(Bd*step(.90,.98,up)*.75,m)
  elif p=='brindle':on(step(.52,.72,np.abs(np.sin(y*85+z*30+w1*9)))*np.clip(Bd+Lg+H*.5,0,1)*.7,m)
  elif p in('spots','rosette','patches','calico','tortie','merle','roan','ticks'):
   if p=='spots':s=cells(P,13,.36);on(s*(1-Pw*.4),m)
   elif p=='rosette':
    s=cells(P,17,.44);i=cells(P,17,.24);on(s*np.clip(Bd+Lg+Tl,0,1)*(1-i*.62)*.95,m);on(sin_(x*150)*H*step(.36,.5,hz)*.8,m)
   elif p=='patches':on(step(.52,.60,noise(P,4.4,k.get('seed',7)))*np.clip(Bd+Lg*step(g['leg']*.6,g['leg'],z)+Tl,0,1),m);on(np.clip(H*step(.18,.34,hx)*step(-.30,-.08,hz)+E,0,1),m)
   elif p=='calico':
    a=noise(P,5.2,k.get('seed',7));c2=rgb(k['coat'][3]);up_=np.clip(step(.25,.5,up)+H*step(-.05,.15,hz)+Tl+E,0,1);on(step(.53,.60,a)*up_,m);on(step(.44,.37,a)*up_,c2)
   elif p=='tortie':
    a=noise(P,12,5)*.6+noise(P,28,6)*.4;on(step(.46,.60,a),m);on(step(.66,.74,noise(P,16,9)),l)
   elif p=='merle':on(step(.55,.63,noise(P,8.5,4))*np.clip(Bd+Tl+H*step(0,.2,hz)+E,0,1),m)
   elif p=='roan':on(step(.45,.7,noise(P,75,8))*np.clip(Bd+Lg,0,1)*.75,m);on(step(.58,.64,noise(P,5,3))*Bd,m);on(np.clip(H*step(.2,.35,hx)+E,0,1),m)
   elif p=='ticks':on(step(.70,.78,noise(P,60,8))*np.clip(Lg+Pw+Mz+front,0,1)*.65,m)
 return C
def sin_(v):return step(.30,.72,np.sin(v))
def cells(P,f,r):
 """Round spots around scattered points."""
 q=P*f+50;i=np.floor(q).astype(np.int64);best=np.full(len(P),9.)
 for a in(-1,0,1):
  for b in(-1,0,1):
   for c in(-1,0,1):
    j=i+np.array([a,b,c]);o=np.stack([hash3(j,s) for s in(11,12,13)],1);keep=hash3(j,14)>.35;d=np.linalg.norm(j+.2+o*.6-q,axis=1)/(.75+.5*hash3(j,15));best=np.minimum(best,np.where(keep,d,9))
 return step(r+.05,r-.05,best)
TAGS=['body','neck','bib','head','cheek','muzzle','chin','bridge','brow','ear','leg','paw','tail']
def regions(B,P,soft=.012):
 D_=np.stack([B.distance(q,P) for q in B.parts],1);W=np.exp(-np.clip(D_-D_.min(1,keepdims=True),0,1)/soft);W/=W.sum(1,keepdims=True);t={k:np.zeros(len(P)) for k in TAGS}
 for i,q in enumerate(B.parts):t[q[6]]+=W[:,i]
 return t,D_
def paint(k,B,g,P,N,ao):
 t,_=regions(B,P);T=[B.joints['tail%d'%i][0] for i in(1,2,3,4)];best=np.full(len(P),9.);tt=np.zeros(len(P))
 for i in range(3):
  ab=T[i+1]-T[i];u=np.clip(((P-T[i])@ab)/(ab@ab),0,1);d=np.linalg.norm(P-T[i]-u[:,None]*ab,axis=1);s=d<best;tt[s]=(i+u[s])/3;best=np.minimum(best,d)
 C=coat(k,g,P,N,t,tt)
 # Strokes follow the hair: back over the body, down the legs, outwards from the nose on the head.
 H=np.clip(t['head']+t['cheek']+t['muzzle']+t['chin'],0,1)[:,None];Lg=(t['leg']+t['paw'])[:,None];out=P-g['tip'];out/=np.linalg.norm(out,axis=1,keepdims=True)+1e-6
 long_=1+k['fluff']*.8
 def hair(d,seed):
  d=d/np.linalg.norm(d);a=P-d*(P@d)[:,None]*.90;return noise(a,150/long_,seed)*.55+noise(a,72/long_,seed+1)*.45-.5
 fan=noise(out*g['hr'],150/long_,31)*.55+noise(out*g['hr'],70/long_,32)*.45-.5
 h,lg=H[:,0],np.clip(Lg[:,0],0,1);tr=np.clip(1-h-lg,0,1);s=hair(V(0,1,-.30),21)*tr+fan*h+hair(V(0,.12,-1),25)*lg;big=noise(P,26,23)-.5
 C=C*(1+s[:,None]*((.26 if k['id'] in ('mixed','housecat') else .40)+.16*k['fluff'])*(1-t['paw'][:,None]*.4)+big[:,None]*.09)
 # Pink inside upright ears, soft shade in folds, warm light from above.
 if k['ear'] in('prick','cat','round','bat','tuft'):
  for n,sg in(('L',1),('R',-1)):
   e=B.joints['ear'+n][0];h=k['ears']*g['hr'];q=(P-e);inside=step(.30,.62,-N[:,1]-sg*0*N[:,0])*t['ear']*step(.30*h,.20*h,np.abs(q[:,0]-sg*q[:,2]*.28))*step(.72*h,.55*h,q[:,2])*step(-.02,.05,q[:,2])*(np.sign(P[:,0])==sg);C=C*(1-inside[:,None]*.75)+rgb('e8a49a')*inside[:,None]*.75
 shade=.60+.40*ao;C=C*shade[:,None]*(np.array([1,1,1])*.0+np.stack([.95+.09*N[:,2],.95+.06*N[:,2],.98+.02*N[:,2]],1))
 # Mouth: a small line under the nose and a smile on both sides. Toes: short dark lines.
 no=g['nose'];sn=g['sn'];X=P[:,0];Z=P[:,2];ahead=(P[:,1]<g['mz'][1]-.0)
 wide=sn*(1.02 if not k['cat'] else .95);u=np.clip(np.abs(X)/wide,0,1);curve=no[2]-sn*(.98 if not k['cat'] else .78)-sn*.26*np.sin(np.clip(u*1.5,0,1)*pi)+sn*(.62 if not k['cat'] else .30)*u**2.6
 line=step(.0072,.0035,np.abs(Z-curve))*(u<.99)*ahead*(-N[:,1]>-.35);line=np.maximum(line,step(.0055,.003,np.abs(X))*(Z<no[2])*(Z>curve-.004)*ahead*(N[:,1]<-.2))
 line=line*np.clip(t['muzzle']+t['chin'],0,1);C=C*(1-line[:,None]*.80)+rgb('3a1f1c')*line[:,None]*.80
 pw=.062*k['thick']*(1.1 if not k['cat'] else .92)
 for n in('fpL','fpR','hpL','hpR'):
  p=B.joints[n][0];d=np.abs(np.abs(X-p[0])-pw*.29);toe=step(.0055,.002,d)*(P[:,1]<p[1]-.045)*(Z<.055)*(np.abs(X-p[0])<pw)*t['paw'];C=C*(1-toe[:,None]*.5)
 # Soft dark rim where the eyes sit.
 for s in(-1,1):
  d=np.linalg.norm((P-(g['ey']+V(s*g['ex'],0,0)))/V(1,1.3,1),axis=1)/g['er'];r=step(1.42,1.08,d);C=C*(1-r[:,None]*.62)+rgb('2a1a18')*r[:,None]*.40
 return np.clip(C,0,1)
def bake(o,k,B,g):
 me=o.data;bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=.006,margin_method='FRACTION');bpy.ops.object.mode_set(mode='OBJECT')
 me.calc_loop_triangles();nv=len(me.vertices);co=np.empty(nv*3);me.vertices.foreach_get('co',co);co=co.reshape(-1,3);no=np.empty(nv*3);me.vertices.foreach_get('normal',no);no=no.reshape(-1,3)
 tr=np.empty(len(me.loop_triangles)*3,int);me.loop_triangles.foreach_get('vertices',tr);tr=tr.reshape(-1,3);tl=np.empty(len(me.loop_triangles)*3,int);me.loop_triangles.foreach_get('loops',tl);tl=tl.reshape(-1,3);uv=np.empty(len(me.loops)*2);me.uv_layers[0].data.foreach_get('uv',uv);uv=uv.reshape(-1,2)
 tree=BVHTree.FromPolygons([Vector(v) for v in co],tr.tolist());rng=np.random.RandomState(2);D_=rng.normal(size=(14,3));D_/=np.linalg.norm(D_,axis=1,keepdims=True);ao=np.zeros(nv)
 for i in range(nv):
  p=Vector(co[i]+no[i]*.006);h=0
  for d in D_:
   d=d if d@no[i]>0 else -d;hit=tree.ray_cast(p,Vector(d),.22)
   if hit[0]:h+=1-hit[3]/.22*.7
   elif d[2]<-.3 and co[i][2]<.12:h+=.35
  ao[i]=1-h/14
 S=768 if k['id'] in ('mixed','housecat') else SIZE;pos=np.zeros((S,S,3));nor=np.zeros((S,S,3));aos=np.zeros((S,S));fill=np.zeros((S,S),bool)
 for a in range(len(tr)):
  q=uv[tl[a]]*S-.5;lo=np.maximum(0,np.floor(q.min(0)-1.2)).astype(int);hi=np.minimum(S-1,np.ceil(q.max(0)+1.2)).astype(int)
  X,Y=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1));d=(q[1][1]-q[2][1])*(q[0][0]-q[2][0])+(q[2][0]-q[1][0])*(q[0][1]-q[2][1])
  if abs(d)<1e-9:continue
  u=((q[1][1]-q[2][1])*(X-q[2][0])+(q[2][0]-q[1][0])*(Y-q[2][1]))/d;v=((q[2][1]-q[0][1])*(X-q[2][0])+(q[0][0]-q[2][0])*(Y-q[2][1]))/d;w=1-u-v
  e=1.2/max(1,math.sqrt(abs(d)));inside=(u>=-e)&(v>=-e)&(w>=-e);core=(u>=0)&(v>=0)&(w>=0);yy,xx=Y[inside],X[inside];put=core[inside]|~fill[yy,xx];yy,xx=yy[put],xx[put];U=np.stack([u[inside][put],v[inside][put],w[inside][put]],1)
  pos[yy,xx]=U@co[tr[a]];nor[yy,xx]=U@no[tr[a]];aos[yy,xx]=U@ao[tr[a]];fill[yy,xx]|=core[inside][put]
 any_=np.linalg.norm(nor,axis=2)>.1;P=pos[any_];N=nor[any_];N/=np.linalg.norm(N,axis=1,keepdims=True);C=np.concatenate([paint(k,B,g,P[i:i+40000],N[i:i+40000],aos[any_][i:i+40000]) for i in range(0,len(P),40000)])
 im=np.ones((S,S,4));im[...,:3]=C.mean(0);im[any_,:3]=C
 # Bleed outwards so small versions of the picture stay clean at the seams.
 full=any_.copy()
 for _ in range(6):
  acc=np.zeros((S,S,3));cnt=np.zeros((S,S))
  for dy,dx in((0,1),(1,0),(0,-1),(-1,0)):acc+=np.roll(im[...,:3]*full[...,None],(dy,dx),(0,1));cnt+=np.roll(full,(dy,dx),(0,1))
  new=~full&(cnt>0);im[new,:3]=acc[new]/cnt[new][:,None];full|=new
 pic=bpy.data.images.new('coat',S,S);pic.pixels.foreach_set(im.astype(np.float32).ravel());pic.filepath_raw=os.path.join(OUT,k['id']+'.png');pic.file_format='PNG';pic.save()
def build(k):
 for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
 for me in list(bpy.data.meshes):bpy.data.meshes.remove(me)
 for a in list(bpy.data.armatures):bpy.data.armatures.remove(a)
 k={**D,**k};k.setdefault('marks',[])
 close=k['id'] in ('mixed','housecat')
 if k['id']=='mixed':
  # A soft spaniel silhouette, heavier ear tips, a cream bib and socks. Keep the original rig and sockets.
  k.update(ears=1.18,wide=1.025,thick=1.075,eye=1.04)
  k['marks']=k['marks']+['socks','muzzle']
 B,g=sculpt(k);o=B.mesh(.009 if close else .0125,12 if close else 10 if k['fluff']>.3 or k['ruff'] else 8);n=len(o.data.polygons)*2
 d=o.modifiers.new('d','DECIMATE');d.ratio=min(1,(11400 if close else 7600)/n);bpy.ops.object.modifier_apply(modifier='d')
 bpy.ops.object.shade_smooth();co=np.array([v.co[:] for v in o.data.vertices]);bake(o,k,B,g)
 # Weights: nearest volumes decide, with soft transitions at the joints.
 names=list(B.joints);t,D_=regions(B,co);W=np.zeros((len(co),len(names)));e=np.exp(-np.clip(D_-D_.min(1,keepdims=True),0,1)/.020)
 for i,q in enumerate(B.parts):
  if q[8]:
   ab=q[2]-q[1];u=np.clip(((co-q[1])@ab)/(ab@ab),0,1);W[:,names.index(q[5])]+=e[:,i]*(1-u);W[:,names.index(q[8])]+=e[:,i]*u
  else:W[:,names.index(q[5])]+=e[:,i]
 # Trunk: blend by position along the back so it bends like one piece.
 tr=(t['body']+t['bib']);y=co[:,1];yc,ym,yh=B.joints['chest'][0][1],B.joints['spine'][0][1],B.joints['pelvis'][0][1];u=np.interp(y,[yc,ym,yh],[0,1,2]);bw=np.stack([np.clip(1-u,0,1),1-np.abs(u-1),np.clip(u-1,0,1)],1)
 keep=(1-np.clip(tr*1.2,0,1))[:,None];W/=W.sum(1,keepdims=True);tot=W[:,[names.index(b) for b in('chest','spine','pelvis')]].sum(1)
 for i,b in enumerate(('chest','spine','pelvis')):j=names.index(b);W[:,j]=W[:,j]*keep[:,0]+tot*bw[:,i]*(1-keep[:,0])
 top=np.sort(W,1)[:,-4][:,None];W[W<np.maximum(top,.02)]=0;W/=W.sum(1,keepdims=True)
 # Eyes and nose are separate, smooth pieces with their own material.
 arm=bpy.data.armatures.new('rig');rig=bpy.data.objects.new('rig',arm);bpy.context.collection.objects.link(rig);bpy.context.view_layer.objects.active=rig;bpy.ops.object.mode_set(mode='EDIT')
 for nme,(p,par) in B.joints.items():
  b=arm.edit_bones.new(nme);b.head=Vector(p);b.tail=Vector(p)+Vector((0,0,.05));b.roll=0
  if par:b.parent=arm.edit_bones[par]
 bpy.ops.object.mode_set(mode='OBJECT')
 def bind(ob,w):
  for j,nme in enumerate(names):
   ix=np.nonzero(w[:,j])[0]
   if len(ix):
    vg=ob.vertex_groups.new(name=nme)
    for i in ix:vg.add([int(i)],float(w[i,j]),'REPLACE')
  ob.parent=rig;ob.modifiers.new('rig','ARMATURE').object=rig
 bind(o,W);o.data.materials.clear();o.data.materials.append(bpy.data.materials.get('fur') or bpy.data.materials.new('fur'))
 bm=bmesh.new();lay=bm.loops.layers.uv.new('UVMap')
 for s in(-1,1):
  # Shallow bowl facing slightly outwards; the shader draws iris, light and lid from the UV.
  c=Vector(g['ey']+V(s*g['ex'],-g['er']*.10,0));turn=Matrix.Rotation(s*(.42 if not k['cat'] else .36),3,'Z');er=g['er'];rows=[]
  for i in range(6):
   a=i/5*pi/2*.96;rows.append([bm.verts.new(c+turn@Vector((sin(a)*cos(j*pi/10)*er,-cos(a)*er*.52,sin(a)*sin(j*pi/10)*er*1.06))) for j in range(20)] if i else [bm.verts.new(c+turn@Vector((0,-er*.52,0)))])
  uvs=lambda i,j:(.5+s*0+.5*(i/5)*cos(j*pi/10),.5+.5*(i/5)*sin(j*pi/10))
  for i in range(5):
   for j in range(20):
    if i==0:f=[(rows[0][0],(0,0)),(rows[1][j],(1,j)),(rows[1][(j+1)%20],(1,j+1))]
    else:f=[(rows[i][j],(i,j)),(rows[i+1][j],(i+1,j)),(rows[i+1][(j+1)%20],(i+1,j+1)),(rows[i][(j+1)%20],(i,j+1))]
    face=bm.faces.new([v for v,_ in f]);face.smooth=True
    for lp,(_,q) in zip(face.loops,f):lp[lay].uv=uvs(*q)
 bm.normal_update()
 me=bpy.data.meshes.new('eyes');bm.to_mesh(me);bm.free();eo=bpy.data.objects.new('eyes',me);bpy.context.collection.objects.link(eo);w=np.zeros((len(me.vertices),len(names)));w[:,names.index('head')]=1;bind(eo,w);me.materials.append(bpy.data.materials.get('eye') or bpy.data.materials.new('eye'))
 bm=bmesh.new();q=g['nose'];r=g['sn']*(.44 if not k['cat'] else .27);bmesh.ops.create_uvsphere(bm,u_segments=24 if close else 14,v_segments=14 if close else 9,radius=1,matrix=Matrix.Translation(Vector(q))@Matrix.Diagonal(Vector((r*1.22,r*.72,r*.84,1))))
 for v in bm.verts:
  if v.co.z<q[2]:v.co.x=q[0]+(v.co.x-q[0])*(1-.45*(q[2]-v.co.z)/(r*.84))
 for f in bm.faces:f.smooth=True
 me=bpy.data.meshes.new('nose');bm.to_mesh(me);bm.free();nb=bpy.data.objects.new('nose',me);bpy.context.collection.objects.link(nb);w=np.zeros((len(me.vertices),len(names)));w[:,names.index('head')]=1;bind(nb,w);me.materials.append(bpy.data.materials.get('nose') or bpy.data.materials.new('nose'))
 bpy.ops.object.select_all(action='SELECT');bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,k['id']+'.glb'),export_format='GLB',use_selection=True,export_animations=False,export_yup=True,export_apply=False,export_image_format='NONE',export_skins=True,export_def_bones=False)
 open(os.path.join(OUT,k['id']+'.png.import'),'a').close() if False else None
 print('PET',k['id'],sum(len(x.data.polygons) for x in(o,)),'triangles')
if __name__=='__main__':
 args=sys.argv[sys.argv.index('--')+1:];part,parts=int(args[0]),int(args[1]);only=args[2].split(',') if len(args)>2 else None
 os.makedirs(OUT,exist_ok=True);all_=json.load(open(os.path.join(ROOT,'content/pets.json')));jobs=[p for p in all_ if not only or p['id'] in only]
 for p in jobs[part::parts]:build(p)
