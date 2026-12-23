"""People. Each one is made of soft layers (skin, hair, clothes, shoes, things they carry) sculpted from simple
volumes, painted in one picture and hung on a skeleton whose joints all rest without rotation.
Blender Z up, face towards -Y. The cast comes from content/people.json."""
import bpy,bmesh,json,math,sys,os
import numpy as np
from math import sin,cos,pi
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
HERE=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,HERE)
import pets
from pets import V,rgb,noise,step,Body
ROOT=os.path.join(HERE,'..','..');OUT=os.path.join(ROOT,'client/art/people');SIZE=1024
D=dict(skin='f2c7a0',hair='8a4b2a',style='long',top='57a9a6',low='3f5f6c',shoe='5a3b28',eyes='5b3a22',shirt='sweater',legs='trousers',pattern='',second='f7f1e2',build=1.,age='adult',beard=0,glasses=0,extra=[],hat='',grin=1,lash=0,freckles=0)
BUDGET=dict(skin=4300,hair=3200,top=2500,low=1500,shoe=1000,coat=2000,sleeve=1100,brow=260,small=900,metal=700,hat=900,bag=700,apron=700)
VOXEL=dict(brow=.0055,small=.0075,metal=.0065)
class Person:
 def __init__(s,k):
  s.k=k;s.layers={};s.joints={};kid=k['age']=='child';s.kid=kid
  s.b=b=.60 if kid else 1.;s.h=h=.93 if kid else 1.07;w=k['build'];s.w=w
  s.hip=V(0,0,.63*b);s.spine=V(0,0,.78*b);s.chest=V(0,0,.95*b);s.neck=V(0,.004,1.115*b);s.hc=V(0,-.008,1.115*b+.226*h);s.sh=(.168*w if not kid else .185)*b
  J=s.joints;J['hips']=(s.hip,None);J['spine']=(s.spine,'hips');J['chest']=(s.chest,'spine');J['neck']=(s.neck,'chest');J['head']=(s.neck+V(0,-.004,.055*h),'neck')
  s.arm={};s.leg={}
  for q,n in((-1,'R'),(1,'L')):
   a=V(q*s.sh,.004,1.045*b);d=V(q*sin(.34),0,-cos(.34));e=a+d*.215*b;f=e+V(q*sin(.24),-.10,-cos(.24))*.195*b;s.arm[n]=(a,e,f,q)
   J['au'+n]=(a,'chest');J['al'+n]=(e,'au'+n);J['ha'+n]=(f,'al'+n)
   x=q*.083*b*(1+(w-1)*.6);t=V(x,0,.60*b);kn=V(x*1.02,-.012,.335*b);an=V(x*1.02,.008,.075*b);s.leg[n]=(t,kn,an,q);J['lu'+n]=(t,'hips');J['ll'+n]=(kn,'lu'+n);J['fo'+n]=(an,'ll'+n)
 def L(s,name):
  if name not in s.layers:s.layers[name]=Body()
  return s.layers[name]
def lock(B,pts,r0,r1,bone='head',tag='hair',flat=(1,1,1),mid=None):
 """A strand: thick in the middle and pointed at the end."""
 n=len(pts)-1
 for i in range(n):
  f=lambda t:(r0+(r1-r0)*t) if mid is None else (r0*(1-t)**2+2*mid*t*(1-t)+r1*t*t);B.rod(pts[i],pts[i+1],f(i/n),f((i+1)/n),bone,tag,flat)
def ring(B,pts,r,bone,tag,bone2=None):
 """A closed, even band through the points."""
 for i in range(len(pts)):B.rod(pts[i],pts[(i+1)%len(pts)],r,r,bone if not callable(bone) else bone(pts[i]),tag)
def round_(c,rx,ry,z,n=22):return [V(c[0]+cos(i*2*pi/n)*rx,c[1]+sin(i*2*pi/n)*ry,z) for i in range(n)]
def body(p):
 k=p.k;b,h,w=p.b,p.h,p.w;S=p.L('skin');c=p.hc;H=lambda x,y,z:c+V(x,y,z)*h
 # Head: skull, round cheeks, a small chin, nose and ears.
 S.egg(H(0,.012,.018),V(.196,.190,.200)*h,'head','head');S.egg(H(0,-.045,-.045),V(.172,.148,.140)*h,'head','head')
 for q in(-1,1):S.egg(H(q*.078,-.098,-.070),V(.088,.078,.078)*h,'head','cheek')
 S.egg(H(0,-.118,-.135),V(.062,.052,.045)*h,'head','chin');S.egg(H(0,-.150,-.090),V(.078,.044,.052)*h,'head','head')
 nr=.026 if not p.kid else .021;S.egg(H(0,-.207,-.034),V(nr,nr*1.05,nr*.88)*h,'head','nose');S.rod(H(0,-.166,.030),H(0,-.198,-.024),.012*h,.017*h,'head','nose')
 for q in(-1,1):S.egg(H(q*.020,-.190,-.042),V(.014,.017,.013)*h,'head','nose');k['style']!='scarf' and S.egg(H(q*.196,.012,-.018),V(.024,.036,.052)*h,'head','ear',(0,q*.18,q*.35));k['style']!='scarf' and S.egg(H(q*.192,-.004,-.055),V(.018,.022,.022)*h,'head','ear')
 S.rod(p.neck+V(0,.004,-.07*b),p.neck+V(0,.0,.07*h),.064*b**.5,.060*h,'neck','neck',bone2='head')
 short=k['shirt'] in('tee','dungaree') ;bare=k['legs'] in('skirt','shorts')
 for n in 'RL':
  a,e,f,q=p.arm[n];d=(f-e)/np.linalg.norm(f-e)
  if short:S.rod(a+(e-a)*.55,e,.047*b,.044*b,'au'+n,'arm')
  S.rod(e if short else e+(f-e)*.55,f,.043*b if short else .036*b,.033*b,'al'+n,'arm')
  # Hand: palm, thumb and three soft fingers, a little curled.
  u=f+d*.045*b;S.egg(u,V(.030,.040,.050)*b**.7,'ha'+n,'hand',(-.28,q*-.24,0));side=V(0,-1,0)
  for i in range(4):
   g=u+V(q*.004,(-.027+i*.0185),-.034)*b**.7;m=g+V(-q*.004,-.004,-.030)*b**.7;t=m+V(-q*.012,-.002,-.022)*b**.7;S.rod(g,m,.0135*b**.6,.0128*b**.6,'ha'+n,'hand');S.rod(m,t,.0128*b**.6,.0110*b**.6,'ha'+n,'hand')
  t0=u+V(-q*.008,-.034,.012)*b**.7;t1=t0+V(-q*.012,-.024,-.026)*b**.7;S.rod(t0,t1,.0155*b**.6,.0125*b**.6,'ha'+n,'hand');S.rod(t1,t1+V(-q*.004,-.004,-.018)*b**.7,.0125*b**.6,.0115*b**.6,'ha'+n,'hand')
  t,kn,an,q=p.leg[n]
  if bare:S.rod(kn+V(0,0,.05*b),an+V(0,0,.0),.049*b,.040*b,'ll'+n,'calf')
 # Brows sit on the skin as small arcs of hair.
 Bw=p.L('brow')
 for q in(-1,1):
  pts=[H(q*x,y,z) for x,y,z in((.032,-.186,.092),(.058,-.184,.103),(.087,-.173,.101),(.110,-.157,.088))];lock(Bw,pts,.0085*h,.0055*h,tag='brow',mid=.0105*h)
