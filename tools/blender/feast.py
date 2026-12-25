# Things for the feasts of the year. Runs inside life.py's names and borrows the small helpers of decor.py.
import feast as FEAST
_here=os.path.dirname(os.path.abspath(sys.argv[sys.argv.index('-P')+1])) if '-P' in sys.argv else 'tools/blender'
exec(open(os.path.join(_here,'decor.py')).read().split('# ------------------------------------------------------------------ dogs')[0],globals())
SNOW='f6fbff';PINEG='2f7a4a'
def heart3(m,p,k=1,c='f0567a',rot=(0,0,0)):
 """A plump heart that stands on its tip."""
 m.push(p,rot,k);n=26;L_=[1,.94,.82,.62,.34,.0];out=[(.0212*16*sin(t)**3,.0212*(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t))) for t in [i*2*pi/n for i in range(n)]]
 for s_ in(-1,1):
  v=[(x*q,s_*.17*sqrt(max(0,1-q*q))**.8,.36+z*q+.02*(1-q)) for q in L_[:-1] for x,z in out]+[(0,s_*.17,.38)];f=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(L_)-2) for j in range(n)]+[((len(L_)-2)*n+j,(len(L_)-2)*n+(j+1)%n,len(v)-1) for j in range(n)]
  m.add(v,f if s_>0 else [tuple(reversed(q)) for q in f],c,(0,0,0),(0,0,0),True,convex=False)
 m.ball(tone(c,1.55),(-.17,-.125,.52),(.05,.02,.035),rot=(0,.6,0),n=8);m.pop()
def tier(m,h,r,c=PINEG,n=5,snow=None,at=(0,0,0),k=1):
 m.push(at,(0,0,0),k);m.cyl('7a5238',(0,0,.16),.12,.34,.1,n=9)
 for i in range(n):
  t=i/n;q=r*(1-t*.82);z=.28+(h-.3)*t;m.cyl(c if i%2 else tone(c,1.12),(0,0,z+h*.17),q,h*.36,.02 if i==n-1 else q*.32,n=16)
  for j in range(11):a=j*2*pi/11+i*.4;m.ball(tone(c,1.2 if j%2 else .95),(cos(a)*q*.95,sin(a)*q*.95,z+.03),(.1,.1,.06),n=6,m=4);snow and j%2 and m.ball(snow,(cos(a)*q*.86,sin(a)*q*.86,z+.1),(.12,.12,.05),n=7,m=4)
 m.pop()
def dots_on(m,h,r,cs,n=34,k=.055,z0=.36):
 for i in range(n):t=(i+.5)/n;a=i*2.4;q=r*(1-t*.86)*1.0;m.ball(cs[i%len(cs)],(cos(a)*q,sin(a)*q,z0+(h-.35)*t),k,n=8,m=6)
def tall_star(m,p,k=1,c='ffd84a'):m.push(p,(0,0,0),k);star(m,c,.24,.09,0,tone(c,1.35));m.pop()
def present(m,p,d,c,c2,a=0):
 x,y,z=d;m.push(p,(0,0,a));m.box(c,(0,0,z/2),d,b=.02);m.box(tone(c,1.18),(0,0,z),(x*1.06,y*1.06,z*.18),b=.02);m.box(c2,(0,0,z*.54),(x*.2,y*1.08,z*1.1));m.box(c2,(0,0,z*.54),(x*1.08,y*.2,z*1.1));[m.ball(c2,(s_*x*.2,0,z*1.18),(x*.2,y*.1,z*.13),rot=(0,s_*-.5,0),n=8) for s_ in(-1,1)];m.pop()
def gate(m,w,h,c,r=.075,n=16,fn=None):
 """Two posts and a round top; fn dresses the arc."""
 for x in(-w,w):m.cyl(c,(x,0,h/2),r,h,n=10)
 q=[(cos(pi*i/n)*w,0,h+sin(pi*i/n)*w*.62) for i in range(n+1)]
 for a,b in zip(q,q[1:]):m.rope(c,a,b,0,r*.95,1)
 if fn:[fn(i,p_) for i,p_ in enumerate([(s_*w,0,h*t) for t in(.25,.5,.75) for s_ in(-1,1)]+q)]
def cloth_pole(m,p,h,c):m.cyl(OAK,(p[0],p[1],p[2]+h/2),.035,h,n=8);m.ball(GOLD,(p[0],p[1],p[2]+h),.06,n=8)
def pumpkin(m,p,r,c='f5862c',face=False,lit='ffe07a'):
 m.push(p);[m.ball(c if i%2 else tone(c,1.12),(cos(i*pi/4.5)*r*.45,sin(i*pi/4.5)*r*.45,r*.74),(r*.62,r*.62,r*.74),n=10,m=8) for i in range(9)];m.cyl('5f8a3a',(0,0,r*1.6),r*.13,r*.42,r*.08,rot=(.2,.1,0),n=7)
 if face:[m.prism(lit,[(s_*r*.18,r*.95),(s_*r*.5,r*.95),(s_*r*.34,r*1.25)][::s_],-r*1.13,-r*.95) for s_ in(1,-1)];m.prism(lit,[(-r*.5,r*.7),(-r*.28,r*.45),(-r*.14,r*.56),(0,r*.42),(r*.14,r*.56),(r*.28,r*.45),(r*.5,r*.7),(r*.2,r*.62),(-r*.2,r*.62)],-r*1.13,-r*.95)
 m.pop()
def ghost(m,p,k=1):
 m.push(p,(0,0,0),k);m.ball('fdfdff',(0,0,.56),(.25,.23,.26),n=16,m=11);m.cyl('fdfdff',(0,0,.32),.31,.5,.25,n=18);[m.ball('eef1fb',(cos(a)*.28,sin(a)*.27,.09),(.09,.09,.09),n=8) for a in [i*.785 for i in range(8)]];[m.ball('fdfdff',(s_*.3,-.06,.4),(.1,.07,.07),rot=(0,s_*-.6,0),n=8) for s_ in(-1,1)]
 [m.ball(INK,(s_*.085,-.215,.6),(.035,.02,.05),n=8) for s_ in(-1,1)];[m.ball('ffb9cb',(s_*.15,-.195,.52),(.04,.02,.025),n=7) for s_ in(-1,1)];m.ball(INK,(0,-.225,.5),(.03,.02,.035),n=7);m.pop()
def lantern(m,p,k=1,c='e0342c'):
 m.push(p,(0,0,0),k);m.ball(c,(0,0,0),(.24,.24,.2),n=16,m=10);[m.ball(tone(c,1.2),(cos(a)*.03,sin(a)*.03,0),(.222,.222,.205),n=4,m=8) for a in(0,)];[m.cyl(GOLD,(0,0,z),.1,.05,n=12) for z in(-.19,.19)];m.cyl('ffcf3f',(0,0,-.3),.02,.2,.05,n=6);m.pop()
def ribbon(m,p,k=1,c=('d8303c','ffffff','2f5fb0')):
 m.push(p,(0,0,0),k);[m.cyl(c[i],(0,-.02-.02*i,0),.2-.055*i,.05,rot=(pi/2,0,0),n=18) for i in range(3)];[m.box(c[i%3],(-.07+i*.07,0,-.26),(.06,.03,.3),rot=(0,(1-i)*.12,0)) for i in range(3)];m.pop()
def egg(m,p,k,c,c2,rot=(0,0,0)):
 m.push(p,rot,k);m.ball(c,(0,0,.3),(.22,.22,.3),n=16,m=12);[ring(m,c2,(0,0,z),r,.022,n=18) for z,r in((.22,.215),(.38,.212))];[m.ball(c2,(cos(a)*.218,sin(a)*.218,.3),(.032,.032,.032),n=6) for a in [i*.785 for i in range(8)]];m.pop()
def seat(m,c,w=1.7):
 m.box(c,(0,0,.42),(w,.5,.08),b=.03);m.box(c,(0,.24,.74),(w,.08,.5),b=.03);[m.box(tone(c,.75),(s_*w*.42,0,.2),(.09,.42,.4),b=.02) for s_ in(-1,1)]
def hut2(m,c,rc,sign=None):kennel(m,(0,.1,0),0,c,rc,1.5);bowl(m,(.76,-.72,0))
FD={}
def fd(k):
 def wrap(fn):item(k)(fn);FD[k]=fn;return fn
 return wrap
# ------------------------------------------------------------------ Christmas
@fd('xmastree')
def _(m):
 tier(m,3.1,1.0,PINEG,7);dots_on(m,3.1,1.02,['e8404a','ffd84a','8fd4f5','ffffff','f59ab5'],46,.062);tall_star(m,(0,0,3.34),1.25)
 for j in range(3):q=[(cos(i*.35+j)*(.98-j*.27)*1.02,sin(i*.35+j)*(.98-j*.27)*1.02,.62+j*.72+i*.012) for i in range(19)];[m.rope('ffe9a8',a,b,.02,.016,2) for a,b in zip(q,q[1:])]
 present(m,(.62,-.62,0),(.36,.32,.26),'4fb0e8','ffffff',.3);present(m,(-.6,-.66,0),(.42,.34,.2),'e8404a','ffd84a',-.2);present(m,(.1,-.9,0),(.26,.24,.3),'7cc242','ffffff',.1)
@fd('xmasgifts')
def _(m):
 present(m,(-.12,.1,0),(.56,.46,.34),'d8303c','ffd84a',.1);present(m,(.26,-.18,0),(.36,.36,.28),'2f8a4a','ffffff',-.3);present(m,(-.22,-.28,0),(.3,.26,.2),'f7f3ea','d8303c',.4);present(m,(-.1,.1,.4),(.34,.3,.26),'4fb0e8','ffffff',-.25)
@fd('candycane')
def _(m):
 q=[(0,0,.0+i*.13) for i in range(9)]+[(.22-.22*cos(a),0,1.04+.24*sin(a)) for a in [i*pi/7 for i in range(1,8)]]+[(.44,0,.92)]
 for i,(a,b) in enumerate(zip(q,q[1:])):m.rope('e0303c' if i%2 else 'fffdf8',a,b,0,.085,1);m.ball('e0303c' if i%2 else 'fffdf8',b,.084,n=10,m=7)
 m.ball(SNOW,(0,0,.04),(.34,.3,.12),n=14);ribbon(m,(0,-.1,.62),1.1,('2f8a4a','ffd84a','2f8a4a'))
