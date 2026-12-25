"""Shoes, hats, glasses, jewellery, bags and wings. Head things are measured in heads, like the hair."""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from tailor import *
from figure import skull,foot,hand,earat
import shapes as SH
B={};GLASS=THIRD
def bit(*names):
 def w(f):
  for n in names:B[n]=f
  return f
 return w
onhead=only('head');Hd=lambda f:lambda P:f((P-HC)/H)*H
def put(p,f,slot=CLOTH,tris=700,res=.0075,ao=1.,kind=none,w=None,bounds=None):
 d=V(0,0,DROP[0]);return p.add(Hd((lambda P:f(P+d)) if DROP[0] else f),slot,tris,res,kind,w or onhead,ao,bounds)
two=lambda f:lambda P:np.minimum(f(P,'R'),f(P,'L'))
# Things for the eyes were measured on a head whose eyes sat higher: they are all let down together.
DROP=[0.]
sk=lambda P:skull(P-V(0,0,DROP[0]),{},{})
def spin(P,c,R):return (P-np.asarray(c,float))@R
def star(P,r,n=5,k=.45,thick=.004,e=.002):
 """A flat star in the x-z plane."""
 a=np.arctan2(P[:,0],P[:,2]);s=pi/n;b=np.abs((a+s)%(2*s)-s);l=np.hypot(P[:,0],P[:,2]);p1=V(r*k*cos(s),r*k*sin(s));d=p1-V(r,0);m=V(d[1],-d[0])/np.hypot(*d);m=m*np.sign(m@V(r,0));return smax((l*np.cos(b)-r)*m[0]+l*np.sin(b)*m[1],np.abs(P[:,1])-thick,e)
def heart(P,r,thick=.004,e=.003):
 x=np.abs(P[:,0])/r;z=P[:,2]/r+.10;f=np.sqrt(x*x+(1.15*z-.72*np.sqrt(x+1e-6))**2)-.88;return smax(f*r*.72,np.abs(P[:,1])-thick,e)
def disc(P,r,thick=.004,e=.002,sx=1.,sz=1.):return smax((np.hypot(P[:,0]/sx,P[:,2]/sz)-r)*min(sx,sz),np.abs(P[:,1])-thick,e)
def paw(P,r,thick=.004):return smax(np.minimum.reduce([np.hypot(P[:,0],(P[:,2]+r*.30)*1.15)-r*.52]+[np.hypot(P[:,0]-r*x,(P[:,2]-r*z)*.85)-r*.24 for x,z in((-.68,.18),(-.26,.62),(.26,.62),(.68,.18))]),np.abs(P[:,1])-thick,.002)
def bone_(P,r,thick=.005):return smax(np.minimum.reduce([np.hypot(np.maximum(np.abs(P[:,0])-r*.6,0),P[:,2])-r*.22]+[np.hypot(P[:,0]-r*x,P[:,2]-r*z)-r*.27 for x in(-.70,.70) for z in(-.20,.20)]),np.abs(P[:,1])-thick,.002)
def flower(P,r,n=5,thick=.006):a=np.arctan2(P[:,0],P[:,2]);return smax((np.hypot(P[:,0],P[:,2])-r*(.72+.28*np.abs(np.cos(a*n/2))))*.8,np.abs(P[:,1])-thick,.004)
def moon(P,r,thick=.004):return smax(smax(np.hypot(P[:,0],P[:,2])-r,-(np.hypot(P[:,0]-r*.45,P[:,2]-r*.20)-r*.80),.001),np.abs(P[:,1])-thick,.002)
def bolt(P,r,thick=.004):
 Q=P[:,[0,2]]/r;pts=np.array([(.15,1),(-.55,-.10),(-.05,-.10),(-.20,-1),(.55,.18),(.05,.18)]);d=np.full(len(P),9.);s=np.ones(len(P))
 for i in range(6):a,b=pts[i],pts[(i+1)%6];e=b-a;w=Q-a;t=np.clip(w@e/(e@e),0,1);d=np.minimum(d,np.hypot(*(w-t[:,None]*e).T));c=(Q[:,1]>=a[1])!=(Q[:,1]>=b[1]);s=np.where(c&(Q[:,0]<(b[0]-a[0])*(Q[:,1]-a[1])/((b[1]-a[1]) or 1e-9)+a[0]),-s,s)
 return smax(s*d*r,np.abs(P[:,1])-thick,.001)
def butterfly(P,r,thick=.004):x=np.abs(P[:,0])/r;z=P[:,2]/r;return smax(np.minimum(np.hypot((x-.55)*.9+z*0,(z-.38))-.50,np.hypot(x-.42,z+.42)-.36)*r*.9,np.abs(P[:,1])-thick,.002)
def catface(P,r,thick=.005):x=np.abs(P[:,0]);z=P[:,2];return smax(np.minimum(np.hypot(P[:,0]*.92,z)-r*.72,smax((x-r*.42)*.8+(z-r*.95)*.6,smax(r*.10-x,-z,.001),.002)),np.abs(P[:,1])-thick,.002)
CHARM=dict(star=star,heart=heart,paw=paw,bone=bone_,flower=flower,moon=moon,bolt=bolt,butterfly=butterfly,cat=catface,disc=disc)
# ------------------------------------------------------------------ shoes
def last(P,n,o=.012,toe=0.,long_=0.,wide=1.):
 """The foot in its shoe, down to the sole."""
 x=LEG[n][2][0];q=LEG[n][3];return both(ell(P,V(x,.024,.045),V((.034+o)*wide,.040+o,.042+o)),rod(P,V(x,.005,.050),V(x+q*.004,-.078-long_*.5,.034),.033+o,.027+o+toe*.3,(1.12*wide,1,1)),ell(P,V(x+q*.004,-.096-long_,.032),V((.040+o)*wide,.036+o,.024+o+toe)),k=.028)
def shoe(p,o=.013,top=.082,toe=0.,sole=.018,soleslot=TRIM,wide=1.,low=None,soleo=.006,long_=0.,tris=1300,slot=CLOTH,heel=0.):
 """top: the edge round the ankle. The opening is cut out, the sole is a slice of a slightly larger foot."""
 cut=low or (lambda P,n:P[:,2]-top-.018*step(.02,.055,P[:,1])+.030*step(.01,-.045,P[:,1]))
 def f(P,n):return smax(smax(last(P,n,o,toe,long_,wide),cut(P,n),.005),sole*.8-P[:,2],.003)
 def b(P,n):x=LEG[n][2][0];d=last(P*V(1,1,0)+V(0,0,.036),n,o+soleo,toe,long_,wide);up=heel*step(-.010,.020,P[:,1]);return smax(smax(d,P[:,2]-sole-up*.0-.006*step(-.06,-.12,P[:,1]),.004),-P[:,2]+.001,.003)
 p.add(two(f),slot,tris,.0080,kind=lowkind);p.add(two(b),soleslot,560,.0080,kind=none);return p
def shaft(p,to,r,slot=CLOTH,tris=1300,band=0,bandslot=TRIM,lowz=.055,crease=0.,k=lowkind):
 """The leg of a boot, up to the height it reaches."""
 z=legz(to)
 def S(P):
  d=np.minimum(*[both(rod(P,V(LEG[n][2][0],.008,.050),V(LEG[n][2][0],.006,.13),r[0],r[0]),rod(P,V(LEG[n][2][0],.006,.13),LEG[n][1]+V(0,.006,0),r[0],r[1]),ell(P,LEG[n][1]+V(0,.018,-.075),V(r[1]*.86,r[1]*.92,.10)),k=.02) for n in 'RL']);return d+crease*np.sin(P[:,2]*95+P[:,1]*20)
 p.add(lambda P:smax(smax(S(P),P[:,2]-z,.005),lowz-P[:,2],.004),slot,tris,.0092,kind=k)
 if band:p.add(lambda P:smax(np.abs(P[:,2]-z+band*.55)-band,smax(S(P)-.0045,-S(P)-.014,.002),.004),bandslot,480,.0088,kind=none)
 return S
def laces(p,n=4,z0=.055,z1=.088,y0=-.068,y1=-.022,slot=TRIM,o=.013):
 def f(P,m):
  x=LEG[m][2][0];d=np.full(len(P),9.)
  for i in range(n):t=i/(n-1);d=np.minimum(d,rod(P,V(x-.016,y0+(y1-y0)*t,z0+(z1-z0)*t),V(x+.016,y0+(y1-y0)*t,z0+(z1-z0)*t),.0042,.0042))
  return d
 return p.add(two(f),slot,300,.0050,kind=none,ao=.5)
def bow(P,c,r):q=(P-c)/r;return np.minimum(np.minimum(ell(q,(.9,0,.15),(.85,.36,.52)),ell(q,(-.9,0,.15),(.85,.36,.52))),ell(q,(0,-.12,0),(.32,.34,.34)))*r
each=lambda f:two(lambda P,n:f(P,LEG[n][2][0],LEG[n][3]))
@bit('sneaker','runner','platform','lightup','skate','football')
def _(k):
 p=Piece();z=dict(sneaker=.020,runner=.026,platform=.040,lightup=.028,skate=.018,football=.014)[k];shoe(p,.014,.090,.004 if k!='skate' else .008,z,TRIM,wide=1.06 if k=='skate' else 1.);laces(p,4,.064+z*.3,.096,slot=TRIM)
 if k in('sneaker','skate','platform'):p.add(two(lambda P,n:smax(smax(last(P,n,.0165,.004),P[:,1]+.088,.003),smax(P[:,2]-.044-z*.4,z-P[:,2],.002),.003)),TRIM,320,.0068,kind=none)
 if k in('runner','lightup'):p.add(each(lambda P,x,q:smax(smax(np.abs(np.abs(P[:,0]-x)-.046)-.010,np.abs((P[:,2]-.054)-(P[:,1]+.02)*.55)-.0050,.002),np.abs(P[:,1]+.022)-.034,.003)),TRIM,260,.0060,kind=none);p.add(two(lambda P,n:smax(last(P*V(1,1,0)+V(0,0,.036),n,.0215,.004),np.abs(P[:,2]-.013)-.004,.002)),THIRD,420,.0075,kind=none)
 if k=='football':p.add(each(lambda P,x,q:np.minimum.reduce([rod(P,V(x+a,b,.012),V(x+a,b,-.002),.008,.006) for a in(-.022,.022) for b in(-.09,-.04,.03)])),TRIM,300,.0055,kind=none)
 return p
@bit('slipon','loafer','ballet','maryjane','clog','slipper')
def _(k):
 p=Piece();f=lambda P,n:P[:,2]-.066-.016*step(.02,.055,P[:,1])+(.030 if k in('ballet','maryjane') else .012)*step(.030,-.030,P[:,1])*step(-.075,-.045,P[:,1])
 if k=='clog':f=lambda P,n:P[:,2]-.078*step(.02,-.02,P[:,1])-.022
 if k=='slipper':f=lambda P,n:np.where(P[:,1]>-.030,P[:,2]-.022,P[:,2]-.095)
 shoe(p,dict(ballet=.008,maryjane=.009,clog=.017,slipper=.018).get(k,.012),.07,dict(clog=.012,slipper=.010).get(k,0),dict(ballet=.010,clog=.026,slipper=.016,loafer=.016).get(k,.018),TRIM,1.0 if k!='clog' else 1.10,f)
 if k=='ballet':p.add(each(lambda P,x,q:bow(P,V(x+q*.004,-.082,.060),.013)),TRIM,300,.0050,kind=none)
 if k=='maryjane':p.add(two(lambda P,n:smax(np.abs(last(P,n,.011))-.0045,np.abs(P[:,1]+.012)-.009,.003)-0*P[:,0]),CLOTH,420,.0068,kind=none);p.add(each(lambda P,x,q:ell(P,V(x+q*.040,-.012,.058),V(.006,.007,.007))),METAL,80,.0045,kind=none)
 if k=='loafer':p.add(two(lambda P,n:smax(last(P,n,.0150),smax(np.abs(P[:,1]+.040)-.011,.045-P[:,2],.002),.003)),CLOTH,300,.0065,kind=none);p.add(each(lambda P,x,q:rod(P,V(x-.014,-.041,.081),V(x+.014,-.041,.081),.0045,.0045)),METAL,80,.0045,kind=none)
 if k=='slipper':p.add(two(lambda P,n:smax(np.abs(last(P,n,.021,.010))-.008,np.abs(P[:,1]+.034)-.012,.006)),TRIM,520,.0070,kind=none)
 if k=='clog':p.add(two(lambda P,n:np.minimum.reduce([ell(P,V(LEG[n][2][0]+a,-.100+b,.071-abs(a)*.4),V(.0052,.0052,.006)) for a in(-.018,0,.018) for b in(0,.020)])),INSIDE,220,.0042,kind=none)
 return p
@bit('bunnyslipper','pawslipper')
def _(k):
 p=shoe(Piece(),.024,.07,.016,.014,TRIM,1.05,lambda P,n:np.where(P[:,1]>-.020,P[:,2]-.040,P[:,2]-.12))
 if k=='bunnyslipper':
  p.add(each(lambda P,x,q:np.minimum(rod(P,V(x-.018,-.070,.080),V(x-.026,-.050,.150),.012,.015,(1,.6,1)),rod(P,V(x+.018,-.070,.080),V(x+.026,-.050,.150),.012,.015,(1,.6,1)))),CLOTH,420,.0065,kind=none);p.add(each(lambda P,x,q:np.minimum(rod(P,V(x-.018,-.078,.088),V(x-.026,-.059,.146),.006,.008,(1,.6,1)),rod(P,V(x+.018,-.078,.088),V(x+.026,-.059,.146),.006,.008,(1,.6,1)))),TRIM,200,.0052,kind=none);p.add(each(lambda P,x,q:ell(P,V(x,-.158,.052),V(.008,.006,.006))),TRIM,60,.0042,kind=none);p.add(each(lambda P,x,q:np.minimum(ell(P,V(x-.020,-.146,.066),V(.0055,.005,.007)),ell(P,V(x+.020,-.146,.066),V(.0055,.005,.007)))),THIRD,100,.0040,kind=none)
 else:p.add(each(lambda P,x,q:np.minimum.reduce([ell(P,V(x+a,-.150+abs(a)*.35,.030),V(.0155,.018,.017)) for a in(-.036,-.012,.012,.036)])),TRIM,520,.0062,kind=none)
 return p
