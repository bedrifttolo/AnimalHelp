# The playroom's own things: big enough to stand in, climb on and run through, with nobody sitting in them already.
# The parts that move by themselves (the mat of the trampoline, the wheel) are models of their own.
def P(name,**kw):return model('p_'+name,ground=False,dark=.62,soft=True,**kw)
CORAL='ee8a78';SUN='f4c763';SEAFOAM='7cc7bd';DEEP='3f9aa0';LAV='b8a3dc';MILK='fff6e4';BLUSH='f4b3b0'
def pawup(m,p,k=1,c=MILK,h=.012):
 """The same print on something upright."""
 m.push(p,(pi/2,0,0),k);m.cyl(c,(0,0,0),.10,h,n=18,jit=0)
 for x,y in((-.115,.075),(-.042,.145),(.042,.145),(.115,.075)):m.cyl(c,(x,y,0),.038,h,n=12,jit=0)
 m.pop()
def sisal(m,x,y,h,r=.1):
 m.cyl('d9bd8a',(x,y,h/2),r,h,n=18)
 for i in range(int((h-.1)/.055)):ring(m,'cfae78' if i%2 else 'e6cf9f',(x,y,.08+i*.055),r+.004,.03,n=22)
def pad(m,c,p,r,c2=MILK):
 m.cyl('c98f58',(p[0],p[1],p[2]-.05),r*.94,.05,n=30);ring(m,c,(p[0],p[1],p[2]+.012),r-.055,.058,n=34);m.cyl(c2,(p[0],p[1],p[2]+.012),r-.06,.05,n=30)
@P('pool')
def _(m):
 # Two soft air rings and a floor with paw prints. The water is its own surface in the game.
 for i,(z,c) in enumerate(((.115,SEAFOAM),(.30,MILK))):ring(m,c,(0,0,z),.98,.118,n=44)
 for i in range(16):
  a=i*pi/8;m.ball([CORAL,SUN,DEEP,LAV][i%4],(cos(a)*1.095,sin(a)*1.095,.30),(.030,.030,.055),rot=(0,0,a),n=12)
 m.cyl('8fd3dd',(0,0,.03),.95,.05,n=40);[paw(m,(cos(a)*.5,sin(a)*.5,.06),1.1,'c9eef2',a=a) for a in(.4,1.65,2.9,4.15,5.4)]
 m.cyl(SUN,(.98*cos(-.7),.98*sin(-.7),.43),.035,.05,n=14)
@P('pit')
def _(m):
 cs=[CORAL,SUN,SEAFOAM,LAV]
 for i in range(8):
  a=i*pi/4+pi/8;m.box(cs[i%4],(cos(a)*.98,sin(a)*.98,.21),(.20,.79,.42),rot=(0,0,a),b=.075)
  if i%2==0:m.push((cos(a)*1.085,sin(a)*1.085,.2),(0,0,a+pi/2));pawup(m,(0,0,0),.95);m.pop()
 m.cyl('bfe3dd',(0,0,.03),.95,.05,n=30)
@P('tramp')
def _(m):
 ring(m,DEEP,(0,0,.40),.92,.075,n=44);ring(m,SEAFOAM,(0,0,.445),.88,.045,n=44)
 for i in range(6):
  a=i*pi/3+.26;m.cyl('c9d2d3',(cos(a)*.90,sin(a)*.90,.19),.034,.38,n=14);m.ball(CORAL,(cos(a)*.90,sin(a)*.90,.03),(.06,.06,.035),n=14)
 for i in range(28):a=i*2*pi/28;m.cyl('e8eeee',(cos(a)*.80,sin(a)*.80,.425),.009,.11,rot=(0,pi/2,a),n=6)
@P('mat')
def _(m):
 # Centre at the height of the frame, so it can be pressed down.
 m.cyl('35505e',(0,0,-.012),.765,.024,n=44);ring(m,SUN,(0,0,.002),.60,.012,n=44);paw(m,(0,-.06,.004),2.3,'f7e3b2')