@fd('xmasarch')
def _(m):
 def dress(i,p):
  [m.ball(PINEG if j%2 else '3f9a5a',(p[0]+cos(j*2.1)*.1,p[1]+sin(j*2.1)*.1,p[2]),(.14,.14,.12),n=7,m=5,rough=.1) for j in range(4)];m.ball(['ffd84a','e8404a','8fd4f5','f59ab5'][i%4],(p[0],p[1]-.17,p[2]),.06,n=9)
 gate(m,1.22,1.55,'8a5636',.07,16,dress);ribbon(m,(0,-.28,2.3),2.0,('d8303c','f0606a','d8303c'));[tier(m,.95,.34,PINEG,4,SNOW,(s_*1.22,-.02,0)) for s_ in()];[m.ball(SNOW,(s_*1.22,0,.05),(.3,.26,.12),n=12) for s_ in(-1,1)]
@fd('xmaskennel')
def _(m):
 hut2(m,'c0392f','2f6a45');[m.ball(SNOW,(0,-.62+i*.24,1.55),(.3+.04*(i%2),.2,.11),n=11) for i in range(7)];[m.ball(SNOW,(s_*(.62+.03*(i%2)),-.6+i*.27,.98),(.13,.17,.07),rot=(0,s_*.8,0),n=9) for s_ in(-1,1) for i in range(6)];lights(m,(-.74,-.72,.92),(.74,-.72,.92),.14,11,('ffd84a','e8404a','7cc242','8fd4f5'));ring(m,PINEG,(0,-.72,1.12),.17,.055,(pi/2,0,0),16);m.ball('e8404a',(0,-.78,.96),.06);tier(m,.8,.28,PINEG,4,SNOW,(-.76,-.55,0))
@fd('gingerhouse')
def _(m):
 G_='b5703a';I_='fffaf2';m.box(G_,(0,.1,.5),(1.36,1.2,1.0),b=.05);m.prism(G_,[(-.68,.98),(.68,.98),(0,1.62)],-.5,.7)
 for s_ in(-1,1):m.push((s_*.4,.1,1.34),(0,s_*.76,0));m.box('8f5226',(0,0,0),(1.05,1.5,.1),b=.03);[m.ball(['e8404a','7cc242','ffd84a','f59ab5','8fd4f5'][(i+j)%5],(-.36+i*.24,-.55+j*.37,.07),(.08,.08,.05),n=8,m=5) for i in range(4) for j in range(4)];m.pop()
 [m.ball(I_,(x,-.62,1.0+.62*(1-abs(x)/.72)+.02),(.09,.06,.08),n=8) for x in [-.72+i*.144 for i in range(11)]];m.box('6a3a1c',(0,-.52,.34),(.42,.04,.6),b=.02);[m.ball(I_,(cos(a)*.23,-.53,.62+sin(a)*.1),.045,n=7) for a in [i*pi/6 for i in range(7)]]
 for s_ in(-1,1):m.box('ffe07a',(s_*.44,-.51,.62),(.22,.03,.24));[m.box(I_,(s_*.44+x,-.53,.62+z),d) for x,z,d in((0,0,(.03,.02,.24)),(0,0,(.22,.02,.03)))];m.push((s_*.7,-.62,0),k=.62);FD['candycane'](m);m.pop()
 m.ball(SNOW,(0,-.72,.03),(.7,.2,.06),n=14)
@fd('nutcracker')
def _(m):
 disc(m,'5a3b28',(0,0,.06),.32,.12);[m.cyl('24405f',(s_*.1,0,.33),.085,.44,n=10) for s_ in(-1,1)];[m.ball(INK,(s_*.1,-.05,.14),(.1,.14,.07),n=9) for s_ in(-1,1)];m.cyl('d8303c',(0,0,.74),.2,.44,.23,n=16);m.cyl(GOLD,(0,0,.56),.215,.06,n=16);[m.ball(GOLD,(s_*.07,-.21,.66+i*.12),.025,n=6) for s_ in(-1,1) for i in range(3)]
 [m.cyl('d8303c',(s_*.29,0,.76),.065,.42,rot=(0,s_*-.18,0),n=9) for s_ in(-1,1)];[m.ball(GOLD,(s_*.26,0,.97),(.09,.1,.05),n=9) for s_ in(-1,1)];m.ball('f2c7a0',(0,0,1.12),(.18,.17,.18),n=14);m.box('fffdf8',(0,-.16,1.03),(.2,.05,.14),b=.03);[m.ball('fffdf8',(s_*.07,-.18,1.1),(.07,.03,.03),rot=(0,s_*.4,0),n=8) for s_ in(-1,1)];[m.ball(INK,(s_*.07,-.165,1.17),.022,n=6) for s_ in(-1,1)]
 m.cyl('2d2a33',(0,0,1.4),.19,.3,.2,n=16);m.cyl(GOLD,(0,0,1.28),.2,.05,n=16);m.ball(GOLD,(0,-.2,1.42),(.05,.02,.06),n=8);m.cyl('2d2a33',(0,-.14,1.27),.14,.03,n=12)
@fd('reindeer')
def _(m):
 S_='e0b45a';D_='c0913c';m.cyl(S_,(0,.1,.66),.2,.66,.18,rot=(pi/2,0,0),n=12);[m.cyl(S_,(x,y,.3),.055,.6,.07,rot=(0,x*.4,0),n=8) for x in(-.13,.13) for y in(-.15,.36)];m.cyl(S_,(0,-.26,.98),.09,.52,.12,rot=(.45,0,0),n=10);m.ball(S_,(0,-.42,1.24),(.12,.21,.12),n=11);m.ball('e8404a',(0,-.62,1.24),.055)
 [(m.cyl(D_,(s_*.16,-.32,1.5),.03,.44,.02,rot=(0,s_*.5,0),n=6),m.cyl(D_,(s_*.27,-.38,1.52),.022,.22,.015,rot=(.6,s_*.1,0),n=5),m.cyl(D_,(s_*.24,-.26,1.6),.022,.2,.012,rot=(-.6,s_*.9,0),n=5)) for s_ in(-1,1)];[m.ball(INK,(s_*.09,-.48,1.3),.022,n=6) for s_ in(-1,1)]
 [ring(m,'d8303c',p,r,.03,rot,16) for p,r,rot in(((0,-.24,.9),.13,(.45,0,0)),((0,-.08,.66),.2,(pi/2,0,0)),((0,.28,.66),.19,(pi/2,0,0)))];m.ball('d8303c',(0,-.38,.86),(.1,.05,.07));[m.blade(D_,(0,.42,.7),.24,.03,.12,1.57+R.uniform(-.5,.5)) for _ in range(6)]
@fd('silverfir')
def _(m):tier(m,2.7,.86,'7fa8a8',7,'f3fbff');[m.ball('dff2ff',(cos(i*2.4)*.8*(1-i/26),sin(i*2.4)*.8*(1-i/26),.45+i*.085),.04,n=6) for i in range(24)];m.ball(SNOW,(0,0,.03),(.8,.75,.08),n=16)
@fd('poinsettia')
def _(m):
 m.box('8a5a3a',(0,0,.1),(1.86,.84,.2),b=.05);m.box('fbf6ea',(0,0,.18),(1.92,.9,.07),b=.03);m.box(SOIL,(0,0,.21),(1.72,.7,.04))
 for i in range(5):
  for j in range(2):
   x=-.7+i*.35+(j%2)*.1;y=-.16+j*.32;z=.44+.06*j;tuft(m,(x,y,.2),1.1,'2f7a3f',5);c='e02f3c' if (i+j)%3 else 'fff3ea';[m.ball(c if k%2 else tone(c,.86),(x+cos(k*.9)*.1,y+sin(k*.9)*.1,z-.02*(k%2)),(.1,.045,.02),rot=(0,.25,k*.9),n=6,m=4) for k in range(7)];[m.ball('ffd84a',(x+cos(k*2)*.025,y+sin(k*2)*.025,z+.03),.02,n=5,m=3) for k in range(3)]
@fd('sleigh')
def _(m):
 for y in(-.42,.42):m.rope(GOLD,(-1.2,y,.1),(1.05,y,.1),0,.045,6);[m.rope(GOLD,a,b,0,.045,1) for a,b in(((1.05,y,.1),(1.3,y,.24)),((1.3,y,.24),(1.34,y,.5)),((1.34,y,.5),(1.18,y,.64)))];[m.cyl(GOLD,(x,y,.24),.03,.3,n=6) for x in(-.8,0,.7)]
 m.box('c0303a',(-.1,0,.62),(1.9,.9,.5),b=.14);m.box('a02530',(-.92,0,.98),(.26,.9,.62),b=.1);m.box('d8404a',(.88,0,.86),(.2,.86,.36),b=.08);m.box('f3e3c3',(-.42,0,.9),(.66,.7,.16),b=.06);[m.box(GOLD,(-.1,s_*.455,.8),(1.8,.03,.05)) for s_ in(-1,1)];star(m,GOLD,.01,.01,.6)
 m.ball('8a5a38',(.35,.02,1.08),(.4,.36,.38),n=14,rough=.05);[present(m,p,(.24,.22,.22),c,c2,a) for p,c,c2,a in(((.2,-.12,1.32),'4fb0e8','ffffff',.3),((.48,.1,1.32),'7cc242','ffd84a',-.4),((.62,-.2,1.0),'f59ab5','ffffff',.2))];m.push((-.42,-.05,.98));bone(m,(0,-.32,.1),.4,(0,0,.3));m.pop()
# ------------------------------------------------------------------ New Year
@fd('fireworks')
def _(m):
 m.box(OAK,(0,0,.14),(1.7,.6,.12),b=.03);m.box(PALE,(0,.12,.5),(1.7,.07,.08),b=.02);[m.box(OAK,(s_*.78,.12,.34),(.08,.08,.5)) for s_ in(-1,1)]
 for i,(c,c2) in enumerate((('e8404a','ffd84a'),('4a6fd8','ffffff'),('ffb03f','e8404a'),('8f5fd0','ffd84a'),('3fa88c','ffffff'))):
  x=-.62+i*.31;m.cyl('e6d3a8',(x,-.02,.5),.015,.7,n=5);m.cyl(c,(x,-.02,.95),.085,.46,n=12);[m.cyl(c2,(x,-.02,z),.088,.05,n=12) for z in(.84,1.06)];m.cyl(c2,(x,-.02,1.27),.11,.2,.0,n=12)
 [tall_star(m,(x,.0,z),k,c) for x,z,k,c in((-.5,1.85,.8,'ffd84a'),(.15,2.05,1,'ff8ab0'),(.66,1.75,.7,'8fd4f5'))]
