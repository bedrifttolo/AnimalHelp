# More things to collect. Runs inside village.py with its own names. All own shapes.
from math import sqrt
BLUE='4c8fb0';PINK='e88aa8';LILA='b583c9';TEAL='4c9aa0';WHITE='fff6e4';ORANGE='f0963c'
ICE=('bff0f7','7fd6ea','4fb4d4','e6fbff')
def D(k,**kw):return item(k,**kw)
def puppy(m,p,k=1,c='d98a43',c2=None,a=0):
 c2=c2 or c;m.push(p,(0,0,a),k);B=lambda q,r,cc=c,n=12:m.ball(cc,q,r,n=n,m=8,jit=.03)
 B((0,.08,.27),(.19,.22,.26));B((0,-.03,.42),(.15,.15,.2),c2);B((0,-.08,.68),(.19,.18,.18));B((0,-.24,.63),(.09,.1,.075),c2);B((0,-.33,.665),(.035,.03,.028),INK if c!=GOLD else 'c98a1f')
 for x in(-1,1):B((x*.18,-.05,.64),(.055,.09,.14));B((x*.1,-.1,.14),(.06,.06,.16));B((x*.1,-.15,.03),(.07,.1,.045));B((x*.19,.1,.08),(.08,.15,.08));B((x*.075,-.235,.73),(.022,.015,.028),INK if c!=GOLD else 'c98a1f',8)
 B((0,.3,.2),(.04,.13,.04));m.pop()
def kitty(m,p,k=1,c='778293',c2=None,a=0):
 c2=c2 or c;m.push(p,(0,0,a),k);B=lambda q,r,cc=c,n=12:m.ball(cc,q,r,n=n,m=8,jit=.03)
 B((0,.05,.25),(.17,.19,.26));B((0,-.05,.38),(.12,.13,.17),c2);B((0,-.06,.64),(.18,.16,.16));B((0,-.21,.6),(.065,.04,.045),c2)
 for x in(-1,1):m.cyl(c,(x*.11,-.05,.8),.075,.15,.005,n=6,jit=.03);B((x*.08,-.12,.12),(.05,.055,.14));B((x*.08,-.16,.03),(.055,.08,.04));B((x*.075,-.2,.67),(.03,.018,.034),'b7d64a' if c not in(GOLD,'6fa548','cfc8b8') else INK,8);B((x*.075,-.217,.67),(.011,.008,.026),INK,6)
 for i in range(6):B((.12+.05*sin(i),.22-.0*i,.08+i*.07),(.045,.045,.06))
 m.pop()
def disc(m,c,p,r,h=.05,n=20,**o):m.cyl(c,p,r,h,n=n,**o)
def plank(m,x0,x1,y0,y1,z,c=PALE,w=.2,t=.06):
 n=max(1,round((x1-x0)/w));w=(x1-x0)/n
 for i in range(n):m.box(c,(x0+w*(i+.5),(y0+y1)/2,z),(w-.015,y1-y0,t),b=.012,jit=.09)
def cot(m,c,p,w,d,h=.12,c2=WHITE):m.box(c,(p[0],p[1],p[2]+h/2),(w,d,h),b=h*.45);m.box(c2,(p[0],p[1],p[2]+h),(w*.72,d*.7,.05),b=.02)
def lights(m,a,b,sag=.2,n=8,cs=('ffdf82','f08a4b','8fd6e6','f29bb0')):
 q=m.rope('4b565c',a,b,sag,.012,n)
 for i,p in enumerate(q[1:-1]):m.ball(cs[i%len(cs)],(p.x,p.y,p.z-.05),(.045,.045,.06),n=7,m=5)
def blossom(m,p,r,cs,n=14):
 for i in range(n):
  a=i*2.4;u=1-2*(i+.5)/n;q=sqrt(1-u*u)*r*.62;m.ball(cs[i%len(cs)],(p[0]+cos(a)*q,p[1]+sin(a)*q,p[2]+u*r*.5),(r*.46,r*.46,r*.38),n=8,m=6,rough=.1,jit=.1)
 for i in range(26):a=i*2.4;u=R.uniform(-.5,.9);q=sqrt(1-u*u)*r;m.ball(cs[(i+1)%len(cs)],(p[0]+cos(a)*q,p[1]+sin(a)*q,p[2]+u*r*.8),r*.13,n=6,m=4,jit=.12)
def trunk(m,h,r=.15,c='7a5238'):
 m.cyl(c,(0,0,h/2),r,h,r*.65,n=8);[m.cyl(c,(cos(a)*r*1.1,sin(a)*r*1.1,h),r*.4,h*.45,r*.25,rot=(-sin(a)*.6,cos(a)*.6,0),n=6) for a in(.4,2.5,4.6)]
def base(m,r=.42,h=.36):m.cyl('b9b09c',(0,0,.05),r*1.15,.1,n=16);m.cyl('cfc8b6',(0,0,h/2+.05),r,h,r*.92,n=16);m.cyl('b9b09c',(0,0,h+.05),r*1.05,.07,n=16)
# ------------------------------------------------------------------ dogs
for k,c,r in(('doghouse4','7fae55','8b5a3a'),('doghouse5',PINK,'fff3dd')):
 D(k)(lambda m,c=c,r=r:(kennel(m,(0,.1,0),0,c,r,1.5),plate(m,(0,-.66,1.02),.5),bowl(m,(.72,-.72,0)),flower(m,(-.75,-.6,0))))