@bit('hightop','ankleboot','hiking','combat','furboot','snowboot','rubber','cowboy','kneeboot','rollers')
def _(k):
 p=Piece();to=SH.S[k]['leg'][0];sole=dict(hightop=.018,ankleboot=.016,hiking=.028,combat=.028,furboot=.018,snowboot=.030,rubber=.020,cowboy=.016,kneeboot=.016,rollers=.012)[k];o=dict(furboot=.022,snowboot=.026,rubber=.016,hiking=.018,combat=.016).get(k,.013);shoe(p,o,.12,.004 if k!='cowboy' else -.004,sole,TRIM,1.0,lambda P,n:P[:,2]-.085,long_=.014 if k=='cowboy' else 0)
 r=dict(hightop=(.050,.054),ankleboot=(.052,.056),hiking=(.058,.064),combat=(.055,.064),furboot=(.068,.074),snowboot=(.070,.078),rubber=(.060,.074),cowboy=(.058,.076),kneeboot=(.056,.070),rollers=(.054,.060))[k];S=shaft(p,to,r,CLOTH,1300,dict(furboot=.016,snowboot=.018,rubber=.008,hiking=.010).get(k,0),crease=.0012 if k in('furboot','combat') else 0)
 if k in('hightop','hiking','combat','rollers'):laces(p,5 if k!='combat' else 7,.066,.118 if k!='combat' else .190,-.076,-.052 if k!='combat' else -.060)
 if k=='hightop':p.add(two(lambda P,n:smax(smax(last(P,n,.0165,.004),P[:,1]+.088,.003),smax(P[:,2]-.050,.018-P[:,2],.002),.003)),TRIM,320,.0068,kind=none);p.add(each(lambda P,x,q:star(spin(P,V(x+q*.053,.006,.100),turn(0,0,pi/2)),.016,thick=.004)),TRIM,160,.0046,kind=none)
 if k in('cowboy','kneeboot','ankleboot'):p.add(two(lambda P,n:smax(last(P*V(1,1,0)+V(0,0,.036),n,.012),smax(smax(P[:,2]-.030,.001-P[:,2],.002),.012-P[:,1],.003),.003)),TRIM,260,.0075,kind=none)
 if k=='cowboy':p.add(lambda P:smax(np.abs(P[:,2]-legz(to)+.030-.022*np.cos(np.arctan2(np.abs(P[:,0])-.084,-P[:,1])*2))-.0045,smax(S(P)-.0040,-S(P)-.006,.002),.002),THIRD,520,.0065,kind=none)
 if k=='rollers':p.add(each(lambda P,x,q:np.minimum.reduce([rod(P,V(x-.026,y,.008),V(x-.012,y,.008),.019,.019) for y in(-.085,.020)]+[rod(P,V(x+.012,y,.008),V(x+.026,y,.008),.019,.019) for y in(-.085,.020)])),THIRD,700,.0065,kind=none)
 return p
@bit('sandal','flipflop','barefoot')
def _(k):
 p=Piece()
 if k=='barefoot':return p.add(each(lambda P,x,q:torus(P,(x,.008,.088),.036,.0035,2)),METAL,300,.0048,kind=none).add(each(lambda P,x,q:ell(P,V(x+q*.036,-.006,.080),V(.006,.006,.008))),TRIM,80,.0045,kind=none)
 sole=lambda P,n:smax(smax(np.minimum(last(P*V(1,1,0)+V(0,0,.036),n,.010),9),P[:,2]-.012,.004),-P[:,2]+.0005,.003);p.add(two(sole),TRIM,520,.0075,kind=none);strap=lambda y,w,o=.0055:two(lambda P,n:smax(np.abs(np.minimum(foot(P,n),last(P,n,.0))-o*.4)-.0055,smax(np.abs(P[:,1]-y-(P[:,2]-.03)*.15)-w,.006-P[:,2],.002),.003))
 if k=='sandal':p.add(strap(-.080,.014),CLOTH,520,.0066,kind=none);p.add(strap(-.020,.012),CLOTH,520,.0066,kind=none);p.add(each(lambda P,x,q:torus(P,(x,.012,.070),.041,.0055,2)),CLOTH,360,.0060,kind=none)
 else:p.add(two(lambda P,n:(lambda x,q:smax(np.abs(np.minimum(foot(P,n),9)-.002)-.0062,smax(np.abs(np.abs(P[:,0]-x+q*.006*step(-.03,-.095,P[:,1]))-.036*step(-.100,-.045,P[:,1]))-.0085,smax(np.abs(P[:,1]+.064)-.036,.010-P[:,2],.002),.003),.003))(LEG[n][2][0],LEG[n][3])),CLOTH,560,.0055,kind=none)
 return p
# ------------------------------------------------------------------ hats, in heads
def crown_(P,o=.020,low=.10,tall=0.,back=.0,tilt=0.):
 """The top of the head, a little larger. low: how far down it goes in front; back: lower behind."""
 z=P[:,2]-back*step(-.1,.2,P[:,1])*-1;d=sk(P*V(1,1,1/(1+tall))+V(0,0,.0))-o;return smax(d,low-z,.008)
def brim(P,z,r0,r1,thick=.007,droop=0.,curl=0.,sy=1.10,front=1.,cy=.012):
 R=np.hypot(P[:,0],(P[:,1]-cy)/sy);h=z-droop*(1-.85*step(.04,-.20,P[:,1]))*np.clip((R-r0)/(r1-r0),0,1.3)**1.6+curl*np.abs(P[:,0])**2*9;return smax(smax(np.abs(P[:,2]-h)-thick,R-r1*np.where(P[:,1]<0,front,1),.006),-(R-r0+.03),.004)
def hatband(P,o,z,h):return smax(np.abs(P[:,2]-z)-h,smax(sk(P)-o,-(sk(P)-o)-.016,.002),.003)
@bit('cap','capback','trucker')
def _(k):
 p=Piece();q=-1 if k=='capback' else 1;f=lambda P:crown_(P,.022,.088,back=.02);cut=lambda P:P[:,1]+.055
 if k=='trucker':put(p,lambda P:smax(f(P),cut(P),.003),INSIDE,900);put(p,lambda P:smax(f(P),-cut(P),.003),CLOTH,900)
 else:put(p,f,CLOTH,1500)
 put(p,lambda P:(lambda Q:smax(smax(np.abs(Q[:,2]-.090+.30*np.maximum(0,-Q[:,1]-.205)*.55+1.1*Q[:,0]**2)-.0075,np.hypot(Q[:,0]*.92,Q[:,1]+.170)-.150,.006),np.abs(Q[:,0])*0-(-Q[:,1]-.10),.006))(P*V(1,q,1)),TRIM,620,.0082);put(p,lambda P:ell(P,(0,.018,.243),(.016,.016,.010)),TRIM,120,.0055);return p
@bit('beanie','bobble','slouch','catbeanie','paws_beanie')
def _(k):
 p=Piece();f=lambda P:crown_(P,.026+.003*np.cos(np.arctan2(P[:,0],P[:,1])*26),.085,.10,.05)
 if k=='slouch':f=lambda P:smin(crown_(P,.026,.085,.08,.05),ell(P,(0,.130,.205),(.120,.110,.075)),.05)
 put(p,f,CLOTH,1900);put(p,lambda P:smax(np.abs(P[:,2]-.108-.05*step(-.1,.2,P[:,1])*-1)-.030,smax(sk(P)-.036-.0022*np.cos(np.arctan2(P[:,0],P[:,1])*52),-(sk(P)-.012),.003),.010),TRIM,1300,.0078)
 if k=='bobble':put(p,lambda P:ell(P,(0,.020,.300),(.052,.052,.050))+.010*(noise(P,60,3)-.5),TRIM,700,.0085)
 if k=='paws_beanie':put(p,lambda P:np.minimum(*[ell(P,(q*.125,.0,.250),(.052,.026,.052)) for q in(-1,1)]),CLOTH,500,.0078);put(p,lambda P:np.minimum(*[ell(P,(q*.127,-.018,.250),(.030,.014,.030)) for q in(-1,1)]),TRIM,260,.0065)
 if k=='catbeanie':[put(p,lambda P,q=q:smax(rod(P,(q*.105,.010,.205),(q*.135,.010,.300),.048,.008,(1,.55,1)),-9+0*P[:,0],.001),CLOTH,300,.008) for q in(-1,1)];[put(p,lambda P,q=q:rod(P,(q*.108,-.016,.222),(q*.131,-.006,.282),.026,.004,(1,.5,1)),TRIM,160,.0065) for q in(-1,1)]
 return p
@bit('bucket','fisher')
def _(k):
 """A flat soft crown that widens downwards, and a brim that falls out from it, a little up in front. Seams run round it."""
 p=Piece();top=.345 if k=='bucket' else .325;z0=.108;R=lambda P:np.hypot(P[:,0],(P[:,1]-.014)/1.12);lift=lambda P:.034*step(.05,-.26,P[:,1])-.010*step(.10,.30,P[:,1])
 def crown(P):
  z=P[:,2]-lift(P)*.4;r=np.interp(z,[.08,.13,.20,.27,.31,.36],[.232,.226,.216,.205,.196,.180]);d=smax(R(P)-r,z-top+.10*np.clip(R(P)/.2,0,1)**4*.22,.030);return smax(d,z0-z,.006)
 def rim(P):
  z=P[:,2]-lift(P);q=np.clip((R(P)-.222)/.095,0,1.2);h=z0+.014-.082*q;return smax(smax(np.abs(z-h)-.0100,R(P)-.312,.010),.206-R(P),.004)
 put(p,crown,CLOTH,1700);put(p,rim,CLOTH,1700,.0080)
 seam=lambda P,r,z,l:np.hypot(R(P)-r,P[:,2]-lift(P)*l-z)-.0048
 put(p,lambda P:np.minimum.reduce([seam(P,.2175,.196,.4),seam(P,.2265,.140,.4)]),TRIM if k=='fisher' else CLOTH,1100,.0050)
 return p
@bit('sunhat','fedora','cowboyhat','panama','boater','bowler','tophat2','detective','safari')
def _(k):
 p=Piece();S=dict(bucket=(.185,.30,.055,0,.02),sunhat=(.185,.42,.075,0,.00),fedora=(.185,.300,-.004,.055,.06),cowboyhat=(.185,.335,.0,.150,.09),panama=(.185,.320,.012,.05,.05),boater=(.185,.300,0,0,.03),bowler=(.185,.272,-.006,.09,.05),tophat2=(.185,.280,-.004,.075,.20),fisher=(.185,.29,.07,0,.02),detective=(.185,.25,.03,0,.03),safari=(.185,.33,.03,0,.04))[k];r0,r1,droop,curl,tall=S;z=.128
 def top(P):
  if k in('boater','tophat2'):h=.225 if k=='boater' else .405;d=smax(np.hypot(P[:,0],(P[:,1]-.012)/1.10)-.196-(.018*step(.25,.42,P[:,2]) if k=='tophat2' else 0),np.abs(P[:,2]-(z+h)/2)-(h-z)/2,.014)
  else:d=smax(ell(P,(0,.012,.10),V(.203,.224,.178+tall)),z-P[:,2],.01)
  if k in('fedora','cowboyhat','panama'):d=smax(d,-rod(P,(0,-.16,.335+tall*.2),(0,.20,.315+tall*.2),.040,.052),.045);d=smax(d,-np.minimum(*[ell(P,(q*.115,-.165,.265),(.050,.075,.075)) for q in(-1,1)]),.035)
  return d
 put(p,top,CLOTH,1800,.0085);put(p,lambda P:brim(P,z,r0,r1,.0105 if droop>.03 else .0085,droop,curl),CLOTH,1500,.0088)
 if k not in('bucket','fisher'):put(p,lambda P:smax(np.abs(P[:,2]-z-.026)-.020,smax(np.abs(np.hypot(P[:,0],(P[:,1]-.012)/1.10)-.201)-.0085,-9+0*P[:,0],.002),.004),TRIM,560,.0085)
 if k=='fisher':put(p,lambda P:np.minimum.reduce([rod(P,(x,-.232,.150+a),(x+.02,-.236,.170+a),.007,.003) for x,a in((-.08,0),(.02,.01),(.10,0))]),TRIM,200,.0052)
 if k=='detective':put(p,lambda P:np.minimum(rod(P,(-.19,.01,.13),(-.02,.01,.292),.020,.018,(1,1.8,1)),rod(P,(.19,.01,.13),(.02,.01,.292),.020,.018,(1,1.8,1))),TRIM,500,.0080)
 return p
@bit('headscarf','turban','durag')
def _(k):
 p=Piece()
 if k=='headscarf':
  # The face stays free; the cloth goes round under the chin and lies on the shoulders.
  def f(P):face=np.hypot(P[:,0]/.150,(P[:,2]+.030)/.185)-1;d=smin(sk(P)-.026,ell(P,(0,.030,-.235),V(.150,.130,.120)),.09);d=smin(d,ell(P,(0,-.010,-.330),V(.225,.165,.085)),.05);d=smax(d,-(P[:,2]+.385+.10*np.abs(P[:,0])),.008);return smax(d,-smax(face*.145,P[:,1]+.045,.02),.010)+.004*np.sin(P[:,2]*60+P[:,0]*24)*step(-.12,-.22,P[:,2])
  def w(P):W=np.zeros((len(P),len(JOINTS)));t=step(-.17,-.30,(P[:,2]-HC[2])/H)*.8;W[:,JOINTS.index('head')]=1-t;W[:,JOINTS.index('chest')]=t;return W
  put(p,f,CLOTH,2900,.0088,w=w);return p
 if k=='turban':
  put(p,lambda P:crown_(P,.030,.095,.06,.06),CLOTH,900)
  for i in range(6):R=turn(.10+.13*i,(-1)**i*(.10+.055*i),0);put(p,lambda P,R=R,i=i:torus(spin(P,(0,.012,.115+.019*i),R)*V(1,.92,1),(0,0,0),.202-.013*i,.034),CLOTH,900,.0085)
  put(p,lambda P:ell(P,(0,-.232,.190),(.020,.012,.024)),METAL,120,.0055);return p
 put(p,lambda P:crown_(P,.014,.110,.0,.09),CLOTH,1500);put(p,lambda P:hatband(P,.022,.122,.018),TRIM,700,.0075);put(p,lambda P:np.minimum(rod(P,(-.02,.215,.02),(-.05,.250,-.26),.020,.030,(1,.4,1)),rod(P,(.02,.215,.02),(.04,.245,-.22),.018,.028,(1,.4,1))),TRIM,420,.0078);return p