@fd('midnight')
def _(m):
 disc(m,'cfc8b6',(0,0,.08),.42,.16);m.cyl('24405f',(0,0,.8),.12,1.4,.09,n=12);m.cyl(GOLD,(0,0,.22),.17,.1,n=14);m.cyl('24405f',(0,0,1.76),.42,.2,rot=(pi/2,0,0),n=26);m.cyl('fffaf0',(0,-.11,1.76),.36,.03,rot=(pi/2,0,0),n=26);[m.box(GOLD,(sin(a)*.3,-.135,1.76+cos(a)*.3),(.04,.02,.05),rot=(0,a,0)) for a in [i*pi/6 for i in range(12)]]
 m.box(INK,(0,-.14,1.88),(.035,.02,.24));m.box(INK,(-.035,-.145,1.86),(.03,.02,.2),rot=(0,-.35,0));m.ball(GOLD,(0,-.15,1.76),.035);tall_star(m,(0,0,2.34),.9);[m.ball(['ffd84a','c9d4ff'][i%2],(cos(i*2.4)*.34,sin(i*2.4)*.3,.2+.02*i),.03,n=6) for i in range(8)]
@fd('partytable')
def _(m):
 m.box('fdfbf6',(0,0,.62),(1.8,.8,.08),b=.03);[m.box('3f4fa0',(0,s_*.4,.42),(1.8,.03,.42)) for s_ in(-1,1)];[m.box('3f4fa0',(s_*.9,0,.42),(.03,.8,.42)) for s_ in(-1,1)];[m.ball('ffd84a',(-.8+i*.2,-.42,.6-.05*(i%2)),.035,n=6) for i in range(9)]
 m.cyl('f7e3b0',(-.5,.05,.78),.2,.22,n=16);m.cyl('fffaf0',(-.5,.05,.92),.21,.06,n=16);m.cyl('ffd84a',(-.5,.05,1.04),.02,.18,n=6);[bowl(m,(x,-.15,.66),c) for x,c in((.0,'e8606a'),(.42,'4fb0e8'))];m.push((.1,.18,.66),k=.45);bone(m,(0,0,.1),1.1,(pi/2,0,0));m.pop();m.cyl('4fb0e8',(.7,.12,.86),.12,.36,.0,n=14);m.ball('f59ab5',(.7,.12,1.05),.045);lights(m,(-.9,-.42,.36),(.9,-.42,.36),.08,10)
@fd('confettitree')
def _(m):blossom_tree(m,('4a5fd0','7f95f0','c9d4ff','ffe07a'),spots='ff8ab0',petals=False);[m.ball(['ffd84a','ff8ab0','8fd4f5','ffffff'][i%4],(cos(i*2.4)*(.2+.028*i),sin(i*2.4)*(.2+.028*i),.02),(.05,.035,.01),rot=(0,0,i),n=5,m=3) for i in range(30)]
@fd('icedogart')
def _(m):disc(m,'dff2fa',(0,0,.16),.42,.32,8);puppy(m,(0,.02,.32),1.25,'a9def2','dff5fd');[m.cyl('e6fbff',(cos(a)*.38,sin(a)*.36,.38),.03,.2,.0,n=5) for a in(0,1.2,2.6,3.9,5.2)]
# ------------------------------------------------------------------ friendship days
@fd('heartarch')
def _(m):
 def dress(i,p):heart3(m,(p[0],-.02,p[2]-.12),.62,['f0567a','ff9ab5','ffffff','d83a60'][i%4]) if i<6 or i%2 else m.ball('6fae4a',(p[0],0,p[2]),(.12,.1,.1),n=7)
 gate(m,1.2,1.35,'fff3ea',.07,18,dress);heart3(m,(0,-.12,2.0),1.35);[flower(m,(s_*1.2+x,-.2,0),'ff9ab5') for s_ in(-1,1) for x in(-.12,.14)]
@fd('lovebench')
def _(m):seat(m,'f7a8b8',1.7);heart3(m,(0,.2,.84),1.1,'f0567a');[heart3(m,(s_*.55,.2,.86),.6,'ffffff') for s_ in(-1,1)];m.ball('fff3ea',(-.5,-.02,.54),(.22,.2,.1),n=10);rosebud(m,(.62,-.1,.52),.08,'e8405a')
@fd('hearttree')
def _(m):
 trunk(m,1.2,.15);C_=['e8486a','f77f9c','ffb0c2','ffe3ea']
 for i in range(120):
  t=i/120*2*pi;q=.35+.65*((i*7)%10)/10;x=.058*16*sin(t)**3*q;z=.058*(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t))*q+1.95;m.ball(C_[i%4],(x,R.uniform(-.26,.26)*(1.2-q),z),(.19,.2,.17),n=7,m=5,rough=.1)
 [heart3(m,(cos(a)*.6,-.45+sin(a)*.2,.02),.2,'f77f9c',(1.2,0,a)) for a in(.3,1.9,3.3,5)]
@fd('heartbed')
def _(m):
 m.box('8a5a3a',(0,0,.1),(1.86,.84,.2),b=.05);m.box(SOIL,(0,0,.19),(1.76,.74,.04))
 for i in range(30):t=i/30*2*pi;q=1 if i%3 else .5;x=.047*16*sin(t)**3*q;y=(.024*(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t))+.05)*q;m.cyl(LEAF,(x,y,.28),.02,.16,n=4);rosebud(m,(x,y,.4),.1,'e8344f' if q==1 else 'ffb0c2')
 [tuft(m,(R.uniform(-.8,.8),R.uniform(-.3,.3),.2),.8) for _ in range(12)]
@fd('lovefount')
def _(m):
 disc(m,'f3e6e0',(0,0,.14),.92,.28,24);disc(m,'9fdcf0',(0,0,.285),.78,.03,24);m.cyl('f3e6e0',(0,0,.5),.14,.6,.1,n=14);disc(m,'f3e6e0',(0,0,.8),.46,.09,20);disc(m,'9fdcf0',(0,0,.85),.38,.02,20);heart3(m,(0,0,.86),1.25,'f0567a')
 [m.rope('d5f3fc',(cos(a)*.42,sin(a)*.42,.86),(cos(a)*.62,sin(a)*.62,.3),-.12,.022,5) for a in [i*pi/4 for i in range(8)]];[m.ball('ff9ab5',(cos(i*2)*.55,sin(i*2)*.55,.31),(.07,.05,.012),n=6,m=3) for i in range(7)]
# ------------------------------------------------------------------ Lunar New Year
@fd('redlanterns')
def _(m):[cloth_pole(m,(x,0,0),2.05,OAK) for x in(-1.36,1.36)];q=m.rope('7a3a1c',(-1.36,0,1.98),(1.36,0,1.98),.18,.018,10);[lantern(m,(p.x,0,p.z-.3),.86,'e0342c' if i%2 else 'f04a34') for i,p in enumerate([q[2],q[4],q[6],q[8]])];[flower(m,(s_*1.36,-.14,0),'ffcf3f') for s_ in(-1,1)]
@fd('moongate')
def _(m):
 W_='f7f0e4';n=30
 for i in range(n):
  a=-1.0+i*(2*pi-1.14)/(n-1)+.0;p=(cos(a+pi/2+pi+.57)*1.0,0,1.22+sin(a+pi/2+pi+.57)*1.0);m.box(W_,(cos(i*2*pi/n)*1.12,0,1.2+sin(i*2*pi/n)*1.12),(.3,.34,.3),rot=(0,-i*2*pi/n,0),b=.03) if sin(i*2*pi/n)>-.86 else None
 [m.box(W_,(s_*1.24,0,.42),(.42,.36,.84),b=.04) for s_ in(-1,1)];ring(m,'c0392f',(0,-.19,1.2),.98,.05,(pi/2,0,0),34)
 for s_ in(-1,1):m.push((s_*.72,0,2.5),(0,s_*.32,0));m.box('2f6a5a',(0,0,0),(1.55,.62,.1),b=.03);[m.cyl('3f8a74',(-.7+i*.2,0,.06),.045,.64,rot=(pi/2,0,0),n=6) for i in range(8)];m.pop();m.ball(GOLD,(s_*1.5,0,2.3),.09)
 m.ball(GOLD,(0,0,2.8),.12);[lantern(m,(s_*1.32,-.28,1.75),.7) for s_ in(-1,1)]
@fd('plumtree')
def _(m):
 K='5a4038';q=[(0,0,0),(.12,0,.5),(-.08,.03,.95),(.18,0,1.4),(.02,0,1.8)];[m.cyl(K,((a[0]+b[0])/2,(a[1]+b[1])/2,(a[2]+b[2])/2),.14-.022*i,sqrt(sum((b[j]-a[j])**2 for j in range(3)))*1.08,.12-.022*i,rot=(Vector(b)-Vector(a)).to_track_quat('Z','Y').to_euler(),n=9) for i,(a,b) in enumerate(zip(q,q[1:]))]
 T_=[((.12,0,.6),(.85,-.1,1.15)),((-.06,0,.95),(-.88,-.05,1.5)),((.16,0,1.35),(.82,.1,1.9)),((.05,0,1.7),(-.5,.1,2.2)),((0,0,1.75),(.3,-.1,2.35)),((-.4,0,1.2),(-.75,-.3,1.95))]
 for a,b in T_:
  m.rope(K,a,b,-.05,.045,4)
  for i in range(13):t=.25+.75*i/13;p=[a[j]+(b[j]-a[j])*t+R.uniform(-.13,.13) for j in range(3)];c=R.choice(['f0708f','ff9ab5','ffd3de','e8486a']);[m.ball(c,(p[0]+cos(k*1.257)*.055,p[1]-.02,p[2]+sin(k*1.257)*.055),(.05,.035,.05),n=6,m=4) for k in range(5)];m.ball('ffd84a',(p[0],p[1]-.05,p[2]),.022,n=5,m=3)
 [m.ball(R.choice(['ff9ab5','ffd3de']),(R.uniform(-.8,.8),R.uniform(-.7,.7),.012),(.045,.03,.008),n=5,m=3) for _ in range(22)]
