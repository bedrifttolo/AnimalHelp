"""The body, and a head whose shape, nose and ears can be changed: every shape is the same net of points in another
place, so eyes, mouth, beard and glasses follow along."""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from form import *
# ------------------------------------------------------------------ body
def torso(P,o=0.):
 """Chest, waist and hips. o makes it larger all the way round, for clothes."""
 return both(ell(P,CHEST+V(0,.006,.022),V(.146+o,.094+o,.132+o)),rod(P,CHEST+V(0,.002,0),SPINE+V(0,.002,-.03),.122+o,.114+o,(1,.76,1)),ell(P,V(0,.004,.665),V(.137+o,.104+o,.092+o)),*[rod(P,V(q*.07,.004,1.035),V(q*.150,.004,1.040),.054+o,.048+o) for q in(-1,1)],k=.045)
def sleeve(P,n,r0,r1,r2,to=1.9,k=.012):
 """Round one arm: radius at the shoulder, the elbow and the wrist. to: 1 is the elbow and 2 the wrist."""
 a,e,f,q=ARM[n];d=smin(rod(P,a,e,r0,r1),rod(P,e,f,r1,r2),.02)
 if to<=1:w=unit(e-a);end=a+(e-a)*to
 else:w=unit(f-e);end=e+(f-e)*(to-1)
 return smax(d,(P-end)@w,k)
def trouser(P,n,r0,r1,r2,to=2.,k=.012):
 t,kn,an,q=LEG[n];d=smin(rod(P,t,kn,r0,r1),rod(P,kn,an,r1,r2),.02);end=t[2]+(kn[2]-t[2])*to if to<=1 else kn[2]+(an[2]-kn[2])*(to-1);return smax(d,end-P[:,2],k)
def arms(P):return np.minimum(*[smin(rod(P,ARM[n][0],ARM[n][1],.046,.0405),rod(P,ARM[n][1],ARM[n][2],.0405,.029),.02) for n in 'RL'])
def legs(P):return np.minimum(*[both(rod(P,LEG[n][0],LEG[n][1],.071,.050),rod(P,LEG[n][1],LEG[n][2],.050,.036),ell(P,LEG[n][1]+V(0,.018,-.075),V(.045,.047,.085)),k=.03) for n in 'RL'])
def hand(P,n):
 a,e,f,q=ARM[n];d=unit(f-e);u=f+d*.052;R=turn(-.28,q*-.24,0);o=both(ell(P,u,V(.0225,.038,.045),R),rod(P,f-d*.012,f+d*.03,.0275,.026),k=.02)
 for i in range(4):
  g=u+V(q*.003,-.0300+i*.0193,-.030);l=(.94,1.06,1.,.82)[i];m=g+V(-q*.005,-.004,-.030*l);t=m+V(-q*.013,-.002,-.023*l);o=smin(o,smin(rod(P,g,m,.0092,.0085),rod(P,m,t,.0085,.0072),.004),.0042)
 t0=u+V(-q*.007,-.030,.014);t1=t0+V(-q*.012,-.025,-.026);return smin(o,smin(rod(P,t0,t1,.0125,.0108),rod(P,t1,t1+V(-q*.004,-.004,-.019),.0108,.0090),.006),.012)
def foot(P,n):
 x=LEG[n][2][0];q=LEG[n][3];o=both(rod(P,LEG[n][2],V(x,.010,.040),.036,.034),ell(P,V(x,.026,.030),V(.032,.036,.030)),rod(P,V(x,.0,.040),V(x+q*.004,-.075,.021),.032,.026,(1.1,1,1)),k=.025)
 for i in range(5):o=smin(o,ell(P,V(x+q*(-.026+i*.0135),-.108+i*i*.0022,.015),V(.0105 if i else .0135,.016,.0125)),.006)
 return smax(o,-P[:,2]+.002,.004)
def neck_(P):return both(rod(P,NECK+V(0,.006,-.075),NECK+V(0,.004,.09),.058,.054),*[rod(P,NECK+V(0,.010,.0),V(q*.10,.006,1.062),.040,.036) for q in(-1,1)],k=.03)
def nude(P):
 o=both(torso(P),arms(P),neck_(P),k=.03);o=smin(o,legs(P),.02)
 for n in 'RL':o=smin(o,hand(P,n),.008);o=smin(o,foot(P,n),.012)
 return o
