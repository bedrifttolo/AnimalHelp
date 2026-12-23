# Rooms seen from inside, and the things Ada works with. Runs inside village.py after goods.py. All own shapes.
WALL='f6e7c8';PANEL='f0dcb4';MINT='8fc9b4'
def boards(m,c,x0,x1,z0,z1,y,w=.3,t=.08):
 n=max(1,round((x1-x0)/w));w=(x1-x0)/n
 m.box(PALE,((x0+x1)/2,y+t*.55,(z0+z1)/2),(x1-x0+.02,.05,z1-z0),jit=0)
 for i in range(n):m.box(c,(x0+w*(i+.5),y,(z0+z1)/2),(w-.012,t,z1-z0),jit=.035)
def sidewall(m,c,c2,x,y0,y1,s_):
 n=round((y1-y0)/.3);w=(y1-y0)/n
 for i in range(n):m.box(c2,(x,y0+w*(i+.5),.5),(.08,w-.012,1.0),jit=.035);m.box(c,(x,y0+w*(i+.5),2.15),(.08,w-.012,2.3),jit=.035)
 m.box(PALE,(x+s_*.05,(y0+y1)/2,1.65),(.05,y1-y0,3.3),jit=0);m.box('d9b983',(x-s_*.07,(y0+y1)/2,1.0),(.07,y1-y0,.08));m.box('d9b983',(x-s_*.07,(y0+y1)/2,.08),(.06,y1-y0,.18))
def floor(m,x0,x1,y0,y1,c=('b9794a','a96a3f','c48655'),z=0):
 r=0;y=y0
 while y<y1-.01:
  x=x0-(r%3)*.7
  while x<x1:
   a,b=max(x,x0),min(x+2.1,x1)
   if b-a>.05:m.box(R.choice(c),((a+b)/2,y+.14,z-.04),(b-a-.012,.27,.08),jit=.06)
   x+=2.1
  y+=.28;r+=1
def ivy(m,p,n=14,w=.5,h=.9):
 for i in range(n):m.ball(R.choice(['5f9440','6fa84a','4f8a3c']),(p[0]+R.uniform(-w,w)*(1-i/n*.5),p[1]-R.uniform(.02,.1),p[2]-h*i/n),(.085,.03,.075),rot=(R.uniform(-.4,.4),R.uniform(-.7,.7),0),n=6,m=4,jit=.14)
def bigwindow(m,x0,x1,z0,z1,y,n=3):
 for x in(x0,x1):m.box(OAK,(x,y-.05,(z0+z1)/2),(.13,.2,z1-z0+.24),b=.025)
 for z in(z0,z1):m.box(OAK,((x0+x1)/2,y-.05,z),(x1-x0+.3,.24 if z==z0 else .2,.13),b=.025)
 for i in range(1,n):m.box(PALE,(x0+(x1-x0)*i/n,y-.03,(z0+z1)/2),(.075,.1,z1-z0))
 m.box(PALE,((x0+x1)/2,y-.03,z0+(z1-z0)*.7),(x1-x0,.09,.06))
def bunting(m,a,b,sag=.22,n=9):
 q=m.rope('e9dcc0',a,b,sag,.01,n)
 for i in range(n):
  p=(q[i]+q[i+1])/2;m.prism(['c44f42','f5e8cc','2f6a80','f0b23c'][i%4],[(p.x-.1,p.z),(p.x+.1,p.z),(p.x,p.z-.24)],p.y-.012,p.y+.012)
def rug(m,p,r,cs=('e2b45c','d29f45','efcb7e')):
 k=int(r/.09)
 for i in range(k):
  q=r*(1-i/k);m.cyl(cs[i%len(cs)],(p[0],p[1],p[2]+.012+i*.0022),q,.024,n=36,jit=.03)
def cushion(m,c,p,d,trim=None):
 m.ball(c,p,(d[0]/2,d[1]/2,d[2]/2),n=18,m=8)
 if trim:
  for i in range(22):a=i*pi/11;m.ball(trim,(p[0]+cos(a)*d[0]*.49,p[1]+sin(a)*d[1]*.49,p[2]),.028,n=6,m=4)
def books(m,x0,x1,y,z,h=.26):
 x=x0
 while x<x1-.05:
  w=R.uniform(.045,.08);k=h*R.uniform(.75,1);m.box(R.choice(['c44f42','2f6a80','f0b23c','5f9440','f3e3c3','8a6bb0']),(x+w/2,y,z+k/2),(w-.006,.2,k),rot=(0,R.uniform(-.04,.04),0),jit=.08);x+=w
def basket(m,p,r=.24,h=.3,c='cf9f5c'):
 for i in range(6):m.cyl(c,(p[0],p[1],p[2]+h*(i+.5)/6),r*(.86+.03*i),h/6+.01,r*(.89+.03*i),n=16,jit=.1)
 m.cyl('a97a40',(p[0],p[1],p[2]+h),r*1.07,.035,n=16);m.cyl(DARK,(p[0],p[1],p[2]+h-.02),r*.94,.05,n=16)
def frame(m,p,c,kind,w=.34,h=.42):
 m.box(OAK,p,(w,.05,h),b=.015);m.box('f8efdc',(p[0],p[1]-.02,p[2]),(w-.07,.04,h-.07))
 m.ball(c,(p[0],p[1]-.045,p[2]-.02),(.085,.02,.08),n=12)
 for x in(-1,1):
  if kind=='cat':m.prism(c,[(p[0]+x*.02,p[2]+.03),(p[0]+x*.085,p[2]+.02),(p[0]+x*.075,p[2]+.105)],p[1]-.05,p[1]-.03)
  else:m.ball(DARK,(p[0]+x*.085,p[1]-.045,p[2]-.02),(.028,.02,.06),n=8)
  m.ball(INK,(p[0]+x*.032,p[1]-.066,p[2]),.011,n=6,m=4)
 m.ball(INK,(p[0],p[1]-.068,p[2]-.035),.013,n=6,m=4)