@fd('mandarins')
def _(m):m.cyl('c0392f',(0,0,.2),.2,.4,.28,n=16);m.cyl(GOLD,(0,0,.38),.29,.05,n=16);m.cyl('7a5238',(0,0,.55),.04,.4,n=7);[m.ball(['3f8a42','559f4c'][i%2],(cos(i*2.4)*.21*(1-(i/22)*.7),sin(i*2.4)*.21*(1-(i/22)*.7),.72+i*.032),(.17,.17,.14),n=7,m=5,rough=.1) for i in range(22)];[m.ball('ff9a2e',(cos(i*2.4)*.34*(1-i/20),sin(i*2.4)*.34*(1-i/20),.72+i*.047),.075,n=9) for i in range(16)];ribbon(m,(0,-.3,.28),.6,('ffcf3f','e0342c','ffcf3f'))
@fd('luckdragon')
def _(m):
 for i in range(17):x=-1.25+i*.14;z=.78+.17*sin(i*.75);m.ball('e0342c' if i%2 else 'f5a52c',(x,0,z),(.13,.19,.2),n=12,m=8);m.cyl('ffcf3f',(x,0,z+.2),.05,.12,.0,n=6);i%4==2 and m.cyl(OAK,(x,0,z/2-.06),.028,z-.12,n=6)
 m.push((1.2,-.02,1.02),(0,.1,0));m.ball('e0342c',(0,0,0),(.27,.26,.23),n=14);m.box('ffcf3f',(.22,0,-.07),(.28,.34,.12),b=.05);[m.ball('fffdf6',(.12,s_*.17,.13),.085,n=9) for s_ in(-1,1)];[m.ball(INK,(.18,s_*.19,.14),.04,n=7) for s_ in(-1,1)];[m.cyl(GOLD,(-.04,s_*.13,.3),.045,.28,.01,rot=(0,-.4,0),n=7) for s_ in(-1,1)];[m.ball('fffdf6',(.3,-.12+i*.08,-.15),(.025,.025,.04),n=5) for i in range(4)];[m.rope('ffcf3f',(.3,s_*.16,-.02),(.55,s_*.3,.1),.08,.014,4) for s_ in(-1,1)];[m.ball('3fa88c',(-.18,sin(a)*.24,cos(a)*.24),(.09,.09,.09),n=7) for a in [i*.6-1.5 for i in range(6)]];m.pop()
 m.cyl('ffcf3f',(-1.4,0,.82),.05,.3,.0,rot=(0,-1.5,0),n=7)
# ------------------------------------------------------------------ Easter
EGGS=[('ffd84a','ffffff'),('b9a0e8','ffe07a'),('8fd6a0','ffffff'),('ff9ab5','fff3c0'),('8fd4f5','ffffff'),('f5a53c','ffe9a8')]
def basket(m,p,k=1,c='c98f4e'):
 m.push(p,(0,0,0),k);m.cyl(c,(0,0,.16),.26,.32,.36,n=18);[ring(m,tone(c,.8 if i%2 else 1.2),(0,0,.05+i*.08),.275+.022*i,.028,n=20) for i in range(4)];ring(m,tone(c,.85),(0,0,.33),.35,.03,(pi/2,0,0),22);[m.blade('7cc242',(cos(i)*.2,sin(i)*.2,.28),.12,.03,.05,i) for i in range(12)];m.pop()
@fd('eggbasket')
def _(m):basket(m,(0,0,0),1.15);[egg(m,(cos(i*1.05)*.18,sin(i*1.05)*.15-.02,.28),.55,*EGGS[i%6],(sin(i*1.05)*-.5,cos(i*1.05)*.5,0)) for i in range(6)];egg(m,(0,-.02,.36),.6,*EGGS[1]);ribbon(m,(0,-.4,.2),.7,('b9a0e8','ffe07a','b9a0e8'));flower(m,(.36,-.3,0),'ffd84a')
@fd('eggtree')
def _(m):
 trunk(m,1.25,.12,'a5805c');[m.ball(['8fcf5a','a9dc78','7cbf4a'][i%3],(cos(i*2.4)*.62*(i/20)**.5,sin(i*2.4)*.62*(i/20)**.5,1.6+.35*cos(i*.5)*(1-i/24)),(.3,.3,.24),n=8,m=6,rough=.12) for i in range(20)]
 for i in range(13):a=i*2.4;r=.45+.42*(i%4)/4;z=1.2+.09*(i%5);m.cyl('fffaf0',(cos(a)*r,sin(a)*r,z+.2),.008,.24,n=4);egg(m,(cos(a)*r,sin(a)*r,z-.16),.52,*EGGS[i%6])
 [flower(m,(cos(a)*.5,sin(a)*.45,0),['ffd84a','ffffff'][i%2]) for i,a in enumerate((0,1,2.2,3.6,4.7,5.6))]
@fd('bunnystatue')
def _(m):
 C_='f7efe2';disc(m,'8fd6a0',(0,0,.07),.42,.14);m.ball(C_,(0,.06,.44),(.27,.26,.32),n=16,m=11);m.ball(C_,(0,-.05,.9),(.21,.2,.2),n=15,m=11);[(m.ball(C_,(s_*.09,0,1.26),(.065,.05,.24),rot=(0,s_*.14,0),n=10,m=8),m.ball('f7b3c4',(s_*.09,-.04,1.26),(.035,.025,.18),rot=(0,s_*.14,0),n=9)) for s_ in(-1,1)];[m.ball(C_,(s_*.14,-.2,.17),(.1,.16,.07),n=10) for s_ in(-1,1)];[m.ball(INK,(s_*.08,-.23,.94),.026,n=7) for s_ in(-1,1)];m.ball('f08aa0',(0,-.25,.87),.028,n=7);[m.ball(C_,(s_*.045,-.23,.83),(.045,.03,.035),n=8) for s_ in(-1,1)]
 egg(m,(0,-.27,.34),.55,*EGGS[1]);[m.ball(C_,(s_*.14,-.27,.46),(.055,.09,.055),n=8) for s_ in(-1,1)];m.ball('ffffff',(0,.34,.36),.09)
@fd('bunnyhouse')
def _(m):
 hut2(m,'ffd3de','8fd6a0');[(m.ball('fffaf5',(s_*.26,-.45,1.62),(.1,.07,.36),rot=(0,s_*.2,0),n=11,m=9),m.ball('f7a8bc',(s_*.26,-.51,1.62),(.055,.03,.27),rot=(0,s_*.2,0),n=10,m=8)) for s_ in(-1,1)];m.ball('fffaf5',(0,.86,.4),.16);[egg(m,(x,-.86,0),.55,*EGGS[i],(0,.0,0)) for i,x in enumerate((-.85,-.62))];m.ball('f08aa0',(0,-.75,1.08),(.06,.03,.045))
@fd('daffodils')
def _(m):
 flowerbox(m,['ffd84a','ffe98a','fff6c8'],'daisy');[m.cyl('ff9a2e',(-.7+i*.35+(j%2)*.09,-.28+j*.24,.56+.1*j),.03,.09,.05,rot=(pi/2,0,0),n=8) for i in range(5) for j in range(3)]
@fd('chickcart')
def _(m):
 m.box('8fd6e6',(0,0,.44),(1.3,.7,.3),b=.05);[m.box('6fc0d4',(-.5+i*.25,-.36,.44),(.03,.02,.28)) for i in range(5)];[(m.cyl(OAK,(x,y,.24),.24,.07,rot=(pi/2,0,0),n=16),m.cyl(GOLD,(x,y*1.12,.24),.07,.04,rot=(pi/2,0,0),n=8)) for x in(-.4,.4) for y in(-.4,.4)];m.cyl(OAK,(.9,0,.62),.03,.6,rot=(0,1.1,0),n=6)
 for i,(x,y) in enumerate(((-.42,-.1),(0,-.16),(.42,-.08),(-.2,.16),(.22,.16))):m.ball('ffd84a',(x,y,.68),(.16,.15,.15),n=12);m.ball('ffe07a',(x,y-.05,.86),.115,n=12);m.cyl('f5862c',(x,y-.18,.85),.03,.08,.0,rot=(pi/2,0,0),n=6);[m.ball(INK,(x+s_*.045,y-.14,.89),.017,n=5) for s_ in(-1,1)];m.ball('ffb8d2' if i%2 else '8fd6a0',(x,y,.98),(.05,.05,.03),n=7)
# ------------------------------------------------------------------ spring parade
RWB=('d8303c','ffffff','2f5fb0')
@fd('ribbonpole')
def _(m):
 disc(m,'fffaf0',(0,0,.08),.3,.16);m.cyl('ffffff',(0,0,1.45),.06,2.7,.05,n=12);[m.cyl('d8303c',(0,0,.3+i*.36),.063,.12,n=12) for i in range(7)];ring(m,LEAF,(0,0,2.45),.34,.07,n=18);[m.ball(['d8303c','ffffff','ffd84a','2f5fb0'][i%4],(cos(i*.7)*.36,sin(i*.7)*.36,2.5),.07,n=8) for i in range(9)];m.ball(GOLD,(0,0,2.86),.11)
 for i in range(8):a=i*pi/4;q=[Vector((cos(a+.5*t)*(.34+.6*t),sin(a+.5*t)*(.34+.6*t),2.4-2.15*t**1.3)) for t in [j/7 for j in range(8)]];[m.rope(RWB[i%3],u,v,0,.028,1) for u,v in zip(q,q[1:])]
@fd('brassstage')
def _(m):
 disc(m,'f3e3c3',(0,0,.14),.96,.28,8);disc(m,'d8303c',(0,0,.3),.86,.05,8);[m.cyl('ffffff',(cos(a)*.8,sin(a)*.8,1.0),.045,1.4,n=8) for a in [i*pi/4+pi/8 for i in range(8)] if sin(a)>-.8];m.cyl('2f5fb0',(0,0,1.95),1.05,.5,.05,n=8);[m.ball('ffd84a',(cos(i*pi/8)*.98,sin(i*pi/8)*.98,1.7),.045,n=6) for i in range(16)];m.ball(GOLD,(0,0,2.24),.09)
 m.cyl('d8303c',(-.3,-.15,.55),.2,.26,rot=(pi/2,0,0),n=18);m.cyl('fffaf0',(-.3,-.29,.55),.18,.02,rot=(pi/2,0,0),n=18);m.cyl(GOLD,(.25,-.1,.78),.03,.5,rot=(0,1.2,.4),n=8);m.cyl(GOLD,(.5,-.2,.88),.05,.18,.17,rot=(0,1.2,.4),n=14);[m.cyl(INK,(.3,.25,.6),.015,.6,n=5)];m.box('fffaf0',(.3,.2,.9),(.3,.02,.22),rot=(-.3,0,0));lights(m,(-.74,-.36,1.62),(.74,-.36,1.62),.18,9,RWB)
@fd('ribbonarch')
def _(m):
 gate(m,1.22,1.5,'ffffff',.07,18,lambda i,p:ribbon(m,(p[0],-.08,p[2]),.72) if i<6 or i%3==0 else m.ball(['6fae4a','8fcf5a'][i%2],(p[0],0,p[2]),(.13,.1,.11),n=7));ribbon(m,(0,-.16,2.3),1.7);[bed(m,s_*1.2,-.3,.4,.28) for s_ in()]
