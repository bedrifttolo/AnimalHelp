"""All the clothes, one function each. The name is the same as in shapes.py."""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from tailor import *
W={}
def piece(*names):
 def w(f):
  for n in names:W[n]=f
  return f
 return w
A=lambda k:SH.S[k]['arm'];LZ=lambda k:legz(SH.S[k]['leg'][1])
# ------------------------------------------------ simple tops
def simple(k,o=.016,low=.600,neck='crew',band=True,cuff=.012,r=(.066,.060,.052),slack=0.,flare=.006,hemband=0,shoulder=0.,cuffslot=TRIM,crease=.0045,collar_=0.):
 a=A(k);p=Piece();S=bodice(o,low,flare,a or None,r,slack,crease,shoulder);h=hole(neck);D=cutout(S,low,a or None,h,None if a else armholes());p.add(D,CLOTH,2700)
 if band and neck!='straps':neckband(p,S,h,.0095)
 if a and cuff:cuffs(p,S,a,cuff,cuffslot)
 if hemband:hem(p,S,low,hemband)
 return p,S,h,D
@piece('tee')
def _(k):return simple(k,cuff=0)[0]
@piece('loosetee')
def _(k):return simple(k,.022,.565,cuff=0,r=(.078,.076,.07),slack=.010,shoulder=.006)[0]
@piece('longsleeve','henley')
def _(k):
 p,S,h,D=simple(k,cuff=.010,r=(.062,.053,.042))
 if k=='henley':patch(p,S,0,1.025,.014,.042,TRIM,.0035,.004);buttons(p,S,[1.050,1.028,1.006],r=.0062)
 return p
@piece('raglan')
def _(k):
 a=A(k);p=Piece();S=bodice(.016,.600,.006,a,(.064,.055,.045));h=hole('crew');D=cutout(S,.600,a,h);cut=lambda P:(np.abs(P[:,0])-(.075+(1.10-P[:,2])*.42))*.92;p.add(lambda P:smax(D(P),cut(P),.002),CLOTH,2000);p.add(lambda P:smax(D(P),-cut(P),.002),TRIM,1700);neckband(p,S,h,.010);return p
@piece('vneck')
def _(k):return simple(k,neck='v',cuff=0)[0]
@piece('polo')
def _(k):
 p,S,h,D=simple(k,band=False,cuff=.012);patch(p,S,0,1.020,.015,.050,CLOTH,.0035,.004);buttons(p,S,[1.045,1.015,.988],r=.0062);return collar(p,TRIM,(.074,.108),(1.128,1.074),.30)
def shirting(k,low=.585,**q):
 p,S,h,D=simple(k,.017,low,band=False,**q);p.add(lambda P:smax(np.abs(P[:,0])-.015,smax(smax(S(P)-.003,-S(P)-.012,.002),smax(P[:,1],smax(low+.004-P[:,2],P[:,2]-1.09,.002),.002),.002),.002),CLOTH,300,.0075,kind=topkind);buttons(p,S,[1.030,.965,.900,.835,.770,.705,.640]);return p,S
@piece('shirt')
def _(k):p,S=shirting(k,r=(.064,.056,.046),cuff=.026,cuffslot=TRIM);return collar(patch(p,S,.068,.965,.026,.030),TRIM,point=.42)
@piece('camp')
def _(k):p,S=shirting(k,cuff=.010,r=(.074,.070,.06),slack=.006);return collar(patch(p,S,.068,.960,.027,.031,CLOTH),CLOTH,(.074,.122),(1.122,1.062),.42,gap=.018,open_=.62)
@piece('blouse')
def _(k):
 p=Piece();a=A(k);puffs=lambda P:np.minimum(*[ell(P,ARM[n][0]+(ARM[n][1]-ARM[n][0])*.36,V(.082,.078,.092)) for n in 'RL']);S=S0=bodice(.016,.600,.008,a,(.074,.080,.07),puffs=puffs);h=hole('crew');p.add(cutout(S,.600,a,h),CLOTH,2900);[p.add(lambda P,c=plane(n,a),n=n:smax(np.abs(c(P)+.004)-.010,smax(rod(P,ARM[n][0],ARM[n][1],.058,.054),-rod(P,ARM[n][0],ARM[n][1],.046,.042),.002),.003),TRIM,240,.0080,kind=none) for n in 'RL'];collar(p,TRIM,(.074,.116),(1.122,1.072),.10,gap=.004,open_=.16);return buttons(p,S,[1.02,.97,.92],r=.0065)
@piece('puff')
def _(k):
 p=Piece();a=A(k);puffs=lambda P:np.minimum(*[ell(P,ARM[n][0]+(ARM[n][1]-ARM[n][0])*.30+V(0,0,.012),V(.090,.086,.094)) for n in 'RL'])+.0035*np.sin(np.arctan2(P[:,1],np.abs(P[:,0])-.19)*14);S=S0=bodice(.014,.600,.004,a,(.070,.074,.07),puffs=puffs);h=hole('square');p.add(cutout(S,.600,a,h),CLOTH,3200);[p.add(lambda P,c=plane(n,a),n=n:smax(np.abs(c(P)+.004)-.010,smax(rod(P,ARM[n][0],ARM[n][1],.056,.052),-rod(P,ARM[n][0],ARM[n][1],.045,.041),.002),.003),TRIM,240,.0080,kind=none) for n in 'RL'];return neckband(p,S,h,.007)