def pot(m,p,c='f3ead6',k=1):
 m.cyl(c,(p[0],p[1],p[2]+.13*k),.12*k,.26*k,.16*k,n=14);m.cyl(c,(p[0],p[1],p[2]+.26*k),.175*k,.04*k,n=14);m.cyl(SOIL,(p[0],p[1],p[2]+.275*k),.14*k,.03*k,n=12)
 for i in range(5):m.ball('4f86a0',(p[0]+(i-2)*.055*k,p[1]-.145*k,p[2]+.13*k),.018*k,n=6,m=4)
def lampshade(m,p):
 m.rope(INK,(p[0],p[1],p[2]+.9),p,0,.012,2);m.cyl(SEA,(p[0],p[1],p[2]-.06),.26,.2,.08,n=16);m.ball('ffe9a8',(p[0],p[1],p[2]-.17),.09,n=10)
@S('room_view',ground=False,dark=.8)
def _(m):
 m.box('5aa3bd',(0,34,-1.25),(150,64,.1),jit=0)
 for i in range(26):m.box('86c8dc',(R.uniform(-26,26),R.uniform(5,38),-1.19),(R.uniform(.8,3),.09,.02))
 def ridge(y,c,h,n,cap=None,x0=-46,x1=46):
  pts=[(x0,-1.3)]+[(x0+(x1-x0)*i/n,h*(R.uniform(.45,1) if i%2 else R.uniform(.3,.6))) for i in range(n+1)]+[(x1,-1.3)];m.prism(c,pts,y,y+3)
  if cap:
   for i in range(2,len(pts)-2):
    if pts[i][1]>h*.7:
     x,z=pts[i];a,b=pts[i-1],pts[i+1];t=.3;m.prism(cap,[(x,z+.02),(x+(b[0]-x)*t,z+(b[1]-z)*t),(x+(b[0]-x)*t*.45,z+(b[1]-z)*t*.75),(x,z+(b[1]-z)*t*.5),(x+(a[0]-x)*t*.45,z+(a[1]-z)*t*.75),(x+(a[0]-x)*t,z+(a[1]-z)*t)],y-.12,y-.02)
 ridge(58,'8fb4cc',13,13,'f6fafc',-60,60);ridge(48,'7fa6b4',8.4,16,'eef5f8',-56,56);ridge(40,'7fae7c',4.4,17,None,-52,52)
 for x,y,k in((-5.5,19,1.0),(11,23,1.15)):
  for i in range(12):m.ball(R.choice(['a39c8c','8d8a80']),(x+R.uniform(-1.9,1.9)*k,y+R.uniform(-.4,.4),-1.1),(R.uniform(.5,.9)*k,.6*k,R.uniform(.3,.5)*k),n=8,m=5,rough=.12)
  m.ball('7fae55',(x,y,-.85),(1.9*k,.7*k,.42*k),n=16,m=6)
 for i,c in enumerate((RED,'fbf4e4',RED,'fbf4e4')):m.cyl(c,(-5.5,19,-.2+i*.55),.42-.05*i,.56,.37-.05*i,n=14)
 m.cyl('ffe08a',(-5.5,19,2.05),.2,.34,n=12);m.cyl(RED,(-5.5,19,2.33),.3,.26,.02,n=12);m.cyl(INK,(-5.5,19,1.86),.33,.06,n=14)
 m.push((-4.3,18.8,-.5));m.box(RED,(0,0,.22),(.9,.6,.5));m.prism('8b3a30',[(-.55,.45),(.55,.45),(0,.85)],-.34,.34);m.pop()
 for x,y in((3,14),(-14,24)):m.ball('fbf4e4',(x,y,-1.1),(.6,.2,.2),n=10);m.prism('fff8e8',[(x-.05,-.95),(x+.75,-.95),(x-.05,1.0)],y-.01,y+.01)
@S('room_garden',ground=False,dark=.75,soft=True)
def _(m):
 for i in range(26):
  x=-7+i*.62+R.uniform(-.2,.2);y=R.uniform(3.0,3.5);m.ball(R.choice(['6fa84a','5f9440','7fb556']),(x,y,.42),(.34,.25,.42),n=14,m=9,rough=.04,jit=.1)
  if i%2:
   for j in range(5):m.ball(R.choice(['b583c9','e8748a','f5e2f0','8a6bb0']),(x+.1,y-.22,.75+j*.075),.05-.006*j,n=6,m=4)