@D('snuffle')
def _(m):
 m.box('6d8f4a',(0,0,.03),(.92,.92,.05),b=.02);[m.ball(R.choice(['86b85c',GOLD,'e8606a',TEAL,'f5e6c8']),(-.36+i%6*.145,-.36+i//6*.145,.08),(.07,.05,.06),rot=(0,R.uniform(-.5,.5),R.uniform(0,3)),n=7,m=4) for i in range(36)]
@D('dogsofa')
def _(m):m.box('5b7fa8',(0,.05,.2),(1.7,.8,.28),b=.08);m.box('6a8fb8',(0,.38,.42),(1.7,.2,.5),b=.08);[m.box('6a8fb8',(x*.8,.02,.34),(.2,.76,.38),b=.08) for x in(-1,1)];cot(m,WHITE,(0,-.02,.32),1.3,.6,.1,'f3e3c3');bone(m,(.2,-.1,.46),.35,(pi/2,0,.4))
@D('hydrant')
def _(m):m.cyl('d2473c',(0,0,.08),.24,.14,n=14);m.cyl('d2473c',(0,0,.42),.17,.62,.16,n=14);m.ball('d2473c',(0,0,.76),(.19,.19,.15));m.cyl(GOLD,(0,0,.92),.05,.08,n=6);[m.cyl('b83a30',(x*.2,0,.5),.075,.12,rot=(0,pi/2,0),n=10) for x in(-1,1)];m.cyl(GOLD,(0,-.19,.48),.09,.06,rot=(pi/2,0,0),n=10);tuft(m,(.32,-.2,0),1);tuft(m,(-.3,-.15,0),.9)
@D('sticks')
def _(m):[m.cyl(R.choice(['8a5636','a9714a','7a4a30']),(R.uniform(-.2,.2),R.uniform(-.2,.2),.08+i*.035),.035,R.uniform(.7,.95),.028,rot=(pi/2,0,i*.7),n=6) for i in range(10)];m.ball(LEAF,(.3,.1,.42),(.09,.03,.05),n=6)
@D('hammock')
def _(m):
 for x in(-1,1):m.cyl(OAK,(x*1.2,0,.5),.07,1.0,n=8);m.ball(GOLD,(x*1.2,0,1.03),.08)
 for i in range(12):t=(i+.5)/12;z=.85-.5*sin(pi*t);m.box([RED,WHITE,TEAL,WHITE][i//2%4],(-1.12+2.24*t,0,z),(.2,.72,.035),rot=(0,.75*cos(pi*t),0),jit=.03)
 m.ball(WHITE,(-.42,0,.55),(.2,.26,.1))
@D('dogbunk')
def _(m):
 for x in(-.82,.82):[m.box(OAK,(x,y,.62),(.1,.1,1.25),b=.02) for y in(-.4,.4)]
 for z,c in((.22,RED),(.86,BLUE)):m.box(PALE,(0,0,z),(1.7,.9,.08),b=.02);cot(m,c,(0,0,z+.03),1.45,.72,.14)
 for i in range(5):m.box(PALE,(1.02+i*.09,-.02,.78-i*.17),(.16,.5,.05),b=.01)
@D('dogshower')
def _(m):
 disc(m,'c7d2d4',(0,0,.05),.82,.1);disc(m,'9bdce8',(0,0,.11),.68,.02);m.cyl(TEAL,(0,.62,.75),.055,1.5,n=8);m.cyl(TEAL,(0,.36,1.48),.045,.55,rot=(pi/2,0,0),n=8);m.cyl('d8e4e6',(0,.1,1.4),.2,.09,.09,n=14)
 for i in range(16):a=i*2.4;m.cyl('bfeaf4',(cos(a)*.14*(i%4)/2,.1+sin(a)*.14*(i%4)/2,.35+R.uniform(0,.85)),.012,.16,n=4)
 [m.ball('f7fbfb',(R.uniform(-.5,.5),R.uniform(-.5,.3),.16),R.uniform(.06,.13),n=8,m=5) for _ in range(8)];m.cyl(GOLD,(.55,.45,.24),.09,.28,n=10)
@D('treatbar')
def _(m):
 m.box(TEAL,(0,.05,.45),(.7,.55,.9),b=.06);m.box('cdeef2',(0,-.24,.62),(.5,.04,.4),b=.02);[m.ball(R.choice(['c98a4a','e8606a','f5c242']),(R.uniform(-.2,.2),-.25,R.uniform(.48,.68)),.05,n=7,m=5) for _ in range(12)];m.box('3a2a22',(0,-.24,.22),(.3,.05,.16));m.ball(GOLD,(.27,-.25,.32),.05);m.push((0,-.02,1.02));bone(m,(0,0,0),.8);m.pop()
@D('puppypen')
def _(m):
 disc(m,'9cbf55',(0,0,.03),1.35,.05,24)
 for i in range(12):
  a=i*pi/6;b=a+pi/6;p=(cos(a)*1.35,sin(a)*1.35);q=(cos(b)*1.35,sin(b)*1.35);m.cyl([RED,GOLD,TEAL,LILA][i%4],(p[0],p[1],.3),.05,.6,n=7);[m.rope(CREAM,(p[0],p[1],z),(q[0],q[1],z),0,.02,1) for z in(.18,.36,.54)]
 cot(m,PINK,(-.35,.35,.05),.8,.6,.14);puppy(m,(.45,.1,.04),.55,'e0a552',WHITE,-.4);puppy(m,(.0,-.55,.04),.5,'8a5a3a',WHITE,.5);m.ball(RED,(-.6,-.45,.13),.1)
# ------------------------------------------------------------------ cats
@D('cattree2')
def _(m):
 m.box(PALE,(0,0,.05),(1.6,1.0,.1),b=.03)
 for x,h in((-.45,1.9),(.45,1.35)):
  m.cyl('d9bd8a',(x,0,h/2),.1,h,n=10);[m.cyl('c5a26b' if i%2 else 'e3cb9b',(x,0,.14+i*.09),.112,.06,n=9) for i in range(int(h/.09)-1)]
 for x,z,c in((-.45,1.95,LILA),(.45,1.4,TEAL),(-.05,.75,PINK),(.62,.6,GOLD)):disc(m,c,(x,0,z),.36,.09);disc(m,WHITE,(x,0,z+.05),.28,.05)
 m.box(LILA,(-.45,.05,1.25),(.55,.55,.45),b=.04);m.cyl('3a2a22',(-.45,-.24,1.25),.16,.03,rot=(pi/2,0,0),n=12);m.rope(CREAM,(.75,-.1,1.35),(.75,-.1,.95),0,.01,1);m.ball(RED,(.75,-.1,.9),.07);kitty(m,(.45,0,1.45),.45,'e8963c',WHITE,-.3)
@D('mushtree')
def _(m):
 m.box('7fae55',(0,0,.04),(.9,.9,.07),b=.03);m.cyl('f3e6cc',(0,0,.7),.13,1.3,.1,n=12)
 for z,r,x in((1.4,.45,0),(.78,.34,.18)):m.ball('e2504b',(x,0,z),(r,r,r*.5),n=16,m=9);[m.ball(WHITE,(x+cos(a)*r*.6,sin(a)*r*.6,z+r*.36),(.07,.07,.03),n=8) for a in(.3,1.6,2.9,4.2,5.4)];m.ball(WHITE,(x,0,z+r*.49),(.08,.08,.03),n=8)
@D('catwheel')
def _(m):
 for i in range(22):a=i*2*pi/22;m.box([PALE,'d7b07c'][i%2],(cos(a)*.72,0,.82+sin(a)*.72),(.22,.44,.05),rot=(0,-a+pi/2,0),jit=.05)
 for y in(-.24,.24):
  for i in range(22):a=i*2*pi/22;m.box(OAK,(cos(a)*.74,y,.82+sin(a)*.74),(.23,.04,.09),rot=(0,-a+pi/2,0))
 [m.box(TEAL,(x,0,.08),(.12,.7,.16),b=.03) for x in(-.45,.45)];kitty(m,(0,0,.1),.55,'4a4f5c',WHITE,.9)
@D('cathammock')
def _(m):
 [m.cyl(PALE,(x*.4,y*.3,.4),.03,.85,rot=(y*.12,x*-.12,0),n=6) for x in(-1,1) for y in(-1,1)];m.ball(LILA,(0,0,.58),(.42,.34,.13),n=14,m=7);m.ball('e8dcf2',(0,0,.63),(.33,.26,.09),n=12);m.ball(GOLD,(.38,-.3,.76),.05)
@D('cattunnel')
def _(m):
 for i in range(16):a=i*pi/15;m.cyl(['b583c9','f3d9ea','8fd6c4','f3d9ea'][i%4],(-1.1+2.2*i/15,.55*sin(a)-.2,.32),.32,.2,rot=(0,pi/2,1.1*cos(a)*.6),n=14)
 [m.cyl('3a2a22',(x,-.2,.32),.25,.24,rot=(0,pi/2,x*.6),n=12) for x in(-1.16,1.16)];m.rope(CREAM,(0,.3,.62),(0,-.32,.42),0,.01,2);m.ball(RED,(0,-.33,.4),.07)
@D('yarn')
def _(m):
 for x,y,r,c in((0,.05,.32,PINK),(.33,-.25,.17,TEAL),(-.33,-.22,.2,GOLD)):
  m.ball(c,(x,y,r),r,n=14,m=9)
  for i in range(5):
   for j in range(14):a=j*2*pi/14;q=r*1.0;v=Matrix.Rotation(i*.7,3,'X')@Matrix.Rotation(i*1.1,3,'Z')@Vector((cos(a)*q,sin(a)*q,(i-2)*.03));m.ball(c,(x+v.x,y+v.y,r+v.z),.022,n=5,m=3,jit=.15)
 m.rope(PINK,(.1,-.25,.05),(-.1,-.45,.03),-.02,.016,5)
@D('boxfort')
def _(m):
 for x,y,z,w,h in((-.55,.1,0,.8,.7),(.5,.1,0,.95,.85),(-.1,.15,.8,.8,.6),(.62,.12,.85,.5,.42)):
  m.box('cf9a58',(x,y,z+h/2),(w,.8,h),b=.01);m.box('e3c08a',(x,y,z+h/2),(w*.12,.82,h+.01));[m.box('d8a566',(x+s_*w*.55,y,z+h+.05),(.3,.76,.02),rot=(0,s_*.5,0)) for s_ in(-1,1)]
 for x,z in((-.55,.32),(.5,.36),(-.1,1.1)):m.cyl('3a2a22',(x,-.31 if z<1 else -.26,z),.19,.02,rot=(pi/2,0,0),n=12)
 m.box(RED,(.62,.1,1.7),(.02,.02,.7));m.prism(RED,[(.63,1.75),(1.0,1.9),(.63,2.05)],.09,.11);kitty(m,(-.55,-.15,.02),.5,'4a4f5c',WHITE)
@D('perch')
def _(m):
 m.box(OAK,(0,.3,.75),(1.5,.09,1.5),b=.02);m.box('8fd0dc',(0,.25,.95),(1.15,.05,.85));[m.box(WHITE,(x,.22,.95),(.07,.05,.9)) for x in(-.58,0,.58)];[m.box(WHITE,(0,.22,z),(1.2,.05,.07)) for z in(.52,1.38)];m.box(PALE,(0,-.05,.46),(1.5,.6,.08),b=.02);cot(m,TEAL,(-.3,-.05,.5),.75,.46,.1);kitty(m,(-.3,-.02,.6),.52,'efe4d3','fffaf2',.5);[m.box(OAK,(x,-.1,.22),(.08,.4,.44)) for x in(-.6,.6)];flower(m,(.5,-.05,.5));flower(m,(.6,.0,.5))
@D('fishfount')
def _(m):
 m.cyl(TEAL,(0,0,.14),.42,.28,.46,n=18);disc(m,'9bdce8',(0,0,.27),.4,.03);m.ball(ORANGE,(0,0,.55),(.22,.16,.2),rot=(.5,0,0),n=12);m.prism(ORANGE,[(-.12,.8),(.12,.8),(0,.62)],.08,.12);[m.ball(WHITE,(s_*.1,-.15,.62),.04,n=8) for s_ in(-1,1)];[m.ball(INK,(s_*.11,-.185,.625),.02,n=6) for s_ in(-1,1)]
 for s_ in(-1,1):[m.ball('d4f2f5',(s_*(.05+i*.05),-.05,.82+.12*sin(i*.7)-.02*i*i*.35),.03,n=6,m=4) for i in range(6)]
@D('catgarden')
def _(m):
 m.box(OAK,(0,0,.14),(2.7,1.7,.26),b=.04);m.box('6d4630',(0,0,.26),(2.5,1.5,.06));[m.blade(R.choice(['7fae55','9ccc58','6aa845']),(R.uniform(-1.15,1.15),R.uniform(-.65,.65),.28),R.uniform(.25,.5),.035,R.uniform(.03,.15),R.uniform(0,6)) for _ in range(120)]
 [m.ball(LILA,(R.uniform(-1.1,1.1),R.uniform(-.6,.6),.62),(.035,.035,.07),n=6,m=4) for _ in range(12)];cot(m,PINK,(.6,-.2,.28),.7,.55,.1);kitty(m,(.6,-.15,.36),.6,'e8963c',WHITE,.4);m.cyl(PALE,(-.8,.2,.75),.09,1.0,n=9);disc(m,GOLD,(-.8,.2,1.27),.34,.08)
# ------------------------------------------------------------------ play
@D('ringjump')
def _(m):
 for i in range(22):a=i*2*pi/22;m.ball([RED,WHITE,GOLD,WHITE][i%4],(cos(a)*.52,0,.95+sin(a)*.52),(.09,.08,.09),n=8,m=5)
 [m.box(TEAL,(x,0,.3),(.08,.1,.6)) for x in(-.35,.35)];m.box(TEAL,(0,0,.04),(1.2,.5,.08),b=.03);m.box(TEAL,(0,0,1.52),(.1,.1,.12))
@D('beam')
def _(m):[m.box([GOLD,TEAL,RED][i%3],(-1.2+i*.3,0,.42),(.29,.3,.09),b=.02) for i in range(9)];[m.prism(OAK,[(x-.25,0),(x+.25,0),(x+.08,.38),(x-.08,.38)],-.18,.18) for x in(-.95,.95)]
@D('ballpit')
def _(m):
 [m.box([RED,GOLD,TEAL,LILA][i%4],(cos(i*pi/4+pi/8)*.88,sin(i*pi/4+pi/8)*.88,.22),(.16,.78,.44),rot=(0,0,i*pi/4+pi/8),b=.05) for i in range(8)];[m.ball(R.choice([RED,GOLD,TEAL,PINK,'8fd6e6','86b85c']),(R.uniform(-.68,.68),R.uniform(-.68,.68),.33+R.uniform(0,.08)),.11,n=8,m=6) for _ in range(46)];puppy(m,(.1,.1,.3),.6,'e0a552',WHITE,.2)
@D('trampoline')
def _(m):
 disc(m,TEAL,(0,0,.4),.92,.1,26);disc(m,INK,(0,0,.44),.74,.05,26);[m.cyl('8a979b',(cos(a)*.8,sin(a)*.8,.2),.04,.4,n=6) for a in [i*pi/3 for i in range(6)]];puppy(m,(0,0,.8),.6,'f3ead6','c9763f',.3)
@D('sprinkler')
def _(m):
 disc(m,'9bdce8',(0,0,.02),.85,.02);m.ball('86b85c',(0,0,.2),(.18,.18,.2));m.ball('86b85c',(0,-.02,.45),(.16,.15,.13));[m.ball(WHITE,(s_*.08,-.1,.55),.05,n=8) for s_ in(-1,1)];[m.ball(INK,(s_*.08,-.14,.56),.024,n=6) for s_ in(-1,1)]
 for a in [i*pi/4 for i in range(8)]:[m.ball('c9f0f7',(cos(a)*(.1+j*.12),sin(a)*(.1+j*.12),.62+.36*sin((j+1)*.5)-.035*j*j*.55),.035,n=6,m=4) for j in range(6)]
@D('slide')
def _(m):
 [m.box(OAK,(x,.0+y,.6),(.09,.09,1.2)) for x in(-1.1,-.6) for y in(-.35,.35)];plank(m,-1.2,-.5,-.42,.42,1.15);[m.box(PALE,(-1.3-i*.09,0,1.0-i*.26),(.16,.6,.05),b=.01) for i in range(4)]
 for i in range(9):t=i/8;z=1.12*(1-t)**1.35+.08;m.box(GOLD,(-.45+1.75*t,0,z),(.27,.62,.05),rot=(0,.72*(1-t*.75),0),jit=.02);[m.box(RED,(-.45+1.75*t,y,z+.07),(.27,.06,.14),rot=(0,.72*(1-t*.75),0),jit=.02) for y in(-.33,.33)]
 m.push((-.85,0,1.55));roof(m,.8,.8,0,.4,'tile',RED,.08,over=.08);m.pop();[m.box(CREAM,(x,y,1.4),(.06,.06,.5)) for x in(-1.1,-.6) for y in(-.35,.35)]
@D('podium')
def _(m):
 for x,h,c,n in((0,.62,GOLD,1),(-.72,.42,'c7d2d4',2),(.72,.3,'cd8a5a',3)):m.box(c,(x,0,h/2),(.7,.7,h),b=.03);m.box(WHITE,(x,-.36,h*.55),(.3,.02,.26),b=.01);[m.ball(INK,(x-.07*(n-1)/1+i*.13-(0 if n>1 else 0),-.375,h*.55),.035,n=7) for i in range(n)]
 puppy(m,(0,.0,.62),.62,'c9763f',WHITE);puppy(m,(-.72,0,.42),.5,'35333b',WHITE,.2);kitty(m,(.72,0,.3),.5,'e8963c',WHITE,-.2)
@D('tugrope')
def _(m):
 [m.box(OAK,(x,0,.55),(.12,.12,1.1),b=.02) for x in(-.8,.8)];m.box(OAK,(0,0,1.08),(1.8,.12,.12),b=.02);[(m.rope(c,(x,0,1.02),(x,0,.35),0,.035,6),m.ball(c,(x,0,.3),.085),m.ball(c,(x,0,.62),.07)) for x,c in((-.4,RED),(0,GOLD),(.4,TEAL))]
@D('launcher')
def _(m):m.box(TEAL,(0,.05,.25),(.55,.6,.5),b=.08);m.cyl(GOLD,(0,-.25,.52),.12,.4,.15,rot=(1.0,0,0),n=12);m.cyl('3a2a22',(0,-.42,.63),.1,.03,rot=(1.0,0,0),n=12);m.cyl(RED,(0,.12,.62),.2,.28,.28,n=14);[m.ball('c9e04a',(x,y,.8),.09,n=9) for x,y in((-.1,.1),(.1,.05),(0,.2))];m.ball('c9e04a',(.3,-.42,.09),.09,n=9)
@D('agilitystart')
def _(m):
 [m.box(RED if x<0 else TEAL,(x*1.25,0,.95),(.16,.16,1.9),b=.03) for x in(-1,1)];[m.box([INK,WHITE][(i+j)%2],(-1.12+i*.25,-.04,1.75-j*.2),(.25,.1,.2),jit=.01) for i in range(10) for j in range(2)];plate(m,(0,-.12,1.68),1.0);[m.box(WHITE,(-1.0+i*.29,0,.015),(.2,.3,.02)) for i in range(8)];[m.ball(GOLD,(x*1.25,0,1.98),.12) for x in(-1,1)]
# ------------------------------------------------------------------ visitors
@D('swing')
def _(m):
 for x in(-.95,.95):[m.box(WHITE,(x,y*.32,.85),(.09,.09,1.75),rot=(y*.2,0,0)) for y in(-1,1)]
 m.box(WHITE,(0,0,1.7),(2.1,.1,.1),b=.02);[m.rope('8a979b',(x,0,1.66),(x,-.02,.55),0,.015,2) for x in(-.62,.62)];[m.box(PALE,(0,-.16+i*.13,.46),(1.35,.11,.05),b=.01) for i in range(3)];[m.box(PALE,(0,.22,.62+i*.14),(1.35,.05,.11),b=.01) for i in range(3)];m.ball(PINK,(-.4,.12,.62),(.17,.08,.16),n=10);m.ball(GOLD,(.42,.12,.62),(.17,.08,.16),n=10)
 for i in range(16):m.ball(LEAF if i%3 else PINK,(-1+i*.133,R.uniform(-.08,.08),1.78),.085,n=6,m=4)
@D('gazebo')
def _(m):
 disc(m,'d9c7a4',(0,0,.1),1.85,.2,8);disc(m,PALE,(0,0,.22),1.7,.06,8)
 for i in range(8):
  a=i*pi/4+pi/8;m.box(WHITE,(cos(a)*1.55,sin(a)*1.55,1.05),(.12,.12,1.7),b=.02)
  if i not in(5,):b=a+pi/4;[m.rope(WHITE,(cos(a)*1.55,sin(a)*1.55,z),(cos(b)*1.55,sin(b)*1.55,z),0,.035,1) for z in(.45,.75)]
 for i in range(8):
  a=i*pi/4+pi/8;b=a+pi/4;v=[(cos(a)*2.0,sin(a)*2.0,1.85),(cos(b)*2.0,sin(b)*2.0,1.85),(cos(b)*.9,sin(b)*.9,2.4),(cos(a)*.9,sin(a)*.9,2.4),(0,0,3.05)];m.add(v,[(0,1,2,3),(3,2,4),(3,2,1,0)],[TEAL,WHITE][i%2],(0,0,0),convex=False,jit=.02)
 m.ball(GOLD,(0,0,3.12),.13);disc(m,WHITE,(0,0,.62),.42,.06);m.cyl(WHITE,(0,0,.4),.06,.45,n=8);lights(m,(-1.5,-.6,1.8),(1.5,-.6,1.8),.2,9)
@D('lemonade')
def _(m):
 plank(m,-.85,.85,-.35,.35,.82,PALE);[m.box([GOLD,WHITE][i%2],(-.77+i*.17,-.33,.42),(.16,.05,.78),jit=.03) for i in range(10)];[m.box(OAK,(x,.25,.95),(.08,.08,1.9)) for x in(-.85,.85)]
 for i in range(8):m.box([GOLD,WHITE][i%2],(-.84+i*.24,-.1,1.9),(.235,1.0,.05),rot=(.28,0,0),jit=.02);m.ball([GOLD,WHITE][i%2],(-.84+i*.24,-.58,1.74),(.118,.04,.1),n=8)
 m.cyl('dff3f6',(-.35,-.05,1.02),.15,.34,.17,n=14);m.cyl('f7d94a',(-.35,-.05,.98),.145,.24,.155,n=14);[m.cyl('f7e58a',(.1+i*.2,-.1,.94),.05,.15,.06,n=10) for i in range(3)];[m.ball('f5d03a',(.35+i*.12,.15,.92),.07,n=8) for i in range(3)]
@D('icecart')
def _(m):
 m.box(PINK,(0,.0,.6),(1.4,.75,.6),b=.08);m.box(WHITE,(0,0,.92),(1.5,.85,.08),b=.03);[m.cyl(OAK,(x,-.4,.27),.27,.07,rot=(pi/2,0,0),n=16) for x in(-.42,.42)];[m.cyl(GOLD,(x,-.45,.27),.08,.03,rot=(pi/2,0,0),n=10) for x in(-.42,.42)]
 for i,c in enumerate(('f7e3b0','f29bb0','8a5a3a','b7e0c4')):m.ball(c,(-.45+i*.3,-.05,1.0),(.13,.18,.1),n=10)
 m.cyl('e3b96a',(.1,-.42,.62),.02,.3,.11,n=12);m.ball(PINK,(.1,-.42,.83),.12);m.ball(WHITE,(.1,-.42,.95),.09);m.cyl(WHITE,(-.6,.2,1.45),.03,1.1,n=6);m.push((-.6,.2,.55),(0,0,0),1.15);parasol(m,(0,0),PINK);m.pop();m.cyl(OAK,(.95,.0,.8),.035,.5,rot=(0,pi/2-.2,0),n=6)
@D('photowall')
def _(m):
 [m.box(OAK,(x,0,.85),(.1,.1,1.7),b=.02) for x in(-.95,.95)];m.box('f3e3c3',(0,0,1.0),(1.9,.08,1.15),b=.02)
 for i in range(8):x=-.66+(i%4)*.44;z=1.28-(i//4)*.52;m.box(WHITE,(x,-.06,z),(.36,.03,.42),rot=(0,R.uniform(-.09,.09),0),jit=.01);m.box([TEAL,PINK,GOLD,'86b85c'][i%4],(x,-.075,z+.04),(.28,.02,.27));m.ball(['c9763f','778293','35333b','e8963c'][i%4],(x,-.095,z+.02),(.085,.02,.08),n=8)
 lights(m,(-.95,-.08,1.66),(.95,-.08,1.66),.1,8)
@D('mailbox')
def _(m):m.box(OAK,(0,0,.42),(.1,.1,.84));m.box(RED,(0,-.03,.95),(.34,.56,.22),b=.03);m.cyl(RED,(0,-.03,1.05),.17,.56,rot=(pi/2,0,0),n=14);m.box(WHITE,(0,-.32,.98),(.2,.02,.14));m.ball(RED,(0,-.335,.98),(.04,.01,.035),n=8);m.box(GOLD,(.2,-.05,1.12),(.03,.04,.26));m.box(GOLD,(.2,-.11,1.22),(.03,.14,.08));flower(m,(.2,.1,0));flower(m,(-.2,-.1,0));tuft(m,(.1,-.2,0))
@D('clock')
def _(m):base(m,.3,.2);m.cyl('3c5a62',(0,0,.95),.06,1.4,.05,n=10);m.cyl('3c5a62',(0,0,1.85),.3,.2,rot=(pi/2,0,0),n=20);m.cyl(WHITE,(0,-.09,1.85),.25,.05,rot=(pi/2,0,0),n=20);m.box(INK,(0,-.125,1.93),(.025,.01,.17));m.box(INK,(.05,-.125,1.85),(.13,.01,.025));m.ball(GOLD,(0,0,2.2),.07);[m.ball(INK,(cos(a)*.2,-.12,1.85+sin(a)*.2),.013,n=5,m=3) for a in [i*pi/6 for i in range(12)]]
@D('firepit')
def _(m):
 [m.ball(STONE,(cos(i*pi/6)*.55,sin(i*pi/6)*.55,.12),(.17,.15,.14),n=7,m=5,rough=.12) for i in range(12)];disc(m,'4a3a30',(0,0,.05),.45,.06);[m.cyl('7a4a30',(cos(a)*.15,sin(a)*.15,.25),.05,.5,.04,rot=(-sin(a)*.8,cos(a)*.8,0),n=6) for a in [i*pi/3 for i in range(6)]]
 for r,h,c in((.2,.62,'f07a2c'),(.13,.48,'ffb93c'),(.07,.34,'fff0a0')):m.cyl(c,(0,-.02,.16+h/2),r,h,.01,n=8)
 for x,y,a in((-.8,.45,.6),(.8,.45,-.6),(0,-.85,0)):m.push((x,y,0),(0,0,a));m.cyl('a9714a',(0,0,.13),.13,.62,rot=(0,pi/2,0),n=9);[m.cyl('dcb27c',(s_*.312,0,.13),.105,.01,rot=(0,pi/2,0),n=9) for s_ in(-1,1)];m.pop()
@D('stage')
def _(m):
 m.box(OAK,(0,0,.18),(3.8,2.6,.34),b=.03);plank(m,-1.9,1.9,-1.3,1.3,.37);[m.box(WHITE,(x,1.05,1.3),(.14,.14,1.9)) for x in(-1.75,1.75)];[m.box(['c44f42','a83e35'][i%2],(-1.65+i*.3,1.12,1.25),(.29,.1,1.75),jit=.04) for i in range(12)];m.box(GOLD,(0,1.0,2.28),(3.8,.2,.24),b=.04)
 for i in range(9):m.ball('c44f42',(-1.6+i*.4,.92,2.1),(.21,.06,.15),n=9)
 plate(m,(0,.88,2.35),1.2);lights(m,(-1.8,-1.2,.45),(1.8,-1.2,.45),-.04,12);m.cyl(INK,(.6,-.5,.85),.02,.95,n=6);m.ball('8a979b',(.6,-.52,1.36),.07);[m.box(TEAL,(x,-.4,.75),(.3,.3,.7),b=.04) for x in(-1.55,)];puppy(m,(-.3,-.1,.4),.8,'c9763f',WHITE)
@D('telescope')
def _(m):[m.cyl(OAK,(cos(a)*.18,sin(a)*.18,.42),.03,.88,rot=(-sin(a)*.4,cos(a)*.4,0),n=6) for a in(.5,2.6,4.7)];m.cyl(GOLD,(0,-.0,.98),.085,.75,.115,rot=(1.05,0,0),n=14);m.cyl(TEAL,(0,-.0,.98),.1,.35,rot=(1.05,0,0),n=14);m.cyl('9bdce8',(0,-.33,1.17),.1,.02,rot=(1.05,0,0),n=14);m.cyl(INK,(0,.35,.78),.045,.1,rot=(1.05,0,0),n=10)
@D('bikes')
def _(m):
 [m.rope('8a979b',(x,.3,.02),(x,.3,.45),0,.025,1) for x in(-.75,-.25,.25,.75)];m.rope('8a979b',(-.8,.3,.45),(.8,.3,.45),0,.025,1)
 for x,c in((-.5,TEAL),(.4,RED)):
  for y in(-.36,.36):[m.ball(INK,(x,y+cos(a)*.27,.29+sin(a)*.27),.035,n=5,m=3) for a in [i*pi/9 for i in range(18)]];m.ball('c7d2d4',(x,y,.29),.04,n=6)
  m.rope(c,(x,-.36,.29),(x,0,.3),0,.025,1);m.rope(c,(x,0,.3),(x,.3,.66),0,.025,1);m.rope(c,(x,-.27,.62),(x,.28,.6),0,.025,1);m.rope(c,(x,-.36,.29),(x,-.26,.75),0,.022,1);m.rope(INK,(x-.17,-.27,.8),(x+.17,-.27,.8),0,.02,1);m.ball(OAK,(x,.32,.72),(.06,.12,.04),n=8);crate(m,(x,-.48,.62),.24)
@D('bookbox')
def _(m):
 m.box(OAK,(0,0,.45),(.12,.12,.9));m.box(TEAL,(0,0,1.18),(.8,.42,.7),b=.03);m.box('3a2a22',(0,-.2,1.18),(.66,.04,.56));[m.box(R.choice([RED,GOLD,LILA,'86b85c',WHITE,ORANGE]),(-.28+i%8*.08,-.215,1.05+i//8*.27),(.065,.03,.2),jit=.08) for i in range(16)];m.box(PALE,(0,-.21,1.175),(.68,.06,.03));m.push((0,0,1.53));roof(m,.8,.45,0,.3,'tile',RED,.06,over=.1);m.pop();flower(m,(.25,-.15,0));flower(m,(-.22,-.1,0))
@D('flag')
def _(m):
 base(m,.26,.14);m.cyl(WHITE,(0,0,1.5),.045,2.8,.03,n=8);m.ball(GOLD,(0,0,2.95),.08)
 for i in range(8):m.box([TEAL,TEAL,WHITE,WHITE,TEAL,TEAL,WHITE,WHITE][i],(.1+i*.12,.04*sin(i*.9),2.55-.012*i),(.125,.03,.62),rot=(0,0,.35*cos(i*.9)),jit=.02)
 mark(m,'paw',(.52,-.07,2.5),.42,RED)
@D('fairylights')
def _(m):[m.cyl(OAK,(x,0,1.0),.05,2.0,n=8) for x in(-1.35,1.35)];[m.ball(GOLD,(x,0,2.03),.07) for x in(-1.35,1.35)];lights(m,(-1.35,0,1.95),(1.35,0,1.95),.38,13);lights(m,(-1.35,0,1.75),(1.35,0,1.75),.5,11);[flower(m,(x+q,-.12,0)) for x in(-1.35,1.35) for q in(-.12,.1)]
@D('dogstatue')
def _(m):base(m,.42,.4);puppy(m,(0,.02,.46),1.25,'cfc8b8','d9d2c4');flower(m,(.42,-.4,0));flower(m,(-.42,-.4,0))
@D('catstatue')
def _(m):base(m,.42,.4);kitty(m,(0,.02,.46),1.3,'cfc8b8','d9d2c4');flower(m,(.42,-.4,0),LILA);flower(m,(-.42,-.4,0),LILA)
@D('wishwell')
def _(m):
 [m.box(R.choice([STONE,'b8ad98']),(cos(i*pi/6+j*.26)*.55,sin(i*pi/6+j*.26)*.55,.12+j*.2),(.18,.3,.19),rot=(0,0,i*pi/6+j*.26),b=.04,jit=.1) for i in range(12) for j in range(3)];disc(m,'4aa9b8',(0,0,.45),.46,.04);[m.box(OAK,(x*.62,0,1.0),(.1,.1,1.3)) for x in(-1,1)];m.cyl(OAK,(0,0,1.3),.05,1.3,rot=(0,pi/2,0),n=8);m.push((0,0,1.6));roof(m,1.4,.9,0,.5,'shake',LILA,.1,over=.1);m.pop();m.rope('d9b98a',(0,0,1.28),(0,0,.8),0,.018,2);m.cyl(PALE,(0,0,.7),.11,.2,.14,n=10);[m.ball(GOLD,(R.uniform(-.3,.3),R.uniform(-.3,.3),.48),.03,n=6) for _ in range(6)]
# ------------------------------------------------------------------ garden
@D('cherry',dark=.55)
def _(m):trunk(m,1.2,.15,'6b4438');blossom(m,(0,0,1.85),.88,('f7b8cc','f29bb8','fbd3df'));[m.ball('f7b8cc',(R.uniform(-.8,.8),R.uniform(-.8,.8),.02),(.05,.04,.012),n=5,m=3) for _ in range(16)]
@D('maple',dark=.55)
def _(m):trunk(m,1.25,.16);blossom(m,(0,0,1.95),.92,('e2603a','f0963c','d2473c','f5b83c'));[m.ball(R.choice(['e2603a','f0963c']),(R.uniform(-.8,.8),R.uniform(-.8,.8),.02),(.06,.05,.012),n=5,m=3) for _ in range(12)]
@D('willow',dark=.55)
def _(m):
 trunk(m,1.6,.2);blossom(m,(0,0,2.1),.8,('8fbf55','a4cc62','7fae4a'),12)
 for i in range(34):a=i*2.4;r=.55+.55*(i%5)/4;[m.ball(R.choice(['8fbf55','a4cc62','7fae4a']),(cos(a)*(r+.05*j),sin(a)*(r+.05*j),1.95-.2*j),(.07,.07,.13),n=5,m=4) for j in range(R.randint(4,8))]
@D('palm',dark=.55)
def _(m):
 for i in range(9):m.cyl(['a9825a','93704c'][i%2],(.05*i*i*.12,0,.12+i*.22),.13-.006*i,.23,.12-.006*i,rot=(0,.05*i*.4,0),n=9)
 for k in range(9):
  a=k*2*pi/9
  for j in range(7):t=(j+.5)/7;q=1.15*t;m.box(['5f9e3f','6fb04a'][j%2],(.42+cos(a)*q,sin(a)*q,2.1+.35*sin(t*2.6)-.55*t*t),(.2,.3*(1-t*.7),.035),rot=(0,-.6+1.6*t,0) if 0 else (0,0,a),jit=.08)
 [m.ball('8a5636',(.42+cos(a)*.14,sin(a)*.14,1.98),.09,n=8) for a in(.4,2.4,4.4)]
@D('topiarydog')
def _(m):m.cyl('c97b4a',(0,0,.18),.27,.36,.34,n=14);m.cyl('6d4630',(0,0,.35),.3,.03,n=12);puppy(m,(0,0,.38),1.15,'6fa548','7fb556')
@D('topiarycat')
def _(m):m.cyl('c97b4a',(0,0,.18),.27,.36,.34,n=14);m.cyl('6d4630',(0,0,.35),.3,.03,n=12);kitty(m,(0,0,.38),1.15,'6fa548','7fb556')
@D('rosearch')
def _(m):arch(m,(0,0),2.1,1.7);[m.ball(R.choice(['e2504b',PINK,'f7c6d4']),(cos(a)*.87+R.uniform(-.06,.06),R.uniform(-.16,.1),(1.72+sin(a)*.66)) if a>=0 else (0,0,0),.085,n=7,m=5) for a in [i*pi/21 for i in range(22)]];[m.ball(R.choice(['e2504b',PINK,'f7c6d4',LEAF]),(s_*.86,R.uniform(-.14,.05),z),.08,n=7,m=5) for s_ in(-1,1) for z in [i*.15+.2 for i in range(10)]]
def rows(m,fn,n=7,w=1.8):m.box('6d4630',(0,0,.09),(w,.66,.18),b=.03);[m.ball(STONE,(-w/2+.05+i*.19,-.38,.06),(.11,.09,.08),n=6,m=4,rough=.12,smooth=False) for i in range(int(w/.19))];[fn(-w/2+.17+(w-.34)*i/(n-1),(-.14,.14)[i%2]) for i in range(n)]
@D('tulips')
def _(m):rows(m,lambda x,y:[(m.cyl(LEAF,(x+q,y+q,.32),.014,.3,n=4),m.ball(R.choice(['e2504b',GOLD,PINK,LILA,'f7f1e2']),(x+q,y+q,.5),(.05,.05,.075),n=7,m=5),m.blade(LEAF,(x+q,y+q,.18),.24,.03,.08,R.uniform(0,6))) for q in(-.05,.06)],9)
@D('sunbed')
def _(m):rows(m,lambda x,y:(m.cyl(LEAF,(x,y,.5),.02,.75,n=5),m.cyl(GOLD,(x,y-.05,.92),.15,.04,rot=(1.2,0,0),n=12),m.cyl('6b3f22',(x,y-.075,.93),.075,.04,rot=(1.2,0,0),n=10),m.ball(LEAF,(x+.08,y,.5),(.1,.04,.05),n=6)),6)
@D('lavbed')
def _(m):rows(m,lambda x,y:[(m.cyl('7c9c5e',(x+q*.06,y+R.uniform(-.05,.05),.34),.01,.34,n=3),[m.ball(['9b7cc0','b59ad6'][k%2],(x+q*.06,y,.44+k*.055),(.032,.032,.035),n=5,m=3) for k in range(4)]) for q in(-1,0,1)],9)
@D('pumpkins')
def _(m):[gourd(m,p,k,c) for p,k,c in(((-.3,.1,0),1.0,'f08a2c'),((.35,-.1,0),.75,'e8743a'),((.05,-.4,0),.5,'f5c26a'),((-.5,-.4,0),.45,'f08a2c'))];[m.ball(LEAF,(R.uniform(-.7,.7),R.uniform(-.5,.5),.06),(.13,.12,.03),n=7) for _ in range(9)]
@D('mushring')
def _(m):[(m.cyl('f3e6cc',(cos(a)*.62,sin(a)*.62,.12*k),.05*k,.24*k,.04*k,n=8),m.ball(c,(cos(a)*.62,sin(a)*.62,.25*k),(.14*k,.14*k,.1*k),n=10,m=6),m.ball(WHITE,(cos(a)*.62-.04,sin(a)*.62-.06*k,.32*k),.03*k,n=6)) for a,k,c in [(i*pi/4,R.uniform(.7,1.3),['e2504b','e8963c','c98aa8'][i%3]) for i in range(8)]];[tuft(m,(R.uniform(-.4,.4),R.uniform(-.4,.4),0),.8,n=3) for _ in range(5)]
@D('herbspiral')
def _(m):
 for i in range(30):a=i*.42;r=.9-.022*i;m.box(R.choice([STONE,'b8ad98']),(cos(a)*r,sin(a)*r,.08+i*.018),(.2,.2,.16+i*.036),rot=(0,0,a),b=.04,jit=.1)
 m.ball('6d4630',(0,0,.1),(.85,.85,.5),n=14);[m.ball(R.choice(['86b85c','6aa845','9ccc58',LILA]),(cos(a)*r,sin(a)*r,.62-.5*r*.55),.1,n=6,m=4,rough=.1) for a,r in [(i*2.4,.12+.022*i) for i in range(26)]]
@D('greenhouse')
def _(m):
 m.box(STONE,(0,0,.12),(2.8,1.8,.24),b=.03);m.box('6d4630',(0,.45,.3),(2.5,.6,.2));m.box('6d4630',(-.7,-.5,.3),(1.1,.5,.2))
 for i in range(14):m.ball(R.choice(['6aa845','86b85c','e2504b','f0963c']),(-1.15+i*.177,.45+R.uniform(-.15,.15),.5+R.uniform(0,.35)),.13,n=7,m=5)
 for x in(-1.35,-.45,.45,1.35):[m.box(WHITE,(x,y,.85),(.07,.07,1.25)) for y in(-.86,.86)];[m.box(WHITE,(x,s_*.43,1.75),(.06,1.0,.06),rot=(s_*-.6,0,0)) for s_ in(-1,1)]
 for y in(-.86,.86):m.box(WHITE,(0,y,1.47),(2.8,.08,.07));m.box(WHITE,(0,0,2.04),(2.8,.08,.08))
 m.box('d3eef0',(0,.88,.85),(2.7,.02,1.15));[m.box('e2f5f5',(-.9+i*.9,.44,1.76),(.8,.95,.015),rot=(-.6,0,0)) for i in range(3)];door(m,.75,-.86,TEAL,h=1.15,w=.62,z0=.24)
@D('koipond')
def _(m):
 disc(m,'3f9fb0',(0,0,.04),1.3,.05,26);[m.ball(STONE,(cos(i*pi/11)*1.32,sin(i*pi/11)*1.32,.09),(.19,.16,.14),n=7,m=5,rough=.13,jit=.12) for i in range(22)];[(m.ball(c,(x,y,.08),(.08,.2,.03),rot=(0,0,a),n=9),m.ball(WHITE,(x+.02,y,.095),(.04,.07,.02),rot=(0,0,a),n=7)) for x,y,a,c in((.3,.3,.6,ORANGE),(-.5,.1,2.2,'e2504b'),(.1,-.6,1.4,GOLD),(-.2,.7,.2,ORANGE))];[m.cyl('6aa84f',(x,y,.075),.18,.02,n=10) for x,y in((.8,.4),(.75,-.4),(-.8,-.4))];m.ball(PINK,(.8,.4,.14),(.09,.09,.07));m.box(RED,(-.2,1.0,.45),(.9,.08,.08));[m.box(RED,(-.2+x*.36,1.0,.25),(.08,.08,.5)) for x in(-1,1)];m.box(RED,(-.2,1.0,.56),(1.2,.12,.07),b=.02)
@D('bamboo')
def _(m):[([m.cyl(['8fb84a','7fa83f'][j%2],(x,y,.15+j*.28),.035,.27,n=7) for j in range(k)],[m.ball('7fb040',(x+R.uniform(-.2,.2),y+R.uniform(-.2,.2),.28*k-R.uniform(-.1,.5)),(.16,.04,.03),rot=(0,R.uniform(-.6,.6),R.uniform(0,3)),n=6,m=3) for _ in range(7)]) for x,y,k in((-.25,.1,8),(.05,.2,9),(.28,.0,7),(-.05,-.2,6),(.2,-.25,5))];[m.ball(STONE,(cos(a)*.42,sin(a)*.42,.05),.09,n=6,m=4,rough=.1) for a in [i*pi/5 for i in range(10)]]
@D('cactus')
def _(m):m.cyl('c97b4a',(0,0,.16),.25,.32,.31,n=14);m.cyl('e6c98a',(0,0,.31),.27,.03,n=12);m.ball('5f9e5a',(0,0,.72),(.17,.17,.45),n=12,m=9);[(m.ball('5f9e5a',(s_*.24,0,z),(.13,.07,.07),n=9),m.ball('5f9e5a',(s_*.33,0,z+.13),(.075,.075,.17),n=9)) for s_,z in((-1,.7),(1,.85))];[m.ball(PINK,p,.07,n=8) for p in((0,0,1.18),(.33,0,1.17))]
@D('beehives')
def _(m):[(m.cyl('e3b04a',(x,0,.32+j*.13),.27-.02*j*j*.5,.13,.27-.02*(j+1)**2*.45,n=16) ,) for x in(-.42,.42) for j in range(4)];[(m.box(OAK,(x,0,.12),(.62,.62,.08),b=.02),m.cyl('3a2a22',(x,-.26,.42),.07,.05,rot=(pi/2,0,0),n=10),m.ball('e3b04a',(x,0,.86),.08)) for x in(-.42,.42)];[(m.ball(GOLD,p,(.05,.035,.035),n=7),m.ball(WHITE,(p[0],p[1],p[2]+.04),(.03,.05,.012),n=5)) for p in((0,-.4,.9),(.3,-.45,1.05),(-.5,-.4,.75))]
# ------------------------------------------------------------------ paths and fences
@D('ironfence')
def _(m):[(m.cyl('3c4a50',(-.9+i*.2,0,.42),.018,.84,n=5),m.cyl('3c4a50',(-.9+i*.2,0,.88),.04,.09,.001,n=6)) for i in range(10)];[m.box('3c4a50',(0,0,z),(2.0,.035,.04)) for z in(.14,.7)];[m.box('8d8678',(x,0,.48),(.17,.17,.96),b=.03) for x in(-.98,.98)]
@D('ropefence')
def _(m):[m.cyl(OAK,(x,0,.36),.075,.72,.065,n=8) for x in(-.95,0,.95)];[m.rope('e3cb9b',(a,0,z),(a+.95,0,z),.1,.03,7) for a in(-.95,0) for z in(.34,.62)]
@D('bamboofence')
def _(m):[m.cyl(['c9b45a','b8a24a'][i%2],(-.93+i*.124,0,.4+.04*(i%3)),.052,.8+.08*(i%3),n=7) for i in range(16)];[m.cyl('8a5636',(0,-.06,z),.03,2,rot=(0,pi/2,0),n=6) for z in(.25,.62)]
@D('flowerfence')
def _(m):picket(m,(-1,0),(1,0),WHITE);[m.ball(LEAF,(-.9+i*.12,-.09,R.uniform(.12,.4)),(.1,.06,.08),n=6,m=4) for i in range(16)];[m.ball(R.choice([PINK,'e2504b',LILA,GOLD]),(-.9+i*.15,-.15,R.uniform(.18,.48)),.055,n=7,m=5) for i in range(13)]
@D('hedgearch')
def _(m):
 for s_ in(-1,1):[m.ball('4f8a3c',(s_*.72+R.uniform(-.05,.05),R.uniform(-.08,.08),.2+i*.2),(.22,.24,.2),n=7,m=5,rough=.1,jit=.12) for i in range(8)]
 [m.ball('5f9440',(cos(a)*.72,R.uniform(-.08,.08),1.7+sin(a)*.5),(.22,.24,.2),n=7,m=5,rough=.1,jit=.12) for a in [i*pi/9 for i in range(10)]]
@D('brick')
def _(m):[m.box(R.choice(['c2694a','b5583c','cf7d5c','a94f38']),(-.86+i*.345+(j%2)*.17-.08,-.88+j*.196,.02),(.33,.18,.045),b=.01,jit=.08) for i in range(6) for j in range(10) if abs(-.86+i*.345+(j%2)*.17-.08)<.9]
@D('deck')
def _(m):plank(m,-.98,.98,-.98,.98,.035,'b98652',.245,.06)
@D('petals')
def _(m):[m.ball(R.choice(['f7b8cc','fbd3df','f29bb8','fff3dd']),(R.uniform(-.95,.95),R.uniform(-.95,.95),.012),(.07,.05,.01),rot=(0,0,R.uniform(0,3)),n=6,m=3) for _ in range(75)]
@D('steplight')
def _(m):m.cyl('8d8678',(0,0,.06),.14,.12,.12,n=10);m.cyl('3c4a50',(0,0,.24),.035,.28,n=7);m.cyl('ffdf82',(0,0,.43),.08,.13,n=10);m.cyl('3c4a50',(0,0,.54),.13,.09,.02,n=10)
@D('logfence')
def _(m):[m.cyl('8a6844',(x,0,.34),.1,.68,.09,n=8) for x in(-.9,.9)];[(m.cyl('a9825a',(0,0,z),.075,2.0,rot=(0,pi/2,0),n=8),m.cyl('dcb27c',(1.0,0,z),.06,.01,rot=(0,pi/2,0),n=8)) for z in(.22,.48)];m.ball('7cab4e',(-.4,0,.57),(.2,.07,.03),n=7)
# ------------------------------------------------------------------ rare, bought with diamonds from play
def tower(m,x,y,h,r,c,rc):
 m.cyl(c,(x,y,h/2),r,h,r*.95,n=14);m.cyl('fff3dd',(x,y,h),r*1.12,.12,n=14);m.cyl(rc,(x,y,h+.42),r*1.25,.75,.02,n=14);m.ball(GOLD,(x,y,h+.84),.07);m.box('3a5a62',(x,y-r*.97,h*.7),(.16,.06,.26),b=.02)
@D('dogcastle')
def _(m):
 for x,y in((-1.05,.6),(1.05,.6)):tower(m,x,y,1.9,.36,'e9dcc0',RED)
 m.box('e9dcc0',(0,.55,.7),(1.9,1.2,1.4),b=.02);[m.box('fff3dd',(-.84+i*.34,-.03,1.5),(.2,.16,.2),b=.02) for i in range(6)];[m.box(R.choice(['d9caa8','e9dcc0','cdbd9a']),(-.75+i%6*.3+(i//6%2)*.1,-.06,.18+i//6*.2),(.27,.03,.16),b=.01,jit=.05) for i in range(36)]
 m.cyl('b0522f',(0,-.1,.5),.36,.06,rot=(pi/2,0,0),n=18);m.box('b0522f',(0,-.1,.26),(.72,.06,.5));m.cyl('3a2a22',(0,-.13,.5),.29,.05,rot=(pi/2,0,0),n=18);m.box('3a2a22',(0,-.13,.26),(.58,.05,.5));tower(m,0,.8,2.3,.4,'f3e6cc',NAVY);plate(m,(0,-.12,1.12),.9);m.push((0,-.6,0));m.box(OAK,(0,0,.06),(.7,.9,.08),b=.02);m.pop();puppy(m,(.85,-.75,0),.75,'e0a552',WHITE,-.3);bone(m,(-.8,-.8,.1),.5,(pi/2,0,.4))
@D('catcastle')
def _(m):
 for x,y,h,c,rc in((-.9,.5,2.3,'c4aadc',LILA),(.95,.55,1.7,'d9c6ea',PINK),(0,.75,2.9,'e8dcf2','8a6bb0')):tower(m,x,y,h,.4,c,rc)
 m.box('d9c6ea',(0,.5,.55),(1.7,1.0,1.1),b=.02);[m.box('fff3dd',(-.75+i*.3,-.0,1.18),(.18,.14,.18),b=.02) for i in range(6)];m.cyl('3a2a22',(0,-.02,.42),.28,.06,rot=(pi/2,0,0),n=16);m.box('3a2a22',(0,-.02,.22),(.56,.06,.4));[m.box(PALE,(-.9+i*.3,-.35,.45+i*.13),(.32,.4,.06),b=.02) for i in range(4)];cot(m,PINK,(.5,-.5,0),.8,.6,.14);kitty(m,(.5,-.45,.12),.75,'fffaf2','fffaf2',.2);kitty(m,(-.9,-.35,.5),.5,'4a4f5c',WHITE,.3);mark(m,'paw',(0,-.05,.92),.34,GOLD)
@D('golddog')
def _(m):base(m,.44,.44);puppy(m,(0,.02,.5),1.35,GOLD,'ffd66b');star(m,(0,-.47,.28),.14,.05,.28) if 0 else mark(m,'paw',(0,-.47,.28),.22,GOLD)
@D('goldcat')
def _(m):base(m,.44,.44);kitty(m,(0,.02,.5),1.4,GOLD,'ffd66b');mark(m,'paw',(0,-.47,.28),.22,GOLD)
@D('waterfall')
def _(m):
 [m.ball(R.choice([STONE,'8d8a80','b8ad98']),(R.uniform(-1.2,1.2),R.uniform(.1,.85),R.uniform(.1,1.5)*(1-abs(0))),(R.uniform(.35,.6),R.uniform(.3,.45),R.uniform(.3,.5)),n=8,m=6,rough=.14,jit=.12,smooth=False) for _ in range(20)];m.ball(STONE,(0,.6,1.6),(.7,.45,.4),n=9,rough=.1)
 disc(m,'4aa9b8',(0,-.35,.06),1.0,.08,20);[m.box(['bfeaf4','9bdce8','e6fbff'][i%3],(-.3+i*.12,-.02-.03*(i%2),.92),(.11,.08,1.7),jit=.03) for i in range(6)];m.box('9bdce8',(0,.3,1.78),(.7,.7,.08));[m.ball('f7fdfd',(R.uniform(-.45,.45),-.15+R.uniform(-.1,.1),.14),R.uniform(.08,.15),n=8,m=5) for _ in range(10)];[m.ball(R.choice(['6aa845','86b85c']),(x,y,z),(.25,.2,.12),n=7,m=5,rough=.12) for x,y,z in((-.9,.3,1.1),(.95,.4,.9),(.3,.6,2.0),(-.5,.7,1.75))];[flower(m,(x,-1.0,0)) for x in(-.9,-.6,.7,1.0)]
@D('windmill')
def _(m):
 m.cyl('f3e6cc',(0,.1,1.1),.72,2.2,.5,n=14);m.cyl(STONE,(0,.1,.12),.8,.24,n=14);m.cyl(RED,(0,.1,2.45),.6,.6,.05,n=14);m.ball(GOLD,(0,.1,2.78),.07);door(m,0,-.55,TEAL,h=.9,w=.5,z0=.1);m.box(GLASS,(0,-.5,1.6),(.26,.06,.3),b=.02);m.cyl(OAK,(0,-.6,2.15),.09,.4,rot=(pi/2,0,0),n=10)
 for i in range(4):m.push((0,-.78,2.15),(0,i*pi/2+.35,0));m.box(OAK,(0,0,.6),(.06,.05,1.2));m.box(WHITE,(.15,0,.72),(.28,.025,.9),jit=.02);[m.box('d9c7a4',(.15,-.02,.34+j*.19),(.3,.03,.03)) for j in range(5)];m.pop()
 [flower(m,(x,-.95,0)) for x in(-.7,-.4,.45,.75)]
@D('carousel')
def _(m):
 disc(m,'c9573f',(0,0,.12),1.75,.24,28);disc(m,PALE,(0,0,.26),1.65,.05,28);m.cyl(WHITE,(0,0,1.2),.28,1.9,n=14)
 for i in range(12):
  a=i*pi/6;b=a+pi/6;m.add([(cos(a)*1.85,sin(a)*1.85,2.1),(cos(b)*1.85,sin(b)*1.85,2.1),(0,0,2.95)],[(0,1,2),(2,1,0)],[RED,WHITE][i%2],(0,0,0),convex=False,jit=.02);m.ball([GOLD,TEAL][i%2],(cos(a+pi/12)*1.78,sin(a+pi/12)*1.78,2.02),(.2,.2,.14),n=8)
 m.ball(GOLD,(0,0,3.0),.14)
 for i in range(6):a=i*pi/3+.3;p=(cos(a)*1.2,sin(a)*1.2);m.cyl(GOLD,(p[0],p[1],1.15),.03,1.85,n=6);(puppy if i%2 else kitty)(m,(p[0],p[1],.5+.16*(i%3)),.75,['e0a552','778293','c9763f','e8963c','35333b','fffaf2'][i],WHITE,a+pi/2+pi/2)
@D('minilight')
def _(m):
 [m.ball(STONE,(cos(a)*.7,sin(a)*.7,.12),(.3,.28,.22),n=7,m=5,rough=.12,jit=.12) for a in [i*pi/4 for i in range(8)]]
 for i in range(5):m.cyl([RED,WHITE][i%2],(0,0,.42+i*.42),.5-.05*i,.43,.45-.05*i,n=18)
 m.cyl(INK,(0,0,2.42),.4,.08,n=18);m.cyl('ffe08a',(0,0,2.65),.2,.4,n=12);[m.cyl(INK,(cos(a)*.22,sin(a)*.22,2.65),.015,.4,n=4) for a in [i*pi/3 for i in range(6)]];m.cyl(RED,(0,0,2.98),.33,.32,.02,n=16);m.ball(GOLD,(0,0,3.16),.06);m.cyl('3a2a22',(0,-.47,.42),.16,.06,rot=(pi/2,0,0),n=12)
@D('balloon')
def _(m):
 for i in range(16):
  a=i*pi/8;c=[RED,GOLD,TEAL,WHITE][i%4]
  for j in range(9):
   u=-pi/2+pi*(j+.5)/9;r=.98*cos(u)*(1 if u>0 else .92);m.box(c,(cos(a)*r,sin(a)*r,2.55+1.08*sin(u)),(.06,.4*max(.12,cos(u)),.4),rot=(0,-u,a),jit=.02)
 [m.rope('c9b48a',(cos(a)*.42,sin(a)*.42,1.62),(cos(a)*.3,sin(a)*.3,.8),0,.014,1) for a in [i*pi/2+.78 for i in range(4)]];basket_(m,(0,0,.3),.36,.48);puppy(m,(-.1,0,.45),.62,'c9763f',WHITE,.2);kitty(m,(.16,.05,.5),.55,'778293',WHITE,-.2);m.cyl('d9b98a',(.8,-.5,.12),.12,.24,n=9);m.rope('c9b48a',(.3,-.15,.7),(.8,-.5,.2),.05,.014,4)
def basket_(m,p,r,h):[m.cyl(['c9954f','b9823f'][i%2],(p[0],p[1],p[2]+h*(i+.5)/6),r*(.86+.03*i),h/6+.01,r*(.89+.03*i),n=14,jit=.08) for i in range(6)];m.cyl(OAK,(p[0],p[1],p[2]+h),r*1.08,.05,n=14)
@D('treehouse')
def _(m):
 m.cyl('80583c',(0,.2,1.0),.42,2.0,.3,n=10);[m.ball('80583c',(cos(a)*.42,.2+sin(a)*.42,.08),(.24,.18,.12),n=7) for a in [i*pi/3 for i in range(6)]];plank(m,-1.25,1.25,-.95,1.1,1.35);m.push((0,.2,1.38));walls(m,1.5,1.2,0,.85,'boards','c98a4f');roof(m,1.5,1.2,.85,.7,'shake','6fa548',.16,over=.22);m.pop();m.cyl(CREAM,(-.35,-.42,1.75),.24,.05,rot=(pi/2,0,0),n=14);m.cyl('3a2a22',(-.35,-.44,1.75),.19,.05,rot=(pi/2,0,0),n=14);window(m,.38,1.85,-.4,.36,.4,box=False)
 [m.box(PALE,(1.0,-1.05-i*.0,.2+i*.26),(.5,.09,.05)) for i in range(5)];[m.box(OAK,(1.0+x,-1.03,.7),(.05,.05,1.4)) for x in(-.25,.25)];rail(m,(-1.2,-.9),(.7,-.9)) if 0 else [m.box(CREAM,(-1.2+i*.3,-.92,1.6),(.05,.05,.42)) for i in range(7)];m.box(CREAM,(-.3,-.92,1.8),(1.9,.05,.05));blossom(m,(-.85,.75,2.55),.6,('5f9e3f','6fb04a','7fbf55'),9);blossom(m,(.95,.75,2.5),.62,('5f9e3f','6fb04a','7fbf55'),9);blossom(m,(0,.95,3.0),.65,('5f9e3f','6fb04a','7fbf55'),9);puppy(m,(-.75,-.6,1.38),.5,'e0a552',WHITE,.2);kitty(m,(-.1,-.65,1.38),.45,'4a4f5c',WHITE)
@D('crystalfount')
def _(m):
 [m.box('d3dfe6',(cos(i*pi/6)*.85,sin(i*pi/6)*.85,.18),(.2,.46,.36),rot=(0,0,i*pi/6),b=.05,jit=.05) for i in range(12)];disc(m,'8fe3f2',(0,0,.28),.78,.04);[m.push((x,y,.25),(a,b,0)) or m.cyl(ICE[i%4],(0,0,h/2),r,h,r*.8,n=6,smooth=False) or m.cyl(ICE[(i+1)%4],(0,0,h+r*.55),r*.8,r*1.1,.005,n=6,smooth=False) or m.pop() for i,(x,y,h,r,a,b) in enumerate(((0,0,1.25,.2,0,0),(.24,.08,.8,.13,0,.35),(-.24,.05,.9,.14,0,-.32),(.05,-.24,.55,.11,.4,0),(-.08,.24,.7,.12,-.35,0),(.28,-.2,.4,.09,.35,.5)))]
@D('rainbow')
def _(m):
 for j,c in enumerate(('e2504b','f0963c','f7d94a','86c85a','4fb4d4','9b7cc0')):
  for i in range(19):a=pi*(i+.0)/18;r=1.38-j*.11;m.box(c,(cos(a)*r,0,.15+sin(a)*r*1.12),(.13,.24,.26 if 0 else r*pi/18+.05),rot=(0,-a,0),jit=.02)
 [m.ball('fdfdf8',(s_*1.1+x,y,z),r,n=10,m=7) for s_ in(-1,1) for x,y,z,r in((0,0,.2,.3),(.26,-.05,.16,.22),(-.26,-.05,.16,.22),(0,-.2,.14,.2))]
@D('moonbed')
def _(m):
 for i in range(17):a=-.7+i*4.5/16;r=.62;w=.2*sin((i+.5)/17*pi)+.03;m.ball('ffe08a',(cos(a+1.9)*r,0,.78+sin(a+1.9)*r),(w,.15,w),n=10,m=7,jit=.03)
 cot(m,'8a9ed6',(-.02,-.02,.1),.75,.42,.12);m.cyl('5b6aa8',(0,0,.05),.5,.1,n=18);kitty(m,(0,-.02,.24),.55,'4a4f5c',WHITE,.3);[m.ball('fff3b0',p,.05,n=6) for p in((.45,-.1,1.35),(.6,-.05,.95),(.2,-.1,1.05))]
@D('starlamp')
def _(m):m.cyl('5b6aa8',(0,0,.06),.22,.12,.16,n=14);m.cyl('d3dfe6',(0,0,.75),.03,1.35,n=8);star(m,None,.34,.14,1.65,None) if 0 else [m.push((0,0,1.65),(0,i*2*pi/5,0)) or m.prism('ffe08a',[(-.13,.08),(.13,.08),(0,.42)],-.09,.09) or m.pop() for i in range(5)];m.cyl('ffe08a',(0,0,1.65),.17,.18,rot=(pi/2,0,0),n=10);[m.ball('fff3b0',p,.04,n=6) for p in((.35,0,1.25),(-.32,0,1.3),(.3,0,2.05),(-.34,0,2.0))]
@D('pirate')
def _(m):
 for i in range(9):t=(i-4)/4;m.box(['8a5636','a9714a'][i%2],(t*1.25,0,.42+.25*t*t),(.32,1.15*(1-.38*t*t),.62),b=.05,jit=.05)
 m.box(PALE,(0,0,.74),(2.2,.85,.06));m.box('8a5636',(1.2,0,1.05),(.55,.85,.5),b=.04);m.cyl(OAK,(-.1,0,1.7),.06,2.0,n=8);[m.prism(WHITE if k else RED,[(-.62,1.25+k*.62),(.5,1.25+k*.62),(.38,1.8+k*.62),(-.5,1.8+k*.62)],-.08,-.04) for k in(0,1)];mark(m,'paw',(-.05,-.12,2.15),.42,INK);m.prism(INK,[(-.1,2.65),(.38,2.78),(-.1,2.92)],-.01,.01);m.cyl(OAK,(-1.45,0,.95),.05,.8,rot=(0,-1.1,0),n=7);[m.cyl('3a2a22',(-.5+i*.5,-.52+.05*abs(i-1),.45),.09,.06,rot=(pi/2,0,0),n=10) for i in range(3)];puppy(m,(1.2,-.05,1.28),.6,'c9763f',WHITE,.3);kitty(m,(-.65,-.1,.76),.55,'e8963c',WHITE);[disc(m,'9bdce8',(x,-.62,.03),.3,.03,10) for x in(-.8,0,.8)]
@D('snowglobe')
def _(m):
 m.cyl('8a5636',(0,0,.16),.85,.32,.75,n=20);m.cyl(GOLD,(0,0,.33),.78,.06,n=20);m.cyl('f7fbfd',(0,0,.4),.7,.1,n=20)
 for i in range(8):
  a=i*pi/4+.2;[m.box('dff3fa',(cos(a)*r,sin(a)*r,z),(.03,.1,.34),rot=(0,-t,a),jit=.01) for r,z,t in((.86,.75,-.15),(.84,1.1,.35),(.64,1.42,.85),(.3,1.6,1.25))]
 pine_(m,(-.3,.15,.42),.5);pine_(m,(.35,.2,.42),.4);m.box(RED,(.02,.05,.58),(.36,.3,.3));m.prism('f7fbfd',[(-.2,.72),(.24,.72),(.02,.98)],-.14,.24);puppy(m,(.12,-.3,.44),.34,'e0a552',WHITE);[m.ball('ffffff',(cos(a)*r,sin(a)*r*.6-.3,.6+z),.025,n=5,m=3) for a,r,z in [(i*2.4,.1+.03*i,R.uniform(0,.8)) for i in range(16)]]
def pine_(m,p,h):[m.cyl('4f8a5c',(p[0],p[1],p[2]+h*(.25+.25*i)),h*.3*(1-.25*i),h*.36,.01,n=8) for i in range(3)]
@D('butterfly')
def _(m):
 disc(m,'7fae55',(0,0,.05),.9,.08,20);[flower(m,(cos(a)*r,sin(a)*r,.08),k=1.4) for a,r in [(i*2.4,.15+.035*i) for i in range(20)]]
 for x,y,z,c,a in((-.5,-.3,.85,'8fd6e6',.4),(.4,.1,1.15,PINK,-.3),(.05,-.5,1.4,GOLD,.1),(-.3,.4,1.55,LILA,.6),(.6,-.4,.7,ORANGE,-.5)):
  m.push((x,y,z),(.5,0,a),1.5);m.ball(INK,(0,0,0),(.015,.06,.015),n=6);[(m.ball(c,(s_*.07,-.02,.03),(.075,.06,.01),rot=(0,s_*-.5,0),n=9),m.ball(WHITE,(s_*.08,-.02,.045),(.03,.025,.008),rot=(0,s_*-.5,0),n=6),m.ball(c,(s_*.05,.05,.025),(.05,.045,.01),rot=(0,s_*-.5,0),n=8)) for s_ in(-1,1)];m.pop();m.cyl('d3dfe6',(x,y,z/2),.007,z,n=3)
@D('musicbox')
def _(m):m.box('c4664f',(0,0,.35),(1.3,1.0,.7),b=.05);m.box(GOLD,(0,-.51,.35),(1.0,.02,.45),b=.01);mark(m,'paw',(0,-.54,.36),.4,'c4664f');m.box('a94f3f',(0,.5,1.0),(1.3,.1,.8),rot=(-.25,0,0),b=.03);m.box('f7d9e3',(0,.43,.98),(1.1,.04,.62),rot=(-.25,0,0));disc(m,GOLD,(0,-.05,.73),.38,.06);disc(m,PINK,(0,-.05,.77),.32,.04);kitty(m,(-.12,-.05,.78),.6,'fffaf2','fffaf2',.3);puppy(m,(.16,-.05,.78),.55,'c9763f',WHITE,-.3);m.cyl(GOLD,(.72,0,.4),.03,.2,rot=(0,pi/2,0),n=6);m.ball(GOLD,(.84,0,.48),.06)
@D('rocket')
def _(m):
 m.cyl('8d9aa0',(0,0,.06),.85,.12,n=18);m.cyl(WHITE,(0,0,1.0),.42,1.4,.42,n=18);m.ball(WHITE,(0,0,.45),(.42,.42,.3),n=16);m.cyl(RED,(0,0,2.05),.43,.75,.03,n=18);[m.push((0,0,0),(0,0,i*pi/2+pi/4)) or m.prism(RED,[(.35,.2),(.8,.05),(.8,.5),(.38,1.0)],-.04,.04) or m.pop() for i in range(4)];m.cyl(GOLD,(0,-.4,1.35),.2,.06,rot=(pi/2,0,0),n=16);m.cyl('8fd0dc',(0,-.42,1.35),.15,.06,rot=(pi/2,0,0),n=16);m.cyl('3a2a22',(0,-.42,.62),.19,.05,rot=(pi/2,0,0),n=14);m.cyl(TEAL,(0,0,1.68),.435,.1,.43,n=18);puppy(m,(0,-.62,.1),.55,'e0a552',WHITE)
@D('aquarium')
def _(m):
 m.box(OAK,(0,0,.25),(2.4,.8,.5),b=.04);m.box('f3dfae',(0,0,.56),(2.2,.66,.12));m.box('6cc4dc',(0,.3,1.05),(2.2,.04,.95));[m.box(WHITE,(x,y,1.05),(.07,.07,1.1)) for x in(-1.12,1.12) for y in(-.34,.34)];[m.box(WHITE,(0,y,z),(2.3,.07,.07)) for y in(-.34,.34) for z in(.53,1.58)]
 [(m.ball(c,(x,-.05,z),(.15,.06,.1),n=10),m.prism(c,[(x+s_*.12,z),(x+s_*.24,z+.09),(x+s_*.24,z-.09)],-.07,-.03),m.ball(WHITE,(x-s_*.08,-.11,z+.02),.022,n=6)) for x,z,c,s_ in((-.6,1.15,ORANGE,1),(.1,1.32,'f7d94a',-1),(.65,1.0,'8a6bb0',1),(-.15,.88,'e2504b',-1))];[m.blade('4fa36a',(-.95+i*.23,.1,.6),R.uniform(.3,.65),.05,.06,R.uniform(0,6)) for i in range(9)];m.box('d3bf94',(.8,0,.72),(.3,.25,.28),b=.05);kitty(m,(-1.0,-.62,0),.7,'e8963c',WHITE,-.5)
@D('northlantern')
def _(m):
 m.cyl('5b6aa8',(0,0,.08),.3,.16,.22,n=6,smooth=False);m.cyl('3f4a7a',(0,0,.55),.05,.8,n=8);m.cyl('7fe0c4',(0,0,1.2),.24,.5,.2,n=6,smooth=False);m.cyl('b59ad6',(0,0,1.2),.17,.54,.15,n=6,smooth=False);m.cyl('3f4a7a',(0,0,1.55),.33,.24,.05,n=6,smooth=False);m.ball('e6fbff',(0,0,1.72),.06);[m.box('3f4a7a',(cos(a)*.24,sin(a)*.24,1.2),(.03,.03,.52)) for a in [i*pi/3 for i in range(6)]]
# ------------------------------------------------------------------ the last levels
@D('hotspring')
def _(m):
 disc(m,'8fd8e2',(0,0,.08),1.15,.1,26);[m.ball(R.choice([STONE,'8d8a80','b8ad98']),(cos(i*pi/10)*1.22,sin(i*pi/10)*1.15,.14),(.25,.2,R.uniform(.14,.3)),n=8,m=5,rough=.13,jit=.12) for i in range(20)];[m.ball('f4fbfb',(R.uniform(-.7,.7),R.uniform(-.6,.6),R.uniform(.4,1.3)),R.uniform(.08,.17),n=8,m=5) for _ in range(9)]
 puppy(m,(-.35,.1,-.02),.8,'c9763f',WHITE,.3);kitty(m,(.45,.15,-.02),.75,'e8963c',WHITE,-.3);m.box(WHITE,(-.35,.02,.62),(.2,.2,.04),b=.01) if 0 else None;m.cyl('8fb84a',(1.1,-.5,.8),.05,1.1,n=8);m.cyl('8fb84a',(.9,-.45,.75),.045,.55,rot=(0,1.2,0),n=8);m.cyl('bfeaf4',(.66,-.42,.4),.025,.5,n=6)
@D('pawgarden')
def _(m):
 for x,y,rx,ry,c in((0,-.35,.72,.58,('e2504b','f29bb0')),(-.92,.15,.26,.34,(GOLD,'f0963c')),(-.36,.72,.27,.36,(LILA,'8a6bb0')),(.36,.72,.27,.36,(LILA,'8a6bb0')),(.92,.15,.26,.34,(GOLD,'f0963c'))):
  m.ball('6d4630',(x,y,.05),(rx*1.08,ry*1.08,.1),n=20,m=6);[m.ball(STONE,(x+cos(a)*rx*1.12,y+sin(a)*ry*1.12,.06),.085,n=6,m=4,rough=.1) for a in [i*pi/9 for i in range(18)]]
  for i in range(int(130*rx*ry)):a=i*2.4;q=sqrt(i/(130*rx*ry));m.ball(R.choice(c),(x+cos(a)*rx*q*.92,y+sin(a)*ry*q*.92,.2),(.06,.06,.045),n=6,m=4,jit=.08);m.ball(LEAF,(x+cos(a+.6)*rx*q*.92,y+sin(a+.6)*ry*q*.92,.14),(.06,.06,.05),n=5,m=3)
@D('lookout')
def _(m):
 [m.box(OAK,(x*.62*(1.12),y*.62*1.12,1.1),(.13,.13,2.3),rot=(y*.06,x*-.06,0),b=.02) for x in(-1,1) for y in(-1,1)];[m.box('a9714a',(0,y*.68,z),(1.5,.07,.09),rot=(0,s_*.55,0)) for y in(-1,1) for z,s_ in((.6,1),(1.5,-1))];plank(m,-.9,.9,-.9,.9,2.2);[m.box(WHITE,(x,y,2.5),(.07,.07,.6)) for x in(-.85,0,.85) for y in(-.85,.85)];[m.box(WHITE,(0,y,2.75),(1.75,.07,.06)) for y in(-.85,.85)];[m.box(WHITE,(x,0,2.75),(.07,1.75,.06)) for x in(-.85,.85)];[m.box(OAK,(x*.8,y*.8,2.95),(.08,.08,1.4)) for x in(-1,1) for y in(-1,1)];m.push((0,0,3.6));roof(m,1.8,1.8,0,.75,'tile',TEAL,.14,over=.18);m.pop();[m.box(PALE,(-.0,-1.0-i*.0,.2+i*.26),(.5,.09,.05)) for i in range(8)];[m.box(OAK,(x,-.99,1.1),(.05,.05,2.2)) for x in(-.25,.25)];plate(m,(0,-.95,2.48),1.0);puppy(m,(.4,-.4,2.22),.6,'35333b',WHITE)
@D('hallfame')
def _(m):
 for x in(-1.25,1.25):m.box('e9e2cf',(x,0,.2),(.7,.7,.4),b=.04);m.cyl('f3ecdc',(x,0,1.25),.24,1.8,.21,n=18);[m.box('dcd3bd',(x+cos(a)*.235,sin(a)*.235,1.25),(.03,.03,1.75)) for a in [i*pi/5 for i in range(10)]];m.box('e9e2cf',(x,0,2.2),(.62,.62,.16),b=.03)
 m.box('f3ecdc',(0,0,2.42),(3.2,.62,.3),b=.04);m.prism('f3ecdc',[(-1.65,2.57),(1.65,2.57),(0,3.3)],-.28,.28);m.prism(TEAL,[(-1.2,2.64),(1.2,2.64),(0,3.15)],-.31,-.27);mark(m,'paw',(0,-.33,2.84),.42,GOLD);[m.ball(GOLD,p,.11) for p in((-1.65,0,2.66),(1.65,0,2.66),(0,0,3.38))];puppy(m,(-1.25,-.55,.0),.75,GOLD,'ffd66b',.2);kitty(m,(1.25,-.55,.0),.78,GOLD,'ffd66b',-.2)
# ------------------------------------------------------------------ wild growth on the other islands
def X(k):return model('x_'+k,dark=.55)
@X('palm')
def _(m):
 for i in range(8):m.cyl(['a9825a','93704c'][i%2],(.006*i*i,0,.14+i*.27),.12-.006*i,.28,.11-.006*i,n=7)
 for k in range(8):
  a=k*pi/4
  for j in range(5):t=(j+.5)/5;q=1.2*t;m.box(['5f9e3f','6fb04a'][j%2],(.35+cos(a)*q,sin(a)*q,2.3+.33*sin(t*2.6)-.6*t*t),(.29,.34*(1-t*.7),.04),rot=(0,0,a),jit=.08)
 [m.ball('8a5636',(.35+cos(a)*.13,sin(a)*.13,2.17),.085,n=6,m=4) for a in(.4,2.4,4.4)]
@X('saguaro')
def _(m):m.cyl('6a9e5a',(0,0,.85),.17,1.7,.15,n=9);m.ball('6a9e5a',(0,0,1.7),(.15,.15,.12),n=9);[(m.cyl('6a9e5a',(s_*.24,0,z),.08,.3,rot=(0,pi/2,0),n=7),m.cyl('6a9e5a',(s_*.4,0,z+.28),.09,.6,.075,n=8),m.ball('6a9e5a',(s_*.4,0,z+.58),(.075,.075,.06),n=7)) for s_,z in((-1,.75),(1,1.0))];m.ball(PINK,(0,0,1.83),.07,n=7);[m.ball('b98d62',(cos(a)*.3,sin(a)*.25,.05),.09,n=6,m=4,rough=.12) for a in(.5,2.7,4.6)]
@X('mesa')
def _(m):[m.cyl(c,(0,0,z),r,h,r*.93,n=9,smooth=False) for z,h,r,c in((.25,.5,.85,'c4683f'),(.7,.45,.68,'d98452'),(1.12,.42,.6,'c4683f'),(1.42,.2,.5,'e39a66'))]
@X('crystal')
def _(m):
 for i,(x,y,h,r,a,b) in enumerate(((0,0,1.3,.2,0,0),(.26,.08,.8,.14,0,.38),(-.26,.05,.95,.15,0,-.34),(.05,-.24,.55,.12,.42,0))):m.push((x,y,-.05),(a,b,0));m.cyl(('b59af0','8f7be0','c9b3f7','7fd6ea')[i],(0,0,h/2),r,h,r*.85,n=6,smooth=False);m.cyl(('d6c6fb','b59af0','e6dcfd','bff0f7')[i],(0,0,h+r*.5),r*.85,r*1.05,.005,n=6,smooth=False);m.pop()
@X('snowpine')
def _(m):
 m.cyl('7a5238',(0,0,.3),.12,.6,.1,n=7)
 for i in range(4):z=.55+i*.5;r=.78-.17*i;m.cyl('4f8a68',(0,0,z+.2),r,.62,r*.12,n=10);m.cyl('f4f9fb',(0,0,z+.33),r*.72,.44,r*.1,n=10)
@X('snowman')
def _(m):m.ball('f4f9fb',(0,0,.28),.3,n=12);m.ball('f4f9fb',(0,0,.7),.22,n=12);m.ball('f4f9fb',(0,0,1.02),.165,n=12);m.cyl(ORANGE,(0,-.22,1.02),.03,.16,.004,rot=(pi/2,0,0),n=6);[m.ball(INK,(s_*.06,-.15,1.07),.02,n=6) for s_ in(-1,1)];m.cyl(RED,(0,0,.88),.17,.07,n=12);m.box(RED,(.12,-.16,.78),(.08,.04,.2));m.cyl(INK,(0,0,1.18),.18,.03,n=12);m.cyl(INK,(0,0,1.28),.12,.2,n=12);[m.rope(OAK,(s_*.18,0,.75),(s_*.45,0,.95),0,.016,1) for s_ in(-1,1)]