def hair(p):
 k=p.k;h=p.h;st=k['style'];c=p.hc;H=lambda x,y,z:c+V(x,y,z)*h
 if st=='none':return
 B=p.L('hair');hatted=bool(k['hat']);rnd=np.random.RandomState(sum(map(ord,k['id'])))
 def cap(low=0.,thick=1.):
  if hatted:thick*=.93
  B.egg(H(0,.030,.052 if not hatted else .030),V(.206*thick,.196*thick,.182*thick)*h,'head','hair');B.egg(H(0,.075,-.02+low),V(.186*thick,.142*thick,.170)*h,'head','hair')
  for q in(-1,1):B.egg(H(q*.150,.040,.03+low*.5),V(.056,.098,.110)*h,'head','hair')
 def fringe(part=.5,drop=.115,n=9,r=.036):
  """Strands from the parting over the forehead to both temples."""
  if hatted:return
  x0=(part-.5)*.24
  for i in range(n):
   t=i/(n-1);q=-1 if t<part else 1;u=(part-t)/max(part,1e-3) if q<0 else (t-part)/max(1-part,1e-3);e=H(max(-.207,min(.207,x0+q*u*.205+(1-u)*q*.012)),-.176+.125*u**2.0,drop-u*.100);m=H(x0*.6+q*u*.150,-.140+.045*u,.180-.030*u);a=H(x0*.8+q*.012,-.02+u*.05,.226-.01*u)
   lock(B,[a,m,e],r*h,.014*h,mid=r*1.25*h)
 def sides(z,n=5,out=.0,y0=-.075,r=.036,wave=0.):
  for q in(-1,1):
   for i in range(n):
    t=i/(n-1);y=y0+.17*t;e=z+rnd.uniform(-.012,.012);x=q*(.184+out-.030*t*t);pts=[H(q*(.120 if not hatted else .150),y*.5+.02,.17 if not hatted else .10),H(q*.196,y,.055)]
    m=max(3,int((.055-e)/.075))
    for j in range(1,m+1):u=j/m;pts.append(H(x+q*wave*sin(u*7+i)*.6-q*.035*u*u,y+wave*cos(u*6+i*1.3)+.012*u,.055+(e-.055)*u))
    lock(B,pts,.034*h,.011*h,mid=r*1.55*h)
 def back(z,n=8,wave=0.,r=.040,spread=1.):
  for i in range(n):
   a=-1.15+2.3*i/(n-1);pts=[H(sin(a)*.10,.10+cos(a)*.05,.18 if not hatted else .10),H(sin(a)*.182,.058+cos(a)*.146,.05)];m=max(3,int((.05-z)/.075));e=z+rnd.uniform(-.018,.018)
   for j in range(1,m+1):u=j/m;pts.append(H(sin(a)*(.178*spread-.025*u)+wave*sin(u*7+i*2),.058+cos(a)*(.140-.030*u)+wave*cos(u*6+i),.05+(e-.05)*u))
   lock(B,pts,.036*h,.013*h,mid=r*1.5*h)
 def bun(x,y,z,r):
  B.egg(H(x,y,z),V(r,r*.95,r*.92)*h,'head','hair')
  for i in range(7):a=i*2*pi/7;pts=[H(x+cos(a+u*2.4)*r*.92*cos(u*1.1-.5),y+sin(a+u*2.4)*r*.88*cos(u*1.1-.5),z+r*.85*sin(u*1.1-.5)) for u in(0,.5,1)];lock(B,pts,.012*h,.012*h,mid=.024*h)
  p.L('small').parts+=[];T=p.L('band');[T.egg(H(x+cos(i*pi/8)*r*.62,y*.93+sin(i*pi/8)*r*.62,z-r*.72),V(.017,.017,.017)*h,'head','band') for i in range(16)]
 def tail(x,y,z,l,wave=.012,r=.052,out=0.):
  T=p.L('band');T.egg(H(x,y,z),V(.036,.036,.026)*h,'head','band')
  for i in range(6):
   a=i*2*pi/6;pts=[H(x,y,z)]+[H(x+out*u+cos(a)*.040*sin(pi*min(1,u*.9+.1))+wave*sin(u*5+i),y+.075*sin(pi*u*.55)+sin(a)*.040*sin(pi*min(1,u*.9+.1)),z+.02-l*u) for u in(.15,.38,.62,.84,1)];lock(B,pts,.024*h,.008*h,mid=r*.95*h)
 if st=='short':
  cap(.03,.985);fringe(.30,.118,8,.034)
  for q in(-1,1):lock(B,[H(q*.188,-.030,.05),H(q*.196,-.036,-.020)],.022*h,.012*h)
  for i in range(7):a=-1.0+2.0*i/6;lock(B,[H(sin(a)*.17,.06+cos(a)*.135,.02),H(sin(a)*.150,.055+cos(a)*.125,-.105+.02*abs(a))],.040*h,.018*h)
 elif st=='crop':
  cap(.04,.955)
  for i in range(0 if hatted else 8):t=i/7;lock(B,[H(-.13+.26*t,-.03,.20-.05*abs(t-.5)),H(-.145+.29*t,-.125+.05*abs(2*t-1)**2,.165-.03*abs(2*t-1))],.036*h,.022*h)
 elif st=='long':cap();fringe(.36,.112,9);sides(-.235,5,.012,wave=.012);back(-.30,9,.012)
 elif st=='wavy':cap(0,1.02);fringe(.62,.108,9);sides(-.26,5,.030,wave=.026,r=.042);back(-.33,9,.024,.046,1.12)
 elif st=='bob':cap(0,1.02);fringe(.5,.085,11,.032);sides(-.130,5,.020,r=.044);back(-.15,9,0,.046,1.06)
 elif st=='bun':cap(.03);fringe(.5,.128,9,.030);bun(0,.105,.222,.086);[lock(B,[H(q*.186,-.055,.05),H(q*.200,-.070,-.04),H(q*.186,-.078,-.12)],.013*h,.006*h) for q in(-1,1)]
 elif st=='tail':cap(.03);fringe(.40,.122,9,.031);tail(0,.205,.105,.34);[lock(B,[H(q*.186,-.050,.05),H(q*.196,-.062,-.05)],.014*h,.006*h) for q in(-1,1)]
 elif st=='pigtails':cap(.03);fringe(.5,.092,11,.030);[tail(q*.205,.055,.055,.25,.010,.044,q*.05) for q in(-1,1)]
 elif st=='braids':
  cap(.03);fringe(.5,.118,9,.031);T=p.L('band')
  for q in(-1,1):
   for i in range(7):B.egg(H(q*(.188+.010*(i%2)-.010*i*.4),-.010-.012*i,-.03-.052*i),V(.036-.0022*i,.034-.002*i,.036)*h,'head','hair',(0,q*(.55 if i%2 else -.55),0))
   T.egg(H(q*.176,-.092,-.392),V(.026,.026,.016)*h,'head','band');lock(B,[H(q*.176,-.092,-.40),H(q*.176,-.096,-.455)],.022*h,.008*h)
 elif st=='curly':
  cap(.02,1.04)
  for i in range(130):
   a=rnd.uniform(0,2*pi);e=math.asin(rnd.uniform(-.45,1));d=V(cos(a)*cos(e),sin(a)*cos(e),sin(e))
   if d[1]<-.42 and d[2]<.52:continue
   B.egg(H(*(V(0,.034,.050)+d*V(.226,.216,.206))),V(1,1,1)*rnd.uniform(.036,.054)*h,'head','hair')
 elif st=='afro':
  B.egg(H(0,.098,.128),V(.262,.226,.226)*h,'head','hair')
  for i in range(190):
   a=rnd.uniform(0,2*pi);e=math.asin(rnd.uniform(-.75,1));d=V(cos(a)*cos(e),sin(a)*cos(e),sin(e))
   if d[1]<-.22 and d[2]<.10:continue
   B.egg(H(*(V(0,.098,.128)+d*V(.258,.222,.222))),V(1,1,1)*rnd.uniform(.030,.046)*h,'head','hair')
 elif st=='bald':
  for q in(-1,1):
   for i in range(5):lock(B,[H(q*(.190-.012*i*i*.35),.0+.040*i,.045),H(q*(.188-.012*i*i*.35),.0+.040*i,-.075)],.028*h,.020*h)
  lock(B,[H(-.10,.165,.0),H(.10,.165,.0)],.044*h,.044*h)
 elif st=='spiky':
  cap(.03,.98)
  for i in range(26):
   a=rnd.uniform(0,2*pi);r=rnd.uniform(.02,.17);lock(B,[H(cos(a)*r,.02+sin(a)*r*.9,.19-r*.45),H(cos(a)*r*1.35,-.01+sin(a)*r*1.15,.265-r*.55)],.036*h,.010*h)
  fringe(.55,.128,8,.030)
 elif st=='scarf':
  # A soft headscarf, worn close to the face and laid over the shoulders.
  C=p.L('cloth');C.egg(H(0,.074,.050),V(.228,.206,.208)*h,'head','cloth');C.egg(H(0,.070,-.06),V(.206,.160,.190)*h,'head','cloth')
  for i in range(34):
   a=-2.62+5.24*i/33;x,z=sin(a)*.186,cos(a)*.212-.012;C.egg(H(x,-.100+.030*abs(sin(a)),z),V(.036,.040,.036)*h,'head','cloth')
  b=p.b
  for i in range(30):
   a=i*2*pi/30;C.rod(p.neck+V(cos(a)*.100,sin(a)*.090,.035),p.neck+V(cos(a)*.185*p.w,sin(a)*.128-.010,-.110)*V(1,1,b),.040,.030,'neck','cloth',bone2='chest')
 if k['beard']:
  q_=k['beard']
  for i in range(11):
   a=-1.45+2.9*i/10;r=V(sin(a)*.172,-.030-cos(a)*.138,-.088-cos(a)*.030);lock(B,[H(*(r+V(0,0,.055*abs(sin(a))**2))),H(*(r*V(.94,.98,1)+V(0,-.004,-.052*q_)))],.032*h,.018*h,mid=.040*h)
  for q in(-1,1):lock(B,[H(q*.010,-.212,-.070),H(q*.050,-.200,-.082),H(q*.080,-.176,-.102)],.017*h,.008*h,mid=.021*h)