def _arm(P):
 """Negative where the skin belongs to an arm."""
 arm=np.minimum(*[np.minimum(rod(P,ARM[n][0]+(ARM[n][1]-ARM[n][0])*.12,ARM[n][1],.046,.04),rod(P,ARM[n][1],ARM[n][2]+(ARM[n][2]-ARM[n][1])*.6,.04,.04)) for n in 'RL']);return np.maximum(np.maximum(arm-.03,.150-np.abs(P[:,0])),arm-torso(P)-.012)
def bodykind(P):return np.where(_arm(P)<0,1,np.where(P[:,2]<.575,2,0))
bodykind.borders=(_arm,lambda P:np.where(_arm(P)<0,1.,P[:,2]-.575))
# ------------------------------------------------------------------ head
# The head is measured from pictures: how wide it is on its way from the eyes (0) down to the chin (1), as a share of the
# temples. SLIM is a face that runs in one even line to a small round chin, SQUARE a strong jaw.
DOWN=(0.,.15,.25,.35,.45,.54,.63,.72,.81,.90,.96,1.);SLIM=(1.,1.,.998,.990,.958,.880,.812,.722,.606,.464,.350,.215);SQUARE=(1.,1.,.997,.985,.965,.930,.878,.808,.705,.560,.420,.24)
FRONT=((0.,.15,.30,.42,.52,.61,.69,.78,.86,.94,1.),(-.170,-.173,-.177,-.180,-.183,-.184,-.178,-.174,-.172,-.158,-.126));BACK=((0.,.18,.36,.50,.62,.74,.86,1.),(.208,.202,.182,.146,.096,.034,-.030,-.090))
def eased(x,xs,ys):
 """Read from a table without corners: they would show as stripes on a cheek."""
 k=(tuple(xs),tuple(np.round(ys,6)));d=_eased.get(k)
 if d is None:
  g=np.linspace(-.3,1.3,801);y=np.interp(g,xs,ys);y[g<0]=2*ys[0]-np.interp(-g[g<0],xs,ys);y[g>1]=2*ys[-1]-np.interp(2-g[g>1],xs,ys);w=np.exp(-.5*(np.arange(-90,91)*.002/.050)**2);w/=w.sum();y=np.convolve(np.pad(y,90,mode='edge'),w,'valid');d=_eased[k]=(g,y)
 return np.interp(x,*d)
_eased={}
FACE=dict(wide=1.,sq=.10,cheek=0.,chin=1.,out=0.,long=1.)
NOSE=dict(w=.0262,tip=.0212,out=.005,z=-.067,wing=.0132,spread=.0268,bridge=.0104,high=.0,hump=0.,up=0.,flat=1.)
# sq: from slim (0) to square (1). cheek: how much the cheeks stand out. chin: its width. out: how far forward it is.
FACES=[('Oval','Owalna','Oval',{}),('Rund','Okrągła','Round',dict(sq=.70,cheek=.030,long=.94,chin=1.10)),('Hjerte','Serce','Heart',dict(sq=-.02,cheek=.030,chin=.90)),
 ('Firkantet','Kwadratowa','Square',dict(sq=.95,chin=1.22)),('Lang','Podłużna','Long',dict(sq=.20,long=1.09)),('Diamant','Diament','Diamond',dict(sq=.04,cheek=.045,chin=.92,long=1.02)),
 ('Myk','Miękka','Soft',dict(sq=.42,cheek=.018,long=.97)),('Bred kjeve','Szeroka szczęka','Wide jaw',dict(sq=1.12,cheek=.010,chin=1.18)),('Spiss hake','Szpiczasty podbródek','Pointed chin',dict(sq=-.06,chin=.78,long=1.05)),
 ('Sterk hake','Mocny podbródek','Strong chin',dict(sq=.55,chin=1.32,out=.008,long=1.02)),('Smal','Wąska','Narrow',dict(wide=.94,sq=.10)),('Runde kinn','Pucołowata','Chubby',dict(sq=.66,cheek=.060,long=.95,chin=1.12))]