@piece('tank')
def _(k):p,S,h,D=simple(k,neck='scoop');p.add(ring(S,lambda P:-armholes()(P),.007,.003),TRIM,420,.0085);return p
@piece('vest','basket')
def _(k):
 b=k=='basket';p=Piece();S=bodice(.024 if b else .016,.560 if b else .600,.012 if b else .005,None,slack=.012 if b else 0);h=hole('v' if b else 'crew');ah=armholes(.070 if b else .058);p.add(cutout(S,.560 if b else .600,None,h,ah),CLOTH,2500);neckband(p,S,h,.010);p.add(ring(S,lambda P:-ah(P),.009,.0032),TRIM,460,.0085)
 if b:p.add(lambda P:smax(np.abs(np.abs(P[:,1]-.004)-.0)-.022,smax(smax(S(P)-.0028,-S(P)-.01,.002),smax(.566-P[:,2],P[:,2]-.93,.002),.002),.003),TRIM,500,.0095)
 return p
@piece('sweater','vsweater','sweatshirt','knitvest')
def _(k):
 sw=k=='sweatshirt';o=.025;p,S,h,D=simple(k,o,.600,'v' if k in('vsweater','knitvest') else 'crew',cuff=.026,hemband=.026,r=(.073,.066,.054),slack=.004,crease=.0060)
 if k=='knitvest':
  p=Piece();a=A(k);U=bodice(.014,.62,.0,a,(.060,.052,.043));hc=hole('crew');p.add(cutout(U,.62,a,hc),INSIDE,2200);cuffs(p,U,a,.020,INSIDE);S=bodice(.026,.600,.004,None);p.add(cutout(S,.600,None,hole('v'),armholes(.060,.168)),CLOTH,2300);neckband(p,S,hole('v'),.010);hem(p,S,.600,.022);p.add(ring(S,lambda P:-armholes(.060,.168)(P),.009,.0035),TRIM,460,.0085);collar(p,INSIDE,(.074,.110),(1.128,1.074),.34)
 return p
@piece('turtle','cowl')
def _(k):
 p,S,h,D=simple(k,.018 if k=='turtle' else .023,.600,cuff=.018,band=False,r=(.063,.055,.045),hemband=.014)
 if k=='turtle':p.add(lambda P:smax(np.abs(rod(P,V(0,.002,1.06),V(0,.0,1.20),.074,.069))-.0095,np.abs(P[:,2]-1.108)-.034,.012)+.0012*np.cos(np.arctan2(P[:,0],P[:,1])*44),TRIM,1100,.0072,kind=none)
 else:p.add(lambda P:np.minimum(torus((P-V(0,-.008,1.088))@turn(.16,0,0),(0,0,0),.086,.026),torus((P-V(0,-.030,1.062))@turn(.34,0,0),(0,0,0),.096,.022))+.006*(noise(P*V(1,1,2),20,8)-.5),CLOTH,1300,.0088,kind=none)
 return p
@piece('hoodie')
def _(k):
 p,S,h,D=simple(k,.027,.590,cuff=.026,hemband=.026,band=False,r=(.075,.069,.056),slack=.005,crease=.006);patch(p,S,0,.690,.092,.052,CLOTH,.0075,.022,tris=300);hood(p);return strings(p,S)
@piece('jersey')
def _(k):p,S,h,D=simple(k,.022,.565,'v',cuff=.012,r=(.076,.074,.07),slack=.008);p.add(lambda P:smax(np.abs(P[:,1]-.004)-.018,smax(smax(S(P)-.0028,-S(P)-.01,.002),smax(.570-P[:,2],P[:,2]-.95,.002),.002),.003),TRIM,500,.0095);return p
@piece('scrubs')
def _(k):p,S,h,D=simple(k,.022,.560,'v',cuff=.010,r=(.074,.074,.07),slack=.006);patch(p,S,-.066,.965,.030,.034,CLOTH);patch(p,S,-.075,.665,.040,.044,CLOTH);return patch(p,S,.075,.665,.040,.044,CLOTH)
@piece('wrap','kimono')
def _(k):
 kim=k=='kimono';p,S,h,D=simple(k,.018,.590 if not kim else .56,'wrap',cuff=.014,r=(.080,.100,.115) if kim else (.066,.062,.062),band=False,slack=.004 if kim else 0);p.add(lambda P:smax(np.abs((P[:,0]+.006)*.90-(P[:,2]-.955)*.46*np.sign(P[:,0]+.006)*np.sign(P[:,0]+.006)*1.)-.012,smax(smax(S(P)-.0055,-S(P)-.010,.002),smax(P[:,1]+.01,.80-P[:,2],.004),.003),.003),TRIM,420,.0080,kind=none);p.add(lambda P:smax(np.abs((P[:,0]+.006)*.90+(P[:,2]-.955)*.46)-.012,smax(smax(S(P)-.0045,-S(P)-.010,.002),smax(P[:,1]+.01,.955-P[:,2],.004),.003),.003),TRIM,260,.0080,kind=none);p.add(ring(S,lambda P:-ell(P,*HOLE['crew']),.012,.006),TRIM,300,.0085,kind=none);return belt(p,S,.79,TRIM,.024 if kim else .012,.007,False)
@piece('peplum','tunic','ruffle')
def _(k):
 a=A(k);p=Piece();r=(.066,.062,.056);S=bodice(.014,.70,.0,a,r);h=hole('scoop' if k=='ruffle' else 'crew');p.add(cutout(S,.735,a,h),CLOTH,2200);neckband(p,S,h,.008);cuffs(p,S,a,.010)
 low=.50 if k=='tunic' else .575;skirtpiece(p,.770,low,.138,.215 if k!='tunic' else .230,waist=.014,wave=.010,waves=9,tris=1700,follow=.35)
 if k=='ruffle':
  for i,z in enumerate((.985,.930,.875)):p.add(lambda P,z=z:smax(np.abs(S(P)-.012-.30*np.maximum(0,z+.030-P[:,2])-.005*np.sin(np.arctan2(P[:,0],-P[:,1])*22))-.0080,smax(z-P[:,2],P[:,2]-z-.034,.003),.003),TRIM if i%2 else CLOTH,1100,.0080,kind=none)
 return p