@S('room_clinic',dark=.5,soft=True)
def _(m):
 floor(m,-4.6,8.0,-3.0,2.2)
 Y=2.2
 sidewall(m,WALL,PANEL,-4.62,-3.0,2.2,-1);sidewall(m,WALL,PANEL,8.0,-3.0,2.2,1)
 # Back wall with two openings
 for a,b,z0,z1 in((-4.6,-3.35,0,3.3),(-3.35,-.35,0,1.12),(-3.35,-.35,2.75,3.3),(-.35,3.3,0,3.3),(3.3,5.9,0,1.05),(3.3,5.9,2.7,3.3),(5.9,8.0,0,3.3)):
  boards(m,WALL if z0 else PANEL,a,b,z0,min(z1,1.0),Y) if z0<1 else None
  if z1>1.0:boards(m,WALL,a,b,max(z0,1.0),z1,Y)
 for a,b in((-4.6,6.15),(7.35,8.0)):m.box('d9b983',((a+b)/2,Y-.07,.08),(b-a,.06,.18),b=.01)
 for a,b in((-4.6,-3.35),(-.35,3.3),(5.9,6.15)):m.box('d9b983',((a+b)/2,Y-.07,1.0),(b-a,.07,.08),b=.01)
 bigwindow(m,-3.35,-.35,1.12,2.75,Y);bigwindow(m,3.3,5.9,1.05,2.7,Y,2)
 m.box(OAK,(1.7,Y-.15,3.25),(12.8,.26,.24),b=.03)
 for x in(-3.8,-1.2,1.4,4.0,6.6):m.box('9a6440',(x,.6,3.42),(.2,3.4,.2),b=.03)
 bunting(m,(-3.6,Y-.3,3.1),(.3,Y-.3,3.1));bunting(m,(2.9,Y-.3,3.1),(6.3,Y-.3,3.1),.2,7)
 ivy(m,(-3.45,Y-.12,3.0),24,.3,1.7);ivy(m,(-.2,Y-.12,3.0),18,.22,1.1);ivy(m,(6.0,Y-.12,3.0),18,.22,1.2)
 # Sill things
 for x,c in((-3.0,'f3ead6'),(-.75,'c97b4a'),(5.5,'f3ead6')):
  pot(m,(x,Y-.2,1.19 if x<3 else 1.12),c,.75)
  for i in range(9):a=i*2.4;m.ball(R.choice(['e8748a','f29bb0','f5c6d2']) if i%3 else LEAF,(x+cos(a)*.13,Y-.2+sin(a)*.08,1.5+R.uniform(-.06,.13)),.075,n=7,m=5)
 # Wall signs, pictures and clock
 m.push((.35,Y-.1,2.3));plate(m,(0,0,0),1.3);m.pop()
 frame(m,(.2,Y-.08,1.55),'4a4f5c','dog');frame(m,(.62,Y-.08,1.5),'e8963c','cat',.3,.36)
 # Shelf with first aid box, books and jars
 for x in(1.15,2.85):m.box(OAK,(x,Y-.28,1.3),(.09,.42,2.6),b=.015)
 m.box('a9714a',(2.0,Y-.08,1.3),(1.7,.05,2.6))
 for z in(.08,.62,1.16,1.7,2.24,2.6):m.box(OAK,(2.0,Y-.28,z),(1.75,.44,.06),b=.012)
 books(m,1.25,1.95,Y-.28,.65);basket(m,(2.45,Y-.28,.65),.17,.24);books(m,1.95,2.75,Y-.28,1.73);basket(m,(1.55,Y-.28,.11),.2,.28);m.ball('f4ead6',(1.55,Y-.3,.42),(.18,.15,.1),n=10);basket(m,(2.4,Y-.28,.11),.2,.28,'b98a55')
 m.box('d2473c',(1.62,Y-.3,1.34),(.5,.26,.3),b=.03);m.box('fff6e2',(1.62,Y-.44,1.34),(.17,.02,.055));m.box('fff6e2',(1.62,Y-.44,1.34),(.055,.02,.17));m.box(DARK,(1.62,Y-.3,1.52),(.2,.04,.05))
 for i,c in enumerate(('8fd0dc','f5c242','e8748a')):m.cyl(c,(2.1+i*.22,Y-.3,1.29),.075,.2,n=12);m.cyl('f7f1e2',(2.1+i*.22,Y-.3,1.4),.08,.04,n=12)
 for i,c in enumerate(('6fb7a6','f0963c','c9bfa8')):m.cyl(c,(1.35+i*.2,Y-.3,1.86),.07,.24,n=12);m.cyl('f7f1e2',(1.35+i*.2,Y-.3,2.0),.03,.06,n=8)
 pot(m,(1.4,Y-.28,2.63),'c97b4a',.7);ivy(m,(1.45,Y-.42,2.86),16,.2,.6);basket(m,(2.4,Y-.28,2.63),.2,.2)
 # Blue door
 door(m,6.75,Y-.06,'3f7fa0',h=2.15,w=.95,z0=0.0);m.box(GLASS,(6.75,Y-.13,1.55),(.55,.04,.6));m.box('3f7fa0',(6.75,Y-.16,1.55),(.05,.04,.6));m.box('3f7fa0',(6.75,Y-.16,1.55),(.55,.04,.05))
 # Exam table: drawers below, soft mint top with a low rim
 m.box('c89258',(0,0,.36),(1.55,.74,.66),b=.03)
 for i in range(3):
  for z in(.2,.5):m.box('dba868',(-.5+i*.5,-.385,z),(.46,.04,.26),b=.012);m.ball(GOLD,(-.5+i*.5,-.42,z),.03,n=7,m=5)
 m.box(OAK,(0,0,.71),(2.02,1.06,.09),b=.03);m.box(MINT,(0,0,.785),(1.86,.92,.08),b=.035);m.box('a9dbc8',(0,0,.815),(1.7,.78,.05),b=.02)
 for x in(-.7,.7):
  for y in(-.3,.3):m.box(DARK,(x,y,.03),(.12,.12,.07))
 # Rolling cart
 m.push((1.62,.35,0))
 for x in(-.3,.3):
  for y in(-.22,.22):m.cyl('b9c7c9',(x,y,.42),.022,.78,n=8);m.ball(INK,(x,y,.045),.045,n=8)
 for z in(.3,.8):m.box('e4eef0',(0,0,z),(.72,.54,.035),b=.012);m.box('b9c7c9',(0,-.26,z+.03),(.72,.02,.06));m.box('b9c7c9',(0,.26,z+.03),(.72,.02,.06))
 for i,c in enumerate(('f4ead6','e8f0ee','f0c8c0')):m.box(c,(-.2,.02,.35+i*.06),(.28,.34,.055),b=.02)
 m.cyl('8fd0dc',(.17,.08,.43),.09,.22,n=12);m.pop()
 # Floor scale and a stool for Ada
 m.box('dfe7e6',(-2.55,.9,.06),(.8,.62,.1),b=.03);m.box('7fa6b4',(-2.55,.9,.118),(.7,.5,.02));m.cyl('b9c7c9',(-2.55,1.25,.55),.03,1.0,n=8);m.ball('fff6e2',(-2.55,1.22,1.08),(.17,.05,.17),n=16);m.box(RED,(-2.52,1.165,1.11),(.015,.01,.12),rot=(0,.5,0))
 m.cyl(OAK,(-1.0,1.35,.52),.21,.07,n=16)
 for i in range(3):a=i*2.09;m.cyl(OAK,(-1.0+cos(a)*.13,1.35+sin(a)*.13,.26),.025,.52,n=6,rot=(sin(a)*-.12,cos(a)*.12,0))
 lampshade(m,(.05,.35,2.72));lampshade(m,(4.4,.5,2.8))
 # Rest corner: rug, window seat, sheltered nook, toys
 rug(m,(4.35,-.2,0),1.55)
 m.box('c89258',(4.75,1.62,.2),(1.7,.92,.4),b=.03);[m.box('dba868',(4.33+i*.83,1.15,.2),(.76,.03,.3),b=.01) for i in range(2)];m.box('e9d3a4',(4.75,1.6,.43),(1.64,.88,.08),b=.03);cushion(m,'4f8fa6',(4.75,1.55,.47),(1.3,.78,.2),'f4ead6');cushion(m,'f4ead6',(4.75,1.52,.52),(1.02,.6,.12))
 m.ball('c44f42',(5.4,1.9,.68),(.24,.1,.22),n=12);m.ball('f0dcb4',(5.1,1.98,.66),(.22,.09,.2),n=12)
 m.push((2.72,1.35,0))
 m.box('b98652',(0,.42,.5),(1.24,.06,1.0));[m.box('c99a63',(x,0,.45),(.08,.86,.9),b=.02) for x in(-.6,.6)]
 for i in range(11):a=pi*i/10;m.box('d2a368',(cos(a)*.62,0,.9+sin(a)*.34),(.2,.94,.06),rot=(0,-a+pi/2,0),b=.012,jit=.08)
 for i in range(9):a=pi*i/8;m.ball(MOSS,(cos(a)*.66,-.44,.92+sin(a)*.36),(.09,.05,.07),n=6,m=4)
 m.box(OAK,(0,-.44,.07),(1.2,.07,.14),b=.02);cushion(m,'8a6bb0',(0,0,.11),(1.12,.8,.2),'f5c242');cushion(m,'c4aadc',(0,-.02,.16),(.86,.6,.12));m.push((0,-.48,1.1));mark(m,'paw',(0,0,0),.3,'fff3d9');m.pop();m.pop()
 basket(m,(6.0,.75,0),.28,.34);[m.ball(c,(6.0+x,.75+y,.4),.1,n=12) for c,x,y in((RED,-.1,0),(GOLD,.1,.06),(SEA,.02,-.12))]
 m.cyl('f3ead6',(3.05,-.95,.05),.17,.1,.15,n=16);m.cyl('6fc0dc',(3.05,-.95,.095),.13,.02,n=16)