@P('tunnel')
def _(m):
 # A cloth tunnel with real openings: the skin is a hollow ring for each stripe.
 cs=[CORAL,MILK,SUN,MILK,SEAFOAM,MILK]
 for i in range(12):m.push((-1.32+i*.24,0,.56));tube_(m,cs[i%6],.54+.012*(i%2),.47,.246);m.pop()
 for x in(-1.45,1.45):ring(m,DEEP,(x,0,.56),.525,.045,(0,pi/2,0),n=36)
 for x in(-.95,0,.95):m.box(DEEP,(x,0,.035),(.14,.95,.07),b=.03)
def tube_(m,c,r,ri,w,n=30):
 v=[];f=[]
 for i in range(n):
  a=i*2*pi/n
  for q,x in((r,-w/2),(r,w/2),(ri,w/2),(ri,-w/2)):v.append((x,cos(a)*q,sin(a)*q))
 for i in range(n):
  j=(i+1)%n
  for k in range(4):f.append((i*4+k,j*4+k,j*4+(k+1)%4,i*4+(k+1)%4))
 m.add(v,f,c,(0,0,0),(0,0,0),True,convex=False,jit=.02)
@P('weave')
def _(m):
 # Five soft poles, a whole animal apart.
 for i in range(5):
  x=-1.8+i*.9;c=[CORAL,SUN,DEEP,LAV,SEAFOAM][i]
  m.cyl(c,(x,0,.022),.155,.04,n=26);m.cyl(c,(x,0,.05),.09,.04,.05,n=20);m.cyl(MILK,(x,0,.53),.030,.95,n=16)
  for z in(.42,.72):m.cyl(c,(x,0,z),.0345,.15,n=16)
  m.ball(c,(x,0,1.03),.058,n=16)
@P('hurdle')
def _(m):
 for s_ in(-1,1):
  m.box(MILK,(s_*.80,0,.05),(.13,.66,.09),b=.04);m.cyl(DEEP,(s_*.80,0,.42),.048,.75,n=18);m.ball(SUN,(s_*.80,0,.84),.082,n=18);pawup(m,(s_*.80,-.055,.60),.42)
 for z in(.20,.40):
  for i in range(7):m.cyl([CORAL,MILK][i%2],(-.663+i*.221,0,z),.036,.223,rot=(0,pi/2,0),n=16)
@P('hoop')
def _(m):
 # Lies along x: the animal comes from the side, through the ring.
 for i in range(28):a=i*2*pi/28;m.ball([CORAL,MILK,SUN,MILK][i%4],(cos(a)*.74,0,.98+sin(a)*.74),(.088,.075,.088),n=14,m=9)
 for x in(-.62,.62):m.cyl(DEEP,(x,0,.30),.045,.56,n=16)
 m.box(DEEP,(0,0,.045),(1.55,.56,.085),b=.04)
@P('podium')
def _(m):
 for x,h,c,n in((-.78,.34,'cfd9dc',2),(0,.58,SUN,1),(.78,.22,'d99a63',3)):
  m.box(c,(x,0,h/2),(.76,.78,h),b=.05);m.box(MILK,(x,0,h),(.62,.64,.03),b=.012)
  for i in range(n):pawup(m,(x+(i-(n-1)/2)*.21,-.395,h*.55),.62 if h>.3 else .5)
@P('tree')
def _(m):
 # Three steps up, each with room for a whole cat.
 m.box('d9a871',(0,0,.05),(2.0,1.05,.10),b=.045);m.box(MILK,(0,0,.105),(1.84,.90,.02),b=.008)
 sisal(m,.70,.05,.52);sisal(m,.02,.18,1.02);sisal(m,-.66,.10,1.50)
 pad(m,SUN,(.70,.05,.56),.42);pad(m,SEAFOAM,(.02,.18,1.06),.42);pad(m,LAV,(-.66,.10,1.54),.46)
 m.box(LAV,(-.66,.10,.42),(.66,.62,.56),b=.07);m.cyl('4a3350',(-.66,-.212,.42),.19,.02,rot=(pi/2,0,0),n=26);ring(m,MILK,(-.66,-.215,.42),.20,.022,(pi/2,0,0),n=28)
 m.rope(MILK,(.34,-.08,1.03),(.34,-.08,.80),0,.009,1);m.ball(CORAL,(.34,-.08,.76),.062,n=16)