# ------------------------------------------------ dresses: a bodice and a skirt
def dress(k,o=.013,neck='crew',r0=.136,r1=.24,waistz=.775,tris=2700,r=(.064,.058,.052),cuff=.010,**q):
 a=A(k);p=Piece();S=bodice(o,.70,0.,a or None,r);h=hole(neck);p.add(cutout(S,waistz-.035,a or None,h,None if a else armholes(.060)),CLOTH,2600);neckband(p,S,h,.008)
 if a and cuff:cuffs(p,S,a,cuff)
 skirtpiece(p,waistz,LZ(k),r0,r1,tris=tris,**q);return p,S
@piece('teedress','sweaterdress')
def _(k):
 b=k!='teedress';p=Piece();a=A(k);lo=LZ(k);C=cone(.80,lo,.150,.188);G=S=bodice(.024 if b else .020,.60,.012,a,(.072,.066,.054) if b else (.074,.070,.06),slack=.006,wide=lambda P:smax(C(P),P[:,2]-.80,.02));h=hole('crew');w=lambda P,z=skirt(.64,lo,.55):np.where(((topkind(P)==1))[:,None],weights(P),z(P));p.add(cutout(G,lo,a,h),CLOTH,3600,w=w);neckband(p,S,h,.012);cuffs(p,S,a,.024 if b else .008)
 if b:p.add(ring(lambda P:np.minimum(C(P),S.trunk(P)),lambda P:lo-P[:,2],.020,.0040),TRIM,560,.010,kind=none,w=skirt(.64,lo,.55))
 return p
@piece('sundress')
def _(k):return dress(k,neck='square',r1=.265,wave=.010,waves=8)[0]
@piece('skater')
def _(k):return dress(k,neck='scoop',r1=.275,wave=.014,waves=7)[0]
@piece('shirtdress')
def _(k):p,S=dress(k,r1=.225,wave=.006,cuff=.018);buttons(p,S,[1.03,.975,.92,.865,.81]);C=cone(.775,LZ(k),.136,.225,wave=.006);buttons(p,C,[.70,.64,.58,.52]);return collar(p,TRIM,point=.36)
@piece('princess')
def _(k):
 p=Piece();a=A(k);puffs=lambda P:np.minimum(*[ell(P,ARM[n][0]+(ARM[n][1]-ARM[n][0])*.26+V(0,0,.010),V(.092,.088,.088)) for n in 'RL'])+.0035*np.sin(np.arctan2(P[:,1],np.abs(P[:,0])-.19)*14);S=S0=bodice(.012,.70,0.,a,(.070,.074,.07),puffs=puffs);h=hole('square');p.add(cutout(S,.745,a,h),CLOTH,2600);neckband(p,S,h,.007,METAL);skirtpiece(p,.785,LZ(k),.132,.385,tris=3600,curve_=.62,wave=.018,waves=11,follow=.35);q=skirt(.66,LZ(k),.35);C=cone(.785,LZ(k)+.05,.142,.392,curve_=.62,wave=.018,waves=11);lo=LZ(k);weave(p,coneR(.132,.385,curve_=.62,wave=.018,waves=11),.785,lo,TRIM,.35,132,9,.007,t0=.01,hemline=lambda ph:.785+(.785-lo)*-(.50-.14*np.cos(ph*6)));return p
@piece('gown','maxi')
def _(k):g=k=='gown';return dress(k,neck='scoop' if g else 'v',r1=.31 if g else .235,tris=3600,curve_=1.5 if g else 1.1,wave=.014,waves=8,follow=.45)[0]
@piece('partydress')
def _(k):return dress(k,neck='boat',r1=.29,pleats=18,deep=.018,tris=4600,curve_=.8)[0]
@piece('tutudress')
def _(k):
 p,S=dress(k,neck='scoop',r1=.30,curve_=.6,wave=.012,waves=13,tris=2800)
 for i in(1,2):skirtpiece(p,.765,LZ(k)-.022*i,.128,.30-.026*i,TRIM,2000,waist=0,curve_=.6,wave=.014,waves=13+2*i)
 return p
@piece('pinafore')
def _(k):
 a=A(k);p=Piece();U=bodice(.013,.70,0.,a,(.062,.054,.044));p.add(cutout(U,.70,a,hole('crew')),INSIDE,2300);cuffs(p,U,a,.016,INSIDE);S=bodice(.021,.70,0.,None);front=lambda P:box(P,V(0,0,.865),V(.092,.30,.105),.02);straps=lambda P:np.abs(np.abs(P[:,0])-.072)-.018;p.add(lambda P:smax(smax(np.abs(S(P)-.002)-.005,smin(front(P),smax(straps(P),.90-P[:,2],.004),.012),.003),.745-P[:,2],.003),CLOTH,1700,.0085);buttons(p,S,[.952],-.072,.011);buttons(p,S,[.952],.072,.011);skirtpiece(p,.775,LZ(k),.141,.255,pleats=0,wave=.012,waves=8);return collar(p,INSIDE,(.074,.112),(1.124,1.076),.08,gap=.004,open_=.18)