@bit('headband','sweatband','bandana','bowband','knotband','pearlband')
def _(k):
 p=Piece();R=turn(-.42,0,0);r=dict(headband=.011,sweatband=.0,bandana=0,bowband=.012,knotband=.026,pearlband=.009)[k]
 if k in('sweatband','bandana'):put(p,lambda P:hatband(P,.026,.122+.0,.026 if k=='sweatband' else .034),CLOTH,900,.0078)
 else:
  arc=lambda P:smax(np.abs(np.hypot(P[:,0],P[:,2]*1.0-.012+.0)-.0)*0+np.hypot(sk(P)-.018,(P[:,1]+.040-(P[:,2]-.10)*.20))-r-.004,.02-P[:,2],.01);put(p,arc,CLOTH,1200,.0075)
 if k=='bandana':put(p,lambda P:np.minimum(rod(P,(.01,.232,.07),(-.05,.262,-.06),.018,.030,(1,.4,1)),np.minimum(rod(P,(.0,.232,.07),(.05,.258,-.04),.018,.028,(1,.4,1)),ell(P,(0,.236,.085),(.024,.018,.022)))),CLOTH,420,.0070)
 if k=='bowband':put(p,lambda P:bow(spin(P,(.075,-.035,.238),turn(0,.45,0)),V(0,0,0),.058),TRIM,700,.0072)
 if k=='knotband':put(p,lambda P:np.minimum(rod(P,(-.040,-.052,.226),(.040,-.036,.246),.024,.026),rod(P,(-.036,-.030,.250),(.040,-.058,.226),.024,.024)),CLOTH,420,.0072)
 if k=='pearlband':a=np.linspace(-1.25,1.25,13);put(p,lambda P:np.minimum.reduce([ell(P,(sin(t)*.206,-.045+.02*cos(t),.022+cos(t)*.214),(.0165,)*3) for t in a]),INSIDE,1100,.0065)
 return p
@bit('catears','bunnyears2','bearears','foxears','devilhorns','unicorn','antennae','halo','mouseears','sheephorns')
def _(k):
 p=Piece();arc=lambda P:smax(np.hypot(sk(P)-.014,P[:,1]+.020)-.0095,.03-P[:,2],.01)
 if k!='unicorn':put(p,arc,TRIM if k not in('halo',) else METAL,900,.0072)
 s=lambda f,slot=CLOTH,t=420,r=.0072:[put(p,lambda P,q=q:f(P*V(q,1,1)),slot,t,r) for q in(-1,1)]
 if k in('catears','foxears'):h=.095 if k=='catears' else .125;s(lambda P:rod(P,(.112,-.018,.205),(.150,-.018,.205+h),.050,.009,(1,.42,1)));s(lambda P:rod(P,(.114,-.036,.218),(.146,-.026,.196+h),.030,.005,(1,.4,1)),TRIM if k=='catears' else INSIDE,200,.0062)
 if k=='bunnyears2':s(lambda P:rod(P,(.070,-.010,.240),(.105,.0,.440),.030,.036,(1,.5,1)));s(lambda P:rod(P,(.071,-.024,.262),(.103,-.013,.430),.015,.020,(1,.5,1)),TRIM,240,.0062)
 if k in('bearears','mouseears'):r=.056 if k=='bearears' else .088;s(lambda P:ell(P,(.140+(r-.056)*.5,-.018,.235+(r-.056)*.9),(r,.024,r)));s(lambda P:ell(P,(.140+(r-.056)*.5,-.034,.233+(r-.056)*.9),(r*.6,.014,r*.6)),TRIM,200,.0062)
 if k=='devilhorns':s(lambda P:path(P,[V(.090,-.03,.215),V(.135,-.035,.262),V(.140,-.035,.325)],[.030,.021,.004],k=.01),CLOTH,360,.0065)
 if k=='sheephorns':s(lambda P:path(P,[V(.150+.075*np.sin(a*.9)*1.,.03+.055*sin(a),.165+.070*cos(a)) for a in np.linspace(0,5.2,14)],np.linspace(.036,.009,14),k=.006)+.0018*np.sin(P[:,2]*200),CLOTH,900,.0068)
 if k=='unicorn':C=[V(0,-.165-.055*t,.150+.17*t) for t in np.linspace(0,1,10)];put(p,lambda P:path(P,C,np.linspace(.026,.003,10))+.0032*np.sin((P[:,2]-P[:,1]*.3)*170+np.arctan2(P[:,0],P[:,1]+.2)),METAL,700,.0055);put(p,lambda P:hatband(P,.016,.150,.009),TRIM,500,.0068)
 if k=='antennae':s(lambda P:path(P,[V(.075,-.02,.235),V(.095,-.03,.32),V(.13,-.04,.375)],[.0065]*3),TRIM,160,.0052);s(lambda P:ell(P,(.133,-.042,.388),(.027,)*3),CLOTH,240,.0062)
 if k=='halo':put(p,lambda P:torus(spin(P,(0,.02,.355),turn(.12,0,0)),(0,0,0),.125,.0125),METAL,700,.0068);put(p,lambda P:rod(P,(0,.19,.10),(0,.150,.345),.0045,.0045),INSIDE,80,.005)
 return p
@bit('flowercrown2','laurel2','tiara','crown2','princesscrown','leafcrown','starcrown','berrywreath')
def _(k):
 p=Piece();a=np.linspace(-pi,pi,17)[:-1];at=lambda t,o=.022,z=.128:CORE_(t,z)+unit(CORE_(t,z)*V(1,1,0))*o
 if k in('flowercrown2','berrywreath','leafcrown','laurel2'):
  put(p,lambda P:hatband(P,.020,.128,.0085),TRIM if k!='laurel2' else METAL,700,.0070);leaf=lambda P,c,d,r=.030:(lambda x:ell(np.stack([(P-c)@d,(P-c)@x,(P-c)@np.cross(d,x)],1),(0,0,0),(r,.006,r*.42)))(unit(np.cross(d,V(0,0,1))+1e-6))
  put(p,lambda P:np.minimum.reduce([leaf(P,at(t+.18,.026,.130+(.012 if i%2 else -.012)),unit(V(cos(t+.2),sin(t+.2),.55 if i%2 else -.45)),.034) for i,t in enumerate(np.linspace(-pi,pi,23)[:-1])]),TRIM if k!='laurel2' else METAL,2100,.0068)
  if k=='flowercrown2':
   for j,(sl,ph) in enumerate(((CLOTH,0),(INSIDE,.40))):put(p,lambda P,ph=ph:np.minimum.reduce([flower(spin(P,at(t+ph,.034,.132),frame(t+ph)),.036-.006*(i%2),5,.009) for i,t in enumerate(a[::2])]),sl,1500,.0068)
   put(p,lambda P:np.minimum.reduce([ell(P,at(t,.043,.132),(.010,)*3) for t in np.concatenate([a[::2],a[::2]+.40])]),METAL,700,.0058)
  if k=='berrywreath':put(p,lambda P:np.minimum.reduce([ell(P,at(t+d,.036,.132+z),(.0135,)*3) for t in a for d,z in((0,.012),(.10,-.004))]),CLOTH,1500,.0062)
 elif k=='starcrown':put(p,lambda P:hatband(P,.018,.135,.007),METAL,600,.0068);put(p,lambda P:np.minimum.reduce([star(spin(P,at(t,.024,.170),frame(t)),.036 if i%2==0 else .024,thick=.006) for i,t in enumerate(np.linspace(-1.5,1.5,7))]),METAL,1100,.0058)
 else:
  hi=dict(tiara=.075,crown2=.095,princesscrown=.060)[k];n=dict(tiara=7,crown2=8,princesscrown=10)[k]
  def f(P):t=np.arctan2(P[:,0],-P[:,1]);sp=np.abs(((t*n/(2*pi)+.5)%1)-.5)*2;up=.150+hi*(1-sp)**1.4*(step(1.5,.2,np.abs(t)) if k=='tiara' else 1);R=np.hypot(P[:,0],(P[:,1]-.012)/1.10);return smax(smax(np.abs(R-.200-.10*np.maximum(0,P[:,2]-.14))-.0080,.118-P[:,2],.003),(P[:,2]-up)*.62,.003) if k!='tiara' else smax(smax(smax(np.abs(R-.200-.10*np.maximum(0,P[:,2]-.14))-.0080,.128-P[:,2],.003),(P[:,2]-up)*.62,.003),P[:,1]-.02,.004)
  put(p,f,METAL,2400,.0072);put(p,lambda P:np.minimum.reduce([ell(P,V(sin(t)*.215,-cos(t)*.234+.012,.148),(.0135,.0135,.016)) for t in np.arange(n)*2*pi/n if k!='tiara' or abs(((t+pi)%(2*pi))-pi)<1.4]),CLOTH,900,.0058);put(p,lambda P:np.minimum.reduce([ell(P,V(sin(t)*.222,-cos(t)*.240+.012,.158+hi),(.0105,)*3) for t in np.arange(n)*2*pi/n if k!='tiara' or abs(((t+pi)%(2*pi))-pi)<.95]),TRIM,700,.0055)
 return p