def clothes(p):
 k=p.k;b,w=p.b,p.w;T=p.L('top');Lo=p.L('low');kid=p.kid;belly=1+(w-1)*1.3+(.10 if kid else 0);sh=k['shirt'];lg=k['legs']
 C=p.chest;loose=1.06 if sh in('sweater','hoodie','jacket') else 1.
 # Upper body as one piece, bending at the waist.
 T.egg(C+V(0,.006,.015*b),V(.172*w*loose,.112*loose*(.5+.5*w),.150)*b,'chest','top');T.rod(C+V(0,.0,-.02*b),V(0,-.004*belly,.735*b),.142*w*loose*b,.150*belly*loose*b,'chest','top',(1,.76,1),'spine');T.egg(V(0,-.006*belly,.74*b),V(.156*belly*loose,.120*belly*loose,.115)*b,'spine','top')
 hem=.635 if sh in('sweater','hoodie','jacket','scrubs') else .66
 for i in range(20):
  a=i*2*pi/20;x,y=cos(a)*.142*belly*loose*b,sin(a)*.108*belly*loose*b;T.rod((x,y,.74*b),(x*1.03,y*1.03,(hem+.006)*b),.032*b,.024*b,'spine','hem',bone2='hips')
 ring(T,round_((0,0),.142*belly*loose*b*1.03,.108*belly*loose*b*1.03,(hem+.004)*b,24),.0245*b,'hips','hem')
 for n in 'RL':
  a,e,f,q=p.arm[n];r=.060*b*loose;T.egg(a+V(-q*.012,0,.0),V(.074,.074,.072)*b*loose,'au'+n,'sleeve');T.rod(a,e,r*1.12,r*.96,'au'+n,'sleeve');T.rod(a+V(-q*.05*b,0,.012*b),a,.080*b,.070*b,'chest','top',bone2='au'+n)
  if sh in('tee','dungaree'):T.parts[-2]=T.parts[-2][:2]+(a+(e-a)*.72,)+T.parts[-2][3:]
  elif 'coat' in k['extra']:T.parts.pop(-2);T.parts.pop(-2)
  else:
   T.egg(e,V(1,1,1)*r*.98,'al'+n,'sleeve');T.rod(e,e+(f-e)*.86,r*.95,r*.74,'al'+n,'sleeve')
   if sh!='jacket':T.egg(e+(f-e)*.90,V(.047,.047,.022)*b,'al'+n,'cuff',(-.25,q*-.24,0))
 if sh in('sweater','tee'):
  ring(T,round_(p.neck+V(0,-.004,0),.074*b**.5,.070*b**.5,p.neck[2]-.030*b,18),.0175*b**.5,'neck','collar')
 if sh=='turtle':T.rod(p.neck+V(0,0,-.05*b),p.neck+V(0,.0,.018),.082*b**.5,.074*b**.5,'neck','collar')
 if sh in('shirt','jacket','scrubs'):
  for q in(-1,1):lock(T,[p.neck+V(q*.020,.066,.004),p.neck+V(q*.078,.022,-.002),p.neck+V(q*.066,-.058,-.038*b),p.neck+V(q*.022,-.098*b**.5,-.082*b)],.018*b**.5,.012*b**.5,'chest','collar',mid=.026*b**.5)
 if sh=='hoodie':
  for i in range(13):a=-.35+(pi+.7)*i/12;T.egg(p.neck+V(cos(a)*.104,sin(a)*.082+.030,-.030-.020*sin(a))*b**.5,V(.040,.040,.044)*b**.5,'chest','collar')
  T.egg(p.neck+V(0,.110,-.085)*b,V(.092,.052,.080)*b,'chest','collar');[lock(p.L('small'),[p.neck+V(q*.034,-.092*b**.5,-.060*b),p.neck+V(q*.038,-.128*b**.5,-.150*b)],.0075,.0065,'chest','cord') for q in(-1,1)]
  T.egg(V(0,-.118*belly*b,.745*b),V(.092,.030,.050)*b,'spine','pocket')
 # Hips and legs
 Lo.egg(V(0,0,.655*b),V(.150*belly,.114*belly,.085)*b,'hips','low')
 if lg in('skirt','dress'):
  hem=.36 if lg=='skirt' else .20
  for i in range(32):
   a=i*2*pi/32;x,y=cos(a),sin(a);f=1+.045*(i//2%2);side='luL' if x>0 else 'luR';Lo.rod(V(x*.130*belly,y*.098*belly,.665)*b,V(x*.205*f,y*.178*f,hem)*b,.030*b,.026*b,'hips','low',bone2=side if abs(x)>.35 else 'hips')
  Lo.rod(V(0,0,.62*b),V(0,0,(hem+.16)*b),.112*b,.128*b,'hips','low',(1,.86,1))
 for n in 'RL':
  t,kn,an,q=p.leg[n]
  if lg=='dress':Lo.rod(kn,an+V(0,0,.012*b),.056*b,.046*b,'ll'+n,'low')
  if lg in('skirt','dress'):continue
  wide=1.12 if lg in('wide','scrubs','overall') else 1.;Lo.egg(t+V(0,.004,.0),V(.084*belly**.5,.092,.10)*b,'lu'+n,'low');Lo.rod(t,kn,.079*b*belly**.4,.063*b*wide,'lu'+n,'low')
  if lg=='shorts':Lo.parts[-1]=Lo.parts[-1][:2]+(t+(kn-t)*.86,)+Lo.parts[-1][3:4]+(.076*b,)+Lo.parts[-1][5:];continue
  Lo.egg(kn,V(1,1,1)*.063*b*wide,'ll'+n,'low');end=an+V(0,0,.012*b);Lo.rod(kn,end,.062*b*wide,.052*b*wide,'ll'+n,'low');ring(Lo,round_(end,.040*wide*b,.042*wide*b,end[2]+.004,16),.0165*b,'ll'+n,'turn')
 Sh=p.L('shoe')
 for n in 'RL':
  t,kn,an,q=p.leg[n];x=an[0];z=b**.8;boot=k['shoe'][0]=='+'
  Sh.egg((x,-.052*z,.044*z),V(.055,.092,.042)*z,'fo'+n,'shoe');Sh.egg((x,.018*z,.050*z),V(.050,.062,.050)*z,'fo'+n,'shoe');Sh.egg((x,-.100*z,.040*z),V(.052,.050,.036)*z,'fo'+n,'shoe');Sh.rod((x,.006,.055*z),(x,.006,(.150 if boot else .088)*z),.050*z,.054*z,'fo'+n,'shoe',bone2='ll'+n if boot else None)
  ring(Sh,[V(x+cos(a)*.046*z,-.040*z+sin(a)*.098*z,.0145*z) for a in np.arange(20)*pi/10],.0145*z,'fo'+n,'sole')
  Sh.egg((x,-.04*z,.014*z),V(.050,.100,.013)*z,'fo'+n,'sole')
def things(p):
 k=p.k;b,w,h=p.b,p.w,p.h;c=p.hc;H=lambda x,y,z:c+V(x,y,z)*h;belly=1+(w-1)*1.3
 for x in k['extra']:
  if x=='coat':
   # An open white coat with lapels over the scrubs.
   C=p.L('coat')
   for i in range(37):
    a=-pi/2+.42+(2*pi-.84)*i/36;x_,y=cos(a),sin(a);C.rod(V(x_*.178*w,y*.124,1.03*b)*V(1,1,1),V(x_*.176*belly,y*.140*belly,.72*b),.026,.026,'chest','coat',bone2='spine');C.rod(V(x_*.176*belly,y*.140*belly,.72*b),V(x_*.218*belly,y*.180*belly,.405*b),.027,.0245,'hips','coat',bone2=('luL' if x_>0 else 'luR') if abs(x_)>.3 else 'hips')
   for n in 'RL':
    # The sleeves are a piece of their own, or they would grow together with the coat.
    a,e,f,q=p.arm[n];r=.071*b;C=p.L('sleeve');C.egg(a+V(-q*.010,0,.004),V(.084,.084,.080)*b,'au'+n,'coat');C.rod(a,e,r*1.10,r,'au'+n,'coat');C.egg(e,V(1,1,1)*r,'al'+n,'coat');C.rod(e,e+(f-e)*.80,r,r*.84,'al'+n,'coat');C.rod(a+V(-q*.10,.0,.026),a,.060,.082,'chest','coat',bone2='au'+n);C=p.L('coat')
    lock(C,[p.neck+V(q*.018,.078,-.004),p.neck+V(q*.090,.030,-.012),p.neck+V(q*.098,-.076,-.090),p.neck+V(q*.060,-.142,-.215)],.020,.012,'chest','lapel',mid=.034);C.egg(V(q*.120,-.172*belly**.5,.60),V(.050,.016,.050),'hips','pocket')
   M=p.L('metal');pts=[p.neck+V(sin(a)*.098,cos(a)*.078+.002,-.012-.0*a) for a in np.linspace(-1.9,1.9,13)];lock(M,pts,.0105,.0105,'chest','tube')
   for q in(-1,1):lock(M,[pts[-1] if q>0 else pts[0],p.neck+V(q*.086,-.125,-.12),p.neck+V(q*.050+.012,-.166,-.205)],.0105,.0095,'chest','tube')
   lock(M,[p.neck+V(-.038,-.166,-.205),p.neck+V(.012,-.176,-.245),p.neck+V(.062,-.166,-.205)],.0095,.0095,'chest','tube');M.egg(p.neck+V(.014,-.182,-.268),V(.026,.013,.026),'chest','disc')
  if x=='bag':
   B=p.L('bag');B.egg(V(.235*w,.01,.565)*b,V(.058,.115,.100)*b,'hips','bag');B.egg(V(.262*w,.01,.605)*b,V(.040,.108,.052)*b,'hips','flap');pts=[V(-.115*w,.010,1.085)*b,V(-.06*w,-.118,1.00)*b,V(.075*w,-.142*belly**.6,.84)*b,V(.205*w,-.070,.66)*b];lock(B,pts,.0165*b,.0165*b,'chest','strap');pts=[V(-.115*w,.010,1.085)*b,V(-.05*w,.128,.99)*b,V(.09*w,.140,.82)*b,V(.205*w,.075,.66)*b];lock(B,pts,.0165*b,.0165*b,'chest','strap')
  if x=='scarf':
   B=p.L('cloth2')
   for i in range(16):a=i*2*pi/16;B.egg(p.neck+V(cos(a)*.092,sin(a)*.086-.004,-.012+.012*sin(a*3))*V(b**.5,b**.5,1),V(.036,.036,.036)*b**.5,'neck','knit')
   lock(B,[p.neck+V(.050,-.090*b**.5,-.02),p.neck+V(.066,-.134*b**.5,-.12*b),p.neck+V(.072,-.146*b**.5,-.27*b)],.036*b**.5,.034*b**.5,'chest','knit',(1.15,.62,1))
  if x=='camera':
   M=p.L('metal');z=.86*b;M.egg((0,-.165*belly**.6,z),V(.074,.034,.046),'chest','box');M.rod((-.060,-.165,z-.020),(.060,-.165,z-.020),.030,.030,'chest','box');M.rod((-.060,-.165,z+.016),(.060,-.165,z+.016),.030,.030,'chest','box');M.rod((0,-.190,z),(0,-.232,z),.031,.029,'chest','disc');M.egg((.0,-.165,z+.048),V(.028,.024,.016),'chest','box')
   for q in(-1,1):lock(M,[V(q*.070,-.160,z+.010),V(q*.105,-.110,.99*b),p.neck+V(q*.082,.0,-.025),p.neck+V(q*.03,.075,-.012)],.0095,.0095,'chest','tube')
  if x=='apron':
   A=p.L('apron')
   for i in range(17):
    u=i/16;a=-pi/2-1.05+2.1*u;x_,y=cos(a),sin(a);A.rod(V(x_*.168*belly,y*.146*belly,.70)*b,V(x_*.205*belly,y*.180*belly,.43)*b,.019,.018,'spine','apron',bone2='hips')
    if 3<i<13:A.rod(V((u-.5)*.24,-.133*w,.985)*b,V(x_*.168*belly,y*.146*belly,.70)*b,.018,.019,'chest','apron',bone2='spine')
   for q in(-1,1):lock(A,[V(q*.072,-.125*w,.985)*b,V(q*.090,-.080,1.06)*b,V(q*.070,.05,1.09)*b],.013*b,.013*b,'chest','apron')
   A.egg(V(0,-.196*belly,.60)*b,V(.074,.016,.044)*b,'hips','pocket')
  if x=='belt':
   A=p.L('bag')
   ring(A,round_((0,0),.170*belly*b,.130*belly*b,.655*b,24),.0235*b,'hips','strap')
   for q in(-1,1):A.egg(V(q*.165*belly,-.05,.60)*b,V(.036,.056,.062)*b,'hips','bag')
  if x=='vest':
   A=p.L('cloth2')
   for i in range(35):
    a=-pi/2+.16+(2*pi-.32)*i/34;A.rod(V(cos(a)*.150*w,sin(a)*.118,1.030-.10*abs(cos(a))**3)*b,V(cos(a)*.186*belly,sin(a)*.146*belly,.70)*b,.024*b,.025*b,'chest','vest',bone2='spine')
   for q in(-1,1):
    for x_ in(.070,.100,.128):lock(A,[V(q*x_,-.112,1.015)*b,V(q*x_,-.055,1.075-.10*(x_-.07))*b,V(q*x_,.050,1.080-.10*(x_-.07))*b,V(q*x_,.110,1.010)*b],.026*b,.026*b,'chest','vest')
  if x=='dungaree':
   A=p.L('low');A.rod(V(-.07,-.120*w,.955)*b,V(.07,-.120*w,.955)*b,.024*b,.024*b,'chest','bib')
   for i in range(7):u=i/6-.5;A.rod(V(u*.17,-.122*w+.03*abs(u),.955)*b,V(u*.26,-.128*belly+.06*u*u,.69)*b,.022*b,.026*b,'chest','bib',bone2='spine')
   for q in(-1,1):lock(A,[V(q*.080,-.115*w,.965)*b,V(q*.098,-.055,1.075)*b,V(q*.088,.06,1.075)*b,V(q*.045,.125,.90)*b,V(q*.05,.128,.70)*b],.020*b,.020*b,'chest','bib')
 if k['glasses']:
  G=p.L('metal')
  for q in(-1,1):
   for i in range(20):a=i*pi/10;G.egg(H(q*.076+cos(a)*.060,-.208+.018*(abs(q*.076+cos(a)*.060)/.13)**2,.036+sin(a)*.058),V(1,1,1)*.0082*h,'head','rim')
   lock(G,[H(q*.134,-.188,.045),H(q*.186,-.09,.040),H(q*.205,.01,.022)],.0078*h,.0078*h,'head','rim')
  lock(G,[H(-.020,-.214,.040),H(0,-.219,.046),H(.020,-.214,.040)],.0078*h,.0078*h,'head','rim')
 hat=k['hat']
 if hat:
  A=p.L('hat')
  if hat[0]=='cap':
   A.egg(H(0,.026,.088),V(.216,.212,.176)*h,'head','hat');A.egg(H(0,.02,.265),V(.018,.018,.014)*h,'head','hat')
   for i in range(19):u=i/18-.5;A.rod(H(u*.32,-.150+.16*u*u,.108),H(u*.33,-.330+.50*u*u,.072-.10*u*u),.017*h,.0145*h,'head','brim')
  if hat[0]=='beanie':
   A.egg(H(0,.026,.105),V(.218,.214,.180)*h,'head','hat');A.egg(H(0,.03,.300),V(.056,.056,.052)*h,'head','pompom')
   [ring(A,round_(H(0,.022,0),.206*h,.200*h,H(0,0,z_)[2],26),.027*h,'head','cuffhat') for z_ in(.078,.106)]
  if hat[0]=='helmet':
   A.egg(H(0,.026,.100),V(.224,.226,.182)*h,'head','hat');A.rod(H(0,-.16,.215),H(0,.20,.215),.024*h,.024*h,'head','hat')
   [ring(A,[H(cos(a)*(.222+d_),.012+sin(a)*((.262 if sin(a)<0 else .216)+d_),.092) for a in np.arange(32)*pi/16],.0155*h,'head','brim') for d_ in(0,.014)]
  if hat[0]=='straw':
   A.egg(H(0,.026,.115),V(.206,.204,.165)*h,'head','hat')
   for i in range(44):a=i*pi/22;A.rod(H(cos(a)*.19,.022+sin(a)*.19,.110),H(cos(a)*.335,.022+sin(a)*.325,.088),.019*h,.016*h,'head','brim')
   [ring(A,round_(H(0,.024,0),.204*h,.200*h,H(0,0,z_)[2],24),.0165*h,'head','ribbon') for z_ in(.120,.136)]
# More patterns, added by the player's own wardrobe (robe.py).
MORE={}
def paint(k,p,tagname,P,N,ao):
 """Colours for one tag. Fabric, hair and skin each get their own fine pattern."""
 n=len(P);c=p.hc;h=p.h;b=p.b;X=(P-c)/h;x,y,z=P[:,0],P[:,1],P[:,2];ax=np.abs(x);C=np.zeros((n,3))
 def on(a,col):
  a=np.clip(a,0,1)[:,None];C[:]=C*(1-a)+np.asarray(col)*a
 def fabric(col,rough=.05,f=170):C[:]=rgb(col);C[:]*=(1+((noise(P,f,3)-.5)*rough*2+(noise(P,14,5)-.5)*(.07 if rough>.03 else .02))[:,None])
 def folds(q,amount=.10):
  for nme in('alL','alR','llL','llR','auL','auR'):
   j=p.joints[nme][0];d=np.linalg.norm(P-j,axis=1);C[:]*=(1-amount*np.exp(-(d/(.055*b))**2)*step(.35,.8,np.sin((z+.35*ax)*135/b+noise(P,18,7)*5)))[:,None]
 L=tagname
 hands=np.minimum(np.linalg.norm(P-p.joints['haL'][0],axis=1),np.linalg.norm(P-p.joints['haR'][0],axis=1))
 if L=='skin':
  s=rgb(k['skin']);fair=s.mean()>.62;C[:]=s;C[:]*=(1+(noise(P,60,1)-.5)[:,None]*.030)
  warm=np.clip(s*np.array([1.02,.70,.62]) if fair else s*np.array([1.12,.72,.62]),0,1);head=step(-.27,-.22,X[:,2]);front=step(.02,-.06,X[:,1])*head
  for q in(-1,1):on(np.exp(-(((X[:,0]-q*.108)/.046)**2+((X[:,2]+.062)/.036)**2))*front*.62,warm)
  on(np.exp(-((X[:,0]/.032)**2+((X[:,1]+.225)/.03)**2+((X[:,2]+.038)/.028)**2))*.40,warm);on(step(.180,.205,np.abs(X[:,0]))*step(.05,.0,X[:,2])*head*.35,warm);on(np.exp(-(hands/(.03*b))**2)*0+step(.045,.095,hands)*0,warm)
  for q in 'LR':
   j=p.joints['ha'+q][0];on(step(-.060*b,-.095*b,z-j[2])*step(.12*b,.09*b,np.linalg.norm(P-j,axis=1))*.30,warm)
  # Eye sockets: a little deeper colour, so the eyes sit in the face.
  for q in(-1,1):d=np.sqrt(((X[:,0]-q*.076)/.066)**2+((X[:,2]-.036)/.070)**2);on(step(1.25,.80,d)*front*.30,s*np.array([.80,.66,.62]))
  # Mouth
  u=np.clip(X[:,0]/(.054 if k['grin'] else .046),-1,1);mz=-.099+.021*u*u;m=(np.abs(u)<1)&(X[:,1]<-.10)&(X[:,2]<-.05)
  if k['grin']:
   low=-.098-.026*np.clip(1-u*u,0,1)**.7;inside=step(-.002,.0015,mz-X[:,2])*step(-.002,.0015,X[:,2]-low)*m;on(inside,rgb('7c2a2c'));on(inside*step(-.0125,-.0095,X[:,2]-mz),rgb('fff8ec'));on(inside*step(low+.013,low+.008,X[:,2])*.9,rgb('d9696a'))
   line=np.exp(-((X[:,2]-mz)/.0045)**2)*m;on(line*.75,s*np.array([.50,.30,.28]));on(np.exp(-((X[:,2]-low+.006)/.0062)**2)*m*(1-u*u)*.55,warm*np.array([.95,.72,.72]))
  else:
   on(np.exp(-((X[:,2]-mz)/.0042)**2)*m*.9,s*np.array([.48,.28,.26]));on(np.exp(-((X[:,2]-mz+.012)/.0075)**2)*m*(1-u*u)*.55,warm*np.array([.95,.70,.70]))
  for q in(-1,1):on(np.exp(-(((X[:,0]-q*.076)/.010)**2+((X[:,2]+.066)/.014)**2))*front*.30,s*np.array([.72,.52,.48]))
  if k['freckles']:on(step(.70,.80,noise(P,105/h,9))*np.exp(-(((np.abs(X[:,0])-.075)/.055)**2+((X[:,2]+.030)/.026)**2))*front*.55,s*np.array([.74,.52,.40]))
  for q in(-1,1):on(np.exp(-(((X[:,0]-q*.014)/.006)**2+((X[:,2]+.056)/.0055)**2))*step(-.18,-.20,X[:,1])*.55,s*np.array([.55,.34,.30]))
 elif L in('hair','brow'):
  base=rgb(k['hair']);C[:]=base;flow=np.stack([np.arctan2(X[:,0],-(X[:,1]-.03))*.26,X[:,2]*.10,np.zeros(n)],1);s1=noise(flow,105,21)-.5;s2=noise(flow,48,22)-.5;a=.62 if L=='hair' else .2;dark=base.mean()<.25
  if k['style'] in('afro','curly') and L=='hair':s1=noise(P,60,21)-.5;s2=noise(P,26,22)-.5;a=.62 if dark else .26
  C[:]*=(1+(s1*a+s2*a*.8))[:,None];shine=np.exp(-((X[:,2]-.150-.02*s2*4)/.026)**2)*step(-.2,.4,N[:,2])*step(.6,.0,X[:,1])*(.5+s1*1.6);on(np.clip(shine,0,1)*(.40 if dark else .34),np.clip(base*1.5+.16,0,1))
  if L=='brow':C[:]*=.80
 elif L in('top','low','coat','sleeve','cloth','cloth2','apron','hat','bag','band'):
  tint=k.get('tint');col=dict(top=k['top'],low=k['low'],coat='fdfbf4',sleeve='fdfbf4',cloth=k['second'],cloth2='f28c28' if 'vest' in k['extra'] else 'd8483c',apron='fff3dc',hat=k['hat'][1] if k['hat'] else 'ffffff',bag='a9672f',band=k['second'] if k['second']!='f7f1e2' else 'e85a86')[L]
  if tint and L in('cloth','cloth2','apron','bag'):col=tint
  fabric(col,.018 if L in('coat','sleeve') else .05 if L!='low' else .09,170 if L!='low' else 230);base=rgb(col);pat=k['pattern'];dark=base*.72
  if L=='top':
   s=rgb(k['second']);ang=np.arctan2(x,-y);z0=z;arm_=np.zeros(n,bool)
   for nn in 'RL':
    a_,e_,f_,q_=p.arm[nn]
    for s0,s1,l0 in((a_,e_,0.),(e_,f_,np.linalg.norm(e_-a_))):
     ab=s1-s0;l=np.linalg.norm(ab);t=((P-s0)@ab)/(l*l);R=P-s0-np.clip(t,0,1)[:,None]*ab;d=np.linalg.norm(R,axis=1);hit=(d<.085*b)&(t>(.18 if l0==0 else 0))&(ax>p.sh-.01*b)
     ang=np.where(hit,np.arctan2(R[:,0]*q_,-R[:,1])*.40,ang);z0=np.where(hit,1.045*b-l0-np.clip(t,0,1.2)*l,z0);arm_|=hit
   if pat=='stripes':on(step(.25,.45,np.sin(z0*92/b)),s)
   elif pat=='plaid':
    u=ang*.16/b;w_=72;on(step(.35,.55,np.sin(z0*w_/b))*.42,s);on(step(.35,.55,np.sin(u*w_))*.42,s);on(step(.955,.985,np.sin(z0*w_/b+pi))*.55,dark);on(step(.955,.985,np.sin(u*w_+pi))*.55,dark)
   elif pat=='dots':
    q=np.stack([ang*.16,z0,0*z],1)/(.052*b);i=np.floor(q[:,1]);u=q[:,0]+.5*(i%2);on(step(.27,.21,np.hypot(u-np.floor(u)-.5,q[:,1]-i-.5)),s)
   elif pat=='knit':C[:]*=(1+.085*np.sin(z0*330/b+3*np.abs(np.sin(ang*21))))[:,None];on(step(.3,.5,np.sin(ang*22))*step(.02,.0,np.abs(z-.955*b)-.018*b),s);on((np.abs(z-.925*b)<.006*b)*1.,s);on((np.abs(z-.985*b)<.006*b)*1.,s)
   elif pat=='heart':
    u=x/(.052*b);v=(z-.915*b)/(.052*b);on(step(.12,-.12,(u*u+v*v-1)**3-u*u*v**3*1.4)*step(-.05,-.08,y),s)
   elif pat in MORE:MORE[pat](on,ang,z0,x,y,b,s,rgb)
   elif pat=='block':on(step(.905*b,.900*b,z0)*step(.80*b,.805*b,z0)*1.,s)
   if k['shirt'] in('shirt','jacket'):
    on(np.exp(-(x/.004)**2)*step(-.03,-.06,y)*step(1.05*b,1.02*b,z)*.55,dark)
    for i in range(5):on(step(.0125,.0095,np.hypot(x-.013*(k['shirt']=='jacket'),z-(1.0-i*.075)*b))*step(-.03,-.06,y),rgb('fff6e0') if k['shirt']=='shirt' else rgb('ffcf55'))
   if k['shirt']=='scrubs':on(step(.0,.02,1.075*b-z-ax*1.4)*0+step(.03*b,.0,ax-(z-1.0*b)*.62)*step(1.0*b,1.01*b,z)*step(-.04,-.08,y),rgb(k['skin']))
   on(step(.655*b,.650*b,z)*step(.12*b,.16*b,hands)*.22,dark)
   if k['shirt'] in('sweater','hoodie','turtle'):on(step(.4,.7,np.sin(ang*70))*step(.685*b,.675*b,z)*step(.14*b,.18*b,hands)*.30,dark)
  if L=='low':
   on(np.exp(-((ax-.150*b)/.0045)**2)*step(.60*b,.56*b,z)*.0,dark);on(np.exp(-(x/.004)**2)*step(-.05,-.08,y)*step(.60*b,.63*b,z)*.5,dark);on((z<.105*b)*(z>.1*b)*.4,dark);on(step(.5,.8,noise(P,9,12))*.10,np.clip(base*1.4,0,1))
   if k['legs']=='skirt' and pat!='none':on((np.abs(z-.385*b)<.008*b)*.8,rgb(k['second']))
   if k.get('lowpat') in MORE:MORE[k['lowpat']](on,np.arctan2(x,-y),z,x,y,b,rgb(k['second']),rgb)
   if 'dungaree' in k['extra']:
    for q in(-1,1):on(step(.017*b,.013*b,np.hypot(x-q*.078*b,z-.955*b))*(y<0),rgb('ffcf55'))
  if L=='coat':on(np.exp(-((z-.425*b)/.0035)**2)*.4,rgb('cfc8b6'));on(step(.62,.655,z)*step(.665,.655,z)*step(.03,.0,np.abs(ax-.12)-.05)*(y<-.08)*.5,rgb('cfc8b6'));on(step(.03,.026,np.hypot(x+.105,(z-.955)*1.0))*0,rgb('ffffff'));hx=(x-.108)/.024;hz=(z-.945)/.024;on(step(.12,-.12,(hx*hx+hz*hz-1)**3-hx*hx*hz**3*1.4)*(y<-.06),rgb('e8505b'))
  if L in('cloth','cloth2'):C[:]*=(1+.08*np.sin(z*250+x*60))[:,None]*1. if 'vest' not in k['extra'] else 1.
  if L=='cloth2' and 'vest' in k['extra']:
   for zz in(.80,.92):on(step(.015*b,.012*b,np.abs(z-zz*b)),rgb('fff3a0'))
  if L=='apron':on(step(.0,.02,.455*b-z)*.0,dark);hx=x/(.040*b);hz=(z-.845*b)/(.040*b);on(step(.12,-.12,(hx*hx+hz*hz-1)**3-hx*hx*hz**3*1.4)*(y<-.05),rgb('e8505b'));on((np.abs(z-.45*b)<.008*b)*1.,rgb('e8505b'))
  if L=='hat':
   if k['hat'][0]=='beanie':C[:]*=(1+.16*np.sin(np.arctan2(X[:,0],X[:,1])*26))[:,None];on(step(.235,.250,X[:,2]),rgb('fffaf0'));on(step(.135,.125,X[:,2])*step(.045,.055,X[:,2]),np.clip(base*1.25+.06,0,1))
   elif k['hat'][0]=='straw':C[:]*=(1+.14*np.sin(np.hypot(X[:,0],X[:,1])*260)*step(.2,.6,N[:,2])+.10*np.sin(X[:,2]*230))[:,None];on(step(.155,.150,X[:,2])*step(.100,.106,X[:,2])*step(.235,.225,np.hypot(X[:,0],X[:,1]-.02)),rgb('d8483c'))
   elif k['hat'][0]=='cap':on(np.exp(-(np.sin(np.arctan2(X[:,0],X[:,1]-.02)*3)/.06)**2)*step(.12,.14,X[:,2])*.35,dark);hx=X[:,0]/.038;hz=(X[:,2]-.170)/.038;on(step(.12,-.12,(hx*hx+hz*hz-1)**3-hx*hx*hz**3*1.4)*(X[:,1]<-.08),rgb('fff6e2'))
   elif k['hat'][0]=='helmet':on(step(.02,.01,np.abs(X[:,2]-.105))*.0,dark);hx=X[:,0]/.040;hz=(X[:,2]-.165)/.040;on(step(.12,-.12,(hx*hx+hz*hz-1)**3-hx*hx*hz**3*1.4)*(X[:,1]<-.1),rgb('57a9a6'))
  if L=='bag':C[:]*=(1+(noise(P,40,8)-.5)*.16)[:,None];on(step(.0,.003,.0035-np.abs(z-.572*b))*(ax>.15*b)*.6,rgb('6d3f1b'));on(step(.018*b,.014*b,np.hypot(y,z-.575*b))*(ax>.20*b),rgb('ffcf55'))
  folds(L)
 elif L=='shoe':
  col=k['shoe'].lstrip('+');fabric(col,.04);z_=z/b**.8;on(step(.030,.026,z_),rgb('fff3dc') if '+' not in k['shoe'] else rgb('3a2a22'));on(step(.4,.6,np.sin((y/b**.8)*230))*(np.abs(ax-p.leg['L'][2][0])<.020*b)*step(-.03,-.045,y/b**.8)*step(-.10,-.09,y/b**.8)*(z_>.055),rgb('fff6e6'))
 elif L=='metal':
  C[:]=rgb('2b3238')
  if 'coat' in k['extra']:C[:]=rgb('2f6a80');d=np.linalg.norm(P-(p.neck+V(.014,-.182,-.268)),axis=1);on(step(.032,.028,d),rgb('d5dee0'))
  if 'camera' in k['extra']:on(step(-.188,-.192,y)*(z<1.0*b),rgb('8fb4c2'))
  if k['glasses']:on(1.*(z>c[2]-.1*h),rgb(k['glasses'] if isinstance(k['glasses'],str) else '3a2c2a'))
 elif L=='small':C[:]=rgb('fff3dc')
 # Shade in folds is warm, light from above is a little cool.
 a=(.52+.48*ao)[:,None];C[:]=C*(a if L not in('skin',) else 1)*(np.array([1,1,1]) if L!='skin' else (np.array([.99,.86,.80])+(np.array([1,1,1])-np.array([.99,.86,.80]))*ao[:,None])*(.72+.28*ao[:,None]))
 C[:]*=np.stack([.95+.07*N[:,2],.95+.055*N[:,2],.97+.035*N[:,2]],1);return np.clip(C,0,1)
def chart(o,k,p,names,S,near=None):
 """Unfolds the mesh and finds place, direction and shade for every point of its picture. The head gets more room."""
 me=o.data;bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=0,margin_method='FRACTION');bpy.ops.object.mode_set(mode='OBJECT')
 me.calc_loop_triangles();nv=len(me.vertices);co=np.empty(nv*3);me.vertices.foreach_get('co',co);co=co.reshape(-1,3);no=np.empty(nv*3);me.vertices.foreach_get('normal',no);no=no.reshape(-1,3)
 # Bigger islands for skin that belongs to the face.
 uv=np.empty(len(me.loops)*2);me.uv_layers[0].data.foreach_get('uv',uv);uv=uv.reshape(-1,2)
 mats=np.empty(len(me.polygons),int);me.polygons.foreach_get('material_index',mats);lv=np.empty(len(me.loops),int);me.loops.foreach_get('vertex_index',lv);chosen=np.zeros(len(me.loops),bool)
 for f in me.polygons:
  if names[mats[f.index]]=='skin' and co[f.vertices[0]][2]>p.hc[2]-.24*p.h and no[f.vertices[0]][1]<.25:chosen[f.loop_start:f.loop_start+f.loop_total]=True
 uv[chosen]*=2.4;me.uv_layers[0].data.foreach_set('uv',uv.ravel());bpy.ops.object.mode_set(mode='EDIT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.pack_islands(margin=.004,rotate=True,margin_method='FRACTION');bpy.ops.object.mode_set(mode='OBJECT');me.uv_layers[0].data.foreach_get('uv',uv_:=np.empty(len(me.loops)*2));uv=uv_.reshape(-1,2)
 me.calc_loop_triangles();m=len(me.loop_triangles);tr=np.empty(m*3,int);me.loop_triangles.foreach_get('vertices',tr);tr=tr.reshape(-1,3);tl=np.empty(m*3,int);me.loop_triangles.foreach_get('loops',tl);tl=tl.reshape(-1,3);tm=np.empty(m,int);me.loop_triangles.foreach_get('material_index',tm)
 tree=BVHTree.FromPolygons([Vector(v) for v in co]+([Vector(v) for v in near[0]] if near else []),tr.tolist()+([[i+nv for i in t] for t in near[1]] if near else []));rng=np.random.RandomState(2);D_=rng.normal(size=(16,3));D_/=np.linalg.norm(D_,axis=1,keepdims=True);ao=np.zeros(nv)
 for i in range(nv):
  q=Vector(co[i]+no[i]*.006);h=0
  for d in D_:
   d=d if d@no[i]>0 else -d;hit=tree.ray_cast(q,Vector(d),.18)
   if hit[0]:h+=1-hit[3]/.18*.75
   elif d[2]<-.3 and co[i][2]<.10:h+=.35
  ao[i]=1-h/16
 pos=np.zeros((S,S,3));nor=np.zeros((S,S,3));aos=np.zeros((S,S));lay=np.full((S,S),-1);fill=np.zeros((S,S),bool)
 for a in range(m):
  q=uv[tl[a]]*S-.5;lo=np.maximum(0,np.floor(q.min(0)-1.2)).astype(int);hi=np.minimum(S-1,np.ceil(q.max(0)+1.2)).astype(int)
  X,Y=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1));d=(q[1][1]-q[2][1])*(q[0][0]-q[2][0])+(q[2][0]-q[1][0])*(q[0][1]-q[2][1])
  if abs(d)<1e-9:continue
  u=((q[1][1]-q[2][1])*(X-q[2][0])+(q[2][0]-q[1][0])*(Y-q[2][1]))/d;v=((q[2][1]-q[0][1])*(X-q[2][0])+(q[0][0]-q[2][0])*(Y-q[2][1]))/d;w=1-u-v
  e=1.2/max(1,math.sqrt(abs(d)));inside=(u>=-e)&(v>=-e)&(w>=-e);core=(u>=0)&(v>=0)&(w>=0);yy,xx=Y[inside],X[inside];put=core[inside]|~fill[yy,xx];yy,xx=yy[put],xx[put];U=np.stack([u[inside][put],v[inside][put],w[inside][put]],1)
  pos[yy,xx]=U@co[tr[a]];nor[yy,xx]=U@no[tr[a]];aos[yy,xx]=U@ao[tr[a]];lay[yy,xx]=tm[a];fill[yy,xx]|=core[inside][put]
 return pos,nor,aos,lay