@piece('bunad')
def _(k):
 a=A(k);p=Piece();U=bodice(.014,.70,0.,a,(.072,.072,.056));p.add(cutout(U,.70,a,hole('crew')),INSIDE,2400);cuffs(p,U,a,.020,INSIDE);S=bodice(.022,.70,0.,None);D=cutout(S,.745,None,hole('square'),armholes(.066,.160));p.add(D,CLOTH,2000);neckband(p,S,hole('square'),.012);p.add(ring(S,lambda P:-armholes(.066,.160)(P),.008,.003),TRIM,380,.0085);buttons(p,S,[.99,.955,.92,.885,.85],-.020,.0068);buttons(p,S,[.99,.955,.92,.885,.85],.020,.0068);buttons(p,U,[1.055],0,.015);skirtpiece(p,.785,LZ(k),.141,.300,tris=3400,curve_=.85,wave=.010,waves=12,follow=.45);C=cone(.785,LZ(k),.141,.300,curve_=.85,wave=.010,waves=12);R=coneR(.141,.300,curve_=.85,wave=.010,waves=12);weave(p,R,.785,LZ(k),TRIM,.45,96,2,.0035,t0=.86,t1=.955,edge=False);weave(p,R,.785,LZ(k),THIRD,.45,24,9,.010,span=(-.42,.42),t0=.01,t1=.84);return p
@piece('robe')
def _(k):
 a=A(k);p=Piece();S=bodice(.018,.70,0.,a,(.082,.108,.130));D=cutout(S,.745,a,hole('wrap'));p.add(D,CLOTH,2900);cuffs(p,S,a,.018);p.add(lambda P:smax(ring(S,lambda P:-hole('wrap')(P),.014,.0055)(P),smax(np.hypot(P[:,0],P[:,1]*.8)-.135,.80-P[:,2],.004),.004),TRIM,520,.0085,kind=none);skirtpiece(p,.785,LZ(k),.142,.215,tris=3000,waist=.0,follow=.5);C=cone(.785,LZ(k),.142,.215);weave(p,coneR(.142,.215),.785,LZ(k),TRIM,.5,3,9,.004,span=(.22,.38),edge=False);B=S.trunk;return p.add(lambda P:smax(np.abs(P[:,2]-.800)-.034,smax(B(P)-.011,-B(P)-.010,.002),.004),THIRD,520,.0095,kind=none)
# ------------------------------------------------ one-piece suits
def suit(k,o,r,legr,neck='crew',cuff=.012,legcuff=.0,tris=4300):
 a=A(k);p=Piece();T=pants(o,legr,SH.S[k]['leg'][1]);S=bodice(o,.70,0.,a,r,wide=lambda P:T(P)+np.maximum(0,P[:,2]-.80)*1.2);h=hole(neck);cl=lplane(SH.S[k]['leg'][1]);C=cutout(S,lambda P:cl(P),a,h);kind=lambda P:np.where(P[:,2]<.56,np.where(topkind(P)==1,1,2),topkind(P));p.add(C,CLOTH,tris,kind=kind);cuffs(p,S,a,cuff)
 if legcuff:p.add(lambda P:smax(ring(T,cl,legcuff,.0045)(P),np.abs(P[:,0])-.19,.004),TRIM,460,.0095,kind=none)
 return p,S,h
@piece('jumpsuit','playsuit')
def _(k):p,S,h=suit(k,.015,(.068,.064,.056),(.094,.075,.075) if k=='jumpsuit' else (.104,.10,.09),'v',tris=4000);neckband(p,S,h,.008);return belt(p,S,.775,TRIM,.013,.005)
@piece('boiler')
def _(k):p,S,h=suit(k,.021,(.072,.066,.054),(.098,.076,.064),cuff=.022,legcuff=.022);p.add(lambda P:smax(np.abs(P[:,0])-.014,smax(smax(S(P)-.003,-S(P)-.01,.002),smax(P[:,1],smax(.68-P[:,2],P[:,2]-1.09,.002),.002),.002),.002),CLOTH,260,.0080,kind=topkind);buttons(p,S,[1.04,.97,.90,.83,.76]);patch(p,S,.070,.960,.030,.030,CLOTH,flap=True);patch(p,S,-.070,.960,.030,.030,CLOTH,flap=True);belt(p,S,.772,TRIM);return collar(p,CLOTH,point=.40)
@piece('onesie')
def _(k):p,S,h=suit(k,.030,(.078,.072,.060),(.106,.088,.076),cuff=.024,legcuff=.026);zipper(p,S,.70,1.075);hood(p,.012,CLOTH,TRIM);c=V(0,0,0);return p.add(lambda P:smax(np.minimum(*[smax(ell(P,V(q*.060,.105,1.150),V(.026,.014,.036)),-P[:,2]+1.12,.004) for q in(-1,1)]),-9+0*P[:,0],.002),TRIM,360,.0080,kind=none)
@piece('skisuit')
def _(k):p,S,h=suit(k,.028,(.076,.070,.058),(.104,.084,.076),'high',cuff=.022,legcuff=.024);zipper(p,S,.70,1.09);U=bodice(.028,.70,0.,None);p.add(lambda P:smax(np.abs(P[:,2]-.900)-.034,smax(U(P)-.0060,-U(P)-.010,.002),.003),TRIM,560,.0095,kind=topkind);return belt(p,S,.775,THIRD,.013,.005)
# ------------------------------------------------ jackets
def jacket(k,o=.036,low=.585,r=(.084,.076,.064),gap=lambda z:.010+0*z,neck='crew',cuff=.024,hemband=.024,slack=.004,flare=.008,tris=3400,shoulder=.004,crease=.006,bumps=None,cuffslot=TRIM,open_=True,longw=False):
 a=A(k);p=Piece();C=cone(.74,low,.140+o,.165+o+flare);S=bodice(o,low,flare,a or None,r,slack,crease,shoulder,bumps,wide=(lambda P:smax(C(P),P[:,2]-.76,.02)) if low<.52 else None)
 h=hole(neck);D=cutout(S,low,a or None,h,None if a else armholes(.066,.176),wall=.010);F=opening(S,D,low,gap) if open_ else D;sw=skirt(.62,low,.5);w=(lambda P:np.where((topkind(P)==1)[:,None],weights(P),sw(P))) if low<.52 else None;p.add(F,CLOTH,tris,w=w);cutg=(lambda f:lambda P:smax(f(P),-smax(np.abs(P[:,0])-gap(P[:,2]),P[:,1],.004),.003)) if open_ else (lambda f:f)
 if hemband:p.add(cutg(ring(lambda P:np.where(armside(P,1)|armside(P,-1),.2,S(P)),lambda P:low-P[:,2],hemband,.004)),TRIM,560,.010,w=w,kind=none)
 if a and cuff:cuffs(p,S,a,cuff,cuffslot,.004)
 return p,S,h,cutg,w