@fd('waffles')
def _(m):
 m.box('fff3dd',(0,.0,.48),(1.7,.76,.9),b=.05);[m.box('d8303c',(-.75+i*.3,-.385,.44),(.14,.02,.8)) for i in range(6)];m.box(OAK,(0,-.05,.95),(1.84,.9,.08),b=.03);[m.cyl('ffffff',(s_*.8,.25,1.45),.035,1.0,n=7) for s_ in(-1,1)];[m.box('d8303c' if i%2 else 'ffffff',(-.75+i*.215,.0,1.95),(.215,1.0,.07),rot=(.18,0,0)) for i in range(8)]
 for x,z in((-.45,1.02),(-.45,1.07),(.05,1.02)):[m.ball('e3a94e',(x+cos(a)*.13,-.12+sin(a)*.13,z),(.12,.12,.035),n=8,m=5) for a in [i*pi/2.5 for i in range(5)]];m.ball('e8404a',(x,-.12,z+.04),(.08,.08,.03),n=8)
 m.cyl('3f4a55',(.55,.02,1.08),.2,.12,n=18);m.cyl('5d6b74',(.55,.02,1.15),.19,.03,n=18);m.ball('fffaf0',(-.05,.18,1.08),(.12,.12,.1),n=9)
@fd('springbed')
def _(m):flowerbox(m,['e0303c','fffdf8','3f6fd0'],'tulip')
# ------------------------------------------------------------------ midsummer
@fd('bonfire')
def _(m):
 [m.ball('a39c8c',(cos(a)*.78,sin(a)*.72,.08),(.17,.15,.13),n=8,rough=.1) for a in [i*2*pi/13 for i in range(13)]];[m.cyl(R.choice(['8a5636','7a4a30']),(cos(a)*.26,sin(a)*.26,.55),.07,1.25,.05,rot=(-sin(a)*.42,cos(a)*-.42 if 0 else -cos(a)*.42,0) if 0 else (sin(a)*.42,-cos(a)*.42,0),n=8) for a in [i*2*pi/9 for i in range(9)]]
 for c,k,z in(('ff7a2e',1,.55),('ffb03f',.72,.5),('ffe07a',.45,.46)):[(m.cyl(c,(cos(i*2.1)*.2*k,sin(i*2.1)*.2*k-.22*(1-k),z+(.36+.1*(i%3))*k),.17*k,(.72+.3*(i%3))*k,.0,rot=(.16*sin(i*2.1),-.16*cos(i*2.1)*-1,0),n=9),m.ball(c,(cos(i*2.1)*.2*k,sin(i*2.1)*.2*k-.22*(1-k),z),.17*k,n=9,m=6)) for i in range(6)]
 [m.ball('ffd84a',(R.uniform(-.4,.4),R.uniform(-.3,.3),R.uniform(1.4,2.0)),.025,n=5) for _ in range(9)]
@fd('flowerpole')
def _(m):
 disc(m,'a39c8c',(0,0,.06),.34,.12,12);m.cyl('6fae4a',(0,0,1.4),.075,2.7,n=10);[m.ball(['6fae4a','8fcf5a'][i%2],(cos(i*2.4)*.08,sin(i*2.4)*.08,.15+i*.055),(.09,.09,.06),n=6,m=4) for i in range(48)];m.rope('6fae4a',(-.75,0,2.2),(.75,0,2.2),0,.07,8)
 for s_ in(-1,1):ring(m,'6fae4a',(s_*.62,0,1.78),.3,.06,(pi/2,0,0),20);[m.ball(['ffd84a','ffffff','f59ab5','7f95f0','e8404a'][i%5],(s_*.62+cos(i*.7)*.3,-.05,1.78+sin(i*.7)*.3),.065,n=8) for i in range(9)]
 [m.ball(['ffd84a','ffffff','f59ab5','7f95f0'][i%4],(cos(i*2.4)*.13,sin(i*2.4)*.13,.3+i*.13),.055,n=7) for i in range(18)];m.ball('ffd84a',(0,0,2.85),.12);[m.box('8fd4f5',(s_*.08,-.03,2.62),(.05,.02,.36),rot=(0,s_*.3,0)) for s_ in(-1,1)]
@fd('strawtable')
def _(m):
 m.box('fffaf0',(0,0,.56),(1.7,.74,.07),b=.03);[m.box('e8404a' if (i+j)%2 else 'fffaf0',(-.72+i*.288,-.25+j*.25,.6),(.288,.25,.015)) for i in range(6) for j in range(3)];[m.box(OAK,(x,y,.28),(.08,.08,.54)) for x in(-.72,.72) for y in(-.28,.28)]
 m.cyl('8fd4f5',(-.3,0,.7),.2,.18,.27,n=18);[(m.ball('e8303c',(-.3+cos(i*2.4)*.055*i**.5,sin(i*2.4)*.055*i**.5,.84-.008*i),(.07,.07,.08),n=8),i%3==0 and m.ball('6fae4a',(-.3+cos(i*2.4)*.055*i**.5,sin(i*2.4)*.055*i**.5,.91-.008*i),(.04,.04,.015),n=6)) for i in range(16)];m.cyl('fffdf8',(.2,.1,.75),.09,.28,.07,n=12);[bowl(m,(x,-.16,.6),'f59ab5','fff3ea') for x in(.42,.66)];m.cyl(LEAF,(.55,.18,.76),.02,.3,n=5);[m.ball('ffd84a',(.55+cos(a)*.06,.18,.93+sin(a)*.06),.04,n=6) for a in(0,1.25,2.5,3.8,5)]
@fd('meadowbed')
def _(m):flowerbox(m,['ffffff','5a6fe0','ef3f2f','ffd84a','c78fd8'],'daisy')
@fd('saunaraft')
def _(m):
 [m.cyl('8a5636',(0,-.75+i*.3,.12),.14,2.8,rot=(0,pi/2,0),n=10) for i in range(6)];plank(m,-1.35,1.35,-.85,.85,.28);[m.cyl('b5763f' if i%2 else 'a5673a',(.3,.1,.42+i*.16),.085,1.55,rot=(0,pi/2,0),n=8) for i in range(6)]
 m.box('a5673a',(.3,.1,.86),(1.5,1.3,1.1),b=.02);[m.box(tone('a5673a',.85),(.3,-.56,.4+i*.15),(1.52,.02,.02)) for i in range(7)];[(m.push((.3,.1+s_*.38,1.62),(-s_*.62,0,0)),m.box('4f8a5c',(0,0,0),(1.8,.98,.1),b=.03),m.pop()) for s_ in(-1,1)];m.box('6a3f22',(.05,-.57,.76),(.42,.05,.86),b=.02);m.box('ffe07a',(.7,-.57,.98),(.36,.04,.32));m.cyl('5d6b74',(.75,.25,1.95),.08,.6,n=10);[m.ball('f4f7f8',(.75+i*.08,.25,2.35+i*.17),.1+.03*i,n=9) for i in range(3)]
 m.cyl('b98652',(-.95,-.45,.44),.16,.28,.19,n=14);m.cyl('9fdcf0',(-.95,-.45,.57),.17,.02,n=14);m.box('ffffff',(-.95,.35,.36),(.4,.5,.07),b=.02);m.box('8fd4f5',(-.95,.35,.41),(.4,.12,.02))
# ------------------------------------------------------------------ world animal week
AW=['ff8a3d','3d8c93','ffd84a','e8505b','8fd4f5']
@fd('petarch')
def _(m):
 gate(m,1.24,1.4,'fffaf0',.05,20,lambda i,p:[m.ball(AW[(i+j)%5],(p[0]+cos(j*2.2)*.12,p[1]+sin(j*2.2)*.1,p[2]+.02*j),(.14,.14,.16),n=11,m=8) for j in range(3)]);m.push((0,-.24,2.2));[m.ball('ff8a3d',(0,0,-.05),(.24,.06,.19),n=13),[m.ball('ff8a3d',(x,0,z),(.09,.05,.11),n=10) for x,z in((-.29,.1),(-.11,.25),(.11,.25),(.29,.1))]];m.pop()
@fd('petcake')
def _(m):
 disc(m,'fffaf0',(0,0,.04),.98,.08,28);[(m.cyl(c,(0,0,z),r,h,n=30),[m.ball('ffffff',(cos(a)*r,sin(a)*r,z+h/2),(.11,.11,.07),n=8,m=5) for a in [i*2*pi/n for i in range(n)]]) for c,z,r,h,n in(('ffb9a0',.3,.82,.44,24),('8fd6d0',.7,.58,.38,18),('ffe07a',1.05,.36,.34,12))]
 [mark(m,'paw',(cos(a)*.83,sin(a)*.83,.3),1.1,'ffffff') for a in(-pi/2,)];[bone(m,(cos(a)*.6,sin(a)*.6,.72),.34,(pi/2,0,a+pi/2)) for a in(-2.2,-1.57,-.95)];puppy(m,(-.14,0,1.22),.5);kitty(m,(.16,0,1.22),.5);[m.ball('e8505b',(cos(a)*.48,sin(a)*.48,.94),.05,n=7) for a in [i*pi/5 for i in range(10)]]
@fd('petflag')
def _(m):
 cloth_pole(m,(-.25,0,0),2.0,OAK)
 for i in range(8):x=-.2+i*.1;m.box('3d8c93',(x+.05,-.06*sin(i*.8),1.62),(.105,.03,.62),rot=(0,0,-.42*cos(i*.8)))
 heart3(m,(.18,-.1,1.42),.72,'ff8a3d');mark(m,'paw',(.18,-.2,1.66),1.0,'fffaf0');[flower(m,(-.25+x,-.12,0),'ffd84a') for x in(-.12,.12)]
@fd('petkennel')
def _(m):
 hut2(m,'fff3dd','8fd4f5');[ring(m,c,(0,-.7,.98),r,.045,(pi/2,0,0),26) for c,r in(('e8505b',.6),('ff9a3d',.52),('ffd84a',.44),('7cc242',.36),('4fb0e8',.28))];mark(m,'paw',(0,-.78,1.04),1.3,'ff8a3d');[m.ball('ffffff',(s_*.6,-.74,.98),(.14,.09,.1),n=9) for s_ in(-1,1)]