@S('room_home',dark=.5,soft=True)
def _(m):
 floor(m,-5.2,5.2,-3.0,2.2,('c89a66','bb8b57','d4a872'));Y=2.2
 sidewall(m,'9cc3b8','e8efe6',-5.2,-3.0,2.2,-1);sidewall(m,'9cc3b8','e8efe6',5.2,-3.0,2.2,1)
 for a,b,z0,z1 in((-5.2,-.9,0,3.3),(-.9,2.3,0,1.05),(-.9,2.3,2.7,3.3),(2.3,5.2,0,3.3)):
  if z0<1:boards(m,'e8efe6',a,b,z0,min(z1,1.0),Y)
  if z1>1.0:boards(m,'9cc3b8',a,b,max(z0,1.0),z1,Y,.42)
 m.box('fff6e2',(0,Y-.07,.09),(10.4,.06,.2),b=.01);m.box('fff6e2',(-3.05,Y-.07,1.0),(4.3,.07,.08));m.box('fff6e2',(3.75,Y-.07,1.0),(2.9,.07,.08))
 bigwindow(m,-.9,2.3,1.05,2.7,Y);[m.box('f5e2b8',(x,Y-.16,1.95),(.34,.12,1.75),b=.05) for x in(-1.1,2.5)];m.box(OAK,(.7,Y-.18,2.88),(4.1,.05,.05))
 # Stove with a small fire
 m.box('8a8f92',(-3.4,1.55,.05),(1.5,1.1,.1),b=.02);m.box('39474d',(-3.4,1.62,.62),(.95,.66,.9),b=.06);m.box('ffb347',(-3.4,1.28,.6),(.6,.03,.44),b=.02);m.box('ff7a2f',(-3.4,1.26,.5),(.42,.03,.2),b=.02);m.box('39474d',(-3.4,1.25,.6),(.03,.03,.46));m.cyl('39474d',(-3.4,1.72,2.2),.11,2.3,n=12);m.cyl(GOLD,(-3.4,1.6,1.1),.52,.05,n=4,rot=(0,0,pi/4));logs(m,(-4.45,1.6,0),6,1.3)
 # Sofa
 m.box('c4664f',(1.0,1.45,.32),(2.5,.9,.4),b=.1);m.box('cf7460',(1.0,1.82,.72),(2.5,.3,.75),b=.12);[m.box('cf7460',(x,1.42,.5),(.32,.95,.6),b=.12) for x in(-.28,2.28)];[m.box('d98672',(x,1.32,.56),(1.02,.72,.18),b=.08) for x in(.5,1.5)];m.ball('f5c242',(.1,1.5,.82),(.24,.1,.22),n=12);m.ball('f4ead6',(1.95,1.52,.82),(.24,.1,.22),n=12)
 rug(m,(0,-.25,0),1.75,('d9825f','f0d9b0','c96d4d','f5e6c8'))
 # Basket bed, lamp, plants, pictures, shelf
 m.push((-1.75,.85,0));basket(m,(0,0,0),.55,.2);cushion(m,'f4ead6',(0,0,.2),(.92,.92,.2));m.pop()
 m.cyl(OAK,(3.15,1.6,.9),.03,1.7,n=8);m.cyl(OAK,(3.15,1.6,.03),.2,.06,n=14);m.cyl('ffe9a8',(3.15,1.6,1.8),.3,.36,.2,n=18)
 pot(m,(4.2,1.5,0),'4f8fa6',1.5);[m.blade(LEAF,(4.2,1.5,.42),R.uniform(.6,1.0),.09,R.uniform(.2,.6),i*.8) for i in range(9)]
 frame(m,(-2.3,Y-.08,1.9),'e0a552','dog',.46,.56);frame(m,(-1.7,Y-.08,1.75),'778293','cat',.36,.42);frame(m,(3.1,Y-.08,2.35),'35333b','dog',.4,.46);m.push((3.9,Y-.1,2.1));mark(m,'heart',(0,0,0),.6,'e8606a');m.pop()
 m.box(OAK,(4.3,Y-.2,1.5),(1.3,.3,.06));books(m,3.75,4.5,Y-.2,1.53);m.box(PALE,(-.35,-.05,.02),(.01,.01,.01));lampshade(m,(0,.6,2.75))
 m.box(OAK,(0,Y-.15,3.25),(10.4,.26,.22),b=.03)