def spread(im,any_,path):
 """Colour a little past every edge, so nothing else shines through from far away."""
 S=len(im);full=any_.copy()
 for _ in range(5):
  acc=np.zeros((S,S,3));cnt=np.zeros((S,S))
  for dy,dx in((0,1),(1,0),(0,-1),(-1,0)):acc+=np.roll(im[...,:3]*full[...,None],(dy,dx),(0,1));cnt+=np.roll(full,(dy,dx),(0,1))
  new=~full&(cnt>0);im[new,:3]=acc[new]/cnt[new][:,None];full|=new
 pic=bpy.data.images.new('skin',S,S,alpha=True);pic.alpha_mode='CHANNEL_PACKED';pic.pixels.foreach_set(im.astype(np.float32).ravel());pic.filepath_raw=path;pic.file_format='PNG';pic.save()
def bake(o,k,p,names):
 pos,nor,aos,lay=chart(o,k,p,names,SIZE);S=SIZE;im=np.ones((S,S,4));im[...,:3]=rgb(k['top']);any_=lay>=0
 for i,nme in enumerate(names):
  s=lay==i
  if s.any():
   N=nor[s];N=N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-9);im[s,:3]=paint(k,p,nme,pos[s],N,np.clip(aos[s],0,1))
 spread(im,any_,os.path.join(OUT,k['id']+'.png'))