@fd('petstatue')
def _(m):base(m,.44,.36);puppy(m,(-.17,.02,.44),1.0,GOLD,'ffd84a',.35);kitty(m,(.2,-.04,.44),.95,GOLD,'ffd84a',-.35);heart3(m,(0,.05,1.32),.6,'f0567a')
# ------------------------------------------------------------------ Halloween
@fd('jack')
def _(m):pumpkin(m,(0,0,0),.4,'f5862c',True);pumpkin(m,(.36,-.26,0),.17,'ff9f45');m.ball('5f8a3a',(-.34,-.24,.05),(.13,.09,.04),n=7)
@fd('spookhouse')
def _(m):
 hut2(m,'6a5a88','2f2a40');[m.push((s_*.5,-.6,1.4),(0,0,0),.34) or bat_(m) or m.pop() for s_ in()];m.push((0,-.72,1.36),(0,0,0),.5);bat_(m);m.pop();[m.ball('ffe07a',(s_*.12,-.66,.62),(.05,.02,.07),n=8) for s_ in(-1,1)];pumpkin(m,(-.76,-.68,0),.24,'f5862c',True);[m.rope('e6e3f0',(s_*.74,-.7,.9),(s_*.4,-.7,.62),.1,.008,5) for s_ in(-1,1)];ghost(m,(.55,.1,1.42),.62)
@fd('ghostlamp')
def _(m):ghost(m,(0,0,0),1.5);m.cyl(OAK,(.42,-.3,.5),.02,.4,rot=(0,.4,0),n=6);pumpkin(m,(.46,-.32,.12),.13,'f5862c',True)
@fd('cauldron')
def _(m):
 [m.cyl(OAK,(cos(a)*.2,sin(a)*.2,.07),.05,.5,rot=(pi/2,0,a),n=7) for a in(0,1.05,2.1)];[m.ball('ffb03f',(cos(a)*.22,sin(a)*.22,.16),(.08,.08,.14),n=7) for a in [i*1.05 for i in range(6)]];m.ball('3a3f4a',(0,0,.52),(.4,.4,.33),n=20,m=12);ring(m,'4d5462',(0,0,.74),.34,.055,n=24);m.cyl('8fe04a',(0,0,.755),.31,.03,n=22);[m.ball(['a9f06a','c9ff8f'][i%2],(cos(i*2.4)*.05*i**.6,sin(i*2.4)*.05*i**.6,.78+.05*(i%3)),.05+.02*(i%3),n=9) for i in range(11)];[m.ball('c9ff8f',(x,0,z),r,n=9) for x,z,r in((.1,1.05,.07),(-.12,1.2,.05),(.05,1.36,.035))];m.cyl(PALE,(.2,.05,.98),.025,.6,rot=(.1,.5,0),n=6)
@fd('batarch')
def _(m):
 gate(m,1.22,1.5,'3a2f52',.075,16);[(m.push((cos(a)*1.22,-.14,1.5+sin(a)*.78),(0,0,0),k),bat_(m),m.ball('4a3c68',(0,-.05,.02),(.2,.12,.2),n=9),[m.ball('ffe07a',(s_*.08,-.17,.07),.035,n=6) for s_ in(-1,1)],m.pop()) for a,k in((.5,.3),(1.05,.34),(pi/2,.5),(2.1,.34),(2.64,.3))];[pumpkin(m,(s_*1.22,-.26,0),.24,'f5862c',True) for s_ in(-1,1)];lights(m,(-1.22,-.1,1.4),(1.22,-.1,1.4),-.62,12,('f5862c','8fd04a','b58ae0'))
@fd('spidertree')
def _(m):
 K='4a3f4a';m.cyl(K,(0,0,.6),.2,1.25,.12,n=9,jit=.1);[(m.rope(K,(0,0,1.1),(cos(a)*.75,sin(a)*.6,1.75+.2*(i%2)),-.12,.055,5),[m.rope(K,(cos(a)*.45,sin(a)*.36,1.5),(cos(a+q)*.9,sin(a+q)*.7,1.9+.2*abs(q)),0,.028,3) for q in(-.45,.5)]) for i,a in enumerate((.2,1.4,2.6,3.7,4.9))];[m.ball(INK,(s_*.07,-.17,.85),(.035,.03,.06),n=7) for s_ in(-1,1)];m.ball(INK,(0,-.18,.68),(.07,.03,.04),n=8)
 m.cyl('e6e3f0',(.5,-.35,1.35),.006,.55,n=4);m.ball('6f5aa8',(.5,-.35,1.02),(.12,.11,.11),n=11);[m.rope('4a3c68',(.5,-.35,1.02),(.5+cos(a)*.23,-.35+sin(a)*.12,.93),-.08,.012,4) for a in [i*pi/4 for i in range(8)]];[m.ball('fffdf6',(.5+s_*.045,-.45,1.05),.03,n=7) for s_ in(-1,1)];[m.ball(INK,(.5+s_*.045,-.475,1.05),.014,n=5) for s_ in(-1,1)];pumpkin(m,(-.45,-.45,0),.2,'f5862c',True)
@fd('mooncat')
def _(m):
 disc(m,'5a5fb0',(0,0,.07),.38,.14);[m.ball('fff3b0',(cos(a)*.44,.06,.86+sin(a)*.44),(.13*sin((i+.5)/15*pi)+.03,.09,.13*sin((i+.5)/15*pi)+.03),n=9) for i,a in enumerate([pi*.12+pi*1.35*(j/14)+.55 for j in range(15)])];kitty(m,(.02,-.06,.44),.78,'2d2a3a','3a3650');[tall_star(m,p,.35,'ffe07a') for p in((.34,0,1.3),(-.02,.0,1.5))]
# ------------------------------------------------------------------ harvest
HAY='e0b84a'
@fd('haystack')
def _(m):m.cyl(HAY,(-.25,.1,.36),.5,.95,rot=(0,pi/2,.2),n=22);[ring(m,'b5863a',(-.25+x*cos(.2),.1+x*sin(.2),.36),.505,.02,(0,pi/2,.2),22) for x in(-.25,.25)];m.box('edc860',(.5,-.25,.22),(.72,.5,.42),rot=(0,0,-.2),b=.05);[m.box('b5863a',(.5+x,-.25,.22),(.03,.52,.44),rot=(0,0,-.2)) for x in(-.18,.18)];[m.blade(HAY,(R.uniform(-.8,.9),R.uniform(-.75,.5),0),.18,.02,.1,R.uniform(0,6)) for _ in range(26)]
@fd('scarecrow')
def _(m):
 m.cyl(OAK,(0,.03,.75),.045,1.5,n=8);m.cyl(OAK,(0,.03,1.05),.035,1.1,rot=(0,pi/2,0),n=8);m.box('c0392f',(0,0,.9),(.42,.24,.5),b=.08);[m.cyl('c0392f',(s_*.33,0,1.05),.1,.4,.08,rot=(0,s_*pi/2,0),n=10) for s_ in(-1,1)];[m.blade(HAY,(s_*.55,0,1.05),.05,.03,s_*.2,R.uniform(-.6,.6)) for s_ in(-1,1) for _ in range(6)];m.box('3f5f8a',(0,0,.55),(.4,.22,.3),b=.05);[m.box(GOLD,(s_*.1,-.13,.86),(.05,.02,.44)) for s_ in(-1,1)]
 m.ball('ecd3a0',(0,-.01,1.36),(.19,.18,.19),n=14);[m.ball(INK,(s_*.07,-.18,1.39),.024,n=6) for s_ in(-1,1)];m.cyl('ff9a3d',(0,-.22,1.34),.035,.1,.0,rot=(pi/2,0,0),n=7);m.cyl(HAY,(0,0,1.5),.36,.03,n=22);m.cyl(HAY,(0,0,1.62),.19,.24,.1,n=16);m.cyl('c0392f',(0,0,1.54),.195,.05,n=16);m.ball('2d2a33',(.42,0,1.2),(.07,.11,.08),n=8);m.cyl('ffb03f',(.42,-.13,1.22),.018,.06,.0,rot=(pi/2,0,0),n=5)
@fd('harvestcart')
def _(m):
 m.box(PALE,(0,0,.46),(1.3,.72,.09),b=.02);[m.box(OAK,(0,s_*.36,.6),(1.34,.05,.24),b=.02) for s_ in(-1,1)];[m.box(OAK,(s_*.66,0,.6),(.05,.72,.24),b=.02) for s_ in(-1,1)];[(ring(m,OAK,(-.1,s_*.44,.36),.3,.04,(pi/2,0,0),24),[m.cyl(PALE,(-.1,s_*.44,.36),.02,.58,rot=(0,a,0),n=5) for a in(0,1.05,2.1)]) for s_ in(-1,1)];[m.cyl(OAK,(.95,s_*.24,.52),.03,.7,rot=(0,1.45,0),n=6) for s_ in(-1,1)]
 pumpkin(m,(-.35,-.05,.5),.26);pumpkin(m,(.08,.12,.5),.19,'ffb04a');[m.ball(['d8303c','8fbf4a'][i%2],(.28+cos(i*2.4)*.13,-.12+sin(i*2.4)*.13,.62+.05*(i%3)),.08,n=8) for i in range(9)];[m.cyl('ffd84a',(-.05+i*.08,-.26,.66),.045,.3,.02,rot=(.5,.3,0),n=8) for i in range(3)];[m.blade('8f9a3a',(-.55,y,.6),.3,.04,.15,3.1) for y in(-.2,0,.2)]
@fd('cornarch')
def _(m):
 def dress(i,p):[m.blade(['c9a83a','a9b04a','8f9a3a'][j%3],(p[0],p[1],p[2]-.05),.36,.045,.16,j*1.3+i) for j in range(6)];i%2==0 and m.ball('ffcf3f',(p[0],-.1,p[2]),(.06,.055,.15),rot=(0,.4*(i%3-1),0),n=9)
 gate(m,1.22,1.5,'8a6a30',.07,18,dress);ribbon(m,(0,-.2,2.28),1.6,('d8742c','ffcf3f','a83a3a'));[pumpkin(m,(s_*1.18,-.28,0),.22,c) for s_,c in((-1,'f5862c'),(1,'ffd08a'))]