NOSES=[('Rett','Prosty','Straight',{}),('Knapp','Guziczek','Button',dict(tip=0.026,w=0.0256,z=-0.0640,up=.006,high=-.006)),('Liten','Mały','Small',dict(tip=0.0173,w=0.0176,wing=0.0103,spread=0.0187,out=-0.002,z=-0.0660)),('Bred','Szeroki','Wide',dict(w=0.0320,tip=0.0237,wing=0.0178,spread=0.0375,bridge=0.0127,high=-.004)),
 ('Lang','Długi','Long',dict(z=-0.0860,out=0.008,tip=0.0219)),('Rund','Okrągły','Round',dict(tip=0.0323,w=0.0320,wing=0.0151,spread=0.031,out=0.006)),('Spiss','Spiczasty','Pointed',dict(tip=0.0168,w=0.0171,out=0.016,wing=0.0108,spread=0.0213)),('Oppstopper','Zadarty','Turned up',dict(tip=0.0208,w=0.0211,z=-0.0580,up=.012,out=0.008,high=-.008)),
 ('Krum','Garbaty','Curved',dict(hump=.012,z=-0.0820,out=0.006,bridge=0.0122)),('Flat','Płaski','Flat',dict(out=-0.003,w=0.0308,wing=0.0167,spread=0.0349,high=-.010,flat=.8)),('Sterk','Mocny','Strong',dict(w=0.0279,tip=0.0272,out=0.01,bridge=0.0151,high=.006,wing=0.0163,spread=0.0304,z=-0.0760)),('Fin','Delikatny','Fine',dict(w=0.0188,tip=0.0191,bridge=0.0078,wing=0.0114,spread=0.0206,z=-0.0740))]
EARS=[('Vanlige','Zwykłe','Ordinary',{}),('Små','Małe','Small',dict(size=.76)),('Store','Duże','Large',dict(size=1.26)),('Utstående','Odstające','Sticking out',dict(out=1.9,size=1.06)),('Alv','Elfie','Elf',dict(tip=.075,size=1.02)),('Lange','Długie','Long',dict(tall=1.32))]
HER=dict(sq=.0,cheek=.006,chin=.94,soft=1.);HERNOSE=dict(w=.0205,tip=.0178,wing=.0108,spread=.0232,bridge=.0074,out=.003,high=-.003,up=.003)
def jawline(F,u):
 a=eased(u,DOWN,np.array(SLIM)+(np.array(SQUARE)-np.array(SLIM))*F['sq'])+F['cheek']*np.exp(-((u-.42)/.17)**2)
 return .186*F['wide']*a
# The eyes lie halfway between the crown and the chin. The head is widest a little higher up.
WIDEZ=.024;EYEZ=-.002;CHINZ=-.214;CROWN=.2065;EYEX=.088
def lowerface(P,F):
 """The whole head as slices: from the eyes up to a broad round crown, and down to the chin, as wide as the outline says and flatter in front than an egg."""
 end=WIDEZ+(CHINZ-WIDEZ)*F['long'];u=np.clip((WIDEZ-P[:,2])/(WIDEZ-end),0,1);a=jawline(F,u);f=eased(u,*FRONT)-F['out']*step(.7,.95,u);b=eased(u,*BACK);c=(f+b)*.5;d=(b-f)*.5
 up=np.clip((P[:,2]-WIDEZ)/CROWN,0,None)*(1-.13*np.clip((c-P[:,1])/d,0,1)**2);g=(np.abs(P[:,0]/a)**2.6+np.abs((P[:,1]-c)/d)**2.4+up**2.7)**(1/2.55);s=(g-1)*np.minimum(np.minimum(a,d),.17)
 s=smax(s,end+.006-P[:,2],.030)
 return smin(s,ell(P,(0,-.124-F['out'],end+.040),V(.063*F['chin'],.052,.040)),.036)
