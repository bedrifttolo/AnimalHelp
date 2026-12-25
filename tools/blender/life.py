# Everyday life: food, drinks, toys, clothes, new crops and workshops, bowls, wild ground, the main house
# and the flower and tree colours. Runs inside village.py and uses its small parts.
sys.path.insert(0,'tools')
import life as LIFE
def label(m,k_,p,w=.34,h=.3,c='fff6df',s_=.62):m.box(c,p,(w,.03,h),b=.02);mark(m,k_,(p[0],p[1]-.03,p[2]),s_,'e8505b' if k_ in('heart',) else '7a4a28' if k_!='fish' else '3f86a8')
def tone(c,f):
 v=[int(c[i:i+2],16) for i in(0,2,4)];return ''.join('%02x'%max(0,min(255,int(x*f) if f<=1 else int(x+(255-x)*(f-1)))) for x in v)
def shape_bag(m,c,e):
 m.box(c,(0,0,.4),(.62,.3,.78),b=.1);m.box(tone(c,.78),(0,0,.12),(.6,.31,.16),b=.05);m.box(tone(c,1.35),(0,0,.82),(.56,.2,.1),b=.03);m.box(tone(c,.7),(0,-.005,.79),(.57,.23,.03));m.cyl('fff6df',(0,-.155,.46),.21,.03,rot=(pi/2,0,0),n=22);m.cyl(tone(c,.8),(0,-.15,.46),.235,.02,rot=(pi/2,0,0),n=22);mark(m,'bone' if e=='bowl' else e,(0,-.19,.46),.8,'c2563c' if e!='heart' else None)
 [m.ball('b5763a',(-.34+i*.13,-.27-.04*(i%2),.05),.055,n=6,m=4) for i in range(5)]
def shape_can(m,c,e):
 m.cyl('c9d2d6',(0,0,.24),.36,.46,n=26);m.cyl(c,(0,0,.24),.365,.36,n=26);m.cyl('e6ecee',(0,0,.475),.37,.03,n=26);m.cyl('aab6bb',(0,0,.488),.31,.02,n=26);ring(m,'dfe6e8',(.06,-.05,.53),.09,.018,n=12);m.cyl('fff6df',(0,-.33,.24),.15,.09,rot=(pi/2,0,0),n=18);mark(m,'bone' if e=='bowl' else e,(0,-.385,.24),.62,'c2563c');m.box(tone(c,1.4),(0,0,.4),(.02,.735,.03))
def shape_carton(m,c,e):
 m.box(c,(0,0,.34),(.44,.4,.66),b=.02);m.prism(tone(c,.93),[(-.22,.67),(.22,.67),(0,.88)],-.2,.2);m.box(tone(c,.86),(0,0,.9),(.05,.4,.1));m.box('e8919c' if e=='heart' else '6fb04a',(0,-.202,.17),(.44,.01,.2));mark(m,e,(0,-.215,.45),.85,'5aa9bd' if e=='paw' else None);m.cyl('fff6df',(.1,-.12,.8),.05,.06,rot=(.6,0,0),n=10)
def shape_bottle(m,c,e):
 m.cyl(c,(0,0,.32),.22,.6,n=18);m.cyl(c,(0,0,.69),.22,.16,.08,n=18);m.cyl('fbeed2',(0,0,.84),.085,.16,n=12);m.cyl(tone(c,.7),(0,0,.93),.1,.06,n=12);label(m,e,(0,-.225,.33),.3,.28);m.ball(tone(c,1.6),(-.12,-.17,.55),(.03,.02,.09),n=6)
def shape_pouch(m,c,e):
 m.box(c,(0,0,.38),(.6,.16,.7),b=.07);m.ball(c,(0,0,.22),(.33,.16,.2),n=14);m.box(tone(c,1.35),(0,0,.72),(.6,.1,.1),b=.02);[m.box(tone(c,.75),(-.24+i*.12,0,.785),(.05,.09,.03)) for i in range(5)];m.cyl('fff6df',(0,-.11,.4),.18,.05,rot=(pi/2,0,0),n=20);mark(m,'bone' if e=='bone' else e,(0,-.15,.4),.75,'c2563c')
def shape_stick(m,c,e):
 for x,a in((-.16,.3),(.14,-.25)):
  m.push((x,0,.46),(0,a,0));[m.ball(c,(cos(i*1.57)*.055,sin(i*1.57)*.055,j*.115-.32),(.06,.06,.07),n=7,m=5) for j in range(6) for i in range(4)];bone(m,(0,0,.42),.34,(pi/2,pi/2,0));m.pop()
def shape_jar(m,c,e):
 m.cyl('e6f1f2',(0,0,.32),.32,.58,n=22);[m.ball(c,(cos(i*2.4)*.05*i**.5,sin(i*2.4)*.05*i**.5-.03,.14+.42*(i%9)/9),(.13,.13,.09),n=8,m=6) for i in range(34)];m.cyl(tone(c,.72),(0,0,.68),.33,.13,n=22);m.cyl(GOLD,(0,0,.62),.335,.03,n=22);label(m,e,(0,-.33,.3),.32,.24)
def shape_cup(m,c,e):
 m.cyl(c,(0,0,.2),.23,.38,.33,n=20);m.cyl(tone(c,.75),(0,0,.1),.24,.05,n=20)
 for i,(x,z,r,q) in enumerate(((-.13,.46,.2,'fff6ea'),(.14,.47,.2,tone(c,.92)),(0,.65,.2,'fbe0b0'))):m.ball(q,(x,0,z),(r,r,r*.92),n=14,m=9,rough=.03)
 m.ball(RED,(0,-.03,.87),.06,n=9);bone(m,(.2,-.02,.72),.4,(pi/2,.6,0))