def weights(B,co,names):
 D_=np.stack([B.distance(q,co) for q in B.parts],1);e=np.exp(-np.clip(D_-D_.min(1,keepdims=True),0,1)/.018);W=np.zeros((len(co),len(names)))
 for i,q in enumerate(B.parts):
  if q[0]=='rod' and q[8]:
   ab=q[2]-q[1];u=np.clip(((co-q[1])@ab)/(ab@ab),0,1);W[:,names.index(q[5])]+=e[:,i]*(1-u);W[:,names.index(q[8])]+=e[:,i]*u
  else:W[:,names.index(q[5])]+=e[:,i]
 W/=W.sum(1,keepdims=True);top=np.sort(W,1)[:,-4][:,None];W[W<np.maximum(top,.02)]=0;return W/W.sum(1,keepdims=True)
def skeleton(p,joints):
 """The bones, and a function that hangs a mesh on them."""
 arm=bpy.data.armatures.new('rig');rig=bpy.data.objects.new('rig',arm);bpy.context.collection.objects.link(rig);bpy.context.view_layer.objects.active=rig;bpy.ops.object.mode_set(mode='EDIT')
 for nme,(q,par) in p.joints.items():
  b=arm.edit_bones.new(nme);b.head=Vector(q);b.tail=Vector(q)+Vector((0,0,.05));b.roll=0
  if par:b.parent=arm.edit_bones[par]
 bpy.ops.object.mode_set(mode='OBJECT')
 def bind(ob,w):
  for j,nme in enumerate(joints):
   ids=np.nonzero(w[:,j])[0]
   if len(ids):
    vg=ob.vertex_groups.new(name=nme)
    for i in ids:vg.add([int(i)],float(w[i,j]),'REPLACE')
  ob.parent=rig;ob.modifiers.new('rig','ARMATURE').object=rig
 return bind
