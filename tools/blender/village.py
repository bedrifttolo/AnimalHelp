"""All village models. Usage: blender -b -P tools/blender/village.py -- PART PARTS"""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
JOBS=[]
def model(name,seed=None,**kw):
 def wrap(fn):JOBS.append((name,fn,seed or sum(map(ord,name)),kw));return fn
 return wrap
# How fine a house is: 1 as it was first built, 2 rebuilt with care, 3 like a small hotel. Set for each model below.
LUX=1
WHITE='fffaf0'
def pale(c,k):
 return ''.join('%02x'%round(int(c[i:i+2],16)*(1-k)+int(WHITE[i:i+2],16)*k) for i in(0,2,4))
def coat(m,what,c):
 # Walls and roofs carry a mark and their own brightness in the colour's fourth number, so a player's paint keeps the shade.
 l=lin(c);m.part=(.02 if what=='roof' else .52)+.44*math.sqrt(.3*l[0]+.59*l[1]+.11*l[2])
FLOWERS=['e8505b','f5c242','fff3dd','b583c9','f08a4b']
# ---------------------------------------------------------------- small parts
def tuft(m,p,k=1,c=LEAF,n=5):
 for i in range(n):
  a=R.uniform(0,6.28);h=R.uniform(.16,.32)*k
  m.blade(c,(p[0]+cos(a)*.05*k,p[1]+sin(a)*.05*k,p[2]),h,.032*k,h*R.uniform(.15,.6),a)
def flower(m,p,c=None,k=1):
 c=c or R.choice(FLOWERS);h=R.uniform(.16,.27)*k
 m.cyl(LEAF,(p[0],p[1],p[2]+h/2),.013*k,h,n=3)
 for i in range(5):m.ball(c,(p[0]+cos(i*1.257)*.047*k,p[1]+sin(i*1.257)*.047*k,p[2]+h),(.038*k,.038*k,.022*k),n=5,m=2)
 m.ball('f7d154' if c!='f5c242' else DARK,(p[0],p[1],p[2]+h+.015),.026*k,n=5,m=2)
def bush(m,p,k=1,c='4f8a3c',berry=None,n=6):
 for i in range(n):
  a=i*2.4;r=.2*k*(i/n)**.5*1.3;h=(.24-.02*i)*k
  m.ball(c,(p[0]+cos(a)*r,p[1]+sin(a)*r,p[2]+h),(R.uniform(.17,.25)*k,)*2+(R.uniform(.16,.22)*k,),n=7,m=5,rough=.12,jit=.13)
 if berry:
  for i in range(9):
   a=R.uniform(0,6.28);m.ball(berry,(p[0]+cos(a)*.33*k,p[1]+sin(a)*.33*k,p[2]+R.uniform(.12,.4)*k),.034*k,n=5,m=3)
def bed(m,x,y,w,d,c=None):
 m.box('6d4630',(x,y,.09),(w,d,.18),b=.02)
 for i in range(max(2,int(w/.2))):
  px=x-w/2+.1+i*(w-.2)/max(1,int(w/.2)-1)
  flower(m,(px,y+R.uniform(-.05,.05)*d,.16),c);tuft(m,(px+.05,y+.04,.15),.6,n=3)
def crate(m,p,k=.4,fill=None,rot=0):
 m.push(p,(0,0,rot),k)
 for z in(.16,.5,.84):
  for a in range(4):m.box(PALE,(cos(a*pi/2)*.46,sin(a*pi/2)*.46,z),(.07,1,.27) if a%2==0 else (1,.07,.27),b=.02,jit=.1)
 for i in(-1,1):
  for j in(-1,1):m.box(OAK,(i*.45,j*.45,.5),(.13,.13,1.02),b=.02)
 m.box(DARK,(0,0,.35),(.9,.9,.6))
 if fill:
  for i in range(12):m.ball(fill,(R.uniform(-.33,.33),R.uniform(-.33,.33),.85+R.uniform(-.06,.1)),.16,n=7,m=4)
 m.pop()
def barrel(m,p,k=1,c='9b6239'):
 for i in range(3):m.cyl(c,(p[0],p[1],p[2]+(.1+i*.17)*k),(.17+.03*(i==1))*k,.17*k,(.17+.03*(i<1 or i==1 and 0))*k,n=12)
 for z in(.1,.42):m.cyl('54616a',(p[0],p[1],p[2]+z*k),.207*k,.045*k,n=12)
def lantern(m,p,h=1.5):
 m.cyl('3c4a50',(p[0],p[1],h/2),.035,h,n=6);m.cyl('3c4a50',(p[0],p[1],.05),.1,.1,.05,n=8)
 m.box('ffdf82',(p[0],p[1],h+.1),(.15,.15,.2));m.cyl('3c4a50',(p[0],p[1],h+.25),.15,.12,.02,n=6)
 for i in(-1,1):
  for j in(-1,1):m.box('3c4a50',(p[0]+i*.08,p[1]+j*.08,h+.1),(.022,.022,.22))
def picket(m,a,b,c=CREAM):
 a=Vector(a+(0,));b=Vector(b+(0,));L=(b-a).length;n=max(2,round(L/.21));ang=math.atan2(b.y-a.y,b.x-a.x)
 for i in range(n+1):
  p=a.lerp(b,i/n);h=.52+R.uniform(-.02,.03);m.box(c,(p.x,p.y,h/2),(.09,.035,h),rot=(0,0,ang),jit=.06)
  m.box(c,(p.x,p.y,h),(.064,.035,.064),rot=(0,pi/4,ang))
 for z in(.16,.38):m.box(c,((a.x+b.x)/2,(a.y+b.y)/2,z),(L,.03,.055),rot=(0,0,ang))
def rail(m,a,b,c='a87447'):
 a=Vector(a+(0,));b=Vector(b+(0,));L=(b-a).length;n=max(1,round(L/.9));ang=math.atan2(b.y-a.y,b.x-a.x)
 for i in range(n+1):
  p=a.lerp(b,i/n);m.cyl(c,(p.x,p.y,.31),.06,.62,.052,n=7)
 for z in(.22,.46):m.cyl(c,((a.x+b.x)/2,(a.y+b.y)/2,z+R.uniform(-.02,.02)),.036,L,rot=(0,pi/2,ang),n=6)
def icon(m,kind,p,k=1):
 """Hand-cut signs, readable without text."""
 m.push(p,(0,0,0),k)
 W='fff6df'
 def dot(x,z,r,c=W):m.cyl(c,(x,-.03,z),r,.05,rot=(pi/2,0,0),n=12)
 m.cyl(OAK,(0,.02,0),.4,.07,rot=(pi/2,0,0),n=18);m.cyl({'cross':'f7f2e6','paw':SEA,'bone':'b9562f'}.get(kind,NAVY),(0,-.01,0),.345,.05,rot=(pi/2,0,0),n=18)
 if kind=='paw':
  dot(0,-.09,.13)
  for x,z in((-.17,.05),(-.065,.15),(.065,.15),(.17,.05)):dot(x,z,.06)
 elif kind=='bone':
  m.box(W,(0,-.03,0),(.36,.05,.1))
  for x in(-.18,.18):
   for z in(-.055,.055):dot(x,z,.075)
 elif kind=='cross':
  for d in((.4,.05,.14),(.14,.05,.4)):m.box('d2473c',(0,-.035,0),d)
 elif kind=='heart':
  for x in(-.075,.075):dot(x,.06,.095,'e8606a')
  m.box('e8606a',(0,-.03,-.01),(.19,.05,.19),rot=(0,pi/4,0))
 elif kind=='fish':
  m.ball(W,(-.03,-.03,0),(.18,.03,.1));m.prism(W,[(.1,0),(.24,.11),(.24,-.11)],-.055,-.01);dot(-.12,.02,.02,INK)
 elif kind=='drop':
  dot(0,-.06,.13,'8fd6e6');m.box('8fd6e6',(0,-.03,.05),(.17,.05,.17),rot=(0,pi/4,0))
 elif kind=='book':
  for x in(-1,1):m.box(W,(x*.105,-.03,0),(.19,.04,.26),rot=(0,0,x*-.2));m.box('e0b04a',(x*.105,-.05,.03),(.12,.02,.02),rot=(0,0,x*-.2))
 elif kind=='cup':
  m.cyl(W,(0,-.04,-.03),.1,.18,.13,n=12);dot(.15,-.03,.05);m.box('e8606a',(0,-.05,.13),(.03,.02,.09))
 elif kind=='star':
  for i in range(5):m.box('ffd561',(sin(i*1.2566)*.09,-.03,cos(i*1.2566)*.09),(.09,.04,.2),rot=(0,i*1.2566,0))
 elif kind=='leaf':
  for i in(-1,0,1):m.ball('9ccc58',(i*.09,-.03,abs(i)*-.05+.03),(.055,.03,.14),rot=(0,i*.6,0))
 elif kind=='moon':
  dot(0,0,.17,'ffe08a');m.cyl(NAVY,(.07,-.045,.05),.14,.05,rot=(pi/2,0,0),n=12)
 elif kind=='ball':
  dot(0,0,.17,'e8606a');m.box(W,(0,-.05,0),(.34,.02,.06))
 m.pop()