def skull(P,f,n):
 """P in head measures: 0 is the middle of the head, one unit is H metres."""
 F={**FACE,**f};N={**NOSE,**n};o=lowerface(P,F)
 # A soft hollow for each eye, with the ball of the eye rising in it again.
 for q in(-1,1):o=smax(o,-ell(P,(q*(EYEX-.022),-.230,EYEZ+.018),V(.044,.050,.026)),.046);o=smin(o,ell(P,(q*(EYEX+.004),-.114,EYEZ-.014),V(.062,.052,.056)),.032)
 r=.018-.007*F.get('soft',0.);o=smin(o,rod(P,(-.080,-.144,EYEZ+.054),(.080,-.144,EYEZ+.054),r,r),.060)
 z=N['z'];y=-.196-N['out']*.7;a=V(0,-.158-N['high']*.6,EYEZ+.022);m=V(0,-.1730-N['high']*.8-N['hump']*.7,-.012+z*.30);t=V(0,y,z)
 br=smin(rod(P,a,m,N['bridge']*.95,N['bridge']*1.10),rod(P,m,t+V(0,.006,.008),N['bridge']*1.10,N['tip']*.74),.012);tip=ell(P,t+V(0,0,N['up']*.4),V(N['w'],N['tip']*N['flat'],N['tip']*.90))
 wi=np.minimum(*[ell(P,t+V(q*N['spread'],.0150,-.0065-N['up']*.2),V(N['wing'],.0185,N['wing']*.95)) for q in(-1,1)])
 # The wall between the nostrils comes a little lower than the wings.
 wi=np.minimum(wi,ell(P,t+V(0,.0110,-.0165+N['up']*.3),V(.0092,.0165,.0095)))
 # Lips stand a little forward.
 o=smin(o,ell(P,(0,-.146,-.123),V(.066,.0445,.026)),.030);return smin(smin(o,br,.036),both(tip,wi,k=.0095),.017)
def lids():
 """Longitudes and heights of the net: close together where the face is."""
 a=np.concatenate([np.linspace(-pi,-1.25,11)[:-1],np.linspace(-1.25,-.80,7)[:-1],np.linspace(-.80,-.26,15)[:-1],np.linspace(-.26,.26,25)[:-1],np.linspace(.26,.80,15)[:-1],np.linspace(.80,1.25,7)[:-1],np.linspace(1.25,pi,11)[:-1]])
 b=np.concatenate([np.linspace(-1.50,-.95,6)[:-1],np.linspace(-.95,-.42,9)[:-1],np.linspace(-.42,.30,31)[:-1],np.linspace(.30,.62,6)[:-1],np.linspace(.62,1.50,9)]);return a,b
LON,LAT=lids();CORE=V(0,-.02,-.012)
def rays():
 A,B=np.meshgrid(LON,LAT);return np.stack([np.sin(A)*np.cos(B),-np.cos(A)*np.cos(B),np.sin(B)],-1).reshape(-1,3)
def cast(fn,D):
 """From far outside towards the middle until the skin is met."""
 r=np.full(len(D),.42)
 for _ in range(60):r=r-chunk(fn,CORE+D*r[:,None])*.82
 return CORE+D*r[:,None]
def even(A,times=1):
 """A point shares with its neighbours on the net."""
 m,k=len(LON),len(LAT);a=A.reshape(k,m,-1)
 for _ in range(times):b=a.copy();b[1:-1]=.5*a[1:-1]+.125*(np.roll(a,1,1)+np.roll(a,-1,1))[1:-1]+.125*(a[2:]+a[:-2]);a=b
 return a.reshape(A.shape)
def headnet(f={},n={}):
 fn=lambda P:skull(P,f,n);D=rays();P=cast(fn,D);N=unit(even(unit(grad(fn,P,.004)),2));return P,N
def headfaces():
 m,k=len(LON),len(LAT);T=[]
 for i in range(k-1):
  for j in range(m):
   a,b,c,d=i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j;T+=[(a,b,c),(a,c,d)]
 T+=[(0,j+1,j) for j in range(1,m-1)];o=(k-1)*m;T+=[(o,o+j,o+j+1) for j in range(1,m-1)];return np.array(T)
def facechart(P):
 """The face laid flat as it is seen from the front, so that round things are round: how far out, and how high. Eyes and
 mouth are drawn on it. Behind the ears it only runs on, so that nothing of the face can turn up there."""
 return np.stack([.4725*np.arctan2(P[:,0],.35-np.minimum(P[:,1],.34))+np.sign(P[:,0])*np.maximum(0,P[:,1]+.02)*1.8,P[:,2]],1)