def eyeballs(p,joints,bind):
 # Eyes: shallow bowls. White, iris, light, lashes and lid are drawn from the UV by the game.
 bm=bmesh.new();lay=bm.loops.layers.uv.new('UVMap');h=p.h;er=(.0435 if not p.kid else .049)*h
 for s in(-1,1):
  c=Vector(p.hc+V(s*.071,-.1545,.030)*h);turn=Matrix.Rotation(s*.36,3,'Z');rows=[]
  for i in range(7):
   a=i/6*pi/2*.97;rows.append([bm.verts.new(c+turn@Vector((sin(a)*cos(j*pi/12)*er,-cos(a)*er*.74,sin(a)*sin(j*pi/12)*er*1.14))) for j in range(24)] if i else [bm.verts.new(c+turn@Vector((0,-er*.74,0)))])
  uvs=lambda i,j:(.5+.5*(i/6)*cos(j*pi/12),.5+.5*(i/6)*sin(j*pi/12))
  for i in range(6):
   for j in range(24):
    f=[(rows[0][0],(0,0)),(rows[1][j],(1,j)),(rows[1][(j+1)%24],(1,j+1))] if i==0 else [(rows[i][j],(i,j)),(rows[i+1][j],(i+1,j)),(rows[i+1][(j+1)%24],(i+1,j+1)),(rows[i][(j+1)%24],(i,j+1))]
    face=bm.faces.new([v for v,_ in f]);face.smooth=True
    for lp,(_,q) in zip(face.loops,f):lp[lay].uv=uvs(*q)
 bm.normal_update();me=bpy.data.meshes.new('eyes');bm.to_mesh(me);bm.free();eo=bpy.data.objects.new('eyes',me);bpy.context.collection.objects.link(eo);w=np.zeros((len(me.vertices),len(joints)));w[:,joints.index('head')]=1;bind(eo,w);me.materials.append(bpy.data.materials.new('eye'))