@S('room_dock',ground=False,dark=.55,soft=True)
def _(m):
 for i in range(38):
  x=-5.4+i*.29;m.box(R.choice(['a88256','98744b','b58f62']),(x,-.3,-.05),(.275,4.6,.1),jit=.07)
 for x in(-5.2,-2.6,2.6,5.2):
  for y in(1.9,):m.cyl('8a6844',(x,y,-.1),.11,1.6,.1,n=10);m.cyl('fff3d9',(x,y,.55),.115,.12,n=10);m.cyl('6d5236',(x,y,.71),.13,.05,n=10)
 for a,b in((-5.2,-2.6),(-2.6,2.6),(2.6,5.2)):m.rope('e8d5a8',(a,1.9,.55),(b,1.9,.55),.2,.03,10)
 # Boathouse wall and door on the left, crates and a lamp
 m.push((-4.0,1.35,0));boards(m,'b8503f',-1.6,1.3,0,2.5,.2,.24,.1);[m.box('fff3d9',(x,.12,1.25),(.14,.1,2.5),b=.02) for x in(-1.6,1.3)];m.push((0,.62,0));roof(m,3.1,1.0,2.5,.8,'tile','8b4a3a',.2);m.pop();door(m,-.4,.12,'3f7fa0',h=1.75,w=.85,z0=0);window(m,.68,1.35,.12,.6,.7,shut=None);m.push((-.4,.05,2.35));plate(m,(0,0,0),.9);m.pop();m.pop()
 crate(m,(1.55,.75,0),.8);crate(m,(2.45,.95,0),.62,'e08a3c');crate(m,(1.62,.8,.82),.5);barrel(m,(3.3,.6,0),1.3);lantern(m,(3.95,1.2,0),1.9);m.cyl('d9b98a',(-1.75,.7,.06),.36,.12,n=18);m.cyl('b98e5a',(-1.75,.7,.1),.2,.1,n=14)
 m.cyl('d2473c',(-2.6,1.77,.32),.3,.09,rot=(pi/2,0,0),n=20);m.cyl('fff6e2',(-2.6,1.71,.32),.31,.05,rot=(pi/2,0,0),n=4);m.cyl('7fa6b4',(-2.6,1.69,.32),.17,.09,rot=(pi/2,0,0),n=18)
 for i in range(9):m.ball(R.choice(['a39c8c','8d8a80']),(-6+i*1.5,2.7+R.uniform(-.2,.3),-.9),(.7,.5,.4),n=8,m=5,rough=.12)
# ---------------------------------------------------------------- instruments, held in the hand: tip towards -Y
def tiles(m,x0,x1,y0,y1,k=.56,c=('f7efdd','bfe0d6')):
 for i in range(int((x1-x0)/k)+1):
  for j in range(int((y1-y0)/k)+1):m.box(c[(i+j)%2],(x0+k*(i+.5),y0+k*(j+.5),-.04),(k-.012,k-.012,.08),b=.012,jit=.03)
def paper(m,c,c2,x0,x1,z0,z1,y,w=.26):
 """Striped wallpaper with a panelled lower half."""
 n=round((x1-x0)/w);w=(x1-x0)/n
 for i in range(n):m.box(c if i%2 else c2,(x0+w*(i+.5),y,(z0+z1)/2),(w,.06,z1-z0),jit=.01)
def wain(m,c,x0,x1,y,h=1.0,w=.5):
 m.box(c,((x0+x1)/2,y,h/2),(x1-x0,.07,h),jit=.01);n=max(1,round((x1-x0)/w));w=(x1-x0)/n
 for i in range(n):m.box(c,(x0+w*(i+.5),y-.045,h*.52),(w-.12,.03,h*.62),b=.014,jit=.02)
 m.box('fffaf0',((x0+x1)/2,y-.07,h),(x1-x0,.12,.07),b=.02);m.box('fffaf0',((x0+x1)/2,y-.05,.09),(x1-x0,.08,.18),b=.02)
def bottle(m,p,c,h=.2,r=.05,cap='fff6e2'):m.cyl(c,(p[0],p[1],p[2]+h/2),r,h,n=14);m.cyl(c,(p[0],p[1],p[2]+h+.015),r,.03,r*.5,n=14);m.cyl(cap,(p[0],p[1],p[2]+h+.06),r*.42,.07,n=10);m.box('fff6e2',(p[0],p[1]-r*.96,p[2]+h*.48),(r*1.1,.012,h*.42),b=.005)
def hanger_(m,p,c,c2,kind=0):
 m.rope('b9c7c9',(p[0],p[1],p[2]+.16),(p[0],p[1],p[2]+.05),0,.012,2);m.box('c99a63',(p[0],p[1],p[2]+.04),(.05,.34,.035),b=.012);m.box(c,(p[0],p[1],p[2]-.2),(.085,.36,.42),b=.04);m.box(c2,(p[0],p[1],p[2]-.38),(.09,.37,.06),b=.02);[m.ball(c,(p[0],p[1]+q*.2,p[2]-.1),(.045,.07,.1),n=10) for q in(-1,1)]
 if kind:[m.ball(c2,(p[0]-.045,p[1]+R.uniform(-.13,.13),p[2]-R.uniform(.05,.3)),.022,n=7) for _ in range(9)]
