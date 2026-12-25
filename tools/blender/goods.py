# Workshops, sources, crops, goods and buttons. Runs inside village.py and uses its small parts.
IRON='4b565c';COPPER='c97b4a';WOOL='f4ead6';HAY='e3b94f';SOIL='6b442c'
def slab(m,w=1.9,d=1.7,c='b9ac94'):
 if LUX>1:
  # Even paving, later polished in two tones with a golden edge.
  a,b=[('d8cdb8','c9bda6'),('f6f1e8','d7c3a4')][LUX-2];n,k=int(w/.32),int(d/.32)
  m.box(['e4dcc9','fffaf0'][LUX-2],(0,0,.02),(w+.08,d+.08,.08),b=.02,jit=.02)
  if LUX>2:[m.box(GOLD,p,q) for p,q in(((0,-d/2-.045,.045),(w+.1,.02,.04)),((w/2+.045,0,.045),(.02,d+.1,.04)))]
  for i in range(n):
   for j in range(k):m.box([a,b][(i+j)%2],(-w/2+w*(i+.5)/n,-d/2+d*(j+.5)/k,.055),(w/n-.012,d/k-.012,.03),jit=.02)
  return
 for i in range(int(w/.46)):
  for j in range(int(d/.46)):m.box(R.choice([c,STONE,'c7bba3']),(-w/2+.25+i*.46,-d/2+.25+j*.46,.03),(.43,.43,.08),b=.03,jit=.08)
def shed(m,w=1.7,d=1.25,h=1.15,c=OAK,rc=RED,kind='tile',back=True):
 """Open shed: four posts, back wall and a small curved roof."""
 for x in(-1,1):
  for y in(-1,1):
   if LUX>2:m.cyl(WHITE,(x*w/2,y*d/2+.12,h/2),.075,h,.06,n=12);m.cyl(GOLD,(x*w/2,y*d/2+.12,h-.05),.09,.07,n=12);m.cyl('e9e2d4',(x*w/2,y*d/2+.12,.09),.11,.1,n=12)
   else:m.box(CREAM,(x*w/2,y*d/2+.12,h/2),(.11,.11,h),b=.02)
 if back:
  for i in range(int(w/.19)):coat(m,'wall',c);m.box(c,(-w/2+.1+i*.19,d/2+.12,h/2),(.18,.06,h-.05),jit=.09);m.part=1
 m.box(CREAM,(0,-d/2+.12,h),(w+.1,.1,.12),b=.02)
 if LUX>1:
  n=int((w+.2)/.2)
  for i in range(n):m.box([rc,'fff3dd'][i%2],(-(w+.2)/2+(w+.2)*(i+.5)/n,-d/2-.02,h-.1),((w+.2)/n-.004,.03,.2),jit=.03);m.ball([rc,'fff3dd'][i%2],(-(w+.2)/2+(w+.2)*(i+.5)/n,-d/2-.02,h-.2),((w+.2)/n*.48,.016,.05),n=8,m=4)
  for x in(-1,1):m.ball('ffd36b',(x*(w/2-.02),-d/2-.03,h-.3),(.06,.06,.085),n=8,m=6);m.cyl(GOLD if LUX>2 else '3c4a50',(x*(w/2-.02),-d/2-.03,h-.2),.06,.05,.02,n=8)
 m.push((0,.12,0));roof(m,w+.1,d,h+.02,.62,kind,rc,.16,over=.2);m.pop()
def post_sign(m,k,p=(.78,-.72,0)):
 m.box(OAK,(p[0],p[1],.35),(.07,.07,.7),b=.01);m.push((p[0],p[1]-.05,.72));plate(m,(0,0,0),.9) if k=='paw' else icon(m,k,(0,0,0),.8);m.pop()
def sack(m,p,c='d9b98a',k=1,top=None):
 m.ball(c,(p[0],p[1],p[2]+.17*k),(.17*k,.15*k,.19*k),n=9,m=6);m.cyl(c,(p[0],p[1],p[2]+.36*k),.07*k,.08*k,.11*k,n=8);m.cyl(RED,(p[0],p[1],p[2]+.33*k),.075*k,.025*k,n=8)
 if top:[m.ball(top,(p[0]+cos(a)*.05*k,p[1]+sin(a)*.05*k,p[2]+.42*k),.05*k,n=6,m=4) for a in(0,2,4)]
def pan(m,p,k=1,c=COPPER,fill='e8a04a'):
 m.cyl(c,(p[0],p[1],p[2]+.17*k),.27*k,.34*k,.32*k,n=14);m.cyl(c,(p[0],p[1],p[2]+.34*k),.35*k,.04*k,n=14);m.cyl(fill,(p[0],p[1],p[2]+.345*k),.29*k,.04*k,n=14)