@fd('asters')
def _(m):flowerbox(m,['d8742c','a83a5a','f2b13a','8f5fb0'],'daisy')
@fd('cornucopia')
def _(m):
 q=[(.75-.0*i,0,0) for i in range(1)];[ring(m,'b5763f' if i%2 else 'd19a5a',(.05+i*.09,.02*i,.34+.018*i*i*.35),.34*(1-i/11),.05*(1-i/14)+.012,(0,pi/2-.05*i,0),18) for i in range(10)];m.ball(HAY,(.3,0,.34),(.35,.26,.26),n=12);pumpkin(m,(-.35,-.05,0),.27);[m.ball(c,p,r,n=10) for c,p,r in(('d8303c',(-.1,-.28,.11),.11),('d8303c',(.12,-.32,.1),.1),('8fbf4a',(-.68,-.2,.1),.1),('ffb03f',(-.62,.12,.12),.12))];[m.ball('7a4fa0',(-.02+cos(i*2.4)*.05*i**.5,-.1+sin(i*2.4)*.04*i**.5,.42-.022*i),.05,n=7) for i in range(12)];m.cyl('ffd84a',(-.35,-.42,.06),.055,.36,.03,rot=(0,pi/2,.3),n=9);[m.ball('e0a03a',(-.8,-.42+i*.05,.05),(.14,.05,.05),n=8) for i in range(2)]
# ------------------------------------------------------------------ food with a look of its own
JOBS[:]=[j for j in JOBS if j[0] not in('g_turkeyplate','g_yuledinner','g_grillmix','g_berrycream','g_petdaycake','g_paradehot','g_paradeice')]
def leg_(m,p,a,k=1):m.push(p,(0,a,0),k);m.ball('b5652c',(0,0,.0),(.15,.12,.2),n=13,m=9);m.cyl('fff3dd',(0,0,.27),.035,.24,n=8);[m.ball('fff3dd',(s_*.035,0,.4),.045,n=7) for s_ in(-1,1)];m.pop()
@g('turkeyplate')
def _(m):plateful(m,'d8742c',.52);m.ball('b5652c',(0,.02,.34),(.36,.27,.24),n=18,m=12);m.ball('d08a45',(-.06,-.1,.44),(.2,.12,.12),n=12);[leg_(m,(s_*.32,-.12,.34),s_*.9,.85) for s_ in(-1,1)];[m.ball(['e8404a','7fb84e'][i%2],(cos(i*.8-2.8)*.44,sin(i*.8-2.8)*.3-.02,.17),.05,n=8) for i in range(6)]
@g('yuledinner')
def _(m):plateful(m,'d8303c',.52);[m.ball('c8743a',(-.16+i*.17,.08-.03*i,.3+.05*(i%2)),(.17,.13,.12),n=12) for i in range(3)];[m.ball('8a4a2c',(-.24+i*.15,-.18,.23),.085,n=11) for i in range(3)];[m.ball('7fb84e',(.26+.06*cos(a),-.1+.06*sin(a),.22),.045,n=7) for a in(0,2.1,4.2)];m.push((.12,.05,.44));[m.ball('2f8a4a',(s_*.08,0,.02),(.1,.05,.03),rot=(0,s_*-.4,0),n=8) for s_ in(-1,1)];m.ball('e8303c',(0,-.02,.05),.04);m.pop()
@g('grillmix')
def _(m):
 plateful(m,'6fae4a',.52)
 for j in range(3):m.push((0,-.18+j*.17,.24+j*.07),(0,-.12,.25));m.cyl('d9b98a',(0,0,0),.014,1.06,rot=(0,pi/2,0),n=6);[m.ball(['a5502c','e8404a','a5502c','ffc53a','a5502c','7fb84e'][(i+j)%6],(-.34+i*.135,0,0),(.075,.085,.085),n=9,m=6) for i in range(6)];m.pop()
@g('berrycream')
def _(m):m.cyl('dff2fa',(0,0,.2),.2,.36,.32,n=20);m.cyl('dff2fa',(0,0,.02),.22,.05,n=20);m.ball('fffaf0',(0,0,.42),(.32,.32,.16),n=18);[(m.ball('e8303c',(cos(i*2.4)*.075*i**.5,sin(i*2.4)*.075*i**.5,.58-.02*i),(.085,.085,.1),n=10),m.ball('6fae4a',(cos(i*2.4)*.075*i**.5,sin(i*2.4)*.075*i**.5,.67-.02*i),(.05,.05,.02),n=6)) for i in range(8)]
@g('petdaycake')
def _(m):m.cyl('ffb04a',(0,0,.2),.42,.34,n=26);m.cyl('fffaf0',(0,0,.39),.44,.09,n=26);[m.ball('fffaf0',(cos(a)*.43,sin(a)*.43,.33),(.07,.07,.1),n=8) for a in [i*pi/6 for i in range(12)]];bone(m,(0,-.05,.56),.62,(0,.0,0));[m.cyl(c,(x,.12,.55),.022,.24,n=7) for x,c in((-.2,'e8505b'),(0,'3d8c93'),(.2,'ffd84a'))];[m.ball('ffd23f',(x,.12,.71),(.025,.025,.045),n=7) for x in(-.2,0,.2)]
@g('paradehot')
def _(m):m.ball('e3a94e',(0,.0,.3),(.44,.19,.15),n=18);m.cyl('c8503a',(0,-.03,.42),.09,.84,rot=(0,pi/2,0),n=14);[m.ball('c8503a',(s_*.42,-.03,.42),.09,n=10) for s_ in(-1,1)];m.ball('edb85f',(0,-.16,.32),(.42,.1,.12),n=16);q=[(-.36+i*.08,-.05,.51+.02*(i%2)) for i in range(10)];[m.rope('ffd23f',a,b,0,.02,1) for a,b in zip(q,q[1:])];m.push((.44,.0,.5));m.cyl('b98652',(0,0,.12),.01,.36,n=5);[m.box(c,(.1,0,z),(.18,.015,.045)) for c,z in(('d8303c',.27),('ffffff',.225),('2f5fb0',.18))];m.pop()
@g('paradeice')
def _(m):m.cyl('e3b96a',(0,0,.22),.02,.42,.2,n=16);m.ball('8fd4f5',(0,0,.52),.2,n=16,m=11);m.ball('fffaf5',(0,-.01,.76),.165,n=15,m=10);m.push((.1,-.12,.86),(0,-.6,0),.75);fish(m,(0,0,0),1,0,'f08a70');m.pop()
# ------------------------------------------------------------------ toys
def bauble(m,c,c2):m.ball(c,(0,0,.42),.38,n=22,m=14);ring(m,c2,(0,0,.42),.375,.03,n=30);[star(m,c2,.001,.001,.42)];[m.ball(c2,(cos(a)*.34,sin(a)*.34,.6),.04,n=7) for a in [i*.9 for i in range(7)]];m.cyl(GOLD,(0,0,.83),.1,.1,n=12);ring(m,GOLD,(0,0,.93),.06,.018,(pi/2,0,0),12);m.ball('ffffff',(-.16,-.28,.56),(.06,.03,.08),n=8)
FT=dict(
 baubleball=lambda m:bauble(m,'d8303c','ffd84a'),
 gingerman=lambda m:([m.ball('b5703a',p,r,n=14,m=9) for p,r in(((0,0,.72),(.22,.1,.21)),((0,0,.36),(.2,.1,.24)),((-.26,0,.46),(.17,.09,.09)),((.26,0,.46),(.17,.09,.09)),((-.13,0,.1),(.1,.09,.15)),((.13,0,.1),(.1,.09,.15)))],[m.ball(INK,(s_*.08,-.1,.76),.03,n=7) for s_ in(-1,1)],[m.ball(c,(0,-.1,z),.035,n=7) for c,z in(('e8404a',.46),('7cc242',.34))],[ring(m,'fffaf2',(s_*.34,0,.46),.085,.016,(0,pi/2,0),14) for s_ in(-1,1)],[m.ball('fffaf2',(x,-.105,.655+x*x*5),(.022,.014,.018),n=6) for x in(-.09,-.05,0,.05,.09)]),
 rocketwand=lambda m:(stick(m,(-.3,0,.05),(.12,0,.7)),m.push((.2,0,.78),(0,.55,0)),m.cyl('4a6fd8',(0,0,0),.12,.36,n=14),m.cyl('ffd84a',(0,0,.26),.15,.2,.0,n=14),m.cyl('ffffff',(0,0,-.05),.123,.07,n=14),m.pop(),[m.blade(c,(-.02+i*.03,-.03,.5),-.3,.02,.1,i) for i,c in enumerate(('ff8ab0','ffd84a','8fd4f5'))]),
 confettiball=lambda m:(m.ball('8f95f0',(0,0,.42),.39,n=22,m=14),[m.ball(['ffd84a','ff8ab0','ffffff','8fe0b5'][i%4],(cos(i*2.4)*sqrt(1-(1-2*(i+.5)/30)**2)*.38,sin(i*2.4)*sqrt(1-(1-2*(i+.5)/30)**2)*.38,.42+(1-2*(i+.5)/30)*.38),.05,n=6,m=4) for i in range(30)]),
 heartplush=lambda m:(heart3(m,(0,0,.02),1.45,'f0567a'),[m.ball(INK,(s_*.13,-.23,.6),.035,n=7) for s_ in(-1,1)],m.ball('ffd3de',(0,-.24,.5),(.05,.02,.03),n=8)),
 luckfish=lambda m:(m.push((0,0,.34),(0,-.3,0)),fish(m,(0,0,0),1.7,0,'f0502c'),m.pop(),m.cyl('ffcf3f',(.1,-.02,.86),.014,.2,n=5),ribbon(m,(.0,-.16,.3),.5,('ffcf3f','e0342c','ffcf3f'))),
 eggroller=lambda m:egg(m,(-.06,0,.02),1.5,'b9a0e8','ffe07a',(0,.35,0)),
 plushbunny=lambda m:(m.ball('f3dfc8',(0,0,.26),(.23,.19,.25),n=14,m=9),m.ball('f3dfc8',(0,-.03,.62),(.21,.19,.19),n=14,m=9),[(m.ball('f3dfc8',(s_*.1,0,.95),(.07,.05,.23),rot=(0,s_*.2,0),n=10,m=8),m.ball('f7b3c4',(s_*.1,-.045,.95),(.035,.02,.16),rot=(0,s_*.2,0),n=8),m.ball(INK,(s_*.08,-.2,.66),.03,n=7),m.ball('f3dfc8',(s_*.13,-.13,.07),(.09,.13,.07),n=9)) for s_ in(-1,1)],m.ball('f08aa0',(0,-.215,.6),.03,n=7),ribbon(m,(0,-.2,.42),.6,('8fd6a0','ffffff','8fd6a0'))),
 drumtoy=lambda m:(m.cyl('d8303c',(0,0,.32),.36,.42,n=26),[m.cyl('ffffff',(0,0,z),.375,.06,n=26) for z in(.12,.52)],m.cyl('fffaf0',(0,0,.555),.34,.02,n=24),[m.box('2f5fb0',(cos(a)*.365,sin(a)*.365,.32),(.03,.03,.34),rot=(0,0,a)) for a in [i*pi/5 for i in range(10)]],[(stick(m,(s_*.05,-.05,.6),(s_*.4,-.15,.82)),m.ball('ffd84a',(s_*.05,-.05,.6),.05)) for s_ in(-1,1)]),
 flowerring=lambda m:(ring(m,'5fae4a',(0,0,.45),.32,.085,(pi/2,0,0),30),[m.ball(['ffd84a','ffffff','f59ab5','8f95f0'][i%4],(cos(i*.785)*.32,-.09,.45+sin(i*.785)*.32),(.09,.05,.09),n=9) for i in range(8)],[m.ball('ff9a3d',(cos(i*.785)*.32,-.14,.45+sin(i*.785)*.32),.03,n=6) for i in range(8)]),
 globetoy=lambda m:(m.ball('4fb0e8',(0,0,.42),.39,n=24,m=15),[m.ball('7cc242',p,r,n=12,m=8) for p,r in(((-.17,-.3,.56),(.14,.08,.12)),((-.07,-.35,.36),(.09,.05,.12)),((.2,-.29,.4),(.1,.09,.16)),((.2,-.25,.64),(.1,.09,.07)),((-.28,-.2,.3),(.07,.08,.08)))],mark(m,'heart',(.02,-.4,.5),.6,'fff3ea')),
 bonerattle=lambda m:(bone(m,(0,0,.5),1.5,(0,.5,0)),bone(m,(0,-.1,.4),1.2,(0,-.6,0)),m.ball('fffdf6',(0,-.22,.46),(.15,.1,.14),n=12),[m.ball(INK,(s_*.055,-.31,.48),.034,n=7) for s_ in(-1,1)],m.box(INK,(0,-.315,.39),(.09,.02,.02))),
 batwand=lambda m:(stick(m,(.34,0,.02),(-.12,0,.66)),m.push((-.16,-.05,.72),(0,.1,0),.42),bat_(m),m.ball('4a3c68',(0,-.05,.05),(.24,.16,.24),n=11),[m.ball('ffe07a',(s_*.09,-.2,.1),.045,n=7) for s_ in(-1,1)],m.pop()),
 pumpkinball=lambda m:pumpkin(m,(0,0,.02),.42,'f5862c',False))