@S('room_salon',dark=.52,soft=True)
def _(m):
 Y=2.2;tiles(m,-5.0,5.6,-3.0,2.2);sidewall(m,'d8ece4','eef6f0',-5.02,-3.0,2.2,-1);sidewall(m,'d8ece4','eef6f0',5.5,-3.0,2.2,1)
 for a,b in((-5.0,-4.2),(-1.7,5.5)):paper(m,'cfe8de','e2f3ec',a,b,1.0,3.3,Y)
 paper(m,'cfe8de','e2f3ec',-4.2,-1.7,2.8,3.3,Y);wain(m,'fbf4e4',-5.0,5.5,Y-.02);bigwindow(m,-4.2,-1.7,1.08,2.8,Y,2)
 for x,s_ in((-4.28,1),(-1.62,-1)):
  for i in range(5):m.ball('ffd9e2',(x+s_*(i*.075),Y-.16-.03*(i%2),2.0),(.06,.05,.86),n=12)
  m.ball('f29bb0',(x+s_*.14,Y-.2,1.72),(.22,.08,.05),n=12)
 m.cyl(GOLD,(-2.95,Y-.16,2.88),.028,3.1,rot=(0,pi/2,0),n=10);[m.ball(GOLD,(x,Y-.16,2.88),.06) for x in(-4.5,-1.4)]
 m.box('fffaf0',(.25,Y-.1,3.26),(10.5,.24,.16),b=.04);[m.box('fffaf0',(x,.6,3.44),(.18,3.4,.16),b=.03) for x in(-3.6,-1.2,1.2,3.6)]
 bunting(m,(-1.3,Y-.25,3.12),(4.9,Y-.25,3.12),.28,17)
 # Bath with golden feet, mixer tap and shower
 m.push((-2.75,.25,0));rug(m,(.1,-.35,0),1.35,('ffd9e2','fff4f0','f8b9c8'))
 for i,(z,r) in enumerate(((.20,.80),(.30,.92),(.42,1.0),(.54,1.05),(.64,1.09))):m.push((0,0,z),k=(1,.56,1));m.cyl('fffdf8',(0,0,0),r*.92,.125,r*.985,n=36,jit=.005);m.pop()
 m.push((0,0,.715),k=(1,.60,1));ring(m,'ffffff',(0,0,0),1.05,.05,n=40);m.pop();m.push((0,0,.60),k=(1,.56,1));m.cyl('9adcf0',(0,0,0),.96,.03,n=36);m.pop()
 [m.ball(R.choice(['ffffff','f3fbff','e6f6fd']),(cos(a)*r,sin(a)*r*.52,.63+R.uniform(0,.05)),R.uniform(.06,.13),n=12) for a,r in[(R.uniform(0,6.3),R.uniform(.66,.92)) for _ in range(30)]]
 for x in(-.68,.68):
  for y in(-.32,.32):m.ball(GOLD,(x,y,.08),(.1,.08,.08),n=12);m.ball(GOLD,(x*.96,y*.94,.17),(.06,.05,.09),n=10)
 m.cyl('dfe7ea',(-.98,.42,1.05),.03,1.3,n=12);m.cyl('dfe7ea',(-.80,.32,1.70),.025,.42,rot=(0,pi/2,.5),n=10);m.cyl('dfe7ea',(-.60,.21,1.62),.13,.07,.05,n=18);m.box('dfe7ea',(-.98,.38,.86),(.26,.09,.09),b=.03);[m.ball(c,(-.98+x,.34,.93),.045,n=10) for x,c in((-.09,RED),(.09,'4fb0e8'))];m.pop()
 # Bottles and folded towels by the bath
 m.box('c89258',(-4.35,1.75,.42),(.95,.62,.84),b=.03);[m.box('dba868',(-4.35,1.42,z),(.84,.03,.34),b=.014) for z in(.23,.61)];[m.ball(GOLD,(-4.35,1.39,z),.035) for z in(.23,.61)]
 for i,(c,h) in enumerate((('ff9db8',.24),('8fd0ea',.2),('b9a0e8',.27),('ffd27a',.19))):bottle(m,(-4.68+i*.16,1.66,.84),c,h,.058)
 for i,c in enumerate(('ffd9e2','fffaf0','bfe0d6','ffe9b0')):m.box(c,(-4.12,1.88,.89+i*.085),(.36,.3,.08),b=.035)
 pot(m,(-3.5,Y-.2,1.14),'f3ead6',.8);pot(m,(-2.3,Y-.2,1.14),'ffd9e2',.8)
 for q in(-3.5,-2.3):
  for i in range(16):a=i*2.4;m.ball(R.choice(['ff8fb3','ffc3d6','fff0f5','c39af0']) if i%4 else LEAF,(q+cos(a)*.17,Y-.2+sin(a)*.1,1.5+R.uniform(-.07,.2)),.075,n=10)
 # Styling table on a brass foot, mirror with warm bulbs
 m.cyl('b9c7c9',(0,.1,.03),.42,.07,.36,n=30);m.cyl('dfe7ea',(0,.1,.4),.08,.72,n=16);m.cyl(OAK,(0,.1,.755),.74,.08,.78,n=36);m.cyl(MINT,(0,.1,.815),.72,.06,.70,n=36);m.cyl('a9dbc8',(0,.1,.84),.64,.02,n=36)
 m.push((.05,Y-.08,1.95));m.cyl('fffaf0',(0,0,0),.80,.10,rot=(pi/2,0,0),n=40);m.cyl('d5ecf2',(0,-.055,0),.66,.03,rot=(pi/2,0,0),n=40);[m.ball('fff7e0',(cos(i*pi/7)*.73,-.09,sin(i*pi/7)*.73),.055,n=10) for i in range(14)];m.prism('eaf7fa',[(-.4,-.3),(-.24,-.44),(.42,.28),(.28,.42)],-.076,-.074);m.pop()
 m.box('fffaf0',(.05,Y-.24,1.02),(1.9,.36,.06),b=.02)
 for i,(c,h) in enumerate((('7fd0c4',.2),('ffb35c',.24),('ff9db8',.18))):bottle(m,(-.7+i*.17,Y-.24,1.05),c,h,.05)
 m.cyl('f3ead6',(.55,Y-.24,1.13),.085,.16,n=16);[m.cyl(c,(.55+x,Y-.24,1.28),.014,.2,rot=(0,x*4,0),n=6) for x,c in((-.04,RED),(0,'4fb0e8'),(.045,GOLD))];m.box('ff9db8',(.85,Y-.24,1.08),(.2,.14,.05),b=.02)
 frame(m,(1.25,Y-.08,2.2),'e8963c','cat',.42,.5);frame(m,(1.25,Y-.08,1.55),'8a5a3a','dog',.42,.5)
 # Wardrobe rail with clothes, hats above and shoes below
 m.push((3.1,1.72,0));[m.box('fffaf0',(x,0,1.05),(.08,.62,2.1),b=.03) for x in(-1.22,1.22)];m.box('fffaf0',(0,0,2.1),(2.56,.66,.09),b=.03);m.box('fffaf0',(0,0,.1),(2.5,.64,.14),b=.03);m.box('f0e4c8',(0,.28,1.1),(2.4,.05,1.95));m.cyl(GOLD,(0,-.02,1.78),.028,2.4,rot=(0,pi/2,0),n=12)
 for i,(c,d) in enumerate((('d8303c','fdfbf6'),('4f9a5a','fbeed2'),('ffcf2e','f5a623'),('3f7fd0','bcd8f5'),('b9a0e8','ffe07a'),('ff9db8','fff4f0'),('24405f','d8303c'),('8a5230','f3e2c4'))):hanger_(m,(-.98+i*.28,-.02,1.62),c,d,i%3==1)
 for x,c in((-.8,'c44f42'),(-.1,'f0b23c'),(.65,'4f8fa6')):m.cyl(c,(x,-.05,2.2),.25,.035,n=24);m.cyl(c,(x,-.05,2.29),.15,.17,.13,n=20);m.cyl('fff6e2',(x,-.05,2.235),.153,.045,n=20)
 for x,c in((-.75,'cf9f5c'),(0,'b98a55'),(.75,'cf9f5c')):basket(m,(x,-.02,.17),.27,.3,c)
 [m.ball(c,(x,-.05+y,.52),.105,n=12) for c,x,y in((RED,-.82,.05),(GOLD,-.66,-.05),('4fb0e8',-.75,-.12),('ff9db8',.05,0),('7cc242',-.1,-.08),('b9a0e8',.72,-.05),('ffe07a',.85,.05))];m.pop()
 rug(m,(3.0,-.35,0),1.5,('8fcfc4','bfe6dc','6fb7ac'));m.ball('f0b23c',(4.55,.9,.3),(.46,.44,.32),n=26,m=16,rough=.01);m.ball('f7cd6a',(4.55,.82,.5),(.33,.3,.15),n=22)
 lampshade(m,(-2.75,.25,2.95));lampshade(m,(0,.35,2.85));lampshade(m,(3.0,.4,2.85));ivy(m,(4.6,Y-.12,3.05),26,.35,1.0);ivy(m,(-4.75,Y-.12,3.05),20,.2,1.2)