def edges(p,S,gap,lo,hi=1.09,slot=METAL,wide=.0045,out=.004):return p.add(lambda P:smax(smax(np.abs(np.abs(P[:,0])-gap(P[:,2])-wide+.0022)-wide,smax(S(P)-out,-S(P)-.011,.002),.002),smax(P[:,1],smax(lo-P[:,2],P[:,2]-hi,.002),.002),.002),slot,460,.0062,kind=none)
G1=lambda z:.012+.20*np.maximum(0,z-.93)**1.0*.9
@piece('denim','denimvest')
def _(k):
 g=lambda z:.012+.055*step(.86,1.09,z);p,S,h,c,w=jacket(k,.032,.625,(.080,.070,.058),g,cuff=.018,hemband=.017,cuffslot=CLOTH);[patch(p,S,q*.082,.955,.034,.034,CLOTH,.006,.006,flap=True) for q in(-1,1)];buttons(p,S,[.93,.86,.79,.72,.66],.026,.0075);buttons(p,S,[.975],.082,.006);buttons(p,S,[.975],-.082,.006);return collar(p,CLOTH,(.082,.132),(1.132,1.062),.40,gap=.030,open_=.60,o=.012)
@piece('bomber','varsity')
def _(k):
 g=lambda z:.016+.030*step(.92,1.08,z)
 if k=='bomber':p,S,h,c,w=jacket(k,.040,.610,(.092,.086,.066),g,slack=.008);edges(p,S,g,.655)
 else:
  a=A(k);p,S,h,c,w=jacket(k,.036,.610,(.086,.078,.064),g);p.parts=p.parts[1:];D=opening(S,cutout(S,.610,a,h,wall=.010),.61,g);cut=lambda P:(np.abs(P[:,0])-.150-.25*np.maximum(0,.98-P[:,2]))*.95;arm=lambda P:np.where(topkind(P)==1,-.02,.02);p.add(lambda P:smax(D(P),cut(P),.002),CLOTH,2500);p.add(lambda P:smax(D(P),-cut(P),.002),INSIDE,1900);buttons(p,S,[1.0,.93,.86,.79,.72,.66],.028,.0085)
 p.add(c(ring(S,lambda P:-ell(P,V(0,-.004,1.128),V(.080,.078,.060)),.017,.010)),TRIM,520,.0085,kind=none);[patch(p,S,q*.088,.715,.010,.036,TRIM,.0045,.006) for q in(-1,1)];return p
@piece('puffer','puffvest')
def _(k):
 g=lambda z:.012+.030*step(.95,1.09,z)
 def b(P,arm):
  z=chart(P,'arm')[1] if arm else P[:,2];return -.011*np.abs(np.sin(z*pi/.074))**.75+.006
 p,S,h,c,w=jacket(k,.040,.600,(.090,.084,.070),g,hemband=.012,cuff=.012,crease=.007,bumps=b,tris=4600);edges(p,S,g,.61);p.add(c(lambda P:smax(np.abs(rod(P,V(0,.004,1.03),V(0,.002,1.20),.098,.090))-.016,np.abs(P[:,2]-1.108)-.034,.016)),CLOTH,900,.0088,kind=none);return p
@piece('rain','parka','fleece','track')
def _(k):
 g=(lambda z:.006+.030*step(.99,1.09,z));low=dict(rain=.50,parka=.46,fleece=.600,track=.600)[k];o=dict(rain=.036,parka=.042,fleece=.036,track=.032)[k];p,S,h,c,w=jacket(k,o,low,(.090,.084,.072) if k!='track' else (.080,.070,.058),g,cuff=.014 if k in('rain','parka') else .022,hemband=.0 if k in('rain','parka') else .020,flare=.014)
 if k in('rain','parka'):hood(p,.014,CLOTH,TRIM,fur=k=='parka');[patch(p,S,q*.098,.66,.044,.042,CLOTH,.007,.008,flap=True) for q in(-1,1)];p.add(lambda P:smax(np.abs(P[:,0]-.010)-.020,smax(smax(S(P)-.0055,-S(P)-.010,.002),smax(P[:,1],smax(low+.01-P[:,2],P[:,2]-1.03,.002),.002),.002),.003),CLOTH,340,.0085,kind=topkind);buttons(p,S,[1.0,.92,.84,.76,.68,.60] if k=='rain' else [1.0,.90,.80,.70,.60],.012,.0100)
 else:edges(p,S,g,.61);p.add(c(lambda P:smax(np.abs(rod(P,V(0,.004,1.03),V(0,.002,1.20),.092,.086))-.009,np.abs(P[:,2]-1.106)-.034,.008)),TRIM if k=='track' else CLOTH,620,.0085,kind=none)
 if k=='track':
  for n in 'RL':p.add(lambda P,n=n:smax(smax(np.abs(outer(P,n)[0])-.0115,.02-outer(P,n)[1],.002),smax(smax(S(P)-.0032,-S(P)-.01,.002),smax(plane(n,1.90)(P),.150-np.abs(P[:,0])+9*(P[:,0]*ARM[n][3]<0),.002),.002),.002),TRIM,420,.0085,kind=topkind)
 return p