for _n,_f in FT.items():y(_n)(_f)
# ------------------------------------------------------------------ clothes for dogs and cats
FW=dict(
 starhat=lambda m:(m.cyl('2f3f8f',(0,.05,.62),1.3,.09,n=28),m.cyl('3f52b0',(0,.05,1.15),.8,1.0,.9,n=24),m.cyl('ffd84a',(0,.05,.78),.83,.18,.82,n=24),[(m.push((cos(a)*.88,.05+sin(a)*.88,1.25),(0,0,a+pi/2),.9),star(m,'ffe07a',.17,.05,0),m.pop()) for a in [i*pi/3-pi/2 for i in range(6)]]),
 heartbow=lambda m:(ring(m,'f0567a',(0,0,0),1.03,.11,(.1,0,0),28),heart3(m,(0,-1.2,-.1),1.55,'f77f9c',(0,1.45,0)),heart3(m,(0,-1.2,-.1),1.55,'f77f9c',(0,-1.45,0)),m.ball('d83a60',(0,-1.34,-.1),.19,n=12)),
 luckcollar=lambda m:(ring(m,'e0342c',(0,0,0),1.05,.13,(.1,0,0),28),m.ball('ffcf3f',(0,-1.24,-.34),.27,n=15),m.box('8a5a1c',(0,-1.48,-.42),(.3,.05,.05)),[m.ball('ffcf3f',(cos(a)*1.17,sin(a)*1.17,-.1*sin(a)),.08,n=8) for a in [i*.52 for i in range(12)]]),
 rosette=lambda m:(ring(m,'2f5fb0',(0,0,0),1.03,.1,(.1,0,0),28),ribbon(m,(.3,-1.2,-.15),2.0)),
 paradehat=lambda m:(m.cyl('24273a',(0,.05,.66),.93,.3,.96,n=26),m.cyl('2f3350',(0,.02,.88),1.12,.12,1.16,n=28),m.ball('1a1c2a',(0,-.9,.56),(.6,.34,.06),rot=(.25,0,0),n=16),m.cyl(GOLD,(0,.05,.56),.945,.05,n=26),m.ball(GOLD,(0,-.95,.76),(.12,.06,.12),n=9),m.rope('d8303c',(.2,.0,.96),(1.12,.05,.4),-.06,.03,5),m.ball('d8303c',(1.13,.05,.32),(.08,.08,.16),n=8)),
 sunwreath=lambda m:(ring(m,'5f9440',(0,.05,.62),.88,.1,n=28),[(m.ball(c,(cos(a)*.93,.05+sin(a)*.93,.72),(.17,.17,.1),n=9),m.ball('ff9a3d' if c!='ff9a3d' else 'ffd84a',(cos(a)*.95,.05+sin(a)*.95,.82),.06,n=7)) for a,c in [(j*.57,['ffffff','ffd84a','7f95f0','f59ab5'][j%4]) for j in range(11)]],[m.blade('7fb84e',(cos(a)*.95,.05+sin(a)*.95,.62),.2,.07,.1,a) for a in [j*.5 for j in range(12)]]),
 pawscarf=lambda m:(scarf_(m,'3d8c93','fff3dd'),mark(m,'paw',(.31,-1.34,-.9),1.6,'fff3dd')),
 strawhat=lambda m:(m.cyl('e8c463',(0,.05,.62),1.55,.07,n=30),cap_(m,'f0d07a',.66,.68,.8),m.cyl('a83a3a',(0,.05,.76),.82,.17,.79,n=24),[m.blade('e0b03a',(cos(a)*1.45,.05+sin(a)*1.45,.6),.1,.05,.16,a) for a in [i*.45 for i in range(14)]],[m.ball(c,(.66+i*.13,-.52,.84),(.1,.06,.12),n=8) for i,c in enumerate(('d8742c','f2b13a'))]))
for _n,_f in FW.items():e(_n)(_f)
FG={'yulesweater':('d8303c','fbf6ea','knit'),'glittervest':('5a6fe0','ffe07a','dots'),'lovesweater':('f7a8bc','e8405a','dots'),'silkjacket':('d8302c','ffcf3f','front'),'summershirt':('fff3dd','6fae4a','leaf'),'herocape':('3d8c93','ffd84a','band'),'ghostsuit':('fafaff','c9cbe0','plain'),'harvestknit':('c8742c','f7e3b0','knit')}
for _n,(_a,_b,_k) in FG.items():e(_n)(lambda m,a=_a,b=_b,k=_k,n=_n:garment(m,a,b,k,n))
# The six everyday collars in the shop: a strap with a buckle, small studs and a paw tag.
for _i,_c in enumerate(('2f8c93','ec6a5a','f5bf55','8a5a9c','7c9c3e','286b80')):
 @S('u_collar%d'%_i)
 def _(m,c=_c):m.push((0,0,.5),(.35,0,0));ring(m,c,(0,0,0),.52,.075,(.1,0,0),34);[m.ball(GOLD,(cos(a)*.6,sin(a)*.6,-.06*sin(a)),.034,n=8) for a in [i*pi/8+.2 for i in range(16)] if abs(a-4.71)>.5];m.box(GOLD,(.52,-.24,.02),(.05,.17,.2),rot=(0,0,-.45),b=.02);m.cyl('ffcf3f',(0,-.64,-.2),.17,.05,rot=(pi/2,0,0),n=22);mark(m,'paw',(0,-.7,-.2),.8,'8a5a1c');m.pop()
# ------------------------------------------------------------------ small surprises and signs
@S('ev_card')
def _(m):m.push((0,0,.02),(.25,0,.2));m.box('fffaf2',(0,0,.32),(.58,.05,.46),b=.02);m.prism('f7a8bc',[(-.28,.53),(.28,.53),(0,.28)],-.05,-.03);heart3(m,(0,-.05,.2),.42);m.pop()
@S('ev_lantern')
def _(m):lantern(m,(0,0,.5),1.5)
TOKENS=dict(newyear=lambda m:(FD['midnight'](m)),valentine=lambda m:heart3(m,(0,0,.02),1.5),lunar=lambda m:lantern(m,(0,0,.55),1.7),easter=lambda m:(egg(m,(-.16,0,0),1.2,*EGGS[1]),egg(m,(.24,-.12,0),.95,*EGGS[0])),may=lambda m:ribbon(m,(0,0,.6),2.1),
 midsummer=lambda m:FT['flowerring'](m),animals=lambda m:(heart3(m,(0,0,.0),1.5,'ff8a3d'),mark(m,'paw',(0,-.24,.55),1.5,'fff3dd')),halloween=lambda m:pumpkin(m,(0,0,.02),.45,'f5862c',True),harvest=lambda m:(m.ball('d8303c',(-.14,0,.3),(.26,.24,.27),n=16),m.cyl('7a5238',(-.14,0,.62),.025,.16,n=6),m.ball('7cc242',(-.02,0,.64),(.12,.05,.05),n=8),pumpkin(m,(.26,-.1,0),.24)),christmas=lambda m:bauble(m,'d8303c','ffd84a'))
for _k,_f in TOKENS.items():u('f_'+_k)(_f)
assert set(FD)=={i[0] for q in FEAST.DECOR.values() for i in q},set(FD)^{i[0] for q in FEAST.DECOR.values() for i in q}
assert set(FT)=={t[0] for t in FEAST.TOYS} and set(FW)|set(FG)=={w[0] for w in FEAST.WEAR}
# ------------------------------------------------------------------ the pole every nation's flag hangs on
@fd('flagpole')
def _(m):
 m.cyl('b9b3a6',(0,0,.06),.34,.12,.3,n=18);m.cyl('d8d2c4',(0,0,.15),.24,.07,.21,n=18);m.cyl('fffaf0',(0,0,1.42),.042,2.6,.03,n=12);m.ball(GOLD,(0,0,2.76),.075,n=12);ring(m,GOLD,(0,0,.22),.055,.022,n=12);m.rope('e8dcc0',(.05,-.02,.5),(.04,-.02,2.6),.02,.008,6)
 for i in range(9):a=i*2*pi/9;flower(m,(cos(a)*.37,sin(a)*.37,0),['ffffff','ffd84a','f0567a'][i%3])
exec(open(os.path.join('tools/blender','more.py')).read(),dict(globals()))