CORE_=lambda t,z:V(sin(t)*.187,-cos(t)*.205+.010,z)
def frame(t):n=V(sin(t),-cos(t),0);x=V(cos(t),sin(t),0);return np.stack([x,-n,V(0,0,1)],1)
@bit('headphones','earmuffs','helmet2','bikehelmet','hardhat','swimcap','chefhat','nursecap','gradcap','pirate','jester','sleepcap','aviatorcap','ushanka','spacehelmet','froghat','duckhat','strawberryhat','partycone','feather','hairbow','visor','veil')
def _(k):
 p=Piece();arc=lambda P,r=.010:smax(np.hypot(sk(P)-.022,P[:,1]-.005)-r,.0-P[:,2],.01);E=lambda P,q,r=.052,d=.030:ell(P,(q*.222,.012,-.010),(d,r,r*1.12))
 if k in('headphones','earmuffs'):put(p,lambda P:arc(P,.013),TRIM,900,.0075);put(p,lambda P:np.minimum(E(P,1),E(P,-1)) if k=='earmuffs' else np.minimum(*[smax(E(P,q,.056,.040),-.0+0*P[:,0]-1,.001) for q in(-1,1)]),CLOTH,900,.0075);k=='headphones' and put(p,lambda P:np.minimum(*[ell(P,(q*.255,.012,-.010),(.010,.034,.038)) for q in(-1,1)]),METAL,240,.0062);return p
 if k in('helmet2','bikehelmet','hardhat','spacehelmet'):
  if k=='spacehelmet':put(p,lambda P:smax(np.abs(ell(P,(0,.0,.0),(.300,.300,.290)))-.010,-smax(ell(P,(0,-.27,.0),(.215,.17,.175)),-9+0*P[:,0],.001),.012),CLOTH,2400,.0100);put(p,lambda P:torus(P*V(1,1,1),(0,.0,-.262),.165,.026),TRIM,700,.0090);put(p,lambda P:np.minimum(*[ell(P,(q*.300,.0,.02),(.026,.050,.050)) for q in(-1,1)]),TRIM,360,.0080);return p
  o=.034;f=lambda P:crown_(P,o,.090,.04,.02)
  if k=='bikehelmet':put(p,lambda P:smax(f(P),-np.minimum.reduce([ell(P,(x,y,.262-abs(x)*.55),(.020,.080,.030)) for x in(-.10,-.035,.035,.10) for y in(-.09,.12)]),.010),CLOTH,2300,.0078)
  else:put(p,f,CLOTH,1600)
  if k=='hardhat':put(p,lambda P:brim(P,.105,.185,.250,.0085,.012,0),CLOTH,1000,.0085);put(p,lambda P:smax(np.abs(np.abs(P[:,0])-.045)-.012,smax(f(P)-.010,.12-P[:,2],.002),.005),CLOTH,560,.0080)
  else:put(p,lambda P:smax(np.abs(P[:,2]-.112)-.012,smax(sk(P)-o-.005,-(sk(P)-o)-.014,.002),.003),TRIM,700,.0075)
  put(p,lambda P:np.minimum(*[path(P,[V(q*.198,-.02,.09),V(q*.186,-.045,-.07),V(q*.10,-.085,-.185),V(0,-.095,-.206)],[.0065]*4,k=.004) for q in(-1,1)]),TRIM,420,.0062);return p
 if k=='swimcap':return put(put(p,lambda P:crown_(P,.012,.105,0,.05),CLOTH,1500),lambda P:smax(np.abs(P[:,0])-.012,smax(crown_(P,.0145,.115),P[:,1]*0-1,.001),.002),TRIM,500,.007)
 if k=='chefhat':put(p,lambda P:hatband(P,.026,.155,.045),TRIM,800,.0078);return put(p,lambda P:np.minimum(ell(P,(0,.015,.262),(.222,.232,.125)),9)+.010*np.cos(np.arctan2(P[:,0],P[:,1]-.015)*11)*step(.34,.22,P[:,2]),CLOTH,2000,.0088)
 if k=='nursecap':put(p,lambda P:smax(np.abs(np.hypot(P[:,0]*.9,P[:,1]-.03)-.175-.15*(P[:,2]-.17))-.0085,smax(np.abs(P[:,2]-.178-.05*np.cos(P[:,0]*9)*(P[:,1]<0))-.042,P[:,1]-.03,.004),.005),CLOTH,1100,.0080);return put(p,lambda P:np.minimum(box(P,(0,-.163,.206),(.007,.012,.022),.002),box(P,(0,-.163,.206),(.022,.012,.007),.002)),TRIM,160,.0055)
 if k=='gradcap':put(p,lambda P:crown_(P,.018,.115,.0),CLOTH,1100);put(p,lambda P:box(spin(P,(0,.012,.250),turn(0,0,pi/4)),(0,0,0),(.205,.205,.0085),.004),CLOTH,300,.0085);return put(p,lambda P:np.minimum(rod(P,(0,.012,.262),(.200,-.05,.262),.0050,.0050),np.minimum(rod(P,(.200,-.05,.262),(.215,-.06,.120),.0050,.0050),rod(P,(.215,-.06,.120),(.217,-.061,.070),.011,.014))),TRIM,360,.0058)
 if k=='pirate':
  f=lambda P:smax(np.abs(ell(P,(0,.012,.13),(.300,.215,.200)))-.0100,smax(.105+.0*P[:,0]-P[:,2],(P[:,2]-.140-.20*np.exp(-(P[:,0]/.12)**2)-.20*np.abs(P[:,0])*.0),.004),.006);put(p,lambda P:crown_(P,.024,.105,.04),CLOTH,1100);put(p,f,CLOTH,1900,.0085);put(p,lambda P:ell(P,(0,-.224,.225),(.030,.012,.028)),INSIDE,200,.0060);return put(p,lambda P:np.minimum(rod(P,(-.040,-.226,.195),(.040,-.226,.175),.0060,.0060),rod(P,(.040,-.226,.195),(-.040,-.226,.175),.0060,.0060)),INSIDE,160,.0052)
 if k=='jester':
  put(p,lambda P:hatband(P,.024,.125,.016),METAL,700,.0075)
  for i,(x,y,sl) in enumerate(((-1,0,CLOTH),(1,0,TRIM),(0,.9,CLOTH))):C=[V(x*.05,.01+y*.05,.17),V(x*.17,.01+y*.16,.285),V(x*.29,.01+y*.27,.230),V(x*.315,.01+y*.30,.120)];put(p,lambda P,C=C:smin(path(P,C,[.105,.075,.042,.016],k=.03),9+0*P[:,0],.001),sl,900,.0088);put(p,lambda P,e=C[-1]:ell(P,e+V(0,0,-.022),(.022,)*3),METAL,140,.006)
  return p
 if k=='sleepcap':C=[V(0,.01,.15),V(.03,.05,.28),V(.15,.10,.295),V(.255,.09,.160),V(.270,.07,.02)];put(p,lambda P:smin(crown_(P,.022,.105,.05,.03),path(P,C,[.12,.10,.060,.030,.014],k=.03),.04),CLOTH,1900,.0088);put(p,lambda P:hatband(P,.034,.118,.020),TRIM,900,.0078);return put(p,lambda P:ell(P,(.272,.068,-.012),(.034,)*3)+.006*(noise(P,60)-.5),TRIM,360,.0070)
 if k in('aviatorcap','ushanka'):
  put(p,lambda P:crown_(P,.024,.095,.04 if k=='ushanka' else 0,.12),CLOTH,1600);put(p,lambda P:np.minimum(*[ell(P,(q*.206,.012,-.030),(.022,.070,.110)) for q in(-1,1)])+(.006*(noise(P,60,2)-.5) if k=='ushanka' else 0),TRIM if k=='ushanka' else CLOTH,900,.0080)
  if k=='ushanka':return put(p,lambda P:smax(np.abs(P[:,2]-.165)-.044,smax(sk(P)-.042,-(sk(P)-.02),.004),.012)+.007*(noise(P,60,5)-.5),TRIM,1500,.0085)
  put(p,lambda P:np.minimum(*[torus(spin(P,(q*.066,-.212,.168),turn(pi/2-.35,0,q*.30)),(0,0,0),.044,.0105) for q in(-1,1)]),METAL,700,.0062);put(p,lambda P:np.minimum(*[ell(spin(P,(q*.066,-.212,.168),turn(-.35,0,q*.30)),(0,0,0),(.042,.010,.042)) for q in(-1,1)]),GLASS,300,.0065);return put(p,lambda P:hatband(P,.030,.160,.012),TRIM,800,.0072)
 if k in('froghat','duckhat','strawberryhat'):
  put(p,lambda P:crown_(P,.030,.095,.06,.05),CLOTH,1600)
  if k=='froghat':put(p,lambda P:np.minimum(*[ell(P,(q*.095,-.060,.262),(.050,.046,.050)) for q in(-1,1)]),CLOTH,500,.0078);put(p,lambda P:np.minimum(*[ell(P,(q*.097,-.082,.270),(.034,.030,.034)) for q in(-1,1)]),INSIDE,300,.0065);put(p,lambda P:np.minimum(*[ell(P,(q*.098,-.106,.272),(.017,.010,.019)) for q in(-1,1)]),THIRD,160,.0052)
  if k=='duckhat':put(p,lambda P:ell(P,(0,-.255,.150),(.075,.060,.018)),TRIM,360,.0070);put(p,lambda P:np.minimum(*[ell(P,(q*.070,-.205,.195),(.014,.010,.018)) for q in(-1,1)]),THIRD,120,.0052);put(p,lambda P:np.minimum.reduce([rod(P,(0,.0,.26),(x,.02,.315),.012,.005) for x in(-.03,0,.03)]),CLOTH,240,.0062)
  if k=='strawberryhat':g=[(a,z) for a in np.linspace(-pi,pi,12)[:-1] for z in(.135,.190)];put(p,lambda P:np.minimum.reduce([ell(P,(lambda c:c*(1+0))(V(sin(a+z*9)*(.212 if z<.15 else .170),-cos(a+z*9)*(.232 if z<.15 else .186)+.012,z)),(.0068,.0068,.011)) for a,z in g]),INSIDE,1000,.0052);put(p,lambda P:np.minimum.reduce([rod(P,(0,.012,.268),(sin(a)*.10,.012-cos(a)*.10,.236),.022,.004,(1,1,.5)) for a in np.linspace(0,2*pi,7)[:-1]]),TRIM,700,.0070);put(p,lambda P:rod(P,(0,.012,.265),(.018,.012,.325),.0085,.0085),TRIM,80,.006)
  return p
 if k=='partycone':put(p,lambda P:smax(rod(P,(0,.0,.165),(0,.012,.44),.128,.004)*.93,.172-P[:,2],.004),CLOTH,900,.0085);put(p,lambda P:ell(P,(0,.012,.455),(.032,)*3)+.012*(noise(P,55)-.5),TRIM,420,.0070);return p
 if k=='feather':put(p,lambda P:hatband(P,.018,.128,.012),CLOTH,700,.0072);return put(p,lambda P:np.minimum(ell(spin(P,(.185,.060,.260),turn(0,.30,.2)),(0,0,0),(.026,.008,.105)),ell(spin(P,(.200,.085,.215),turn(0,.75,.2)),(0,0,0),(.020,.007,.080))),TRIM,560,.0062)
 if k=='hairbow':put(p,lambda P:bow(spin(P,(0,.085,.228),turn(-.4,0,0)),V(0,0,0),.080),CLOTH,900,.0078);return put(p,lambda P:np.minimum(*[rod(spin(P,(0,.085,.228),turn(-.4,0,0)),(q*.01,.01,-.01),(q*.055,.045,-.115),.016,.026,(1,.4,1)) for q in(-1,1)]),CLOTH,320,.0072)
 if k=='visor':put(p,lambda P:hatband(P,.022,.128,.018),TRIM,800,.0075);return put(p,lambda P:smax(smax(np.abs(P[:,2]-.120+.14*np.maximum(0,-P[:,1]-.17)+1.5*P[:,0]**2)-.0072,np.hypot(P[:,0]*.92,P[:,1]+.170)-.150,.006),P[:,1]+.10,.006),CLOTH,620,.0080)
 if k=='veil':put(p,lambda P:hatband(P,.020,.150,.010),METAL,600,.0070);return put(p,lambda P:smax(np.abs(np.hypot(P[:,0],(P[:,1]-.03)/1.05)-.215-.10*np.maximum(0,.12-P[:,2])-.012*np.sin(np.arctan2(P[:,0],P[:,1])*9)*step(.12,-.2,P[:,2]))-.0085,smax(smax(-.36-P[:,2],P[:,2]-.170,.004),-.02-P[:,1]+.0,.01),.005),CLOTH,2400,.0092)
 return p
# The hats from before, in the same hand.
@bit('beret','captain','santahat','antlers','starhat','studenthat','witchhat','mushhat','wizard','viking')
def _(k):
 p=Piece();cone_=lambda P,C,R:path(P,C,R,k=.03)
 if k=='beret':put(p,lambda P:smin(ell(P,(.035,.025,.205),(.225,.225,.062)),crown_(P,.018,.120,.05),.03),CLOTH,1700,.0085);put(p,lambda P:hatband(P,.020,.128,.012),TRIM,600,.0072);return put(p,lambda P:rod(P,(.035,.025,.262),(.040,.022,.292),.010,.007),CLOTH,90,.0055)
 if k in('captain','studenthat'):
  put(p,lambda P:smax(ell(P,(0,-.002,.205),(.262,.262,.072)),.150-P[:,2],.012),INSIDE if k=='captain' else CLOTH,1700,.0088);put(p,lambda P:hatband(P,.027,.142,.030),CLOTH if k=='captain' else TRIM,900,.0078)
  put(p,lambda P:smax(smax(np.abs(P[:,2]-.112+.42*np.maximum(0,-P[:,1]-.17)+1.5*P[:,0]**2)-.0075,np.hypot(P[:,0]*.92,P[:,1]+.170)-.125,.006),P[:,1]+.10,.006),THIRD,520,.0080)
  put(p,lambda P:np.minimum.reduce([rod(P,(-.13,-.208,.128),(.13,-.208,.128),.0075,.0075)]+[ell(P,(q*.15,-.190,.130),(.012,)*3) for q in(-1,1)]),METAL,240,.0055)
  if k=='captain':return put(p,lambda P:star(spin(P,(0,-.252,.152),turn(0,0,0)),.028,thick=.006),METAL,220,.0052)
  C=[V(.0,0,.276),V(.17,-.05,.262),V(.222,-.05,.200),V(.226,-.045,.060)];put(p,lambda P:path(P,C,[.0055]*4),METAL,240,.0055);return put(p,lambda P:rod(P,(.226,-.045,.060),(.228,-.045,-.010),.010,.018),METAL,160,.0060)
 if k in('santahat','wizard','witchhat'):
  C=dict(santahat=[V(0,.01,.15),V(.03,.05,.29),V(.14,.09,.330),V(.250,.08,.230),V(.272,.07,.120)],wizard=[V(0,.01,.14),V(.0,.02,.30),V(.02,.04,.46),V(.07,.06,.60)],witchhat=[V(0,.01,.14),V(.0,.02,.29),V(-.02,.05,.42),V(-.11,.08,.52)])[k];R=dict(santahat=[.125,.105,.070,.040,.022],wizard=[.150,.100,.052,.008],witchhat=[.150,.098,.052,.010])[k]
  put(p,lambda P:smax(smin(crown_(P,.022,.105,.05,.03),cone_(P,C,R),.05),.10-P[:,2],.006),CLOTH,2000,.0090)
  if k=='santahat':
   fur=lambda P:.010*(noise(P,60,3)-.5);put(p,lambda P:smax(np.abs(P[:,2]-.120)-.034,smax(sk(P)-.046,-(sk(P)-.012),.004),.016)+fur(P),TRIM,1400,.0085);return put(p,lambda P:ell(P,(.274,.068,.085),(.044,)*3)+fur(P),TRIM,420,.0078)
  put(p,lambda P:brim(P,.112,.185,.365 if k=='witchhat' else .330,.0100,.030,.012),CLOTH,1700,.0092);put(p,lambda P:smax(np.abs(P[:,2]-.150)-.022,smax(np.abs(np.hypot(P[:,0],(P[:,1]-.012)/1.10)-.205+(P[:,2]-.13)*.45)-.0095,-9+0*P[:,0],.002),.004),TRIM,700,.0085)
  if k=='witchhat':return put(p,lambda P:smax(np.maximum(np.abs(P[:,0])-.030,np.abs(P[:,2]-.152)-.026),smax(-(np.maximum(np.abs(P[:,0])-.018,np.abs(P[:,2]-.152)-.014)),np.abs(P[:,1]+.226)-.008,.002),.003),METAL,240,.0055)
  return put(p,lambda P:np.minimum.reduce([star(spin(P,V(sin(a)*r,-cos(a)*r*1.05+.02,z),frame(a)),s,thick=.007) for a,z,r,s in((-.5,.255,.150,.028),(.5,.300,.128,.024),(1.5,.24,.160,.028),(-1.6,.31,.122,.024),(2.9,.27,.140,.026),(.0,.385,.088,.018))]),METAL,900,.0058)
 if k=='mushhat':put(p,lambda P:smax(ell(P,(0,.010,.120),(.335,.335,.215)),smax(.108-P[:,2],-(ell(P,(0,.012,.05),(.190,.206,.180))),.01),.018),CLOTH,2200,.0095);put(p,lambda P:np.minimum.reduce([ell(P,V(0,.010,.120)+V(sin(a)*cos(e)*.325,-cos(a)*cos(e)*.325,sin(e)*.205),(r,r,r*.8)) for a,e,r in((-.45,.45,.045),(.5,.75,.040),(.15,.18,.030),(1.4,.40,.048),(-1.5,.55,.044),(2.6,.5,.050),(-2.6,.35,.042),(.0,1.45,.050))]),TRIM,900,.0078);return put(p,lambda P:hatband(P,.018,.118,.012),INSIDE,600,.0075)
 if k=='antlers':
  put(p,lambda P:smax(np.hypot(sk(P)-.014,P[:,1]+.020)-.0095,.03-P[:,2],.01),TRIM,900,.0072);[put(p,lambda P,q=q:np.minimum.reduce([path(P*V(q,1,1),[V(.085,-.02,.225),V(.125,-.02,.300),V(.205,-.01,.365),V(.215,-.005,.440)],[.019,.017,.014,.008],k=.008),rod(P*V(q,1,1),(.120,-.02,.295),(.085,-.03,.385),.014,.007),rod(P*V(q,1,1),(.190,-.012,.352),(.275,-.01,.395),.012,.006)]),CLOTH,520,.0072) for q in(-1,1)]
  return put(p,lambda P:np.minimum(*[bow(spin(P,(q*.088,-.045,.228),turn(0,q*.45,0)),V(0,0,0),.034) for q in(-1,1)]),THIRD,420,.0062)
 if k=='starhat':
  put(p,lambda P:smax(rod(P,(0,.0,.165),(0,.012,.40),.135,.012)*.93,.172-P[:,2],.004),CLOTH,900,.0085);put(p,lambda P:star(spin(P,(0,.006,.455),turn(0,0,0)),.066,thick=.012),METAL,360,.0068);return put(p,lambda P:smax(np.abs(P[:,2]-.182)-.016,np.abs(np.hypot(P[:,0],P[:,1])-.130)-.012,.006)+.010*(noise(P,60,3)-.5),METAL,700,.0078)
 put(p,lambda P:crown_(P,.032,.100,.0,.04),METAL,1700);put(p,lambda P:smin(hatband(P,.040,.125,.020),smax(np.abs(P[:,0])-.016,crown_(P,.040,.115,.0,.04),.004),.006),THIRD,1100,.0078)
 [put(p,lambda P,q=q:path(P*V(q,1,1),[V(.195,.0,.150),V(.275,-.01,.170),V(.325,-.02,.245),V(.318,-.03,.330)],[.038,.032,.020,.005],k=.01),INSIDE,460,.0078) for q in(-1,1)];return put(p,lambda P:np.minimum.reduce([ell(P,(sin(a)*.226,-cos(a)*.246+.012,.125),(.010,)*3) for a in np.linspace(-pi,pi,13)[:-1]]),TRIM,420,.0055)