def window(m,x,z,y,w=.62,h=.72,trim=CREAM,box=True,shut=None,face=1):
 """Set in the front wall at y, or mirrored for the back."""
 f=-face
 m.box('3b5a62',(x,y+f*.01,z),(w,.05,h));m.box(GLASS,(x,y+f*.03,z),(w-.06,.04,h-.06),jit=.02)
 m.box('ffe9a8',(x-w*.2,y+f*.045,z+h*.2),(w*.3,.02,h*.3),jit=0)
 for q in(-1,1):m.box(trim,(x+q*w/2,y+f*.06,z),(.085,.07,h+.1),b=.015);m.box(trim,(x,y+f*.06,z+q*h/2),(w+.18,.08,.085),b=.015)
 m.box(trim,(x,y+f*.055,z),(.045,.05,h));m.box(trim,(x,y+f*.055,z),(w,.05,.045))
 if shut:
  for q in(-1,1):
   m.box(shut,(x+q*(w/2+.17),y+f*.05,z),(.24,.05,h+.06),b=.01)
   for k in range(5):m.box(shut,(x+q*(w/2+.17),y+f*.085,z-h*.36+k*h*.18),(.17,.03,.035),rot=(.5,0,0),jit=.1)
 if LUX>1:
  # A striped awning, and later a brass rail with a warm lamp on each side.
  n=max(4,int(w/.13)//2*2+1);cl=shut or SEA
  for i in range(n):
   # The coloured stripes follow the roof when a player paints it.
   if i%2==0:coat(m,'roof',cl)
   m.box([cl,'fff3dd'][i%2],(x-(w+.24)/2+(w+.24)*(i+.5)/n,y+f*.21,z+h/2+.16),((w+.24)/n,.42,.035),rot=(.62*face,0,0),jit=.03);m.ball([cl,'fff3dd'][i%2],(x-(w+.24)/2+(w+.24)*(i+.5)/n,y+f*.385,z+h/2+.03),((w+.24)/n*.5,.02,.05),n=8,m=4);m.part=1
 if LUX>2:
  for q in(-1,1):m.ball('ffd36b',(x+q*(w/2+.13),y+f*.14,z+.1),(.05,.05,.075),n=7,m=5);m.cyl(GOLD,(x+q*(w/2+.13),y+f*.14,z+.19),.045,.04,.015,n=7)
 if box and LUX>2:
  for i in range(7):m.cyl(GOLD,(x-(w+.1)/2+(w+.1)*i/6,y+f*.27,z-h/2-.04),.012,.26,n=5)
  m.box(GOLD,(x,y+f*.27,z-h/2+.09),(w+.18,.035,.035));m.box(WHITE,(x,y+f*.16,z-h/2-.19),(w+.22,.3,.07),b=.02)
 if box:
  m.box(WHITE if LUX>2 else OAK,(x,y+f*.15,z-h/2-.12),(w+.16,.22,.17),b=.02)
  for i in range(6):
   px=x-w/2+.02+i*w/5.2;m.ball(LEAF,(px,y+f*.17,z-h/2-.01),(.09,.1,.07),n=5,m=3,jit=.15)
   m.ball(R.choice(FLOWERS),(px+R.uniform(-.03,.03),y+f*.22,z-h/2+.055),.06,n=5,m=3)
def door(m,x,y,c,h=1.35,w=.72,trim=CREAM,z0=.28,arch=True):
 for q in(-1,1):m.box(trim,(x+q*(w/2+.05),y-.05,z0+h/2),(.11,.1,h),b=.02)
 m.box(trim,(x,y-.06,z0+h+.05),(w+.32,.13,.13),b=.03)
 for i in range(5):m.box(c,(x-w/2+w*(i+.5)/5,y-.04,z0+h/2),(w/5-.012,.07,h),jit=.09)
 for z in(.28,h-.25):m.box(OAK,(x,y-.085,z0+z),(w-.06,.03,.09),jit=.03)
 m.ball(GOLD,(x+w*.32,y-.11,z0+h*.47),.045,n=7,m=5)
 # The paw bell is the harbor's own mark.
 m.ball(GOLD,(x-w/2-.2,y-.1,z0+h*.7),(.055,.035,.045),n=7,m=4)
 for i in range(3):m.ball(GOLD,(x-w/2-.2+(i-1)*.045,y-.1,z0+h*.7+.065-.012*abs(i-1)),.02,n=5,m=3)
 st=[STONE,'d9d2c2','f4efe6'][LUX-1]
 m.box(st,(x,y-.3,z0-.16),(w+.5,.55,.16),b=.04);m.box(st,(x,y-.62,z0-.23),(w+.75,.4,.1),b=.03)
 if LUX>1:
  # A little roof over the step on two posts, with lamps.
  for q in(-1,1):m.cyl([0,CREAM,WHITE][LUX-1],(x+q*(w/2+.17),y-.5,z0+h*.5-.08),[0,.045,.065][LUX-1],h+.1,n=10);m.ball(GOLD if LUX>2 else CREAM,(x+q*(w/2+.17),y-.5,z0+h-.02),.085,n=8,m=4)
  m.box([0,CREAM,WHITE][LUX-1],(x,y-.29,z0+h+.07),(w+.62,.62,.1),b=.03)
  m.box(GOLD if LUX>2 else c,(x,y-.61,z0+h+.07),(w+.66,.04,.06))
  for q in(-1,1):m.ball('ffd36b',(x+q*(w/2+.17),y-.52,z0+h-.18),(.05,.05,.08),n=7,m=5)
 if LUX>2:
  m.box('b8323a',(x,y-.72,z0-.165),(w*.62,1.0,.02),jit=.02)
  for q in(-1,1):m.box(GOLD,(x+q*w*.3,y-.72,z0-.158),(.03,1.0,.012));m.box('ffe9b0',(x+q*w*.22,y-.085,z0+h*.6),(w*.28,.02,h*.45),jit=.01)
  for q in(-1,1):m.cyl('f4efe6',(x+q*(w/2+.2),y-.78,z0-.12),.12,.24,.16,n=12);m.ball('4f8a3c',(x+q*(w/2+.2),y-.78,z0+.13),.17,n=10,m=7,rough=.05);m.ball('4f8a3c',(x+q*(w/2+.2),y-.78,z0+.36),.11,n=9,m=6,rough=.05)
def curve(w,rise,flare,kind):
 """Half roof profile from ridge to eave. The flared eave is the harbor's wavy roof."""
 if kind=='barn':return [(0,rise),(w*.5,rise*.74),(w*.56,rise*.68),(w*.97,rise*.02),(w*1.12,-.08)]
 q=[]
 for i in range(9):
  t=i/8;q.append((w*1.14*t,rise*(1-t)-.14*t+flare*t**3-.05*sin(pi*t)))
 return q
def at(q,t):
 L=[0]
 for a,b in zip(q,q[1:]):L.append(L[-1]+math.dist(a,b))
 d=t*L[-1]
 for i in range(len(q)-1):
  if d<=L[i+1]+1e-9:
   u=(d-L[i])/(L[i+1]-L[i]);a,b=q[i],q[i+1];return a[0]+(b[0]-a[0])*u,a[1]+(b[1]-a[1])*u,math.atan2(b[1]-a[1],b[0]-a[0]),L[-1]
def roof(m,w,d,z,rise,kind='tile',c=RED,flare=.28,shape='gable',trim=CREAM,over=.32):
 q=curve(w/2,rise,flare,shape);D=d+over*2
 if LUX>2:trim=WHITE
 if LUX>2 and kind=='shake':kind='slate'
 for s in(-1,1):
  for a,b in zip(q,q[1:]):
   L=math.dist(a,b);g=math.atan2(b[1]-a[1],b[0]-a[0])
   m.box(DARK,(s*(a[0]+b[0])/2,0,z+(a[1]+b[1])/2),(L+.03,D-.06,.09),rot=(0,-g*s,0),jit=.02)
   for e in(-1,1):m.box(trim,(s*(a[0]+b[0])/2,e*D/2,z+(a[1]+b[1])/2+.02),(L+.05,.08,.21),rot=(0,-g*s,0),jit=.02)
  if kind in('tile','slate','shake'):
   rows=9 if kind!='shake' else 7;L=at(q,1)[3]
   for i in range(rows):
    x,h,g,_=at(q,min(.995,(i+.62)/rows));n=int(D/(.27 if kind=='tile' else .33));wide=D/n
    for j in range(n+(i%2)):
     y=-D/2+wide*(j+.5-(i%2)*.5);y=max(-D/2+.1,min(D/2-.1,y));ww=wide-.015
     if i%2 and j in(0,n):ww=wide*.55
     lift=.075+R.uniform(0,.016)
     coat(m,'roof',c);m.box(c,(s*x-s*sin(-g)*0+0,y,z+h+lift),(L/rows*1.28,ww,.055),rot=(0,(-g-.10)*s,R.uniform(-.025,.025)),jit=.13);m.part=1
  elif kind=='turf':
   for i in range(6):
    x,h,g,L=at(q,(i+.5)/6);m.box(MOSS,(s*x,0,z+h+.1),(L/6+.04,D-.03,.2),rot=(0,-g*s,0),b=.05,jit=.1)
   for i in range(int(46*d*w/9)):
    x,h,g,L=at(q,R.random()*.97);y=R.uniform(-.47,.47)*D;tuft(m,(s*x,y,z+h+.17),.85,R.choice(['8eb246','789a39','a2bf55']),4)
    if i%6==0:flower(m,(s*x,y,z+h+.17),k=.8)
   x,h,g,L=at(q,.99);m.cyl(OAK,(s*x,0,z+h+.12),.085,D+.1,rot=(pi/2,0,0),n=8)
  elif kind=='plank':
   n=int(D/.24)
   for a,b in zip(q,q[1:]):
    L=math.dist(a,b);g=math.atan2(b[1]-a[1],b[0]-a[0])
    coat(m,'roof',c)
    for j in range(n):m.box(c,(s*(a[0]+b[0])/2,-D/2+D*(j+.5)/n,z+(a[1]+b[1])/2+.075+.02*(j%2)),(L+.05,D/n-.015,.05),rot=(0,-g*s,0),jit=.1)
    m.part=1
 if LUX>1 and w>1.2:
  # Finials on both ends of the ridge, a gutter, and small dormers on the finest.
  for e in(-1,1):
   m.cyl(GOLD if LUX>2 else trim,(0,e*(D/2-.06),z+rise+.3),.05,.36,.015,n=8);m.ball(GOLD,(0,e*(D/2-.06),z+rise+.24),.085,n=9,m=6)
   m.cyl(GOLD if LUX>2 else 'b98a4a',(e*(q[-1][0]+.03),0,z+q[-1][1]+.03),.05,D,rot=(pi/2,0,0),n=7,jit=.03)
  if LUX>2:
   # Warm lights along both eaves.
   for e in(-1,1):
    for i in range(int(D/.3)):m.ball('ffd36b',(e*(q[-1][0]+.05),-D/2+.15+i*.3,z+q[-1][1]-.05),.035,n=6,m=4)
   for e in(-1,1):
    for a,b in zip(q,q[1:]):
     for s_ in(-1,1):L=math.dist(a,b);g=math.atan2(b[1]-a[1],b[0]-a[0]);m.box(GOLD,(s_*(a[0]+b[0])/2,e*(D/2+.045),z+(a[1]+b[1])/2-.05),(L+.03,.02,.045),rot=(0,-g*s_,0),jit=.02)
 if kind!='turf':
  coat(m,'roof',c)
  n=int(D/.34)
  for j in range(n):m.cyl(c,(0,-D/2+D*(j+.5)/n,z+rise+.1),.105,D/n+.05,.12,rot=(pi/2,0,0),n=8,jit=.12)
  m.part=1
 for e in(-1,1):m.ball(trim,(0,e*D/2,z+rise+.12),.1,n=8,m=5)
 return q
def walls(m,w,d,z,h,kind,c,trim=CREAM,q=None,top=None):
 """q is the roof profile, so gable boards follow it exactly."""
 def lim(x):
  if not q:return z+h
  for a,b in zip(q,q[1:]):
   if abs(x)<=b[0]:return z+h+a[1]+(b[1]-a[1])*(abs(x)-a[0])/max(1e-6,b[0]-a[0])-.02
  return z+h
 if LUX>1 and kind=='logs' and w>1.2:kind='boards'
 if LUX>2 and w>1.2:kind,trim,c=('ashlar' if kind=='stone' else 'panel'),WHITE,('ecd9b4' if kind=='stone' else pale(c,.10))
 big=w>1.2
 coat(m,'wall',c)
 if kind=='logs':
  n=int(h/.19)
  for i in range(n):
   zz=z+.1+i*h/n
   for e in(-1,1):m.cyl(c,(0,e*d/2,zz),.105,w+.36,rot=(0,pi/2,0),n=8,jit=.1);m.cyl(c,(e*w/2,0,zz+.09),.105,d+.36,rot=(pi/2,0,0),n=8,jit=.1)
  m.part=1;m.box(DARK,(0,0,z+h/2),(w-.02,d-.02,h))
 elif kind=='stone':
  m.box('8f887a',(0,0,z+h/2),(w,d,h))
  for f in range(4):
   L=w if f%2==0 else d;o=d if f%2==0 else w;rows=int(h/.24)
   for i in range(rows):
    x=-L/2
    while x<L/2-.05:
     s=min(R.uniform(.26,.48),L/2-x);m.push((0,0,0),(0,0,f*pi/2));m.box(R.choice([c,STONE,'b8ad98']),(x+s/2,-o/2,z+(i+.5)*h/rows),(s-.03,.11,h/rows-.03),b=.03,jit=.1);m.pop();x+=s
 elif kind=='ashlar':
  # Dressed stone in even courses, with thin joints.
  m.box('c9b48c',(0,0,z+h/2),(w-.02,d-.02,h));rows=max(4,int(h/.27))
  for f in range(4):
   L=w if f%2==0 else d;o=d if f%2==0 else w;n=max(1,int(L/.46))
   for i in range(rows):
    for j in range(n+i%2):
     a=max(-L/2,-L/2+L*(j-(i%2)*.5)/n);b=min(L/2,-L/2+L*(j+1-(i%2)*.5)/n)
     m.push((0,0,0),(0,0,f*pi/2));m.box(c,((a+b)/2,-o/2,z+(i+.5)*h/rows),(b-a-.022,.09,h/rows-.022),b=.012,jit=.045);m.pop()
 else:
  m.box(c,(0,0,z+h/2),(w-.05,d-.05,h),jit=.02)
  if kind=='panel':
   # Smooth boards, a white rail and framed fields, like the front of a good hotel.
   for f in range(4):
    L=w if f%2==0 else d;o=d if f%2==0 else w;n=max(1,int(L/.3));m.push((0,0,0),(0,0,f*pi/2))
    for i in range(n):m.box(c,(-L/2+L*(i+.5)/n,-o/2,z+h/2),(L/n-.01,.06,h),jit=.035)
    m.part=1;m.box(WHITE,(0,-o/2-.035,z+.30),(L,.05,.05),b=.012);m.box(WHITE,(0,-o/2-.03,z+.05),(L,.06,.1),b=.012)
    coat(m,'wall',c);m.pop()
 if kind=='ashlar':kind='panel'
 if kind!='logs' and kind!='stone' or q:
  if kind in('logs','stone'):m.part=1
  n=int(w/.2);gc=c if kind in('boards','plaster','panel') else ('d9b98a' if kind=='stone' else PALE)
  for i in range(n):
   x=-w/2+w*(i+.5)/n;t=max(z+h*.02,lim(x));b=z if kind=='boards' else z+h
   if kind in('plaster','panel'):b=z+h
   if t-b<.05:continue
   for e in(-1,1):
    m.box(gc,(x,e*(d/2),(t+b)/2),(w/n-.014,.07,t-b),jit=.075)
  if kind=='boards':
   n=int(d/.2)
   for i in range(n):
    for e in(-1,1):m.box(c,(e*w/2,-d/2+d*(i+.5)/n,z+h/2),(.07,d/n-.014,h),jit=.075)
   m.part=1
   for i in(-1,1):
    for j in(-1,1):m.box(trim,(i*w/2,j*d/2,z+h/2),(.17,.17,h),b=.02)
   coat(m,'wall',c)
  m.prism(DARK if kind=='logs' else gc,[(-w/2+.03,z+h-.02)]+[(-x,z+h+y-.04) for x,y in reversed(q) if 0<x<w/2]+[(0,z+h+q[0][1]-.04)]+[(x,z+h+y-.04) for x,y in q if 0<x<w/2]+[(w/2-.03,z+h-.02)],-d/2+.05,d/2-.05) if q else None
 m.part=1
 if LUX>1 and big and kind!='logs':
  # Corner stones, a string course under the eaves; the finest also get pilasters and a golden line.
  n=max(3,int(h/.3))
  for i in(-1,1):
   for j in(-1,1):
    for k in range(n):o=.26 if k%2 else .2;m.box(['','e9dfc8',WHITE][LUX-1],(i*w/2,j*d/2,z+h*(k+.5)/n),(o,o,h/n-.03),b=.025,jit=.03)
  for e in(-1,1):
   m.box(trim,(0,e*(d/2+.02),z+h-.03),(w+.1,.12,.12),b=.02);m.box(trim,(e*(w/2+.02),0,z+h-.03),(.12,d+.1,.12),b=.02)
   if LUX>2:m.box(GOLD,(0,e*(d/2+.075),z+h-.03),(w+.12,.03,.04));m.box(GOLD,(e*(w/2+.075),0,z+h-.03),(.03,d+.12,.04))
def footing(m,w,d,h=.28):
 if LUX>1:
  c=['','cfc7b6','f2ede4'][LUX-1];m.box(c,(0,0,h/2-.02),(w+.02,d+.02,h),b=.03,jit=.02);m.box(['','e4dcc9',WHITE][LUX-1],(0,0,h-.03),(w+.12,d+.12,.07),b=.025,jit=.02)
  if LUX>2:m.box('dfd6c8',(0,0,.03),(w+.42,d+.42,.07),b=.03,jit=.02)
  else:
   for f in range(4):
    L=w if f%2==0 else d;o=d if f%2==0 else w;n=int(L/.42)
    for i in range(1,n):m.push((0,0,0),(0,0,f*pi/2));m.box('a59d8d',(-L/2+L*i/n,-o/2-.012,h/2-.04),(.02,.02,h-.1));m.pop()
  return
 m.box('8d8678',(0,0,h/2),(w-.05,d-.05,h))
 for f in range(4):
  L=w if f%2==0 else d;o=d if f%2==0 else w;x=-L/2
  while x<L/2-.04:
   s=min(R.uniform(.22,.42),L/2-x);m.push((0,0,0),(0,0,f*pi/2));m.box(STONE,(x+s/2,-o/2,h/2),(s-.02,.17,h-R.uniform(0,.05)),b=.045,jit=.12);m.pop();x+=s
def chimney(m,p,h=1.1,c='a9604a'):
 m.vents.append(m.stack[-1]@Vector((p[0],p[1],p[2]+h+.3)))
 m.box('8d4c3a',(p[0],p[1],p[2]+h/2),(.38,.38,h))
 for i in range(int(h/.13)):
  for a in range(4):
   m.box(c,(p[0]+cos(a*pi/2)*.19+(0 if a%2==0 else R.uniform(-.03,.03)),p[1]+sin(a*pi/2)*.19,p[2]+.07+i*.13),(.05,.2,.105) if a%2==0 else (.2,.05,.105),jit=.16)
 m.box(STONE,(p[0],p[1],p[2]+h),(.52,.52,.1),b=.03);m.cyl('6b4a3e',(p[0],p[1],p[2]+h+.13),.11,.18,.13,n=9)
def house(m,w=3.3,d=2.5,h=1.55,rise=1.35,wall='boards',c=RED,rf='tile',rc='c9573f',shape='gable',trim=CREAM,dc=SEA,sign='paw',door_x=0,wins=(-1.02,1.02),porch=False,chim=True,shut=None,side=True,flare=.28,dormer=False,two=False,loft=True,tower=True):
 footing(m,w+.12,d+.12);z=.28;q=curve(w/2,rise,flare,shape);walls(m,w,d,z,h,wall,c,trim,q);roof(m,w,d,z+h,rise,rf,rc,flare,shape,trim)
 y=-d/2-.04
 door(m,door_x,y,dc,trim=trim)
 for x in wins:
  window(m,x,z+.86,y,trim=trim,shut=shut)
  if two:window(m,x*.8,z+h-.42 if h>2.2 else z+h+.2,y,.5,.55,trim)
 # Round gable window with a coloured rim.
 if loft:
  g=z+h+rise*.47
  m.cyl(trim,(0,y-.03,g),.33,.1,rot=(pi/2,0,0),n=18);m.cyl(SEA,(0,y-.055,g),.27,.09,rot=(pi/2,0,0),n=18);m.cyl('bfe9ea',(0,y-.07,g),.215,.08,rot=(pi/2,0,0),n=18)
  m.box(trim,(0,y-.11,g),(.44,.03,.04));m.box(trim,(0,y-.11,g),(.04,.03,.44))
 if side:
  for e in(-1,1):
   m.push((e*(w/2+.04),0,0),(0,0,e*pi/2));window(m,0,z+.86,0,trim=trim,box=True,shut=shut);m.pop()
 if sign:
  px=door_x+.62 if abs(door_x)<.4 else door_x-.75*(1 if door_x>0 else -1)
  m.box(OAK,(door_x,y-.34,z+1.56),(.07,.62,.07));m.push((door_x,y-.52,z+1.8),(0,0,0),.82);icon(m,sign,(0,0,.12));m.pop()
 if chim:
  x,hh,_,_=at(q,.42);chimney(m,(x,.45,z+h+hh-.25),1.05)
 if dormer:
  x,hh,g,_=at(q,.55)
  for s in(-1,1):
   m.push((s*x,0,z+h+hh-.18),(0,0,s*pi/2),.42);qq=curve(.8,.8,.15,'gable');walls(m,1.6,2,0,.8,'boards',c,trim,qq);roof(m,1.6,2,.8,.8,'slate',rc,.15);window(m,0,.55,-1.04,.8,.7,trim,box=False);m.pop()
 if LUX>2:
  # A balcony over the entrance and a small domed tower on the ridge.
  bx,by,bz=door_x,y-.29,z+1.35+.13;bw=1.3
  for i in range(8):m.cyl(GOLD,(bx-bw/2+bw*i/7,by-.3,bz+.14),.014,.28,n=5)
  m.box(GOLD,(bx,by-.3,bz+.29),(bw+.06,.045,.045))
  for e in(-1,1):m.box(GOLD,(bx+e*bw/2,by-.05,bz+.29),(.04,.5,.04));[m.cyl(GOLD,(bx+e*bw/2,by-.3+k*.17,bz+.14),.014,.28,n=5) for k in(1,2)]
  if tower and (w>2.2 and not dormer or w>2.7):
   tz=z+h+rise+.05;ty=.35
   m.box(WHITE,(0,ty,tz+.16),(.62,.62,.4),b=.03);m.box(GOLD,(0,ty,tz+.37),(.7,.7,.05),b=.01)
   for i in(-1,1):
    for j in(-1,1):m.cyl(WHITE,(i*.23,ty+j*.23,tz+.58),.045,.4,n=8)
   m.box('ffd36b',(0,ty,tz+.56),(.26,.26,.3),jit=.01);m.box(WHITE,(0,ty,tz+.8),(.66,.66,.07),b=.02)
   m.ball(GOLD,(0,ty,tz+.83),(.29,.29,.3),n=14,m=8);m.cyl(GOLD,(0,ty,tz+1.2),.03,.25,.006,n=6)
 if porch:
  py=y-.55
  m.box(PALE,(0,py,.2),(w*.98,1.05,.14),b=.02)
  for i in range(int(w/.22)):m.box(PALE,(-w*.48+.11+i*.22,py,.285),(.2,1.05,.04),jit=.1)
  for x in(-w*.46,-w*.17,w*.17,w*.46):m.cyl(trim,(x,py-.42,.95),.055,1.35,.05,n=8);m.ball(trim,(x,py-.42,1.62),.075,n=7,m=4)
  for a,b in((-.46,-.17),(.17,.46)):
   for z2 in(.5,.78):m.box(trim,((a+b)/2*w,py-.42,z2),((b-a)*w,.05,.05))
   for i in range(5):m.box(trim,((a+(b-a)*(i+.5)/5)*w,py-.42,.6),(.04,.035,.34))
  n=int(w/.26)
  for r in range(4):
   for i in range(n):m.box(rc,(-w*.53+w*1.06*(i+.5)/n,py-.52+r*.31,1.72+r*.12),(w*1.06/n-.014,.36,.05),rot=(.38,0,0),b=.012,jit=.13)
 return z+h
# ---------------------------------------------------------------- features in front of or beside houses
def tub(m,p,k=1):
 m.push(p,(0,0,.3),k);m.cyl('e9e2cf',(0,0,.28),.42,.4,.5,n=16);m.cyl('a7dbe6',(0,0,.47),.45,.05,n=16)
 for i in range(4):m.ball(GOLD,(cos(i*1.57+.8)*.3,sin(i*1.57+.8)*.3,.05),.07,n=6,m=4)
 for i in range(16):a=R.uniform(0,6.3);r=R.uniform(0,.38);m.ball('ffffff',(cos(a)*r,sin(a)*r,.52+R.uniform(0,.13)),R.uniform(.05,.12),n=7,m=5,jit=.01)
 m.pop()
def kennel(m,p,rot=0,c='d98f3e',rc=NAVY,k=1):
 m.push(p,(0,0,rot),k);q=curve(.45,.42,.08,'gable');walls(m,.86,.9,.08,.5,'boards',c,CREAM,q);roof(m,.86,.9,.58,.42,'shake',rc,.08,over=.12)
 m.cyl(CREAM,(0,-.47,.34),.27,.06,rot=(pi/2,0,0),n=14);m.cyl('3a2a22',(0,-.49,.34),.22,.06,rot=(pi/2,0,0),n=14);m.box('3a2a22',(0,-.49,.2),(.44,.06,.27));m.pop()
def cattree(m,p,h=2):
 m.box(PALE,(p[0],p[1],.05),(.7,.6,.1),b=.03)
 m.cyl('d9bd8a',(p[0],p[1],h/2),.085,h,n=9)
 for i in range(int(h/.075)):m.cyl('c5a26b' if i%2 else 'e3cb9b',(p[0],p[1],.12+i*.075),.095,.05,n=9)
 for i,z in enumerate([.6,1.2,h]):
  a=i*2.2;m.cyl(['d8635a','4c9aa0',GOLD][i],(p[0]+cos(a)*.24,p[1]+sin(a)*.24,z),.29,.09,n=12);m.cyl('fff3dd',(p[0]+cos(a)*.24,p[1]+sin(a)*.24,z+.055),.23,.05,n=12)
 m.cyl(CREAM,(p[0]+.36,p[1]-.2,.85),.006,.5,n=4);m.ball('d8635a',(p[0]+.36,p[1]-.2,.58),.07,n=7,m=5)
def laundry(m,a,b):
 for p in(a,b):m.cyl(OAK,(p[0],p[1],.75),.05,1.5,n=7);m.box(OAK,(p[0],p[1],1.45),(.06,.45,.06))
 for y in(-.17,.17):
  q=m.rope(CREAM,(a[0],a[1]+y,1.46),(b[0],b[1]+y,1.46),.1,.012)
  for i in range(1,8):
   if R.random()<.8:h=R.uniform(.3,.5);m.box(R.choice(['e8606a','fff3dd','6bb0b8',GOLD,'b583c9']),(q[i].x,q[i].y,q[i].z-h/2),(.24,.03,h),b=.008)
def parasol(m,p,c='e0605a'):
 m.cyl(CREAM,(p[0],p[1],.75),.03,1.5,n=6);n=10
 for i in range(n):
  a=2*pi*i/n;b=2*pi*(i+1)/n;v=[(0,0,.3),(cos(a)*.72,sin(a)*.72,0),(cos(b)*.72,sin(b)*.72,0),(0,0,.24)]
  m.add(v,[(0,1,2),(3,2,1),(0,3,1),(0,2,3)],c if i%2 else 'fff3dd',(p[0],p[1],1.38))
 m.cyl(PALE,(p[0],p[1],.5),.36,.06,n=14);m.cyl('fff',(0,0,0),0,0) if False else None
 for a in(.5,2.6,4.7):m.cyl(OAK,(p[0]+cos(a)*.56,p[1]+sin(a)*.56,.15),.13,.3,.14,n=9)
 m.cyl('fff3dd',(p[0]+.1,p[1]-.05,.57),.05,.08,n=8)
def books(m,p):
 z=p[2]
 for i,c in enumerate(['c44c42','3d8c93',GOLD,'7c5aa6','5f9440']):
  m.box(c,(p[0]+R.uniform(-.05,.05),p[1],z+.08),(.75-.06*i,.52-.03*i,.16),rot=(0,0,R.uniform(-.25,.25)),b=.02);m.box('fff3dd',(p[0]-.02,p[1]-.03,z+.08),(.7-.06*i,.52-.03*i,.11));z+=.165
def bench(m,p,rot=0,c=PALE):
 m.push(p,(0,0,rot))
 for i in range(3):m.box(c,(0,-.14+i*.13,.34),(1.1,.11,.05),b=.012,jit=.08);
 for i in range(2):m.box(c,(0,.2,.52+i*.16),(1.1,.045,.12),rot=(-.15,0,0),b=.012,jit=.08)
 for x in(-.45,.45):m.box('3c4a50',(x,.02,.17),(.05,.36,.34));m.box('3c4a50',(x,.19,.5),(.05,.05,.45))
 m.pop()
def bone(m,p,k=1,rot=(0,0,0)):
 m.push(p,rot,k);m.cyl('fff3dd',(0,0,0),.09,.7,rot=(0,pi/2,0),n=10)
 for x in(-.36,.36):
  for z in(-.09,.09):m.ball('fff3dd',(x,0,z),.13,n=9,m=6)
 m.pop()
def ramp(m,x,y):
 for i in range(8):m.box(PALE,(x,y-1.1+i*.16,.03+i*.031),(.9,.15,.05),rot=(.19,0,0),jit=.1)
 for s in(-1,1):
  m.box(CREAM,(x+s*.46,y-.55,.55),(.05,1.3,.05),rot=(.19,0,0))
  for i in range(3):m.box(CREAM,(x+s*.46,y-1.1+i*.55,.27+i*.1),(.05,.05,.5))
def pot(m,p):
 m.cyl('4a4f55',(p[0],p[1],p[2]+.32),.3,.36,.38,n=14);m.cyl('e08a3a',(p[0],p[1],p[2]+.49),.35,.04,n=14)
 for i in range(6):a=i*1.05;m.cyl(OAK,(p[0]+cos(a)*.2,p[1]+sin(a)*.2,p[2]+.07),.05,.5,rot=(pi/2,0,a),n=6)
 m.ball('ff9a3c',(p[0],p[1],p[2]+.08),(.16,.16,.12),n=7,m=4)
def rowboat(m,p,rot=0,c=RED,k=1,mast=False):
 m.push(p,(0,0,rot),k);n=9;rings=[]
 for i in range(n):
  t=i/(n-1)*2-1;w=.42*(1-abs(t)**2.6)**.6+.012;z=.12*t*t;rings.append([(-w,t*1.15,.34+z),(-w*.72,t*1.1,.06+z),(0,t*1.05,-.03+z),(w*.72,t*1.1,.06+z),(w,t*1.15,.34+z)])
 v=[p for r in rings for p in r];f=[(i*5+j,i*5+j+1,(i+1)*5+j+1,(i+1)*5+j) for i in range(n-1) for j in range(4)]
 m.add(v,[tuple(reversed(x)) for x in f],c,(0,0,0),convex=False,smooth=True)
 m.add([(x*.9,y*.95,z+.02) for x,y,z in v],f,PALE,(0,0,0),convex=False,smooth=True)
 for i in range(n-1):
  for s in(0,4):a=Vector(rings[i][s]);b=Vector(rings[i+1][s]);d=b-a;m.cyl(CREAM,(a+b)/2,.032,d.length+.02,rot=d.to_track_quat('Z','Y').to_euler(),n=6)
 for y in(-.45,.3):m.box(PALE,(0,y,.27),(.72,.2,.05),b=.01)
 if mast:
  m.cyl(OAK,(0,.1,1.15),.035,2,n=7);v=[(0,.05,2.0),(0,.05,.55),(0,-.95,.55)];m.add(v+[(.03,y,z) for x,y,z in v],[(0,1,2),(3,5,4),(0,1,4,3),(1,2,5,4),(2,0,3,5)],'fff3dd',(0,0,0));m.box(RED,(0,.18,2.08),(.02,.24,.13))
 m.pop()
def bunting(m,a,b,sag=.25):
 q=m.rope(CREAM,a,b,sag,.012,12)
 for i in range(1,12):
  p=q[i];d=(Vector(b)-Vector(a)).normalized()*.08;v=[p-d,p+d,p-Vector((0,0,.2))];o=Vector((d.y,-d.x,0)).normalized()*.012
  m.add([x-o for x in v]+[x+o for x in v],[(0,1,2),(3,5,4),(0,3,4,1),(1,4,5,2),(2,5,3,0)],['e8606a',GOLD,'4c9aa0','fff3dd'][i%4],(0,0,0))
def path(m,pts,r=.24):
 for x,y in pts:m.cyl(STONE,(x,y,.025),r*R.uniform(.8,1.1),.06,r*.8,n=7,jit=.12,smooth=False)
def front(m,n=3):
 """Stepping stones, tufts and shrubs that tie a house to the ground."""
 path(m,[(R.uniform(-.1,.1),-1.75-i*.36) for i in range(2)],.21)
def corner(m,x,y):bush(m,(x,y,0),.95,berry=R.choice([None,'e8505b','fff3dd','b583c9']))
# ---------------------------------------------------------------- buildings by level
@model('start0')
def _(m):
 house(m,3.5,2.7,1.75,1.45,c='c23f33',rf='turf',dc=SEA,sign='paw',porch=True,two=False,dormer=False)
 m.box(OAK,(0,0,3.75),(.5,.5,.4),b=.03);m.cyl(GOLD,(0,0,4.12),.1,.26,.2,rot=(pi,0,0),n=12)
 for i in(-1,1):
  for j in(-1,1):m.box(CREAM,(i*.22,j*.22,4.1),(.06,.06,.5))
 m.cyl(NAVY,(0,0,4.5),.48,.42,.02,n=4,rot=(0,0,pi/4));m.ball(GOLD,(0,0,4.75),.07)
 barrel(m,(1.95,-1.55,0));corner(m,-1.95,-1.4)
@model('start1')
def _(m):
 house(m,3.5,2.7,1.5,1.7,c='e8a53c',rf='shake',rc='b34a38',shape='barn',dc='7a4a2e',sign='bone',wins=(-1.08,1.08),chim=False)
 bone(m,(0,-1.62,2.95),1.25);kennel(m,(1.75,-1.75,0),-.35,k=.8);crate(m,(-1.85,-1.6,0),.42,'e8606a',.3)
@model('start2')
def _(m):
 house(m,3.4,2.6,1.7,1.4,c='5fa8a4',rf='tile',rc='d3654a',dc='c44c42',sign='fish',shut='fff3dd',dormer=True,chim=True)
 cattree(m,(1.8,-1.55),1.75);corner(m,-1.9,-1.45)
@model('start3')
def _(m):
 house(m,3.4,2.6,1.65,1.4,c='ec9d84',rf='slate',rc='47707f',dc=SEA,sign='heart',porch=True)
 bench(m,(-1.0,-1.75,.3));corner(m,1.95,-1.4)
@model('b02')
def _(m):
 house(m,2.5,2.2,2.0,1.3,c='6cb0a6',rf='tile',rc='d96f4e',dc='e8a53c',sign='fish',wins=(-.8,.8),chim=False)
 for i in range(5):m.box(PALE,(1.45,-.9+i*.42,.75+i*.36),(.44,.34,.07),b=.02);m.box(['d8635a',GOLD][i%2],(1.45,-.9+i*.42,.8+i*.36),(.36,.27,.05),b=.02)
 cattree(m,(-1.6,-1.2),1.5)
@model('b03')
def _(m):
 m.push((0,.55,0));house(m,3.5,1.7,1.35,1.0,c='e2a03e',rf='shake',rc=NAVY,dc='c44c42',sign='bone',wins=(-1.2,1.2),chim=False,side=False);m.pop();runs(m,-1.85,-.62,-1.75,-.35,1,['e2a03e']);runs(m,.62,1.85,-1.75,-.35,1,['5b9b9f'])
@model('b05')
def _(m):
 m.push((-.62,.35,0),(0,0,0),.86);house(m,2.8,2.4,1.7,1.35,c='e58fa0',rf='slate',rc='6a5a86',dc='fff3dd',sign='fish',wins=(-.85,.85));m.pop();catio(m,.72,1.92,-1.6,1.5);pawbed(m,(-1.4,-1.5,0),'b583c9',.8)
@model('b06')
def _(m):
 house(m,2.8,2.3,1.5,1.3,c='6fa9cf',rf='tile',rc='e8e0cd',dc=RED,sign='drop',chim=False,wins=(-.92,.92))
 tub(m,(1.7,-1.55,0),.95);laundry(m,(-2.1,-1.6),(-.75,-1.6));barrel(m,(-1.75,1.0,0),1,'5b8fb0')
@model('b07')
def _(m):
 house(m,3.3,2.5,1.75,1.3,c='f5eddb',tower=False,rf='tile',rc='3f8f95',dc='3f8f95',trim='7fc0bf',sign='cross',shut='7fc0bf',chim=False)
 m.box('f7f2e6',(0,0,3.45),(.7,.7,.5),b=.04)
 for d in((.44,.05,.15),(.15,.05,.44)):m.box('d2473c',(0,-.37,3.47),d)
 m.cyl('3f8f95',(0,0,3.88),.62,.4,.03,n=4,rot=(0,0,pi/4));bench(m,(1.35,-1.7,0),0,'7fc0bf');corner(m,-1.85,-1.4)
@model('b09')
def _(m):
 house(m,2.3,2.2,3.0,1.35,c='d9774c',rf='shake',rc='4b6f58',dc='fff3dd',sign='paw',wins=(-.76,.76),two=True,chim=True)
 for i in range(4):m.box(PALE,(-1.36,.7-i*.45,.9+i*.55),(.42,.42,.07),b=.02);m.cyl('d9bd8a',(-1.36,.7-i*.45,.45+i*.27),.05,.9+i*.55,n=7)
 cattree(m,(1.55,-1.2),2.2)
@model('b10')
def _(m):
 m.push((-1.15,.1,0));house(m,3.3,2.6,1.6,1.7,wall='boards',c='b83c31',rf='slate',rc='56616b',shape='barn',dc='fff3dd',sign='bone',chim=False,side=False);m.pop();runs(m,.75,2.9,-1.75,1.45,2,['e2a03e','5b9b9f']);barrel(m,(-2.75,-1.55,0));bench(m,(-2.0,-1.7,0))
@model('b11')
def _(m):
 house(m,3.0,2.4,1.5,1.4,wall='stone',c='b5a78f',rf='shake',rc='a9563c',dc='5f9440',sign='cup',chim=False)
 chimney(m,(1.35,.55,1.4),2.4);pot(m,(1.75,-1.55,0));crate(m,(-1.8,-1.4,0),.42,'e87b35',.2);crate(m,(-1.45,-1.85,0),.36,'7eb04b',-.2);crate(m,(-1.78,-1.4,.42),.34,'e8505b',.5)
@model('b14')
def _(m):
 m.push((-1.2,.1,0));house(m,3.1,2.4,1.45,1.25,wall='logs',c='9c6a42',rf='turf',dc='4b6f8a',sign='moon',chim=True,side=False);m.pop();runs(m,.72,2.9,-1.6,1.45,2,['9c6a42','7e8f6a']);corner(m,-2.7,-1.4);pawbed(m,(-2.1,-1.7,0),'4b6f8a',.9);lantern(m,(.35,-1.75),1.2)
@model('b15')
def _(m):
 house(m,3.7,2.5,1.6,1.35,c='f0c04d',rf='tile',rc='b9503d',dc=NAVY,sign='heart',porch=True,wins=(-1.2,1.2))
 crate(m,(-1.35,-1.75,.3),.36,'e8606a');crate(m,(1.35,-1.75,.3),.36,'9ccc58',.3)
@model('b16')
def _(m):
 house(m,3.2,2.5,1.65,1.45,c='c98aa8',rf='tile',rc='7d5a8a',dc='fff3dd',sign='heart',dormer=True,shut='fff3dd')
 for x,k in((1.55,.42),(2.0,.3)):
  m.cyl('c79b62',(x,-1.6-k*.3,.1),k*.8,.2,k,n=14);m.cyl('fff3dd',(x,-1.6-k*.3,.19),k*.85,.07,n=14)
 corner(m,-1.85,-1.45)
@model('b21')
def _(m):
 house(m,3.3,2.5,1.5,1.25,wall='logs',c='b47f4d',rf='turf',dc='c44c42',sign='heart',side=False,door_x=.0)
 ramp(m,0,-1.62);bench(m,(1.35,-1.75,0),0,'c97b4a');corner(m,-1.85,-1.45);lantern(m,(-1.2,-1.9),1.1)
@model('b23')
def _(m):
 house(m,3.7,2.6,1.7,1.8,c='a93a31',rf='shake',rc='7e4a35',shape='barn',dc='fff3dd',sign='star',wins=(-1.2,1.2),chim=False)
 for i,x in enumerate((-1.6,1.6)):
  for k in range(12):a=k*pi/6;m.ball([GOLD,'e8606a'][k%2],(x+cos(a)*.36,-1.75,.62+sin(a)*.36),.085,n=6,m=4)
  m.cyl(OAK,(x,-1.75,.13),.05,.26,n=6)
@model('b24')
def _(m):
 house(m,3.1,2.4,1.7,1.25,c='e6efe6',rf='slate',rc='5b9c8c',trim='5b9c8c',dc='e8a53c',sign='cross',chim=False)
 ramp(m,0,-1.58);m.ball('e8606a',(1.6,-1.5,.3),.3,n=14,m=9);m.ball('6bb0b8',(-1.55,-1.6,.22),.22,n=12,m=8)
 for i in range(3):m.box(GOLD,(-1.75+i*.42,-1.95,.18),(.05,.4,.05));[m.box(CREAM,(-1.75+i*.42,-1.95+s*.2,.1),(.05,.05,.2)) for s in(-1,1)]
@model('b26')
def _(m):
 house(m,3.0,2.4,1.65,1.4,c='a78bc4',rf='tile',rc='e08a4b',dc='fff3dd',sign='drop',shut='fff3dd',chim=False)
 for i in range(6):a=i*pi/5;m.ball(['e8606a','fff3dd'][i%2],(-1.35+i*.54,-1.65,1.85+.08*sin(a)),(.28,.3,.12),n=8,m=5)
 tub(m,(1.7,-1.6,0),.8);corner(m,-1.8,-1.45)
@model('b27')
def _(m):
 house(m,3.1,2.4,2.75,1.35,c='f2d07a',rf='tile',rc='a8483a',dc='3d8c93',sign='moon',two=True,shut='3d8c93')
 m.box(PALE,(0,-1.55,1.95),(1.6,.7,.1),b=.02)
 for i in range(9):m.box(CREAM,(-.76+i*.19,-1.87,2.2),(.045,.045,.45))
 m.box(CREAM,(0,-1.87,2.44),(1.66,.08,.06));[m.cyl(CREAM,(x,-1.82,1),.055,1.9,n=8) for x in(-.74,.74)]
 corner(m,-1.8,-1.4);corner(m,1.8,-1.4)
@model('b36')
def _(m):
 house(m,3.3,2.5,1.9,1.4,wall='stone',c='a8b0b0',rf='slate',rc='35586e',dc='a8483a',sign='book',chim=True)
 books(m,(1.75,-1.5,0));bench(m,(-1.35,-1.75,0));lantern(m,(.75,-1.85),1.2)
@model('b37')
def _(m):
 house(m,3.0,2.4,1.7,1.35,c='fff0d4',rf='tile',rc='4c9aa0',dc='e8606a',trim='e8a53c',sign='star',chim=False)
 for i,c in enumerate(['e8606a','f5c242','4c9aa0','b583c9','7eb04b','f08a4b']):m.ball(c,(R.uniform(-1.3,1.3),-1.26,R.uniform(.5,1.6)),(.16,.03,.13),n=9,m=5)
 m.push((1.7,-1.5,0),(0,0,-.3));[m.cyl(OAK,(x,.1*abs(x)*3,.6),.035,1.3,rot=(.12,-x*.5,0),n=6) for x in(-.25,.25)];m.box('fffaf0',(0,-.08,.85),(.75,.05,.62));m.ball('e8606a',(-.1,-.12,.9),(.16,.02,.14));m.ball('4c9aa0',(.15,-.12,.75),(.12,.02,.1));m.pop()
 for i,c in enumerate(['e8606a',GOLD,'4c9aa0']):m.cyl('cfd6d6',(-1.5+i*.27,-1.65,.11),.1,.22,n=10);m.cyl(c,(-1.5+i*.27,-1.65,.22),.09,.02,n=10)
@model('b38')
def _(m):
 house(m,3.1,2.3,1.6,1.35,c='f4a7a0',rf='tile',rc='7c4a3a',dc='fff3dd',sign='cup',chim=True)
 for i in range(8):m.box(['fff3dd','d8635a'][i%2],(-1.4+i*.4,-1.5,1.78),(.39,.62,.05),rot=(.5,0,0))
 parasol(m,(-1.6,-1.9));parasol(m,(1.6,-1.9),'4c9aa0')
@model('b41')
def _(m):
 # A stabbur: the raised Norwegian storehouse.
 for x in(-1,0,1):
  for y in(-.8,.8):m.cyl(STONE,(x*1.15,y,.1),.26,.2,n=9);m.cyl(OAK,(x*1.15,y,.42),.14,.5,.17,n=9);m.cyl(STONE,(x*1.15,y,.7),.3,.09,n=10)
 q=curve(1.75,1.3,.2,'gable');walls(m,2.7,2.0,.78,1.15,'logs','8a5a38');m.box('7a4c30',(0,0,2.0),(3.4,2.6,.16),b=.03)
 walls(m,3.3,2.5,2.05,.85,'boards','7e4e31','a5714a',curve(1.65,1.3,.2,'gable'));roof(m,3.3,2.5,2.9,1.3,'turf',trim='a5714a')
 door(m,0,-1.1,'c44c42',.95,.62,'a5714a',.86);window(m,-.9,2.5,-1.29,.5,.45,'a5714a',False);window(m,.9,2.5,-1.29,.5,.45,'a5714a',False)
 for i in range(4):m.box(PALE,(0,-1.45-i*.2,.68-i*.18),(.9,.24,.08),b=.02)
 crate(m,(1.7,-1.55,0),.44,None,.2);crate(m,(1.72,-1.55,.44),.36,'e8a53c',-.2);barrel(m,(-1.7,-1.5,0))
@model('b43')
def _(m):
 house(m,3.5,2.5,1.7,1.35,c='fbf3e0',tower=False,rf='tile',rc='c9573f',dc=NAVY,sign='book',shut=NAVY,chim=False)
 m.box('fbf3e0',(0,-.3,3.55),(.95,.95,1.3),b=.03);m.cyl(NAVY,(0,-.3,4.55),.8,.85,.03,n=4,rot=(0,0,pi/4));m.ball(GOLD,(0,-.3,5.02),.08)
 m.box('4b3a30',(0,-.8,3.75),(.5,.05,.6));m.cyl(GOLD,(0,-.82,3.72),.2,.3,.1,n=12);bunting(m,(-1.75,-1.75,1.6),(1.75,-1.75,1.6))
 for x in(-1.75,1.75):m.cyl(CREAM,(x,-1.75,.85),.045,1.7,n=7)
# ---------------------------------------------------------------- outdoor places
def soil(m,x,y,w,d,plant,rows=3):
 m.box('7b4e34',(x,y,.05),(w,d,.1),b=.03)
 for r in range(rows):
  yy=y-d/2+d*(r+.5)/rows;m.cyl('8a5a3c',(x,yy,.09),.1,w-.1,rot=(0,pi/2,0),n=7)
  for i in range(int(w/.24)):plant(m,(x-w/2+.16+i*.24,yy,.14),i)
def lav(m,p,i):
 for k in range(4):
  a=k*1.57+i;m.cyl('6f9450',(p[0]+cos(a)*.04,p[1]+sin(a)*.04,p[2]+.1),.012,.22,rot=(sin(a)*-.25,cos(a)*.25,0),n=4);m.ball('9a7bc8',(p[0]+cos(a)*.075,p[1]+sin(a)*.075,p[2]+.25),(.03,.03,.075),n=6,m=4,jit=.15)
def cabbage(m,p,i):
 m.ball('8fc25a',(p[0],p[1],p[2]+.05),(.1,.1,.085),n=8,m=5,rough=.1)
 for k in range(5):a=k*1.257;m.ball('5fa045',(p[0]+cos(a)*.08,p[1]+sin(a)*.08,p[2]+.03),(.075,.06,.04),rot=(0,0,a),n=6,m=3)
def daisy(m,p,i):flower(m,p,FLOWERS[i%5],1.1);tuft(m,p,.6,n=3)
def arch(m,p,h=1.7,w=1.2,c=CREAM,vine=True):
 for s in(-1,1):m.box(c,(p[0]+s*w/2,p[1],h*.42),(.09,.22,h*.84),b=.01)
 for i in range(9):a=pi*i/8;m.box(c,(p[0]+cos(a)*w/2,p[1],h*.82+sin(a)*w*.38),(.2,.22,.07),rot=(0,-a+pi/2,0),jit=.03)
 if vine:
  for i in range(22):a=pi*R.random();m.ball(LEAF,(p[0]+cos(a)*w/2,p[1]+R.uniform(-.12,.12),h*.86+sin(a)*w*.38),R.uniform(.07,.12),n=6,m=4,rough=.1,jit=.15);m.ball(R.choice(FLOWERS[:4]),(p[0]+cos(a)*w/2,p[1]-.14,h*.9+sin(a)*w*.38),.045,n=5,m=3)
def pond(m,p,rx,ry):
 m.cyl('4aa9b8',(p[0],p[1],.03),1,.05,n=20);n=len(m.v)
 for k in range(-40,0):v=m.v[k]
 for i in range(18):a=i*pi/9;m.ball(STONE,(p[0]+cos(a)*rx,p[1]+sin(a)*ry,.07),(.17,.15,.12),n=7,m=4,rough=.13,jit=.13)
 for x,y in((.3,.1),(-.35,-.15)):m.cyl('6aa84f',(p[0]+x,p[1]+y,.065),.13,.02,n=9);m.ball('f6b7c6',(p[0]+x,p[1]+y,.1),(.05,.05,.04),n=6,m=4)
@model('b08')
def _(m):
 soil(m,-1.05,.55,1.6,1.1,lav);soil(m,1.05,.55,1.6,1.1,daisy);soil(m,-1.05,-.75,1.6,.75,daisy,2);soil(m,1.05,-.75,1.6,.75,lav,2)
 arch(m,(0,-1.35));path(m,[(0,-1.1+i*.4) for i in range(6)]);icon(m,'bone',(0,-1.5,2.25),.75);picket(m,(-1.95,1.3),(1.95,1.3))
 for s in(-1,1):picket(m,(s*1.95,-1.3),(s*1.95,1.3));picket(m,(s*.75,-1.3),(s*1.95,-1.3))
 grand(m,[(-1.95,-1.45),(-.95,-1.45)],[(-1.75,1.5),(1.75,1.5)]);grand(m,[(.95,-1.45),(1.95,-1.45)])
@model('b30')
def _(m):
 lawn(m,5.7,3.7);m.push((-1.87,-.02,.04));pond(m,(0,0),.80,1.12);m.pop();path(m,[(.35+.08*sin(i*2),-1.55+i*.36) for i in range(4)],.2)
 for x,c,rc in((-.30,'c9573f',NAVY),(.98,'e2a03e','b34a38'),(2.24,'5b9b9f','6a5a86')):kennel(m,(x,1.12,.06),0,c,rc,1.24);bowl(m,(x+.63,.55,.06),{'c9573f':'f0b23c','e2a03e':'5b9b9f','5b9b9f':'e8606a'}[c]) if x<2 else None
 gate(m,(.35,-1.85));rail(m,(-2.85,1.85),(2.85,1.85));rail(m,(-2.85,-1.85),(-2.85,1.85));rail(m,(2.85,-1.85),(2.85,1.85));bed(m,-1.7,-1.68,1.9,.32);bed(m,1.95,-1.68,1.5,.28);pawbed(m,(2.05,-.98,.05),'e2a03e',1.45)
 [bush(m,(x,y,.04),k,berry=b) for x,y,b,k in((-2.5,1.5,'e8505b',.8),(-2.6,-1.25,'b583c9',.5))];m.cyl('8a5a38',(-1.45,1.5,.2),.17,.9,rot=(0,pi/2,.15),n=12)
 for x,y in((-.72,-1.42),(-.62,-1.25),(-.86,-1.3)):m.cyl('fff3dd',(x,y,.14),.04,.17,n=7);m.ball('d2473c',(x,y,.24),(.11,.11,.07),n=9,m=5)
 grand(m,[(-2.85,-2.0),(-.42,-2.0)]);grand(m,[(1.12,-2.0),(2.85,-2.0)])
@model('b31')
def _(m):
 for i in range(5):
  a=i*1.257+.3;m.push((cos(a)*1.25,sin(a)*.95,0),(0,0,a));m.box(OAK,(0,0,.18),(.62,.8,.36),b=.03);[lav(m,(x,y,.33),j) if i%2 else daisy(m,(x,y,.33),i) for j,(x,y) in enumerate(((-.16,-.25),(.16,-.25),(-.16,0),(.16,0),(-.16,.25),(.16,.25)))];m.pop()
 m.cyl(STONE,(0,0,.2),.35,.4,.28,n=12);m.cyl(STONE,(0,0,.45),.5,.12,.55,n=14);m.cyl('7fd0dc',(0,0,.51),.47,.03,n=14);m.ball('7fd0dc',(0,0,.62),(.09,.09,.16));icon(m,'leaf',(0,-1.6,.85),.7);m.cyl(OAK,(0,-1.56,.35),.04,.7,n=6)
 grand(m,[(-1.8,-1.5),(-.9,-1.75)],[(.75,-1.6),(1.75,-1.2)])
@model('b48')
def _(m):
 lawn(m,5.7,3.7);m.push((-1.3,.15,.04),(0,0,0),.95)
 for x in(-.9,.9):
  for y in(-.7,.7):m.cyl([CREAM,CREAM,WHITE][LUX-1],(x,y,.9),.07,1.6,n=9);LUX>1 and m.ball(GOLD if LUX>2 else 'e8505b',(x,y,1.62),.1,n=8,m=5)
 m.cyl(PALE,(0,0,.08),1.45,.16,n=8);n=8
 for i in range(n):
  for r in range(5):a=(i+.5)*2*pi/n;rr=1.5-r*.29;m.box(['d3654a','d3654a','c44c42'][LUX-1],(cos(a)*rr,sin(a)*rr,1.92+r*.2),(.36,rr*.79,.05),rot=(0,.58,a),b=.01,jit=.1)
 m.ball(GOLD,(0,0,2.98),[.1,.13,.17][LUX-1]);pawbed(m,(-.42,-.3,.16),'c9573f',1.25);pawbed(m,(.5,.25,.16),'4c9aa0',1.25);m.pop()
 [kennel(m,(.85+i*1.35,1.12,.06),0,['e2a03e','5b9b9f'][i],['b34a38',NAVY][i],1.3) for i in range(2)];bowl(m,(1.52,.62,.06))
 path(m,[(0,-1.6),(-.05,-1.25),(.3,-.9),(.75,-.6),(-.5,-1.35)],.2);pawbed(m,(2.15,-1.0,.05),'b583c9',1.45);m.ball('e8606a',(1.2,-1.3,.17),.12)
 for q in(-1,1):picket(m,(q*.62,-1.85),(q*2.85,-1.85));picket(m,(q*2.85,-1.85),(q*2.85,1.85))
 picket(m,(-2.85,1.85),(2.85,1.85));gate(m,(0,-1.85));bed(m,-2.45,-1.55,.7,.3)
 grand(m,[(-2.85,-1.98),(-.74,-1.98)],[(-2.5,1.5),(1.52,1.6)]);grand(m,[(.74,-1.98),(2.85,-1.98)])
def pen(m,c=None):
 rail(m,(-1.85,-1.3),(-.5,-1.3));rail(m,(.5,-1.3),(1.85,-1.3));rail(m,(-1.85,1.35),(1.85,1.35))
 for s in(-1,1):rail(m,(s*1.85,-1.3),(s*1.85,1.35))
# ---------------------------------------------------------------- open places where the animals live and play
# The lanes the animals walk here are in client/views/outing.gd: a thing that moves here has to move there too.
def lawn(m,w,d,p=(0,0)):
 """Mown grass in stripes with a low edge, so a yard is a place of its own."""
 n=max(3,round(w/.62));m.box('a87447',(p[0],p[1],.02),(w+.12,d+.12,.05),b=.02,jit=.02)
 for i in range(n):m.box(['8cc25c','9dcf6a'][i%2],(p[0]-w/2+w*(i+.5)/n,p[1],.045),(w/n,d,.04),jit=.02)
def pool(m,x,y,r,h=.24):
 """A round pool to jump into. A finer one has a fountain."""
 c=['4c9aa0','3f7f9a','f4efe6'][LUX-1];m.cyl(c,(x,y,h/2),r,h,n=26);m.cyl('9bdce8',(x,y,h+.004),r*.88,.02,n=26)
 for i in range(26):a=i*2*pi/26;m.ball(['fff3dd',GOLD][LUX>2] if i%2 else c,(x+cos(a)*r*.95,y+sin(a)*r*.95,h),(.085,.085,.06),n=7,m=4,jit=.02)
 for i in range(5):a=i*1.26+.4;m.cyl('d9f4f8',(x+cos(a)*r*.5,y+sin(a)*r*.5,h+.016),.05+.02*(i%3),.006,n=10)
 if LUX>1:
  m.cyl('f4efe6',(x,y+r*.72,h+.07),.09,.18,.06,n=12)
  for i in range(6):a=i*pi/3;[m.ball('e6f8fb',(x+cos(a)*(.05+k*.06),y+r*.72+sin(a)*(.05+k*.06),h+.34-(k-1)**2*.07),.028,n=5,m=3) for k in range(4)]
def gate(m,p,w=1.2,pw=.9):
 """The way in: an arch with the paw. Flowers climb it at level 2, gold on top at level 3."""
 arch(m,p,1.8,w,c=[CREAM,CREAM,WHITE][LUX-1],vine=LUX>1);plate(m,(p[0],p[1]-.16,1.72),pw)
 if LUX>2:
  for q in(-1,1):m.ball(GOLD,(p[0]+q*w/2,p[1]-.13,1.02),.06,n=9,m=6);m.ball(GOLD,(p[0]+q*w/2,p[1],.05),(.12,.17,.08),n=9,m=5)
  bone(m,(p[0],p[1],2.34),.62)
def grand(m,poles,flowers=()):
 """What a finer yard has more of. poles: where lamps and pennants stand. flowers: where pots stand."""
 if LUX>1:
  for x,y in poles:lantern(m,(x,y),1.35)
  for x,y in flowers:m.cyl(['','b5653f','f4efe6'][LUX-1],(x,y,.15),.15,.3,.2,n=12);bush(m,(x,y,.26),.62,berry=['e8505b','f5c242','b583c9'][int(abs(x)*7+abs(y)*3)%3],n=5)
  for a,b in zip(poles,poles[1:]):
   if abs(a[1]-b[1])<.05:bunting(m,(a[0],a[1],1.38),(b[0],b[1],1.38),.24)
 if LUX>2:
  for x,y in poles:m.ball(GOLD,(x,y,1.68),.075,n=10,m=7)
  for x,y in flowers:m.cyl(GOLD,(x,y,.29),.205,.03,n=14)
def hurdle_(m,x,y,c,w=1.0,h=.34):
 for q in(-1,1):m.cyl(CREAM,(x+q*w/2,y,.27),.045,.54,n=8);m.ball(GOLD if LUX>2 else c,(x+q*w/2,y,.56),.065,n=8,m=5)
 for i in range(5):m.cyl(c if i%2==0 else 'fff3dd',(x-w/2+w*(i+.5)/5,y,h),.035,w/5,rot=(0,pi/2,0),n=8,jit=.02)
def posts_(m,pts,c):
 for i,(x,y) in enumerate(pts):m.cyl(CREAM,(x,y,.42),.035,.84,n=8);m.cyl(c[i%len(c)],(x,y,.5),.042,.26,n=8);m.ball(c[i%len(c)],(x,y,.87),.06,n=9,m=6)
@model('b18')
def _(m):
 lawn(m,3.7,3.7);c='a87447' if LUX<3 else 'c98f4e'
 for q in(-1,1):rail(m,(q*.62,-1.85),(q*1.85,-1.85),c);rail(m,(q*1.85,-1.85),(q*1.85,1.85),c)
 rail(m,(-1.85,1.85),(1.85,1.85),c);gate(m,(0,-1.85));kennel(m,(1.12,1.18,.06),0,['e2a03e','e2a03e','ecc07a'][LUX-1],k=1.3);bowl(m,(.32,1.5,.06))
 pool(m,1.08,-.92,.62);hurdle_(m,-1.1,-.62,'e8606a');hurdle_(m,-1.1,.62,GOLD)
 m.cyl('a87447',(-.35,1.35,.16),.3,.2,n=16);m.cyl('e0bd8a',(-.35,1.35,.27),.25,.02,n=16);[m.ball(q,(x,y,.31),.085,n=9,m=6) for q,x,y in(('e8606a',-.45,1.3),('f5c242',-.25,1.3),('6bb0b8',-.35,1.45))]
 bone(m,(-1.5,1.55,.11),.42,(0,0,.5));tuft(m,(1.65,.15,.05),.9);flower(m,(1.62,.32,.05));flower(m,(-1.66,-1.6,.05),'f5c242')
 grand(m,[(-1.85,-1.98),(-.74,-1.98)]);grand(m,[(.74,-1.98),(1.85,-1.98)])
@model('b20')
def _(m):
 lawn(m,5.7,3.7);path(m,[(0,-1.6+i*.38) for i in range(5)],.2)
 for q in(-1,1):picket(m,(q*.62,-1.85),(q*2.85,-1.85));picket(m,(q*2.85,-1.85),(q*2.85,1.85))
 picket(m,(-2.85,1.85),(2.85,1.85));gate(m,(0,-1.85))
 for x,c,rc,d in((-1.95,'e2a03e','b34a38','e8606a'),(0,'5b9b9f',NAVY,'f0b23c'),(1.95,'c98aa8','6a5a86','5b9b9f')):
  kennel(m,(x,1.05,.06),0,c,rc,1.42);plate(m,(x,.33,1.02),.46);bowl(m,(x+.72,.5,.06),d)
 for x in(-.98,.98):bed(m,x,1.5,.52,.34)
 pawbed(m,(-1.95,-1.0,.05),'d8635a',1.55);m.ball('f5c242',(-1.05,-1.45,.17),.12);bone(m,(-2.5,-.2,.11),.4,(0,0,.7));pool(m,1.9,-.98,.64)
 grand(m,[(-2.85,-1.98),(-.74,-1.98)],[(-2.55,1.5),(2.55,1.5)]);grand(m,[(.74,-1.98),(2.85,-1.98)])
@model('b39')
def _(m):
 m.push((-1.3,.2,0),(0,0,0),.95);house(m,3.0,2.3,1.5,1.3,c='c98aa8',rf='tile',rc='7d5a8a',dc='fff3dd',sign='heart',chim=False,side=False);m.pop()
 lawn(m,2.3,3.2,(1.7,0));picket(m,(1.25,-1.6),(2.85,-1.6));picket(m,(.55,1.6),(2.85,1.6));picket(m,(2.85,-1.6),(2.85,1.6));kennel(m,(1.12,.92,.06),.08,'e58fa0','6a5a86',1.12);kennel(m,(2.22,.95,.06),-.08,'e58fa0','6a5a86',.95);pawbed(m,(2.2,-.85,.05),'e58fa0',1.4);m.ball('f5c242',(1.35,-1.25,.17),.11);grand(m,[(1.25,-1.72),(2.85,-1.72)]);bush(m,(-2.75,-1.3,0),.85,berry='e8505b')
@model('b42')
def _(m):
 lawn(m,3.7,3.7);m.cyl('e0c183',(0,0,.055),1.82,.05,n=30,jit=.02);rail(m,(-1.85,1.85),(1.85,1.85))
 # An A-frame across the middle, poles to weave through behind it, stumps and a small trampoline in front.
 for i in range(7):m.box(GOLD,(-1.38+i*.17,.30,.10+i*.066),(.18,.72,.05),rot=(0,-.37,0),jit=.04)
 m.box(PALE,(.0,.30,.545),(.46,.74,.07),b=.02)
 for i in range(7):m.box('e8606a',(.36+i*.17,.30,.50-i*.066),(.18,.72,.05),rot=(0,.37,0),jit=.04)
 for x in(-.2,.2):
  for y in(.02,.58):m.cyl(OAK,(x,y,.28),.045,.5,n=6)
 posts_(m,[(-1.2+i*.8,1.3) for i in range(4)],['e8606a',GOLD,'4c9aa0'])
 for (x,y,h),c in zip(((-1.32,-.62,.22),(-1.12,-1.12,.32),(-.62,-1.42,.42)),('4c9aa0','fff3dd','e8606a')):m.cyl('a87447',(x,y,h/2),.24,h,n=16);m.cyl(c,(x,y,h),.25,.05,n=16)
 m.cyl('4c9aa0',(1.05,-1.0,.20),.58,.06,n=26);m.cyl('2f3a40',(1.05,-1.0,.225),.47,.04,n=26);[m.cyl('3c4a50',(1.05+cos(a)*.48,-1.0+sin(a)*.48,.1),.035,.2,n=7) for a in(.8,2.4,3.9,5.5)]
 grand(m,[(-1.85,1.95),(0,1.95),(1.85,1.95)],[(-1.75,-1.75),(1.75,-1.75)])
 if LUX>2:gate(m,(.28,-1.85),1.1,.8)
@model('b12')
def _(m):
 for i in range(16):m.box(PALE,(-1.6+i*.214,0,.25),(.2,2.2,.07),jit=.1)
 m.box(OAK,(0,0,.12),(3.3,2.1,.22));m.box('4b3a6b',(0,.95,1.3),(3.0,.1,2.0));
 for i in range(13):x=-1.7+i*.283;m.box('d8635a',(x,.8,1.35),(.16,.12+.05*(i%2),2.1),b=.03) if abs(x)>.95 else None
 m.ball('fff3dd',(0,.86,1.45),(.75,.05,.62),n=16,m=9);icon(m,'heart',(0,.8,1.45),1.25)
 for s in(-1,1):m.cyl(CREAM,(s*1.55,-.9,1.2),.06,2.2,n=8)
 bunting(m,(-1.55,-.9,2.25),(1.55,-.9,2.25),.35)
 # Tripod camera, wood and brass.
 for a in(0,2.1,4.2):m.cyl(OAK,(.9+cos(a)*.16,-1.5+sin(a)*.16,.35),.022,.75,rot=(sin(a)*.42,-cos(a)*.42,0),n=5)
 m.box('6a4330',(.9,-1.5,.82),(.34,.26,.26),b=.03);m.cyl(GOLD,(.9,-1.32,.82),.09,.14,rot=(pi/2,0,0),n=10);m.cyl('d8635a',(0,-.2,.34),.4,.1,n=16)
 grand(m,[(-1.8,-1.25),(1.8,-1.25)],[(-1.45,-1.45),(1.5,-1.45)])
@model('b45')
def _(m):
 # A midsummer pole over a round dance floor.
 m.cyl(PALE,(0,0,.12),1.7,.24,n=16);[m.box(OAK,(0,-1.5+i*.3,.245),(2*math.sqrt(max(.05,2.8-(-1.5+i*.3)**2)),.02,.012)) for i in range(11)]
 m.cyl('d9bd8a',(0,0,2.1),.07,4,n=9)
 for i in range(30):z=.6+i*.11;m.ball(LEAF,(cos(i*1.9)*.08,sin(i*1.9)*.08,z),.1,n=6,m=4,jit=.16)
 m.cyl('d9bd8a',(0,0,3.35),.05,1.7,rot=(0,pi/2,0),n=7)
 for i in range(24):m.ball(LEAF,(-.85+i*.074,0,3.38),.085,n=6,m=4,jit=.16)
 for s in(-1,1):
  for i in range(16):a=i*pi/8;m.ball(R.choice(FLOWERS) if i%2 else LEAF,(s*.62+cos(a)*.25,0,3.0+sin(a)*.25),.07,n=6,m=4)
  bunting(m,(0,0,3.9),(s*1.75,-1.1,1.3),.15);m.cyl(CREAM,(s*1.75,-1.1,.65),.045,1.3,n=6);crate(m,(s*1.75,1.0,0),.42,['e8606a','f5c242'][s>0])
 grand(m,[(-1.8,-1.55),(-.75,-1.85)],[(.75,-1.75),(1.75,-1.35)])
@model('b13')
def _(m):van(m,'e8dcc0','c44c42');trim(m)
@model('b32')
def _(m):van(m,'fbf6ea','3f8f95',True);trim(m)
def trim(m):
 """A finer car: a rack with bags and lamps, then gold along the sides and round the wheels."""
 if LUX>1:
  for q in(-1,1):m.box(CREAM if LUX<3 else GOLD,(-.45,q*.705,.83),(2.36,.03,.06));m.ball('ffe69a',(1.12,q*.4,1.58),.09,n=10,m=7)
  m.box('3f7f86',(-.05,.18,1.8),(.55,.42,.24),b=.05);m.box('e8a03c',(-.95,-.1,1.79),(.5,.6,.2),b=.05);bowl(m,(-1.95,-.85,.0))
 if LUX>2:
  for x in(-1.05,1.0):
   for q in(-1,1):m.cyl(GOLD,(x,q*.80,.33),.12,.03,rot=(pi/2,0,0),n=12)
  bunting(m,(-1.6,-.72,1.62),(.7,-.72,1.55),.16);m.box(GOLD,(1.63,0,.42),(.05,1.2,.05),b=.01)
def van(m,c,s,med=False):
 for q in(-1,1):m.box('b98d5e',(0,q*.55,.02),(3.9,.4,.05),b=.02)
 m.box(c,(-.45,0,1.0),(2.3,1.35,1.25),b=.16);m.box(s,(-.45,0,.6),(2.33,1.39,.42),b=.1);m.box(s,(1.05,0,.68),(1.0,1.3,.62),b=.14);m.box(c,(.8,0,1.2),(.6,1.24,.62),b=.12)
 m.box('a9dbe6',(1.09,0,1.22),(.1,1.0,.42),rot=(0,-.25,0));[m.box('a9dbe6',(.82,q*.62,1.24),(.42,.05,.36),b=.02) for q in(-1,1)]
 for x in(-1.05,1.0):
  for q in(-1,1):m.cyl('2f3a40',(x,q*.66,.33),.33,.22,rot=(pi/2,0,0),n=16);m.cyl(CREAM,(x,q*.775,.33),.17,.04,rot=(pi/2,0,0),n=12);m.box(s,(x,q*.68,.62),(.85,.2,.12),b=.05)
 for q in(-1,1):m.cyl('ffe69a',(1.56,q*.42,.72),.12,.07,rot=(0,pi/2,0),n=10)
 m.box('cfd3cf',(1.6,0,.42),(.1,1.35,.13),b=.03);m.push((-.45,-.7,1.15),(0,0,0),.95);icon(m,'cross' if med else 'paw',(0,0,0));m.pop()
 for i in(-1,1):m.box(OAK,(-.45,i*.55,1.68),(2.1,.05,.05))
 if med:m.box('d2473c',(-.45,0,1.78),(.5,.18,.2),b=.05);m.box('fff3dd',(-1.75,0,.5),(.35,1.1,.06),b=.02)
 else:crate(m,(-.95,0,1.63),.44);m.cyl('6bb0b8',(-.2,0,1.76),.13,.9,rot=(pi/2,0,0),n=10);m.cyl('e8606a',(.1,0,1.76),.13,.8,rot=(pi/2,0,0),n=10)
def canopy(m,rc,k='shake',w=3.0,d=2.2,h=1.7):
 for x in(-1,1):
  for y in(-1,1):
   m.cyl(OAK,(x*w*.44,y*d*.42,h/2),.08,h,.07,n=8);m.cyl(STONE,(x*w*.44,y*d*.42,.06),.15,.14,n=8);m.box(OAK,(x*w*.36,y*d*.42,h-.2),(.42,.07,.07),rot=(0,x*.8,0))
 q=curve(w/2,.95,.15,'gable');roof(m,w,d,h,.95,k,rc,.15,over=.2)
 for y in(-1,1):m.box(OAK,(0,y*d*.42,h),(w*.96,.12,.12),b=.02)
@model('b19')
def _(m):
 canopy(m,'4c8f8a');m.box(PALE,(0,.35,.62),(2.0,.75,.1),b=.02);[m.box(OAK,(x,y,.3),(.09,.09,.6)) for x in(-.9,.9) for y in(.08,.62)]
 for i,c in enumerate(['e8606a',GOLD,'4c9aa0','b583c9']):m.ball(c,(-.75+i*.35,.35,.8),.13,n=9,m=6)
 bone(m,(.7,.3,.76),.5);crate(m,(-1.0,-.85,0),.48,'e8606a',.2);crate(m,(1.05,-.85,0),.42,'f5c242',-.3);m.cyl('9b6239',(.1,-.7,.2),.2,.4,n=10);m.cyl('d5dadb',(.1,-.7,.45),.1,.14,n=8)
@model('b34')
def _(m):
 canopy(m,'5b86b8','slate',3.2,2.3);bench(m,(-.75,.55,0));pond(m,(.75,-.2),.55,.5) if False else None
 for x,y,r in((.75,-.1,.5),(-.3,-.75,.3),(1.25,-1.15,.28)):m.cyl('8fd0de',(x,y,.015),r,.03,n=14)
 for i,c in enumerate((GOLD,'e8606a')):
  x=.55+i*.5;m.cyl(OAK,(x,.75,.55),.02,1.1,n=5)
  for k in range(8):a=k*pi/4;b=a+pi/4;m.add([(0,0,.22),(cos(a)*.36,sin(a)*.36,0),(cos(b)*.36,sin(b)*.36,0),(0,0,.18)],[(0,1,2),(3,2,1),(0,3,1),(0,2,3)],c,(x,.75,1.05))
 for i in range(3):m.box(GOLD,(-1.2+i*.28,.95,.14),(.16,.3,.28),b=.05)
@model('b46')
def _(m):
 canopy(m,'c9573f','tile',3.2,2.2);m.box('8f887a',(-.7,.5,.4),(1.3,.65,.8));[m.box(STONE,(-1.25+i*.26,.16,z),(.24,.08,.18),b=.03,jit=.13) for i in range(5) for z in(.1,.3,.5,.7)]
 m.cyl('ff9a3c',(-.7,.12,.35),.2,.06,rot=(pi/2,0,0),n=10);chimney(m,(-1.0,.65,.8),2.2);m.cyl('4a4f55',(-.45,.45,.95),.22,.26,n=12)
 m.box(PALE,(.8,-.3,.6),(1.2,.7,.08),b=.02);[m.box(OAK,(x,y,.3),(.07,.07,.6)) for x in(.3,1.3) for y in(-.55,-.05)];[m.cyl('fff3dd',(.5+i*.32,-.3,.67),.12,.04,n=12) for i in range(3)];crate(m,(-1.2,-.9,0),.42,'7eb04b',.3);crate(m,(-.7,-1.0,0),.38,'e8505b',-.2)
@model('b22')
def _(m):
 for i in range(16):
  t=i/15;x=-1.7+3.4*t;y=.35*sin(t*5);m.cyl(['e8606a','fff3dd',GOLD,'fff3dd','4c9aa0','fff3dd'][i%6],(x,y,.46),.46,.25,rot=(0,pi/2,.6*cos(t*5)),n=16)
 m.cyl('3a2a22',(-1.84,0,.46),.36,.05,rot=(0,pi/2,.6),n=14);m.cyl('3a2a22',(1.84,.35*sin(5),.46),.36,.05,rot=(0,pi/2,.17),n=14)
 cattree(m,(-.6,1.0),1.7);cattree(m,(1.1,1.05),1.3);m.ball('b583c9',(.4,-.9,.14),.14);bush(m,(-1.5,-1.0,0),.85,berry='f5c242')
 grand(m,[(-1.75,-1.35),(1.75,-1.35)],[(-.6,-1.35),(.75,-1.35)])
@model('b28')
def _(m):trail(m,'paw')
@model('b44')
def _(m):
 trail(m,'moon');[lantern(m,p,1.2) for p in((-1.5,-.7),(1.5,-.7),(-1.3,.95),(1.35,.9))]
 grand(m,[],[(-.45,-1.7),(.9,-1.7)])
def trail(m,k):
 if LUX>1:grand(m,[(-1.05,-1.35),(1.05,-1.35)])
 path(m,[(sin(i*.8)*.6,-1.4+i*.4) for i in range(8)],.26)
 for s in(-1,1):m.cyl(OAK,(s*.85,-1.1,1.0),.1,2,.08,n=8);m.ball(STONE,(s*.85,-1.1,.08),(.2,.2,.13),rough=.1)
 m.box(PALE,(0,-1.1,1.95),(2.2,.14,.36),b=.03);[m.cyl('d9bd8a',(s*.85,-1.1,1.75),.12,.12,n=8) for s in(-1,1)];icon(m,k,(0,-1.2,1.98),.8)
 m.cyl('8a5a38',(-1.2,.3,.22),.22,1.1,rot=(0,pi/2,.7),n=12);m.cyl('d9bd8a',(-1.61,-.05,.22),.17,.02,rot=(0,pi/2,.7),n=12)
 for x,y in((1.3,.4),(1.5,.2),(1.15,.1)):m.cyl('fff3dd',(x,y,.09),.045,.18,n=7);m.ball('d2473c',(x,y,.2),(.13,.13,.08),n=9,m=5)
 for x,y in((-1.5,1),(1.5,1.1),(1.6,-.7)):bush(m,(x,y,0),.9)
@model('b33')
def _(m):
 # Lookout tower with a stair and a flag.
 for x in(-1,1):
  for y in(-1,1):m.cyl(OAK,(x*.8,y*.8,1.5),.09,3.05,.075,rot=(y*.05,-x*.05,0),n=8)
 for z in(.9,1.8):
  for y in(-1,1):m.box(OAK,(0,y*.8,z),(1.8,.07,.07),rot=(0,.5,0));m.box(OAK,(0,y*.8,z),(1.8,.07,.07),rot=(0,-.5,0))
 for i in range(9):m.box(PALE,(-.88+i*.22,0,2.6),(.2,2.0,.08),jit=.1)
 for a in range(4):
  m.push((0,0,2.6),(0,0,a*pi/2));m.box(CREAM,(0,-.95,.5),(1.95,.06,.07));[m.box(CREAM,(-.9+i*.225,-.95,.27),(.05,.05,.5)) for i in range(9)];m.pop()
 for i in range(11):m.box(PALE,(1.55-.0*i,-1.2+i*.2,.15+i*.235),(.6,.24,.06),jit=.1)
 for s in(-1,1):m.box(OAK,(1.55+s*.3,-.15,1.35),(.06,3.35,.1),rot=(.866,0,0))
 for x in(-1,1):
  for y in(-1,1):m.cyl(OAK,(x*.8,y*.8,3.2),.06,1.2,n=7)
 for i in range(4):
  for r in range(4):a=i*pi/2;rr=1.05-r*.25;m.box('c9573f',(cos(a)*rr,sin(a)*rr,3.85+r*.2),(.36,rr*2+.1,.06),rot=(0,.65,a),b=.01,jit=.1)
 m.cyl(CREAM,(0,0,5.0),.03,1,n=6);m.box('d2473c',(.28,0,5.3),(.5,.025,.3));m.box(CREAM,(.28,0,5.3),(.5,.03,.09));m.box(CREAM,(.2,0,5.3),(.09,.03,.3));m.box(NAVY,(.28,0,5.3),(.5,.035,.045));m.box(NAVY,(.2,0,5.3),(.045,.035,.3))
@model('b29')
def _(m):
 footing(m,3.5,2.4,.4);m.box('6d4630',(0,0,.42),(3.2,2.1,.06))
 for i in range(14):x=-1.35+(i%7)*.45;y=-.6+(i//7)*1.2;bush(m,(x,y,.42),.9,R.choice(['5fa045','4f8a3c','8fc25a']),R.choice(['e8505b','f5c242',None,'b583c9']),4)
 W=CREAM
 for x in(-1.65,-.83,0,.83,1.65):
  for y in(-1.12,1.12):m.box(W,(x,y,1.05),(.08,.08,1.3))
  for s in(-1,1):m.box(W,(x,s*.58,2.0),(.07,1.34,.07),rot=(-s*.57,0,0))
 for y in(-1.12,1.12):
  for z in(.45,1.05,1.68):m.box(W,(0,y,z),(3.4,.07,.07))
 m.box(W,(0,0,2.36),(3.5,.12,.12),b=.02)
 for s in(-1,1):m.box(W,(0,s*.58,2.02),(3.4,.06,.06));[m.box('cdeef0',(-1.24+i*.83,s*.29*(1+2*j),2.2-.36*j),(.74,.62,.02),rot=(-s*.57,0,0)) for i in range(4) for j in range(1) if (i+(s>0))%2]
 for x in(-1.65,1.65):[m.box(W,(x,y,1.05),(.07,.07,1.3)) for y in(-.4,.4)];m.box(W,(x,0,1.68),(.07,2.2,.07))
 m.ball(GOLD,(1.7,0,2.5),.09);m.ball(GOLD,(-1.7,0,2.5),.09);bed(m,-1.1,-1.5,1.2,.3);bed(m,1.1,-1.5,1.2,.3)
@model('b49')
def _(m):
 walls(m,3.6,.35,0,1.75,'stone','c0b294');q=curve(.35,.35,.05,'gable')
 for s in(-1,1):
  for r in range(2):
   for i in range(13):m.box('c9573f',(-1.8+i*.3,s*(.12+r*.2),1.98-r*.13),(.285,.27,.05),rot=(s*-.6*-1,0,0),b=.012,jit=.13)
 for i in range(10):
  x=-1.4+(i%5)*.7;z=1.32-(i//5)*.68;m.push((x,-.25,z),(0,R.uniform(-.1,.1),0));m.box(['c79b62','8a5636',GOLD][i%3],(0,0,0),(.52,.06,.5),b=.02);m.box(['a9dbe6','cfe6a8','ffe1a8','f6c4c4'][i%4],(0,-.03,0),(.4,.04,.38));m.ball(['c9763f','778293','35333b','e3c6a1'][i%4],(0,-.055,-.05),(.12,.02,.11),n=9,m=6);[m.ball(['8a4522','404458','26242b','58372e'][i%4],(q*.1,-.055,.05),(.045,.02,.06),n=6,m=4) for q in(-1,1)];m.pop()
 bench(m,(0,-1.25,0));bed(m,-1.4,-.7,.9,.3);bed(m,1.4,-.7,.9,.3);lantern(m,(-1.95,-.9));lantern(m,(1.95,-.9))
@model('b50',dark=.5)
def _(m):
 for i in range(26):a=i*2.4;r=.35+i*.05;m.ball(R.choice([STONE,'8f887a','b8ad98']),(cos(a)*r,sin(a)*r,.12),(R.uniform(.3,.5),R.uniform(.3,.45),R.uniform(.22,.4)),n=8,m=5,rough=.14,jit=.12,smooth=False)
 for i in range(8):r=.88-i*.06;m.cyl(['c23f33','fbf3e0'][i%2],(0,0,.65+i*.62),r,.62,r-.06,n=20)
 for z,r in((.42,1.0),(5.38,.62)):m.cyl(CREAM,(0,0,z),r,.16,n=20)
 m.cyl('3c4a50',(0,0,5.5),.66,.06,n=20)
 for i in range(14):a=i*pi/7;m.cyl(CREAM,(cos(a)*.62,sin(a)*.62,5.72),.02,.42,n=5);b=a+pi/7;m.box(CREAM,(cos(a+pi/14)*.61,sin(a+pi/14)*.61,5.92),(.03,.29,.03),rot=(0,0,a+pi/14))
 m.cyl('ffe08a',(0,0,5.85),.34,.66,n=12);[m.cyl(CREAM,(cos(i*pi/4)*.36,sin(i*pi/4)*.36,5.85),.025,.7,n=5) for i in range(8)]
 m.cyl('c23f33',(0,0,6.45),.56,.6,.04,n=16);m.ball(GOLD,(0,0,6.8),.1);door(m,0,-.83,NAVY,1.0,.5,CREAM,.3)
 for a,z in((-.6,2.3),(.5,3.5)):m.push((sin(a)*.76,-cos(a)*.76,z),(0,0,a));window(m,0,0,0,.3,.4,CREAM,False);m.pop()
 m.push((1.75,.55,0),(0,0,-.2),.62);house(m,2.6,2.1,1.4,1.1,c='fbf3e0',rf='tile',rc='c23f33',dc=NAVY,sign=None,chim=True,wins=(-.8,.8));m.pop()
def quay(m,house_=None):
 if LUX>1:
  for q in(-1,1):lantern(m,(q*1.0,1.72),1.55);m.cyl(['','b5653f','f4efe6'][LUX-1],(q*.98,-1.45,.29),.14,.28,.18,n=12);bush(m,(q*.98,-1.45,.4),.58,berry='e8505b',n=5)
  bunting(m,(-1.0,1.72,1.6),(1.0,1.72,1.6),.22)
  if LUX>2:[m.ball(GOLD,(q*1.0,1.72,1.9),.08,n=10,m=7) for q in(-1,1)]
 for i in range(16):m.box(PALE,(0,2.2-i*.33,.1),(2.3+R.uniform(-.08,.08),.31,.09),rot=(0,0,R.uniform(-.015,.015)),jit=.12)
 for s in(-1,1):
  m.box(OAK,(s*.95,-.3,.02),(.14,5.1,.12))
  for i in range(4):m.cyl('7a4c30',(s*1.12,1.6-i*1.4,-.15),.11,1.5,.1,n=8);m.cyl(CREAM,(s*1.12,1.6-i*1.4,.62),.115,.05,n=8)
  m.rope('d9bd8a',(s*1.12,.2,.5),(s*1.12,-1.2,.5),.18,.025);m.rope('d9bd8a',(s*1.12,-1.2,.5),(s*1.12,-2.6,.5),.18,.025)
 barrel(m,(-.75,-2.2,.14),.9);crate(m,(.75,-1.9,.14),.4,'9fc7d6',.2);lantern(m,(.8,-2.6),1.4)
@model('b25',ground=False)
def _(m):quay(m);rowboat(m,(2.1,-1.0,-.5),0,'e8606a');rowboat(m,(-2.2,-1.2,-.5),.1,'fff3dd',1.1,True);parasol(m,(-.6,.6),'f5c242')
@model('b35',ground=False)
def _(m):quay(m);rowboat(m,(2.3,-1.0,-.5),0,NAVY,1.35,True);[m.cyl('e8606a' if i%2 else CREAM,(-1.25,.8-i*.4,.3),.14,.09,rot=(0,pi/2,0),n=12) for i in range(4)]
@model('b40',ground=False)
def _(m):quay(m);rowboat(m,(-2.1,-.8,-.5),.1,'5fa8a4');bench(m,(0,.6,.14));icon(m,'leaf',(.0,1.6,1.7),.8);[m.cyl(OAK,(s*.4,1.65,.9),.05,1.6,n=7) for s in(-1,1)]
@model('b47',ground=False)
def _(m):
 # A boathouse standing with its feet in the water.
 quay(m);m.push((2.75,.2,-.35),(0,0,0),.95);house(m,2.6,3.2,1.6,1.4,c='b83c31',rf='slate',rc='56616b',dc='fff3dd',sign='fish',chim=False,wins=(-.88,.88));m.pop();rowboat(m,(-2.2,-1.0,-.5),0,'f0c04d',1.25,True)
# ---------------------------------------------------------------- tier extras, start pier and shared props
@model('tier2')
def _(m):[bed(m,s*1.45,-1.86,.85,.26) for s in(-1,1)]
@model('tier3')
def _(m):
 m.cyl(CREAM,(1.88,-1.85,1.9),.045,3.8,.03,n=8);m.ball(GOLD,(1.88,-1.85,3.85),.08);[m.box([SEA,CREAM,GOLD,CREAM][i],(2.18,-1.85,3.65-i*.13),(.6-.06*i,.03,.12)) for i in range(4)];lantern(m,(.85,-1.88),1.25)
 for s in(-1,1):m.cyl('b5653f',(s*.62,-1.8,.16),.15,.3,.2,n=10);bush(m,(s*.62,-1.8,.28),.62,berry='e8505b',n=5)
@model('pier',ground=False)
def _(m):
 for i in range(18):m.box('b9794c',(0,2.6-i*.31,.1),(2.5+R.uniform(-.1,.1),.29,.1),rot=(0,0,R.uniform(-.02,.02)),b=.02,jit=.12)
 for s in(-1,1):
  m.box(OAK,(s*1.0,-.05,.0),(.16,5.6,.14))
  for i in range(5):m.cyl('7a4c30',(s*1.25,2.3-i*1.25,.0),.13,1.6,.115,n=9);m.ball(MOSS,(s*1.25,2.3-i*1.25,.8),(.13,.13,.05),n=8,m=4)
  # The left side is open where the taxi boat lies to.
  for i in range(4):
   if s>0 or i in(0,3):m.rope('d9bd8a',(s*1.25,2.3-i*1.25,.62),(s*1.25,1.05-i*1.25,.62),.16,.028)
 for y in(1.0,-1.4):m.ball('e9e2cf',(-1.37,y+.12,-.12),(.09,.09,.2),n=8,m=5)
 barrel(m,(-.9,-2.2,.15));crate(m,(-.92,-1.72,.15),.36,'9fc7d6',.2);lantern(m,(.95,-2.5),1.5)
@model('plot')
def _(m):
 for i in(-1,1):
  for j in(-1,1):m.cyl(CREAM,(i*1.6,j*1.2,.2),.05,.42,.04,n=6);m.cyl('d2473c',(i*1.6,j*1.2,.38),.052,.07,n=6)
 for a,b in(((-1.6,-1.2),(1.6,-1.2)),((1.6,-1.2),(1.6,1.2)),((1.6,1.2),(-1.6,1.2)),((-1.6,1.2),(-1.6,-1.2))):m.rope('d9bd8a',a+(.34,),b+(.34,),.08,.014,6)
 [tuft(m,(R.uniform(-1.4,1.4),R.uniform(-1,1),0),1,n=4) for i in range(7)];m.cyl(OAK,(0,-.3,.45),.05,.9,n=7);m.box(PALE,(0,-.36,.95),(.85,.08,.52),b=.03);m.box(OAK,(0,-.33,.95),(.93,.05,.6),b=.03)
@model('site')
def _(m):
 footing(m,3.3,2.5,.26)
 for i in range(8):m.box(PALE,(-1.5+i*.43,0,.3),(.4,2.3,.05),jit=.1)
 for x in(-1.6,-.5,.6,1.6):m.box('d9b27c',(x,1.15,1.1),(.12,.12,1.65));m.box('d9b27c',(x,-1.15,.95),(.12,.12,1.35)) if abs(x)>1 else None
 m.box('d9b27c',(0,1.15,1.95),(3.4,.12,.12));[m.cyl(OAK,(1.95,y,1.1),.05,2.2,n=7) for y in(-1,1)];[m.cyl(OAK,(1.95,0,z),.04,2.1,rot=(pi/2,0,0),n=6) for z in(.7,1.5)]
 for i in range(6):m.box('d9b27c',(-1.1+(i%3)*.05,-1.75-(i%3)*.22,.07+(i//3)*.13),(1.5,.19,.11),jit=.1)
 m.box('b5c0c2',(1.0,-1.7,.36),(.6,.42,.22),b=.06);m.cyl('3c4a50',(1.42,-1.7,.14),.14,.08,rot=(pi/2,0,0),n=10);[m.box(OAK,(.55,-1.7+s*.17,.35),(.6,.04,.04),rot=(0,.15,0)) for s in(-1,1)];crate(m,(-1.6,-1.0,.3),.38,None,.3)
@model('plank',ground=False)
def _(m):
 m.box('e0bd8a',(0,1.2,.1),(3.3,.07,.2),jit=.1);[m.box('e0bd8a',(s*1.62,.0,.1),(.07,2.4,.2),jit=.1) for s in(-1,1)]
 for s in(-1,1):m.box('e0bd8a',(s*1.05,-1.2,.1),(1.2,.07,.2),jit=.1)
@model('mark')
def _(m):
 for i in range(8):
  for s in(-1,1):m.box([GOLD,CREAM][i%2],(-1.75+i*.5,s*1.95,.06),(.44,.12,.08),b=.02);m.box([GOLD,CREAM][i%2],(s*1.95,-1.75+i*.5,.06),(.12,.44,.08),b=.02)
@model('bridge')
def _(m):
 h=lambda x:.42*math.cos(x/2.0*pi/2)
 for i in range(17):x=-1.92+i*.24;m.box(PALE,(x,0,h(x)-.02),(.225,2.1,.09),rot=(0,.33*sin(x/2*pi/2),0),b=.015,jit=.1)
 for s in(-1,1):
  for i in range(16):x=-1.8+i*.24;m.box(CREAM,(x,s*1.0,h(x)+.58),(.27,.09,.08),rot=(0,.33*sin(x/2*pi/2),0));m.box(OAK,(x,s*1.0,h(x)-.12),(.27,.13,.16),rot=(0,.33*sin(x/2*pi/2),0))
  for i in range(5):x=-1.8+i*.9;m.box(CREAM,(x,s*1.0,h(x)+.3),(.13,.13,.66),b=.02);m.ball(CREAM,(x,s*1.0,h(x)+.68),.085,n=7,m=4)
@model('orchard')
def _(m):
 for x in(-1.2,1.2):crate(m,(x,-.2,0),.44,'e0453f',x*.2)
 [m.cyl(OAK,(s*.22,.1,.7),.03,1.45,rot=(.2,s*-.06,0),n=6) for s in(-1,1)];[m.cyl(OAK,(0,-.03+i*.05,.2+i*.25),.022,.46,rot=(0,pi/2,0),n=5) for i in range(5)]
@model('clothesline')
def _(m):laundry(m,(-1.5,0),(1.5,0))
@model('signpost')
def _(m):
 for s in(-1,1):m.cyl(OAK,(s*1.05,0,.7),.08,1.45,.07,n=8);m.ball(STONE,(s*1.05,0,.06),(.2,.18,.12),rough=.1)
 for i in range(3):m.box(PALE,(0,-.06,.82+i*.24),(2.5+.1*(i%2),.09,.225),b=.02,jit=.08)
 m.box(RED,(0,0,1.55),(2.7,.42,.07),rot=(.25,0,0),b=.02);bush(m,(-1.35,-.1,0),.7,berry='f5c242');bush(m,(1.35,.05,0),.6)
@model('fence')
def _(m):picket(m,(-1,0),(1,0))
@model('rail')
def _(m):rail(m,(-1,0),(1,0))
@model('stonewall')
def _(m):
 for r in range(3):
  x=-1+(r%2)*-.1
  while x<1:
   s=R.uniform(.2,.38);m.ball(R.choice([STONE,'b8ad98','8f887a']),(x+s/2,R.uniform(-.03,.03),.1+r*.17),(s*.58,.2-.03*r,.115),n=7,m=4,rough=.09,jit=.12,smooth=False);x+=s
 [m.ball(MOSS,(R.uniform(-.9,.9),-.08,.5),(.14,.1,.05),n=7,m=4) for i in range(3)]
@model('hedge')
def _(m):
 for i in range(22):m.ball('4f8a3c',(-.95+i*.0905,R.uniform(-.06,.06),R.uniform(.18,.46)),(.2,.21,.2),n=7,m=5,rough=.1,jit=.13)
@model('lamp')
def _(m):lantern(m,(0,0),1.6)
@model('bench')
def _(m):bench(m,(0,0,0))
@model('field_lavender')
def _(m):soil(m,0,0,3.6,2.4,lav,5)
@model('field_cabbage')
def _(m):soil(m,0,0,3.6,2.4,cabbage,5)
@model('field_flowers')
def _(m):soil(m,0,0,3.6,2.4,daisy,5)
@model('field_wheat')
def _(m):
 m.box('b8893f',(0,0,.04),(3.6,2.4,.08),b=.03)
 for i in range(230):x=R.uniform(-1.72,1.72);y=R.uniform(-1.1,1.1);h=R.uniform(.42,.6);m.cyl('e3b94c',(x,y,h/2),.02,h,.012,rot=(R.uniform(-.12,.12),R.uniform(-.12,.12),0),n=3,jit=.12);m.ball('f0c95a',(x,y,h),(.03,.03,.085),n=4,m=3,jit=.12)
@model('hay')
def _(m):
 m.cyl('dcb350',(0,0,.42),.42,.7,rot=(0,pi/2,.3),n=16)
 for i in range(3):m.cyl('b98f36',(cos(.3)*(i-1)*.23,sin(.3)*(i-1)*.23,.42),.43,.03,rot=(0,pi/2,.3),n=16)
 for r in(.12,.24,.35):m.cyl('c79c40',(-cos(.3)*.352,-sin(.3)*.352,.42),r,.012,rot=(0,pi/2,.3),n=14)
@model('beehive')
def _(m):
 for i in range(5):m.cyl('e6b84e',(0,0,.42+i*.12),.27-.035*abs(i-1.2),.12,.26-.045*abs(i-.4),n=14)
 m.cyl('3a2a22',(0,-.25,.45),.06,.05,rot=(pi/2,0,0),n=8);m.box(PALE,(0,0,.32),(.7,.7,.06),b=.02);[m.box(OAK,(x*.26,y*.26,.15),(.06,.06,.3)) for x in(-1,1) for y in(-1,1)];[flower(m,(R.uniform(-.6,.6),-.5+R.uniform(-.1,.1),0)) for i in range(6)]
@model('well')
def _(m):
 for r in range(4):
  for i in range(11):a=(i+r*.5)*2*pi/11;m.box(STONE,(cos(a)*.5,sin(a)*.5,.09+r*.17),(.17,.28,.16),rot=(0,0,a),b=.03,jit=.13)
 m.cyl('3d8c93',(0,0,.5),.42,.04,n=14);[m.cyl(OAK,(s*.5,0,1.0),.055,1.3,n=7) for s in(-1,1)];m.cyl(PALE,(0,0,1.35),.06,1.05,rot=(0,pi/2,0),n=8);roof(m,1.0,.8,1.6,.5,'shake','b34a38',.1,over=.15);m.cyl(CREAM,(0,0,1.1),.01,.5,n=4);m.cyl('9b6239',(0,0,.82),.12,.2,.15,n=10)
@model('boat')
def _(m):rowboat(m,(0,0,0),0,'c44c42',1.1)
# The boat that brings visitors and takes them home. Bow at +y, two benches for two each.
@model('taxi',ground=False)
def _(m):
 n=13;L=1.78;rings=[]
 for i in range(n):
  t=i/(n-1)*2-1;w=.74*(1-max(0,t)**2.4)**.62*(1-.16*max(0,-t)**3)+.014;z=.17*max(0,t)**2;rings.append([(-w,t*L,.46+z),(-w*.9,t*L*.985,.16+z*.8),(-w*.5,t*L*.95,-.05+z*.5),(w*.5,t*L*.95,-.05+z*.5),(w*.9,t*L*.985,.16+z*.8),(w,t*L,.46+z)])
 v=[q for r in rings for q in r];f=[(i*6+j,i*6+j+1,(i+1)*6+j+1,(i+1)*6+j) for i in range(n-1) for j in range(5)]
 m.add(v,[tuple(reversed(x)) for x in f],'fffaf0',(0,0,0),convex=False,smooth=True)
 m.add([(x*.92,y*.96,max(z,.02)+.02) for x,y,z in v],f,PALE,(0,0,0),convex=False,smooth=True)
 m.add([(x,y,z) for x,y,z in(rings[0]+[(x*.92,y+.09,max(z,.02)) for x,y,z in rings[0]])],[(0,1,2,3,4,5),(11,10,9,8,7,6)],'fffaf0',(0,0,0),convex=False)
 for i in range(n-1):
  for s in(0,5):
   a=Vector(rings[i][s]);b=Vector(rings[i+1][s]);d=b-a;m.cyl(SEA,(a+b)/2,.045,d.length+.03,rot=d.to_track_quat('Z','Y').to_euler(),n=7)
   a=Vector(rings[i][s]);b=Vector(rings[i+1][s]);a.z-=.13;b.z-=.13;k=1.0 if s else -1.0;a.x+=.004*k;b.x+=.004*k;d=b-a;m.cyl(GOLD,(a+b)/2,.018,d.length+.02,rot=d.to_track_quat('Z','Y').to_euler(),n=5)
 m.box(PALE,(0,-L+.07,.32),(1.12,.08,.34),b=.02);m.cyl(SEA,(0,-L+.07,.49),.04,1.2,rot=(0,pi/2,0),n=7)
 for y in(-.62,.38):m.box('c98f55',(0,y,.34),(1.3,.34,.06),b=.02);[m.box(OAK,(x,y,.17),(.06,.28,.3)) for x in(-.4,.4)]
 for y in(-.62,.38):[m.box(c,(x,y,.385),(.5,.3,.05),b=.02) for x,c in((-.33,'7fb6c4'),(.33,'f0c25a'))]
 # Motor, flag with a paw and a life ring.
 m.box('3c4a50',(0,-L-.08,.52),(.24,.26,.34),b=.05);m.cyl('54616a',(0,-L-.09,.12),.045,.6,n=7);m.box(CREAM,(0,-L-.215,.56),(.16,.02,.1))
 m.cyl(CREAM,(.5,-1.55,.95),.02,1.1,n=6);m.box(SEA,(.5,-1.77,1.32),(.02,.42,.28));m.ball(GOLD,(.5,-1.55,1.52),.035)
 for x in(.485,.515):
  m.ball(CREAM,(x,-1.78,1.29),(.012,.055,.045),n=8,m=4);[m.ball(CREAM,(x,-1.78+a,1.36+b),(.012,.022,.026),n=6,m=4) for a,b in((-.06,-.01),(-.02,.02),(.02,.02),(.06,-.01))]
 for i in range(16):
  a=i*pi/8;m.ball('e0453a' if i%4<2 else CREAM,(cos(a)*.17,1.12+sin(a)*.17,.44),(.06,.06,.05),n=7,m=4)
@model('sailboat')
def _(m):rowboat(m,(0,0,0),0,'fff3dd',1.7,True)
# ---------------------------------------------------------------- nature
def pine(m,h,seed):
 m.cyl('7a5238',(0,0,h*.13),.13,h*.28,.09,n=7);L=6
 for i in range(L):
  t=i/L;r=(1-t)**.85*h*.27+.05;z=h*(.2+.72*t);n=9
  for k in range(n):
   a=2*pi*(k+.5*(i%2))/n+R.uniform(-.1,.1);rr=r*R.uniform(.86,1.1);dz=h*.2
   tip=(cos(a)*rr,sin(a)*rr,z-rr*.32);w=rr*.42;p=(-sin(a)*w,cos(a)*w)
   v=[(0,0,z+dz*.75),(cos(a)*rr*.62+p[0],sin(a)*rr*.62+p[1],z-rr*.02),tip,(cos(a)*rr*.62-p[0],sin(a)*rr*.62-p[1],z-rr*.02),(0,0,z-.02),(cos(a)*rr*.55,sin(a)*rr*.55,z+dz*.12)]
   m.add(v,[(0,1,5),(5,1,2),(5,2,3),(0,5,3),(4,2,1),(4,3,2)],['2f6b4a','37774f','418455','4c9159','589d5b','69aa60'][i],(0,0,0),jit=.09,convex=False)
@model('pine1',dark=.5)
def _(m):pine(m,3.4,1)
@model('pine2',dark=.5)
def _(m):pine(m,2.5,2)
def crown(m,p,r,c,n=13,k=1):
 for i in range(n):
  a=i*2.4;u=1-2*(i+.5)/n;q=math.sqrt(1-u*u)*r*.62;m.ball(c,(p[0]+cos(a)*q,p[1]+sin(a)*q,p[2]+u*r*.55),(r*R.uniform(.4,.52),)*2+(r*R.uniform(.34,.46),),n=8,m=6,rough=.1,jit=.13)
 for i in range(int(30*k)):
  a=R.uniform(0,6.28);u=R.uniform(-.3,1);q=math.sqrt(1-u*u);m.ball(c,(p[0]+cos(a)*q*r*1.03,p[1]+sin(a)*q*r*1.03,p[2]+u*r*.95),(r*.14,r*.14,r*.09),n=5,m=3,rough=.2,jit=.24)
@model('oak',dark=.5)
def _(m):
 m.cyl('80583c',(0,0,.55),.2,1.2,.13,n=8);[m.cyl('80583c',(cos(a)*.22,sin(a)*.22,1.2),.07,.7,.04,rot=(-sin(a)*.6,cos(a)*.6,0),n=6) for a in(.3,2.4,4.5)];crown(m,(0,0,1.95),.95,'5f9e3f')
@model('apple',dark=.5)
def _(m):
 m.cyl('80583c',(0,0,.4),.13,.85,.09,n=8);crown(m,(0,0,1.35),.68,'6aa845',11)
 for i in range(16):a=i*2.4;u=R.uniform(-.4,.7);q=math.sqrt(1-u*u)*.72;m.ball('e0453f',(cos(a)*q,sin(a)*q,1.35+u*.62),.075,n=7,m=5)
@model('birch',dark=.5)
def _(m):
 for x,y,h,t in((0,0,2.3,.03),(.2,.12,1.9,-.12)):
  m.cyl('f1ece0',(x,y,h/2),.075,h,.045,rot=(0,-t,0),n=8);[m.box('4a4440',(x-h*0+R.uniform(-.02,.02),y-.06,.25+i*.27),(.09,.03,.03)) for i in range(6)]
 crown(m,(0,0,2.25),.68,'9cc650',11);crown(m,(.28,.1,1.75),.42,'8fbc49',7,.5);crown(m,(-.25,-.1,1.7),.36,'a8d05c',6,.5)
@model('bush')
def _(m):bush(m,(0,0,0),1.35)
@model('berry')
def _(m):bush(m,(0,0,0),1.25,'5a9a43','e8505b')
@model('fern')
def _(m):
 for i in range(9):a=i*.7;[m.ball('5c9a48',(cos(a)*(.1+k*.09),sin(a)*(.1+k*.09),.14+.12*sin(k*.75)),(.075-.01*k,.05,.018),rot=(0,0,a),n=5,m=3,jit=.12) for k in range(5)]
@model('grass',dark=.9)
def _(m):[tuft(m,(R.uniform(-.25,.25),R.uniform(-.2,.2),0),1.05,R.choice(['a9d64c','bfe25e','93c545']),6) for i in range(4)]
@model('flowers1')
def _(m):[flower(m,(R.uniform(-.3,.3),R.uniform(-.25,.25),0),R.choice(['fff3dd','f5c242'])) for i in range(7)];tuft(m,(0,0,0),1)
@model('flowers2')
def _(m):[flower(m,(R.uniform(-.3,.3),R.uniform(-.25,.25),0),R.choice(['e8505b','f08a4b'])) for i in range(7)];tuft(m,(0,0,0),1)
@model('lupin')
def _(m):
 for i in range(6):
  x=R.uniform(-.25,.25);y=R.uniform(-.2,.2);h=R.uniform(.35,.6);c=R.choice(['8a6cc4','b583c9','e58fb8']);m.cyl(LEAF,(x,y,h*.3),.018,h*.6,n=4)
  for k in range(6):m.ball(c,(x,y,h*.45+k*h*.1),(.062-.008*k,)*2+(.04,),n=6,m=3,jit=.12)
 [tuft(m,(R.uniform(-.2,.2),R.uniform(-.2,.2),0),.9) for i in range(3)]
def stones(m,k,n):
 for i in range(n):a=i*2.1;r=.3*k*(i>0);s=k*(.42-.09*i);m.ball(R.choice([STONE,'8f887a']),(cos(a)*r,sin(a)*r,s*.42),(s,s*.85,s*.72),n=8,m=5,rough=.13,smooth=False)
 m.ball(MOSS,(0,0,k*.42),(.28*k,.24*k,.08*k),n=8,m=4,rough=.1)
@model('rock1')
def _(m):stones(m,.8,3)
@model('rock2')
def _(m):stones(m,1.5,4)
@model('shore',ground=False)
def _(m):[m.ball(R.choice([STONE,'8f887a','b8ad98']),(R.uniform(-.5,.5),R.uniform(-.28,.28),-.32+R.uniform(-.1,.12)),(R.uniform(.26,.46),R.uniform(.24,.4),R.uniform(.24,.42)),n=8,m=5,rough=.13,jit=.13,smooth=False) for i in range(5)]
@model('cliff')
def _(m):
 for i in range(16):
  x=-2+i%6*.8+R.uniform(-.2,.2);y=R.uniform(-.5,.5)+(i//6)*.5;h=R.uniform(1.1,2.3)+(i//6)*.7;w=R.uniform(.7,1.1);m.box(R.choice(['b9a88c','a89a84','c4b496','9c917f']),(x,y,h/2-.1),(w,w*.9,h),rot=(R.uniform(-.09,.09),R.uniform(-.09,.09),R.uniform(-.4,.4)),b=.17,jit=.08);m.ball(MOSS,(x,y,h-.1),(w*.52,w*.47,.14),n=9,m=4,rough=.1)
 [bush(m,(R.uniform(-1.8,1.8),R.uniform(-.2,.8),R.uniform(1.4,2)),.8) for i in range(3)];[tuft(m,(R.uniform(-2,2),-.9,0),1.4) for i in range(5)]
@model('stump')
def _(m):m.cyl('80583c',(0,0,.17),.26,.36,.21,n=11);m.cyl('e0bd8a',(0,0,.355),.2,.015,n=11);m.cyl('c49a68',(0,0,.365),.12,.012,n=11);[m.ball('d2473c',(.32,.05*i,.12+.05*i),(.06,.06,.035)) for i in range(2)];tuft(m,(-.3,-.1,0),1)
@model('reeds')
def _(m):[(lambda x,y,h:(m.cyl('7fa347',(x,y,h/2-.3),.018,h,.008,rot=(R.uniform(-.1,.1),R.uniform(-.1,.1),0),n=4),m.cyl('7a4c30',(x,y,h-.35),.032,.16,n=6) if i%3==0 else None))(R.uniform(-.35,.35),R.uniform(-.2,.2),R.uniform(.7,1.1)) for i in range(14)]
# ---------------------------------------------------------------- the shelter itself
WIRE='9fb2b5';FRAME='3f7f86'
def mesh(m,a,b,h=1.0,c=FRAME,posts=True):
 """Run fencing: painted frame and see-through wire."""
 a=Vector(a+(0,));b=Vector(b+(0,));L=(b-a).length;ang=math.atan2(b.y-a.y,b.x-a.x);mid=(a+b)/2
 for z in(.08,h):m.box(c,(mid.x,mid.y,z),(L,.06,.06),rot=(0,0,ang),jit=.03)
 n=max(1,round(L/1.0))
 if posts:
  for i in range(n+1):p=a.lerp(b,i/n);m.box(c,(p.x,p.y,h/2+.03),(.08,.08,h+.08),rot=(0,0,ang),jit=.03)
 for i in range(1,int(L/.17)):p=a.lerp(b,i/int(L/.17));m.box(WIRE,(p.x,p.y,h/2+.04),(.016,.016,h-.08),rot=(0,0,ang),jit=.02)
 for i in range(1,5):m.box(WIRE,(mid.x,mid.y,.08+i*(h-.08)/5),(L,.014,.014),rot=(0,0,ang),jit=.02)
def bowl(m,p,c='5b9b9f',fill='b5805a'):m.cyl(c,(p[0],p[1],p[2]+.055),.17,.11,.14,n=12);m.cyl(fill,(p[0],p[1],p[2]+.108),.125,.015,n=12)
def pawbed(m,p,c='c9573f',k=1):
 m.push(p,(0,0,0),k)
 for i in range(14):a=i*pi/7;m.ball(c,(cos(a)*.33,sin(a)*.27,.1),(.115,.115,.1),n=7,m=4,jit=.06)
 m.cyl('f6e2bd',(0,0,.07),.33,.1,n=14);m.pop()
def plate(m,p,k=1,c=SEA):
 """The paw mark that tells the houses belong to the shelter."""
 m.push(p,(0,0,0),k);m.cyl(CREAM,(0,0,0),.27,.05,rot=(pi/2,0,0),n=16);m.ball(c,(0,-.035,-.06),(.11,.02,.09),n=9,m=5);[m.ball(c,(x,-.035,z),(.045,.02,.055),n=7,m=4) for x,z in((-.14,.03),(-.05,.11),(.05,.11),(.14,.03))];m.pop()
def runs(m,x0,x1,y0,y1,n,cols,hut=True):
 """Kennels side by side: hatch and bed at the back under a roof, wire run in front."""
 w=(x1-x0)/n;d=y1-y0
 m.box('c9b79c',((x0+x1)/2,(y0+y1)/2,.03),(x1-x0,d,.06));back=y1-.42
 for i in range(n):
  x=x0+w*(i+.5);c=cols[i%len(cols)]
  m.box(c,(x,back,.55),(w-.06,.8,1.0),jit=.04);[m.box(c,(x-w/2+.06+(w-.12)*(k+.5)/5,back-.42,.55),((w-.12)/5-.012,.05,1.0),jit=.08) for k in range(5)]
  m.cyl(CREAM,(x,back-.45,.42),.27,.05,rot=(pi/2,0,0),n=14);m.cyl('3a2a22',(x,back-.47,.42),.215,.05,rot=(pi/2,0,0),n=14);m.box('3a2a22',(x,back-.47,.24),(.43,.05,.34));plate(m,(x,back-.46,.86),.42)
  bowl(m,(x-w*.24,y0+.4,.06),['5b9b9f','e8606a','f0b23c'][i%3]);tuft(m,(x+w*.36,y0+.3,.06),.8)
  if i:mesh(m,(x0+w*i,y0),(x0+w*i,back-.4),.85,posts=False)
 # Every run has a way in, so whoever lives here can come and go.
 for i in range(n):[mesh(m,(x0+w*i+a,y0),(x0+w*i+b,y0),.95) for a,b in((0,w/2-.46),(w/2+.46,w))]
 mesh(m,(x0,y0),(x0,back-.4),.95,posts=False);mesh(m,(x1,y0),(x1,back-.4),.95,posts=False)
 k=int((x1-x0)/.3)
 for i in range(k):
  for r in range(4):m.box(['b34a38','c9573f'][r%2],(x0-.08+(x1-x0+.16)*(i+.5)/k,back-.62+r*.31,1.16+r*.1),((x1-x0+.16)/k-.014,.36,.05),rot=(.3,0,0),jit=.1)
def catio(m,x0,x1,y0,y1,h=1.75):
 """A netted cat garden with shelves, ramps and sun spots."""
 cx=(x0+x1)/2;cy=(y0+y1)/2;m.box('9cbf55',(cx,cy,.03),(x1-x0,y1-y0,.06))
 for a,b in(((x0,y0),(x1,y0)),((x0,y1),(x1,y1)),((x0,y0),(x0,y1)),((x1,y0),(x1,y1))):mesh(m,a,b,h,CREAM)
 for i in range(int((x1-x0)/.42)+1):x=x0+i*.42;m.box(CREAM,(min(x,x1),cy,h+.05),(.05,y1-y0,.05))
 W=x1-x0
 for i,(u,v,z) in enumerate(((.2,.75,.55),(.42,.8,.95),(.68,.78,1.3),(.86,.6,.8))):
  x=x0+W*u;y=y0+(y1-y0)*v;m.box(PALE,(x,y,z),(W*.24,.42,.06),b=.02);m.box(['e8606a',GOLD,'4c9aa0','b583c9'][i],(x,y,z+.055),(W*.18,.34,.06),b=.02);m.cyl('d9bd8a',(x,y+.12,z/2),.05,z,n=8)
 m.box(PALE,(x0+W*.3,y0+(y1-y0)*.45,.3),(W*.42,.22,.05),rot=(0,-.55,0));[tuft(m,(x0+W*R.uniform(.1,.9),y0+(y1-y0)*R.uniform(.15,.5),.05),1) for _ in range(6)];pawbed(m,(x0+W*.72,y0+.5,.06),'b583c9',.7);m.ball('e8606a',(x0+W*.45,y0+.4,.14),.09)
def item(k,**kw):return model('d_'+k,**kw)
for n_,(c_,r_) in enumerate(((RED,NAVY),('e8a53c','b34a38'),('4c8fb0','e8e0cd'))):
 item('doghouse'+['','2','3'][n_],seed=50+n_)(lambda m,c_=c_,r_=r_:(kennel(m,(0,.1,0),0,c_,r_,1.5),plate(m,(0,-.66,1.02),.5),bowl(m,(.72,-.72,0)),tuft(m,(-.75,-.6,0),1)))
@item('kennels')
def _(m):runs(m,-2.85,2.85,-1.38,1.3,3,['e2a03e','5b9b9f','c98aa8'])
@item('catio')
def _(m):catio(m,-1.9,1.9,-1.38,1.38)
@item('dogbed')
def _(m):pawbed(m,(0,0,0),'c9573f',1.15);bone(m,(.02,-.05,.17),.3,(pi/2,0,.5))
@item('cushion')
def _(m):m.box('b583c9',(0,0,.09),(.84,.84,.17),rot=(0,0,.12),b=.075);m.box('f3d9ea',(0,0,.165),(.55,.55,.05),rot=(0,0,.12),b=.02);[m.ball(GOLD,(x*.38,y*.38,.1),.05,n=6,m=4) for x in(-1,1) for y in(-1,1)]
@item('bowls')
def _(m):m.box(PALE,(0,0,.06),(.86,.5,.1),b=.03);bowl(m,(-.21,0,.1),'e8606a');bowl(m,(.21,0,.1),'5b9b9f','9bd9e6')
@item('digbox')
def _(m):
 m.box('e6c98a',(0,0,.13),(1.7,1.7,.2));[m.ball('edd6a0',(x,y,.22),(.4,.35,.14),n=9,m=4,rough=.08) for x,y in((-.35,.3),(.4,-.2))];[m.box(OAK,(x*.88,0,.17),(.14,1.9,.32),b=.03) for x in(-1,1)];[m.box(OAK,(0,y*.88,.17),(1.9,.14,.32),b=.03) for y in(-1,1)];bone(m,(.35,.4,.3),.5,(.5,0,.6));m.ball('e8606a',(-.4,-.4,.32),.11)
@item('dogpool')
def _(m):
 m.cyl('4c9aa0',(0,0,.17),.93,.34,.96,n=22);m.cyl('9bdce8',(0,0,.335),.83,.03,n=22);[m.ball(['fff3dd',GOLD][i%2],(cos(i*.785)*.94,sin(i*.785)*.94,.19),.075,n=7,m=4) for i in range(8)]
 [m.cyl('d4f2f5',(x,y,.355),r,.012,n=14) for x,y,r in((.2,.1,.25),(-.4,-.3,.17))];m.ball(GOLD,(.3,-.2,.42),(.13,.1,.09));m.ball(GOLD,(.38,-.24,.53),.065);m.ball('f08a4b',(.45,-.27,.52),(.04,.03,.02))
@item('cattree')
def _(m):cattree(m,(0,0),1.75)
@item('cathouse')
def _(m):
 for i,(x,c) in enumerate(((-.5,'c98aa8'),(.5,'6bb0b8'))):
  m.box(c,(x,.05,.42),(.86,.76,.74),b=.03);m.box('fff3dd',(x,.03,.83),(.98,.9,.08),b=.02);m.cyl(CREAM,(x,-.34,.42),.25,.05,rot=(pi/2,0,0),n=14);m.cyl('3a2a22',(x,-.36,.42),.2,.05,rot=(pi/2,0,0),n=14)
 m.box('d8635a',(-.5,.05,1.18),(.7,.64,.62),b=.03);m.box('fff3dd',(-.5,.03,1.53),(.82,.78,.08),b=.02);m.cyl(CREAM,(-.5,-.28,1.18),.21,.05,rot=(pi/2,0,0),n=14);m.cyl('3a2a22',(-.5,-.3,1.18),.165,.05,rot=(pi/2,0,0),n=14);m.box(GOLD,(.5,.05,.91),(.6,.55,.09),b=.03)
@item('catbridge')
def _(m):
 for x,h in((-1.2,1.5),(1.2,1.2)):m.box(PALE,(x,0,.05),(.5,.6,.1),b=.02);m.cyl('d9bd8a',(x,0,h/2),.09,h,n=9);m.cyl(['d8635a','4c9aa0'][x>0],(x,0,h),.33,.09,n=14);m.cyl('fff3dd',(x,0,h+.055),.26,.05,n=14);[m.cyl('c5a26b',(x,0,.2+i*.16),.1,.05,n=9) for i in range(int(h/.16)-1)]
 for i in range(9):t=(i+.5)/9;m.box(PALE,(-.9+1.8*t,0,1.5-.3*t-.22*sin(pi*t)),(.17,.42,.05),rot=(0,.17+.35*cos(pi*t),0),jit=.1)
 m.cyl(CREAM,(1.45,0,.95),.008,.5,n=4);m.ball('e8606a',(1.45,0,.68),.075)
@item('scratcher')
def _(m):
 m.box(PALE,(0,0,.05),(.72,.72,.1),b=.03);m.cyl('d9bd8a',(0,0,.55),.12,.95,n=10);[m.cyl('c5a26b' if i%2 else 'e3cb9b',(0,0,.14+i*.075),.135,.06,n=10) for i in range(11)];m.box('d8635a',(0,0,1.05),(.5,.5,.1),b=.03);m.cyl(CREAM,(.2,-.2,.8),.008,.4,n=4);m.ball(GOLD,(.2,-.2,.58),.065)
@item('catnip')
def _(m):
 m.box(OAK,(0,0,.16),(1.85,.8,.3),b=.03);m.box('6d4630',(0,0,.3),(1.7,.66,.06))
 for i in range(16):x=-.75+(i%8)*.215;y=(-.17,.17)[i//8];[m.ball('86b85c',(x+R.uniform(-.06,.06),y+R.uniform(-.05,.05),.38+k*.07),(.075-.012*k,)*2+(.045,),n=6,m=3,jit=.12) for k in range(3)];m.ball('b9a2dc',(x,y,.6),(.03,.03,.06),n=5,m=3)
 icon(m,'fish',(0,-.44,.17),.34)
@item('balls')
def _(m):crate(m,(0,.05,0),.62);[m.ball(c,(x,y,.55),.15,n=10,m=7) for c,x,y in(('e8606a',-.13,.15),('f5c242',.15,.1),('6bb0b8',0,-.1))];m.ball('b583c9',(.36,-.36,.12),.12,n=10,m=7);bone(m,(-.3,-.38,.1),.32,(pi/2,0,.3))
# The little course every shelter has from the first day: cones to weave through, a low jump and a flag.
@model('x_cone')
def _(m):
 m.box('3f7f86',(0,0,.025),(.34,.34,.05),b=.02);m.cyl('f0833a',(0,0,.17),.125,.25,.075,n=16);m.cyl(CREAM,(0,0,.33),.075,.09,.052,n=16);m.cyl('f0833a',(0,0,.43),.052,.12,.022,n=16);m.ball('f0833a',(0,0,.49),.024,n=8)
@model('x_jump')
def _(m):
 for s_ in(-1,1):m.box(PALE,(0,s_*.46,.03),(.40,.12,.06),b=.02);m.cyl(CREAM,(0,s_*.46,.26),.04,.46,n=10);m.ball(GOLD,(0,s_*.46,.51),.06,n=10);m.box('3f7f86',(0,s_*.40,.23),(.07,.05,.035),b=.01)
 for i in range(6):m.cyl(['e8606a',CREAM][i%2],(0,-.35+i*.14,.265),.03,.14,rot=(pi/2,0,0),n=10)
@model('x_flag')
def _(m):
 m.cyl(PALE,(0,0,.05),.16,.10,.12,n=14);m.cyl(CREAM,(0,0,.62),.026,1.1,n=10);m.ball(GOLD,(0,0,1.19),.05,n=10)
 m.prism('e8606a',[(.03,.78),(.03,1.12),(.50,.95)],-.012,.012);m.ball(CREAM,(.16,-.018,.95),(.055,.012,.05),n=10);[m.ball(CREAM,(.16+x,-.018,.95+z),(.02,.012,.022),n=8) for x,z in((-.055,.055),(-.02,.08),(.022,.08),(.056,.055))]
@item('hurdle')
def _(m):
 for s_ in(-1,1):m.cyl(CREAM,(s_*.78,0,.45),.055,.9,n=8);m.ball(GOLD,(s_*.78,0,.93),.08);m.box(CREAM,(s_*.78,0,.05),(.12,.7,.08),b=.02)
 for z in(.32,.56):
  for i in range(6):m.cyl(['e8606a',CREAM][i%2],(-.65+i*.26,0,z),.04,.26,rot=(0,pi/2,0),n=8)
@item('weave')
def _(m):m.box(PALE,(0,0,.03),(2.9,.14,.05));posts_(m,[(-1.32+i*.88,0) for i in range(4)],['e8606a',GOLD,'4c9aa0'])
@item('seesaw')
def _(m):
 [m.box([GOLD,'e8606a'][i in(0,9)],(-1.3+i*.29,0,.36+(-1.3+i*.29)*-.2),(.28,.5,.06),rot=(0,.2,0),jit=.05) for i in range(10)];m.cyl('3f7f86',(0,0,.28),.07,.66,rot=(pi/2,0,0),n=10)
 for y in(-.32,.32):[m.box('3f7f86',(s_*.13,y,.14),(.06,.06,.34),rot=(0,s_*.5,0)) for s_ in(-1,1)]
@item('aframe')
def _(m):
 for s_ in(-1,1):
  for i in range(8):t=(i+.5)/8;m.box(['4c9aa0','fff3dd',GOLD][(i//2+(s_>0))%3],(s_*1.35*(1-t),0,1.1*t+.03),(.24,1.0,.06),rot=(0,s_*.683,0),jit=.05);m.box(OAK,(s_*1.35*(1-t),0,1.1*t+.075),(.05,.95,.04),rot=(0,s_*.683,0))
 for y in(-.42,.42):m.box(OAK,(0,y,.45),(1.3,.05,.06))
@item('tube')
def _(m):
 for i in range(11):x=-1.2+i*.24;m.cyl(['e8606a','fff3dd',GOLD,'fff3dd','4c9aa0','fff3dd'][i%6],(x,.1*sin(i*.6),.42),.42,.25,rot=(0,pi/2,0),n=16)
 m.cyl('3a2a22',(-1.33,0,.42),.33,.03,rot=(0,pi/2,0),n=14);m.cyl('3a2a22',(1.33,-.03,.42),.33,.03,rot=(0,pi/2,0),n=14)
@item('tires')
def _(m):
 for i in range(5):
  x=-1.15+i*.57;y=(-.2,.2)[i%2]
  for k in range(14):a=k*pi/7;m.ball([ '4a5358','e8606a',GOLD,'4c9aa0','4a5358'][i],(x+cos(a)*.24,y+sin(a)*.24,.09),(.1,.1,.085),n=6,m=4,jit=.05)
@item('bench')
def _(m):m.push((0,0,0),(0,0,0),1.25);bench(m,(0,-.03,0));m.pop();plate(m,(0,.12,.8),.42)
@item('picnic')
def _(m):
 for i in range(5):m.box(PALE,(0,-.36+i*.18,.72),(1.7,.165,.06),b=.015,jit=.1)
 for y in(-.72,.72):[m.box(PALE,(0,y+k*.12,.42),(1.7,.11,.05),b=.012,jit=.1) for k in(-.5,.5)]
 for x in(-.6,.6):m.box(OAK,(x,0,.38),(.08,1.6,.08));[m.box(OAK,(x,s_*.42,.36),(.08,.08,.8),rot=(s_*.4,0,0)) for s_ in(-1,1)]
 crate(m,(.4,0,.75),.28,'e0453f',.3);m.cyl('fff3dd',(-.35,.1,.77),.13,.03,n=12);bowl(m,(-.7,-.9,0),'5b9b9f','9bd9e6')
@item('cafe')
def _(m):parasol(m,(0,0),SEA);bowl(m,(.62,-.72,0),'e8606a','9bd9e6')
@item('board')
def _(m):
 for s_ in(-1,1):m.cyl(OAK,(s_*.8,0,.75),.06,1.5,n=8)
 m.box('b98652',(0,0,.98),(1.6,.09,.85),b=.02)
 for i in range(6):x=-.52+(i%3)*.52;z=1.17-(i//3)*.39;c=['c9763f','778293','35333b','e3c6a1','8b6244','fffaf0'][i];m.box('fff8e6',(x,-.06,z),(.4,.03,.34),rot=(0,R.uniform(-.06,.06),0));m.ball(c,(x,-.085,z-.02),(.1,.02,.09),n=8,m=5);[m.ball(c,(x+q*.08,-.085,z+.07),(.04,.02,.05),n=5,m=3) for q in(-1,1)];m.ball('d2473c',(x,-.09,z+.15),.022,n=5,m=3)
 q=curve(.95,.4,.08,'gable');[m.box('c9573f',(-.88+i*.22,s_*.13,1.6),(.21,.32,.05),rot=(s_*-.55,0,0),jit=.1) for i in range(9) for s_ in(-1,1)];plate(m,(0,-.27,1.62),.6)
@item('arch')
def _(m):
 arch(m,(0,0),2.3,2.4);m.box(PALE,(0,-.14,1.95),(1.7,.08,.34),b=.03);[m.ball('e8606a',(x,-.2,1.95),(.07,.03,.07),n=8,m=5) for x in(-.7,.7)];plate(m,(0,-.2,1.95),.62);[bed(m,s_*1.2,-.3,.5,.3) for s_ in(-1,1)]
@item('bags')
def _(m):m.cyl('3f7f86',(0,0,.55),.045,1.1,n=8);m.box('3f7f86',(0,-.06,1.05),(.36,.2,.42),b=.04);plate(m,(0,-.18,1.1),.5);m.box('fff3dd',(.03,-.17,.83),(.13,.02,.12));m.cyl('4a5358',(.0,.0,.25),.17,.42,.2,n=12);m.cyl('3f7f86',(0,0,.47),.21,.05,n=12)
@item('pawsign')
def _(m):m.cyl(OAK,(0,0,.6),.055,1.2,n=8);m.box(PALE,(.1,-.05,1.12),(.78,.07,.26),rot=(0,.05,0),b=.03);m.box('e2a03e',(-.08,-.05,.8),(.72,.07,.24),rot=(0,-.06,0),b=.03);plate(m,(.2,-.1,1.12),.42);bone(m,(-.1,-.11,.8),.42);flower(m,(.25,-.2,0));tuft(m,(-.2,-.1,0),1)
@item('lamp')
def _(m):lantern(m,(0,0),1.6);flower(m,(.2,-.15,0));flower(m,(-.18,-.12,0))
@item('blankets')
def _(m):laundry(m,(-1.35,0),(1.35,0));m.push((.9,-.25,0));m.cyl('d9b27c',(0,0,.14),.25,.28,.28,n=12);m.ball('6bb0b8',(0,0,.3),(.2,.2,.1));m.pop()
@item('pump')
def _(m):
 m.box(STONE,(0,.05,.1),(.8,.8,.2),b=.05);m.cyl('3f7f86',(0,.2,.65),.09,1.0,n=10);m.ball('3f7f86',(0,.2,1.18),.12);m.box('3f7f86',(0,.02,.95),(.07,.35,.07));m.box('3c4a50',(.2,.2,1.05),(.4,.05,.05),rot=(0,.5,0));bowl(m,(0,-.18,.2),'cfd6d6','9bd9e6')
@item('oak',dark=.5)
def _(m):
 m.cyl('80583c',(0,0,.6),.2,1.3,.13,n=8);[m.cyl('80583c',(cos(a)*.22,sin(a)*.22,1.25),.07,.7,.04,rot=(-sin(a)*.6,cos(a)*.6,0),n=6) for a in(.3,2.4,4.5)];crown(m,(0,0,2.05),.98,'5f9e3f')
@item('apple',dark=.5)
def _(m):
 m.cyl('80583c',(0,0,.45),.14,.95,.1,n=8);crown(m,(0,0,1.5),.78,'6aa845',11);[(lambda a,u,q:m.ball('e0453f',(cos(a)*q,sin(a)*q,1.5+u*.7),.08,n=7,m=5))(i*2.4,u,math.sqrt(1-u*u)*.82) for i,u in enumerate([R.uniform(-.4,.7) for _ in range(16)])]
@item('flowerbed')
def _(m):bed(m,0,0,1.8,.62);[flower(m,(R.uniform(-.75,.75),R.uniform(-.2,.2),.16)) for _ in range(10)];[m.ball(STONE,(-.85+i*.19,-.36,.06),(.11,.09,.08),n=6,m=4,rough=.12,smooth=False) for i in range(10)]
@item('hedge')
def _(m):[m.ball('4f8a3c',(-.88+i*.084,R.uniform(-.08,.08),R.uniform(.2,.55)),(.21,.25,.21),n=7,m=5,rough=.1,jit=.13) for i in range(22)]
@item('pond')
def _(m):
 pond(m,(0,0,0),1.7,1.6);m.cyl('4aa9b8',(0,0,.03),1.62,.05,n=24);[m.cyl('6aa84f',(x,y,.07),.17,.02,n=9) for x,y in((.6,.5),(-.7,-.3),(.1,-.8))];m.ball('f6b7c6',(.6,.5,.12),(.08,.08,.06));[m.cyl('7fa347',(-1.2+i*.09,1.0+R.uniform(-.1,.1),.45),.018,.9,.008,n=4) for i in range(8)]
 m.ball(GOLD,(-.1,.2,.14),(.15,.11,.09));m.ball(GOLD,(0,.17,.27),.075);m.ball('f08a4b',(.08,.15,.26),(.05,.03,.02))
@item('fountain')
def _(m):
 [m.box(STONE,(cos(i*pi/6)*.8,sin(i*pi/6)*.8,.18),(.2,.44,.36),rot=(0,0,i*pi/6),b=.04,jit=.1) for i in range(12)];m.cyl('7fd0dc',(0,0,.26),.74,.04,n=20);m.cyl(STONE,(0,0,.5),.13,.6,n=10);m.cyl(STONE,(0,0,.82),.4,.1,.45,n=16);m.cyl('7fd0dc',(0,0,.875),.38,.02,n=16);m.ball('e9e2cf',(0,0,1.02),(.13,.17,.15));m.ball('e9e2cf',(0,-.13,1.2),.115);[m.ball('e9e2cf',(s_*.08,-.1,1.31),(.035,.03,.06)) for s_ in(-1,1)];[m.cyl('d4f2f5',(cos(a)*.42,sin(a)*.42,.58),.02,.55,n=5) for a in(.5,2.1,3.7,5.3)]
@item('mesh')
def _(m):mesh(m,(-1,0),(1,0));[tuft(m,(x,-.1,0),.7,n=3) for x in(-.6,.5)]
@item('meshgate')
def _(m):
 for s_ in(-1,1):m.box(FRAME,(s_*.94,0,.62),(.12,.12,1.24),b=.02);m.ball(GOLD,(s_*.94,0,1.28),.085)
 m.push((-.88,0,0),(0,0,-1.15));mesh(m,(0,0),(1.05,0),.95,'e8a53c');plate(m,(.52,-.05,.6),.62);m.pop();m.box(OAK,(0,0,.02),(1.8,.3,.03))
@item('fence')
def _(m):picket(m,(-1,0),(1,0))
@item('rail')
def _(m):rail(m,(-1,0),(1,0))
@item('slabs')
def _(m):[m.cyl(R.choice([STONE,'b8ad98','c2b8a4']),(-.68+i%3*.68+R.uniform(-.06,.06),-.68+i//3*.68+R.uniform(-.06,.06),.02),R.uniform(.27,.34),.06,.26,n=7,rot=(0,0,R.uniform(0,3)),jit=.1,smooth=False) for i in range(9)];[tuft(m,(R.uniform(-.8,.8),R.uniform(-.8,.8),0),.6,n=3) for _ in range(4)]
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'goods.py')).read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'decor.py')).read(),dict(globals()))
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'life.py')).read(),dict(globals()))
# Own names, so its helpers never replace the ones above.
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'rooms.py')).read(),dict(globals()))
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'west.py')).read(),dict(globals()))
# What the player's chosen style adds around a house as it grows: k<style>_<stage>. Style 0 garden, 1 seaside, 2 grand hotel.
def ball_tree(m,p,k=1,pot='f4efe6',rim=None):
 m.cyl(pot,(p[0],p[1],p[2]+.15*k),.15*k,.3*k,.2*k,n=14)
 if rim:m.cyl(rim,(p[0],p[1],p[2]+.29*k),.215*k,.04*k,n=14)
 m.cyl('7a5236',(p[0],p[1],p[2]+.4*k),.025*k,.3*k,n=6);m.ball('4f8a3c',(p[0],p[1],p[2]+.62*k),.2*k,n=12,m=8,rough=.04);m.ball('5f9c48',(p[0],p[1],p[2]+.92*k),.14*k,n=11,m=7,rough=.04);m.ball('5f9c48',(p[0],p[1],p[2]+1.12*k),.08*k,n=9,m=6)
@model('k0_2')
def _(m):bed(m,0,0,.95,.36);[m.ball('e8606a',(-.35+i*.23,.02,.4),.055,n=7,m=4) for i in range(4)]
@model('k0_3')
def _(m):m.cyl('b5653f',(0,0,.16),.17,.32,.22,n=12);bush(m,(0,0,.28),.72,berry='e8505b',n=6)
@model('k0_4')
def _(m):
 lantern(m,(0,0),1.35)
 for i in range(10):a=i*1.3;m.ball('5f9440',(cos(a)*.09,sin(a)*.09,.12+i*.11),.075,n=6,m=4,rough=.1);m.ball(['f6a5b8','fff3dd'][i%2],(cos(a+.6)*.13,sin(a+.6)*.13,.16+i*.11),.045,n=6,m=4)
@model('k0_5')
def _(m):
 for s in(-1,1):[m.box(CREAM,(s*.72,y,.85),(.07,.07,1.7),b=.01) for y in(-.14,.14)];[m.box(CREAM,(s*.72,0,.25+i*.3),(.05,.3,.04)) for i in range(5)]
 for i in range(9):a=pi*i/8;m.box(CREAM,(cos(a)*.72,0,1.7+sin(a)*.34),(.06,.38,.06),rot=(0,-a,0))
 for i in range(46):
  t=i/45;a=pi*t;x,z=(cos(a)*.74,1.72+sin(a)*.38) if .2<t<.8 else (-.74 if t>.5 else .74,.15+(t if t<.5 else 1-t)*7.6)
  m.ball(R.choice(['5f9440','6ba54a']),(x+R.uniform(-.06,.06),R.uniform(-.17,.17),z),R.uniform(.07,.11),n=6,m=4,rough=.1)
  if i%2:m.ball(['f6a5b8','e8606a','fff3dd'][i%3],(x+R.uniform(-.08,.08),-.2,z+.02),.06,n=7,m=4)
@model('k0_6')
def _(m):
 m.cyl('e4dcc9',(0,0,.12),.5,.24,.46,n=20);m.cyl('7fd0dc',(0,0,.235),.41,.03,n=20);m.cyl('e4dcc9',(0,0,.42),.07,.4,n=10);m.cyl('e4dcc9',(0,0,.64),.12,.08,.26,n=16);m.cyl('7fd0dc',(0,0,.685),.23,.02,n=16);m.cyl('e4dcc9',(0,0,.8),.035,.2,n=8);m.ball('f6a5b8',(0,0,.95),.1,n=9,m=6)
 for i in range(12):a=i*pi/6;flower(m,(cos(a)*.58,sin(a)*.58,0),['e8606a','f5c242','fff3dd'][i%3],.9)
 [m.ball('dff5fa',(cos(a)*.27,sin(a)*.27,.52-k*.12),.03,n=5,m=3) for a in(0,1.05,2.1,3.14,4.2,5.2) for k in range(3)]
@model('k1_2')
def _(m):
 for x in(-.38,0,.38):m.cyl('8a5636',(x,0,.22),.07,.44,.06,n=9);m.cyl(CREAM,(x,0,.36),.075,.06,n=9)
 for x in(-.38,0):m.rope('d9bd8a',(x,0,.33),(x+.38,0,.33),.1,.022)
 m.push((0,-.1,.22),(pi/2,0,0),.5);[m.cyl(['e8505b','fffaf0'][i%2],(cos(i*pi/4+.39)*.26,sin(i*pi/4+.39)*.26,0),.11,.1,n=10) for i in range(8)];m.pop()
@model('k1_3')
def _(m):barrel(m,(0,0,0),.95,'5b8fb0');[tuft(m,(cos(a)*.08,sin(a)*.08,.5),1.5,'8fae5a',5) for a in(0,2,4)];[m.ball('9fc7e8',(cos(a)*.12,sin(a)*.12,.74),.07,n=7,m=4) for a in(0,1.3,2.6,3.9,5.2)]
@model('k1_4')
def _(m):
 # A small lighthouse lamp.
 for i in range(4):m.cyl(['d2473c','fffaf0'][i%2],(0,0,.14+i*.26),.2-.022*i,.26,.18-.022*i,n=14)
 m.cyl('3c4a50',(0,0,1.09),.17,.05,n=12);m.cyl('ffd36b',(0,0,1.22),.085,.2,n=10);m.cyl('d2473c',(0,0,1.38),.14,.14,.01,n=12);m.ball(GOLD,(0,0,1.47),.03,n=6,m=4)
@model('k1_5')
def _(m):
 for s in(-1,1):m.cyl(CREAM,(s*.74,0,.95),.05,1.9,n=9);m.ball(GOLD,(s*.74,0,1.94),.08,n=9,m=6);m.cyl('d9bd8a',(s*.74,0,.55),.07,.12,n=9)
 bunting(m,(-.74,0,1.82),(.74,0,1.82),.2);q=m.rope('d9bd8a',(-.74,-.03,1.55),(.74,-.03,1.55),.16,.014,10);[m.ball('ffd36b',(p.x,p.y,p.z-.05),.05,n=8,m=5) for p in q[1:-1]]
@model('k1_6')
def _(m):
 # A golden anchor over a shell basin.
 m.cyl('e9dfc8',(0,0,.1),.5,.2,.44,n=18);m.cyl('6fc3d4',(0,0,.2),.42,.03,n=18);[m.ball(['fff3dd','f3c4b0'][i%2],(cos(i*pi/6)*.5,sin(i*pi/6)*.5,.14),(.11,.11,.08),n=7,m=4) for i in range(12)]
 m.cyl('e9dfc8',(0,0,.32),.15,.26,.1,n=12);m.cyl(GOLD,(0,0,.85),.045,.85,n=10);m.box(GOLD,(0,0,1.12),(.42,.07,.07),b=.015);[m.ball(GOLD,(s*.22,0,1.12),.055,n=8,m=5) for s in(-1,1)]
 for i in range(10):a=i*2*pi/10;m.ball(GOLD,(cos(a)*.085,0,1.35+sin(a)*.085),.03,n=6,m=4)
 for i in range(11):a=pi+pi*i/10;m.ball(GOLD,(cos(a)*.33,0,.8+sin(a)*.33),.05,n=8,m=5)
 for s in(-1,1):m.cyl(GOLD,(s*.33,0,.87),.1,.16,.005,n=8)
@model('k2_2')
def _(m):
 for x in(-.3,.3):ball_tree(m,(x,0,0),.62,rim=GOLD)
 m.box('f4efe6',(0,0,.04),(.95,.34,.08),b=.02);m.box(GOLD,(0,-.18,.045),(.95,.015,.03))
@model('k2_3')
def _(m):m.cyl('f4efe6',(0,0,.08),.2,.16,.12,n=14);m.cyl('f4efe6',(0,0,.32),.13,.34,.25,n=16);m.cyl(GOLD,(0,0,.48),.26,.04,n=16);[m.ball(['fffaf0','f3c4d0'][i%2],(cos(i*2.4)*.035*i**.6*2,sin(i*2.4)*.035*i**.6*2,.6-.012*i),.085,n=8,m=5) for i in range(11)];[m.ball('5f9440',(cos(i*.8)*.21,sin(i*.8)*.21,.5),.06,n=6,m=4) for i in range(8)]
@model('k2_4')
def _(m):
 # Brass lamp with three globes.
 m.cyl('f4efe6',(0,0,.09),.17,.18,.13,n=14);m.cyl(GOLD,(0,0,.75),.032,1.2,n=8);m.ball(GOLD,(0,0,.5),.055,n=8,m=5);m.box(GOLD,(0,0,1.2),(.5,.03,.03))
 for x,z in((-.25,1.33),(.25,1.33),(0,1.5)):m.ball('ffe9a8',(x,0,z),.11,n=12,m=8,jit=.01);m.cyl(GOLD,(x,0,z-.11),.05,.04,n=8);m.ball(GOLD,(x,0,z+.12),.025,n=6,m=4)
@model('k2_5')
def _(m):
 # An entrance of white columns with a golden paw over it.
 for s in(-1,1):m.box('f4efe6',(s*.76,0,.07),(.3,.3,.14),b=.02);m.cyl(WHITE,(s*.76,0,.85),.1,1.45,.08,n=14);m.cyl(GOLD,(s*.76,0,1.58),.12,.06,n=14);m.cyl(GOLD,(s*.76,0,.18),.12,.05,n=14)
 m.box(WHITE,(0,0,1.7),(1.95,.32,.18),b=.02);m.box(GOLD,(0,0,1.81),(2.0,.36,.04),b=.01);m.prism(WHITE,[(-.8,1.83),(.8,1.83),(0,2.2)],-.12,.12);plate(m,(0,-.14,1.97),.62) if 'plate' in globals() else None
 for i in range(9):m.ball('ffd36b',(-.8+i*.2,-.18,1.6),.032,n=6,m=4)
@model('k2_6')
def _(m):
 # A marble basin with a golden paw.
 m.cyl('d9cfc0',(0,0,.05),.56,.1,n=24);m.cyl('f4efe6',(0,0,.17),.5,.2,.47,n=24);m.cyl(GOLD,(0,0,.275),.5,.035,n=24);m.cyl('7fd0dc',(0,0,.285),.42,.03,n=24);m.cyl('f4efe6',(0,0,.5),.09,.45,n=12);m.cyl(GOLD,(0,0,.73),.15,.05,n=14)
 m.ball(GOLD,(0,0,.95),(.19,.09,.16),n=14,m=9)
 for x,z in((-.2,1.1),(-.075,1.22),(.075,1.22),(.2,1.1)):m.ball(GOLD,(x,0,z),(.07,.055,.09),n=10,m=7)
 [m.ball('e6f8fb',(cos(a)*(.12+k*.1),sin(a)*(.12+k*.1),.66-k*k*.1),.03,n=5,m=3) for a in [i*pi/4 for i in range(8)] for k in range(3)]
# Everything with walls gets two finer versions: b05_2, b05_3, w_pot_2 ...
def finer(fn,k):
 def go(m):
  global LUX
  LUX=k
  try:fn(m)
  finally:LUX=1
 return go
for _n,_f,_s,_k in list(JOBS):
 if _n[:1]=='b' and _n[1:].isdigit() or _n[:2]=='w_' and _n not in('w_dish','w_tank') or _n in('start1','start2','start3','start4'):
  for _g in(2,3):JOBS.append((f'{_n}_{_g}',finer(_f,_g),_s,dict(_k)))
part,parts=[int(x) for x in sys.argv[sys.argv.index('--')+1:][:2]]
only=sys.argv[sys.argv.index('--')+3:]
bpy.ops.wm.read_factory_settings(use_empty=True)
for i,(name,fn,seed,kw) in enumerate(JOBS):
 if only and name not in only or i%parts!=part:continue
 m=M(seed);close=name[:2] in('t_','g_','e_');m.fine=close or name[:5]=='room_';m.leafy=name[0] in 'bkwh' or name[:5]=='start';fn(m)
 if close and name[:2]!='t_' and sum(len(f)-2 for f in m.f)>8000:
  # Many small parts, like a wreath: each of them needs less.
  m=M(seed);m.fine=.6;fn(m)
 kw.setdefault('fixed',name[0]=='b' and name[1:3].isdigit() and name[:3] not in('b35','b40','b47') or name in('site','plot','plank','signpost','cliff'));kw.setdefault('soft',close);m.save(name,**kw)
 if m.vents:
  # Where smoke comes out, for the game: x, height, depth.
  os.makedirs('.local/vents',exist_ok=True);open(f'.local/vents/{name}','w').write(','.join(f'{v:.2f}' for v in(m.vents[0].x,m.vents[0].z,-m.vents[0].y)))
if not only:bpy.ops.wm.save_as_mainfile(filepath=f'{os.getcwd()}/art/source/Village{part}.blend',compress=True)