def build(k):
 for o in list(bpy.data.objects):bpy.data.objects.remove(o,do_unlink=True)
 for me in list(bpy.data.meshes):bpy.data.meshes.remove(me)
 for a in list(bpy.data.armatures):bpy.data.armatures.remove(a)
 for m in list(bpy.data.materials):bpy.data.materials.remove(m)
 k={**D,**k};p=Person(k);body(p);hair(p);clothes(p);things(p);joints=list(p.joints);parts=[];wts=[];tags=[]
 for nme,B in p.layers.items():
  if not B.parts:continue
  bpy.ops.object.select_all(action='DESELECT');o=B.mesh(VOXEL.get(nme,.0105 if nme in('skin','hair') else .0115)*(.86 if p.kid else 1),{'skin':5,'hair':3,'brow':2,'metal':2,'small':2}.get(nme,5))
  n=len(o.data.polygons)*2;d=o.modifiers.new('d','DECIMATE');d.ratio=min(1,BUDGET.get(nme,800)/max(1,n));bpy.ops.object.modifier_apply(modifier='d');bpy.ops.object.shade_smooth()
  co=np.array([v.co[:] for v in o.data.vertices]);wts.append(weights(B,co,joints));o.data.materials.clear();o.data.materials.append(bpy.data.materials.new(nme));parts.append(o);tags.append(nme)
 bpy.ops.object.select_all(action='DESELECT')
 for o in parts:o.select_set(True)
 bpy.context.view_layer.objects.active=parts[0];bpy.ops.object.join();o=bpy.context.view_layer.objects.active;W=np.concatenate(wts);names=[m.name for m in o.data.materials];bake(o,k,p,names)
 ix=np.zeros(len(o.data.polygons),int);o.data.polygons.foreach_set('material_index',ix);o.data.materials.clear();o.data.materials.append(bpy.data.materials.new('body'));o.name='body'
 bind=skeleton(p,joints);bind(o,W);eyeballs(p,joints,bind)
 bpy.ops.object.select_all(action='SELECT');bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,k['id']+'.glb'),export_format='GLB',use_selection=True,export_animations=False,export_yup=True,export_apply=False,export_image_format='NONE',export_skins=True,export_def_bones=False)
 print('PERSON',k['id'],len(o.data.polygons),'triangles')
if __name__=='__main__':
 args=sys.argv[sys.argv.index('--')+1:];part,parts=int(args[0]),int(args[1]);only=args[2].split(',') if len(args)>2 else None
 os.makedirs(OUT,exist_ok=True);all_=json.load(open(os.path.join(ROOT,'content/people.json')));jobs=[q for q in all_ if not only or q['id'] in only]
 for q in jobs[part::parts]:build(q)