# ------------------------------------------------------------------ glasses
# They sit round the eyes, which are large: how big a glass is, and how high its middle lies.
WIDE,EYE=1.34,.016
def lens(k):
 r=.047
 return dict(round=lambda x,z:np.hypot(x,z)-r,square=lambda x,z:np.hypot(np.maximum(np.abs(x)-.034,0),np.maximum(np.abs(z)-.026,0))-.012,cateye=lambda x,z:np.hypot(np.maximum(np.abs(x)-.022,0),z-.30*x-.004)-.031+.012*np.minimum(x,0)/.05,aviator=lambda x,z:np.hypot(x*(.98+z*3.),z*1.02+.006-x*.12)-.050,heart=lambda x,z:(np.sqrt((x/.047)**2+(1.15*(z/.047+.12)-.72*np.sqrt(np.abs(x)/.047+1e-6))**2)-.95)*.047*.75,star=None,way=lambda x,z:np.hypot(np.maximum(np.abs(x)-.032,0),np.maximum(np.abs(z+.002)-.020-.10*x,0))-.018,half=lambda x,z:np.hypot(np.maximum(np.abs(x)-.024,0),z*1.15)-.025,oval=lambda x,z:np.hypot(x*.82,z*1.25)-.042,hexagon=lambda x,z:np.maximum(np.abs(x)*.866+np.abs(z)*.5,np.abs(z))-.042,big=lambda x,z:np.hypot(x*.95,z)-.057,flower=lambda x,z:(np.hypot(x,z)-.050*(.80+.20*np.abs(np.cos(np.arctan2(x,z)*2.5))))*.85,butterfly=lambda x,z:np.hypot(np.maximum(np.abs(x-.004)-.026-.25*z,0),z)-.034,tiny=lambda x,z:np.hypot(x*.85,z*1.1+.012)-.030)[k]
def eyewear(k,frame_=.0052,glass=True,arms_=True,bridge=True,y=-.200):
 p=Piece();L=lens(k) if k!='star' else (lambda x,z:star(np.stack([x,0*x,z],1),.060,5,.55,9,.004))
 def place(P,q):Q=spin(P,(q*.101,y,EYE),turn(0,0,q*.34))*V(q,1,1);return L(Q[:,0]/WIDE,Q[:,2]/WIDE)*WIDE,Q
 def rim(P):return np.minimum(*[(lambda d,Q:np.hypot(d,Q[:,1])-frame_)(*place(P,q)) for q in(-1,1)])
 def glas(P):return np.minimum(*[(lambda d,Q:smax(d,np.abs(Q[:,1])-.0040,.002))(*place(P,q)) for q in(-1,1)])
 put(p,rim,CLOTH,1300,.0050,ao=.3)
 if glass:put(p,glas,GLASS,420,.0062,ao=.1)
 if bridge:put(p,lambda P:path(P,[V(-.038,y-.018,EYE+.010),V(0,y-.030,EYE+.020),V(.038,y-.018,EYE+.010)],[frame_*.95]*3),CLOTH,90,.0048,ao=.3)
 if arms_:put(p,lambda P:np.minimum(*[path(P,[V(q*.163,y+.024,EYE+.010),V(q*.189,-.110,.022),V(q*.196,.015,.012),V(q*.196,.050,-.022)],[frame_*.95]*4) for q in(-1,1)]),CLOTH,300,.0052,ao=.3)
 return p
for k in('round','square','cateye','aviator','heart','star','way','oval','hexagon','big','flower','butterfly','tiny'):B['g_'+k]=(lambda n:lambda k_:eyewear(n,.0068 if n in('way','big','cateye','butterfly') else .0050))(k)
@bit('g_half')
def _(k):p=eyewear('half',.0032,True);return put(p,lambda P:np.minimum(*[rod(P,V(q*.046,-.217,EYE+.030),V(q*.158,-.177,EYE+.030),.0060,.0060) for q in(-1,1)]),CLOTH,160,.005,ao=.3)
@bit('g_goggles','g_swim','g_sport','g_shutter','g_monocle','g_eyepatch','g_threed','g_vr')
def _(k):
 p=Piece();band=lambda P,h=.012,z=.022:smax(hatband(P,.012,z,h),-.10-P[:,1]*1.,.004)
 mask=lambda P,w,h,d=.018,z=EYE:smax(smax(np.abs(sk(P)-.020)-d,np.hypot(np.maximum(np.abs(P[:,0])-w,0),np.maximum(np.abs(P[:,2]-z)-h,0))-.022,.008),P[:,1]+.05,.004)
 if k=='g_goggles':put(p,lambda P:mask(P,.112,.036),CLOTH,1300,.0075);put(p,lambda P:mask(P,.100,.026,.022),GLASS,700,.0070,ao=.2);put(p,lambda P:band(P,.018),TRIM,700,.0072)
 if k=='g_swim':put(p,lambda P:np.minimum(*[torus(spin(P,(q*.101,-.186,EYE),turn(pi/2,0,q*.35))*V(1,1.25,1),(0,0,0),.056,.012) for q in(-1,1)]),CLOTH,900,.0065);put(p,lambda P:np.minimum(*[ell(P,(q*.101,-.188,EYE),(.054,.018,.044)) for q in(-1,1)]),GLASS,360,.0065,ao=.2);put(p,lambda P:band(P,.008),TRIM,600,.0068);put(p,lambda P:rod(P,(-.04,-.222,.020),(.04,-.222,.020),.006,.006),TRIM,60,.005)
 if k=='g_sport':put(p,lambda P:mask(P,.120,.020,.016),GLASS,900,.0070,ao=.2);put(p,lambda P:smax(mask(P,.122,.022,.018),.046-P[:,2],.003),CLOTH,700,.0068);put(p,lambda P:np.minimum(*[path(P,[V(q*.166,-.145,.022),V(q*.190,-.03,.018),V(q*.196,.050,-.014)],[.009,.007,.006]) for q in(-1,1)]),CLOTH,260,.0062)
 if k=='g_shutter':p=eyewear('way',.0062,False);put(p,lambda P:np.minimum(*[smax((lambda Q:np.hypot(np.maximum(np.abs(Q[:,0])-.052,0),((Q[:,2]+.038)%.016)-.008)-.0045)(spin(P,(q*.101,-.200,EYE),turn(0,0,q*.34))),(lambda Q:smax(np.abs(Q[:,1])-.006,np.abs(Q[:,2])-.044,.002))(spin(P,(q*.101,-.200,EYE),turn(0,0,q*.34))),.002) for q in(-1,1)]),CLOTH,700,.0050)
 if k=='g_monocle':put(p,lambda P:torus(spin(P,(.101,-.200,EYE),turn(pi/2,0,.30)),(0,0,0),.060,.0055),METAL,460,.0050);put(p,lambda P:ell(spin(P,(.101,-.200,EYE),turn(0,0,.30)),(0,0,0),(.058,.004,.058)),GLASS,160,.0060,ao=.2);put(p,lambda P:path(P,[V(.140,-.178,-.040),V(.152,-.165,-.10),V(.140,-.15,-.17),V(.10,-.10,-.26)],[.0032]*4),METAL,160,.0042)
 if k=='g_eyepatch':put(p,lambda P:smax(np.abs(sk(P)-.022)-.006,np.hypot((P[:,0]-.100)*.95,P[:,2]-EYE)-.062,.004),CLOTH,420,.0065);put(p,lambda P:smax(np.abs((P[:,2]-.042)+(P[:,0]-.07)*-.35)-.0055,smax(np.abs(sk(P)-.012)-.007,-9+0*P[:,0],.001),.002),TRIM,900,.0062)
 if k=='g_threed':put(p,lambda P:smax(mask(P,.128,.034,.008),-np.minimum(*[box(P,(q*.101,-.2,EYE),(.053,.12,.036),.008) for q in(-1,1)]),.002),INSIDE,1100,.0065);put(p,lambda P:smax(np.abs(sk(P)-.018)-.005,box(P,(.101,-.2,EYE),(.053,.12,.036),.008),.002),CLOTH,200,.0065,ao=.2);put(p,lambda P:smax(np.abs(sk(P)-.018)-.005,box(P,(-.101,-.2,EYE),(.053,.12,.036),.008),.002),TRIM,200,.0065,ao=.2);put(p,lambda P:np.minimum(*[path(P,[V(q*.166,-.145,.018),V(q*.196,.0,.016),V(q*.198,.050,-.012)],[.0062]*3) for q in(-1,1)]),INSIDE,220,.0058)
 if k=='g_vr':put(p,lambda P:box(P,(0,-.225,EYE),(.136,.055,.070),.026),CLOTH,700,.0085);put(p,lambda P:box(P,(0,-.279,EYE),(.108,.006,.048),.004),THIRD,200,.0075);put(p,lambda P:band(P,.020),TRIM,700,.0072)
 return p
# ------------------------------------------------------------------ earrings: both ears, below the lobe
LOBE=V(.171,.009,-.081) # measured on the ear itself
def ears_(p,f,slot=METAL,tris=260,res=.0046):return put(p,lambda P:f((P*V(1,1,1)-LOBE)) if 0 else np.minimum(f(P-LOBE),f(P*V(-1,1,1)-LOBE)),slot,tris,res,ao=.4)
side=turn(0,0,pi/2)
@bit('e_stud','e_pearl','e_gem','e_hoop','e_bighoop','e_smallhoop','e_drop','e_tassel','e_feather','e_cuff','e_cherry','e_icecream','e_chain','e_bow')
def _(k):
 p=Piece()
 if k in('e_stud','e_pearl','e_gem'):r=.0125 if k!='e_pearl' else .017;ears_(p,lambda P:ell(P,(.012,0,0),(r,r,r)),dict(e_pearl=INSIDE,e_gem=CLOTH).get(k,METAL));k=='e_gem' and ears_(p,lambda P:torus(P@turn(0,pi/2,0),(0,0,.010),.0145,.0038),METAL,300)
 if k in('e_hoop','e_bighoop','e_smallhoop'):r=dict(e_hoop=.038,e_bighoop=.058,e_smallhoop=.022)[k];ears_(p,lambda P:torus(P,(.010,0,-r),r,.0050,0),METAL,520)
 if k=='e_drop':ears_(p,lambda P:rod(P,(.010,0,0),(.012,0,-.030),.0035,.0035),METAL,80);ears_(p,lambda P:rod(P,(.012,0,-.038),(.012,0,-.066),.006,.0165),CLOTH,260)
 if k=='e_tassel':ears_(p,lambda P:ell(P,(.012,0,-.014),(.009,)*3),METAL,90);ears_(p,lambda P:rod(P,(.012,0,-.020),(.014,0,-.090),.009,.0155)+.0015*np.sin(np.arctan2(P[:,0]-.012,P[:,1])*9),CLOTH,420)
 if k=='e_feather':ears_(p,lambda P:ell(P,(.012,0,-.012),(.008,)*3),METAL,80);ears_(p,lambda P:ell(P,(.014,0,-.070),(.0055,.020,.056)),CLOTH,300)
 if k=='e_cuff':
  # Two rings round the edge of the ear, high up at the back, laid out on the ear itself.
  for q in(-1,1):
   for a in(.36,.80):
    e=V(0,.0325*cos(a),.046*sin(a))*.90;out=unit(V(0,cos(a)/.034,sin(a)/.048));b=np.arange(0,17)*2*pi/16;C=earat(np.stack([e+V(1,0,0)*cos(t)*.0150+out*sin(t)*.0125 for t in b]),np.zeros((17,3)),q,{})[0];put(p,lambda P,C=C:path(P,C,[.0036]*17,k=.0005),METAL,220,.0040)
 if k=='e_cherry':ears_(p,lambda P:np.minimum(rod(P,(.012,0,0),(.012,-.016,-.040),.003,.003),rod(P,(.012,0,0),(.012,.016,-.046),.003,.003)),TRIM,120);ears_(p,lambda P:np.minimum(ell(P,(.013,-.017,-.052),(.0155,)*3),ell(P,(.013,.018,-.058),(.0155,)*3)),CLOTH,360)
 if k=='e_icecream':ears_(p,lambda P:ell(P,(.013,0,-.026),(.018,)*3),CLOTH,240);ears_(p,lambda P:rod(P,(.013,0,-.040),(.013,0,-.078),.0150,.002),METAL,200)
 if k=='e_chain':ears_(p,lambda P:np.minimum.reduce([rod(P,(.012,y,-.004),(.012,y*1.6,-.060-.016*(i%2)),.0030,.0030) for i,y in enumerate((-.010,0,.010))]),METAL,260);ears_(p,lambda P:np.minimum.reduce([ell(P,(.012,y*1.6,-.066-.016*(i%2)),(.0065,)*3) for i,y in enumerate((-.010,0,.010))]),CLOTH,260)
 if k=='e_bow':ears_(p,lambda P:bow((P-V(.012,0,-.012))@turn(0,0,-pi/2),V(0,0,0),.0135),CLOTH,420,.0048)
 return p