def roundchart(P):
 """The same, but rolled out from a cylinder. Beards are measured in it."""
 return np.stack([np.arctan2(P[:,0],-(P[:,1]+.02))*.185,P[:,2]],1)
def ear(P,q=1):
 """One ear, in its own measures: a rim, a hollow and a lobe."""
 o=ell(P,(0,0,0),V(.0135,.034,.048));lobe=ell(P,(-.001,-.010,-.036),V(.011,.0165,.0165));rim=torus((P*V(1,1,.72)),(.006,0,.003),.0265,.0075,0);o=both(o,lobe,rim,k=.010);o=smax(o,-ell(P,(.017,-.004,.006),V(.0125,.020,.029)),.008);return smin(o,rod(P,(-.028,.004,-.002),(-.004,.0,0),.020,.017),.012)
def earmesh():
 P,T,N=solid(lambda q:ear(q),.0052,560,((-.055,-.055,-.068),(.04,.055,.068)));return P,T,N
def earat(P,N,q,o):
 k={**dict(size=1.,out=1.,tip=0.,tall=1.),**o};p=P.copy();p[:,2]*=k['tall'];up=np.clip(p[:,2]/.05,0,1.2)**2;p[:,2]+=up*k['tip'];p[:,1]*=1-.55*up*(k['tip']>0);p*=k['size'];R=turn(0,.10+.30*k['out']*.6,0)@turn(0,0,-.32*k['out']-.10);p=p@R.T;n=N@R.T;p=p*V(q,1,1)*V(1,1,1.06)+V(q*.185,.020,-.040);return p,n*V(q,1,1)
def morphs():
 """Every other face, nose and ear as a difference from the first."""
 names=[];out=[];P0,N0=headnet()
 for i,x in enumerate(FACES[1:],1):P,N=headnet(x[3]);names.append('face%d'%i);out.append((P-P0,N-N0))
 for i,x in enumerate(NOSES[1:],1):P,N=headnet({},x[3]);names.append('nose%d'%i);out.append((P-P0,N-N0))
 P,N=headnet(HER,HERNOSE);names.append('her');out.append((P-P0,N-N0));return P0,N0,names,out
_net=None
def net():
 global _net
 if _net is None:_net=morphs()
 return _net
def make_head():
 P0,N0,names,M=net();T=headfaces();m=Mesh();U=facechart(P0);U[P0[:,1]>.014,1]=-.6;world=lambda q:np.minimum(chunk(lambda z:skull((z-HC)/H,{},{})*H,q),neck_(q+V(0,0,.05)));Pw=HC+P0*H;ao=.52+.48*even(shade(Pw,N0,world),5);n=len(P0);empty=len(EARS)-1;zero=(np.zeros_like(P0),np.zeros_like(P0))
 # The seam runs down the back of the head.
 U2=np.stack([np.full(n,4.),np.zeros(n)],1);shapes=[(a*H,b) for a,b in M]+[zero]*empty
 w=only('head')(Pw);low=step(-.150,-.215,P0[:,2])*step(-.09,.02,P0[:,1]);w[:,JOINTS.index('neck')]=0;w[:,JOINTS.index('head')]=1
 F=T.copy();u=U[F][:,:,0];wrap=(u.max(1)-u.min(1))>.6;extra=np.arange(len(LAT))*len(LON);ids={int(v):n+i for i,v in enumerate(extra)}
 for t in np.nonzero(wrap)[0]:
  for c in range(3):
   if int(F[t,c]) in ids and u[t].max()>.3:F[t,c]=ids[int(F[t,c])]
 take=np.concatenate([np.arange(n),extra]);U3=U[take].copy();U3[n:,0]*=-1;m.add(Pw[take],F,N0[take],0,'none',ao[take],w[take],U3,U2[take],morph=[(a[take],b[take]) for a,b in shapes])
 E,ET,EN=earmesh();ec=np.clip(.45+.55*shade(E,EN,lambda q:ear(q)),0,1)
 for q in(-1,1):
  p0,n0=earat(E,EN,q,{});mor=[(np.zeros_like(p0),np.zeros_like(p0))]*len(M)+[((earat(E,EN,q,x[3])[0]-p0)*H,earat(E,EN,q,x[3])[1]-n0) for x in EARS[1:]];uu=np.stack([np.full(len(p0),q*.30),p0[:,2]],1);m.add(HC+p0*H,ET if q>0 else ET[:,::-1],n0,0,'none',ec,only('head')(p0),uu,np.stack([np.full(len(p0),5.),np.zeros(len(p0))],1),morph=mor)
 return m,names+['ear%d'%i for i in range(1,len(EARS))]