@piece('blazer','waistcoat','tail')
def _(k):
 g=lambda z:.004+np.maximum(0,z-.80)*.17;low=.555 if k!='waistcoat' else .640
 if k=='waistcoat':p,S,h,c,w=jacket(k,.026,low,(.07,.06,.05),g,'crew',0,0,flare=0.);buttons(p,S,[.80,.755,.71,.67],.010,.0072);[patch(p,S,q*.078,.735,.026,.006,CLOTH,.004,.003) for q in(-1,1)];return lapels(p,S,.80,CLOTH,.030,notch=False)
 p,S,h,c,w=jacket(k,.032,low,(.078,.066,.054),g,cuff=0,hemband=0,flare=.010,shoulder=.010,crease=.0035);lapels(p,S,.775,TRIM if k=='tail' else CLOTH,.050);buttons(p,S,[.765,.700],.012,.0098);[patch(p,S,q*.092,.665,.036,.009,CLOTH,.0062,.004) for q in(-1,1)];patch(p,S,.078,.968,.024,.005,TRIM,.005,.003);[p.add(lambda P,c1=plane(n,A(k)-.10+0),n=n,q=q:smax(ell(P,ARM[n][1]+(ARM[n][2]-ARM[n][1])*.90+V(q*.046,.018,0),V(.008,.008,.008)),0*P[:,0]-1,.001),METAL,40,.0042,kind=none) for n,q in(('R',-1),('L',1))]
 if k=='tail':[weave(p,coneR(.176,.172),.62,.28,CLOTH,.45,14,7,.002,span=v,hemline=lambda ph:.62-.34*np.clip(1.25-.40*np.abs(np.abs(ph)-2.75),0,1)) for v in((1.75,3.10),(-3.10,-1.75))]
 return collar(p,TRIM if k=='tail' else CLOTH,(.082,.118),(1.126,1.074),.02,gap=.050,open_=.40,o=.008)
@piece('coat','labcoat')
def _(k):
 g=lambda z:np.where(z>.88,(z-.88)*.20,(z-.88)*4);p,S,h,c,w=jacket(k,.036 if k=='coat' else .032,.335 if k=='coat' else .40,(.084,.074,.062),g,cuff=.024 if k=='coat' else 0,hemband=0,flare=.020,shoulder=.006,crease=.004,tris=4600,cuffslot=CLOTH);lapels(p,S,.86,CLOTH,.050,top=1.075,notch=False);[patch(p,S,q*.100,.62,.042,.048 if k!='coat' else .012,CLOTH,.0065,.006) for q in(-1,1)]
 if k=='coat':buttons(p,S,[.84,.76,.68,.60],-.034,.0105);buttons(p,S,[.84,.76,.68,.60],.034,.0105);belt(p,S,.765,CLOTH,.016,.0065)
 else:p.add(lambda P:smax(smax(np.abs(P[:,0]+.004)-.019,smax(S(P)-.0045,-S(P)-.008,.002),.002),smax(P[:,1],smax(.408-P[:,2],P[:,2]-.872,.002),.002),.002),CLOTH,420,.0080,w=w);buttons(p,lambda P:S(P)-.0045,[.84,.75,.66,.57,.48],-.004,.0088);patch(p,S,.082,.955,.030,.034,CLOTH);p.add(lambda P:rod(P,V(.075,-.145,.975),V(.075,-.147,1.012),.0045,.0045),THIRD,60,.005,kind=none)
 return collar(p,CLOTH,(.082,.126),(1.130,1.068),.12,gap=.040,open_=.30,o=.014,tris=1000)
@piece('biker')
def _(k):
 g=lambda z:.006+.075*step(.84,1.09,z);p,S,h,c,w=jacket(k,.031,.640,(.078,.068,.055),g,cuff=.012,hemband=0,crease=.005,cuffslot=CLOTH);lapels(p,S,.82,CLOTH,.066,.009,top=1.080);edges(p,S,g,.65,.86);belt(p,S,.660,CLOTH,.011,.0055);[p.add(lambda P,x=x,z=z,t=t:smax(np.abs(rod(P*V(1,0,1),V(x-.028,0,z-t),V(x+.028,0,z+t),.0036,.0036)),0*P[:,0]-1,.001) if 0 else smax(rod(P*V(1,0,1),V(x-.028,0,z-t),V(x+.028,0,z+t),.0040,.0040),smax(smax(S(P)-.0045,-S(P)-.008,.002),P[:,1],.002),.002),METAL,90,.0055,kind=none) for x,z,t in((-.090,.905,.010),(-.085,.730,-.012),(.085,.730,.012))];return collar(p,CLOTH,(.082,.128),(1.128,1.066),.25,gap=.045,open_=.55,o=.010)
@piece('cardigan','longcardigan','openhoodie')
def _(k):
 g=lambda z:.022+.045*step(.86,1.09,z);lo=.600 if k!='longcardigan' else .33;p,S,h,c,w=jacket(k,.032,lo,(.080,.072,.060),g,cuff=.026,hemband=.022 if lo>.5 else 0,crease=.0065);p.add(lambda P:smax(smax(np.abs(np.abs(P[:,0])-g(P[:,2])-.0115)-.013,smax(S(P)-.0045,-S(P)-.014,.002),.003),smax(P[:,1]-.0,smax(lo-P[:,2],P[:,2]-1.10,.002),.002),.003),TRIM if k!='openhoodie' else CLOTH,760,.0085,kind=none,w=w)
 if k=='openhoodie':edges(p,S,g,.61);hood(p,.010);[patch(p,S,q*.090,.690,.044,.046,CLOTH,.0065,.016) for q in(-1,1)];strings(p,S,1.055,.09,TRIM,.052)
 else:buttons(p,S,[.88,.81,.74,.67],.035,.0098);[patch(p,S,q*.096,.68 if lo>.5 else .60,.036,.036,CLOTH,.006,.006) for q in(-1,1)]
 return p