def logs(m,p,n=3,k=1):
 for i in range(n):m.cyl('9a6a40',(p[0]+(i%3-1)*.15*k,p[1],p[2]+.07*k+(i//3)*.13*k),.07*k,.5*k,rot=(pi/2,0,0),n=7);m.cyl('dcb27c',(p[0]+(i%3-1)*.15*k,p[1]-.255*k,p[2]+.07*k+(i//3)*.13*k),.055*k,.01,rot=(pi/2,0,0),n=7)
def table(m,p,w=1.2,d=.55,h=.62,c=PALE):
 for i in range(3):m.box(c,(p[0],p[1]-d/2+d/6+i*d/3,p[2]+h),(w,d/3-.02,.07),b=.015,jit=.08)
 for x in(-1,1):
  for y in(-1,1):m.box(OAK,(p[0]+x*(w/2-.08),p[1]+y*(d/2-.07),p[2]+h/2),(.08,.08,h),b=.01)
def hen(m,p,a=0,c='c9713d',k=1):
 m.push(p,(0,0,a),k);m.ball(c,(0,0,.2),(.13,.18,.14),n=9,m=6);m.ball(c,(0,.17,.29),(.05,.09,.1),rot=(.5,0,0),n=7);m.ball(c,(0,-.14,.35),(.075,.075,.085),n=8);m.cyl('f0a93c',(0,-.23,.34),.03,.07,0,rot=(pi/2,0,0),n=5);[m.ball(RED,(0,-.14+i*.04,.44),.028,n=5,m=3) for i in range(3)]
 for x in(-1,1):m.cyl('f0a93c',(x*.05,0,.05),.012,.12,n=4);m.ball(INK,(x*.055,-.19,.37),.014,n=5,m=3)
 m.pop()
def goat(m,p,a=0,c='f1e8d8',k=1):
 m.push(p,(0,0,a),k);m.ball(c,(0,0,.5),(.2,.36,.2),n=10,m=7);m.ball(c,(0,-.36,.7),(.1,.13,.16),rot=(-.4,0,0),n=9);m.ball(c,(0,-.5,.78),(.09,.15,.1),rot=(.3,0,0),n=9);m.ball('d9b7a0',(0,-.63,.75),(.055,.05,.05),n=7)
 for x in(-1,1):
  m.ball(c,(x*.13,-.42,.84),(.09,.035,.045),rot=(0,x*.4,0),n=7);m.cyl('b89c72',(x*.05,-.4,.93),.028,.18,.008,rot=(-.5,0,0),n=6);m.ball(INK,(x*.07,-.56,.83),.018,n=5,m=3)
  for y in(-.24,.22):m.cyl(c,(x*.11,y,.2),.045,.4,.035,n=7);m.cyl(INK,(x*.11,y,.03),.045,.06,n=7)
 m.cyl('fff6e2',(0,-.55,.63),.03,.12,.005,rot=(pi,0,0),n=5);m.pop()
S=model
@S('w_orders')
def _(m):
 for x in(-1.25,1.25):m.box(OAK,(x,.35,.95),(.14,.14,1.9),b=.02);m.ball(GOLD,(x,.35,1.95),.09)
 for i in range(6):m.box('b98652',(0,.33,.55+i*.21),(2.4,.07,.2),b=.01,jit=.08)
 m.push((0,.33,1.86));roof(m,2.5,.5,0,.34,'tile',RED,.1,over=.12);m.pop()
 for i in range(6):
  x=-.8+i%3*.8;z=1.42-i//3*.55;m.box('fff6df',(x,.27,z),(.48,.03,.44),rot=(0,R.uniform(-.07,.07),0),jit=.02);m.box(R.choice([SEA,GOLD,RED,MOSS]),(x,.25,z+.1),(.3,.02,.09));m.box('c9bda2',(x,.25,z-.06),(.32,.02,.03));m.ball(RED,(x,.24,z+.2),.03,n=6,m=4)
 for x,k,c in((-.75,.55,'d8a566'),(-.2,.42,'cf9a58'),(.7,.6,'d8a566')):m.box(c,(x,-.3,k/2),(k,k*.85,k),b=.02);m.box(RED,(x,-.3,k/2+.004),(k*.16,k*.87,k*1.01));m.box(RED,(x,-.3,k/2+.004),(k*1.01,k*.14,k*1.01));m.ball(RED,(x-.06,-.3,k+.04),(.08,.05,.05));m.ball(RED,(x+.06,-.3,k+.04),(.08,.05,.05))
@S('w_barn')
def _(m):
 footing(m,2.6,2.3,.2);m.push((0,0,0));walls(m,2.5,2.2,.2,1.35,'boards',NAVY);roof(m,2.5,2.2,1.5,1.25,'slate','5a6770',.2,shape='barn') if 0 else roof(m,2.5,2.2,1.5,1.2,'tile','c9573f',.24);m.pop()
 m.box(CREAM,(0,-1.13,.8),(1.3,.07,1.3),b=.02);m.box('b0522f',(0,-1.16,.78),(1.14,.06,1.14));m.box(CREAM,(0,-1.2,.78),(.09,.05,1.5),rot=(0,.78,0));m.box(CREAM,(0,-1.2,.78),(.09,.05,1.5),rot=(0,-.78,0))
 crate(m,(-1.12,-1.25,0),.42,'e08a3c');sack(m,(1.05,-1.3,0),k=1.15,top='e3c26a');sack(m,(1.3,-1.02,0),'c9a878',1)
 m.cyl(CREAM,(0,-1.13,2.05),.24,.06,rot=(pi/2,0,0),n=16);icon(m,'bone',(0,-1.18,2.05),.6)
@S('w_pot')
def _(m):
 slab(m);shed(m,rc='c9573f');[m.box(STONE,(cos(a)*.34-.15,sin(a)*.34-.1,.16),(.2,.2,.24),rot=(0,0,a),b=.03,jit=.1) for a in [i*.785 for i in range(8)]]
 [m.ball(c,(-.15+x,-.1+y,.17),(.1,.1,.13),n=6) for c,x,y in(('f07a2c',.08,.02),('ffc93f',-.06,-.05),('f07a2c',-.02,.09))];pan(m,(-.15,-.1,.27),1.05,IRON,'e8963c')
 sack(m,(.6,.15,0),top='e3c26a');sack(m,(.7,-.3,0),'c9a878',.85,'f08a3c');m.cyl('8a5636',(-.02,-.02,.8),.022,.6,rot=(.3,.4,0),n=6);crate(m,(-.72,-.5,0),.34,'f0852e')
@S('w_oven')
def _(m):
 slab(m);m.box('c2694a',(0,.12,.42),(1.45,1.15,.76),b=.05,jit=.06);[m.box('d58a66',(-.6+i%5*.3,-.47,.2+i//5*.2),(.26,.03,.15),jit=.13) for i in range(15)]
 m.ball('dcae86',(0,.14,.84),(.68,.55,.5),n=14,m=8);m.cyl('6b3b2c',(0,-.38,.93),.25,.12,rot=(pi/2,0,0),n=12);m.cyl('ffb03c',(0,-.43,.9),.18,.05,rot=(pi/2,0,0),n=10);m.box(STONE,(0,-.5,.72),(.8,.28,.08),b=.02)
 m.cyl('b05c42',(.3,.42,1.5),.13,.7,.11,n=8);m.cyl(STONE,(.3,.42,1.87),.17,.08,n=8);[bone(m,(x,-.55,.8),.5,(0,0,a)) for x,a in((-.24,.3),(0,-.3),(.24,.5))];logs(m,(-.72,-.6,0),5,.75);m.box(PALE,(.75,-.55,.55),(.05,.05,1.1),rot=(.15,.1,0));m.box(PALE,(.8,-.62,1.12),(.26,.05,.34),b=.02)
@S('w_toys')
def _(m):
 slab(m);shed(m,rc=NAVY,c='c98a4c');table(m,(0,-.08,0),1.45)
 for x,c in((-.5,RED),(-.24,GOLD),(.02,SEA)):m.ball(c,(x,-.12,.78),.12,n=10,m=7)
 m.rope('f2e3c4',(.2,-.2,.72),(.62,.05,.74),.0,.035);bone(m,(.42,-.25,.72),.7,(0,0,.4));[m.box(c,(-.55+i*.36,.58,.95),(.16,.05,.26),b=.02) for i,c in enumerate(['e8505b','f5c242','7ec0c4','b583c9'])]
 crate(m,(.72,-.62,0),.38,'e8505b')
@S('w_soap')
def _(m):
 slab(m);shed(m,rc='6f9a8d',c='a9c9c4');pan(m,(-.3,-.12,.12),1.25,COPPER,'f3f6ee');[m.ball('ffffff',(-.3+cos(a)*.2,-.12+sin(a)*.2,.6),.09,n=7) for a in(0,1.3,2.6,3.9,5.2)];[m.box(STONE,(-.3+cos(a)*.36,-.12+sin(a)*.36,.08),(.2,.18,.16),b=.03) for a in [i*.9 for i in range(7)]]
 table(m,(.5,-.05,0),.65,.6,.5);[m.box(c,(.36+i*.17,-.05,.6),(.13,.22,.1),b=.02) for i,c in enumerate(['cfe3b5','f3dbe6','c9b7e8'])]
 [m.cyl('b583c9',(-.6+i*.24,.52,.88),.045,.3,.02,n=6) for i in range(5)];m.rope(OAK,(-.8,.52,1.05),(.8,.52,1.05),.03,.015)
@S('w_loom')
def _(m):
 slab(m);shed(m,rc='8b6bb0',c='caa06c')
 for x in(-.5,.5):m.box(OAK,(x,-.05,.55),(.1,.5,1.02),b=.02)
 m.cyl(OAK,(0,-.05,1.02),.06,1.1,rot=(0,pi/2,0),n=8);m.cyl(OAK,(0,-.25,.3),.06,1.1,rot=(0,pi/2,0),n=8)
 for i in range(8):m.box(['e8505b','fbeed2','3d8c93','fbeed2'][i//1%4],(0,-.3+i*.027,.36+i*.085),(.86,.03,.09),rot=(-.3,0,0),jit=.02)
 for x,c in((.72,'e8505b'),(.8,'f5c242'),(-.75,'7ec0c4')):m.ball(c,(x,-.55,.13),.14,n=9,m=6,rough=.05)
 m.cyl(PALE,(-.75,-.3,.1),.2,.2,.24,n=10)
@S('w_tea')
def _(m):
 slab(m);shed(m,rc=MOSS,c='b9844f',kind='sod');table(m,(0,0,0),1.3,.5);m.ball('5a8fa8',(-.35,-.02,.82),(.16,.16,.14),n=11,m=7);m.cyl('5a8fa8',(-.17,-.02,.84),.03,.18,.02,rot=(0,1,0),n=6);m.ball('5a8fa8',(-.35,-.02,.97),.04)
 [(m.cyl('fbeed2',(x,-.1,.72),.055,.1,.07,n=9),m.cyl('b5713a',(x,-.1,.765),.055,.015,n=9)) for x in(.05,.28,.5)]
 for i in range(6):
  c=['f5e27a','b583c9','7ea85a'][i%3];m.cyl('7ea85a',(-.65+i*.26,.45,.92),.02,.24,n=4);[m.ball(c,(-.65+i*.26+R.uniform(-.06,.06),.42,.74+R.uniform(-.05,.06)),.045,n=5,m=3) for _ in range(5)]
 pot(m,(.78,-.62,0));pot(m,(-.8,-.6,0))
@S('w_bench')
def _(m):
 slab(m);shed(m,rc='7d5a3c',c='a8733f');table(m,(-.1,-.1,0),1.4,.6,.6,'b98652');m.box(PALE,(-.25,-.12,.7),(.8,.26,.05),b=.01);m.box('b9c2c6',(.15,-.2,.78),(.42,.02,.14),rot=(0,0,.2));m.box(RED,(.4,-.15,.8),(.13,.05,.12),b=.02)
 m.box(OAK,(-.6,-.2,.75),(.05,.3,.05),b=.01);m.box(IRON,(-.6,-.33,.77),(.16,.08,.08),b=.01);logs(m,(.75,-.35,0),6,.9);[m.box('e9cf9c',(R.uniform(-.6,.4),R.uniform(-.75,-.45),.08),(.09,.05,.02),rot=(0,0,R.uniform(0,3))) for _ in range(9)]
 [m.box(IRON,(-.5+i*.3,.5,.9),(.05,.03,.34)) for i in range(4)]
@S('w_aid')
def _(m):
 slab(m);shed(m,rc='5f9fb0',c='f2ead8');table(m,(0,0,0),1.35,.55,.6,CREAM);m.box('f6f3ea',(-.35,-.05,.78),(.46,.3,.28),b=.04);m.box(RED,(-.35,-.215,.79),(.2,.02,.065));m.box(RED,(-.35,-.215,.79),(.065,.02,.2))
 for x in(.1,.28,.46):m.cyl('f3f6f2',(x,-.05,.72),.075,.12,n=12);m.cyl('d8e4e2',(x,-.05,.785),.04,.01,n=10)
 [m.cyl(c,(-.5+i*.25,.42,.92),.06,.2,n=8) for i,c in enumerate(['8fc7d0','f3b0a8','cfe3a5','f5d98a','c4b1e0'])];m.box(OAK,(0,.45,.8),(1.5,.14,.04))
@S('w_sew')
def _(m):
 slab(m);shed(m,rc='d0708a',c='e2c79c');table(m,(-.1,-.05,0),1.2,.5);m.box(INK,(-.3,-.05,.72),(.42,.17,.06),b=.02);m.box(INK,(-.44,-.05,.86),(.08,.12,.26),b=.02);m.box(INK,(-.27,-.05,.97),(.42,.12,.1),b=.03);m.cyl(GOLD,(-.5,-.05,.95),.08,.03,rot=(0,pi/2,0),n=10);m.box('7ec0c4',(.22,-.08,.7),(.5,.36,.03),rot=(0,0,.15),b=.01)
 m.cyl(OAK,(.72,-.45,.4),.03,.8,n=6);m.ball('f0e0c4',(.72,-.45,.86),(.17,.12,.24),n=10,m=7);m.box(RED,(.72,-.56,.9),(.14,.03,.06),b=.01)
 [m.cyl(c,(-.6+i*.22,.42,.9),.06,.13,n=8) for i,c in enumerate(['e8505b','f5c242','3d8c93','b583c9','7c9c3e','fbeed2'])];m.box(OAK,(0,.44,.81),(1.5,.14,.04))
@S('w_press')
def _(m):
 slab(m);shed(m,rc='c46a96',c='a9743f');barrel(m,(.05,-.05,.1),1.6);m.cyl(IRON,(.05,-.05,1.12),.04,.5,n=8);m.box(OAK,(.05,-.05,1.3),(.7,.08,.08),b=.02);m.cyl(OAK,(.05,-.05,.98),.3,.08,n=12)
 for x,c in((-.6,'f0803c'),(-.42,'8a5bb5'),(-.52,'e8505b')):m.cyl(c,(x,-.5+(x+.5),.14),.07,.26,n=9);m.cyl('fbeed2',(x,-.5+(x+.5),.3),.035,.08,n=7)
 crate(m,(.7,-.5,0),.42,'6d7fd0')
@S('w_print')
def _(m):
 slab(m);shed(m,rc='e0a03c',c='8fb0b5');m.box(OAK,(0,0,.3),(1.0,.6,.55),b=.03);m.box(IRON,(0,0,.62),(.95,.55,.08),b=.02)
 for x in(-.42,.42):m.box(IRON,(x,0,.92),(.09,.14,.6),b=.02)
 m.box(IRON,(0,0,1.18),(.95,.16,.1),b=.02);m.cyl(GOLD,(0,0,.98),.05,.32,n=8);m.box('6b7a80',(0,0,.82),(.6,.45,.07),b=.02);m.box('fff6df',(0,-.26,.68),(.5,.3,.015));icon(m,'paw',(0,-.42,.7),.4)
 [m.box('fff6df',(-.5+i*.33,.45,.85),(.26,.02,.34),rot=(0,R.uniform(-.1,.1),0)) for i in range(4)];[m.box('fff6df',(.76,-.5,.05+i*.035),(.32,.4,.03),rot=(0,0,R.uniform(-.1,.1))) for i in range(6)]
@S('w_clayshop')
def _(m):
 slab(m);shed(m,rc='a65f45',c='c7a27c');m.cyl(OAK,(-.2,-.15,.2),.36,.12,n=14);m.cyl(STONE,(-.2,-.15,.42),.08,.4,n=8);m.cyl(PALE,(-.2,-.15,.6),.3,.06,n=14);m.cyl('b5654a',(-.2,-.15,.74),.13,.22,.19,n=12);m.cyl('7a3f2e',(-.2,-.15,.855),.15,.01,n=12)
 m.box(OAK,(.1,.46,.78),(1.4,.16,.04));[(m.cyl(c,(-.4+i*.27,.44,.9),.07,.17,.1,n=10)) for i,c in enumerate(['3d8c93','e8b04a','c7654d','7c9c3e','fbeed2'])];m.ball('b5654a',(.65,-.45,.16),(.26,.22,.17),n=9,m=6,rough=.08);barrel(m,(.72,.05,0),.8)
@S('w_net')
def _(m):
 for x in(-.8,.8):m.box(OAK,(x,.4,.6),(.1,.1,1.2),b=.02)
 m.box(OAK,(0,.4,1.18),(1.8,.09,.09),b=.02)
 for i in range(9):m.rope('e9dcc0',(-.72+i*.18,.4,1.15),(-.6+i*.15,.1,.25),.05,.014)
 for j in range(5):m.rope('e9dcc0',(-.72,.4-j*.06,1.05-j*.19),(.72,.4-j*.06,1.05-j*.19),.09,.012)
 for i in range(5):m.ball(['e8505b','f5c242'][i%2],(-.64+i*.32,.36,1.12),.07,n=8)
 crate(m,(-.45,-.45,0),.55,'9fc3cf');barrel(m,(.45,-.4,0),1);[fish(m,(.1+i*.12,-.62,.06),.5,i*.6) for i in range(2)]
def fish(m,p,k=1,a=0,c='8fb9c9'):
 m.push(p,(0,0,a),k);m.ball(c,(0,0,.08),(.24,.09,.11),n=10,m=6);m.ball('e8f1ee',(0,0,.05),(.2,.085,.08),n=10,m=6);m.add([(.2,0,.08),(.38,0,.2),(.34,0,.08),(.38,0,-.03)],[(0,1,2),(0,2,3),(2,1,0),(3,2,0)],c,(0,0,0),convex=False);m.ball(INK,(-.16,-.07,.11),.02,n=5,m=3);m.add([(-.05,0,.17),(.1,0,.24),(.1,0,.15)],[(0,1,2),(2,1,0)],c,(0,0,0),convex=False);m.pop()
@S('w_drift')
def _(m):
 shed(m,1.7,1,1.0,c='9a7a5a',rc='7c9c3e',kind='sod')
 for j in range(4):
  for i in range(6-j%2):m.cyl(R.choice(['b39b7c','a08a6e','c4ad8c']),(-.62+i*.25+j%2*.12,.12,.12+j*.2),.1,.95,rot=(pi/2,0,0),n=7,jit=.12)
 m.cyl('b39b7c',(-.3,-.75,.09),.08,1.1,rot=(0,pi/2,.3),n=7);m.cyl('a08a6e',(.4,-.68,.07),.06,.7,rot=(0,pi/2,-.5),n=6)
@S('w_box')
def _(m):
 m.box(SEA,(-.1,0,.42),(1.3,.62,.72),b=.05);m.box(CREAM,(-.1,0,.8),(1.42,.74,.1),b=.03);m.box(INK,(-.1,-.32,.66),(.55,.03,.08));icon(m,'heart',(-.1,-.34,.38),.8);[m.box(CREAM,(-.1+x,-.3,.42),(.07,.06,.74),b=.01) for x in(-.62,.62)]
 m.ball(WOOL,(.72,-.2,.14),.16,n=9,rough=.06);m.ball('e8505b',(.68,.12,.13),.14,n=9,rough=.06);m.box('7ec0c4',(-.2,0,.9),(.6,.4,.1),b=.04);m.box('f5c242',(-.15,0,.98),(.5,.36,.08),b=.03)
@S('w_hens')
def _(m):
 for x in(-.5,.5):
  for y in(.1,.75):m.box(OAK,(x-.6,y,.22),(.08,.08,.45))
 m.push((-.6,.42,.42));m.box('d98f3e',(0,0,.3),(1.2,.8,.6),b=.03);[m.box('c67f34',(-.5+i*.2,-.405,.3),(.02,.01,.58)) for i in range(6)];roof(m,1.2,.8,.58,.5,'tile',NAVY,.12,over=.12);m.box(INK,(-.2,-.41,.24),(.28,.02,.36));m.box(CREAM,(.3,-.41,.32),(.26,.03,.22),b=.01);m.box(HAY,(.3,-.43,.26),(.24,.05,.1));m.pop()
 m.box(PALE,(-.8,-.25,.24),(.26,.75,.04),rot=(-.55,0,0));picket(m,(-1.35,-.85),(1.35,-.85));[m.blade(HAY,(R.uniform(-1,1.2),R.uniform(-.7,0),0),.1,.02,.1,R.uniform(0,6)) for _ in range(30)]
 hen(m,(.45,-.3,0),.5);hen(m,(.95,.1,0),-1.2,'f3ead8');hen(m,(.1,-.5,0),2.4,'8a4a2c');m.cyl(STONE,(1,.6,.06),.2,.12,n=10);m.cyl('7fd0dc',(1,.6,.115),.16,.02,n=10)
@S('w_hive')
def _(m):
 for x,c in((-.5,'f5c242'),(.42,'fbeed2')):
  [m.box(OAK,(x+i*.22,j*.2,.12),(.06,.06,.24)) for i in(-1,1) for j in(-1,1)]
  for k in range(3):m.box(c if k!=1 else CREAM,(x,0,.34+k*.24),(.58,.5,.22),b=.02)
  m.box('6f8f98',(x,0,1.02),(.68,.6,.08),b=.02);m.box(INK,(x,-.255,.29),(.24,.02,.04))
 [flower(m,(R.uniform(-.95,.95),-.4+R.uniform(-.08,.08),0),k=1.2) for _ in range(9)];[m.ball('f0b23c',(R.uniform(-.8,.8),-.42,R.uniform(.5,1.3)),(.035,.045,.03),n=6,m=4) for _ in range(7)]
@S('w_goat')
def _(m):
 for y in(-1.35,):rail(m,(-1.4,y),(1.4,y))
 m.push((-.5,.75,0));shed(m,1.7,1.1,1.1,c='b5522f',rc='6b8f45',kind='sod');m.pop();[m.blade(HAY,(R.uniform(-1.2,.2),R.uniform(.4,1.1),0),.14,.025,.14,R.uniform(0,6)) for _ in range(40)]
 goat(m,(.35,-.4,0),.6);goat(m,(-.75,-.35,0),-.7,'b98d63',.8);m.box(OAK,(.95,.5,.2),(.9,.35,.28),b=.03);[m.blade(HAY,(.95+R.uniform(-.4,.4),.5+R.uniform(-.1,.1),.3),.14,.03,.1,R.uniform(0,6)) for _ in range(22)]
@S('w_clay')
def _(m):
 [m.ball(R.choice(['a9684c','b5785a','9c5c42']),(cos(a)*.5,sin(a)*.42+.1,.12),(.42,.36,.3),n=9,m=6,rough=.1) for a in [i*1.05 for i in range(6)]];m.ball('b5785a',(0,.2,.32),(.42,.36,.26),n=9,rough=.1);m.box(OAK,(.35,-.35,.55),(.05,.05,.95),rot=(.35,.25,0));m.box(IRON,(.24,-.52,.13),(.24,.06,.3),rot=(.35,.25,0),b=.02);barrel(m,(-.7,-.55,0),.85)
@S('van')
def _(m):
 m.box('2f7f86',(-.15,0,.62),(1.5,1.02,.5),b=.08);m.box(CREAM,(-.35,0,1.05),(1.1,1.0,.55),b=.09);m.box('2f7f86',(.88,0,.55),(.7,1.0,.42),b=.12);m.box('9fd6e0',(.42,0,1.05),(.5,.9,.42),b=.08);m.box(CREAM,(.42,0,1.3),(.56,.98,.09),b=.03);m.box(GOLD,(0,-.515,.62),(1.9,.02,.07))
 for x in(-.62,.82):
  for y in(-.5,.5):m.cyl(INK,(x,y,.26),.26,.16,rot=(pi/2,0,0),n=14);m.cyl('d9d2c0',(x,y*1.1,.26),.13,.08,rot=(pi/2,0,0),n=10)
 for y in(-.32,.32):m.cyl('ffe9a0',(1.24,y,.58),.09,.04,rot=(0,pi/2,0),n=9)
 m.cyl('fff3d9',(-.45,-.51,1.05),.24,.04,rot=(pi/2,0,0),n=16);icon(m,'paw',(-.45,-.545,1.05),.7);m.box(OAK,(-.35,0,1.38),(1,.8,.06),b=.02);m.box('d8a566',(-.55,-.1,1.52),(.36,.34,.26),b=.02);m.box('cf9a58',(-.12,.1,1.49),(.3,.3,.2),b=.02)
# ---------------------------------------------------------------- crops: one bed holds nine plants
@S('soil')
def _(m):
 m.box('7a5236',(0,0,.05),(1.94,1.94,.12),b=.04)
 for i in range(3):m.ball(SOIL,(0,-.6+i*.6,.09),(.92,.24,.09),n=14,m=5,rough=.05,jit=.1)
 for s_ in(-1,1):m.box('a87447',(s_*.96,0,.08),(.07,1.98,.17),b=.02);m.box('a87447',(0,s_*.96,.08),(1.98,.07,.17),b=.02)
def leaves(m,p,h,n=6,c='5f9440',w=.05,lean=.6):
 for i in range(n):m.blade(c,p,h*R.uniform(.8,1.1),w,h*lean*R.uniform(.6,1.1),i*6.28/n+R.uniform(-.3,.3))
def plant(m,kind,p,g):
 x,y,z=p;k=[0,.38,.72,1][g]
 if g==1 and kind not in('oats','flax'):
  leaves(m,p,.13,3,'7fb84e',.03);return
 if kind=='carrot':
  leaves(m,(x,y,z+(.05 if g==3 else 0)),.36*k,8,'4f9a3c',.03,.5)
  if g==3:m.cyl('f07f2a',(x,y,z+.03),.085,.12,.06,n=9)
 elif kind=='potato':
  bush(m,p,.75*k,'5a9a4a',n=5)
  if g==3:m.ball('d9804a',(x+.14,y-.13,z+.05),(.1,.07,.06),n=8);m.ball('c96f3f',(x-.12,y-.15,z+.04),(.08,.06,.05),n=8)
 elif kind in('oats','flax'):
  c=['','8cc256','a9c455' if kind=='oats' else '7fae5a','e8bd4e' if kind=='oats' else '8fae6a'][g]
  for i in range(9):
   a=R.uniform(0,6.28);r=R.uniform(0,.17);q=(x+cos(a)*r,y+sin(a)*r,z);h=.62*k*R.uniform(.85,1.1);m.blade(c,q,h,.016,.08,a)
   if g==3:m.ball('f2cb5c' if kind=='oats' else '6d8fe0',(q[0]+cos(a)*.08,q[1]+sin(a)*.08,h+z),(.026,.026,.065) if kind=='oats' else .038,n=5,m=3)
 elif kind=='peas':
  m.box(PALE,(x,y,z+.3*k),(.03,.03,.6*k));[m.ball('5c9e44',(x+cos(i*2.1)*.08,y+sin(i*2.1)*.08,z+(.1+i*.08)*k),(.09,.09,.05),n=6,m=4) for i in range(6)]
  if g==3:[m.ball('9ed45a',(x+cos(i*2.4)*.13,y-.08+sin(i*2.4)*.06,z+.16+i*.1),(.03,.03,.09),n=6) for i in range(4)]
 elif kind in('catnip','kale'):
  if kind=='kale':leaves(m,p,.42*k,9,'3f7f55',.085,.7);leaves(m,p,.34*k,6,'5a9e68',.07,.35)
  else:
   [m.ball('6fae6a',(x+cos(i*2.4)*.1,y+sin(i*2.4)*.1,z+(.08+i*.045)*k),(.08,.08,.045),n=6,m=4) for i in range(7)]
   if g==3:[m.cyl('c9a4e8',(x+cos(i*2)*.08,y+sin(i*2)*.08,z+.46),.03,.16,.01,n=5) for i in range(4)]
 elif kind=='chamomile':
  leaves(m,p,.22*k,7,'6fa548',.022,.6)
  if g>1:
   for i in range(5 if g==3 else 2):
    a=i*2.4;q=(x+cos(a)*.13,y+sin(a)*.13);h=.3*k;m.cyl(LEAF,(q[0],q[1],z+h/2),.01,h,n=3);[m.ball('fffaf0',(q[0]+cos(j*1.257)*.045,q[1]+sin(j*1.257)*.045,z+h),(.035,.035,.014),n=5,m=2) for j in range(5)];m.ball('f7c33c',(q[0],q[1],z+h+.012),.028,n=6,m=3)
 elif kind=='pumpkin':
  [m.ball('4f8f3f',(x+cos(i*1.3)*.17,y+sin(i*1.3)*.17,z+.1*k),(.12*k,.12*k,.035),n=7,m=4) for i in range(5)]
  if g==3:gourd(m,(x,y-.02,z),.95)
  elif g==2:gourd(m,(x,y,z),.45,'9fb545')
 elif kind in('blueberry','rosehip','seaberry','cloudberry'):
  c,b_=dict(blueberry=('4c8a48','4f63c4'),rosehip=('5b8f42','e0483c'),seaberry=('8aa77a','f59a2c'),cloudberry=('6f9a45','f7a63f'))[kind];low=.6 if kind=='cloudberry' else 1
  bush(m,p,.95*k*low,c,n=6)
  if g==3:[m.ball(b_,(x+cos(a)*.27*low,y+sin(a)*.27*low-.03,z+h*low),.052,n=6,m=4) for a,h in [(R.uniform(0,6.28),R.uniform(.12,.4)) for _ in range(11)]]
 elif kind=='lavender':
  leaves(m,p,.26*k,8,'7f9f6a',.018,.5)
  if g>1:[(m.cyl('7f9f6a',(x+cos(a)*.1,y+sin(a)*.1,z+.18*k),.009,.36*k,n=3),m.cyl('9a72d0' if g==3 else 'a9a5c0',(x+cos(a)*.1,y+sin(a)*.1,z+.44*k),.032,.2*k,.012,n=6)) for a in [i*.9 for i in range(7)]]
 elif kind=='sunflower':
  m.cyl('5b8f3c',(x,y,z+.36*k),.022,.72*k,n=5);[m.ball('5b9a3e',(x+s_*.1,y,z+.3*k),(.1,.05,.025),rot=(0,s_*.4,0),n=6,m=4) for s_ in(-1,1)]
  if g==3:
   m.push((x,y-.03,z+.74),(-.9,0,0));[m.ball('fbc531',(cos(i*.52)*.15,sin(i*.52)*.15,0),(.065,.065,.02),n=5,m=3) for i in range(12)];m.cyl('7a4a28',(0,0,.01),.1,.04,n=12);m.pop()
  elif g==2:m.ball('9fbf4a',(x,y,z+.56),.07,n=6)
def gourd(m,p,k=1,c='f08a2c'):
 for i in range(8):m.ball(c,(p[0]+cos(i*.785)*.11*k,p[1]+sin(i*.785)*.11*k,p[2]+.14*k),(.1*k,.1*k,.145*k),n=8,m=6)
 m.cyl('5b8f3c',(p[0],p[1],p[2]+.31*k),.028*k,.1*k,.018*k,rot=(.2,.2,0),n=6)
CROPS=['carrot','oats','peas','catnip','potato','chamomile','pumpkin','blueberry','lavender','flax','rosehip','kale','cloudberry','sunflower','seaberry']
for _k in CROPS:
 for _g in(1,2,3):
  def _(m,k=_k,g=_g):
   big=k in('pumpkin','blueberry','rosehip','seaberry','kale','potato','cloudberry')
   for j in range(3):
    for i in range(2 if big else 3):plant(m,k,((-.45+i*.9 if big else -.62+i*.62)+R.uniform(-.04,.04)+(.12 if big and j%2 else 0),.6-j*.6+R.uniform(-.03,.03),.14),g)
  S(f'c_{_k}_{_g}',ground=False,dark=.55)(_)
# ---------------------------------------------------------------- goods and buttons, about one metre tall, seen from the front
def g(name):return S('g_'+name,ground=False,dark=.6)
def u(name):return S('u_'+name,ground=False,dark=.68)
def jar(m,c,lid=GOLD,tag='fff6df',p=(0,0,0),k=1):
 m.push(p,k=k);m.cyl(c,(0,0,.3),.27,.56,n=16);m.cyl(c,(0,0,.6),.27,.06,.21,n=16);m.cyl(lid,(0,0,.69),.24,.13,n=16);m.box(tag,(0,-.262,.31),(.3,.03,.26),b=.02);m.pop()
def bagof(m,c,k_='paw',top=RED):
 m.box(c,(0,0,.4),(.56,.34,.76),b=.08);m.box(top,(0,0,.8),(.52,.26,.1),b=.03);m.cyl('fff6df',(0,-.18,.42),.18,.03,rot=(pi/2,0,0),n=16);mark(m,k_,(0,-.2,.42),.6)
def dish(m,c,fill,bits=None,r=.42):
 m.cyl(c,(0,0,.13),r*.78,.26,r,n=18);m.cyl(c,(0,0,.27),r*1.04,.05,n=18);m.cyl(fill,(0,0,.28),r*.88,.06,n=18)
 if bits:[m.ball(R.choice(bits),(cos(i*2.4)*r*.16*i**.5,sin(i*2.4)*r*.16*i**.5,.33),.075,n=7,m=5) for i in range(14)]
def cloth(m,c,c2,n=4):
 for i in range(n):m.box(c if i%2==0 else c2,(0,0,.08+i*.13),(.8-.03*i,.58-.02*i,.14),b=.06)
def ring(m,c,p,r,t,rot=(0,0,0),n=20):
 k=12 if m.fine and t>.02 else 8;n=max(n,28) if m.fine and r>.15 else n;v=[((r+t*cos(j*2*pi/k))*cos(i*2*pi/n),(r+t*cos(j*2*pi/k))*sin(i*2*pi/n),t*sin(j*2*pi/k)) for i in range(n) for j in range(k)]
 m.add(v,[(i*k+j,((i+1)%n)*k+j,((i+1)%n)*k+(j+1)%k,i*k+(j+1)%k) for i in range(n) for j in range(k)],c,p,rot,True,convex=False)
def mark(m,kind,p,k=1,c=None):
 """A plain raised shape on a front, without the enamel plate."""
 x,y,z=p;k*=.2
 if kind=='paw':
  c=c or 'fff6df';m.ball(c,(x,y,z-.18*k),(.5*k,.14*k,.4*k),n=14,m=8)
  for dx,dz,q in((-.62,.22,.2),(-.24,.6,.22),(.24,.6,.22),(.62,.22,.2)):m.ball(c,(x+dx*k,y,z+dz*k),(q*k,.12*k,q*1.25*k),n=10,m=6)
 elif kind=='heart':
  q=[(16*sin(t)**3/16,(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t))/16) for t in [i*2*pi/28 for i in range(28)]]
  c=c or 'ea4654';m.push((x,y,z),k=k);m.prism(c,q,-.14,.2);m.prism(c,[(a*.84,b_*.84+.01) for a,b_ in q],-.24,-.13);m.pop()
 elif kind=='bone':bone(m,(x,y,z),k*4.2,(pi/2,0,0))
 elif kind=='fish':m.push((x,y,z-.3*k),k=k*3.2);fish(m,(0,0,0),1,0,c or 'fff6df');m.pop()
RAW=dict(carrot=lambda m:[(m.push((i*.2-.2,0,.05+abs(i-1)*-.02),(0,.25*(i-1),0)),m.cyl('f07f2a',(0,0,.34),.04,.6,.13,n=10),m.ball('f07f2a',(0,0,.64),(.13,.13,.05),n=10),leaves(m,(0,0,.66),.34,7,'4f9a3c',.035,.4),m.pop()) for i in range(3)],
 oats=lambda m:[m.blade('e8bd4e',(R.uniform(-.08,.08),0,.05),R.uniform(.7,.9),.025,.22,R.uniform(0,6.3)) for _ in range(14)]+[m.ball('f2cb5c',(cos(i)*.22*(i%3)/2,sin(i)*.1,.72+i%4*.07),(.045,.045,.1),n=6) for i in range(12)]+[m.cyl(RED,(0,0,.35),.1,.09,n=10)],
 peas=lambda m:[(m.push((0,0,.2+i*.24),(0,.35-i*.3,0)),m.ball('6fb23f',(0,0,0),(.44,.09,.13),n=12,m=6),[m.ball('a5e060',(-.24+j*.16,-.06,.03),.095,n=9,m=6) for j in range(4)],m.pop()) for i in range(2)],
 catnip=lambda m:[plant(m,'catnip',(x,0,0),3) for x in(-.18,.05,.24)]+[m.cyl(GOLD,(.02,0,.1),.16,.07,n=10)],
 potato=lambda m:[m.ball(c,p,(.27,.19,.18),rot=(0,a,0),n=12,m=8,rough=.04) for c,p,a in(('d9804a',(-.2,0,.2),.3),('c96f3f',(.22,-.05,.18),-.3),('e08d55',(.02,.05,.46),.1))],
 chamomile=lambda m:[(m.cyl(LEAF,(x*.6,0,h/2),.02,h,n=5),[m.ball('fffaf0',(x+cos(j*.785)*.14,-.02,h+sin(j*.785)*.14),(.08,.03,.08),n=7,m=4) for j in range(8)],m.ball('f7c33c',(x,-.05,h),(.09,.05,.09),n=9)) for x,h in((-.25,.5),(.22,.62),(0,.86))],
 pumpkin=lambda m:gourd(m,(0,0,0),2.3),blueberry=lambda m:[m.ball('4f63c4',(cos(i*2.4)*.13*i**.5,sin(i*2.4)*.09*i**.5,.16+(7-i)*.055),.17,n=11,m=8) for i in range(8)]+[m.ball('5c9e44',(-.12,-.05,.68),(.2,.05,.09),rot=(0,.5,0),n=8)],
 lavender=lambda m:[(m.cyl('7f9f6a',(x*.5,0,.25),.018,.5,rot=(0,x*.7,0),n=4),[m.ball('9a72d0' if j%2 else 'b28ee4',(x*(.8+j*.12),-.01*j,.5+j*.075),(.07,.06,.055),n=7,m=4) for j in range(6)]) for x in(-.3,-.12,.06,.25)]+[m.cyl('fff3d9',(0,0,.28),.1,.08,n=10)],
 flax=lambda m:[(m.blade('8fae6a',(x*.4,0,0),.7,.02,abs(x)*.5,0 if x>0 else pi),[m.ball('6d8fe0',(x*.9+cos(j*1.257)*.075,-.02,.76+abs(x)*-.2+sin(j*1.257)*.075),(.055,.02,.055),n=6,m=4) for j in range(5)],m.ball('fff3c0',(x*.9,-.04,.76+abs(x)*-.2),.03,n=6)) for x in(-.4,-.15,.1,.36)],
 rosehip=lambda m:[(m.ball('e0483c',p,(.15,.15,.19),n=11,m=8),m.cyl('6b4a2c',(p[0],p[1],p[2]+.2),.03,.07,.01,n=5)) for p in((-.2,0,.2),(.2,-.03,.24),(0,.02,.52))]+[m.ball('5b8f42',(.2,0,.6),(.2,.05,.09),rot=(0,-.4,0),n=8)],
 kale=lambda m:[leaves(m,(0,0,.05),.8,10,'3f7f55',.15,.5),leaves(m,(0,-.05,.05),.6,8,'6fb27c',.13,.35),m.cyl('dfe9c0',(0,0,.08),.09,.2,n=8)],
 cloudberry=lambda m:[[m.ball(R.choice(['f7a63f','f9b85a']),(x+cos(a)*r,-.02+sin(a)*r*.7,z+h),.085,n=8,m=6) for a,r,h in((0,.12,0),(1.26,.12,0),(2.5,.12,0),(3.8,.12,0),(5,.12,0),(.6,.08,.12),(2.7,.08,.12),(4.8,.08,.12),(0,0,.2))] for x,z in((-.24,.14),(.24,.16),(0,.46))]+[m.ball('6f9a45',(.02,0,.78),(.22,.12,.05),n=8)],
 sunflower=lambda m:[[m.ball('fbc531',(cos(i*.449)*.34,0,.5+sin(i*.449)*.34),(.15,.04,.09),rot=(0,-i*.449,0),n=8,m=4) for i in range(14)],m.cyl('7a4a28',(0,-.03,.5),.24,.09,rot=(pi/2,0,0),n=18),[m.ball('5a3218',(cos(i*2.4)*.05*i**.5,-.09,.5+sin(i*2.4)*.05*i**.5),.022,n=5,m=3) for i in range(16)]],
 seaberry=lambda m:[m.cyl('8a6a48',(0,0,.42),.03,.84,rot=(0,.25,0),n=6),[m.ball('f59a2c',(-.12+i*.022+(-1)**i*.12,-.06,.16+i*.055),.085,n=8,m=6) for i in range(12)],[m.ball('8aa77a',(-.1+i*.05+(-1)**i*.24,0,.25+i*.12),(.16,.03,.045),rot=(0,(-1)**i*-.6,0),n=7) for i in range(6)]],
 fish=lambda m:(m.push((0,0,.3),(0,0,0)),fish(m,(0,0,0),1.7),fish(m,(.05,.1,.3),1.4,0,'a7c4b5'),m.pop()),wood=lambda m:logs(m,(0,0,.05),5,1.7),
 wool=lambda m:[m.ball(WOOL,(cos(i*1.05)*.22,sin(i*1.05)*.16,.3+(i%2)*.1),.22,n=9,m=7,rough=.06) for i in range(6)]+[m.ball('fffaf0',(0,-.03,.5),.26,n=10,rough=.05)],
 egg=lambda m:[m.ball(c,p,(.18,.17,.24),n=12,m=9) for c,p in(('f6e3c6',(-.2,0,.24)),('e9c39a',(.2,-.03,.24)),('fff3df',(0,.05,.5)))],honey=lambda m:(jar(m,'f0a21e',CREAM),mark(m,'heart',(0,-.29,.31),.5)),
 milk=lambda m:(m.cyl('fdfbf2',(0,0,.32),.23,.62,n=14),m.cyl('fdfbf2',(0,0,.68),.23,.14,.12,n=14),m.cyl('fdfbf2',(0,0,.8),.12,.14,n=12),m.cyl(SEA,(0,0,.9),.14,.08,n=12),m.box('9fd0d8',(0,-.225,.35),(.28,.03,.22),b=.02)),clay=lambda m:(m.box('b5785a',(0,0,.22),(.72,.46,.4),b=.09),m.box('a9684c',(.02,0,.52),(.5,.36,.26),b=.08)))
MADE=dict(
 mash=lambda m:dish(m,SEA,'f08c36',['f5a552','ea7e2a']),kibble=lambda m:(bagof(m,'e8b04a','bone'),[m.ball('a5673a',(-.3+i*.12,-.28,.05),.06,n=6,m=4) for i in range(6)]),catfood=lambda m:dish(m,'b583c9','d98a6a',['c46f52','e8a688','7fb84e']),stew=lambda m:dish(m,RED,'c98445',['f08a3c','e8d9a0','7fb84e','b86b3c']),pumpkinpot=lambda m:(gourd(m,(0,0,0),1.9),m.cyl('f7b552',(0,0,.5),.27,.04,n=14),[m.ball('e8d9a0',(cos(i)*.14,sin(i)*.12,.53),.05,n=6) for i in range(6)]),
 biscuit=lambda m:[bone(m,p,1.35,(pi/2,a,0)) for p,a in(((-.05,.1,.62),.3),((.05,0,.4),-.25),((0,-.1,.18),.1))],fishbite=lambda m:[(m.push(p,(0,a,0)),fish(m,(0,0,0),1.05,0,c),m.pop()) for p,a,c in(((-.05,.12,.56),.2,'d99a55'),((.05,0,.33),-.2,'e8ac66'),((0,-.12,.1),0,'d08d48'))],
 cookie=lambda m:[(m.cyl('e09a45',p,.24,.12,rot=(pi/2-.35,0,0),n=16),mark(m,'paw',(p[0],p[1]-.09,p[2]+.02),.7)) for p in((-.22,.05,.24),(.24,0,.24),(0,-.06,.56))],muffin=lambda m:(m.cyl('7ea0d8',(0,0,.22),.22,.42,.3,n=14),m.ball('d99a55',(0,0,.46),(.38,.38,.25),n=14,m=8),[m.ball('4f63c4',(cos(i*2.4)*.09*i**.5,sin(i*2.4)*.09*i**.5-.04,.7-i*.025),.065,n=7) for i in range(8)]),
 cake=lambda m:(m.cyl('f7dbe2',(0,0,.2),.44,.36,n=20),m.cyl('fff6ea',(0,0,.4),.45,.07,n=20),m.cyl('f7dbe2',(0,0,.55),.3,.26,n=18),m.cyl('fff6ea',(0,0,.69),.31,.06,n=18),[m.ball('4f63c4',(cos(i*.785)*.37,sin(i*.785)*.37,.46),.05,n=6) for i in range(8)],[(m.cyl(GOLD,(x,0,.82),.025,.2,n=6),m.ball('ff9b2e',(x,0,.96),(.03,.03,.05),n=6)) for x in(-.14,0,.14)]),
 catnipbag=lambda m:(m.box('8fc27a',(0,0,.36),(.68,.26,.58),b=.12),mark(m,'fish',(0,-.15,.36),1.1),[m.ball('fff3dd',(s_*.33,0,.36+t*.27),.06) for s_ in(-1,1) for t in(-1,1)]),chew=lambda m:(m.cyl('b98652',(0,0,.35),.1,.86,rot=(0,1.1,0),n=9),m.cyl('b98652',(.02,.08,.45),.085,.76,rot=(0,-.9,0),n=9),m.cyl(RED,(0,-.02,.4),.13,.12,rot=(0,1.1,0),n=10)),
 mouse=lambda m:(m.ball('a9b4bd',(0,0,.28),(.42,.26,.27),n=14,m=9),[m.ball('f2b8bd',(-.26,s_*.17,.52),(.05,.12,.12),n=8) for s_ in(-1,1)],m.ball('f2919b',(-.43,0,.27),.05),m.ball(INK,(-.33,-.17,.36),.035),m.rope('f2919b',(.4,0,.2),(.62,-.1,.55),-.05,.025)),ball=lambda m:(m.ball('e8505b',(0,0,.4),.4,n=18,m=12),ring(m,'fbeed2',(0,0,.4),.4,.045,(1.1,.3,0),30),ring(m,'f5c242',(0,0,.4),.4,.04,(1.1,1.2,0),30)),
 puzzle=lambda m:(m.push((0,0,.34),(.95,0,0)),m.box('d9ab6e',(0,0,0),(.9,.7,.12),b=.05),[m.cyl('7a5236',(-.27+i%3*.27,-.16+i//3*.32,.06),.095,.03,n=12) for i in range(6)],[bone(m,(-.27+i*.54,.16,.1),.32) for i in range(2)],m.pop()),rope=lambda m:([m.ball(['f3ead8','e8505b','3d8c93'][i%3],(-.34+i*.057,-.02*(i%2),.36+sin(i*.5)*.05),(.075,.1,.1),n=8,m=5) for i in range(13)],[m.ball('f3ead8',(s_*.4,0,.37),.15,n=9) for s_ in(-1,1)]),
 soap=lambda m:(m.box('d5e6b8',(0,0,.3),(.78,.42,.36),b=.13),mark(m,'paw',(0,-.23,.3),.7),[m.ball('ffffff',(x,-.1,z),r,n=9) for x,z,r in((.3,.55,.11),(.12,.58,.08),(-.28,.54,.07))]),shampoo=lambda m:(m.cyl('9a72d0',(0,0,.32),.24,.6,n=14),m.cyl('9a72d0',(0,0,.68),.24,.12,.1,n=14),m.cyl('fbeed2',(0,0,.82),.07,.18,n=8),m.box('fbeed2',(-.08,0,.92),(.28,.09,.08),b=.03),m.box('fff6df',(0,-.235,.34),(.3,.03,.28),b=.02),mark(m,'paw',(0,-.26,.34),.5)),
 balm=lambda m:(m.cyl('8fc7b0',(0,0,.17),.42,.3,n=20),m.cyl('fbeed2',(0,0,.38),.44,.14,n=20),m.push((0,0,.46),(-pi/2,0,0)),mark(m,'paw',(0,0,0),.95),m.pop(),mark(m,'heart',(0,-.43,.18),.5)),oil=lambda m:(m.cyl('f0b93a',(0,0,.32),.21,.62,.2,n=12),m.cyl('f0b93a',(0,0,.69),.2,.14,.07,n=12),m.cyl('8a5636',(0,0,.83),.07,.14,n=8),m.box('fff6df',(0,-.205,.34),(.26,.03,.28),b=.02)),salve=lambda m:jar(m,'f59a2c',NAVY),
 blanket=lambda m:cloth(m,'e8505b','fbeed2'),scarf=lambda m:(ring(m,'3d8c93',(0,0,.55),.27,.12,(.25,0,0)),m.box('3d8c93',(.12,-.27,.27),(.2,.09,.5),rot=(0,-.12,0),b=.04),m.box('f5c242',(.13,-.275,.14),(.2,.1,.09),rot=(0,-.12,0),b=.03)),linen=lambda m:cloth(m,'f3ead2','dcd0b4'),bed=lambda m:(ring(m,'c98a5a',(0,0,.2),.42,.16,n=18),m.ball('f7ead0',(0,0,.17),(.38,.38,.1),n=14)),
 tea=lambda m:(m.cyl('fbf6ea',(0,0,.28),.2,.44,.3,n=16),m.cyl('d79a3c',(0,0,.47),.26,.04,n=16),ring(m,'fbf6ea',(.33,0,.3),.12,.04,(pi/2,0,0),10),[m.ball('fffaf0',(cos(i*1.257)*.09-.05,sin(i*1.257)*.07,.51),(.055,.05,.02),n=6) for i in range(5)],m.ball('f7c33c',(-.05,0,.52),.04)),calm=lambda m:(m.ball('b28ee4',(0,0,.3),(.32,.27,.32),n=13,m=9),m.cyl('b28ee4',(0,0,.68),.09,.16,.2,n=10),m.cyl(GOLD,(0,0,.6),.11,.06,n=10),mark(m,'heart',(0,-.27,.3),.7)),rosetea=lambda m:(m.ball('e0685a',(0,0,.34),(.36,.34,.3),n=14,m=9),m.cyl('e0685a',(-.42,0,.4),.05,.3,.03,rot=(0,-.8,0),n=8),ring(m,'e0685a',(.4,0,.36),.15,.04,(pi/2,0,0),10),m.ball('fbeed2',(0,0,.66),.07)),basket=lambda m:(m.cyl('c98f4e',(0,0,.2),.34,.38,.46,n=16),ring(m,'a87237',(0,0,.4),.46,.05,n=22),[m.ball(c,p,.14,n=9) for c,p in(('e8505b',(-.2,-.1,.5)),('f5c242',(.05,-.15,.54)),('7ec0c4',(.24,0,.5)),('b583c9',(0,.12,.58)))],ring(m,'a87237',(0,0,.45),.42,.035,(pi/2,0,0),26)),
 sign=lambda m:(m.box('c98f4e',(0,0,.5),(.88,.09,.42),b=.05),m.rope(OAK,(-.3,0,.7),(0,0,.98),0,.02),m.rope(OAK,(.3,0,.7),(0,0,.98),0,.02),mark(m,'paw',(0,-.07,.5),1)),bowl=lambda m:(m.cyl('b57a42',(0,0,.17),.27,.32,.45,n=18),m.cyl('7a4c28',(0,0,.325),.38,.02,n=18),mark(m,'bone',(0,-.42,.18),.55)),post=lambda m:(m.box('b98652',(0,0,.06),(.62,.5,.11),b=.03),m.cyl('e6d3a8',(0,0,.48),.13,.74,n=12),[m.cyl('cdb585',(0,0,.18+i*.12),.138,.03,n=12) for i in range(6)],m.box('b583c9',(0,0,.9),(.5,.42,.1),b=.04)),house=lambda m:kennel(m,(0,0,0),0,'d98f3e',NAVY,1.1),
 bandage=lambda m:[(m.cyl('fdfbf4',(x,y,z),.2,.26,rot=(pi/2,0,0),n=16),m.cyl('e3ded0',(x,y-.135,z),.08,.02,rot=(pi/2,0,0),n=10)) for x,y,z in((-.22,0,.2),(.22,0,.2),(0,0,.54))]+[m.box(RED,(0,-.155,.54),(.16,.02,.05)),m.box(RED,(0,-.155,.54),(.05,.02,.16))],cone=lambda m:(m.cyl('8fc7e0',(0,0,.35),.18,.55,.46,n=20),m.cyl('f6fbfc',(0,0,.63),.42,.02,n=20),m.box('fbeed2',(0,-.2,.12),(.3,.04,.08),b=.02)),kit=lambda m:(m.box('f6f3ea',(0,0,.34),(.86,.42,.58),b=.09),m.box(RED,(0,-.22,.34),(.34,.03,.11),b=.01),m.box(RED,(0,-.22,.34),(.11,.03,.34),b=.01),ring(m,'6b7a80',(0,0,.68),.14,.035,(pi/2,0,0),12)),
 bow=lambda m:([m.ball('e8505b',(s_*.27,0,.4),(.27,.12,.2),rot=(0,s_*.35,0),n=12,m=8) for s_ in(-1,1)],m.ball('f5c242',(0,-.07,.4),.12),[m.box('d23f4c',(s_*.13,0,.17),(.13,.05,.34),rot=(0,s_*-.3,0),b=.02) for s_ in(-1,1)]),coat=lambda m:(m.prism('f5c242',[(-.44,.16),(.36,.16),(.46,.34),(.44,.62),(.2,.72),(-.34,.72),(-.5,.5)],-.12,.12),m.prism('ffd766',[(-.4,.2),(.33,.2),(.4,.34),(.38,.58),(.18,.67),(-.31,.67),(-.44,.48)],-.17,-.11),m.ball('e0a92c',(.42,0,.72),(.2,.17,.19),n=12),m.box(NAVY,(-.05,-.18,.43),(.84,.03,.07),b=.01),m.box('fff3d9',(-.05,-.19,.43),(.12,.03,.12),b=.02),[m.cyl('e0a92c',(-.3+i*.6,0,.12),.09,.2,n=10) for i in range(2)]),harness=lambda m:(ring(m,'e8505b',(-.17,0,.42),.27,.055,(pi/2,.25,0),18),ring(m,'e8505b',(.2,.03,.42),.24,.055,(pi/2,-.25,0),18),m.box('fff3d9',(0,-.05,.42),(.3,.07,.1),b=.02),m.ball(GOLD,(0,-.1,.42),.055)),sweater=lambda m:(m.box('3d8c93',(0,0,.38),(.52,.28,.62),b=.1),[m.box('3d8c93',(s_*.36,0,.42),(.2,.22,.46),rot=(0,s_*-.45,0),b=.07) for s_ in(-1,1)],[m.box('fbeed2',(0,-.145,.3+i*.16),(.5,.02,.05)) for i in range(3)],ring(m,'f5c242',(0,0,.7),.15,.05,n=12)),
 smoothie=lambda m:(m.cyl('c56fb8',(0,0,.34),.19,.6,.27,n=16),m.ball('f6dcf0',(0,0,.68),(.27,.27,.14),n=12),m.cyl('3d8c93',(.1,0,.82),.03,.5,rot=(0,.3,0),n=7),m.ball('4f63c4',(-.1,-.1,.8),.07)),greens=lambda m:dish(m,'7a5a3c','7fb84e',['9ed45a','5c9e44']),juice=lambda m:(m.cyl('f7a63f',(0,0,.32),.22,.6,n=14),m.cyl('f7a63f',(0,0,.67),.22,.12,.1,n=14),m.cyl('b98652',(0,0,.79),.08,.14,n=8),m.box('fff6df',(0,-.215,.34),(.28,.03,.26),b=.02),m.ball('f59a2c',(0,-.24,.34),.07)),seedbar=lambda m:[(m.box('c98a45',(0,.02*i,.16+i*.22),(.78,.36,.2),rot=(0,0,.2*i-.2),b=.04),[m.ball(R.choice(['f2e3b0','7a4a28','f7c33c']),(R.uniform(-.3,.3),-.17+.02*i,.16+i*.22+R.uniform(-.05,.05)),.04,n=6) for _ in range(9)]) for i in range(3)],
 card=lambda m:[(m.push((x,y,.4),(0,a,0)),m.box('fff9ea',(0,0,0),(.76,.03,.52),b=.01),m.box(c,(-.12,-.02,.03),(.42,.02,.34)),m.box(RED,(.27,-.02,.15),(.12,.02,.14)),m.pop()) for x,y,a,c in((.05,.08,.2,'9fd0d8'),(-.03,-.02,-.12,'8fc27a'))],poster=lambda m:(m.box('fff3d9',(0,0,.5),(.68,.04,.92),b=.01),m.box('e8505b',(0,-.025,.83),(.6,.02,.16)),m.box('9fd0d8',(0,-.025,.48),(.54,.02,.46)),mark(m,'paw',(0,-.05,.48),1),m.box('c9bda2',(0,-.025,.16),(.5,.02,.05))),album=lambda m:(m.box('8a4a8f',(0,0,.44),(.7,.22,.84),b=.03),m.box('fff6e6',(.02,-.0,.44),(.68,.15,.76)),mark(m,'heart',(0,-.13,.5),1.1),m.box(GOLD,(-.28,-.115,.44),(.07,.02,.84))),
 dish=lambda m:(m.cyl('3d8c93',(0,0,.17),.3,.3,.45,n=20),m.cyl('fbeed2',(0,0,.32),.47,.05,n=20),m.cyl('2c6f76',(0,0,.335),.37,.03,n=20),mark(m,'fish',(0,-.42,.17),.7)),mug=lambda m:(m.cyl('f5c242',(0,0,.34),.27,.58,n=18),m.cyl('7a4a28',(0,0,.625),.22,.02,n=16),ring(m,'f5c242',(.36,0,.36),.16,.05,(pi/2,0,0),12),mark(m,'paw',(0,-.28,.34),.8)),figure=lambda m:(m.cyl('b98652',(0,0,.06),.34,.12,n=16),m.ball('f3ead8',(0,0,.34),(.2,.19,.25),n=12),m.ball('f3ead8',(0,-.05,.66),.2,n=12),[m.ball('d98f3e',(s_*.19,-.02,.68),(.06,.08,.16),n=8) for s_ in(-1,1)],m.ball(INK,(0,-.25,.65),.04),[m.ball(INK,(s_*.08,-.23,.72),.025) for s_ in(-1,1)]),lamp=lambda m:(m.cyl('fbeed2',(0,0,.3),.26,.56,.19,n=14),m.cyl(RED,(0,0,.2),.245,.13,.23,n=14),m.cyl(RED,(0,0,.45),.215,.12,.2,n=14),m.cyl('ffdf82',(0,0,.68),.15,.2,n=12),m.cyl(RED,(0,0,.85),.2,.16,.02,n=12)),
 plank=lambda m:[m.box(R.choice(['c98f4e','d9a566','b98652']),(0,.03*i,.12+i*.17),(.92,.3,.14),rot=(0,0,(-1)**i*.12),b=.02) for i in range(4)],nail=lambda m:[(m.push((x,0,.42),(0,a,0)),m.cyl('9fb0b8',(0,0,0),.05,.7,.05,n=8),m.cyl('c4d0d5',(0,0,.37),.14,.06,n=12),m.cyl('9fb0b8',(0,0,-.4),.0,.12,.05,n=8),m.pop()) for x,a in((-.2,.35),(.05,0),(.26,-.35))],paint=lambda m:(m.cyl('d5dde0',(0,0,.32),.32,.6,n=18),m.cyl(RED,(0,0,.62),.3,.03,n=18),m.box(RED,(-.1,-.31,.46),(.13,.05,.3),b=.03),m.box(RED,(.1,-.31,.52),(.1,.05,.18),b=.03),ring(m,'9fb0b8',(0,0,.68),.3,.02,(pi/2,0,0),24)))
for _d in(RAW,MADE):
 for _n,_f in _d.items():g(_n)(_f)
def star(m,c,r=.5,t=.16,z=.5,c2=None):
 p=[(cos(pi/2+i*pi/5)*(r if i%2==0 else r*.55),z+sin(pi/2+i*pi/5)*(r if i%2==0 else r*.55)) for i in range(10)];m.prism(c,p,-t/2,t/2)
 q=[(x*.8,z+(y-z)*.8) for x,y in p];m.prism(c2 or c,q,-t/2-.05,-t/2)
def coin(m,p=(0,0,.5),r=.44):m.cyl('e0962a',p,r,.16,rot=(pi/2,0,0),n=26);m.cyl('ffd45a',(p[0],p[1]-.05,p[2]),r*.9,.12,rot=(pi/2,0,0),n=26);m.cyl('f2b53a',(p[0],p[1]-.115,p[2]),r*.7,.02,rot=(pi/2,0,0),n=26);mark(m,'paw',(p[0],p[1]-.13,p[2]),r*3,'d98a1f')
def gem(m,p=(0,0,.45),k=1,c=('8fe3f2','4fc0e0','2b98c4','c9f5fb')):
 m.push(p,(0,0,0),k);n=8;top=[(cos(i*pi/4+.39)*.26,sin(i*pi/4+.39)*.16,.3) for i in range(n)];mid=[(cos(i*pi/4+.39)*.44,sin(i*pi/4+.39)*.25,.1) for i in range(n)]
 m.add(top,[tuple(range(n))],c[3],(0,0,0),jit=.02)
 for i in range(n):
  j=(i+1)%n;m.add([top[i],top[j],mid[j],mid[i],(0,0,.2)],[(0,1,2,3)],c[i%2],(0,0,0),jit=.05);m.add([mid[i],mid[j],(0,0,-.42),(0,0,0)],[(0,1,2)],c[1+i%2],(0,0,0),jit=.07)
 m.pop()
BTN=dict(star=lambda m:star(m,'2f86c9',.56,.2,.5,'4db2ee'),coin=coin,coins=lambda m:[coin(m,p,.3) for p in((-.22,.1,.3),(.24,.08,.32),(0,-.06,.62))],gem=gem,gems=lambda m:[gem(m,p,.68) for p in((-.27,.05,.3),(.27,.05,.3),(0,-.08,.62))],heart=lambda m:mark(m,'heart',(0,0,.5),2.6),paw=lambda m:mark(m,'paw',(0,0,.5),3,'f5c242'),
 shop=lambda m:(m.box('d98f3e',(0,0,.3),(.92,.5,.5),b=.04),[m.box(['e8505b','fff3dd'][i%2],(-.42+i*.168,-.14,.76),(.17,.66,.09),rot=(.42,0,0),b=.02) for i in range(6)],[m.box(OAK,(s_*.42,-.2,.55),(.06,.06,.6)) for s_ in(-1,1)],mark(m,'paw',(0,-.27,.3),1.1)),
 friends=lambda m:[(m.ball(c2,(x,y,.2),(.24,.17,.26),n=12,m=8),m.ball(c,(x,y-.02,.62),.21,n=12,m=9),m.ball(h,(x,y+.04,.7),(.225,.21,.18),n=12,m=8),[m.ball(INK,(x+s_*.07,y-.21,.63),.025) for s_ in(-1,1)]) for x,y,c,h,c2 in((.2,.1,'c98a62','3a2a22','e8505b'),(-.2,-.05,'f2c9a4','c9803c','3d8c93'))],
 book=lambda m:(m.box('8a4a8f',(0,0,.45),(.76,.26,.86),b=.04),m.box('fff6e6',(.03,-.0,.45),(.74,.18,.78)),mark(m,'paw',(0,-.15,.48),1.5)),gear=lambda m:([m.box('9fb0b8',(cos(i*pi/4)*.38,0,.5+sin(i*pi/4)*.38),(.2,.18,.2),rot=(0,-i*pi/4,0),b=.03) for i in range(8)],m.cyl('b5c4ca',(0,0,.5),.36,.2,rot=(pi/2,0,0),n=20),m.cyl('5e6e76',(0,-.08,.5),.15,.12,rot=(pi/2,0,0),n=16)),
 map=lambda m:([m.box(['f7e3b4','efd49a','f7e3b4'][i],(-.29+i*.29,(-1)**i*.04,.46),(.3,.03,.78),rot=(0,0,(-1)**i*.28)) for i in range(3)],m.ball('7fb84e',(-.05,-.1,.5),(.2,.02,.17),n=10),m.ball('5aa9bd',(.26,-.06,.35),(.12,.02,.16),n=10),m.cyl(RED,(.02,-.16,.72),.02,.2,.09,n=8),m.ball(RED,(.02,-.16,.86),.1)),
 goal=lambda m:(m.box('c98f4e',(0,0,.5),(.76,.08,.94),b=.04),m.box('fff9ea',(0,-.05,.46),(.62,.03,.76)),m.box('8c9ba2',(0,-.07,.92),(.3,.06,.12),b=.02),[(m.box('5faa4a',(-.2,-.075,.7-i*.22),(.11,.02,.11)),m.box('c9bda2',(.07,-.075,.7-i*.22),(.3,.02,.05))) for i in range(3)]),
 mail=lambda m:(m.box('fff6df',(0,0,.42),(.94,.1,.64),b=.03),m.add([(-.47,-.06,.74),(.47,-.06,.74),(0,-.09,.36)],[(0,1,2),(2,1,0)],'e8d9b4',(0,0,0),convex=False),m.ball(RED,(0,-.1,.4),(.1,.04,.1))),build=lambda m:(m.push((0,0,.5),(0,.7,0)),m.cyl('b98652',(0,0,-.1),.065,.9,n=8),m.box('8c9ba2',(0,0,.35),(.58,.22,.24),b=.05),m.pop()),
 clock=lambda m:(m.cyl(GOLD,(0,0,.5),.46,.16,rot=(pi/2,0,0),n=24),m.cyl('fffaf0',(0,-.05,.5),.38,.12,rot=(pi/2,0,0),n=24),m.box(INK,(0,-.12,.61),(.05,.02,.26)),m.box(INK,(.08,-.12,.5),(.2,.02,.05)),m.ball(RED,(0,-.12,.5),.045)),bell=lambda m:(m.cyl(GOLD,(0,0,.38),.42,.24,.3,n=18),m.ball(GOLD,(0,0,.52),(.3,.3,.32),n=16),m.ball('b57a1f',(0,-.02,.2),.1),m.ball(GOLD,(0,0,.88),.07)),
 trophy=lambda m:(m.cyl('b98652',(0,0,.08),.28,.16,n=14),m.cyl(GOLD,(0,0,.26),.06,.24,n=8),m.cyl('ffd45a',(0,0,.62),.14,.48,.36,n=18),[ring(m,GOLD,(s_*.4,0,.66),.13,.035,(pi/2,0,0),10) for s_ in(-1,1)],star(m,'fff3c0',.15,.04,.64)),lock=lambda m:(m.box(GOLD,(0,0,.32),(.7,.3,.56),b=.07),ring(m,'9fb0b8',(0,0,.62),.23,.06,(pi/2,0,0),18),m.cyl(INK,(0,-.16,.36),.07,.03,rot=(pi/2,0,0),n=10),m.box(INK,(0,-.16,.24),(.06,.03,.18))),
 check=lambda m:(m.box('5fbf4a',(-.2,0,.32),(.16,.18,.44),rot=(0,-.8,0),b=.05),m.box('5fbf4a',(.12,0,.46),(.16,.18,.82),rot=(0,.65,0),b=.05)),cross=lambda m:[m.box('e8433c',(0,0,.5),(.2,.2,.96),rot=(0,a,0),b=.06) for a in(.785,-.785)],bag=lambda m:(sack(m,(0,0,0),'d9b98a',2,None),mark(m,'paw',(0,-.3,.34),1.3)),
 move=lambda m:[(m.push((0,0,.5),(0,i*pi/2,0)),m.box('f5c242',(0,0,.22),(.13,.14,.34),b=.03),m.prism('f5c242',[(-.2,.36),(.2,.36),(0,.58)],-.07,.07),m.pop()) for i in range(4)],turn=lambda m:(ring(m,'5aa9bd',(0,0,.5),.36,.07,(pi/2,0,0),16),m.push((.36,0,.62),(0,.3,0)),m.prism('2b7f96',[(-.2,-.05),(.2,-.05),(0,.24)],-.09,.09),m.pop()),
 ferry=lambda m:(m.box('fbf6ea',(0,0,.32),(1,.4,.26),b=.1),m.box(NAVY,(0,0,.18),(.9,.38,.16),b=.07),m.box('fbf6ea',(.02,0,.55),(.5,.32,.22),b=.05),[m.box('5aa9bd',(-.13+i*.15,-.17,.56),(.1,.02,.1)) for i in range(3)],m.cyl(RED,(.1,0,.78),.09,.24,n=10)),
 brush=lambda m:(m.push((0,0,.5),(0,.6,0)),m.box('c98f4e',(0,0,.1),(.3,.2,.62),b=.08),m.box('c98f4e',(0,0,-.36),(.14,.13,.4),b=.05),[m.box('fbeed2',(-.1+i%3*.1,-.17,-.12+i//3*.11),(.035,.16,.035)) for i in range(15)],m.pop()),hand=lambda m:(m.box('f2c9a4',(0,0,.36),(.42,.16,.42),b=.09),[m.box('f2c9a4',(-.16+i*.107,0,.68-abs(i-1.4)*.05),(.095,.14,.36),b=.045) for i in range(4)],m.box('f2c9a4',(.29,0,.42),(.12,.14,.32),rot=(0,.6,0),b=.05),m.box(SEA,(0,0,.1),(.42,.2,.16),b=.05)),
 water=lambda m:(m.cyl('5aa9bd',(0,0,.13),.32,.26,.42,n=18),m.cyl('9fe0ee',(0,0,.27),.38,.04,n=18),m.ball('6fc8e4',(0,-.02,.6),(.13,.13,.15),n=11),m.cyl('6fc8e4',(0,-.02,.77),.1,.22,0,n=11)),play=lambda m:(MADE['rope'](m),m.ball('e8505b',(.2,-.1,.7),.2,n=13)),basket=lambda m:(m.cyl('d9a05a',(0,0,.2),.36,.38,.48,n=18),ring(m,'b57a3a',(0,0,.4),.48,.055,n=24),[ring(m,'c98f4e',(0,0,.1+i*.12),.38+i*.03,.025,n=26) for i in range(3)],ring(m,'b57a3a',(0,0,.42),.43,.04,(pi/2,0,0),28)),
 bolt=lambda m:m.prism('ffd23f',[(.1,1),(-.3,.42),(-.03,.42),(-.12,0),(.32,.62),(.04,.62),(.24,1)],-.09,.09),plus=lambda m:[m.box('5fbf4a',(0,0,.5),d,b=.06) for d in((.8,.2,.24),(.24,.2,.8))],home=lambda m:kennel(m,(0,0,0),0,'fbeed2',RED,1.05),tools=lambda m:(BTN['build'](m),),photo=lambda m:(m.box(NAVY,(0,0,.4),(.9,.34,.58),b=.08),m.cyl('d5dde0',(0,-.2,.4),.24,.16,rot=(pi/2,0,0),n=18),m.cyl('2b4c60',(0,-.29,.4),.17,.03,rot=(pi/2,0,0),n=16),m.box(GOLD,(-.25,-.02,.73),(.2,.16,.1),b=.02)),sound=lambda m:(m.box('5aa9bd',(-.25,0,.5),(.24,.24,.32),b=.03),m.cyl('5aa9bd',(.02,0,.5),.16,.32,.4,rot=(0,pi/2,0),n=16),ring(m,GOLD,(.3,0,.5),.2,.03,(pi/2,0,0),14)))
for _n,_f in BTN.items():u(_n)(_f)
@S('ferry')
def _(m):
 # Long side along x, bow towards +x.
 m.prism('f6f1e2',[(-3.1,.15),(2.3,.15),(3.5,1.05),(-3.2,1.05)],-1.05,1.05);m.prism(NAVY,[(-3.0,-.35),(2.0,-.35),(2.6,.32),(-3.1,.32)],-1.0,1.0);m.prism(RED,[(-3.12,.3),(2.6,.3),(2.75,.42),(-3.13,.42)],-1.06,1.06)
 m.box('c79a63',(-.1,0,1.07),(5.7,1.85,.06),b=.01);m.box('f6f1e2',(-.9,0,1.6),(2.5,1.5,1.0),b=.09);m.box('f6f1e2',(-.5,0,2.3),(1.3,1.2,.6),b=.08);m.box(SEA,(-.9,0,2.12),(2.7,1.65,.08),b=.03);m.box(SEA,(-.5,0,2.63),(1.5,1.4,.09),b=.03)
 for i in range(4):[m.box('8fd0dc',(-1.85+i*.62,y,1.68),(.4,.04,.36),b=.02) for y in(-.76,.76)]
 [m.box('8fd0dc',(.17,y,2.34),(.04,.42,.3)) for y in(-.27,.27)];[m.box('8fd0dc',(-.5+i*.4,y,2.34),(.3,.04,.28)) for i in(-1,0,1) for y in(-.61,.61)]
 m.cyl(GOLD,(-1.4,0,2.55),.24,.8,n=14);m.cyl(RED,(-1.4,0,2.86),.25,.16,n=14);icon(m,'paw',(-1.4,-.25,2.5),.6)
 for x,y,k in((1.2,.3,.5),(1.7,-.25,.45),(1.25,-.4,.4)):crate(m,(x,y,1.1),k)
 [m.cyl('fff3d9',(-2.6+i*.95,y,1.32),.025,.5,n=5) for i in range(7) for y in(-.98,.98)];[m.rope('fff3d9',(-2.6,y,1.55),(3.1,y,1.55),.02,.02) for y in(-.98,.98)];[m.ball('f08a3c',(-2.3+i*1.5,-1.08,.75),(.16,.05,.16),n=9) for i in range(3)]
# Visitors: twelve people who stand on their own feet, about as tall as a doorway.
def person(m,skin,hair,top,low,style=0,hat=None,extra=None,k=1):
 """Round, friendly and jointed: vertex alpha names the limb, the game turns it."""
 m.push((0,0,0),k=k);B=lambda c,p,r,n=18,h=12,**o:m.ball(c,p,r,n=n,m=h,jit=.015,**o);C=lambda c,p,r,h,r2=None,n=18,**o:m.cyl(c,p,r,h,r2,n=n,jit=.015,**o)
 dark={'f':'d9a37c','e':'cf9468','d':'bd8058','b':'965e3e','8':'70452c','6':'532f1c','c':'a8744a'}[skin[0]]
 for x in(-.11,.11):
  m.part=.2 if x<0 else .06;B('5a3b28',(x,-.045,.065),(.092,.15,.075));C('3f2a1e',(x,-.045,.018),.095,.03);C(low,(x,0,.34),.082,.52,.108);C(low,(x,0,.11),.09,.05)
 m.part=1
 if style==1:C(low,(0,0,.5),.31,.42,.17,n=24)
 B(top,(0,0,.83),(.225,.17,.29));C(top,(0,0,.66),.205,.2,.215,n=22);C(low,(0,0,.555),.208,.05,.208,n=22);C('f7f1e2',(0,-.0,1.075),.095,.04,.085)
 for i in range(3):B('f7f1e2',(0,-.176+.012*i*i*.5,.95-i*.11),(.014,.01,.014),n=8,h=5)
 for s_ in(-1,1):
  m.part=.6 if s_<0 else .4;m.push((s_*.23,-.01,.98),(0,s_*-.22,0));B(top,(0,0,.0),(.078,.08,.08));C(top,(0,0,-.14),.066,.3,.076);C(top,(0,0,-.29),.072,.04);C(skin,(0,-.01,-.35),.043,.14,.05);B(skin,(0,-.012,-.45),(.055,.05,.07));B(skin,(-s_*.045,-.04,-.43),(.02,.022,.036),n=8,h=6);m.pop()
 m.part=.8;C(skin,(0,0,1.1),.068,.12);B(skin,(0,-.01,1.35),(.212,.2,.222),n=24,h=16);B(skin,(0,-.06,1.27),(.15,.14,.12))
 for s_ in(-1,1):
  B('ffffff',(s_*.078,-.176,1.365),(.046,.03,.054),n=14,h=10);B('4a3325',(s_*.075,-.198,1.36),(.028,.018,.036),n=12,h=8);B('17110f',(s_*.075,-.211,1.36),(.016,.01,.021),n=10,h=6);B('ffffff',(s_*.075+.011,-.219,1.373),(.007,.005,.008),n=6,h=4)
  B(hair,(s_*.08,-.187,1.445),(.045,.016,.011),rot=(0,s_*.18,0),n=10,h=6);B('ef9a80' if skin[0]in'fed' else 'b5633f',(s_*.13,-.158,1.29),(.036,.014,.024),n=12,h=6);B(skin,(s_*.208,0,1.34),(.03,.045,.055),n=10,h=8)
 B(dark,(0,-.216,1.315),(.027,.022,.024),n=12,h=8);m.rope('9c4433',(-.058,-.196,1.252),(.058,-.196,1.252),.024,.0085,10)
 B(hair,(0,.045,1.42),(.232,.206,.2),n=22,h=14);B(hair,(-.07,-.095,1.53),(.13,.1,.065));B(hair,(.08,-.085,1.525),(.12,.1,.06))
 if style==1:[B(hair,(s_*.175,.06,1.24),(.075,.11,.2)) for s_ in(-1,1)];B(hair,(0,.13,1.17),(.18,.09,.25))
 if style==2:B(hair,(0,.13,1.61),.1);C(RED,(0,.115,1.545),.07,.03)
 if style==3:B(hair,(0,-.125,1.205),(.15,.085,.11));B('9c4433',(0,-.212,1.245),(.036,.01,.011),n=10,h=6)
 if hat:C(hat,(0,.01,1.52),.232,.13,.2,n=24);B(hat,(0,.01,1.585),(.2,.2,.1));B(hat,(0,.01,1.69),.02,n=8,h=6)
 if hat and style!=2:B(hat,(0,-.2,1.475),(.15,.12,.02))
 if extra=='glasses':
  for s_ in(-1,1):
   for i in range(16):a=i*pi/8;B(INK,(s_*.078+cos(a)*.056,-.218,1.365+sin(a)*.056),.008,n=6,h=4)
  B(INK,(0,-.222,1.37),(.022,.007,.007),n=6,h=4)
 m.part=1
 if extra=='bag':m.box('b57a3c',(.3,.02,.55),(.12,.26,.24),b=.04);m.rope('8a5636',(.2,-.05,1.02),(.3,.02,.66),0,.018)
 if extra=='scarf':C(RED,(0,-.01,1.12),.135,.09,.12);m.box(RED,(.09,-.18,1.0),(.09,.05,.24),b=.02)
 if extra=='camera':m.box(INK,(0,-.2,.88),(.18,.1,.12),b=.02);C('6c8791',(0,-.27,.88),.04,.05,rot=(pi/2,0,0))
 if extra=='apron':m.box(CREAM,(0,-.18,.7),(.32,.04,.46),b=.02);icon(m,'heart',(0,-.21,.8),.4)
 if extra=='coat':
  C('fbf8ef',(0,0,.62),.305,.46,.226,n=24);B('fbf8ef',(0,0,.85),(.236,.182,.285),n=22);m.box(top,(0,-.185,.95),(.1,.02,.2),b=.008,jit=.01);m.box('e6e0d0',(0,-.262,.6),(.012,.02,.36),jit=0);[B(GOLD,(.03,-.236-.024*i,.78-.12*i),(.012,.008,.012),n=8,h=5) for i in range(3)];m.box('eee8d8',(-.12,-.246,.62),(.11,.02,.1),b=.008,jit=0);m.box(SEA,(-.12,-.254,.68),(.02,.016,.07),jit=0)
  for s_ in(-1,1):m.rope('2f6a80',(s_*.075,-.12,1.09),(s_*.05,-.215,.86),0,.013,4)
  C('c7d2d4',(.05,-.232,.85),.03,.02,rot=(pi/2,0,0))
 m.pop()
PEOPLE=[('f3c8a2','d9a441',RED,'3f5f7c',1,None,'bag'),('e8b48c','8d8d8a','4c7f5a','6b5442',3,NAVY,None),('f1c39b','7a4524','f0b43c','3f6f7c',1,None,'scarf'),('d99e74','4a3325','5b8fb8','4a4f5c',0,RED,None),
 ('8d5a3c','241a16','e8748a','5b4a7c',2,None,'bag'),('f5d0ae','c9652e','7cae5a','4c5a6b',0,None,'glasses'),('b97a52','2c1f1a','f5e2b8','8a4f8f',1,None,'camera'),('6e452e','1c1512','f0963c','36566b',3,None,None),
 ('f0c6a0','e9e4da','9b7cc0','5c5c66',2,None,'glasses'),('e6b088','3a2a22','2f8c93','7b5a3a',0,'e0a93c','bag'),('f6d3b4','a34e24','e8505b','43697d',1,'fff0d2',None),('c98b62','33241c','8fb7c9','574a3e',0,None,'apron')]
for _i,_p in enumerate(PEOPLE):
 def _(m,p=_p,i=_i):person(m,*p,k=.8 if i in(5,) else 1)
 S(f'p{_i:02d}',ground=False,dark=.68,soft=True)(_)
S('ada',ground=False,dark=.7,soft=True)(lambda m:person(m,'f2c7a0','8a4b2a','57a9a6','3f5f6c',1,None,'coat'))