def make_body():
 """Hands and feet are small and have fingers and toes, so they get a finer net of their own from the wrist and the ankle."""
 cut=lambda P,n:(P-(ARM[n][2]+unit(ARM[n][2]-ARM[n][1])*.004))@unit(ARM[n][1]-ARM[n][2])
 far=lambda P:np.maximum(*[np.where(P[:,0]*ARM[n][3]>.19,-cut(P,n),-9.) for n in 'RL'])
 trunk=lambda P:smax(smax(nude(P),far(P)-.006,.001),.062-P[:,2],.001)
 m=Mesh();world=lambda q:np.minimum(nude(q),q[:,2])
 def put(f,s,tris,bounds,kind=bodykind):
  P,T,N=solid(f,s,tris,bounds);ao=calm(.42+.58*shade(P,N,world),P,T,5);under=step(1.20,1.10,P[:,2])*step(-.0,-.05,P[:,1])*step(1.02,1.10,P[:,2]);m.add(P,T,N,0,kind,ao*(1-.22*under))
 put(trunk,.0105,4800,((-.42,-.24,.04),(.42,.24,1.24)))
 for n in 'RL':
  q=ARM[n][3];w=ARM[n][2];b=sorted((w[0]-q*.05,w[0]+q*.09));put(lambda P,n=n:smax(nude(P),cut(P,n)-.006,.001),.0046,1250,((b[0]-.02,w[1]-.15,w[2]-.19),(b[1]+.02,w[1]+.07,w[2]+.03)),'arm')
  x=LEG[n][2][0];put(lambda P,n=n:smax(nude(P),P[:,2]-.070,.001),.0056,700,((x-.07,-.16,-.01),(x+.07,.09,.09)),'leg')
 return m