@piece('poncho')
def _(k):
 p=Piece();B=bodice(.046,.60,.0,.7,(.092,.092,.09),crease=0);C=lambda P:smin(B(P)+np.maximum(0,.86-P[:,2]),(np.hypot(P[:,0]*.84,P[:,1]*1.12)-(.095+(1.105-P[:,2])*.62-.30*np.maximum(0,.88-P[:,2])+.008*np.sin(np.arctan2(P[:,0],-P[:,1])*9)*step(1.05,.8,P[:,2])))*.78,.03);low=lambda P:.660+.16*np.abs(P[:,0])-.03*step(.10,0,np.abs(P[:,0]))*(P[:,1]<0);p.add(lambda P:smax(smax(smax(C(P),low(P)-P[:,2],.004),P[:,2]-1.10,.02),-ell(P,V(0,-.006,1.128),V(.082,.078,.060)),.004),CLOTH,3000,.0110,kind=none);p.add(lambda P:smax(np.abs(P[:,2]-low(P)-.016)-.016,smax(C(P)-.004,-C(P)-.016,.002),.003),TRIM,760,.0100,kind=none);p.add(lambda P:torus((P-V(0,-.004,1.098))@turn(.10,0,0),(0,0,0),.086,.018),TRIM,420,.0085,kind=none);return p
# ------------------------------------------------ trousers and shorts
LEGR=dict(slim=(.088,.061,.046),straight=(.094,.072,.062),wide=(.106,.104,.112),flared=(.090,.066,.108),joggers=(.098,.076,.056),cargo=(.100,.082,.068),rolled=(.092,.068,.056),shorts=(.102,.100,.09),longshorts=(.102,.088,.08),bike=(.080,.060,.05),leggings=(.080,.0565,.0425),balloon=(.112,.120,.075),culottes=(.108,.114,.13),sweats=(.100,.082,.066),dungaree=(.100,.080,.070),dungshorts=(.106,.104,.10),ripped=(.090,.066,.053),sidestripe=(.094,.072,.060),sportshorts=(.110,.114,.11),chaps=(.092,.072,.082))
@piece(*LEGR)
def _(k):
 to=SH.S[k]['leg'][1];p=Piece();tight=k in('leggings','bike');S=pants(.013,LEGR[k],to,.0045) if not tight else lambda P:smin(legs(P)-.0075,both(ell(P,V(0,.006,.655),V(.144,.112,.089)),rod(P,V(0,.003,.80),V(0,.004,.665),.127,.140,(1,.77,1)),k=.03),.028);trousers(p,S,to,tris=2600,band=not tight,bandslot=TRIM if k in('joggers','sweats','sportshorts') else CLOTH);cl=lplane(to)
 if k in('joggers','sweats','balloon'):p.add(ring(S,cl,.020,.003),TRIM,460,.0095,kind=none)
 if k in('rolled','longshorts') or k=='ripped' and 0:p.add(ring(S,cl,.020,.006),TRIM,460,.0095,kind=none)
 if k in('cargo',):
  for q in(-1,1):p.add(lambda P,q=q:smax(smax(np.abs(P[:,2]-.430)-.050,np.abs(P[:,1]-.004)-.040,.008),smax(smax(S(P)-.010,-S(P)-.008,.003),.09-P[:,0]*q,.002),.004),CLOTH,240,.0085,kind=none);p.add(lambda P,q=q:smax(smax(np.abs(P[:,2]-.468)-.016,np.abs(P[:,1]-.004)-.043,.005),smax(smax(S(P)-.0135,-S(P)-.008,.003),.09-P[:,0]*q,.002),.003),CLOTH,140,.0080,kind=none)
 if k in('straight','cargo','slim','ripped','dungaree','dungshorts','rolled','shorts'):
  for q in(-1,1):patch(p,S,q*.074,.655,.036,.036,CLOTH,.0032,.006,side=1)
 if k in('straight','slim','cargo','ripped','rolled','shorts','wide','flared'):buttons(p,S,[.728],0,.0078)
 if k in('sidestripe','sportshorts'):p.add(lambda P:smax(np.abs(P[:,1]-.002)-.012,smax(smax(S(P)-.0030,-S(P)-.008,.002),smax(np.maximum(cl(P)+.004,P[:,2]-.715),.11-np.abs(P[:,0]),.002),.002),.003),TRIM,460,.0090,kind=none)
 if k=='chaps':
  for q in(-1,1):p.add(lambda P,q=q:smax(np.abs(P[:,1]-.02)-.004-.026*np.abs(np.sin(P[:,2]*70)),smax(smax(S(P)-.022,-S(P)-.006,.003),smax(np.maximum(cl(P)+.01,P[:,2]-.60),.11-P[:,0]*q,.002),.002),.003),TRIM,700,.0085,kind=none)
 if k in('ripped',):
  for x,z in((-.090,.345),(.080,.420),(.092,.300)):p.add(lambda P,x=x,z=z:smax(smax(np.abs(P[:,0]-x)-.024,np.abs(P[:,2]-z)-.018-.004*np.sin(P[:,0]*300),.004),smax(smax(S(P)-.0026,-S(P)-.008,.002),P[:,1]+.01,.002),.002),INSIDE,120,.0062,kind=none)
 if k in('joggers','sweats'):strings(p,S,.722,.06,TRIM,.014)
 if SH.S[k].get('bib'):bib(p,S)
 return p