@P('wheel')
def _(m):
 # Around its own middle, so it can turn.
 for i in range(30):a=i*2*pi/30;m.box(['e8c48e','dbb077'][i%2],(cos(a)*.80,0,sin(a)*.80),(.045,.56,.172),rot=(0,-a,0),b=.012,jit=.02)
 for y in(-.29,.29):ring(m,DEEP,(0,y,0),.80,.036,(pi/2,0,0),n=44)
 for i in range(6):a=i*pi/3;m.push((cos(a)*.768,0,sin(a)*.768),(0,-a-pi/2,0));paw(m,(0,0,0),.75,MILK,.02);m.pop()
@P('stand')
def _(m):
 for y in(-.36,.36):
  m.box('c98f58',(0,y,.05),(1.25,.10,.10),b=.04)
  for x in(-.36,.36):m.cyl(SUN,(x,y*.82,.135),.075,.10,rot=(pi/2,0,0),n=20)
 m.box('c98f58',(-.55,0,.05),(.10,.72,.08),b=.03);m.box('c98f58',(.55,0,.05),(.10,.72,.08),b=.03)
@P('hammock')
def _(m):
 for x in(-1,1):
  for y in(-1,1):m.cyl('d9a871',(x*.62,y*.42,.40),.038,.82,rot=(y*.12,x*-.12,0),n=14);m.ball(SUN,(x*.665,y*.465,.81),.055,n=14)
 for x in(-1,1):
  for y in(-1,1):m.rope(MILK,(x*.655,y*.455,.76),(x*.46,y*.30,.53),.03,.016,4)
 m.ball(LAV,(0,0,.50),(.62,.44,.13),n=30,m=12);m.ball('ece2f7',(0,0,.555),(.52,.35,.085),n=28,m=10)
@P('post')
def _(m):
 m.box('d9a871',(0,0,.045),(.80,.74,.09),b=.04);sisal(m,0,0,1.02,.12);m.box(CORAL,(0,0,1.07),(.54,.50,.10),b=.045);m.box(MILK,(0,0,1.125),(.42,.38,.02),b=.008)
 m.rope(MILK,(.22,-.2,1.02),(.22,-.2,.74),0,.009,1);m.ball(SUN,(.22,-.2,.69),.06,n=16)
@P('snack')
def _(m):
 m.box(DEEP,(0,0,.48),(.72,.56,.96),b=.09);m.box(MILK,(0,-.27,.70),(.52,.05,.36),b=.03);m.box('cdeef0',(0,-.29,.70),(.44,.03,.28),b=.02)
 for i in range(12):m.ball(['d99a57','c98445','e6b574'][i%3],(-.15+.1*(i%4),-.305,.61+.075*(i//4)),(.046,.022,.032),n=12)
 m.box('2d5a62',(0,-.275,.28),(.36,.04,.16),b=.03);m.box(SUN,(0,-.36,.16),(.46,.20,.05),b=.02)
 m.push((0,0,1.04));m.cyl(MILK,(0,0,0),.055,.44,rot=(0,pi/2,0),n=18);[m.ball(MILK,(x,0,z),.078,n=16) for x in(-.24,.24) for z in(-.055,.055)];m.pop()
@P('burrow')
def _(m):
 # Low and wavy, for soft paws. A bell hangs by the opening.
 cs=[LAV,MILK,SEAFOAM,MILK]
 for i in range(10):m.push((-1.08+i*.24,.05*sin(i*.75),.40));tube_(m,cs[i%4],.385+.012*(i%2),.33,.246);m.pop()
 for i in(0,9):ring(m,SUN,(-1.21 if i==0 else 1.21,.05*sin(i*.75),.40),.37,.036,(0,pi/2,0),n=34)
 for x in(-.8,0,.8):m.box(DEEP,(x,0,.03),(.12,.72,.06),b=.025)
 m.rope(MILK,(1.24,-.02,.74),(1.24,-.02,.60),0,.008,1);m.ball(CORAL,(1.24,-.02,.57),.05,n=16)