def T(name):return S('t_'+name,ground=False,dark=.62,soft=True)
@T('scanner')
def _(m):
 m.box('f3f6f4',(0,.24,.0),(.14,.36,.12),b=.045);m.box(SEA,(0,.3,.065),(.09,.14,.02),b=.008);m.box('bfe9d0',(0,.14,.066),(.1,.1,.02),b=.008);m.ball(SEA,(0,-.02,0),(.2,.07,.1),n=16);m.ball('f3f6f4',(0,-.05,0),(.15,.05,.065),n=14);m.ball('ff6a4d',(0,.05,.09),.02,n=7)
@T('stetho')
def _(m):
 m.cyl('c7d2d4',(0,-.02,0),.1,.05,.085,rot=(pi/2,0,0),n=18);m.cyl('f3f6f4',(0,-.05,0),.085,.02,rot=(pi/2,0,0),n=18);m.cyl('c7d2d4',(0,.05,0),.03,.1,rot=(pi/2,0,0),n=10)
 q=[(0,.1,0),(.02,.2,.03),(.05,.3,.1),(.05,.36,.2),(0,.38,.3)]
 for a,b in zip(q,q[1:]):m.rope('2f6a80',a,b,0,.022,2)
 for s_ in(-1,1):m.rope('2f6a80',(0,.38,.3),(s_*.14,.36,.46),0,.018,2);m.rope('c7d2d4',(s_*.14,.36,.46),(s_*.1,.3,.62),0,.014,2);m.ball(INK,(s_*.1,.29,.63),.026,n=8)
@T('thermo')
def _(m):
 m.box('f7f4ea',(0,.22,0),(.09,.3,.06),b=.028);m.box('9fe0d0',(0,.24,.032),(.055,.12,.012),b=.005);m.cyl('e4eef0',(0,.02,0),.026,.14,.02,rot=(pi/2,0,0),n=10);m.ball('c7d2d4',(0,-.06,0),(.022,.035,.022),n=8);m.ball(RED,(0,.34,.032),.02,n=7)
@T('lens')
def _(m):
 ring(m,OAK,(0,0,0),.15,.03,n=20) if 0 else m.cyl(GOLD,(0,.012,0),.17,.035,rot=(pi/2,0,0),n=22);m.cyl('d5f1f4',(0,-.008,0),.14,.03,rot=(pi/2,0,0),n=22);m.box('fff',(0,0,0),(.001,.001,.001)) if 0 else None;m.cyl(OAK,(0,.03,-.3),.028,.26,.036,n=10);m.cyl(GOLD,(0,.02,-.17),.03,.04,n=10)
@T('towel')
def _(m):
 m.ball('f4ead6',(0,.1,0),(.24,.13,.17),n=14,m=9,rough=.05);m.ball('fff8ea',(-.06,.02,.05),(.16,.09,.1),n=12,rough=.06);m.box(SEA,(0,.06,-.1),(.4,.17,.035),b=.015);m.ball('f4ead6',(.14,.05,-.1),(.13,.09,.12),n=12,rough=.06)
@T('bandage')
def _(m):
 m.cyl('fbf6ea',(0,.08,0),.13,.13,n=20);m.cyl('e9dcc0',(0,.08,.067),.05,.01,n=14);m.cyl('f2e8d2',(0,.08,.066),.1,.006,n=18);m.box('fbf6ea',(.12,-.04,-.0),(.05,.2,.12),rot=(0,0,.5));m.box('d2473c',(0,-.055,0),(.07,.02,.024));m.box('d2473c',(0,-.055,0),(.024,.02,.07))