def bib(p,S):
 U=bodice(.030,.70,.0,None);p.add(lambda P:smax(smax(np.abs(U(P)-.001)-.0050,np.abs(P[:,0])-.092+.20*np.maximum(0,P[:,2]-.86),.004),smax(smax(P[:,1]-.02,P[:,2]-.955,.004),.725-P[:,2],.004),.004),CLOTH,700,.0085,kind=none);p.add(lambda P:smax(smax(np.abs(U(P)-.001)-.0050,np.abs(np.abs(P[:,0])-.070+.16*np.maximum(0,.95-P[:,2])*(P[:,1]>.02))-.0165,.004),np.where(P[:,1]<.0,.925-P[:,2],.735-P[:,2]),.004),CLOTH,1200,.0085,kind=none);patch(p,U,0,.875,.036,.032,TRIM,.0085,.007);[p.add(lambda P,c=on(U,q*.070,.935)[0]:smax(box(P,c+V(0,-.006,0),V(.013,.004,.013),.003),0*P[:,0]-1,.001),METAL,60,.0048,kind=none) for q in(-1,1)];return p
# ------------------------------------------------ skirts
@piece('aline','pleated','mini','midi','longskirt','tutu','pencil','tiered','wrapskirt','dungdress','denimskirt','bubble','highlow')
def _(k):
 lo=LZ(k);p=Piece();T=.752;q=dict(aline=dict(r1=.245,wave=.006),pleated=dict(r1=.250,pleats=20,deep=.020,tris=5200),mini=dict(r1=.215),midi=dict(r1=.255,wave=.012,waves=9,tris=3000),longskirt=dict(r1=.270,wave=.013,waves=8,tris=3400,follow=.5),tutu=dict(r1=.300,curve_=.55,wave=.012,waves=13),pencil=dict(r1=.172,follow=.8),tiered=dict(r1=.17,tris=500),wrapskirt=dict(r1=.220,wave=.005),dungdress=dict(r1=.240,wave=.005),denimskirt=dict(r1=.196),bubble=dict(r1=.215,curve_=.5,wave=.010,waves=14),highlow=dict(r1=.265,wave=.014,waves=8,tris=3000))[k]
 r1=q.pop('r1')
 if k=='tiered':
  for i in range(3):a=T-(T-lo)*i/3+.010*(i>0);b=T-(T-lo)*(i+1)/3;skirtpiece(p,a,b,.140+.030*i,.186+.036*i,[CLOTH,TRIM,CLOTH][i],1500,waist=.026 if i==0 else 0,wave=.010,waves=12+3*i)
  return p
 if k=='highlow':q['hemline']=lambda P:lo+.13*step(.05,-.15,P[:,1])
 skirtpiece(p,T,lo,.139,r1,**q);S=cone(T,lo,.139,r1)
 if k=='tutu':
  for i in(1,2,3):skirtpiece(p,T-.008,lo-.020*i,.130,.300-.028*i,TRIM if i%2 else CLOTH,1700,waist=0,curve_=.55,wave=.014,waves=13+2*i)
 if k=='bubble':p.add(lambda P:torus(P*V(1,1.13,1),(0,0,lo+.012),r1-.012,.022)+.003*np.sin(np.arctan2(P[:,0],-P[:,1])*14),TRIM,900,.0100,kind=none,w=skirt(.66,lo,.62))
 if k=='wrapskirt':weave(p,coneR(.139,r1,wave=.005),T,lo,TRIM,.62,2,8,.0045,span=(.34,.44),edge=False);c=V(.055,-.152,.735);p.add(lambda P:np.minimum(ell(P,c+V(.022,-.006,.004),V(.024,.009,.014)),np.minimum(ell(P,c+V(-.022,-.006,.004),V(.024,.009,.014)),ell(P,c+V(0,-.010,.002),V(.009,.009,.010)))),TRIM,300,.0060,kind=none)
 if k=='denimskirt':[patch(p,S,x,.665,.034,.030,CLOTH,.0045,.008,w=skirt(.66,lo,.62)) for x in(-.078,.078)];buttons(p,S,[.725,.67,.61,.55],0,.0078)
 if k in('pencil',):belt(p,lambda P:torso(P,.016),.738,TRIM,.012,.005)
 if k=='dungdress':bib(p,S)
 return p
# ------------------------------------------------ socks
@piece('anklesock','sock','kneesock','overknee','tights','legwarmer')
def _(k):
 from figure import foot
 p=Piece();to=SH.S[k]['leg'][0];top=.715 if k=='tights' else legz(to);warm=k=='legwarmer';r=(.0785,.0555,.0415) if not warm else (.10,.066,.060)
 def S(P):
  d=legs(P)-(.0065 if not warm else .020)
  if k=='tights':d=smin(d,both(ell(P,V(0,.006,.655),V(.142,.110,.088)),rod(P,V(0,.003,.80),V(0,.004,.665),.124,.137,(1,.77,1)),k=.03),.02)
  if not warm:d=smin(d,np.minimum(foot(P,'R'),foot(P,'L'))-.0065,.012)
  else:d=d+.004*np.sin(P[:,2]*110)
  return smax(d,.003-P[:,2],.003)
 low=.0 if not warm else .115;p.add(lambda P:smax(smax(S(P),P[:,2]-top,.004),low-P[:,2],.004),CLOTH,2600,.0095,kind=lowkind)
 if k!='tights':p.add(lambda P:smax(np.abs(P[:,2]-top+.012)-.013,smax(S(P)-.0035,-S(P)-.010,.002),.003),TRIM,420,.0085,kind=none)
 return p
if __name__=='__main__':
 args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [];part=(int(args[1]),int(args[2])) if args and args[0]=='part' else None;import traceback
 keys=[k for k in SH.S if SH.S[k]['slot']!='shoe']
 for i,k in enumerate(keys):
  if part and i%part[1]!=part[0] or args and not part and k not in args:continue
  hold(.45 if SH.S[k].get('arm') and k!='poncho' else 0)
  try:W[k](k).build(k)
  except Exception as e:print('Error',k,repr(e));traceback.print_exc()