for _n,_f in CHARM.items():B['e_'+_n]=(lambda f:lambda k:ears_(ears_(Piece(),lambda P:rod(P,(.010,0,0),(.011,0,-.012),.0036,.0036),METAL,60),lambda P:f((P-V(.013,0,-.034))@turn(0,0,pi/2),.0225,thick=.0050),CLOTH,360,.0046))(_f)
# ------------------------------------------------------------------ round the neck
def nk(P):return neck_(P)
def loop_(P,drop,r=.0045,wide=.075,bead=0):
 """A chain that follows the shoulders and hangs in front."""
 a=np.linspace(-pi,pi,49);x=np.sin(a)*(wide+.018*(1+np.cos(a))/2*drop*4);y=-np.cos(a)*.066;f=(1+np.cos(a))/2;z=1.112-drop*f**1.6-.012;y=np.where(np.cos(a)>0,-.066-.052*step(0,.10,drop*f)-.012*f,y);C=np.stack([x,y,z],1);return C
def chain(p,drop,r=.0045,slot=METAL,bead=0.,o=.021,tris=700,wide=.075):
 C=loop_(None,drop,r,wide);S=bodice(o,.60,0,None)
 # It rests on the shirt all the way round: over the shoulders beside the collar, and down along the chest.
 h=lambda A,m:np.stack([np.interp(np.linspace(0,1,m),np.concatenate([[0],np.cumsum(norm(np.diff(A,axis=0)))])/norm(np.diff(A,axis=0)).sum(),A[:,i]) for i in range(3)],1)
 back=step(.030,-.030,-C[:,1]);C[:,0]*=1+back*(.092/wide-1)*step(.0,.5,np.abs(C[:,0])/wide);C[:,1]+=back*step(.045,.066,C[:,1])*.020
 C=np.concatenate([h(C[:25],61),h(C[24:],61)[1:]])
 for turn_ in range(22):
  up=step(.955,1.040,C[:,2]);d=S(C)-r-up*mix(.014,.006,step(-.055,.0,C[:,1]));C=C-unit(grad(S,C,.004))*np.clip(d,-.02,.02 if turn_>1 else 0)[:,None]
  if turn_<13:C[1:-1]=C[1:-1]*.5+(C[:-2]+C[2:])*.25;C[0]=C[-1]=(C[1]+C[-2])/2
 w=only('chest')
 if bead:L=np.concatenate([[0],np.cumsum(norm(np.diff(C,axis=0)))]);n=int(L[-1]/(bead*2.02));B_=np.stack([np.interp(np.linspace(0,L[-1],n+1)[:-1],L,C[:,i]) for i in range(3)],1);p.add(lambda P:beads(P,B_,bead),slot,tris,min(.0065,bead*.62),kind=none,w=w)
 else:p.add(lambda P:path(P,C[::3],[r]*41),slot,tris,.0050,kind=none,w=w)
 return C[60]
def beads(P,C,r):
 o=np.full(len(P),9.)
 for c in C:o=np.minimum(o,norm(P-c)-r)
 return o
def shawl(p,o=.030,r=.034,slot=CLOTH,ends=True,tris=1500):
 p.add(lambda P:np.minimum(torus(spin(P,(0,-.004,1.098),turn(.12,0,0))*V(1,1.05,1),(0,0,0),.082,r),torus(spin(P,(0,-.016,1.078),turn(.30,0,0))*V(1,1.05,1),(0,0,0),.090,r*.8))+.0035*np.sin(np.arctan2(P[:,0],P[:,1])*13+P[:,2]*90),slot,tris,.0085,kind=none)
 if ends:S=bodice(o,.60,0,None);p.add(lambda P:smax(np.abs(S(P)-.010)-.0105,smax(box(P*V(1,0,1),(.050,0,.955),(.034,1,.125),.008),P[:,1],.003),.006),slot,700,.0085,kind=none);p.add(lambda P:smax(np.abs(S(P)-.010)-.0085,smax(np.abs(((P[:,0]-.050)/.0125+.5)%1-.5)*.0125-.0038,smax(np.abs(P[:,2]-.820)-.018,smax(np.abs(P[:,0]-.050)-.032,P[:,1],.002),.002),.002),.002),TRIM,420,.0060,kind=none)
 return p
@bit('n_scarf','n_snood','n_bandana','n_tie','n_bowtie','n_choker','n_chain','n_pearls','n_beads','n_medal','n_lei','n_whistle','n_lanyard','n_locket','n_longpearls','n_ruffle','n_stethoscope','n_layered','n_collarbell','n_cowbell')
def _(k):
 p=Piece()
 if k=='n_scarf':return shawl(p)
 if k=='n_snood':return shawl(p,r=.044,ends=False)
 if k=='n_cowbell':
  S=bodice(.020,.60,0,None);c=on(S,0,.985)[0]+V(0,-.018,-.004);p.add(lambda P:torus(spin(P,(0,-.010,1.066),turn(.44,0,0)),(0,0,0),.104,.0095),CLOTH,620,.0068,kind=none)
  p.add(lambda P:smax(smax(np.abs(P[:,0])-(.016+.30*(c[2]+.024-P[:,2])),np.abs(P[:,1]-c[1])-(.010+.18*(c[2]+.024-P[:,2])),.006),np.abs(P[:,2]-c[2])-.026,.006),METAL,420,.0050,kind=none)
  return p.add(lambda P:ell(P,c+V(0,0,-.028),V(.008,.008,.008)),TRIM,60,.0045,kind=none)
 if k=='n_bandana':S=bodice(.020,.60,0,None);p.add(lambda P:torus(spin(P,(0,-.002,1.090),turn(.14,0,0)),(0,0,0),.080,.016),CLOTH,700,.0080,kind=none);p.add(lambda P:smax(np.abs(S(P)-.010)-.0085,smax(np.abs(P[:,0])*.80+(1.010-P[:,2])*.60-.062,smax(P[:,2]-1.075,P[:,1],.003),.003),.004),CLOTH,560,.0080,kind=topkind);return p.add(lambda P:np.minimum(ell(P,V(.0,.092,1.080),V(.020,.014,.016)),np.minimum(rod(P,V(0,.095,1.075),V(-.03,.112,1.03),.010,.015,(1,.5,1)),rod(P,V(0,.095,1.075),V(.03,.112,1.03),.010,.015,(1,.5,1)))),CLOTH,300,.0068,kind=none)
 if k in('n_tie','n_bowtie'):
  S=bodice(.021,.60,0,None);p.add(lambda P:torus(spin(P,(0,.0,1.094),turn(.10,0,0)),(0,0,0),.080,.0085),TRIM if k=='n_bowtie' else CLOTH,520,.0068,kind=none)
  if k=='n_bowtie':c=on(S,0,1.062)[0]+V(0,-.008,.004);return p.add(lambda P:bow(P,c,.030),CLOTH,560,.0062,kind=topkind)
  c=on(S,0,1.066)[0];p.add(lambda P:box(P,c+V(0,-.004,0),V(.0165,.012,.024),.006),CLOTH,160,.0060,kind=none);return p.add(lambda P:smax(np.abs(S(P)-.006)-.0062,smax(np.abs(P[:,0])-.012-.016*step(1.05,.80,P[:,2]),smax(P[:,1],smax(.755+np.abs(P[:,0])*.8-P[:,2],P[:,2]-1.050,.002),.002),.002),.003),CLOTH,420,.0070,kind=topkind)
 if k in('n_choker','n_collarbell'):p.add(lambda P:smax(np.abs(rod(P,V(0,.004,1.06),V(0,.002,1.20),.066,.062))-.0045,np.abs(P[:,2]-1.118)-.0095,.002),CLOTH,620,.0062,kind=none);return p.add(lambda P:ell(P,V(0,-.073,1.108),V(.0115,.0115,.013) if k=='n_collarbell' else V(.0085,.005,.010)),METAL,120,.0045,kind=none)
 if k=='n_chain':chain(p,.075);return p
 if k=='n_pearls':chain(p,.050,.0095,INSIDE,.0105,tris=1900);return p
 if k=='n_longpearls':chain(p,.045,.0085,INSIDE,.0095,tris=1500);chain(p,.150,.0085,INSIDE,.0095,tris=2100,wide=.080);return p
 if k=='n_beads':chain(p,.075,.012,CLOTH,.0145,tris=1700);return p
 if k=='n_layered':chain(p,.030);chain(p,.075,wide=.078);c=chain(p,.125,wide=.082);return p.add(lambda P:disc(P-c+V(0,.005,.012),.013),METAL,120,.0046,kind=none)
 if k in('n_medal','n_lanyard','n_whistle','n_locket'):
  if k=='n_medal':c=chain(p,.205,.0085,CLOTH,wide=.080)+V(0,-.004,-.026);p.add(lambda P:disc(P-c,.030,.006),METAL,260,.0055,kind=none);return p.add(lambda P:star(P-c+V(0,.006,0),.018,thick=.003),TRIM,140,.0042,kind=none)
  c=chain(p,.150 if k!='n_locket' else .085,.0050,CLOTH if k!='n_locket' else METAL)
  if k=='n_locket':return p.add(lambda P:heart(P-c+V(0,.004,.016),.020,.007),METAL,260,.0048,kind=none)
  if k=='n_whistle':return p.add(lambda P:np.minimum(rod(P,c+V(-.008,-.010,-.022),c+V(.008,-.010,-.022),.0145,.0145),box(P,c+V(.018,-.010,-.013),V(.016,.007,.005),.002)),METAL,220,.0052,kind=none)
  p.add(lambda P:box(P,c+V(0,-.008,-.048),V(.027,.0035,.036),.004),INSIDE,120,.0062,kind=none);return p.add(lambda P:box(P,c+V(0,-.0115,-.040),V(.013,.0025,.013),.002),TRIM,60,.0050,kind=none)
 if k=='n_lei':
  C=loop_(None,.120,.01,.082);S=bodice(.022,.6,0,None)
  for _ in range(5):C=C-unit(grad(S,C,.004))*np.minimum(S(C)-.014,0)[:,None]
  F=C[::2];
  for j,sl in enumerate((CLOTH,TRIM,INSIDE)):p.add(lambda P,j=j:np.minimum.reduce([(lambda Q:flower(Q,.026,5,.010))((P-c)@np.stack([unit(np.cross(unit(c-V(0,0,c[2]-.02)),V(0,0,1))),unit(c-V(0,0,c[2]-.02)),V(0,0,1)],1)) for c in F[j::3]]),sl,900,.0072,kind=none)
  return p
 if k=='n_ruffle':return p.add(lambda P:smax(np.abs(P[:,2]-1.085-.016*np.sin(np.arctan2(P[:,0],P[:,1])*13)*np.clip((np.hypot(P[:,0],P[:,1])-.07)/.07,0,1))-.0095,smax(np.hypot(P[:,0],P[:,1]*1.1)-.150,.066-np.hypot(P[:,0],P[:,1]),.003),.004)*.8,CLOTH,2200,.0080,kind=none)
 if k=='n_stethoscope':c=chain(p,.130,.0065,CLOTH,wide=.080);p.add(lambda P:path(P,[c,c+V(.030,.0,-.045),c+V(.050,.004,-.085)],[.0062]*3,k=.004),CLOTH,160,.0055,kind=none);return p.add(lambda P:ell(P,c+V(.052,-.004,-.098),V(.019,.008,.019)),METAL,200,.0050,kind=none)
 return p
for _n,_f in CHARM.items():B['n_'+_n]=(lambda f:lambda k:(lambda p:(lambda c:p.add(lambda P:f(P-c+V(0,.006,.026),.026,thick=.0055),CLOTH,420,.0050,kind=none))(chain(p,.085)))(Piece()))(_f)
# ------------------------------------------------------------------ on the arms
def arm_at(P,n,t):a,e,f,q=ARM[n];w=unit(f-e);c=e+(f-e)*t;return P-c,w,q
def bangle(p,t=.93,r=.036,thick=.0055,slot=METAL,n='L',tris=360,flat=1.):
 def f(P):d,w,q=arm_at(P,n,t);h=d@w;return np.hypot(norm(d-h[:,None]*w)-r,h/flat)-thick
 return p.add(f,slot,tris,.0050,kind=none,w=only('al'+n))