@T('brush')
def _(m):
 m.box(OAK,(0,.12,0),(.3,.09,.14),b=.04);m.cyl(OAK,(.26,.12,0),.035,.24,.045,rot=(0,pi/2,0),n=10)
 for i in range(6):[m.cyl('f3e3c3',(-.11+i*.044,.04,z),.01,.1,n=5,rot=(pi/2,0,0)) for z in(-.04,0,.04)]
@T('feather')
def _(m):
 m.cyl(PALE,(0,.1,.55),.014,1.0,n=6)
 for i in range(7):m.ball(['ed693e','f5c242','ed693e'][i%3],(R.uniform(-.03,.03),.1,-.02-i*.05),(.07-.006*i,.02,.06),rot=(0,R.uniform(-.4,.4),0),n=8,m=5)
@T('ball')
def _(m):
 m.ball(RED,(0,0,0),.12,n=18,m=12);m.cyl('fff3d9',(0,0,0),.123,.045,n=18)
@T('carrier')
def _(m):
 m.box(SEA,(0,0,.28),(1.0,.72,.5),b=.1);m.box('f4ead6',(0,0,.56),(1.02,.74,.08),b=.03);m.box(DARK,(0,-.35,.28),(.6,.04,.36),b=.05);[m.cyl('c7d2d4',(-.24+i*.12,-.38,.28),.012,.36,n=6) for i in range(5)];m.box(GOLD,(0,0,.66),(.34,.07,.05),b=.02);[m.box(GOLD,(x,0,.62),(.05,.07,.09)) for x in(-.15,.15)]
@T('rug')
def _(m):
 m.box('f4ead6',(0,0,.025),(1.06,.8,.05),b=.02);m.box('3f7fa0',(0,0,.03),(1.07,.62,.05),b=.02);m.box('f4ead6',(0,0,.034),(1.075,.46,.05),b=.02)
 for x in(-.33,0,.33):
  for i in range(4):m.box('3f7fa0',(x,0,.061),(.2,.035,.004),rot=(0,0,i*pi/4),jit=.02)
 for i in range(16):
  for s_ in(-1,1):m.box('e9dcc0',(s_*.57,-.37+i*.049,.018),(.1,.018,.018),rot=(0,0,R.uniform(-.2,.2)))
@T('case')
def _(m):
 m.box('9a5f3a',(0,0,.13),(1.1,.78,.24),b=.05);m.box('5b3b2a',(0,0,.235),(.98,.66,.05),b=.02);m.box('9a5f3a',(0,.47,.42),(1.1,.16,.7),b=.05,rot=(-.18,0,0));m.box('d9b98a',(0,.40,.43),(.96,.06,.58),b=.02,rot=(-.18,0,0));cushion(m,'c44f42',(0,0,.23),(.98,.68,.2));cushion(m,'d9694f',(0,-.02,.27),(.76,.5,.12))
 for x in(-.38,.38):m.box(GOLD,(x,-.4,.14),(.1,.03,.1),b=.01)

@T('soap')
def _(m):
 m.cyl('8fd0ea',(0,.06,0),.1,.3,n=18);m.cyl('8fd0ea',(0,.06,.17),.1,.05,.05,n=18);m.cyl('fff6e2',(0,.06,.22),.035,.08,n=10);m.box('fff6e2',(0,.0,.27),(.05,.17,.035),b=.012);m.box('fff6e2',(0,-.042,0),(.12,.012,.15),b=.005);[m.ball('ffffff',(x,-.1+y,z),r) for x,y,z,r in((.0,-.02,-.05,.09),(.1,.02,0,.06),(-.1,.03,.02,.07),(.03,0,.07,.05))]
@T('shower')
def _(m):
 m.cyl('dfe7ea',(0,.24,.12),.03,.34,rot=(pi/2-.5,0,0),n=12);m.cyl('dfe7ea',(0,.02,0),.15,.07,.08,rot=(-pi/2,0,0),n=22);m.cyl('5d8fa3',(0,-.02,0),.125,.02,rot=(pi/2,0,0),n=22);[m.ball('dff5fd',(cos(i*1.05)*.07,-.035,sin(i*1.05)*.07),.013,n=6) for i in range(6)]
@T('comb')
def _(m):
 m.box('ff9db8',(0,.1,0),(.36,.05,.09),b=.02);[m.cyl('ffb9cb',(-.15+i*.0333,.02,0),.008,.13,n=6,rot=(pi/2,0,0)) for i in range(10)];m.box('ff9db8',(.26,.11,0),(.2,.05,.06),b=.025)
@T('scissors')
def _(m):
 for s_ in(-1,1):
  m.push((0,.02,0),(0,0,s_*.22));m.prism('dfe7ea',[(-.022,-.01),(.022,-.01),(.022,.01),(-.022,.01)],-.3,.06);m.prism('f7fbfc',[(-.012,-.012),(.012,-.012),(.012,.012),(-.012,.012)],-.34,-.28);ring(m,'e8505b',(s_*-.03,.17,0),.075,.022,n=20);m.pop()
 m.cyl(GOLD,(0,.02,.0),.022,.05,n=12)
@T('clipper')
def _(m):
 for s_ in(-1,1):m.push((0,.02,0),(0,0,s_*.2));m.box('4fb0e8',(s_*.035,.17,0),(.045,.26,.04),b=.018);m.ball('dfe7ea',(0,-.02,0),(.045,.075,.022),n=14);m.pop()
 m.cyl('b9c7c9',(0,.05,0),.025,.05,n=12)
@T('syringe')
def _(m):
 m.cyl('dff1f6',(0,.12,0),.05,.24,rot=(pi/2,0,0),n=18);m.cyl('ff9db8',(0,.08,0),.043,.14,rot=(pi/2,0,0),n=18);m.cyl('4fb0e8',(0,.27,0),.02,.12,rot=(pi/2,0,0),n=10);m.cyl('4fb0e8',(0,.34,0),.055,.02,rot=(pi/2,0,0),n=16);m.cyl('4fb0e8',(0,.24,0),.075,.018,rot=(pi/2,0,0),n=16);m.cyl('cfd9dd',(0,-.05,0),.007,.12,rot=(pi/2,0,0),n=8);m.ball('ffd23f',(0,-.005,0),.028,n=10)