def shape_tray(m,c,e):
 m.box('f6f1e4',(0,0,.1),(.9,.62,.16),b=.06);m.box('d9d0bb',(0,0,.17),(.8,.52,.05),b=.03);[m.ball(R.choice([c,tone(c,1.25),tone(c,.85)]),(-.28+i%4*.19,-.14+i//4*.15,.25),(.13,.1,.1),rot=(0,0,i),n=9,m=6,rough=.04) for i in range(12)];[m.ball('7fb84e',(x,y,.35),(.07,.04,.02),rot=(0,.3,x*9),n=6) for x,y in((-.2,-.05),(.15,.08),(.05,-.12))];mark(m,e,(0,-.34,.11),.4,'c2563c')
def shape_tube(m,c,e):
 m.push((0,0,.12),(0,.0,0));m.cyl(c,(0,0,.36),.19,.6,.2,n=16);m.box(c,(0,0,.7),(.44,.05,.12),b=.01);m.cyl('fbeed2',(0,0,.0),.1,.14,n=12);label(m,e,(0,-.2,.4),.24,.26);m.pop()
for _b in LIFE.BOUGHT:
 def _(m,b=_b):globals()['shape_'+b[9][0]](m,b[9][1],b[9][2])
 g(_b[0])(_)
# ------------------------------------------------------------------ crops beyond level 50
def plant2(m,kind,p,g_):
 x,y,z=p;k=[0,.38,.72,1][g_]
 if g_==1:leaves(m,p,.14,4,'7fb84e',.03);return
 if kind in('ricefield','goldwheat'):
  gold=kind=='goldwheat';c='b9cf62' if not gold else 'e0b83e'
  for i in range(10):
   a=R.uniform(0,6.28);r=R.uniform(0,.17);q=(x+cos(a)*r,y+sin(a)*r,z);h=.6*k*R.uniform(.85,1.1);m.blade(c if g_==3 else '8cc256',q,h,.016,.12,a)
   if g_==3:[m.ball('fbf3d0' if not gold else 'ffd84a',(q[0]+cos(a)*(.1+j*.02),q[1]+sin(a)*(.1+j*.02),h+z-j*.05),(.024,.024,.04),n=5,m=3) for j in range(3)]
 elif kind=='strawberry':
  [m.ball('4f9a3c',(x+cos(i)*.15,y+sin(i)*.15,z+.13*k),(.1*k,.1*k,.03),n=7,m=4) for i in range(6)]
  if g_==3:[(m.ball('e8323f',(x+cos(a)*.2,y+sin(a)*.2-.03,z+.1),(.065,.065,.085),n=8,m=6),m.ball('fff3c0',(x+cos(a)*.2,y+sin(a)*.2-.1,z+.12),.01,n=4,m=3)) for a in(0,1.3,2.6,3.9,5.1)]
  elif g_==2:[m.ball('fffaf0',(x+cos(a)*.16,y+sin(a)*.16,z+.2),(.05,.05,.02),n=6,m=3) for a in(0,2,4)]
 elif kind=='mint':[m.ball(['4fae7a','74cf98'][i%2],(x+cos(i*2.4)*.13,y+sin(i*2.4)*.13,z+(.06+i*.035)*k),(.085,.085,.03),rot=(.3*cos(i),.3*sin(i),0),n=6,m=4) for i in range(12)]
 elif kind in('beet','ginger'):
  leaves(m,p,.42*k,7,'5a9a4a' if kind=='beet' else '7fb84e',.06 if kind=='beet' else .035,.4)
  if g_==3:m.ball('a12a55' if kind=='beet' else 'd9a86a',(x,y,z+.05),(.12,.12,.08),n=10)
 elif kind=='coco':
  m.cyl('a57a4a',(x,y,z+.3*k),.05,.6*k,.035,rot=(.1,.1,0),n=7);[m.blade('5b9a3e',(x+.05,y-.05,z+.58*k),.2,.07,.34*k,a) for a in [i*.9 for i in range(7)]]
  if g_==3:[m.ball('7a4a2c',(x+.05+cos(a)*.08,y-.05+sin(a)*.08,z+.55),.065,n=8) for a in(0,2.1,4.2)]
 elif kind=='melon':
  [m.ball('4f8f3f',(x+cos(i*1.3)*.19,y+sin(i*1.3)*.19,z+.08*k),(.12*k,.12*k,.03),n=7,m=4) for i in range(5)]
  if g_>1:m.ball('3f8f3f' if g_==3 else '9fce6a',(x,y,z+.13*k),(.17*k,.15*k,.14*k),n=14,m=9);[m.ball('b8e07a',(x+cos(a)*.0,y-.0,z+.13*k),(.02+.15*k*abs(sin(a)),.153*k,.142*k),rot=(0,0,a),n=10,m=6) for a in()]
 elif kind=='rose':
  bush(m,p,.85*k,'3f7f45',n=5)
  if g_==3:[rosebud(m,(x+cos(a)*.17,y+sin(a)*.17-.05,z+.3+.05*(i%2)),.075,'e84a6f') for i,a in enumerate((0,1.4,2.8,4.2,5.4))]
 elif kind=='mushroom':
  for i in range(4):
   a=i*1.7;h=(.12+.05*(i%2))*k;q=(x+cos(a)*.12,y+sin(a)*.12);m.cyl('fbf3e0',(q[0],q[1],z+h/2),.035,h,n=7);m.ball('d8543c' if i%2 else 'c98a52',(q[0],q[1],z+h),(.09*k,.09*k,.055*k),n=10);[m.ball('fffaf0',(q[0]+cos(b)*.05*k,q[1]+sin(b)*.05*k,z+h+.04*k),.014,n=5,m=3) for b in(0,2,4)]
def rosebud(m,p,r,c):
 m.ball(tone(c,.72),p,(r*.62,r*.62,r*.62),n=9)
 for j,(k,n,t) in enumerate(((.62,4,.92),(.95,6,1.18))):
  for i in range(n):a=i*6.28/n+j*.5;m.ball(tone(c,t),(p[0]+cos(a)*r*k,p[1]+sin(a)*r*k,p[2]+r*(.18-.26*j)),(r*.52,r*.52,r*.36),rot=(-sin(a)*.6,cos(a)*.6,0),n=7,m=5)
 m.ball(tone(c,1.5),(p[0],p[1],p[2]+r*.52),r*.24,n=6)
NEWCROPS=['ricefield','strawberry','mint','beet','coco','ginger','melon','rose','mushroom','goldwheat']
for _k in NEWCROPS:
 for _g in(1,2,3):
  def _(m,k=_k,g_=_g):
   big=k in('coco','melon','rose')
   for j in range(3):
    for i in range(2 if big else 3):plant2(m,k,((-.45+i*.9 if big else -.62+i*.62)+R.uniform(-.04,.04)+(.12 if big and j%2 else 0),.6-j*.6+R.uniform(-.03,.03),.14),g_)
  S(f'c_{_k}_{_g}',ground=False,dark=.55)(_)
def plateful(m,c='fbf6ea',r=.46):m.cyl(c,(0,0,.06),r*.7,.1,r,n=24);m.cyl(tone(c,.94),(0,0,.115),r*.8,.02,n=24)
def glass(m,c,top=None):
 m.cyl(c,(0,0,.34),.2,.6,.26,n=20);m.cyl('eefafa',(0,0,.67),.262,.07,.27,n=20);m.cyl('eefafa',(0,0,.03),.215,.06,n=20);m.cyl(tone(c,1.35),(0,0,.7),.25,.02,n=20);m.box('f4fdfd',(-.12,-.2,.36),(.035,.03,.4),b=.01);m.cyl('e8505b',(.12,0,.78),.025,.5,rot=(0,.3,0),n=7)
 if top:top()
def leaf2(m,p,c='4fae7a',a=0,k=1):m.ball(c,p,(.13*k,.04*k,.07*k),rot=(0,a,0),n=8)
NEW=dict(
 ricefield=lambda m:(m.cyl('3d8c93',(0,0,.2),.24,.34,.42,n=20),m.ball('fdfaf0',(0,0,.37),(.4,.4,.24),n=16,m=9,rough=.02),[m.ball('ffffff',(cos(i*2.4)*.06*i**.5,sin(i*2.4)*.06*i**.5,.6-i*.012),(.045,.025,.022),rot=(0,0,i),n=6) for i in range(16)]),
 strawberry=lambda m:[(m.ball('e8323f',p,(.2,.18,.25),n=14,m=10),[m.ball('ffe08a',(p[0]+cos(j)*.13,p[1]-.15,p[2]+sin(j)*.13),.014,n=4,m=3) for j in range(6)],[leaf2(m,(p[0]+cos(j)*.1,p[1],p[2]+.22),'5faa4a',j,.7) for j in range(4)]) for p in((-.22,.05,.26),(.22,.03,.28),(0,-.06,.6))],
 mint=lambda m:[(m.cyl('4a8f5a',(x*.6,0,.36),.014,.6,rot=(0,x*.7,0),n=5),[leaf2(m,(x*(.5+j*.18)+(-1)**j*.1,-.02*j,.24+j*.12),['4fae7a','74cf98'][j%2],(-1)**j*.5) for j in range(6)]) for x in(-.3,0,.3)],
 beet=lambda m:(m.ball('a12a55',(0,0,.34),(.32,.3,.3),n=16,m=10),m.cyl('8a2047',(0,0,.06),.015,.2,.07,n=7),leaves(m,(0,0,.58),.42,7,'5a9a4a',.09,.35),[m.box('c0305f',(x,-.02,.68),(.03,.03,.24),rot=(0,x*2,0)) for x in(-.08,0,.08)]),
 coco=lambda m:(m.ball('7a4a2c',(-.17,.05,.32),(.3,.29,.3),n=16,m=10,rough=.03),[m.blade('a5764a',(-.17+cos(i)*.2,.05+sin(i)*.2,.5),.12,.012,.08,i) for i in range(12)],m.push((.24,-.12,.26),(1.05,0,-.2)),m.cyl('7a4a2c',(0,0,-.04),.29,.2,.3,n=20),m.cyl('fffdf6',(0,0,.07),.27,.04,n=20),m.cyl('e6efe6',(0,0,.092),.2,.01,n=20),m.pop()),
 ginger=lambda m:[m.ball(c,p,r,rot=(0,a,0),n=11,m=8,rough=.04) for c,p,r,a in(('d9a86a',(0,0,.3),(.38,.17,.17),.2),('e0b277',(-.24,0,.48),(.13,.13,.2),-.3),('d9a86a',(.12,0,.5),(.14,.13,.2),.3),('e6bd85',(.36,0,.42),(.12,.12,.16),.5),('f7e2a8',(-.4,-.02,.26),(.06,.12,.12),0))],
 melon=lambda m:(m.ball('3f8f3f',(-.1,.12,.36),(.4,.35,.35),n=20,m=12),[m.ball('8fcf5a',(-.1,.12,.36),(.05,.356,.352),rot=(0,0,a),n=12,m=10) for a in(0,.8,1.6,2.4)],m.prism('4f9a3c',[(cos(t)*.42+.16,sin(t)*.42+.42) for t in [pi+i*pi/14 for i in range(15)]],-.34,-.22),m.prism('fdf6e0',[(cos(t)*.38+.16,sin(t)*.38+.42) for t in [pi+i*pi/14 for i in range(15)]],-.345,-.21),m.prism('f2545f',[(cos(t)*.345+.16,sin(t)*.345+.42) for t in [pi+i*pi/14 for i in range(15)]],-.35,-.205),[m.ball(INK,(.16+x,-.355,z),(.016,.01,.026),n=5) for x,z in((-.18,.34),(0,.3),(.17,.34),(-.08,.2),(.1,.19))]),
 rose=lambda m:(m.cyl('4a8f45',(0,0,.28),.022,.56,n=6),leaf2(m,(-.13,0,.3),'4a8f45',.6),leaf2(m,(.13,0,.4),'5faa4a',-.6),m.push((0,-.02,.7),(.75,0,0)),rosebud(m,(0,0,0),.26,'e84a6f'),m.pop()),
 mushroom=lambda m:[(m.cyl('fbf3e0',(x,y,h/2),.1*k,h,.08*k,n=12),m.ball(c,(x,y,h),(.27*k,.27*k,.18*k),n=16,m=8),m.cyl('f3e2c4',(x,y,h-.01),.25*k,.03,n=16),[m.ball('fffaf0',(x+cos(a)*.15*k,y+sin(a)*.15*k-.02,h+.12*k),(.04*k,.04*k,.02*k),n=6,m=4) for a in(0,1.3,2.6,3.9,5.2)]) for x,y,h,k,c in((-.16,.03,.5,1.2,'d8543c'),(.26,-.05,.3,.85,'c98a52'))],
 goldwheat=lambda m:[(m.blade('e0b83e',(x*.2,0,0),.8,.02,abs(x)*.5,0 if x>0 else pi),[m.ball(['ffd84a','f0b92c'][j%2],(x*(.75+j*.05)+(-1)**j*.03,-.02,.5+j*.06),(.035,.03,.055),n=6,m=5) for j in range(7)]) for x in(-.5,-.28,-.08,.14,.34,.52)]+[m.cyl('e8505b',(0,0,.22),.13,.07,n=12)],
 shell=lambda m:([m.push((-.08,0,.1),(-.35,0,0))]+[m.ball(['fbd3c0','f6b3a0'][i%2],(sin((i-4)*.33)*.26,0,.2+cos((i-4)*.33)*.26),(.075,.09,.34),rot=(0,(i-4)*.33,0),n=9,m=7) for i in range(9)]+[m.ball('f3a590',(0,0,.06),(.16,.09,.08),n=9),m.pop(),m.cyl('f1e2c8',(.32,-.16,.14),.16,.3,.02,rot=(0,1.1,0),n=12),m.ball('fffaf5',(.05,-.24,.1),.09,n=12)]),
 fleece=lambda m:[m.ball(['e9cfae','f3dfc6'][i%2],(cos(i*1.05)*.24,sin(i*1.05)*.17,.3+(i%2)*.1),.23,n=10,m=7,rough=.08) for i in range(6)]+[m.ball('fbeedd',(0,-.04,.52),.28,n=11,rough=.07),m.box('3d8c93',(0,-.06,.3),(.86,.5,.06),b=.02)],
 mineral=lambda m:(m.cyl('9fdcec',(0,0,.34),.21,.66,n=18),m.cyl('9fdcec',(0,0,.74),.21,.16,.07,n=18),m.cyl('3f7fc0',(0,0,.88),.09,.1,n=12),m.box('fff6df',(0,-.212,.34),(.28,.03,.26),b=.02),m.prism('5aa9bd',[(-.11,.27),(-.03,.42),(.02,.34),(.06,.4),(.12,.27)],-.25,-.22)),
 silk=lambda m:([m.cyl(['f7c9dc','fbe3ec'][i%2],(0,0,.1+i*.09),.26-.015*(i%2),.09,n=20) for i in range(7)]+[m.cyl('b98652',(0,0,.0+z),.32,.06,n=18) for z in(.05,.75)]+[m.box('f2aeca',(.24,-.16,.24),(.2,.03,.44),rot=(0,-.25,0),b=.01)]),
 pate=lambda m:(plateful(m),m.box('e8a88a',(0,0,.24),(.56,.36,.24),b=.07),[m.box('d98f72',(-.2+i*.13,-.0,.37),(.02,.34,.02)) for i in range(4)],leaf2(m,(0,-.05,.41),'6fb04a',.3,1)),
 terrine=lambda m:(plateful(m),[m.box(c,(0,0,.17+i*.085),(.58,.34,.085),b=.02) for i,c in enumerate(('f08a3c','fbeed2','7fb84e','fbeed2','e8505b'))]),
 gravy=lambda m:(m.cyl('8a4a35',(0,0,.22),.32,.38,.42,n=22),[m.box('6d3a2a',(s_*.46,0,.3),(.14,.12,.07),b=.03) for s_ in(-1,1)],m.cyl('a8602c',(0,0,.4),.38,.04,n=22),[m.ball(R.choice(['f08a3c','e8d9a0','7fb84e','8a4a2c']),(cos(i*2.4)*.075*i**.5,sin(i*2.4)*.075*i**.5,.43),.07,n=8) for i in range(15)]),
 salmonpot=lambda m:(dish(m,'2f86a8','f3e2c4',None),m.box('f58a6c',(0,0,.36),(.46,.26,.1),b=.04),[m.box('ffd0bd',(-.16+i*.1,0,.415),(.02,.24,.01),rot=(0,0,.4)) for i in range(4)],m.cyl('ffe066',(.2,-.18,.38),.1,.03,rot=(.7,0,0),n=14),leaf2(m,(-.1,-.1,.44),'6fb04a',.2,.8)),
 feast=lambda m:(m.cyl('d5dde0',(0,0,.05),.55,.06,n=26),m.ball('c8743a',(0,0,.26),(.36,.27,.22),n=16,m=10),[m.ball('d98a4a',(s_*.3,-.1,.2),(.15,.09,.09),rot=(0,s_*.5,0),n=9) for s_ in(-1,1)],[bone(m,(s_*.46,-.12,.13),.35,(pi/2,s_*-.5,0)) for s_ in(-1,1)],[m.ball(['f7a63f','7fb84e'][i%2],(cos(i*.52)*.47,sin(i*.52)*.45,.11),.06,n=7) for i in range(12)]),
 icecube=lambda m:[(m.push(p,(0,0,a)),m.box('bfeaf5',(0,0,0),(.36,.36,.36),b=.07),m.box('e9fbff',(-.08,-.185,.08),(.1,.01,.12),b=.0),m.ball(c,(.03,-.13,-.03),.07,n=8),m.pop()) for p,a,c in(((-.2,.05,.2),.3,'7fb84e'),((.23,0,.2),-.25,'f58a6c'),((0,-.02,.55),.1,'7fb84e'))],
 berryice=lambda m:(m.box('d9a566',(0,0,.14),(.09,.05,.3),b=.02),m.box('7b62c8',(0,0,.58),(.4,.17,.62),b=.15),m.box('a58fe6',(-.1,-.09,.62),(.05,.01,.3)),[m.ball('4f3fa0',(x,-.09,z),.045,n=7) for x,z in((.08,.75),(-.02,.5),(.12,.45))],mark(m,'paw',(.02,-.1,.6),.7)),
 fishice=lambda m:(m.box('d9a566',(0,0,.14),(.09,.05,.3),b=.02),m.box('8fd0e0',(0,0,.58),(.4,.17,.62),b=.15),mark(m,'fish',(0,-.1,.58),.9)),
 puppybrew=lambda m:(m.cyl('e0953a',(0,0,.34),.27,.6,n=20),m.ball('fffaf0',(0,0,.66),(.3,.3,.13),n=14),[m.ball('fffaf0',(cos(a)*.2,sin(a)*.2,.72),.1,n=8) for a in(0,1.5,3,4.5)],ring(m,'c87d2c',(.35,0,.36),.16,.045,(pi/2,0,0),12),mark(m,'bone',(0,-.28,.36),.7)),
 catnipbrew=lambda m:(m.cyl('8fcf9a',(0,0,.34),.27,.6,n=20),m.ball('f6fff2',(0,0,.66),(.3,.3,.13),n=14),[m.ball('f6fff2',(cos(a)*.2,sin(a)*.2,.72),.1,n=8) for a in(0,1.5,3,4.5)],ring(m,'6fb07c',(.35,0,.36),.16,.045,(pi/2,0,0),12),mark(m,'fish',(0,-.28,.36),.7)),
 pizza=lambda m:(m.push((0,0,.42),(.9,0,0)),m.cyl('e0a55a',(0,0,0),.48,.07,n=26),m.cyl('e8603a',(0,0,.035),.42,.02,n=26),m.cyl('fbd97a',(0,0,.045),.39,.02,n=26,jit=.1),[bone(m,(cos(a)*.22,sin(a)*.22,.08),.3,(0,0,a)) for a in(.3,2.4,4.5)],[m.ball('7fb84e',(cos(a)*.26,sin(a)*.26,.07),.04,n=6) for a in(1.3,3.4,5.5)],m.pop()),
 sushiroll=lambda m:[(m.push(p,(pi/2-.25,0,0)),m.cyl('24443a',(0,0,0),.2,.24,n=18),m.cyl('fdfaf0',(0,0,.01),.175,.25,n=18),m.cyl(c,(0,0,.02),.08,.25,n=12),m.pop()) for p,c in(((-.23,.05,.21),'f58a6c'),((.23,.05,.21),'7fb84e'),((0,-.02,.57),'f58a6c'))],
 pancake=lambda m:(plateful(m),[m.cyl('e3a452',(R.uniform(-.02,.02),0,.15+i*.07),.33,.065,n=22) for i in range(5)],m.cyl('c56a2a',(0,0,.475),.2,.02,n=16),[m.ball('e8323f',(cos(a)*.1,sin(a)*.1,.53),(.08,.08,.1),n=9) for a in(0,2.1,4.2)],leaf2(m,(0,0,.64),'5faa4a',.2,.6)),
 bento=lambda m:(m.box('b5423a',(0,0,.13),(.92,.62,.24),b=.05),m.box('3a2622',(0,0,.24),(.84,.54,.03)),m.box('fdfaf0',(-.2,.1,.28),(.36,.26,.1),b=.04),m.ball('24443a',(-.2,.1,.34),(.1,.08,.02),n=8),[m.ball('f58a6c',(.12+i*.13,.12,.29),(.08,.12,.06),n=9) for i in range(3)],[m.ball('7fb84e',(-.3+i*.11,-.14,.29),.06,n=7) for i in range(3)],[m.ball('a12a55',(.1+i*.14,-.13,.28),(.07,.07,.04),n=8) for i in range(3)]),
 towercake=lambda m:([(m.cyl(c,(0,0,.14+i*.25),r,.23,n=24),m.cyl('fffaf2',(0,0,.255+i*.25),r+.015,.05,n=24),[m.ball('fffaf2',(cos(a)*r,sin(a)*r,.21+i*.25),(.035,.035,.055),n=6) for a in [j*.45 for j in range(14)]]) for i,(c,r) in enumerate((('f6b3c6',.46),('fbe3ec',.34),('f6b3c6',.22)))]+[m.ball('e8323f',(cos(a)*.12,sin(a)*.12,.82),(.06,.06,.08),n=8) for a in(0,2.1,4.2)]+[mark(m,'heart',(0,0,.97),.7)]),
 bubble=lambda m:(m.cyl('fbfaf6',(0,0,.2),.34,.34,.48,n=24),m.cyl('e8919c',(0,0,.37),.49,.05,n=24),[m.ball('ffffff' if i%3 else 'd9f2fb',(cos(i*2.4)*.085*i**.5,sin(i*2.4)*.085*i**.5,.43+.06*(i%3)),.1+.03*(i%2),n=9) for i in range(20)],m.ball('ffd84a',(.08,-.12,.62),(.12,.09,.08),n=9),m.ball('ffd84a',(.14,-.13,.73),.065,n=8),m.ball('f08a3c',(.21,-.14,.72),(.035,.03,.015),n=5)),
 mask=lambda m:(jar(m,'b8a0e0','fbeed2'),m.ball('d9c8f5',(0,0,.8),(.2,.2,.1),n=12)),
 perfume=lambda m:(m.ball('f59ab5',(0,0,.32),(.34,.22,.32),n=14,m=8,smooth=False),m.cyl(GOLD,(0,0,.67),.09,.1,n=12),m.ball('ffd45a',(0,0,.8),.12,n=10),m.push((0,-.21,.34),(pi/2,0,0)),rosebud(m,(0,0,0),.1,'e84a6f'),m.pop()),
 scrub=lambda m:(m.cyl('c98f4e',(0,0,.2),.3,.36,.4,n=20),m.cyl('f0c98a',(0,0,.39),.37,.04,n=20),[m.ball('fbe6bf',(cos(i*2.4)*.07*i**.5,sin(i*2.4)*.07*i**.5,.43),.03,n=5,m=3) for i in range(22)],m.box('b98652',(.2,0,.6),(.07,.04,.5),rot=(0,.5,0),b=.02)),
 spaset=lambda m:(m.cyl('d9a05a',(0,0,.17),.4,.32,.5,n=20),ring(m,'b57a3a',(0,0,.33),.5,.05,n=24),m.push((-.2,.05,.3),k=.5),NEW['perfume'](m),m.pop(),m.push((.2,.05,.28),k=.6),NEW['mask'](m),m.pop(),cloth_roll(m,(0,-.2,.38),'fbf6ea')),
 fleecehat=lambda m:(m.ball('e9cfae',(0,0,.42),(.4,.36,.36),n=16,m=9,rough=.03),m.cyl('c98a5a',(0,0,.24),.42,.18,.41,n=20),m.ball('fbeedd',(0,0,.83),.15,n=11,rough=.06),[m.ball('e8505b',(cos(a)*.41,sin(a)*.37,.42),.045,n=6) for a in [j*.6-3.1 for j in range(6)]]),
 poncho=lambda m:(m.prism('c96a4a',[(-.5,.1),(.5,.1),(.16,.78),(-.16,.78)],-.14,.14),[m.box(c,(0,-.15,z),(w,.02,.07)) for c,z,w in(('fbeed2',.24,.84),('3d8c93',.36,.72),('f5c242',.48,.6))],m.ball('c96a4a',(0,0,.76),(.2,.17,.08),n=12),[m.box('fbeed2',(-.45+i*.1,-.1,.06),(.03,.02,.1)) for i in range(10)]),
 silkbow=lambda m:([m.ball('f59ac0',(s_*.27,0,.44),(.28,.13,.2),rot=(0,s_*.35,0),n=14,m=9) for s_ in(-1,1)],[m.ball('fbd0e2',(s_*.27,-.08,.46),(.17,.07,.1),rot=(0,s_*.35,0),n=10) for s_ in(-1,1)],m.ball('ffd45a',(0,-.09,.44),.1),[m.box('f07fae',(s_*.13,0,.18),(.14,.05,.38),rot=(0,s_*-.3,0),b=.02) for s_ in(-1,1)]),
 gown=lambda m:(m.prism('8a4a9f',[(-.44,.06),(.44,.06),(.18,.86),(-.18,.86)],-.12,.12),m.prism('a86abd',[(-.26,.1),(.26,.1),(.1,.8),(-.1,.8)],-.14,-.11),m.box(GOLD,(0,-.13,.1),(.86,.03,.05)),m.ball('fffaf0',(0,0,.86),(.25,.2,.09),n=12,rough=.05),m.push((0,-.14,.8),(pi/2,0,0)),rosebud(m,(0,0,0),.09,'e84a6f'),m.pop()),
 boots=lambda m:[(m.ball(c,(x,-.05,.17),(.16,.22,.16),n=12,m=8),m.cyl(c,(x,.03,.34),.13,.28,n=14),m.cyl('fbeedd',(x,.03,.47),.155,.1,n=14),[m.ball('fff6df',(x+dx,-.25,.17+dz),r,n=6) for dx,dz,r in((0,-.03,.04),(-.06,.05,.02),(0,.07,.02),(.06,.05,.02))]) for x,c in((-.24,'3d8c93'),(.24,'3d8c93'))],
 mintwater=lambda m:glass(m,'a8e6d0',lambda:[leaf2(m,(-.08+i*.07,-.1,.68),'4fae7a',i*.8,.9) for i in range(3)]),
 melonwater=lambda m:glass(m,'f58a94',lambda:m.prism('4f9a3c',[(cos(t)*.16-.2,sin(t)*.16+.74) for t in [pi+i*pi/8 for i in range(9)]],-.06,.0)),
 gingertea=lambda m:(MADE['tea'](m),m.ball('d9a86a',(.06,-.1,.55),(.11,.07,.06),n=8)),
 cocoshake=lambda m:(m.ball('7a4a2c',(0,0,.32),(.36,.36,.32),n=18,m=10,rough=.03),m.cyl('fffdf6',(0,0,.56),.24,.06,n=18),m.ball('fffdf6',(0,0,.62),(.2,.2,.09),n=12),m.cyl('e8505b',(.1,0,.82),.025,.5,rot=(0,.3,0),n=7),m.ball('f7a63f',(-.16,-.08,.7),(.1,.03,.1),n=10)),
 goldbroth=lambda m:(dish(m,'8a5a2c','ffc93f'),[m.ball(R.choice(['ffe28a','c98a52','7fb84e']),(cos(i*2.4)*.07*i**.5,sin(i*2.4)*.07*i**.5,.33),.055,n=7) for i in range(12)]),
 shelltag=lambda m:(ring(m,GOLD,(0,0,.86),.09,.025,(pi/2,0,0),12),m.push((0,0,.0),k=.95),[m.ball(['fbd3c0','f6b3a0'][i%2],(sin((i-3)*.38)*.24,0,.3+cos((i-3)*.38)*.2),(.085,.07,.28),rot=(0,(i-3)*.38,0),n=8,m=7) for i in range(7)],m.pop(),mark(m,'paw',(0,-.08,.42),.9)),
 charm=lambda m:(ring(m,GOLD,(0,0,.9),.08,.025,(pi/2,0,0),12),m.cyl(GOLD,(0,0,.44),.38,.12,rot=(pi/2,0,0),n=26),m.cyl('6fc8c0',(0,-.05,.44),.32,.06,rot=(pi/2,0,0),n=26),mark(m,'paw',(0,-.09,.44),1.5)),
 bellset=lambda m:[(m.ball(c,(x,y,z),r,n=14,m=9),m.box(tone(c,.4),(x,y-r*.95,z-.05),(r*.9,.03,.03)),m.ball(tone(c,.5),(x,y-r*.9,z-.1),r*.17,n=6)) for x,y,z,r,c in((-.24,.03,.24,.22,'f5c242'),(.24,.03,.24,.22,'c9d2d6'),(0,-.02,.6,.22,'f59ab5'))],
 tiara=lambda m:([m.cyl(GOLD,(0,0,.2),.42,.1,n=30)]+[m.cyl('ffd45a',(cos(a)*.41,sin(a)*.41,.25+h/2),.06,h,.01,n=8) for a,h in [(-pi/2+(i-3)*.42,.5-abs(i-3)*.09) for i in range(7)]]+[m.ball(['8fe3f2','f59ab5'][i%2],(cos(-pi/2+(i-3)*.42)*.42,sin(-pi/2+(i-3)*.42)*.42,.28+.5-abs(i-3)*.09),.05,n=8) for i in range(7)]),
 trophy=lambda m:(m.cyl('5a3a2c',(0,0,.1),.32,.2,n=18),m.cyl(GOLD,(0,0,.3),.07,.24,n=10),m.cyl('ffd45a',(0,0,.62),.16,.44,.38,n=24),[ring(m,GOLD,(s_*.42,0,.64),.14,.035,(pi/2,0,0),12) for s_ in(-1,1)],mark(m,'paw',(0,-.33,.66),1.1),m.ball('fff3c0',(0,0,.86),(.36,.36,.05),n=18)),
 goldbiscuit=lambda m:[bone(m,p,1.35,(pi/2,a,0)) for p,a in(((-.05,.1,.62),.3),((.05,0,.4),-.25),((0,-.1,.18),.1))]+[star(m,'ffd84a',.16,.06,.78),m.box('ffc93f',(0,-.17,.18),(.36,.03,.05))],
 goldbread=lambda m:(m.ball('e8a53c',(0,0,.28),(.48,.27,.24),n=18,m=10),[m.box('ffe08a',(-.24+i*.16,-.03,.49-.04*abs(i-1.5)),(.05,.34,.03),rot=(0,0,.4),b=.01) for i in range(4)],m.cyl('b98652',(0,0,.04),.52,.05,n=22)),
 mushpie=lambda m:(m.cyl('c9d2d6',(0,0,.1),.38,.18,.48,n=24),m.cyl('e0a55a',(0,0,.22),.47,.08,n=24),[m.box('f0c47a',(0,-.3+i*.15,.27),(.86-.14*abs(i-2),.06,.04)) for i in range(5)],[m.ball('d8543c',(cos(a)*.18,sin(a)*.18,.32),(.09,.09,.07),n=10) for a in(0,2.1,4.2)]),
 goldfeast=lambda m:(m.cyl('ffd45a',(0,0,.05),.55,.06,n=26),m.push((-.12,.05,.06),k=.7),NEW['salmonpot'](m),m.pop(),m.push((.24,-.1,.08),(0,0,.4),.6),NEW['goldbread'](m),m.pop(),star(m,'fff3c0',.13,.05,.66)),
 dreamcake=lambda m:([(m.cyl(c,(0,0,.14+i*.24),r,.22,n=24),m.cyl('ffd45a',(0,0,.25+i*.24),r+.012,.03,n=24)) for i,(c,r) in enumerate((('8fd0e0',.46),('b9a0e8',.36),('f59ab5',.26)))]+[rosebud(m,(cos(a)*.36,sin(a)*.36,.3),.07,['fffaf2','e84a6f'][i%2]) for i,a in enumerate([j*.785 for j in range(8)])]+[star(m,'ffd84a',.2,.07,.95)]))
def cloth_roll(m,p,c):m.cyl(c,p,.1,.4,rot=(0,pi/2,0),n=14);m.cyl(tone(c,.85),p,.05,.41,rot=(0,pi/2,0),n=10)
for _n,_f in NEW.items():g(_n)(_f)
# ------------------------------------------------------------------ workshops
def shop_(name,rc,kind,c,fn,signs):
 def _(m):
  slab(m);shed(m,rc=rc,kind=kind,c=c);m.box(PALE,(0,-.2,.5),(1.35,.42,.08),b=.02);m.box(tone(c,.85),(0,-.2,.24),(1.28,.36,.46),b=.03);fn(m);post_sign(m,signs);bunting_(m)
 S('w_'+name)(_)
def bunting_(m):[m.ball(['e8505b','f5c242','3d8c93','fbeed2'][i%4],(-.75+i*.215,-.56,1.12-.05*sin(i*pi/7)),(.05,.03,.06),n=6,m=4) for i in range(8)]
def mini(m,fn,p,k=.4):m.push(p,(0,0,0),k);fn(m);m.pop()
shop_('cannery','6b8f45','tile','c7a27c',lambda m:([mini(m,lambda q:shape_can(q,c,e),(x,-.2,.54),.36) for x,c,e in((-.45,'b8503c','bone'),(-.12,'3f86a8','fish'),(.2,'e0a63c','bone'))],pan(m,(.52,-.2,.5),.6)),'bone')
shop_('freezer','5aa9bd','slate','bfe3ea',lambda m:(m.box('f3fafb',(0,-.22,.66),(1.1,.5,.36),b=.05),m.box('9fdcec',(0,-.22,.85),(1.0,.4,.03)),[m.ball(c,(-.36+i*.24,-.22,.88),.11,n=10) for i,c in enumerate(('f6d8e0','fbe0b0','b9a0e8','bfeaf5'))],mini(m,NEW['berryice'],(.62,.35,1.0),.5)),'fish')
shop_('party','e8606a','tile','fbd9c0',lambda m:(mini(m,NEW['towercake'],(-.38,-.2,.54),.55),mini(m,NEW['pizza'],(.2,-.2,.5),.5),mini(m,NEW['pancake'],(.55,-.2,.54),.36)),'paw')
shop_('spa','b9a0e8','tile','e6daf5',lambda m:(m.push((-.2,-.25,.2),k=1.0),NEW['bubble'](m),m.pop(),mini(m,NEW['perfume'],(.5,-.2,.54),.4)),'heart')
shop_('atelier','a86abd','tile','f3dfc6',lambda m:(m.cyl(OAK,(-.42,-.15,.7),.04,.5,n=8),m.ball('f59ab5',(-.42,-.15,1.0),(.16,.13,.24),n=12),[m.cyl(c,(.1+i*.2,-.2,.62),.075,.16,n=12) for i,c in enumerate(('e8505b','3d8c93','f5c242'))],m.box('8a5636',(.55,.35,.8),(.5,.05,.5))),'heart')
shop_('juicebar','f7a63f','plank','d9f0d8',lambda m:(mini(m,NEW['melonwater'],(-.42,-.2,.54),.5),mini(m,NEW['mintwater'],(-.1,-.2,.54),.5),mini(m,NEW['cocoshake'],(.25,-.2,.54),.42),mini(m,NEW['melon'],(.62,-.3,.0),.6)),'paw')
shop_('jeweler','2f6f9a','slate','cfe0e6',lambda m:(m.box('24505f',(0,-.2,.58),(1.2,.36,.08),b=.02),mini(m,NEW['tiara'],(-.38,-.2,.62),.36),mini(m,NEW['charm'],(0,-.2,.62),.34),mini(m,NEW['shell'],(.38,-.2,.62),.34)),'fish')
shop_('goldoven','e0a62c','tile','f6e0a8',lambda m:(m.ball('dcae86',(-.3,.05,.66),(.42,.36,.36),n=14),m.cyl('6b3b2c',(-.3,-.28,.66),.15,.1,rot=(pi/2,0,0),n=12),m.cyl('ffb03c',(-.3,-.32,.64),.11,.05,rot=(pi/2,0,0),n=10),mini(m,NEW['goldbread'],(.35,-.2,.54),.5)),'bone')
@S('w_shell')
def _(m):
 m.ball('ecd9ae',(0,0,-.12),(1.35,1.2,.26),n=20,m=7,rough=.03);m.ball('8fd6de',(.2,.35,.02),(.75,.5,.1),n=16);[mini(m,NEW['shell'],(x,y,.08),k) for x,y,k in((-.6,-.3,.6),(.3,-.55,.45),(.8,.0,.35))];m.box(OAK,(-.75,.5,.4),(.06,.06,.8));crate(m,(-.5,.45,.05),.42,'f6b3a0');[tuft(m,(x,y,.08),1,n=5) for x,y in((.9,.7),(-1,.0),(.95,-.4))]
def alpaca(m,p,a,c,k=1):
 m.push(p,(0,0,a),k);m.ball(c,(0,0,.62),(.28,.42,.27),n=12,m=8,rough=.07);m.cyl(c,(0,-.36,.98),.11,.5,.1,rot=(.2,0,0),n=10);m.ball(c,(0,-.42,1.26),(.15,.18,.15),n=11,rough=.06);m.ball(tone(c,1.4),(0,-.56,1.22),(.08,.1,.07),n=9);m.ball(c,(0,-.36,1.38),.12,n=9,rough=.1)
 for x in(-1,1):
  m.ball(c,(x*.09,-.36,1.46),(.035,.03,.1),n=6);m.ball(INK,(x*.1,-.55,1.29),.022,n=6)
  for y in(-.26,.26):m.cyl(c,(x*.14,y,.22),.075,.46,.06,n=8);m.cyl(INK,(x*.14,y,.03),.06,.06,n=7)
 m.pop()
@S('w_alpaca')
def _(m):
 rail(m,(-1.4,-1.35),(1.4,-1.35));m.push((-.45,.75,0));shed(m,1.7,1.1,1.25,c='c98f4e',rc='b34a38');m.pop();[m.blade(HAY,(R.uniform(-1.2,.2),R.uniform(.4,1.1),0),.14,.025,.14,R.uniform(0,6)) for _ in range(40)];alpaca(m,(.5,-.45,0),.5,'f3e2c8');alpaca(m,(-.6,-.5,0),-.6,'c98a5a',.85);m.box(OAK,(1,.5,.2),(.7,.35,.28),b=.03)
@S('w_spring')
def _(m):
 [m.ball(R.choice([STONE,'8d8678','b8ad98']),(cos(a)*.7,sin(a)*.6+.2,.2+.2*(sin(a)>0)),(.36,.32,.34+.2*(sin(a)>0)),n=9,m=6,rough=.1) for a in [i*.75 for i in range(9)]];m.ball('8fd6de',(0,.05,.2),(.6,.48,.12),n=16);m.ball('d9f4f7',(0,.52,.62),(.14,.12,.42),n=10);[m.ball('ffffff',(cos(i*2)*.2,.3+sin(i*2)*.1,.3),.06,n=7) for i in range(5)];tuft(m,(.8,-.5,0),1.2);flower(m,(-.8,-.55,0),k=1.4);barrel(m,(.75,-.7,0),.9)
@S('w_silk')
def _(m):
 for x,y in((-.55,.3),(.45,.4)):
  m.cyl('8a6a48',(x,y,.4),.07,.8,.05,n=8);[m.ball(['7fbf6a','98d07c'][i%2],(x+cos(i*1.3)*.26,y+sin(i*1.3)*.2,.95+.12*(i%3)),.24,n=9,rough=.08) for i in range(7)];[m.ball('fdf6ec',(x+cos(i*1.9)*.3,y-.2+sin(i)*.08,.8+i*.06),(.05,.05,.085),n=8) for i in range(5)]
 m.box(OAK,(0,-.6,.3),(1.2,.4,.07),b=.02);[m.box(OAK,(x,-.6,.14),(.07,.3,.28)) for x in(-.5,.5)];mini(m,NEW['silk'],(-.25,-.6,.34),.5);[m.ball('fdf6ec',(.15+i*.14,-.6,.4),(.06,.06,.09),rot=(0,1.4,i),n=8) for i in range(3)]
# ------------------------------------------------------------------ bowls everyone shares: full and empty
def stand(m,c):m.cyl('c98f4e',(0,0,.05),.46,.1,n=22);m.cyl(c,(0,0,.17),.33,.18,.43,n=24);m.cyl(tone(c,1.25),(0,0,.265),.445,.04,n=24);m.cyl(tone(c,.55),(0,0,.272),.37,.03,n=24)
@S('w_dish')
def _(m):stand(m,'d8604a');m.ball('b5763a',(0,0,.26),(.36,.36,.12),n=16,m=6,rough=.05);[m.ball(R.choice(['a5673a','c98a4a','b5763a']),(cos(i*2.4)*.055*i**.5,sin(i*2.4)*.055*i**.5,.37-.005*i),.05,n=6,m=4) for i in range(26)];mark(m,'bone',(0,-.4,.16),.75)
@S('dish0')
def _(m):stand(m,'d8604a');[m.ball('b5763a',(x,y,.29),.03,n=5) for x,y in((.1,.05),(-.12,-.08))];mark(m,'bone',(0,-.4,.16),.75)
@S('w_tank')
def _(m):stand(m,'3f9ab0');m.cyl('8fe0ee',(0,0,.285),.375,.02,n=24);m.ball('dffaff',(-.12,-.1,.297),(.12,.05,.005),n=10);[ring(m,'c9f3fa',(.08,.05,.297),r,.006,n=18) for r in(.09,.18)];m.ball('5fc4dc',(0,-.4,.17),(.05,.04,.06),n=9)
@S('tank0')
def _(m):stand(m,'3f9ab0');m.ball('8fe0ee',(.05,.02,.285),(.1,.07,.006),n=9);m.ball('5fc4dc',(0,-.4,.17),(.05,.04,.06),n=9)
# ------------------------------------------------------------------ wild ground to clear
@S('wild0')
def _(m):m.cyl('8a6344',(0,0,.2),.36,.4,.3,n=12,jit=.12);m.cyl('dcb27c',(0,0,.405),.29,.02,n=16);[ring(m,'b98652',(0,0,.412),r,.008,n=16) for r in(.1,.19)];[m.ball('7a563a',(cos(a)*.42,sin(a)*.42,.05),(.16,.08,.08),rot=(0,0,a),n=7) for a in(0,1.3,2.7,4,5.2)];m.ball(MOSS,(-.2,.1,.38),(.14,.12,.05),n=8);m.cyl('d8543c',(.34,-.2,.16),.09,.05,.02,n=10)
@S('wild1')
def _(m):[m.ball(c,p,r,n=10,m=7,rough=.13,jit=.1) for c,p,r in((STONE,(0,0,.28),(.42,.38,.34)),('8d8678',(.3,-.18,.14),(.2,.19,.17)),('b8ad98',(-.32,-.2,.11),(.16,.15,.13)))];m.ball(MOSS,(-.06,.05,.56),(.24,.2,.07),n=9,rough=.1);tuft(m,(.3,.25,0),1)
@S('wild2')
def _(m):bush(m,(0,0,0),1.25,'4a7a3a',n=8);[m.rope('6b4a2c',(cos(a)*.1,sin(a)*.1,.4),(cos(a)*.52,sin(a)*.5,.03),-.18,.018) for a in [i*.9 for i in range(7)]];[m.ball('7a3f8f',(cos(a)*.36,sin(a)*.36,.3+.1*(i%3)),.045,n=6) for i,a in enumerate([j*.8 for j in range(9)])]
@S('wild3')
def _(m):m.cyl('8a6344',(0,0,.17),.17,1.0,.15,rot=(pi/2,0,.5),n=11,jit=.14);m.cyl('dcb27c',(.245,-.44,.17),.15,.02,rot=(pi/2,0,.5),n=14);[m.cyl('7a563a',(x,y,.36),.04,.26,.02,rot=(.4,.3,0),n=6) for x,y in((-.1,.15),(.08,-.1))];m.ball(MOSS,(-.08,.12,.32),(.12,.26,.05),rot=(0,0,.5),n=9);tuft(m,(-.35,-.25,0),1);[m.ball('fbeed2',(.3,.15+i*.1,.05),.05,n=7) for i in range(2)]
@S('wild4')
def _(m):[m.blade(R.choice(['8aa84a','a9b45a','6f9440']),(R.uniform(-.35,.35),R.uniform(-.35,.35),0),R.uniform(.5,.95),.035,R.uniform(.05,.25),R.uniform(0,6.3)) for _ in range(46)];[m.ball('c78fd8',(x,y,.7),(.05,.05,.07),n=7) for x,y in((-.2,.1),(.15,-.15),(.05,.25))]
@S('wild5')
def _(m):
 m.cyl('8a6a50',(0,0,.55),.1,1.1,.06,rot=(.05,.08,0),n=9);[m.cyl('8a6a50',(cos(a)*.18,sin(a)*.18,.8+.1*i),.035,.5,.015,rot=(-sin(a)*.8,cos(a)*.8,0),n=6) for i,a in enumerate((0,1.6,3.1,4.6))];[m.ball('6a5240',(cos(a)*.2,sin(a)*.2,.04),(.14,.06,.05),rot=(0,0,a),n=6) for a in(0,2,4)];m.ball(MOSS,(.04,0,.3),(.1,.1,.12),n=7)
# ------------------------------------------------------------------ the main house, twelve steps
HQ=[None,
 dict(c='c23f33',rf='turf'),dict(c='c9483a',rf='tile',rc='d9694a'),dict(c='d3683f',rf='tile',rc='a8433a',wing=1),dict(c='e8a53c',rf='tile',rc='b34a38',wing=1,floors=2),
 dict(c='f3e6c8',rf='tile',rc='c9573f',wing=2,floors=2),dict(c='cfe3e0',rf='slate',rc='3f7f93',wing=2,floors=2,glass=1),dict(c='f6ead2',rf='slate',rc='44707f',wing=2,floors=2,glass=1,tower=1),dict(c='f3d8c0',rf='tile',rc='a8433a',wing=2,floors=3,glass=1,tower=1),
 dict(c='e9ecee',rf='slate',rc='3a5f8a',wing=2,floors=3,glass=1,tower=2),dict(c='fbeec4',rf='tile',rc='e0a62c',wing=2,floors=3,glass=1,tower=2,gold=1),dict(c='f6e3f0',rf='slate',rc='8a5ab0',wing=2,floors=3,glass=1,tower=2,gold=1,flags=1),dict(c='ffffff',rf='slate',rc='2f9a9f',wing=2,floors=3,glass=1,tower=2,gold=1,flags=1,crown=1)]
def turret(m,x,y,h,c,rc,gold):
 m.cyl('8d8678',(x,y,.15),.5,.3,n=16);m.cyl(c,(x,y,h/2+.2),.43,h,n=18,jit=.02)
 for z in(h*.42,h*.8):
  m.cyl(CREAM,(x,y,z+.42),.46,.06,n=18)
  for a in(-pi/2,-pi/2-.9,-pi/2+.9):m.push((x+cos(a)*.42,y+sin(a)*.42,z+.1),(0,0,a+pi/2));m.box(CREAM,(0,-.0,0),(.26,.07,.4),b=.03);m.box(GLASS,(0,-.03,0),(.17,.06,.3));m.pop()
 m.cyl(CREAM,(x,y,h+.22),.52,.12,n=18);m.cyl(rc,(x,y,h+.78),.6,1.05,.02,n=18,jit=.05);[m.cyl(tone(rc,.88),(x,y,h+.45+i*.28),.55-i*.14,.03,n=18) for i in range(3)]
 m.ball(GOLD,(x,y,h+1.36),.09,n=9)
 if gold:star(m,'ffd84a',.17,.05,h+1.55) if x==0 else m.cyl(GOLD,(x,y,h+1.5),.03,.25,n=6)
def main_house(m,n):
 p=HQ[n];f=p.get('floors',1);h=1.55+.95*(f-1);c=p['c'];rc=p.get('rc','c9573f')
 if p.get('wing'):
  for s_ in((-1,1) if p['wing']>1 else(1,)):m.push((s_*1.12,.25,0));footing(m,1.5,1.9);q=curve(.72,.75,.18,'gable');walls(m,1.4,1.8,.28,1.15+.5*(f>2),'boards',tone(c,.94),CREAM,q);roof(m,1.4,1.8,1.43+.5*(f>2),.75,p['rf'],rc,.18,over=.18);window(m,0,1.05,-.94,.5,.6,CREAM);f>2 and window(m,0,1.72,-.94,.4,.4,CREAM,box=False);m.pop()
 w=3.4 if not p.get('wing') else 2.35
 top=house(m,w,2.6,h,1.35+.06*f,c=c,rf=p['rf'],rc=rc,dc=SEA if n<9 else '8a4a9f',sign='paw' if n<4 else None,porch=n<3,wins=(-1.02,1.02) if w>3 else(-.74,.74),chim=n>1,loft=True,side=not p.get('wing'))
 for i in range(1,f):
  z=.28+.86+.95*i;[window(m,x,z,-1.34,.46,.58,CREAM,box=i==1) for x in(-.74,0,.74)];m.box(CREAM,(0,-1.34,z-.52),(w+.08,.1,.07))
 if n<4:
  m.box(OAK,(0,0,top+1.65),(.46,.46,.34),b=.03);m.cyl(GOLD,(0,0,top+1.98),.1,.24,.18,rot=(pi,0,0),n=12);[m.box(CREAM,(i*.2,j*.2,top+1.95),(.05,.05,.44)) for i in(-1,1) for j in(-1,1)];m.cyl(NAVY,(0,0,top+2.3),.44,.36,.02,n=4,rot=(0,0,pi/4));m.ball(GOLD,(0,0,top+2.52),.07)
 if n>=4:
  # Balcony over the door with a golden paw.
  m.box(CREAM,(0,-1.66,1.78),(1.15,.62,.1),b=.02);[m.cyl(CREAM,(x,-1.92,.95),.055,1.6,n=9) for x in(-.5,.5)];[m.box(CREAM,(-.52+i*.13,-1.93,1.98),(.035,.035,.32)) for i in range(9)];m.box(GOLD if p.get('gold') else CREAM,(0,-1.93,2.15),(1.16,.07,.06),b=.01);m.push((0,-1.99,1.76),k=.8);plate(m,(0,0,0),1);m.pop()
 if p.get('glass'):
  m.push((-1.35,-1.25,0));m.box('8d8678',(0,0,.12),(1.0,.8,.24),b=.02);m.box('bfe9ea',(0,0,.68),(.92,.72,.9));[m.box(CREAM,(x,-.37,.68),(.05,.05,.92)) for x in(-.46,-.15,.15,.46)];[m.box(CREAM,(0,-.38,z),(.96,.05,.05)) for z in(.28,.7,1.12)];m.prism('a8dfe2',[(-.52,1.14),(.52,1.14),(0,1.5)],-.4,.4);m.box(CREAM,(0,0,1.5),(.07,.84,.06));[m.ball('6fae4a',(x,-.1,.42),.14,n=8,rough=.1) for x in(-.25,.05,.28)];m.pop()
 for i in range(p.get('tower',0)):turret(m,(1.5,-1.5)[i],1.05 if i else .95,2.7+.5*(n>8)+.35*i,c,rc,p.get('gold'))
 if p.get('flags'):
  for s_ in(-1,1):m.cyl(CREAM,(s_*.95,-1.62,1.1),.028,2.1,n=6);m.box(['e8505b','f5c242'][s_>0],(s_*.95+.21,-1.62,1.95),(.4,.02,.26),rot=(0,0,.12));m.ball(GOLD,(s_*.95,-1.62,2.18),.05)
 if p.get('crown'):
  m.push((0,-1.45,top+.72));mark(m,'heart',(0,-.1,0),2.1);m.pop();[m.ball('ffd84a',(cos(a)*.62,-1.5,top+.75+sin(a)*.62),.05,n=6) for a in [i*pi/8 for i in range(17)]]
 corner(m,-1.9,-1.6);corner(m,1.9,-1.6)
 if n>4:
  for x in(-.62,.62):m.cyl('b5654a',(x,-1.72,.18),.13,.32,.18,n=12);m.ball('4f8a3c',(x,-1.72,.52),.24,n=11,rough=.05);[m.ball(['f59ab5','fffaf0'][i%2],(x+cos(i)*.2,-1.72+sin(i)*.2,.52+.14*sin(i*2)),.045,n=6) for i in range(9)]
for _i in range(1,13):S(f'hq{_i:02d}')(lambda m,n=_i:main_house(m,n))
# ------------------------------------------------------------------ trees and flowers in many colours
def blossom_tree(m,cols,trunk='7d5a48',petals=True,k=1,weep=False,spots=None):
 dark,mid,light,shine=cols
 m.cyl(trunk,(0,0,.5*k),.15*k,1.0*k,.1*k,rot=(.03,.05,0),n=9,jit=.1);[m.cyl(trunk,(cos(a)*.22*k,sin(a)*.22*k,1.08*k),.06*k,.62*k,.035*k,rot=(-sin(a)*.7,cos(a)*.7,0),n=7) for a in(.4,2.5,4.4)]
 for i in range(17):
  a=i*2.4;r=.62*k*(i/17)**.5;z=1.42*k+.44*k*cos(r/k*1.7)*(1 if i%3 else .75);c=dark if i%4==0 else mid if i%2 else light
  m.ball(c,(cos(a)*r,sin(a)*r,z-(.12*k if i>11 else 0)),(.34*k,.34*k,.28*k),n=10,m=7,rough=.1,jit=.08)
 # Clusters of small flowers catch the light on the sunny side.
 for i in range(46):
  a=i*2.399;t=i/46;r=.86*k*sin(.35+t*1.35);z=1.36*k+.62*k*cos(.2+t*1.55);q=(cos(a)*r,sin(a)*r,z)
  c=shine if i%3==0 else light if i%3==1 else mid
  for j in range(3):b=a+j*2.1;m.ball(c,(q[0]+cos(b)*.045*k,q[1]+sin(b)*.045*k,q[2]+.02*j),(.05*k,.05*k,.035*k),n=5,m=3,jit=.05)
  if spots and i%5==0:m.ball(spots,(q[0]*1.03,q[1]*1.03,q[2]),.028*k,n=5,m=3)
 if weep:
  for i in range(15):a=i*.419;r=.78*k;[m.ball([mid,light,shine][j%3],(cos(a)*(r+.02*j),sin(a)*(r+.02*j),(1.32-.13*j)*k),(.055*k,.055*k,.075*k),n=6,m=4) for j in range(5+i%3)]
 if petals:[m.ball(R.choice([mid,light,shine]),(cos(a)*r,sin(a)*r,.015),(.045,.03,.008),rot=(0,0,a),n=5,m=3) for a,r in [(R.uniform(0,6.3),R.uniform(.25,.95)) for _ in range(30)]]
TREES={ # dark, middle, light, shine, extra
 'bubblegum':(('e8609f','f78fc0','ffb7d8','ffe3f1'),dict(spots='ffd84a')),'peachtree':(('ef8a5f','fbb08a','ffd2b3','fff0dd'),dict(spots='e8505b')),'lilactree':(('8f6fd0','b59ae8','d5c3f7','f3ecff'),{}),
 'snowcherry':(('e6d3dc','f8eef0','ffffff','fff6d8'),dict(spots='f7b6c9')),'wisteria':(('6f62c8','9488e6','b9b2f7','e6e3ff'),dict(weep=True)),'pinkwillow':(('e0708f','f497b0','ffc0cf','ffe6ea'),dict(weep=True)),
 'lemontree':(('4f9a4a','7cbf55','a9dc78','ffe34a'),dict(spots='ffd21f',petals=False)),'mintmaple':(('3fa88c','6fcfae','a5ecd0','e3fff2'),{}),'sunsetmaple':(('d8442f','f27a35','ffae3f','ffe07a'),{}),
 'rubymaple':(('9c1f3a','cf3650','f0667a','ffb3b8'),{}),'bluejacaranda':(('4a6fd8','7598f2','a6c0ff','e2ebff'),{}),'goldenrain':(('d99a1c','f7c234','ffe06a','fff6c2'),dict(weep=True)),
 'rainbowtree':(('ff7fa8','ffc35a','8fe0b5','9fc0ff'),dict(spots='ffffff')),'moontree':(('5a5fb0','8f98e0','c9d4ff','ffffff'),dict(spots='fff3a0'))}
for _k,(_c,_o) in TREES.items():item(_k)(lambda m,c=_c,o=_o:blossom_tree(m,c,**o))
def flowerbox(m,cols,shape):
 m.box('8a5a3a',(0,0,.1),(1.86,.84,.2),b=.05);m.box('a87447',(0,0,.17),(1.92,.9,.07),b=.03);m.box(SOIL,(0,0,.2),(1.72,.7,.04))
 for i in range(5):
  for j in range(3):
   x=-.7+i*.35+(j%2)*.09+R.uniform(-.03,.03);y=-.24+j*.24;c=cols[(i+j)%len(cols)];h=.3+.1*j+R.uniform(-.03,.05);m.cyl(LEAF,(x,y,.2+h/2),.013,h,n=4);tuft(m,(x,y,.2),.85,R.choice(['6fae4a','5b9a3e']),4);q=(x,y,.2+h)
   if shape=='tulip':[m.ball(c if k%2 else tone(c,1.25),(x+cos(k*1.05)*.035,y+sin(k*1.05)*.035,q[2]+.05),(.045,.045,.085),n=7,m=6) for k in range(6)]
   elif shape=='daisy':[m.ball(c,(x+cos(k*.785)*.075,y+sin(k*.785)*.075,q[2]),(.05,.05,.02),n=6,m=3) for k in range(8)];m.ball('ffd23f',(x,y,q[2]+.02),.042,n=8);m.ball(tone(c,1.4),(x,y,q[2]+.005),(.07,.07,.012),n=8)
   elif shape=='rose':rosebud(m,(x,y,q[2]+.03),.095,c)
   elif shape=='globe':[m.ball(c if k%3 else tone(c,1.4),(x+cos(k*2.4)*.028*k**.5,y+sin(k*2.4)*.028*k**.5,q[2]+.09-.012*k),.045,n=5,m=4) for k in range(13)]
   elif shape=='spire':[m.ball(c if k%2 else tone(c,1.3),(x+cos(k*2.4)*.04*(1-k/11),y+sin(k*2.4)*.04*(1-k/11),q[2]-.08+k*.04),(.04,.04,.035),n=5,m=4) for k in range(10)]
   elif shape=='poppy':[m.ball(c if k%2 else tone(c,1.2),(x+cos(k*1.57)*.055,y+sin(k*1.57)*.055,q[2]+.02),(.075,.075,.045),rot=(sin(k*1.57)*.6,-cos(k*1.57)*.6,0),n=7,m=4) for k in range(4)];m.ball('2d2a33',(x,y,q[2]+.05),.028,n=7)
BEDS_={'bubbletulips':(['f77fb5','ffb3d3','fff0f7'],'tulip'),'sunsettulips':(['f2553d','ff9a3d','ffd34a'],'tulip'),'icetulips':(['8fc4ff','c9e4ff','ffffff'],'tulip'),'peonies':(['f59ab5','fbd0dc','e8608a'],'rose'),
 'whiteroses':(['fffaf2','fbead6'],'rose'),'redroses':(['d8283f','f0465a'],'rose'),'bluehydrangea':(['6f8ff0','9fb6ff','b9a5f5'],'globe'),'pinkhydrangea':(['f28ab8','fbb8d6','c99af0'],'globe'),
 'foxgloves':(['c75fc0','f39ad8','fbe3f5'],'spire'),'bluebells':(['5a6fe0','8f9ff7'],'spire'),'poppies':(['ef3f2f','ff7a52'],'poppy'),'daisies':(['ffffff','fff3d6'],'daisy'),'cosmos':(['f56fa5','ffc1dc','c05ad0'],'daisy'),
 'moonflowers':(['bfe6ff','e6d9ff','fffbd0'],'globe'),'goldroses':(['ffc21f','ffe38a'],'rose'),'rainbowbed':(['f0465a','ffb03f','ffe34a','6fcf7a','6f9ff5','c08af0'],'daisy')}
for _k,(_c,_s) in BEDS_.items():item(_k)(lambda m,c=_c,s=_s:flowerbox(m,c,s))
# ------------------------------------------------------------------ toys
def y(name):return S('y_'+name,ground=False,dark=.6)
def stick(m,a,b,c='b98652',r=.025):m.rope(c,a,b,0,r)
TOY=dict(
 tennis=lambda m:(m.ball('d7ee3f',(0,0,.42),.4,n=22,m=14,rough=.012),ring(m,'fffdf0',(.23,-.06,.42),.325,.02,(0,1.25,.25),34),ring(m,'fffdf0',(-.23,-.06,.42),.325,.02,(0,-1.25,-.25),34)),
 feather=lambda m:(stick(m,(.38,0,.02),(-.2,0,.72)),[(m.push((-.24+i*.07,-.03*i,.66),(0,-.9+i*.45,0)),m.ball(c,(0,0,.18),(.075,.02,.22),n=9,m=8),m.box('fffaf0',(0,-.022,.16),(.012,.01,.36)),m.pop()) for i,c in enumerate(('e8505b','f5c242','4fb0e8','7cc242'))],m.ball(GOLD,(-.2,0,.68),.06,n=8)),
 squeak=lambda m:(bone(m,(0,0,.42),2.3,(pi/2,.35,0)),mark(m,'heart',(0,-.17,.42),.6)),
 bellball=lambda m:([ring(m,c,(0,0,.4),.37,.035,r,26) for c,r in(('f59ab5',(0,0,0)),('4fb0e8',(pi/2,0,0)),('ffd23f',(pi/2,0,pi/2)),('7cc242',(pi/2,0,.8)),('a878d8',(pi/2,0,-.8)))],m.ball(GOLD,(0,0,.36),.16,n=12)),
 tugknot=lambda m:([m.ball(['4fb0e8','fbf6ea'][i%2],(-.36+i*.06,-.02*(i%2),.42+sin(i*.5)*.05),(.08,.11,.11),n=9,m=6) for i in range(13)],[m.ball('4fb0e8',(s_*.42,0,.43),.16,n=10) for s_ in(-1,1)],[m.blade('fbf6ea',(s_*.5,0,.43),.2,.03,.2,a if s_>0 else pi+a) for s_ in(-1,1) for a in(-.7,-.2,.3,.8)]),
 plushmouse=lambda m:(m.ball('9fb4c9',(0,0,.28),(.44,.27,.28),n=16,m=10,rough=.02),[(m.ball('9fb4c9',(-.24,s_*.2,.52),(.05,.14,.14),n=9),m.ball('f7bccb',(-.27,s_*.2,.52),(.04,.1,.1),n=8)) for s_ in(-1,1)],m.ball('f2919b',(-.45,0,.27),.055),[m.ball(INK,(-.34,s_*.17,.36),.035) for s_ in(-1,1)],m.rope('f2919b',(.4,0,.2),(.64,-.1,.6),-.05,.03),m.box('e8505b',(.05,-.26,.3),(.12,.02,.12))),
 frisbee=lambda m:(m.push((0,0,.45),(.85,0,0)),m.cyl('e8505b',(0,0,0),.46,.07,n=30),ring(m,'c93a48',(0,0,0),.46,.045,n=32),m.cyl('ff8a78',(0,0,.04),.32,.02,n=26),mark(m,'paw',(0,0,.0),.01),m.push((0,0,.06),(-pi/2,0,0)),mark(m,'paw',(0,0,0),1.35),m.pop(),m.pop()),
 laser=lambda m:(m.push((-.15,0,.6),(0,-.8,0)),m.cyl('5a6e78',(0,0,0),.1,.62,n=14),m.cyl(GOLD,(0,0,.32),.11,.06,n=14),m.ball('e8505b',(0,-.1,-.02),.04),m.pop(),m.ball('ff3b4a',(.32,-.08,.12),(.15,.15,.03),n=14),m.ball('ffb3ba',(.32,-.09,.14),(.07,.07,.03),n=10),*[m.ball('ff7a85',(.05+i*.07,0,.42-i*.075),.02,n=5) for i in range(4)]),
 duck=lambda m:(m.ball('ffd23f',(0,.02,.26),(.36,.3,.26),n=16,m=10),m.ball('ffd23f',(-.14,-.02,.62),.23,n=14,m=10),m.ball('f5862c',(-.38,-.05,.58),(.12,.1,.045),n=9),[m.ball(INK,(-.27,s_*.14-.03,.68),.032) for s_ in(-1,1)],m.ball('ffbe1f',(.12,-.26,.3),(.19,.06,.13),n=10),m.ball('ffd23f',(.36,.02,.38),(.1,.1,.12),n=8)),
 springy=lambda m:([ring(m,c,(-.36+i*.09,0,.4+.1*sin(i*.39)),.24,.036,(0,pi/2,0),22) for i,c in enumerate(('f59ab5','f77fb5','ffb03f','ffd23f','a9dc78','7cc242','4fb0e8','6f9ff5','a878d8'))],[m.ball('ffd23f',(s_*.47,0,.4),.075,n=9) for s_ in(-1,1)]),
 foxplush=lambda m:(m.ball('f0803a',(0,0,.26),(.25,.2,.27),n=14,m=9),m.ball('fff3e0',(0,-.13,.24),(.15,.1,.18),n=10),m.ball('f0803a',(0,-.03,.66),(.26,.22,.22),n=14,m=9),m.ball('fff3e0',(0,-.17,.6),(.16,.12,.1),n=10),m.ball(INK,(0,-.28,.63),.035),[(m.cyl('f0803a',(s_*.17,0,.86),.09,.2,.01,n=8),m.ball(INK,(s_*.1,-.22,.7),.028),m.ball('f0803a',(s_*.17,-.14,.06),(.09,.12,.07),n=8)) for s_ in(-1,1)],m.ball('f0803a',(.32,.05,.22),(.2,.11,.12),rot=(0,-.5,0),n=9),m.ball('fff3e0',(.46,.05,.32),.09,n=8)),
 tunneltoy=lambda m:(m.push((0,0,.34),(0,pi/2-.25,.45)),[m.cyl(['f59ab5','fbeed2'][i%2],(0,0,-.42+i*.14),.33,.14,n=22) for i in range(7)],ring(m,'e8608a',(0,0,.46),.33,.04,n=24),m.cyl('5a3a4a',(0,0,.462),.3,.02,n=22),m.pop()),
 snufflemat=lambda m:(m.push((0,0,.35),(.75,0,0)),m.box('5b9a5e',(0,0,0),(.92,.72,.06),b=.03),[m.blade(R.choice(['e8505b','f5c242','8fd06a','4fb0e8','c78fd8']),(-.4+i%9*.1,-.3+i//9*.1,.03),.13,.035,.05,R.uniform(0,6)) for i in range(63)],m.pop()),
 fishflop=lambda m:(m.push((0,0,.3),(0,-.35,0)),fish(m,(0,0,0),1.9,0,'f08a70'),m.pop(),m.ball('fff',(0,0,0),.001) if 0 else None),
 ring=lambda m:(ring(m,'3d8c93',(0,0,.45),.33,.11,(pi/2,0,0),30),ring(m,'8fd6d0',(0,-.09,.45),.33,.035,(pi/2,0,0),30)),
 yarnball=lambda m:(m.ball('f07fae',(0,0,.38),.37,n=20,m=13),[ring(m,'ffb3d3',(0,0,.38),.372,.018,(R.uniform(0,3),R.uniform(0,3),R.uniform(0,3)),30) for _ in range(11)],m.rope('f07fae',(.3,-.1,.14),(.62,-.25,.03),.05,.022)),
 treatball=lambda m:(m.ball('6fc8c0',(0,0,.42),.4,n=22,m=14),m.cyl('24505f',(-.1,-.38,.5),.1,.05,rot=(pi/2,0,0),n=16),[m.cyl('e8505b',(cos(a)*.3,-.27,.42+sin(a)*.3),.05,.03,rot=(pi/2,0,0),n=10) for a in(0,1.6,3.6,4.9)],[bone(m,(.32+i*.05,-.35,.06+i*.1),.3,(pi/2,i,0)) for i in range(2)]),
 octopus=lambda m:(m.ball('f58a6c',(0,0,.6),(.27,.25,.29),n=16,m=10),[m.ball(INK,(s_*.09,-.235,.62),.035) for s_ in(-1,1)],[[m.ball(['f58a6c','fbd0bd'][j%2],(cos(a)*(.16+j*.07),sin(a)*(.14+j*.06),.36-j*.075+.02*(j>3)),.065,n=7) for j in range(5)] for a in [i*.785 for i in range(8)]]),
 butterflytoy=lambda m:(m.cyl('c98f4e',(0,0,.05),.32,.1,n=20),m.rope('9fb0b8',(0,0,.1),(.12,0,.66),-.05,.014),m.push((.12,-.02,.72),(0,.3,0)),[(m.ball('4fb0e8',(s_*.17,0,.08),(.17,.03,.14),rot=(0,s_*-.5,0),n=11),m.ball('b9e2fb',(s_*.17,-.025,.08),(.09,.02,.07),n=9),m.ball('a878d8',(s_*.13,0,-.1),(.11,.03,.1),n=9)) for s_ in(-1,1)],m.ball(INK,(0,-.01,0),(.035,.035,.16),n=8),m.pop()),
 bubbles=lambda m:(m.box('4fb0e8',(0,0,.22),(.5,.36,.4),b=.08),m.cyl('ffd23f',(0,-.19,.26),.14,.05,rot=(pi/2,0,0),n=18),m.cyl('24505f',(0,-.21,.26),.09,.05,rot=(pi/2,0,0),n=16),[(m.ball(c,p,r,n=14,m=10),m.ball('ffffff',(p[0]-r*.35,p[1]-r*.8,p[2]+r*.4),r*.2,n=6)) for c,p,r in(('c9f0fb',(-.24,-.1,.6),.15),('f3d5f7',(.2,-.05,.68),.19),('d5f7dc',(-.05,0,.9),.11),('fbeec4',(.38,0,.42),.09))]),
 dino=lambda m:(m.ball('6fc46a',(0,0,.36),(.3,.2,.24),n=14,m=9),m.cyl('6fc46a',(-.24,0,.62),.12,.4,.09,rot=(0,-.4,0),n=10),m.ball('6fc46a',(-.36,0,.82),(.17,.13,.12),n=12),m.cyl('6fc46a',(.38,0,.26),.14,.5,.02,rot=(0,1.25,0),n=9),[m.cyl('f5a53c',(-.24+i*.12,0,.7-.045*i+(.08 if i==0 else 0)-.03*(i>3)),.06,.14,.01,n=6) for i in range(5)],[m.cyl('5bb055',(x,s_*.12,.1),.075,.2,n=8) for x in(-.13,.17) for s_ in(-1,1)],[m.ball(INK,(-.42,s_*.1,.86),.026) for s_ in(-1,1)]),
 robotmouse=lambda m:(m.box('b5c4ca',(0,0,.28),(.66,.38,.32),b=.12),m.cyl('b5c4ca',(-.38,0,.26),.17,.2,.05,rot=(0,-pi/2,0),n=12),[(m.cyl('4fb0e8',(-.18,s_*.17,.52),.12,.04,rot=(pi/2,0,0),n=16),m.ball('ff5a5a',(-.3,s_*.15,.36),.035),m.cyl(INK,(.0,s_*.2,.12),.12,.06,rot=(pi/2,0,0),n=14)) for s_ in(-1,1)],m.rope('5a6e78',(.33,0,.3),(.55,0,.75),-.05,.018),m.ball('ffd23f',(.55,0,.77),.05)),
 football=lambda m:(m.ball('fdfdfa',(0,0,.42),.4,n=24,m=15),[m.cyl('2d3138',(cos(a)*cos(b)*.375,-abs(sin(a)*cos(b))*.375 if 0 else sin(a)*cos(b)*.375,.42+sin(b)*.375),.12,.05,rot=(0,pi/2-b,a),n=5) for a,b in((-pi/2,.1),(-pi/2-1.15,.45),(-pi/2+1.15,.45),(-pi/2-.7,-.65),(-pi/2+.7,-.65),(-pi/2,1.25),(.6,0),(2.5,0))]),
 puzzlebox=lambda m:(m.box('a5673a',(0,0,.24),(.8,.5,.42),b=.04),m.cyl('b97a45',(0,0,.45),.25,.8,rot=(0,pi/2,0),n=18),[m.box(GOLD,(x,0,.34),(.07,.54,.66),b=.02) for x in(-.28,.28)],m.box(GOLD,(0,-.26,.44),(.16,.04,.18),b=.02),[m.cyl(c,(-.0+x,-.265,.18),.05,.03,rot=(pi/2,0,0),n=12) for x,c in((-.14,'e8505b'),(.14,'4fb0e8'))]),
 sprinklertoy=lambda m:(ring(m,'4fb0e8',(0,0,.14),.42,.09,n=28),m.cyl('8fd9ee',(0,0,.1),.4,.04,n=24),[(m.rope('bfeefa',(cos(a)*.4,sin(a)*.4,.2),(cos(a)*.12,sin(a)*.12,.34),-.45,.022),m.ball('e6fbff',(cos(a)*.22,sin(a)*.22,.62),.035)) for a in [i*.785 for i in range(8)]]),
 trackball=lambda m:([(m.cyl(c,(0,0,.08+i*.24),.44-.08*i,.1,n=26),ring(m,tone(c,1.25),(0,0,.13+i*.24),.41-.08*i,.03,n=26),m.ball(b,(cos(i*2+4)*(.33-.07*i),sin(i*2+4)*(.33-.07*i),.19+i*.24),.075,n=10)) for i,(c,b) in enumerate((('7cc242','e8505b'),('4fb0e8','ffd23f'),('f59ab5','7cc242')))],m.ball('ffd23f',(0,0,.78),.09)),
 kong=lambda m:([m.ball('e0402f',(0,0,.2+i*.22),(r,r,.17),n=18,m=10) for i,r in enumerate((.32,.27,.2))],m.cyl('7a1f18',(0,0,.8),.09,.05,n=14),m.ball('e0a55a',(.03,-.02,.84),(.08,.07,.06),n=8)),
 kicker=lambda m:(m.push((0,0,.42),(0,.5,0)),m.box('8a6fd8',(0,0,0),(.34,.26,.86),b=.12),[star(m,'ffe07a',.09,.03,z) for z in()],mark(m,'fish',(0,-.15,.18),.8),mark(m,'fish',(0,-.15,-.18),.8),m.pop(),[m.blade('ffb3d3',(.26+i*.03,0,.8),.16,.03,.1,i) for i in range(5)]),
 moonball=lambda m:(m.ball('fff3b0',(0,0,.44),.4,n=22,m=14),[m.ball('f5dc7a',(cos(a)*r,-.33,.44+sin(a)*r),(s_,.06,s_),n=10) for a,r,s_ in((.6,.2,.08),(2.6,.22,.1),(4.6,.2,.06))],[star(m,'fffbe0',.1,.04,z) if 0 else m.ball('ffffff',(x,-.1,z),.035,n=6) for x,z in((-.44,.84),(.45,.78),(.46,.12))]),
 dragon=lambda m:([m.ball(['a878d8','c9a5f2'][i%2],(-.3+i*.075,0,.34+sin(i*.9)*.13),(.11,.12,.12),n=10) for i in range(10)],m.ball('a878d8',(-.4,-.02,.52),(.19,.16,.15),n=12),[(m.cyl('ffd23f',(-.34,s_*.09,.7),.035,.16,.005,n=6),m.ball(INK,(-.48,s_*.11,.57),.026),m.ball('f59ab5',(-.02,s_*.22,.58),(.16,.02,.14),rot=(s_*.5,.4,0),n=10)) for s_ in(-1,1)],[m.ball('fff3b0',(x,-.2,z),.025,n=5) for x,z in((-.1,.25),(.1,.55),(.3,.3))]),
 ufo=lambda m:(m.ball('b5c4ca',(0,0,.42),(.48,.48,.13),n=26,m=9),m.ball('9ff0d0',(0,0,.52),(.23,.23,.23),n=16,m=10),[m.ball(['ff5a7a','ffd23f','7cff9a'][i%3],(cos(i*.785)*.42,sin(i*.785)*.42,.4),.05,n=8) for i in range(8)],m.cyl('d9fff0',(0,0,.16),.3,.3,.12,n=18)))
for _n,_f in TOY.items():y(_n)(_f)
# ------------------------------------------------------------------ clothes. Head pieces fit a head of radius 1 around the origin,
# neck pieces a neck of radius 1; the game scales them to each breed. Body pieces are painted on the coat and only need a picture.
def e(name):return S('e_'+name,ground=False,dark=.6)
def cap_(m,c,h=.62,z=.52,r=.92):m.ball(c,(0,.08,z),(r,r,h),n=20,m=10)
def scarf_(m,c,c2,t=.24):
 ring(m,c,(0,0,0),1.05,t,(.1,0,0),30);[ring(m,c2,(0,0,0),1.05,t*1.02,(.1,0,0),0) for _ in()];m.box(c,(.3,-1.18,-.65),(.5,.2,1.1),rot=(0,-.12,0),b=.08);[m.box(c2,(.32,-1.21,-.4-i*.28),(.52,.22,.1),rot=(0,-.12,0),b=.02) for i in range(3)]
WEARS=dict(
 scarfred=lambda m:scarf_(m,'d8404a','fbeed2'),
 bandana=lambda m:(ring(m,'e8505b',(0,0,0),1.04,.13,(.1,0,0),28),m.prism('e8505b',[(-.95,-.02),(.95,-.02),(0,-1.25)],-1.22,-1.08),[m.ball('fff6df',(x,-1.23,z),(.07,.03,.07),n=7) for x,z in((-.5,-.18),(0,-.18),(.5,-.18),(-.25,-.5),(.25,-.5),(0,-.82))]),
 bowblue=lambda m:(ring(m,'4a7fd0',(0,0,0),1.03,.11,(.1,0,0),28),[m.ball('5f96ea',(s_*.42,-1.2,-.1),(.42,.17,.28),rot=(0,s_*.3,0),n=13) for s_ in(-1,1)],m.ball('3a68b0',(0,-1.28,-.1),.17,n=10)),
 beanie=lambda m:(cap_(m,'e8606a',.75,.45),m.cyl('fbeed2',(0,.08,.5),.97,.26,.95,n=24),[m.box('e0d0ac',(cos(a)*.96,.08+sin(a)*.96,.5),(.05,.05,.24)) for a in [i*.4 for i in range(16)]],m.ball('fbeed2',(0,.08,1.3),.26,n=13,rough=.07)),
 sunhat=lambda m:(m.cyl('f3d68a',(0,.05,.66),1.5,.07,n=30),cap_(m,'f7dd9a',.62,.7,.78),m.cyl('e8606a',(0,.05,.78),.8,.16,.77,n=24),[m.ball('fffaf0',(.72+cos(a)*.1,-.35+sin(a)*.1,.82),(.07,.07,.04),n=6) for a in(0,1.3,2.5,3.8,5)],m.ball('ffd23f',(.72,-.35,.86),.06)),
 flowercrown=lambda m:(ring(m,'5f9440',(0,.05,.62),.86,.09,n=26),[(rosebud(m,(cos(a)*.88,.05+sin(a)*.88,.72),.2,['f59ab5','fff3dd','c78fd8','ffd23f'][i%4])) for i,a in enumerate([j*.63 for j in range(10)])],[m.ball('7fb84e',(cos(a)*.95,.05+sin(a)*.95,.6),(.14,.07,.08),rot=(0,0,a),n=7) for a in [j*.63+.3 for j in range(10)]]),
 sailor=lambda m:(ring(m,'fdfbf4',(0,0,0),1.05,.16,(.1,0,0),28),m.prism('fdfbf4',[(-1.0,.1),(1.0,.1),(.35,-1.0),(-.35,-1.0)],-1.24,-1.08),[m.box('2f5a90',(s_*.62,-1.26,-.42),(.07,.03,1.0),rot=(0,s_*.55,0)) for s_ in(-1,1)],m.box('e8505b',(0,-1.28,-.72),(.36,.1,.3),b=.05)),
 beret=lambda m:(m.push((.12,.05,.86),(0,.22,0)),m.ball('b83a4a',(0,0,0),(1.05,1.0,.32),n=22,m=9),m.cyl('b83a4a',(0,0,.36),.04,.16,n=7),m.pop(),m.cyl('8f2a38',(0,.05,.66),.86,.12,n=24)),
 explorer=lambda m:(m.cyl('b98d5a',(0,.05,.66),1.42,.08,n=28),cap_(m,'c99c66',.66,.72,.78),m.cyl('6d4a2c',(0,.05,.8),.8,.15,n=24),m.ball('8a6a40',(0,.05,1.3),(.5,.2,.1),n=10)),
 bowtie=lambda m:(ring(m,'2d2a33',(0,0,0),1.02,.09,(.1,0,0),28),[m.prism('2d2a33',[(0,-.1),(s_*.6,.16),(s_*.6,-.4),(0,-.14)][::s_],-1.24,-1.06) for s_ in(1,-1)],m.box('4a4654',(0,-1.18,-.12),(.18,.18,.2),b=.05)),
 pearls=lambda m:[m.ball('fffaf5',(cos(a)*1.1,sin(a)*1.1,.12*sin(a)*-1-.05),.13,n=10,m=7) for a in [i*.26 for i in range(24)]]+[m.ball('f7c9dc',(0,-1.18,-.2),.18,n=11)],
 captain=lambda m:(m.cyl('fdfbf4',(0,.05,.92),.98,.28,1.12,n=26),m.cyl('24405f',(0,.05,.7),.92,.22,n=26),m.ball('1d2f45',(0,-.86,.6),(.62,.36,.07),rot=(.25,0,0),n=16),m.ball(GOLD,(0,-.92,.78),(.18,.06,.16),n=10),m.cyl('fdfbf4',(0,.05,1.08),1.1,.05,n=26)),
 santahat=lambda m:(m.cyl('d8303c',(0,.05,1.0),.88,1.0,.32,rot=(0,.18,0),n=22),m.cyl('d8303c',(.36,.05,1.55),.3,.62,.1,rot=(0,1.25,0),n=14),ring(m,'fdfbf6',(0,.05,.54),.86,.17,n=24),m.ball('fdfbf6',(.7,.05,1.38),.21,n=12,rough=.06)),
 antlers=lambda m:(ring(m,'8a4a2c',(0,.1,.5),.9,.05,(0,0,0),24),[(m.cyl('b57a45',(s_*.5,.05,1.15),.075,.95,.055,rot=(0,s_*.45,0),n=8),[m.cyl('b57a45',(s_*(.55+j*.16),.05,1.2+j*.28),.055,.4,.03,rot=(0,s_*(1.25-j*2.0),0),n=7) for j in range(2)]) for s_ in(-1,1)],m.ball('e8303c',(0,-.95,.45),.0001),[m.ball(['e8303c',GOLD][i%2],(cos(a)*.9,.1+sin(a)*.9,.56),.07,n=7) for i,a in enumerate([-pi/2+(j-2)*.4 for j in range(5)])]),
 jinglecollar=lambda m:(ring(m,'2f7a4a',(0,0,0),1.05,.14,(.1,0,0),28),[(m.ball('ffd23f',(cos(a)*1.17,sin(a)*1.17,-.16-.08*(sin(a)<-.5)),.15,n=11),m.box('7a5a1c',(cos(a)*1.29,sin(a)*1.29,-.24),(.05,.05,.1))) for a in [-pi/2+(i-2)*.55 for i in range(5)]]),
 bunnyears=lambda m:(ring(m,'fbf6ea',(0,.1,.5),.9,.06,n=24),[(m.ball('fdfaf5',(s_*.42,.05,1.35),(.25,.12,.78),rot=(0,s_*.18,0),n=13,m=10),m.ball('f7b3c4',(s_*.42,-.06,1.35),(.14,.06,.58),rot=(0,s_*.18,0),n=11,m=9)) for s_ in(-1,1)]),
 chickhood=lambda m:(cap_(m,'ffd84a',.8,.42,1.02),[m.ball('ffe88a',(cos(a)*.14,.0,1.26+.05*i),(.07,.07,.22),rot=(0,(i-1)*.4,0),n=8) for i,a in enumerate((0,2,4))],m.ball('f5862c',(0,-.92,.72),(.17,.24,.1),n=9),[m.ball(INK,(s_*.38,-.82,.86),.08) for s_ in(-1,1)]),
 witchhat=lambda m:(m.cyl('3a2f52',(0,.05,.62),1.45,.07,n=28),m.cyl('4a3c68',(0,.05,1.3),.82,1.35,.12,rot=(0,.06,0),n=20),m.cyl('4a3c68',(.16,.05,2.0),.13,.4,.02,rot=(0,.9,0),n=10),m.cyl('f58a2c',(0,.05,.78),.83,.2,.78,n=22),m.box(GOLD,(0,-.78,.8),(.28,.08,.24),b=.02)),
 partyhat=lambda m:(m.cyl('4fb0e8',(0,0,1.25),.6,1.3,.02,n=20),[m.ball(['ffd23f','f59ab5','fffaf0'][i%3],(cos(i*2.4)*(.56-i*.035),sin(i*2.4)*(.56-i*.035),.72+i*.085),.07,n=7) for i in range(13)],m.ball('f59ab5',(0,0,1.95),.17,n=11,rough=.12),ring(m,'ffd23f',(0,0,.62),.6,.05,n=20)),
 crown=lambda m:(m.cyl('f5b92c',(0,0,.8),.72,.3,.76,n=24),[m.cyl('ffd84a',(cos(a)*.74,sin(a)*.74,1.12),.17,.42,.01,n=8) for a in [i*.785-pi/2 for i in range(8)]],[m.ball(['e8405a','4fb0e8','7cc242','c78fd8'][i%4],(cos(a)*.77,sin(a)*.77,.8),.1,n=9) for i,a in enumerate([j*.785-pi/2 for j in range(8)])],[m.ball('fffaf0',(cos(a)*.74,sin(a)*.74,1.36),.07,n=8) for a in [i*.785-pi/2 for i in range(8)]],m.ball('b83a4a',(0,0,.92),(.66,.66,.26),n=16)),
 diamondcollar=lambda m:(ring(m,'e8408a',(0,0,0),1.05,.13,(.1,0,0),28),[m.ball(['dffaff','8fe3f2'][i%2],(cos(a)*1.17,sin(a)*1.17,-.1*sin(a)),.085,n=7,m=5,smooth=False) for i,a in enumerate([j*.39 for j in range(16)])],m.push((0,-1.25,-.32)),gem(m,(0,0,0),.8),m.pop()))
for _n,_f in WEARS.items():e(_n)(_f)
# Body pieces: colours and pattern are the same numbers the coat shader uses.
GARMENT={'knitgreen':('4f9a5a','fbeed2','knit'),'rainyellow':('ffcf2e','f5a623','plain'),'puffer':('3f7fd0','6fa5ea','quilt'),'hoodie':('8f9aa8','e8606a','plain'),'denim':('4a6f9c','e0b04a','stitch'),'tartan':('c0303f','24505f','tartan'),
 'leafcape':('d8742c','f2b13a','leaf'),'bee':('ffc72e','2d2a33','stripe'),'fisher':('f3ead2','c9b48a','knit'),'lifevest':('ff7a2e','fff3dd','band'),'bunad':('24405f','d8303c','band'),'tux':('2a2a33','fdfbf6','front'),
 'santasuit':('d8303c','fdfbf6','band'),'elfvest':('2f8a4a','e8303c','band'),'eggvest':('b9a0e8','ffe07a','dots'),'pumpkinsuit':('f5862c','c9601c','rib'),'batwings':('3a2f52','5a4a7c','plain'),'angelwings':('ffffff','e6f0fb','plain'),'starcape':('2f3f8f','ffe07a','dots'),'aviator':('8a5230','f3e2c4','front')}
def garment(m,c,c2,kind,name):
 m.prism(c,[(-.3,.08),(.3,.08),(.36,.74),(.16,.86),(-.16,.86),(-.36,.74)],-.14,.14);[m.box(c,(s_*.43,0,.62),(.24,.24,.34),rot=(0,s_*.75,0),b=.08) for s_ in(-1,1)];[m.box(c2,(s_*.53,0,.5),(.07,.25,.29),rot=(0,s_*.75,0),b=.03) for s_ in(-1,1)]
 m.ball(c2,(0,0,.86),(.2,.17,.07),n=14);m.box(c2,(0,0,.1),(.62,.3,.09),b=.03);f=-.15
 if kind=='knit':[m.box(c2,(-.2+i%5*.1,f,.28+i//5*.14),(.03,.02,.09),rot=(0,(-1)**i*.5,0)) for i in range(20)]
 elif kind=='quilt':[m.box(c2,(0,0,.22+i*.13),(.63,.31,.035),b=.01) for i in range(5)];m.box('fff6df',(0,f,.46),(.03,.03,.7))
 elif kind=='tartan':[m.box(c2,(0,f,.2+i*.16),(.6,.02,.05)) for i in range(4)];[m.box('f5d98a' if i%2 else c2,(-.2+i*.13,f-.005,.45),(.03,.02,.68)) for i in range(4)]
 elif kind=='stripe':[m.box(c2,(0,0,.24+i*.2),(.65,.3,.09),b=.02) for i in range(3)]
 elif kind=='dots':[m.ball(c2,(-.2+i%3*.2,f,.24+i//3*.17),(.045,.02,.045),n=8) for i in range(12)]
 elif kind=='rib':[m.box(c2,(-.2+i*.13,f,.45),(.025,.03,.66)) for i in range(4)];m.ball('5f9440',(0,0,.92),(.14,.12,.05),n=9)
 elif kind=='leaf':[m.ball(c2 if i%2 else 'c0502c',(-.2+i%4*.13,f,.22+i//4*.14),(.075,.02,.05),rot=(0,i,0),n=7) for i in range(20)]
 elif kind=='band':m.box(c2,(0,0,.42),(.63,.31,.1),b=.02);m.box(c2,(0,f,.5),(.06,.03,.62));m.box(GOLD,(0,f-.02,.42),(.13,.03,.13),b=.02)
 elif kind=='front':m.prism(c2,[(-.13,.3),(.13,.3),(.15,.82),(-.15,.82)],-.165,-.13);[m.ball(c,(0,-.17,.4+i*.12),.022) for i in range(3)]
 elif kind=='stitch':[m.box(c2,(0,f,.3+i*.09),(.015,.02,.05)) for i in range(6)];[m.box(tone(c,1.25),(s_*.17,f,.5),(.17,.02,.16),b=.01) for s_ in(-1,1)]
 else:m.box(tone(c,.75),(0,f,.46),(.025,.02,.7));[m.ball(c2,(.05,f-.01,.28+i*.15),.03) for i in range(4)]
 if name=='hoodie':m.ball(c,(0,.08,.92),(.25,.15,.18),n=13)
 if name=='x':[[m.ball(c if j%2 else c2,(s_*(.5+j*.09),.12,.62+.05*j-(.13*(j%2))),(.14,.04,.24-.02*j),rot=(0,s_*(.5+j*.12),0),n=9) for j in range(4)] for s_ in(-1,1)]
for _n,(_a,_b,_k) in GARMENT.items():
 if 'wings' not in _n:e(_n)(lambda m,a=_a,b=_b,k=_k,n=_n:garment(m,a,b,k,n))
def bat_(m):[m.prism(c,[(x*s_*k,z*k-(1-k)*.0) for x,z in((0,.1),(1.05,.62),(1.25,0),(.88,.1),(.7,-.24),(.42,-.02),(.2,-.24))][::-s_],-.03-j*.03,.03-j*.03) for s_ in(-1,1) for j,(c,k) in enumerate((('4a3c68',1),('7a66a8',.72)))]
def angel_(m):[[m.ball('ffffff' if j%2 else 'e3eefb',(s_*(.16+j*.17),0,.12+.13*j-.05*(j>3)*j),(.2,.05,.42-.035*j),rot=(0,s_*(.35+j*.17),0),n=10,m=8) for j in range(6)] for s_ in(-1,1)]
e('batwings')(bat_);e('angelwings')(angel_)
# ------------------------------------------------------------------ pictures for needs and new buttons
def bubble_(m,c,fn):m.ball(c,(0,.1,.5),(.5,.1,.5),n=24,m=14);fn()
u('thirst')(lambda m:(m.ball('4fc0ea',(0,0,.34),(.32,.28,.32),n=18,m=12),m.cyl('4fc0ea',(0,0,.72),.245,.5,0,n=18),m.ball('dffaff',(-.12,-.24,.42),(.06,.04,.12),n=8)))
u('hungry')(lambda m:(dish(m,'e8604a','b5763a',['a5673a','c98a4a'],.46),mark(m,'bone',(0,-.42,.15),.8)))
u('vaccine')(lambda m:(m.push((0,0,.5),(0,.8,0)),m.cyl('dff4f8',(0,0,.0),.13,.5,n=16),m.cyl('f59ab5',(0,0,-.08),.115,.32,n=16),m.cyl('4fb0e8',(0,0,.3),.17,.05,n=16),m.cyl('9fb0b8',(0,0,.4),.05,.22,n=10),m.cyl('4fb0e8',(0,0,.52),.13,.05,n=14),m.cyl('4fb0e8',(0,0,-.27),.08,.08,n=12),m.cyl('c4d0d5',(0,0,-.43),.018,.26,n=6),m.pop(),m.push((.3,-.12,.2),k=.8),mark(m,'heart',(0,0,0),.9),m.pop()))
u('cold')(lambda m:[(m.push((0,0,.5),(0,a,0)),m.box('8fd4f5',(0,0,0),(.09,.1,.96),b=.03),[m.box('dff6ff',(s_*.1,-.02,z),(.07,.08,.25),rot=(0,s_*(.8 if z>0 else -.8),0),b=.02) for s_ in(-1,1) for z in(.3,-.3)],m.pop()) for a in(0,pi/3,-pi/3)])
u('hot')(lambda m:(m.ball('ffc21f',(0,0,.5),.27,n=18,m=12),[m.prism('ff9a2e',[(cos(a-.17)*.32,.5+sin(a-.17)*.32),(cos(a+.17)*.32,.5+sin(a+.17)*.32),(cos(a)*.52,.5+sin(a)*.52)],-.05,.05) for a in [i*pi/4 for i in range(8)]],[m.ball(INK,(s_*.09,-.25,.54),.03) for s_ in(-1,1)],m.ball('4fc0ea',(.27,-.2,.66),(.07,.06,.1),n=8)))
u('dirty')(lambda m:(m.ball('8a5a34',(0,0,.2),(.46,.3,.16),n=16,m=8,rough=.1),m.ball('a06b3f',(-.05,-.05,.36),(.28,.2,.13),n=12,rough=.1),[m.ball('8a5a34',(x,-.1,z),r,n=8) for x,z,r in((-.34,.62,.09),(.3,.6,.12),(.05,.8,.08))],[m.ball('b5e07a',(x,-.22,z),(.02,.02,.09),n=5) for x,z in((-.2,.56),(.18,.5))]))
u('hair')(lambda m:(m.push((0,0,.5),(0,.55,0)),[(m.push((0,s_*.02,0),(0,s_*.28,0)),m.box('c4d0d5',(0,0,.26),(.1,.05,.52),b=.02),ring(m,'e8505b',(s_*-.08,0,-.27),.13,.04,(pi/2,0,0),16),m.pop()) for s_ in(-1,1)],m.ball(GOLD,(0,-.05,0),.055),m.pop()))
u('nails')(lambda m:(m.push((0,0,.5),(0,.55,0)),[(m.box('4fb0e8',(s_*.12,0,-.2),(.1,.12,.56),rot=(0,s_*.16,0),b=.04),m.ball('c4d0d5',(s_*.07,0,.24),(.1,.06,.2),n=11)) for s_ in(-1,1)],m.ball(GOLD,(0,-.06,.06),.055),m.pop(),mark(m,'paw',(.26,-.12,.24),1.0,'b97b4a')))
u('zoom')(lambda m:([m.box(c,(-.28+i*.05,0,.68-i*.18),(.42,.06,.07),b=.02) for i,c in enumerate(('8fd4f5','bfe8fb','8fd4f5'))],mark(m,'paw',(.2,-.03,.5),2.0,'f59a2c')))
u('comb')(lambda m:(m.push((0,0,.5),(0,.5,0)),m.box('f59ab5',(0,0,.26),(.92,.12,.2),b=.05),[m.box('fbc6d6',(-.4+i*.1,0,-.0),(.05,.09,.44),b=.015) for i in range(9)],m.pop()))
u('soap')(lambda m:(m.cyl('8fd4f5',(-.1,0,.32),.22,.6,n=18),m.cyl('fbeed2',(-.1,0,.68),.08,.16,n=10),m.box('fbeed2',(-.17,0,.77),(.26,.09,.07),b=.02),mark(m,'paw',(-.1,-.23,.32),.9),[m.ball('ffffff' if i%2 else 'dff4fb',(x,-.08,z),r,n=11) for i,(x,z,r) in enumerate(((.3,.24,.17),(.2,.5,.12),(.4,.52,.09),(.32,.72,.07)))]))
u('whistle')(lambda m:(m.push((0,0,.42),(0,-.2,0)),m.cyl('f5b92c',(-.1,0,0),.3,.26,rot=(pi/2,0,0),n=24),m.box('f5b92c',(.26,0,.16),(.52,.24,.2),b=.05),m.cyl('7a5a1c',(-.1,-.14,0),.12,.02,rot=(pi/2,0,0),n=16),m.box('7a5a1c',(.1,0,.27),(.14,.18,.02)),m.pop(),[m.box('8fd4f5',(.42+i*.08,0,.86-i*.03),(.04,.05,.18),rot=(0,.6,0),b=.01) for i in range(2)],ring(m,'e8505b',(-.42,0,.36),.08,.025,(pi/2,0,0),12)))
u('hanger')(lambda m:(m.rope('b98652',(-.44,0,.36),(0,0,.66),0,.04),m.rope('b98652',(.44,0,.36),(0,0,.66),0,.04),m.box('b98652',(0,0,.35),(.92,.08,.07),b=.03),ring(m,'9fb0b8',(.04,0,.8),.1,.025,(pi/2,0,0),14),m.box('e8606a',(0,-.02,.2),(.62,.1,.28),b=.05),mark(m,'paw',(0,-.08,.2),.8)))
u('worker')(lambda m:(m.ball('f2c9a4',(0,0,.4),.3,n=16,m=11),m.ball('ffc93f',(0,.02,.56),(.36,.35,.27),n=18,m=9),m.cyl('ffc93f',(0,-.06,.52),.42,.05,n=22),m.box('f0a92c',(0,0,.78),(.1,.5,.08),b=.03),[m.ball(INK,(s_*.1,-.28,.42),.035) for s_ in(-1,1)],m.ball('e8505b',(0,-.02,.08),(.36,.24,.16),n=14)))
u('event')(lambda m:(m.prism('ff7a3d',[(0,0),(.3,.08),(.5,.3),(.5,.7),(.3,.92),(0,1),(-.3,.92),(-.5,.7),(-.5,.3),(-.3,.08)][::1],-.09,.09),m.box('fffaf0',(0,-.12,.6),(.15,.06,.42),b=.05),m.ball('fffaf0',(0,-.12,.25),(.1,.05,.1),n=12)))
u('family')(lambda m:(BTN['friends'](m),m.push((0,-.28,.12),k=1.3),mark(m,'heart',(0,0,0),1),m.pop()))
u('gift')(lambda m:(m.box('e8505b',(0,0,.3),(.72,.6,.52),b=.03),m.box('f0707a',(0,0,.6),(.8,.68,.16),b=.03),m.box('ffd84a',(0,0,.38),(.14,.7,.62)),m.box('ffd84a',(0,-.0,.38),(.82,.14,.62)),[m.ball('ffd84a',(s_*.16,0,.78),(.17,.09,.11),rot=(0,s_*-.4,0),n=11) for s_ in(-1,1)]))
u('name')(lambda m:(ring(m,GOLD,(0,0,.9),.08,.025,(pi/2,0,0),12),bone(m,(0,0,.5),2.2,(pi/2,0,0)),mark(m,'heart',(0,-.17,.5),.7)))
u('house')(lambda m:main_house(m,5))
u('season')(lambda m:[m.push((0,0,.5))]+[m.ball(c,(cos(a)*.24,0,sin(a)*.24),(.24,.1,.24),n=14) for a,c in((.785,'f59ab5'),(2.36,'8fd4f5'),(3.93,'f5862c'),(5.5,'7cc242'))]+[m.ball('fff3c0',(0,-.08,0),.13,n=12),m.pop()])
u('forest')(lambda m:[(m.cyl('8a5636',(x,y_,.1),.05,.2,n=7),[m.cyl('4f8f4a',(x,y_,.28+i*.2*k),(.28-.07*i)*k,.3*k,.02,n=12) for i in range(3)]) for x,y_,k in((-.22,.1,1),(.24,0,1.15))])
u('thermo')(lambda m:(m.push((0,0,.5),(0,.4,0)),m.cyl('fdfbf6',(0,0,.1),.1,.7,n=14),m.ball('e8404a',(0,0,-.32),.16,n=14),m.box('e8404a',(0,-.1,.02),(.05,.03,.5)),m.pop()))
u('apple')(lambda m:(m.ball('2d3138',(-.12,0,.4),(.27,.12,.34),n=16),m.ball('2d3138',(.12,0,.4),(.27,.12,.34),n=16),m.ball('2d3138',(.06,0,.84),(.05,.04,.12),rot=(0,.5,0),n=8))) if 0 else None
# ------------------------------------------------------------------ small surprises on the island
# Things to tap when something happens: ev_<kind>. Feet or base at the origin, facing the player.
def eyes(m,x,y,z,r=.03,w=.07):[(m.ball('241a16',(x+s*w,y,z),r,n=7,m=5),m.ball('ffffff',(x+s*w-.01,y-r*.8,z+r*.4),r*.35,n=5,m=4)) for s in(-1,1)]
def legs4(m,c,x,y,h,r=.05):[m.cyl(c,(sx*x,sy*y,h/2),r,h,r*.9,n=7) for sx in(-1,1) for sy in(-1,1)]
@S('ev_crow')
def _(m):
 m.push((0,0,0),(0,0,.5));m.ball('2e3446',(0,.02,.34),(.17,.28,.19),rot=(.35,0,0),n=12,m=9);m.ball('394058',(0,-.22,.56),.14,n=12,m=9);m.cyl('d99a3a',(0,-.40,.54),.045,.17,.005,rot=(pi/2,0,0),n=8);[m.ball('252a3a',(s*.15,.06,.36),(.05,.26,.13),rot=(.35,0,0),n=9,m=7) for s in(-1,1)];m.prism('252a3a',[(-.09,.2),(.09,.2),(.05,.32),(-.05,.32)],.2,.52);eyes(m,0,-.32,.6,.022,.07);[m.cyl('d99a3a',(s*.07,0,.1),.014,.2,n=5) for s in(-1,1)];m.pop()
@S('ev_hedgehog')
def _(m):
 m.ball('8a5f3c',(0,.08,.24),(.3,.36,.25),n=14,m=9);[m.cyl('5a3c26',(cos(a)*cos(b)*.3,.1+sin(a)*cos(b)*.35,.24+sin(b)*.25),.03,.13,.002,rot=(pi/2-b if 0 else 0,0,0),n=4) for i in range(70) for a,b in [(R.uniform(-.4,3.5),R.uniform(.05,1.5))]];m.ball('e8c9a0',(0,-.26,.2),(.17,.2,.15),n=12,m=8);m.ball('2a1c16',(0,-.46,.2),.035,n=7);eyes(m,0,-.4,.26,.024,.075);[m.ball('e8c9a0',(s*.13,-.17,.33),.045,n=7) for s in(-1,1)]
@S('ev_fence')
def _(m):
 m.box('d8b07a',(-.3,0,.28),(.12,.1,.7),rot=(0,-.5,0),b=.02);m.box('c99c62',(.3,.05,.2),(.12,.1,.62),rot=(0,1.1,0),b=.02);m.box('e3c08c',(0,-.02,.18),(1.0,.05,.12),rot=(0,.25,0),b=.01);m.box('b8854e',(.05,-.2,.05),(.75,.1,.06),rot=(0,0,.4),b=.01);[m.cyl('9aa3a8',(.2+i*.08,-.3,.03),.012,.12,rot=(0,1.4,i),n=5) for i in range(3)]
@S('ev_snow')
def _(m):
 [m.ball(c,(x,y,z),(r,r*.9,r*.7),n=12,m=8,rough=.05) for c,x,y,z,r in(('f4f9ff',0,0,.18,.42),('ffffff',.28,.1,.12,.3),('e6f0fb',-.3,.05,.12,.3),('ffffff',.02,-.05,.38,.26))];m.cyl('b5763a',(.34,-.12,.45),.025,.8,rot=(0,.35,0),n=6);m.box('4fb0e8',(.21,-.14,.12),(.26,.05,.26),rot=(0,.35,0),b=.03)
@S('ev_ice')
def _(m):
 m.cyl('a9dcf0',(0,0,.03),.55,.05,n=9,jit=.08);m.cyl('d7f1fb',(.06,-.03,.06),.4,.03,n=8,jit=.08);[m.box('ffffff',(x,y,.082),(.24,.03,.01),rot=(0,0,.6)) for x,y in((-.12,.06),(.1,-.08))];[m.prism('c9ecf8',[(x-.05,.02),(x+.05,.02),(x+.01,.3)],.22,.3) for x in(-.3,.02,.3)]
@S('ev_leaves')
def _(m):
 [m.ball(R.choice(['e58a2e','d8562c','f0b840','c9772a']),(cos(a)*r,sin(a)*r*.9,.05+(.5-r)*.62*R.random()),(.12,.09,.03),rot=(R.uniform(-.7,.7),R.uniform(-.7,.7),a),n=6,m=4) for i in range(120) for a,r in [(R.uniform(0,6.3),R.uniform(0,.5))]];m.cyl('b5763a',(.42,.1,.45),.022,.95,rot=(0,.3,0),n=6);[m.box('7cc242',(.26+(i-2)*.05,.08-.04*abs(i-2)*0,.05),(.02,.02,.16),rot=(0,(i-2)*.2,0)) for i in range(5)]
@S('ev_bouquet')
def _(m):
 m.cyl('8fcf9a',(0,0,.22),.07,.36,.2,n=10);[(m.cyl('5aa04a',(cos(i*2.4)*.05,sin(i*2.4)*.05,.4),.012,.3,n=5),m.ball(c,(cos(i*2.4)*.055*i**.5+0,sin(i*2.4)*.055*i**.5,.6+.03*(i%3)),(.095,.095,.075),n=9,m=6),m.ball('ffe27a',(cos(i*2.4)*.055*i**.5,sin(i*2.4)*.055*i**.5-.04,.66+.03*(i%3)),.03,n=6)) for i,c in enumerate(['ff8fb3','ffd0e0','c39af0','ffb35c','ff8fb3','ffffff','c39af0','ff7f6e','ffd0e0','ffb35c','ff8fb3'])];ring(m,'ff7f9f',(0,0,.32),.12,.025,n=14)
@S('ev_box')
def _(m):
 m.box('d9a764',(0,0,.24),(.8,.6,.48),b=.02);m.box('8a5f33',(0,0,.47),(.72,.52,.03));[m.box('e6bd83',(s*.5,0,.52),(.3,.58,.03),rot=(0,s*.7,0)) for s in(-1,1)];mark(m,'heart',(0,-.31,.24),1.1,'e8505b')
 for s,c,d in((-.17,'e9a45a','fff1dc'),(.17,'8d8f9c','f3f0ea')):m.ball(c,(s,-.02,.56),(.16,.15,.14),n=12,m=8);[m.prism(c,[(s+k*.1-.05,.64),(s+k*.1+.05,.64),(s+k*.12,.77)],-.04,.02) for k in(-1,1)];m.ball(d,(s,-.14,.52),(.07,.05,.05),n=8);m.ball('e8788a',(s,-.19,.54),.016,n=5);eyes(m,s,-.15,.6,.024,.06)
@S('ev_wallet')
def _(m):
 m.push((0,0,.2),(.5,0,.3));m.box('a8623a',(0,0,0),(.62,.12,.42),b=.05);m.box('7d4526',(0,-.065,.08),(.56,.02,.22),b=.01);m.cyl(GOLD,(.2,-.09,0),.05,.04,rot=(pi/2,0,0),n=12);[m.box(c,(0,.02,.23+i*.03),(.5-.05*i,.02,.12)) for i,c in enumerate(('bfe3b0','f6e2bd'))];m.pop();[m.cyl(GOLD,(.35+i*.1,-.25+.1*i,.03),.07,.03,n=12) for i in range(2)]
@S('ev_leak')
def _(m):
 m.cyl('8d9aa3',(0,0,.3),.07,.6,n=10);m.cyl('a9b5bd',(0,0,.62),.11,.1,n=10);m.cyl('8d9aa3',(.2,0,.45),.055,.4,rot=(0,pi/2,0),n=10);ring(m,'e8505b',(0,0,.75),.13,.025,n=14);m.cyl('e8505b',(0,0,.7),.02,.12,n=6)
 [m.ball('8fd8f4',(.42+cos(a)*r*.45,sin(a)*r*.4,.5+r*.5-r*r*.9),(.045,.045,.06),n=6,m=5) for i in range(34) for a,r in [(i*.7,.1+.85*(i%9)/9)]];m.cyl('a9dcf0',(.35,0,.02),.5,.03,n=14)
@S('ev_van')
def _(m):
 m.box('d9a764',(-.22,0,.2),(.5,.46,.4),b=.02);m.box('c48f4e',(.28,.05,.16),(.42,.42,.32),b=.02);m.box('e6bd83',(.03,.02,.5),(.42,.4,.24),b=.02);mark(m,'paw',(-.22,-.24,.2),1.0);mark(m,'heart',(.28,-.17,.16),.8,'e8505b');[m.box('fff6df',(x,-.0,z),(.08,.47,.01)) for x,z in((-.22,.405),(.03,.625))]
@S('ev_camera')
def _(m):
 [m.cyl('5d6b74',(cos(a)*.18,sin(a)*.18,.34),.022,.72,.022,rot=(sin(a)*-.45,cos(a)*.45,0),n=6) for a in(.5,2.6,4.7)];m.box('3b4650',(0,0,.8),(.44,.3,.32),b=.04);m.cyl('232c33',(0,-.22,.8),.13,.18,rot=(pi/2,0,0),n=16);m.cyl('8fd8f4',(0,-.315,.8),.09,.02,rot=(pi/2,0,0),n=16);m.box('e8505b',(.13,0,.98),(.12,.12,.06),b=.02);m.cyl('55626c',(-.1,.02,1.05),.11,.08,rot=(pi/2,0,0),n=14)
@S('ev_sheep')
def _(m):
 legs4(m,'4a3c34',.13,.2,.28);[m.ball('fdf6ea',(cos(a)*cos(b)*.24,sin(a)*cos(b)*.34,.46+sin(b)*.2),(.13,.13,.12),n=8,m=6) for i in range(38) for a,b in [(i*2.4,-1.1+2.5*i/38)]];m.ball('5a463a',(0,-.42,.56),(.11,.15,.13),n=11,m=8);m.ball('fdf6ea',(0,-.36,.7),(.12,.1,.08),n=9,m=6);[m.ball('5a463a',(s*.15,-.38,.6),(.07,.03,.035),rot=(0,s*.4,0),n=7) for s in(-1,1)];eyes(m,0,-.52,.6,.022,.06)
@S('ev_seal')
def _(m):
 m.ball('b9c4cc',(0,.12,.2),(.24,.5,.2),n=14,m=9);m.ball('c8d2d9',(0,-.32,.36),(.19,.2,.19),n=13,m=9);m.ball('eef3f5',(0,-.47,.31),(.1,.08,.065),n=9);m.ball('241a16',(0,-.55,.34),.03,n=7);eyes(m,0,-.48,.41,.034,.085);[m.ball('a8b5be',(s*.24,-.05,.08),(.16,.08,.03),rot=(0,0,s*.5),n=8) for s in(-1,1)];[m.ball('a8b5be',(s*.09,.62,.12),(.07,.15,.03),rot=(0,0,-s*.4),n=8) for s in(-1,1)];[m.ball('8f9da7',(R.uniform(-.15,.15),R.uniform(-.1,.45),.385-.1*abs(R.random())),(.03,.04,.012),n=6,m=4) for _ in range(8)]
@S('ev_egg')
def _(m):
 m.push((0,0,.02),(0,.18,0));m.ball('ffb7d2',(0,0,.26),(.2,.2,.27),n=16,m=12);[ring(m,c,(0,0,z),r,.022,n=20) for c,z,r in(('ffe27a',.2,.196),('8fd8f4',.32,.196))];[m.ball('ffffff',(cos(a)*.2,sin(a)*.2,.26),.025,n=6) for a in[i*pi/5 for i in range(10)]];m.pop();[m.blade('7cc242',(cos(i)*.2,sin(i)*.2,0),.16,.03,.1,i) for i in range(18)]
@S('ev_star')
def _(m):
 m.push((0,0,.08),(-.25,.2,0));star(m,'ffc53a',.36,.14,.36,'ffe27a');m.pop();eyes(m,.05,-.2,.46,.03,.08);[m.ball('fff3b8',(cos(i*1.3)*.5,sin(i*1.3)*.4,.1+.1*(i%5)),.028,n=5) for i in range(9)]
@S('ev_note')
def _(m):
 for x,c in((-.2,'a878d8'),(.22,'ff7f9f')):m.ball(c,(x,0,.16),(.12,.07,.09),rot=(0,-.4,0),n=11);m.box(c,(x+.1,0,.42),(.035,.04,.52));m.box(tone(c,.85),(x+.17,0,.62),(.16,.04,.09),rot=(0,.4,0),b=.01)
@S('ev_fuse')
def _(m):
 m.box('8d9aa3',(0,.05,.36),(.52,.2,.66),b=.03);m.box('5d6b74',(0,-.06,.36),(.42,.02,.54));[m.box(c,(x,-.09,.44),(.1,.05,.2),b=.02) for x,c in((-.13,'e8505b'),(0,'7cc242'),(.13,'7cc242'))];m.prism('ffd23f',[(-.02,.02),(.1,.17),(.03,.17),(.08,.3),(-.07,.13),(0,.13)],-.1,-.075)
@S('ev_seedling')
def _(m):
 m.ball('8a5f3c',(0,0,.05),(.3,.24,.1),n=12);[m.ball('7cc242',(s*.1,0,.28),(.13,.05,.05),rot=(0,s*-.5,0),n=9) for s in(-1,1)];m.cyl('5aa04a',(0,0,.16),.02,.22,n=6)
# Buttons for settings
@S('u_music')
def _(m):
 for x in(-.2,.22):m.ball('5b7fd0',(x,0,.14),(.15,.1,.115),rot=(0,-.35,0),n=16);m.cyl('5b7fd0',(x+.12,0,.45),.032,.62,n=10)
 m.rope('5b7fd0',(-.08,0,.76),(.34,0,.84),0,.062,8)
@S('u_globe')
def _(m):
 m.ball('58b9f5',(0,0,.42),.36,n=26,m=18)
 for p,r in(((-.14,-.29,.56),(.13,.08,.11)),((-.05,-.33,.42),(.08,.06,.08)),((.17,-.28,.38),(.1,.08,.15)),((.2,-.24,.6),(.08,.08,.06)),((-.2,-.26,.26),(.07,.07,.08))):m.ball('7cc242',p,r,n=14,m=10)
 m.cyl('b57a3c',(0,0,.03),.2,.05,n=20)
@S('u_key')
def _(m):
 for i in range(20):a=i*pi/10;m.ball('ffc53a',(cos(a)*.17,0,.62+sin(a)*.17),(.062,.062,.062),n=12)
 m.cyl('ffc53a',(0,0,.24),.05,.5,n=14);[m.box('ffc53a',(.1,0,z),(.16,.075,.075),b=.02) for z in(.06,.2)]
# ------------------------------------------------------------------ the feasts of the year
exec(open(os.path.join('tools/blender','feast.py')).read(),dict(globals()))
# ------------------------------------------------------------------ tools for the finger: a worn wooden grip, a teal ring and a small heart
def grip(m,a,b,r=.062,c='a9672f'):
 a=Vector(a);b=Vector(b);d=b-a;e=d.to_track_quat('Z','Y').to_euler();m.cyl(c,(a+b)/2,r,d.length,r*.92,rot=e,n=12);m.ball(tone(c,.9),b,r*1.18,n=10);m.cyl('3f9ab0',a+d*.12,r*1.2,.07,rot=e,n=12);m.cyl(GOLD,a+d*.2,r*1.16,.025,rot=e,n=12)
def crescent(m,c,o,r,wide,a0,a1,n=16,y=.03,edge='f7fbfc'):
 # Thick in the middle, a point at the end, and a bright edge on the inside.
 def at(q,a):return(o[0]+cos(a)*q,o[1]+sin(a)*q)
 for i in range(n):
  u,v=i/n,(i+1)/n;a,b=a0+(a1-a0)*u,a0+(a1-a0)*v;w,x=[wide*min(1,.45+k*2)*(1-k**2.6)+.004 for k in(u,v)]
  m.prism(c,[at(r,a),at(r,b),at(r-x,b),at(r-w,a)],-y,y,jit=.01);m.prism(edge,[at(r-w*.68,a),at(r-x*.68,b),at(r-x*1.02,b),at(r-w*1.02,a)],-y*1.25,y*1.25,jit=.01)
def charm(m,p,s_=.5):mark(m,'heart',p,s_,'e8505b')
@u('sickle')
def _(m):grip(m,(.1,0,.34),(.38,0,.02));crescent(m,'b9c9d0',(-.04,.68),.42,.17,-1.05,2.95);m.cyl('8fa3ac',(.13,0,.32),.05,.12,rot=(0,-.72,0),n=10);charm(m,(.245,-.075,.17),.34)
@u('saw')
def _(m):
 m.push((0,0,.42),(0,-.42,0));m.prism('c3d1d7',[(-.62,-.03),(.36,-.13),(.36,.14),(-.62,.07)],-.02,.02,jit=.01);m.prism('f4f9fa',[(-.62,.045),(.36,.10),(.36,.14),(-.62,.07)],-.025,.025,jit=.01)
 for i in range(13):x=-.60+i*.073;z=-.032-.1*(x+.62)/.98;m.prism('e6eef0',[(x,z+.012),(x+.07,z+.005),(x+.022,z-.062)],-.018,.018,jit=.01)
 for p,q in(((.33,-.16),(.40,.17)),((.40,.17),(.62,.2)),((.62,.2),(.68,-.02)),((.68,-.02),(.58,-.2)),((.58,-.2),(.33,-.16))):
  a=Vector((p[0],0,p[1]));b=Vector((q[0],0,q[1]));d=b-a;m.cyl('a9672f',(a+b)/2,.062,d.length,rot=d.to_track_quat('Z','Y').to_euler(),n=10);m.ball('a9672f',b,.066,n=9)
 m.cyl('3f9ab0',(.355,0,-.03),.04,.1,rot=(pi/2,0,0),n=10);m.cyl('3f9ab0',(.375,0,.09),.04,.1,rot=(pi/2,0,0),n=10);charm(m,(.30,-.03,.02),.3);m.pop()
@u('pick')
def _(m):grip(m,(-.04,0,.66),(.34,0,.0),.055);crescent(m,'9fb0b8',(.3,.27),.62,.13,1.22,2.16,n=8,y=.05);crescent(m,'9fb0b8',(.3,.27),.62,.13,2.16,3.2,n=8,y=.05);crescent(m,'9fb0b8',(.3,.27),.62,.13,2.16,1.05,n=8,y=.05);m.box('6f848d',(-.07,0,.70),(.17,.15,.17),rot=(0,-.51,0),b=.03);charm(m,(-.07,-.09,.70),.36)
@u('loppers')
def _(m):
 for s_ in(-1,1):
  grip(m,(s_*.07,s_*.03,.36),(s_*.27,s_*.03,-.02),.055,'bf4433');m.prism('c3d1d7',[(-s_*.05,.34),(s_*.02,.46),(s_*.2,.86),(s_*.055,.80)],s_*.03-.02,s_*.03+.02,jit=.01);m.prism('f4f9fa',[(s_*.0,.5),(s_*.055,.80),(s_*.1,.80),(s_*.05,.52)],s_*.03-.024,s_*.03+.024,jit=.01)
 m.cyl(GOLD,(0,0,.40),.065,.16,rot=(pi/2,0,0),n=14);m.cyl('8a6424',(0,-.085,.40),.025,.02,rot=(pi/2,0,0),n=8)
@u('can')
def _(m):
 m.cyl('3f9ab0',(.1,0,.30),.29,.50,.25,n=22);m.cyl('5cb6ca',(.1,0,.555),.26,.035,n=22);m.cyl('2f7f93',(.1,0,.06),.30,.05,n=22);m.cyl('9fe0f0',(.1,0,.575),.2,.012,n=18)
 a=Vector((-.12,0,.2));b=Vector((-.52,0,.66));d=b-a;m.cyl('3f9ab0',(a+b)/2,.075,d.length,.04,rot=d.to_track_quat('Z','Y').to_euler(),n=12);m.cyl(GOLD,(-.55,0,.69),.05,.09,.13,rot=(0,-.75,0),n=14)
 for i in range(9):a,b=[pi*.5-(pi*1.02)*k/9 for k in(i,i+1)];p,q=[Vector((.33+cos(k)*.2,0,.36+sin(k)*.2)) for k in(a,b)];d=q-p;m.cyl(GOLD,(p+q)/2,.036,d.length*1.15,rot=d.to_track_quat('Z','Y').to_euler(),n=8)
 charm(m,(.08,-.285,.31),.72)
@u('shovel')
def _(m):
 m.push((0,0,.46),(0,.5,0));grip(m,(0,0,-.02),(0,0,.42),.05);m.cyl('a9672f',(0,0,.44),.045,.3,rot=(0,pi/2,0),n=10);m.box('4c8fb0',(0,0,-.27),(.5,.07,.44),b=.03);m.box('6db0d0',(0,-.045,-.25),(.4,.02,.32),b=.01);m.box('d5dfe3',(0,0,-.49),(.52,.075,.05),b=.01);m.pop()
@u('rake')
def _(m):
 m.push((0,0,.46),(0,.5,0));grip(m,(0,0,-.05),(0,0,.46),.048);m.box('3f9ab0',(0,0,-.09),(.2,.09,.08),b=.02)
 for i in range(7):
  k=(i-3)/3;a=Vector((k*.07,0,-.1));b=Vector((k*.34,0,-.42));d=b-a;m.cyl(GOLD,(a+b)/2,.024,d.length,rot=d.to_track_quat('Z','Y').to_euler(),n=7);m.cyl(GOLD,(b.x,-.05,b.z-.01),.022,.12,rot=(1.2,0,0),n=7)
 m.box(GOLD,(0,0,-.27),(.42,.035,.03),b=.008);m.pop()