@bit('w_watch','w_smart','w_bangle','w_stack','w_beads','w_sweat','w_gloves','w_mittens','w_fingerless','w_charm','w_cuff','w_friend','w_rubbergloves','w_bowcuff')
def _(k):
 p=Piece()
 if k in('w_watch','w_smart','w_cuff'):
  bangle(p,.93,.0335,.0040,CLOTH if k!='w_cuff' else METAL,flat=2.6 if k!='w_cuff' else 4.5,tris=460);d0,w,q=arm_at(np.zeros((1,3)),'L',.93);c=-d0[0];o=unit(np.cross(w,V(0,1,0)));o=o if o[0]>0 else -o;R=np.stack([unit(np.cross(o,w)),o,w],1)
  if k=='w_cuff':return p.add(lambda P:ell((P-c-o*.036)@R,(0,0,0),(.008,.005,.012)),TRIM,100,.0046,kind=none,w=only('alL'))
  g=lambda P,s,y,t:(lambda Q:smax(np.hypot(Q[:,0],Q[:,2])-s,np.abs(Q[:,1]-y)-t,.002) if k=='w_watch' else box(Q,(0,y,0),(s*.92,t,s*1.10),.005))((P-c)@R);p.add(lambda P:g(P,.0215,.036,.006),METAL,200,.0050,kind=none,w=only('alL'));return p.add(lambda P:g(P,.0165,.041,.0035),INSIDE if k=='w_watch' else THIRD,120,.0046,kind=none,w=only('alL'))
 if k=='w_bangle':return bangle(p)
 if k=='w_stack':return bangle(bangle(bangle(p,.90,.036,.0045),.955,.035,.0045,CLOTH),1.01,.0335,.0045)
 if k=='w_sweat':return bangle(bangle(p,.92,.030,.0115,CLOTH,flat=2.0,tris=460),.92,.030,.0115,CLOTH,'R',460,2.0)
 if k in('w_beads','w_charm','w_friend'):
  d0,w,q=arm_at(np.zeros((1,3)),'L',.94);c=-d0[0];x=unit(np.cross(w,V(0,1,0)));y=np.cross(w,x);n=13;C=[c+(x*cos(a)+y*sin(a))*.036 for a in np.arange(n)*2*pi/n]
  if k=='w_friend':bangle(p,.94,.034,.0045,CLOTH,flat=1.8);return p.add(lambda P:beads(P,C[::3],.0068),TRIM,300,.0045,kind=none,w=only('alL'))
  if k=='w_charm':bangle(p,.94,.035,.0032);return p.add(lambda P:np.minimum.reduce([ell(P,v+unit(w)*.014,(.0085,.0085,.0105)) for v in C[::3]]),CLOTH,420,.0045,kind=none,w=only('alL'))
  p.add(lambda P:beads(P,C[::2],.0090),CLOTH,600,.0050,kind=none,w=only('alL'));return p.add(lambda P:beads(P,C[1::2],.0082),TRIM,520,.0050,kind=none,w=only('alL'))
 if k in('w_gloves','w_mittens','w_fingerless','w_rubbergloves','w_bowcuff'):
  long_=k=='w_rubbergloves';lo=1.55 if long_ else 1.86;r=(.052,.041) if long_ else (.047,.040)
  def f(P,n):
   a,e,f_,q=ARM[n];arm=smax(rod(P,e,f_+(f_-e)*.10,*r),-(plane(n,lo)(P)),.005)
   if k=='w_mittens':u=f_+unit(f_-e)*.055;R=turn(-.28,q*-.24,0);h=both(ell(P,u+V(q*-.004,-.003,-.026),V(.036,.052,.072),R),rod(P,f_,u,.040,.040),rod(P,u+V(-q*.006,-.030,.014),u+V(-q*.018,-.062,-.026),.022,.019),k=.014)
   else:h=hand(P,n)-.0058
   if k=='w_fingerless':h=smax(h,plane(n,2.46)(P),.003)
   return smin(arm,h,.012)
  p.add(two(f),CLOTH,2600,.0072,kind=none,w=all_of)
  for n in 'RL':
   a,e,f_,q=ARM[n];c=plane(n,lo);p.add(lambda P,c=c,e=e,f_=f_:smax(np.abs(c(P)-.010)-.012,smax(rod(P,e,f_,r[0]+.005,r[1]+.005),-rod(P,e,f_,r[0]-.012,r[1]-.012),.002),.005),TRIM,320,.0072,kind=none,w=all_of)
   if k=='w_bowcuff':p.add(lambda P,m=e+(f_-e)*.95+V(q*.040,0,0),q=q:bow((P-m)@turn(0,0,pi/2),V(0,0,0),.014),TRIM,320,.0050,kind=none,w=only('al'+n))
  return p
 return p
# ------------------------------------------------------------------ on the back
def pack(p,c=V(0,.185,.905),r=V(.098,.058,.125),slot=CLOTH,straps=True,pocket=True,e=.045):
 p.add(lambda P:box(P,c,r,e),slot,1300,.0095,kind=none)
 if pocket:p.add(lambda P:box(P,c+V(0,r[1]+.004,-r[2]*.38),V(r[0]*.72,.022,r[2]*.42),.018),TRIM,420,.0085,kind=none);p.add(lambda P:smax(np.abs(box(P,c+V(0,0,r[2]*.02),r+.002,e))-.0045,np.abs(P[:,2]-c[2]-r[2]*.38)-.0055,.002),METAL,460,.0068,kind=none)
 if straps:S=bodice(.040,.60,0,None);p.add(lambda P:smax(np.abs(S(P)-.002)-.0070,smax(np.abs(np.abs(P[:,0])-.098+.10*np.maximum(0,P[:,2]-1.03)*2)-.0145,smax(.80-P[:,2],-9+0*P[:,2],.001),.003),.004),slot if pocket else TRIM,1200,.0085,kind=none)
 return p
def membrane(p,f,slot=CLOTH,tris=1500,res=.0085,bone='chest',thick=.0062):
 """A thin wing: f gives the outline in x and z (inside is negative); it bends back a little."""
 return p.add(lambda P:smax(f(np.abs(P[:,0]),P[:,2]),np.abs(P[:,1]-.150-.26*np.maximum(0,np.abs(P[:,0])-.03))-thick,.003)*.85,slot,tris,res,kind=none,w=only(bone))
E2=lambda x,z,cx,cz,rx,rz,a=0.:(lambda u,v:(np.sqrt((u/rx)**2+(v/rz)**2)-1)*min(rx,rz))((x-cx)*cos(a)+(z-cz)*sin(a),-(x-cx)*sin(a)+(z-cz)*cos(a))
@bit('b_backpack','b_schoolbag','b_catpack','b_minipack','b_jetpack','b_shell','b_quiver','b_guitar','b_balloons','b_cape','b_cloak','b_fairy','b_butterfly','b_angel','b_dragon','b_bat','b_bee','b_cattail','b_foxtail','b_dinotail','b_bigbow','b_picnic','b_yogamat','b_surfboard')
def _(k):
 p=Piece();ch=only('chest')
 if k=='b_backpack':return pack(p)
 if k=='b_minipack':return pack(p,V(0,.172,.925),V(.072,.044,.085),e=.034)
 if k=='b_schoolbag':pack(p,V(0,.180,.900),V(.100,.052,.110),pocket=False,e=.022);p.add(lambda P:smax(box(P,V(0,.184,.950),V(.104,.056,.062),.024),-9+0*P[:,0],.001),TRIM,560,.0085,kind=none);return p.add(lambda P:np.minimum(*[box(P,V(q*.048,.242,.885),V(.011,.006,.020),.003) for q in(-1,1)]),METAL,120,.0055,kind=none)
 if k=='b_catpack':pack(p,V(0,.180,.905),V(.092,.054,.100),pocket=False,e=.050);p.add(lambda P:np.minimum(*[rod(P,V(q*.052,.180,.985),V(q*.070,.180,1.055),.030,.005,(1,.7,1)) for q in(-1,1)]),CLOTH,360,.0078,kind=none);p.add(lambda P:np.minimum(*[ell(P,V(q*.036,.236,.930),V(.0085,.006,.012)) for q in(-1,1)]),THIRD,120,.0050,kind=none);return p.add(lambda P:np.minimum(ell(P,V(0,.238,.905),V(.009,.007,.007)),ell(P,V(0,.232,.892),V(.036,.010,.022))),TRIM,240,.0055,kind=none)
 if k=='b_jetpack':pack(p,V(0,.165,.93),V(.030,.030,.080),TRIM,pocket=False,e=.012);p.add(lambda P:np.minimum(*[rod(P,V(q*.052,.185,.84),V(q*.052,.185,1.01),.042,.042) for q in(-1,1)]),CLOTH,900,.0090,kind=none);p.add(lambda P:np.minimum(*[rod(P,V(q*.052,.185,.775),V(q*.052,.185,.812),.040,.022) for q in(-1,1)]),METAL,360,.0080,kind=none);return p.add(lambda P:np.minimum(*[rod(P,V(q*.052,.185,.760),V(q*.052,.185,.690),.026,.004) for q in(-1,1)]),THIRD,300,.0070,kind=none)
 if k=='b_shell':p.add(lambda P:smax(ell(P,V(0,.120,.880),V(.150,.120,.175)),.105-P[:,1],.02)+.004*np.minimum(np.abs(((P[:,2]*13+.5)%1)-.5),np.abs(((P[:,0]*13+.5)%1)-.5)),CLOTH,1500,.0095,kind=none);p.add(lambda P:smax(np.abs(P[:,1]-.108)-.013,ell(P*V(1,0,1),V(0,0,.880),V(.160,1,.185)),.008),TRIM,900,.0090,kind=none);return pack(p,V(0,.130,.90),V(.05,.02,.05),TRIM,pocket=False,e=.01)
 if k in('b_quiver','b_yogamat'):R=turn(0,.55,0);p.add(lambda P:rod(P,V(-.090,.165,.78),V(.075,.165,1.05),.036,.040),CLOTH,700,.0085,kind=none);S=bodice(.040,.60,0,None);p.add(lambda P:smax(np.abs(S(P)-.002)-.0065,np.abs((P[:,2]-.93)*.78-P[:,0]*.62*np.where(P[:,1]<0,1,1))-.011,.003)*1.,TRIM,900,.0080,kind=none);k=='b_quiver' and p.add(lambda P:np.minimum.reduce([rod(P,V(.075,.165,1.05)+V(d,0,-d*.4),V(.098,.165,1.105)+V(d,0,-d*.4),.0042,.0042) for d in(-.016,0,.016)]+[ell(P,V(.100,.165,1.110)+V(d,0,-d*.4),V(.009,.004,.018)) for d in(-.016,0,.016)]),THIRD,360,.0052,kind=none);return p
 if k=='b_guitar':T=lambda P:spin(P,V(0,.165,.86),turn(0,-.62,0));p.add(lambda P:smax(np.minimum(np.hypot(T(P)[:,0],T(P)[:,2]+.02)-.098,np.hypot(T(P)[:,0],T(P)[:,2]-.095)-.074),np.abs(T(P)[:,1])-.026,.010),CLOTH,900,.0088,kind=none,w=ch);p.add(lambda P:np.minimum(box(T(P),V(0,.010,.270),V(.015,.010,.135),.004),box(T(P),V(0,.010,.425),V(.024,.010,.034),.005)),TRIM,300,.0075,kind=none,w=ch);p.add(lambda P:smax(np.hypot(T(P)[:,0],T(P)[:,2]-.045)-.026,np.abs(T(P)[:,1]-.026)-.003,.002),THIRD,120,.0060,kind=none,w=ch);S=bodice(.040,.60,0,None);return p.add(lambda P:smax(np.abs(S(P)-.002)-.0065,np.abs((P[:,2]-.93)*.78+P[:,0]*.62)-.010,.003),TRIM,900,.0080,kind=none)
 if k=='b_surfboard':return p.add(lambda P:smax(ell(P*V(1,0,1),V(.0,0,.88),V(.100,1,.40)),np.abs(P[:,1]-.175)-.014,.010),CLOTH,900,.0100,kind=none,w=ch).add(lambda P:smax(np.abs(P[:,0])-.008,smax(ell(P*V(1,0,1),V(.0,0,.88),V(.100,1,.40)),np.abs(P[:,1]-.180)-.012,.002),.002),TRIM,300,.0080,kind=none,w=ch)
 if k=='b_balloons':
  C=[(V(.10,.16,1.62),CLOTH),(V(-.09,.20,1.70),TRIM),(V(.02,.28,1.80),METAL)]
  for c,sl in C:p.add(lambda P,c=c:np.minimum(ell(P,c,V(.082,.082,.098)),ell(P,c-V(0,0,.103),V(.010,.010,.008))),sl,420,.0100,kind=none,w=ch)
  return p.add(lambda P:np.minimum.reduce([path(P,[V(0,.13,1.00),V(c[0]*.4,.16,1.28),c-V(0,0,.105)],[.0030]*3) for c,_ in C]),INSIDE,300,.0052,kind=none,w=ch)
 if k in('b_cape','b_cloak'):
  lo=.30 if k=='b_cape' else .12;ha=1.15 if k=='b_cape' else 1.9;R=lambda ph,t:.118+.13*np.clip(t,0,1)**.8+(.016*np.sin(ph*9))*np.clip(t,0,1);weave(p,lambda ph,t:R(ph,t)+.048,1.075,lo,CLOTH,.55,64,16,0,.010,span=(pi-ha,pi+ha),sq=1.02,wz=.70);p.add(lambda P:torus(spin(P,(0,.004,1.086),turn(.10,0,0))*V(1,1.02,1),(0,0,0),.098,.017),TRIM,620,.0080,kind=none)
  if k=='b_cloak':hood(p,.016,CLOTH,TRIM)
  return p.add(lambda P:ell(P,V(0,-.112,1.066),V(.015,.008,.015)),METAL,120,.0050,kind=none)
 if k=='b_fairy':membrane(p,lambda x,z:np.minimum(E2(x,z,.17,1.09,.075,.165,.75),E2(x,z,.13,.86,.055,.115,2.35)),CLOTH);return membrane(p,lambda x,z:np.minimum(np.abs(E2(x,z,.17,1.09,.075,.165,.75))-.006,np.abs(E2(x,z,.13,.86,.055,.115,2.35))-.006),METAL,1500,.0078,thick=.0085)
 if k=='b_butterfly':up=lambda x,z:np.minimum(E2(x,z,.175,1.095,.115,.150,.70),E2(x,z,.135,.850,.082,.105,2.3));membrane(p,up,TRIM,1500);membrane(p,lambda x,z:np.minimum(E2(x,z,.170,1.090,.090,.122,.70),E2(x,z,.130,.855,.060,.080,2.3)),CLOTH,900,thick=.0095);return membrane(p,lambda x,z:np.minimum.reduce([np.hypot(x-a,z-b)-r for a,b,r in((.235,1.165,.022),(.260,1.105,.016),(.180,.800,.018))]),METAL,500,.0070,thick=.0120)
 if k=='b_angel':
  def f(P):
   x=np.abs(P[:,0]);y=P[:,1]-.150-.26*np.maximum(0,x-.03);Q=np.stack([x,y,P[:,2]],1);d=path(Q,[V(.03,0,1.00),V(.12,0,1.12),V(.23,0,1.13)],[.026,.026,.014],k=.01)
   for i in range(9):t=i/8;a=V(.05+.18*t,0,1.03+.10*np.sin(t*2));b=a+V(.03+.05*t,0,-.24+.03*i-.012*t);d=np.minimum(d,rod(Q,a,b,.018,.011,(1,.6,1)))
   return d
  return p.add(f,INSIDE,2600,.0082,kind=none,w=ch)
 if k in('b_dragon','b_bat'):
  tips=[V(.40,0,1.20),V(.375,0,1.02),V(.29,0,.88),V(.16,0,.83)];a=V(.03,0,1.00);b=V(.17,0,1.23)
  def web(x,z):d=np.full(len(x),-9.);an=np.arctan2(z-1.00,x-.02);r=np.hypot(x-.02,z-1.00);k_=np.array([-1.05,-.55,.05,.48,.98]);rr=np.array([.20,.30,.36,.42,.27]);e=np.interp(an,k_,rr);u=np.interp(an,k_,np.arange(5));return smax((r-e*(1-.17*np.sin((u%1)*pi)))*.8,smax(an-.98,-1.05-an,.01)*.2,.004)
  membrane(p,web,TRIM if k=='b_dragon' else CLOTH,1700);return p.add(lambda P:(lambda Q:np.minimum.reduce([rod(Q,a,b,.013,.010)]+[rod(Q,b if i<3 else a,t,.009,.004) for i,t in enumerate(tips)]))(np.stack([np.abs(P[:,0]),P[:,1]-.150-.26*np.maximum(0,np.abs(P[:,0])-.03),P[:,2]],1)),CLOTH,1100,.0070,kind=none,w=ch)
 if k=='b_bee':return membrane(p,lambda x,z:np.minimum(E2(x,z,.13,1.06,.060,.115,.95),E2(x,z,.105,.93,.042,.080,1.75)),INSIDE,1200)
 if k in('b_cattail','b_foxtail','b_dinotail'):
  w=only('hips');C=dict(b_cattail=[V(0,.12,.68),V(.02,.24,.62),V(.08,.31,.70),V(.10,.29,.86),V(.05,.27,.96)],b_foxtail=[V(0,.12,.68),V(.0,.24,.58),V(.03,.36,.60),V(.05,.42,.74),V(.05,.40,.88)],b_dinotail=[V(0,.10,.68),V(0,.24,.55),V(0,.38,.44),V(.03,.50,.40)])[k];r=dict(b_cattail=[.021,.022,.022,.021,.012],b_foxtail=[.024,.050,.075,.062,.006],b_dinotail=[.105,.075,.045,.010])[k];p.add(lambda P:path(P,C,r,k=.03),CLOTH,1300,.0088,kind=none,w=w)
  if k=='b_foxtail':p.add(lambda P:smax(path(P,C,[x+.004 for x in r],k=.03),.80-P[:,2]+.02*np.sin(P[:,0]*90+P[:,1]*60),.006),INSIDE,560,.0085,kind=none,w=w)
  if k=='b_dinotail':D=curve_(C,7);p.add(lambda P:np.minimum.reduce([rod(P,c+V(0,.02,.05-.010*i),c+V(0,.045,.115-.016*i),.024-.002*i,.003,(.5,1,1)) for i,c in enumerate(D[:-1])]),TRIM,700,.0080,kind=none,w=w)
  return p
 if k=='b_bigbow':return p.add(lambda P:bow(P,V(0,.165,.80),.115),CLOTH,1300,.0098,kind=none,w=only('spine')).add(lambda P:np.minimum(*[rod(P,V(q*.02,.170,.79),V(q*.09,.200,.52),.022,.042,(1,.35,1)) for q in(-1,1)]),CLOTH,700,.0090,kind=none,w=only('hips'))
 if k=='b_picnic':pack(p,V(0,.185,.88),V(.095,.056,.085),pocket=False,e=.020);p.add(lambda P:box(P,V(0,.185,.972),V(.100,.061,.016),.008),TRIM,420,.0085,kind=none);return p.add(lambda P:torus(P,(0,.185,.985),.055,.0075,1),TRIM,360,.0068,kind=none)
 return p