# ------------------------------------------------------------------ beards: skin of the same net, lifted
def sm(x,a,b):return step(a,b,x)
def beards():
 """How high the hair stands at every place of the chart. x: from the nose, z: height. The mouth is at -.100."""
 mouth=lambda x,z,w=.082,h=.0255:step(1.,1.25,np.sqrt((x/w)**2+((z+.1085)/h)**2))
 jaw=lambda x,z,a=.0:step(.100+a,.118+a,x+np.clip(-(z+.02),0,.2)*.95)+step(-.128-a,-.142-a,z)
 lip=lambda x,z,w=.050,h=.010,at=-.0755,wider=1.50:step(1.2,.75,np.sqrt((x/w/wider)**2+((z-at+x*x*2.2)/h)**2))
 # Low over the cheek, and only up to the ear as a narrow strip in front of it.
 cheek=lambda x:np.clip(-.098+(x-.115)*.60,-.098,-.060)+step(.185,.228,x)*.080
 under=lambda x,z:step(.010,-.008,z-cheek(x))*step(.268,.240,x)
 full=lambda x,z:np.clip(jaw(x,z,-.022),0,1)*under(x,z)
 return {
 'stubble':lambda x,z:(np.clip(full(x,z)*mouth(x,z)+lip(x,z,.060,.013),0,1)*.0022,0),
 'beard':lambda x,z:(np.clip(full(x,z)*mouth(x,z)+lip(x,z,.060,.013),0,1)*.013,.012),
 'boxed':lambda x,z:(np.clip(np.clip(jaw(x,z,.004),0,1)*under(x,z)*mouth(x,z)+lip(x,z,.062,.011),0,1)*.008,.004),
 'goatee':lambda x,z:(np.clip(step(.064,.050,x)*step(-.118,-.130,z)*mouth(x,z,.040,.022)+lip(x,z,.054,.011)+step(.012,.0,np.abs(x-.053))*step(-.075,-.085,z)*step(-.150,-.140,z),0,1)*.010,.010),
 'chin':lambda x,z:(step(.040,.026,x)*step(-.130,-.140,z)*.012,.014),
 'soul':lambda x,z:(step(1.15,.6,np.sqrt((x/(.0125-.25*np.clip(-z-.137,0,.02)))**2+((z+.138)/.015)**2))*.007,0),
 'mustache':lambda x,z:(lip(x,z,.060,.0135,-.0745)*.012,0),
 'pencil':lambda x,z:(lip(x,z,.054,.0072,-.0765)*.0055,0),
 'handlebar':lambda x,z:(np.clip(lip(x,z,.050,.0125,-.0740)+step(1.25,.75,np.abs(z-(-.0845+np.clip((x-.046)/.050,0,1.2)**2.4*.030))/(.0100-.0062*np.clip((x-.05)/.046,0,1)))*step(.036,.050,x)*step(.100,.094,x),0,1)*.012,0),
 'walrus':lambda x,z:(step(1.2,.8,np.sqrt((x/.094)**2+((z+.0795+x*x*3.6)/(.0185-.05*x))**2))*.015,0),
 'horseshoe':lambda x,z:(np.clip(lip(x,z,.060,.012)+step(.015,.008,np.abs(x-.058))*step(-.070,-.085,z)*step(-.178,-.166,z),0,1)*.010,.002),
 'strap':lambda x,z:(np.clip(jaw(x,z,.028),0,1)*under(x,z+.012)*.006,0),
 'sideburns':lambda x,z:(step(.186,.206,x+.10*np.clip(-z-.02,0,.1))*step(.262,.240,x)*step(.070,.0,z)*step(-.016,.012,z+.074-(x-.215)*.55)*.006,0),
 'mutton':lambda x,z:(np.clip(full(x,z)*mouth(x,z,.080,.024)*step(.058,.080,x)+lip(x,z,.066,.0130),0,1)*.013,.0),
 'long':lambda x,z:(np.clip(full(x,z)*mouth(x,z)+lip(x,z,.062,.0145),0,1)*.016,.060),
 'wizard':lambda x,z:(np.clip(full(x,z)*mouth(x,z)+lip(x,z,.064,.016),0,1)*.018,.150),
 'braid':lambda x,z:(np.clip(full(x,z)*mouth(x,z)+lip(x,z,.062,.0145),0,1)*.013,.022)}
SHORT=('boxed','strap','goatee','beard','pencil','soul','sideburns') # skin shows between the hairs at the edges
def finer(P,N,T,Q,times=1):
 """Every triangle in four, so that an edge drawn across the net comes out even."""
 for _ in range(times):
  E=np.sort(np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]),1);e,inv=np.unique(E,axis=0,return_inverse=True);inv=inv.reshape(3,-1);n=len(P);half=lambda A:np.concatenate([A,(A[e[:,0]]+A[e[:,1]])/2]);d=P[e[:,1]]-P[e[:,0]];bend=((N[e[:,0]]-N[e[:,1]])*d).sum(1)[:,None]/8;P=half(P);P[n:]+=0*bend;m=unit(N[e[:,0]]+N[e[:,1]]);P[n:]+=m*np.clip(-bend,-.004,.004);N=np.concatenate([N,m]);Q=[(half(a),half(b)) for a,b in Q];a,b,c=T.T;x,y,z=inv+n;T=np.concatenate([np.stack([a,x,z],1),np.stack([x,b,y],1),np.stack([z,y,c],1),np.stack([x,y,z],1)])
 return P,N,T,Q