def curve_(C,n):C=np.asarray(C);t=np.linspace(0,len(C)-1,n);return np.stack([np.interp(t,np.arange(len(C)),C[:,i]) for i in range(3)],1)
# ------------------------------------------------------------------ worn over everything
@bit('x_apron','x_bag','x_crossbody','x_tote','x_bumbag','x_toolbelt','x_camera','x_sash','x_suspenders','x_harness','x_leash','x_treatbag','x_babysling','x_lifevest','x_reflex','x_purse','x_binoculars')
def _(k):
 p=Piece();S=bodice(.040,.56,.01,None)
 strap=lambda q=1,w=.0125,slot=TRIM:p.add(lambda P:smax(np.abs(S(P)-.004)-.0068,smax(np.abs((P[:,2]-.905)*.72-q*P[:,0]*.70)-w,.70-P[:,2],.003),.003),slot,1100,.0080,kind=none)
 hang=lambda c,r,e=.018,slot=CLOTH,t=700:p.add(lambda P:box(P,c,r,e),slot,t,.0088,kind=none,w=only('hips'))
 if k=='x_apron':C=cone(.80,.42,.165,.225);G=lambda P:np.minimum(S(P),np.where(P[:,2]<.80,C(P),9));p.add(lambda P:smax(np.abs(G(P)-.004)-.0075,smax(np.where(P[:,2]>.785,np.abs(P[:,0])-.080,np.abs(np.arctan2(P[:,0],-P[:,1]))*.17-.205),smax(smax(.425-P[:,2],P[:,2]-1.000,.003),P[:,1]-.02,.004),.006),.004),CLOTH,2200,.0090,kind=none,w=skirt(.66,.42,.5));p.add(lambda P:smax(np.abs(S(P)-.002)-.0058,smax(np.abs(np.abs(P[:,0])-.074+.14*np.maximum(0,P[:,2]-1.0))-.0085,.985-P[:,2],.002),.002),TRIM,620,.0068,kind=none);p.add(lambda P:smax(np.abs(P[:,2]-.785)-.012,smax(S(P)-.012,-S(P)-.006,.002),.003),TRIM,620,.0082,kind=none);p.add(lambda P:smax(np.abs(G(P)-.012)-.0062,smax(np.abs(P[:,0])-.082,smax(np.abs(P[:,2]-.640)-.046,P[:,1],.002),.012),.003),TRIM,420,.0082,kind=none,w=skirt(.66,.42,.5));return p.add(lambda P:bow(P,V(0,.180,.785),.050),TRIM,560,.0080,kind=none)
 if k in('x_bag','x_crossbody','x_purse','x_treatbag'):
  strap();r=dict(x_bag=V(.034,.078,.070),x_crossbody=V(.026,.056,.046),x_purse=V(.024,.050,.038),x_treatbag=V(.032,.048,.056))[k];c=V(-.215,-.004,.640);hang(c,r,.018);p.add(lambda P:box(P,c+V(-.004,0,r[2]*.42),V(r[0]+.004,r[1]+.004,r[2]*.62),.014),TRIM if k!='x_treatbag' else CLOTH,360,.0082,kind=none,w=only('hips'));m=c+V(-r[0]-.010,0,-r[2]*.12);return p.add(lambda P:(paw if k in('x_bag','x_treatbag') else heart if k=='x_purse' else disc)((P-m)@turn(0,0,-pi/2),.016,thick=.005),METAL,220,.0048,kind=none,w=only('hips'))
 if k=='x_tote':
  # Over the shoulder: the straps lie on the shirt in front and behind, and the bag hangs between the hip and the arm.
  B2=bodice(.034,.56,.01,None);p.add(lambda P:box(P,V(-.196,.0,.630),V(.019,.082,.092),.012),CLOTH,560,.0088,kind=none,w=only('hips'))
  for y in(-1,1):
   C=curve_([V(-.190,y*.050,.715),V(-.166,y*.078,.86),V(-.128,y*.080,1.00),V(-.112,y*.045,1.085),V(-.108,0,1.105)],25)
   for _ in range(10):C=C-unit(grad(B2,C,.004))*np.minimum(B2(C)-.007,0)[:,None];C[4:]=C[4:]-unit(grad(B2,C[4:],.004))*np.clip(B2(C[4:])-.007,0,.01)[:,None]
   p.add(lambda P,C=C:path(P,C,[.0076]*25),TRIM,420,.0070,kind=none,w=ch_)
  return p
 if k in('x_bumbag','x_toolbelt'):
  T=lambda P:torso(P,.046);p.add(lambda P:smax(np.abs(P[:,2]-.690)-.014,smax(T(P)-.004,-T(P)-.010,.002),.003),TRIM,800,.0085,kind=none,w=only('hips'))
  if k=='x_bumbag':c=on(T,0,.675)[0];p.add(lambda P:box(P,c+V(0,-.020,0),V(.068,.026,.036),.022),CLOTH,560,.0082,kind=none,w=only('hips'));return p.add(lambda P:box(P,c+V(0,-.047,.010),V(.048,.003,.0035),.001),METAL,60,.0052,kind=none,w=only('hips'))
  for x,r,s in((-.150,V(.022,.034,.044),CLOTH),(.150,V(.022,.034,.044),CLOTH)):hang(V(x*1.28,-.01,.640),r,.010,s,300)
  p.add(lambda P:np.minimum(rod(P,V(-.196,-.02,.67),V(-.196,-.02,.745),.007,.007),box(P,V(-.196,-.02,.752),V(.010,.026,.010),.003)),METAL,200,.0058,kind=none,w=only('hips'));return p.add(lambda P:rod(P,V(.196,-.02,.66),V(.196,-.03,.750),.009,.008),THIRD,120,.0060,kind=none,w=only('hips'))
 if k in('x_camera','x_binoculars'):
  c=chain(p,.200,.0062,TRIM,o=.027,wide=.086)+V(0,-.022,-.016)
  if k=='x_camera':p.add(lambda P:np.minimum(box(P,c,V(.048,.018,.031),.007),box(P,c+V(0,0,.034),V(.018,.014,.010),.004)),CLOTH,420,.0066,kind=none,w=ch_);p.add(lambda P:rod(P,c+V(0,-.018,-.002),c+V(0,-.038,-.002),.0225,.0205),METAL,280,.0060,kind=none,w=ch_);return p.add(lambda P:ell(P,c+V(0,-.052,-.002),V(.0155,.010,.0155)),THIRD,120,.0052,kind=none,w=ch_)
  p.add(lambda P:np.minimum(np.minimum(*[rod(P,c+V(q*.020,.006,.018),c+V(q*.023,-.006,-.030),.0135,.0190) for q in(-1,1)]),rod(P,c+V(-.02,0,0),c+V(.02,0,0),.008,.008)),CLOTH,480,.0062,kind=none,w=ch_);return p.add(lambda P:np.minimum(*[ell(P,c+V(q*.0235,-.008,-.046),V(.016,.016,.006)) for q in(-1,1)]),THIRD,160,.0050,kind=none,w=ch_)
 if k=='x_sash':strap(1,.026,CLOTH);strap(1,.029,METAL) if 0 else None;c=on(S,-.075,.830)[0];return p.add(lambda P:np.minimum.reduce([flower(P-c+V(0,.010,0),.024,8,.006)]),METAL,240,.0055,kind=none)
 if k in('x_suspenders','x_harness'):
  S=bodice(.030,.56,.01,None);p.add(lambda P:smax(np.abs(S(P)-.0)-.0062,smax(np.abs(np.abs(P[:,0])-.064-.036*step(.90,1.08,P[:,2]))-.0100,.700-P[:,2],.003),.003),CLOTH,1300,.0078,kind=none)
  if k=='x_harness':p.add(lambda P:smax(np.abs(S(P)-.0)-.0062,np.abs(P[:,2]-.885)-.012,.003),CLOTH,900,.0080,kind=none)
  return p.add(lambda P:np.minimum(*[box(P,on(S,q*.066,.735)[0]+V(0,-.004,0),V(.0125,.005,.010),.002) for q in(-1,1)]),METAL,120,.0050,kind=none)
 if k=='x_leash':strap(1,.0085,CLOTH);c=V(-.200,-.03,.665);p.add(lambda P:torus(P@turn(0,0,0),c,.034,.0085,0),CLOTH,420,.0066,kind=none,w=only('hips'));return p.add(lambda P:rod(P,c+V(0,0,-.034),c+V(0,-.004,-.070),.0065,.0065),METAL,90,.0052,kind=none,w=only('hips'))
 if k=='x_babysling':
  strap(1,.022,CLOTH);c=V(0,-.150,.850);p.add(lambda P:smax(both(ell(P,c,V(.108,.072,.078)),k=.01),(P[:,2]-.880-.18*np.abs(P[:,0])),.010),CLOTH,1000,.0088,kind=none);p.add(lambda P:np.minimum.reduce([ell(P,c+V(0,-.028,.066),V(.040,.036,.036)),rod(P,c+V(-.024,-.022,.090),c+V(-.034,-.020,.122),.014,.003,(1,.6,1)),rod(P,c+V(.024,-.022,.090),c+V(.034,-.020,.122),.014,.003,(1,.6,1))]),TRIM,560,.0066,kind=none,w=ch_);return p.add(lambda P:np.minimum.reduce([ell(P,c+V(-.014,-.062,.072),V(.0055,.004,.0068)),ell(P,c+V(.014,-.062,.072),V(.0055,.004,.0068)),ell(P,c+V(0,-.065,.060),V(.0048,.004,.0035))]),THIRD,160,.0036,kind=none,w=ch_)
 if k in('x_lifevest','x_reflex'):
  o=.058 if k=='x_lifevest' else .042;V0=bodice(o,.655,.0,None);D=opening(V0,cutout(V0,.655,None,hole('v'),armholes(.074,.166)),.655,lambda z:.006+0*z);p.add(D,CLOTH,2400,.0100);[p.add(lambda P,z=z:smax(np.abs(P[:,2]-z)-.013,smax(V0(P)-.0045,-V0(P)-.012,.002),.003),TRIM if k=='x_lifevest' else INSIDE,620,.0088,kind=none) for z in(.735,.860)];return p.add(lambda P:np.minimum.reduce([box(P,on(V0,0,z)[0]+V(0,-.008,0),V(.017,.007,.010),.003) for z in(.735,.860)]),METAL,160,.0055,kind=none)
 return p
ch_=only('chest')
if __name__=='__main__':
 args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [];part=(int(args[1]),int(args[2])) if args and args[0]=='part' else None;import traceback
 if args and args[0]=='names':print('NAMES',' '.join(B));sys.exit()
 for i,(k,f) in enumerate(B.items()):
  if part and i%part[1]!=part[0] or args and not part and k not in args:continue
  DROP[0]=.026 if k.startswith('g_') else 0.
  try:f(k).build(k)
  except Exception as e:print('Error',k,repr(e),traceback.format_exc().strip().split('\n')[-3][:150])