def make_beard(kind):
 """Cut out of the face net, a little finer, and pushed out from the skin."""
 P0,N0,names,M=net();T=headfaces();same=beards()[kind];U=roundchart(P0);thin=kind in('pencil','handlebar','soul','mustache','walrus');T=T[(np.abs(U[T][:,:,0]).max(1)<(.13 if thin else .30))&(U[T][:,:,1].min(1)<.10)&(U[T][:,:,1].max(1)>(-.17 if thin else -9))];P0,N0,T,M=finer(P0,N0,T,M,3 if kind in('pencil','soul') else 2 if thin else 1);U=roundchart(P0);fn=lambda x,z:same(x,z+.020*step(.02,-.06,z));h,drop=fn(np.abs(U[:,0]),U[:,1]);near=h>1e-5;keep=near[T].any(1)&(U[T][:,:,0].max(1)-U[T][:,:,0].min(1)<.3);T=T[keep]
 # Triangles that cross the edge of the beard are cut there, so its outline is a clean line.
 P,N,F,Q=P0,N0,T,[(a,b) for a,b in M];g=h-np.max(h)*(.18+(.30 if kind not in('pencil','handlebar') else .06)*np.clip(noise(np.stack([U[:,0]+U[:,1]*.35,U[:,1]*.22,0*U[:,0]],1),165,5)-.42,-.3,.5));s=g[F]>0;whole_=F[s.all(1)];new=[];made={};E=[]
 def cross(a,b):
  k=(min(a,b),max(a,b))
  if k not in made:made[k]=len(P0)+len(E);E.append((a,b,g[a]/(g[a]-g[b])))
  return made[k]
 for tri,sg in zip(F[s.any(1)&~s.all(1)],s[s.any(1)&~s.all(1)]):
  k=int(np.argmax(sg)) if sg.sum()==1 else int(np.argmin(sg));a,b,c=np.roll(tri,-k)
  if sg.sum()==1:new.append((a,cross(a,b),cross(a,c)))
  else:x=cross(b,a);y=cross(c,a);new+=[(x,b,c),(x,c,y)]
 if E:
  ia,ib,w=np.array([e[0] for e in E]),np.array([e[1] for e in E]),np.array([e[2] for e in E])[:,None];cut=lambda A:np.concatenate([A,A[ia]*(1-w)+A[ib]*w]);P,N=cut(P),unit(cut(N));Q=[(cut(a),cut(b)) for a,b in Q]
 F=np.concatenate([whole_,np.array(new,int).reshape(-1,3)])
 U=roundchart(P);ax=np.abs(U[:,0]);h,drop=fn(ax,U[:,1]);h=np.maximum(h,np.max(h)*.18);used=np.unique(F);re=np.full(len(P),-1);re[used]=np.arange(len(used));F=re[F];P,N,h,U,ax=P[used],N[used],h[used],U[used],ax[used];Q=[(a[used],b[used]) for a,b in Q]
 tuft=noise(np.stack([U[:,0],U[:,1]*.25,0*ax],1),105,3)-.5;lift=(h-np.max(h)*.18*1.3)*(1+.45*tuft);p=P+N*lift[:,None]
 # Long beards hang from the chin.
 hang=step(-.158,-.214,U[:,1])*step(.150,.02,ax)*step(.06,-.09,P[:,1]);p[:,2]-=drop*hang*(1+.30*tuft);p[:,1]-=drop*hang*.10
 if drop>.05:p[:,0]*=1-hang*np.clip(drop*3.2,0,.5)*step(-.19,-.33,p[:,2])
 n=N.copy();A=np.cross(p[F[:,1]]-p[F[:,0]],p[F[:,2]]-p[F[:,0]]);acc=np.zeros_like(p)
 for c in range(3):np.add.at(acc,F[:,c],A)
 acc=unit(acc);acc*=np.sign((acc*N).sum(1))[:,None];n=unit(acc*.75+N*.35);m=Mesh();along=np.clip((.02-p[:,2])/.25,0,1);uv=np.stack([U[:,0]*9,along],1);ao=np.clip(.62+.38*step(0,.5,h/np.max(h))+.25*tuft,0,1);m.add(HC+p*H,F,n,0,'none',ao,only('head')(p),uv,np.stack([np.full(len(p),6.),np.zeros(len(p))],1),colour=np.stack([np.full(len(p),(4 if kind in SHORT else 0)/8+.0001),ao,np.full(len(p),.5),1-step(.20,.75,h/np.max(h))],1),morph=[(a*H,b) for a,b in Q[:11]+Q[-1:]]);return m,names[:11]+names[-1:]
if __name__=='__main__':
 args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [];h,shapes=make_head();write('figure',{'body':(make_body(),None),'skull':(h,shapes)})
 if 'only' not in args:
  for k in beards():m,s=make_beard(k);write('x_'+k,{'x_'+k:(m,s)},bare=True)
