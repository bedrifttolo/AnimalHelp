"""The hairstyles, one after the other. key, Norwegian, Polish, English, how it is made."""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from mane import *
STY=[]
def cut(key,nb,pl,en,tris=6000):
 def w(f):STY.append((key,nb,pl,en,f,tris));return f
 return w
M=lambda seed=1:Mane(seed)
HIGH=((0,.35,.62,.86,1.02,1.14,1.30,1.44,1.75,2.1,2.6,pi),(.176,.176,.168,.144,.112,.088,.062,.050,.050,.030,.010,.0))
FADE=((0,.35,.62,.86,1.02,1.14,1.22,1.30,1.44,1.75,2.1,2.6,pi),(.176,.176,.168,.144,.106,.060,.020,-.008,.032,.034,-.040,-.090,-.105))
ears=lambda a,b:(lambda lon:b if abs(lon)<1.9 else a)
wedge=lambda front,back,to=1.5:(lambda lon:front+(back-front)*step(.9,to,abs(lon)))
# ------------------------------------------------ short
@cut('buzz','Snauklipt','Na jeża','Buzz cut',2600)
def _():return M().cap(.0065,FADE,BUZZ,side=.0035,fade=(.02,.12))
@cut('crop','Kort','Krótkie','Short crop')
def _():return M(3).cap(.010,FADE,side=.006).tufts(150,.062,.016,.0155,'forward')
@cut('french','Fransk crop','French crop','French crop')
def _():return M(4).cap(.009,FADE,BUZZ,side=.0045).tufts(130,.074,.022,.017,'forward',above=.075).bangs('straight',11,.118,.017,.020,wide=.60,tip=.55)
@cut('fade','Fade','Fade','Fade',4200)
def _():return M(5).cap(.013,FADE,BUZZ,side=.003,rise=.010,fade=(.05,.155)).tufts(80,.045,.012,.014,'forward',above=.135)
@cut('hightop','High top','High top','High top',5200)
def _():
 m=M(6).cap(.008,FADE,BUZZ,side=.0028,fade=(.03,.14));f=lambda q:box(q*V(1,1,1),V(0,.012,.222),V(.134,.146,.102),.066)+.12*np.maximum(0,.16-q[:,2]);m.solids.append((f,V(0,.012,.222),.185,COIL));R=rng(6);g=(1+5**.5)/2
 # Small tight curls all over it.
 for i in range(420):
  z=1-1.30*(i+.5)/420;a=2*pi*i/g;D=V(np.sin(a)*np.sqrt(max(0,1-z*z)),-np.cos(a)*np.sqrt(max(0,1-z*z)),z);c=V(0,.012,.222);r=.30
  for _ in range(30):r-=float(f((c+D*r)[None])[0])*.8
  m.balls.append((c+D*(r-.004),.0150*(.85+.3*R.random()),COIL))
 return m
@cut('curlytop','Krøller på topp','Loki na górze','Curly top',7000)
def _():return M(7).cap(.010,FADE,BUZZ,side=.0035,fade=(.05,.14)).balls_(760,.0185,.026,mess=.45,line=((0,.6,.9,1.1,1.5,2.2,pi),(.150,.142,.120,.112,.108,.108,.112)))
@cut('quiff','Quiff','Quiff','Quiff')
def _():
 # Swept up from the forehead and back, in broad folds that end in points.
 return M(8).cap(.012,FADE,side=.005,rise=.012).swept(.82,.058,.030,.80,8,.026,.017,.045,side=.12).swept(.60,.078,.020,.56,5,.022,.019,.040,side=.18)
@cut('pompadour','Pompadur','Pompadour','Pompadour')
def _():return M(9).cap(.012,FADE,side=.005).swept(.86,.092,.050,1.,6,.026,.018,.0)
@cut('slick','Bakoverstrøket','Zaczesane do tyłu','Slicked back')
def _():
 m=M(10).cap(.011,LINE,side=.008);return m.gather(V(0,.165,-.150),26,.017,.026).swept(.84,.022,.008,1.,8,.022,.020,.0)
@cut('sidepart','Sideskill','Przedziałek z boku','Side part')
def _():return M(11).cap(.011,FADE,side=.006).tufts(85,.060,.012,.0155,lambda p,l,u:V(p[0]*.3,.75,-.9),above=-.13,grow=lambda p,l,u:1-u*.8).bangs('swoop',12,r=.022,off=.034,sweep=1,tip=.35).tufts(60,.10,.030,.021,lambda p,l,u:V(1.,.25,.05),above=.150,mess=.15)
@cut('short','Sidelugg','Grzywka na bok','Side fringe')
def _():return M(12).cap(.012,FADE).tufts(135,.078,.018,.018,lambda p,l,u:V(p[0]*.9+.5*u,-.35 if p[1]<0 else .35,-1.05+.5*u)).bangs('side',9,.080,.019,.024,sweep=1,tip=.25)
@cut('fringeup','Rufsete','Rozczochrane','Tousled')
def _():return M(13).cap(.012,FADE).tufts(150,.090,.040,.018,lambda p,l,u:V(p[0]*1.1,p[1]*.8-.25,-.45+.9*u),mess=1.0,tip=.10)
@cut('spiky','Piggete','Kolce','Spiky')
def _():return M(14).cap(.012,FADE).tufts(150,.112,.092,.021,lambda p,l,u:V(p[0]*1.5,p[1]*1.0-.05,1.1),above=.118,mess=.30,tip=.04,flat=.72,grow=lambda p,l,u:.55+.55*u)
@cut('anime','Vindblåst','Rozwiane','Windswept')
def _():return M(15).cap(.014,LINE).tufts(105,.125,.050,.025,lambda p,l,u:V(p[0]*.7+.35,.55 if p[1]>-.07 else -.6,-.9+.8*u),mess=.55,tip=.03,flat=.55,grow=lambda p,l,u:.75+.35*u).bangs('side',7,.082,.022,.030,sweep=-1,tip=.05)
@cut('bowl','Bollesveis','Na garnek','Bowl cut')
def _():return M(16).cap(.016,((0,.6,1.,1.5,2.2,pi),(.118,.110,.075,.040,.010,-.010))).comb(0,17,.024,length=lambda l:.012-.05*step(1.4,2.8,abs(l)),r=.026,tip=.75,first=.70,mess=.02,turn_in=.012).bangs('straight',13,.088,.020,.026,wide=.72,tip=.75)
@cut('caesar','Cæsar','Cezar','Caesar')
def _():return M(17).cap(.010,FADE,side=.007).tufts(170,.050,.012,.0145,'forward',mess=.22).bangs('straight',15,.124,.0135,.015,wide=.66,tip=.6)
@cut('mohawk','Hanekam','Irokez','Mohawk',5000)
def _():
 m=M(18).cap(.006,FADE,BUZZ,side=.003,fade=(.05,.18))
 for i in range(15):
  a=.80+i*.155;c=scalp(V(0,-cos(a),sin(a)))[0];d=unit(c-CORE);h=.155-.0045*abs(i-6)**1.6
  for q in(-1,1):m.lock([c+V(q*.018,0,0),c+V(q*.016,.006,0)+d*h*.5,c+V(q*.002,.024,0)+d*h],[.024,.024,.003],.8,n=7,clear=False,out=V(q,0,0))
 return m
@cut('fauxhawk','Myk hanekam','Miękki irokez','Faux hawk')
def _():return M(19).cap(.010,FADE,side=.005).tufts(135,.095,.060,.019,lambda p,l,u:V(-p[0]*2.2,-.15 if p[1]<0 else .5,.75),above=.10,mess=.35,tip=.08,rise=lambda p,l,u:1.45*np.exp(-(p[0]/.075)**2)+.25).tufts(60,.045,.008,.014,lambda p,l,u:V(p[0]*.3,1,-.6),above=-.12,grow=lambda p,l,u:1-u)
@cut('pixie','Pixie','Pixie','Pixie cut')
def _():return M(20).cap(.013,FADE).tufts(130,.080,.016,.0175,lambda p,l,u:V(p[0]*.5,-.55 if p[1]<.06 else .55,-1.0+.5*u),mess=.30).bangs('side',10,.074,.018,.026,sweep=-1,tip=.18)
@cut('balding','Tynt på toppen','Zakola','Thin on top',4200)
def _():
 L=((0,.6,.95,1.10,1.25,1.42,1.9,2.4,pi),(.30,.30,.24,.055,-.02,.030,.030,-.070,-.120));return M(21).cap(.011,L,upto=.100)
@cut('undercut','Undercut','Undercut','Undercut')
def _():return M(22).cap(.008,FADE,BUZZ,side=.0035,fade=(.05,.12)).bangs('swoop',11,r=.025,off=.042,sweep=1,tip=.25).tufts(70,.125,.036,.024,lambda p,l,u:V(1.,.55,.0),above=.128,mess=.18)
# ------------------------------------------------ to the chin
@cut('bob','Bob','Bob','Bob',7000)
def _():return M(23).cap(.018).comb(.12,17,.026,length=-.165,r=.029,tip=.72,turn_in=.030,flare=.012,mess=.04,body_=1.05)
@cut('bobfringe','Bob med lugg','Bob z grzywką','Bob with fringe',7200)
def _():return M(24).cap(.018).comb(0,17,.026,length=-.150,r=.029,tip=.75,turn_in=.034,flare=.014,mess=.03).bangs('straight',13,.090,.0195,.028,wide=.70,tip=.7)
@cut('aline','Skrå bob','Asymetryczny bob','A-line bob',7000)
def _():return M(25).cap(.018).comb(-.25,17,.026,length=wedge(-.245,-.095,2.6),r=.028,tip=.5,turn_in=.010,flare=.006,mess=.03)
@cut('wavybob','Bølgete bob','Falowany bob','Wavy bob',7600)
def _():return M(26).cap(.020).comb(.2,16,.028,length=-.175,r=.029,tip=.40,flare=.040,wave=.020,waves=1.5,mess=.16)
@cut('chinfringe','Pagesveis','Paź','Page boy',7000)
def _():return M(27).cap(.018).comb(0,18,.026,length=lambda l:-.115-.03*step(1.5,2.8,abs(l)),r=.027,tip=.85,turn_in=.045,flare=.018,mess=.02).bangs('straight',13,.098,.0195,.028,wide=.74,tip=.8)
@cut('shag','Shag','Shag','Shag',7800)
def _():return M(28).cap(.018).comb(0,15,.026,length=-.235,r=.025,tip=.10,flare=.040,wave=.012,waves=1.5,mess=.40,layers=2).bangs('curtain',10,.090,.018,.028,tip=.12)
@cut('flip','Utsving','Wywinięte końce','Flipped ends',7400)
def _():return M(29).cap(.018).comb(.15,16,.026,length=-.175,r=.029,tip=.25,flare=.006,flip=.075,mess=.05)
@cut('mullet','Hockeysveis','Czeski piłkarz','Mullet',7400)
def _():return M(30).cap(.013,FADE).tufts(100,.080,.024,.019,lambda p,l,u:V(p[0]*.8,-.5 if p[1]<0 else .3,-.7+.6*u),above=.02,mess=.4).comb(0,14,.018,length=lambda l:-.33 if abs(l)>1.9 else .02,r=.024,tip=.12,flare=.022,wave=.008,mess=.3,first=1.35)
@cut('wolf','Ulvekutt','Wolf cut','Wolf cut',8000)
def _():return M(31).cap(.018).comb(0,15,.024,length=wedge(-.12,-.34,2.4),r=.025,tip=.08,flare=.036,wave=.015,waves=1.6,mess=.5,layers=2).bangs('curtain',10,.086,.018,.034,tip=.08)
@cut('emo','Lugg over øyet','Grzywka na oko','Long side fringe',7400)
def _():return M(32).cap(.016).comb(-.6,16,.022,length=lambda l:-.13-.05*step(1.2,2.8,abs(l)),r=.024,tip=.10,flare=.010,mess=.22).bangs('side',12,.050,.022,.034,sweep=1,tip=.08)
# ------------------------------------------------ long
@cut('long','Langt','Długie','Long',8200)
def _():return M(33).cap(.018).comb(.05,17,.026,length=lambda l:-.42 if abs(l)<1.3 else -.56,r=.030,tip=.30,flare=.026,wave=.006,waves=.8,mess=.10,body_=1.08)
@cut('sleek','Glatt og langt','Proste długie','Sleek long',7600)
def _():return M(34).cap(.016).comb(0,19,.022,length=-.50,r=.028,tip=.75,flare=.010,mess=.01)
@cut('longfringe','Langt med lugg','Długie z grzywką','Long with fringe',8400)
def _():return M(35).cap(.018).comb(0,17,.026,length=-.50,r=.029,tip=.35,flare=.020,wave=.005,mess=.08).bangs('straight',13,.090,.0195,.028,wide=.68,tip=.6)
@cut('hime','Hime','Hime','Hime cut',8200)
def _():return M(36).cap(.017).comb(0,18,.024,length=lambda l:-.13 if abs(l)<1.18 else -.56,r=.028,tip=.92,flare=.008,mess=.0).bangs('straight',14,.088,.0185,.028,wide=.70,tip=.92)
@cut('wavy','Bølger','Fale','Waves',9000)
def _():return M(37).cap(.020).comb(.18,16,.030,length=lambda l:-.38 if abs(l)<1.3 else -.50,r=.031,tip=.28,flare=.050,wave=.024,waves=2.2,mess=.14,body_=1.05)
@cut('curtain','Gardinlugg','Grzywka kurtynowa','Curtain bangs',9000)
def _():return M(38).cap(.018).comb(0,16,.026,length=-.44,r=.029,tip=.25,flare=.036,wave=.014,waves=1.4,mess=.12).bangs('curtain',12,.094,.021,.034,tip=.18)
@cut('mermaid','Havfrue','Syrena','Mermaid waves',9800)
def _():return M(39).cap(.022).comb(.10,17,.032,length=lambda l:-.52 if abs(l)<1.3 else -.72,r=.033,tip=.22,flare=.060,wave=.026,waves=3.0,mess=.16)
@cut('sidewave','Hollywoodbølger','Fale Hollywood','Hollywood waves',9000)
def _():return M(40).cap(.018).comb(-.55,17,.030,length=lambda l:-.36,r=.033,tip=.45,flare=.036,wave=.030,waves=1.7,mess=.02,turn_in=.03)
@cut('layered','Lagdelt','Cieniowane','Layered',9200)
def _():return M(41).cap(.018).comb(.2,14,.026,length=lambda l:-.20 if abs(l)<1.25 else -.46,r=.027,tip=.10,flare=.034,wave=.010,mess=.45,layers=2)
@cut('feather','Fjærklipp','Piórka','Feathered',9600)
def _():
 # The vet wears it, and she is seen from very near.
 m=M(76);m.near=(.17,.95)
 return m.cap(.018).comb(0,15,.020,length=-.43,r=.027,tip=.10,flare=.014,wave=.010,mess=.25,flip=.008).comb(0,11,.034,length=lambda l:-.205-.045*step(.9,1.6,abs(l)),r=.026,tip=.04,flare=.020,flip=.042,wave=.006,mess=.35,first=.66,skip=lambda l:abs(l)>1.95)
@cut('halfup','Halvt oppsatt','Półupięcie','Half up',9200)
def _():return M(42).cap(.016).comb(0,16,.022,length=-.44,r=.028,tip=.28,flare=.028,wave=.012,mess=.12,first=1.15).gather(V(0,.205,.135),18,.022,.024,only_=lambda l:abs(l)<1.6).tie(V(0,.215,.135),.020,V(0,1,.1)).tail(V(0,.222,.135),V(0,.8,-.2),.36,.052,9,wave=.010)
@cut('halfbun','Halvt opp med knute','Półkok','Half-up bun',9200)
def _():return M(43).cap(.016).comb(0,16,.022,length=-.40,r=.028,tip=.26,flare=.030,wave=.014,mess=.14,first=1.15).gather(V(0,.095,.225),18,.020,.024,only_=lambda l:abs(l)<1.6).bun(V(0,.105,.272),.062,8,(0,.35,1),messy=.2)
# ------------------------------------------------ tied up
@cut('bun','Knute','Kok','Bun',7600)
def _():return M(44).cap(.014).gather(V(0,.150,.205),24,.017,.026).bun(V(0,.172,.248),.078,9,(0,.55,1))
@cut('messybun','Rufsete knute','Luźny kok','Messy bun',8200)
def _():
 m=M(45).cap(.015).gather(V(0,.090,.225),22,.020,.026,front=.006).bun(V(0,.100,.285),.088,12,(.15,.3,1),messy=.8)
 for q in(-1,1):E=scalp(way(q*.98,.36),.012)[0];m.lock([E,E+V(q*.018,-.008,-.07),E+V(q*.006,-.004,-.15),E+V(q*.018,0,-.20)],[.007,.012,.010,.002],.6)
 return m
@cut('lowbun','Lav knute','Niski kok','Low bun',7000)
def _():return M(46).cap(.013).gather(V(0,.190,-.060),24,.015,.026).bun(V(0,.232,-.070),.066,9,(0,1,.1)).comb(0,8,.018,length=.05,r=.022,first=.75,skip=lambda l:abs(l)>1.35)
@cut('topknot','Toppknute','Man bun','Top knot',6400)
def _():return M(47).cap(.008,FADE,BUZZ,side=.0035,fade=(.04,.11)).gather(V(0,.105,.215),20,.015,.024,line=HIGH).bun(V(0,.118,.252),.050,7,(0,.45,1),messy=.35)
@cut('spacebuns','To knuter','Dwa koczki','Space buns',8000)
def _():
 m=M(48).cap(.015)
 for q in(-1,1):m.gather(V(q*.118,.045,.205),20,.017,.024,only_=lambda l,q=q:l*q>-.12).bun(V(q*.142,.050,.250),.064,8,(q*.55,.2,1),messy=.25)
 return m.bangs('wispy',8,.098,.013,.022,wide=.55,tip=.2)
@cut('tail','Hestehale','Kucyk','Ponytail',8000)
def _():return M(49).cap(.013).gather(V(0,.205,.130),24,.015,.026).tie(V(0,.222,.135),.026,V(0,1,.25)).tail(V(0,.232,.138),V(0,1,.30),.46,.062,11,wave=.008)
@cut('hightail','Høy hestehale','Wysoki kucyk','High ponytail',8400)
def _():return M(50).cap(.013).gather(V(0,.115,.222),24,.015,.026).tie(V(0,.128,.246),.028,V(0,.6,1)).tail(V(0,.134,.258),V(0,.75,.9),.60,.064,11,wave=.010).bangs('curtain',8,.090,.014,.024,tip=.12)
@cut('lowtail','Lav hestehale','Niski kucyk','Low ponytail',7600)
def _():return M(51).cap(.014).comb(.1,9,.022,length=.02,r=.024,first=.78,skip=lambda l:abs(l)>1.4).gather(V(0,.182,-.110),24,.015,.026).tie(V(0,.205,-.120),.026,V(0,1,-.5)).tail(V(0,.212,-.126),V(0,.7,-.7),.36,.055,10,wave=.008)
@cut('sidetail','Sidehale','Kucyk z boku','Side ponytail',8200)
def _():return M(52).cap(.014).gather(V(.186,.075,.075),24,.016,.026).tie(V(.205,.080,.075),.024,V(1,.3,.1)).tail(V(.214,.080,.074),V(1,.1,.1),.42,.056,10,wave=.014).bangs('side',9,.084,.018,.026,sweep=-1,tip=.2)
@cut('bubbletail','Boblehale','Kucyk bąbelkowy','Bubble ponytail',8000)
def _():
 m=M(53).cap(.013).gather(V(0,.140,.205),24,.015,.026).tie(V(0,.155,.226),.026,V(0,.7,.8));P=curve([V(0,.160,.236),V(0,.255,.240),V(0,.300,.110),V(0,.300,-.05),V(0,.290,-.26)],7)
 for i in range(6):
  a,b=P[i],P[i+1];c=(a+b)/2;d=unit(b-a);x=V(1,0,0);y=np.cross(d,x);r=.046-.003*i
  for k in range(8):an=2*pi*k/8;o=np.cos(an)*x+np.sin(an)*y;m.lock([a+o*.012,c+o*r*.62,b+o*.012],[.012,.026,.012],.7,n=7,clear=False,out=o)
  m.tie(b,.017,d,.0075)
 return m.tail(P[-1],V(0,.2,-1),.10,.034,6)
@cut('pigtails','To haler','Kucyki','Pigtails',9000)
def _():
 m=M(54).cap(.014)
 for q in(-1,1):m.gather(V(q*.188,.060,.085),20,.016,.024,only_=lambda l,q=q:l*q>-.10).tie(V(q*.206,.064,.088),.022,V(q,.3,.2)).tail(V(q*.215,.066,.089),V(q,.15,.25),.36,.052,9,wave=.012)
 return m.bangs('straight',10,.094,.017,.024,wide=.58,tip=.4)
@cut('highpigs','Høye haler','Wysokie kucyki','High pigtails',9000)
def _():
 m=M(55).cap(.014)
 for q in(-1,1):m.gather(V(q*.130,.050,.195),20,.016,.024,only_=lambda l,q=q:l*q>-.10).tie(V(q*.146,.054,.216),.024,V(q*.8,.2,.8)).tail(V(q*.154,.056,.226),V(q,.2,.7),.56,.054,9,wave=.016,curl=.008)
 return m.bangs('wispy',9,.092,.014,.024,wide=.58,tip=.15)
# ------------------------------------------------ plaited
@cut('braids','Fletter','Warkocze','Braids',9800)
def _():
 m=M(56).cap(.014)
 for q in(-1,1):m.gather(V(q*.170,.070,-.085),20,.016,.024,only_=lambda l,q=q:l*q>-.08).braid([V(q*.180,.062,-.085),V(q*.205,.010,-.19),V(q*.200,-.070,-.31),V(q*.170,-.130,-.46)],.031)
 return m.bangs('curtain',8,.090,.015,.024,tip=.15)
@cut('braid','En flette','Warkocz','Single braid',8600)
def _():return M(57).cap(.013).gather(V(0,.196,-.060),24,.015,.026).braid([V(0,.205,-.055),V(0,.240,-.16),V(0,.225,-.34),V(0,.215,-.56)],.040)
@cut('sidebraid','Sideflette','Warkocz na bok','Side braid',8800)
def _():return M(58).cap(.016).comb(-.35,10,.022,length=.0,r=.025,first=.78,skip=lambda l:abs(l)>1.4).gather(V(.150,.120,-.130),24,.017,.026).braid([V(.160,.105,-.130),V(.190,.020,-.23),V(.165,-.090,-.34),V(.130,-.135,-.50)],.038)
@cut('crownbraid','Kranseflette','Warkocz korona','Crown braid',9400)
def _():
 m=M(59).cap(.014).comb(0,13,.018,length=.06,r=.024,first=.7);a=np.linspace(-pi,pi*.98,22);P=[scalp(way(x,.86-.52*step(.6,2.6,abs(x))),.028)[0] for x in a];return m.braid(P,.027,end=0,tied=False)
@cut('frenchbraids','Innbakte fletter','Dobierane warkocze','French braids',9800)
def _():
 m=M(60).cap(.013)
 for q in(-1,1):
  P=[scalp(way(q*.38,.72),.012)[0],scalp(way(q*.55,1.12),.016)[0],scalp(way(q*1.75,1.15),.018)[0],scalp(way(q*2.45,.62),.018)[0],scalp(way(q*2.62,.05),.016)[0],V(q*.105,.185,-.17),V(q*.125,.190,-.32),V(q*.120,.185,-.46)]
  for i in range(13):
   lon=q*(.55+2.45*(i+.5)/13);T=lonlat(np.asarray(P[min(4,1+i//4)]));E=way(lon,np.arctan2(lineat(lon)+.006-CORE[2],.19));R=scalp(slerp(E,way(*[float(x) for x in T]),np.linspace(0,1,5)),np.array([.004,.012,.014,.013,.010]));m.lock(R,[.012,.021,.022,.018,.012],.4,clear=False)
  m.braid(P,.027)
 return m
@cut('cornrows','Cornrows','Warkoczyki przy skórze','Cornrows',11000)
def _():
 m=M(61).cap(.0050,LINE,BUZZ)
 for i in range(9):
  x=(i-4)/4;P=[]
  for a in np.linspace(.60,pi+.42,40):
   p=scalp(V(x*.92*(1-.25*step(2.2,3.4,a)),-cos(a),sin(a)),.007)[0];l=float(lonlat(p)[0])
   if p[2]>lineat(l)-.0 or a>2:P.append(p)
  e=P[-1];o=unit(e*V(1,1,0));m.braid(P[::4]+[e,e+o*.012+V(0,0,-.08),e+o*.010+V(0,0,-.20)],.0175,end=.02,tied=False)
 return m
@cut('boxbraids','Box braids','Box braids','Box braids',11000)
def _():
 m=M(62).cap(.010,LINE,BUZZ);m.comb(.08,17,.020,length=lambda l:-.36 if abs(l)<1.3 else -.52,r=.0150,tip=.75,flare=.020,mess=.12,flat=1.,kind=ROPE);m.comb(.08,17,.034,length=lambda l:-.34 if abs(l)<1.3 else -.50,r=.0150,tip=.75,flare=.040,mess=.16,flat=1.,kind=ROPE,first=.88);return m
@cut('boxbun','Box braids i knute','Box braids w koku','Braided bun',9800)
def _():
 m=M(63).cap(.008,LINE,BUZZ);T=V(0,.120,.215)
 for i in range(30):
  lon=-pi+2*pi*(i+.5)/30;E=way(lon,np.arctan2(lineat(lon)+.006-CORE[2],.19));m.rope(np.concatenate([scalp(slerp(E,unit(T-CORE),np.linspace(0,1,8)),.012)]),.0135,tip=.8)
 for i in range(9):
  a0=2*pi*i/9;t=np.linspace(-.1,1.,8);th=t*pi*.66;a=a0+t*3.0;c=V(0,.135,.272);m.rope(c+.066*np.stack([np.sin(th)*np.cos(a),np.sin(th)*np.sin(a)+.3*np.cos(th),np.cos(th)],1),.0145)
 m.balls.append((V(0,.135,.268),.056,ROPE));return m
@cut('locs','Locks','Dredy','Locs',10500)
def _():return M(64).cap(.012,LINE,COIL).comb(.1,14,.022,length=lambda l:-.24 if abs(l)<1.3 else -.38,r=.0190,tip=.70,flare=.034,wave=.006,mess=.40,flat=1.,kind=ROPE).comb(.1,13,.038,length=-.26,r=.0185,tip=.7,flare=.050,wave=.006,mess=.40,flat=1.,kind=ROPE,first=.95)
@cut('shortlocs','Korte locks','Krótkie dredy','Short locs',9000)
def _():return M(65).cap(.010,FADE,COIL).tufts(170,.095,.050,.0165,lambda p,l,u:V(p[0]*1.3,-.35 if p[1]<0 else .45,-.8+.6*u),mess=.5,tip=.75,flat=1.,kind=ROPE)
@cut('bantu','Bantu knots','Węzełki bantu','Bantu knots',8000)
def _():
 m=M(66).cap(.0055,LINE,BUZZ)
 for lon,lat in [(-.34,.86),(.34,.86),(-1.0,.74),(1.0,.74),(-.55,1.32),(.75,1.36),(-1.65,.55),(1.65,.55),(-2.3,.95),(2.3,.95),(-2.45,.36),(2.45,.36),(pi,.62),(pi,.05),(3.0,1.3)]:
  c=scalp(way(lon,lat))[0];d=unit(c-CORE);x=unit(np.cross(d,V(.2,.3,1)));y=np.cross(d,x);t=np.linspace(0,1,14);R=.032*(1-t*.75);Q=c+d*(t*.052+.006)[:,None]+(np.cos(t*15)[:,None]*x+np.sin(t*15)[:,None]*y)*R[:,None];m.lock(Q,[.013,.0145,.013,.012],1.,ROPE,n=30,clear=False);m.balls.append((c+d*.022,.026,ROPE))
 return m
# ------------------------------------------------ curls
@cut('curly','Krøller','Loki','Curls',10000)
def _():return M(67).cap(.020).comb(.12,17,.046,length=-.150,r=.037,tip=.22,flare=.062,wave=.014,waves=1.7,mess=.5,curly=2.6,body_=1.1)
@cut('curlybob','Krøllete bob','Kręcony bob','Curly bob',11000)
def _():return M(68).cap(.020).comb(-.20,18,.040,length=-.235,r=.036,tip=.18,flare=.075,wave=.016,waves=2.0,mess=.45,curly=3.4,body_=1.1,layers=2)
@cut('ringlets','Korketrekkere','Sprężynki','Ringlets',12000)
def _():return M(69).cap(.020).comb(.1,18,.034,length=lambda l:-.36 if abs(l)<1.3 else -.46,r=.035,tip=.10,flare=.062,wave=.010,waves=2.4,mess=.35,curly=6.2,body_=1.1)
@cut('afro','Afro','Afro','Afro',9000)
def _():return M(70).cap(.075,LINE,COIL).balls_(420,.024,.082,mess=.10)
@cut('shortafro','Kort afro','Krótkie afro','Short afro',7600)
def _():return M(71).cap(.030,FADE,COIL).balls_(330,.020,.032,mess=.16,line=FADE)
@cut('bigafro','Stor afro','Duże afro','Big afro',9600)
def _():
 m=M(72).cap(.120,((0,.35,.62,.9,1.2,1.5,2.1,pi),(.150,.150,.130,.08,-.04,-.09,-.14,-.16)),COIL).balls_(520,.028,.128,mess=.10,line=((0,.35,.62,.9,1.2,1.5,2.1,pi),(.150,.150,.130,.08,-.04,-.09,-.14,-.16)));return m
@cut('afropuffs','Afro-dotter','Afro kucyki','Afro puffs',9000)
def _():
 m=M(73).cap(.012,LINE,COIL)
 for q in(-1,1):
  m.gather(V(q*.140,.040,.190),18,.012,.022,only_=lambda l,q=q:l*q>-.10).tie(V(q*.152,.042,.206),.036,V(q*.8,.15,.8),.009);c=V(q*.196,.046,.264);m.balls.append((c,.082,COIL))
  for i in range(110):z=1-2*(i+.5)/110;a=i*2.39996;m.balls.append((c+V(np.cos(a)*np.sqrt(1-z*z),np.sin(a)*np.sqrt(1-z*z),z)*.084,.0205,COIL))
 return m
@cut('afropuff','Høy afro-dott','Wysoki afro kucyk','High afro puff',8600)
def _():
 m=M(74).cap(.012,LINE,COIL).gather(V(0,.070,.226),24,.012,.024).tie(V(0,.074,.240),.052,V(0,.3,1),.010);c=V(0,.090,.318);m.balls.append((c,.098,COIL))
 for i in range(170):z=1-2*(i+.5)/170;a=i*2.39996;m.balls.append((c+V(np.cos(a)*np.sqrt(1-z*z)*1.15,np.sin(a)*np.sqrt(1-z*z),z*.90)*.100,.0225,COIL))
 return m
@cut('curlytail','Krøllete hale','Kręcony kucyk','Curly ponytail',10500)
def _():return M(75).cap(.013).gather(V(0,.130,.212),24,.015,.026).tie(V(0,.142,.234),.030,V(0,.7,.9)).tail(V(0,.150,.240),V(0,.8,.6),.50,.082,12,wave=.012,waves=2.2,tip=.15,curly=5.0)
@cut('finger','Fingerbølger','Fale palcowe','Finger waves',7600)
def _():
 m=M(76).cap(.014)
 for q in(-1,1):
  for i in range(11):
   lam=.72+(pi-.72)*(i+.5)/11;S0=way(.30 if q>0 else -.02,1.0+.3*i/11);E=way(q*lam,np.arctan2(lineat(lam)-.02-CORE[2],.185));t=np.linspace(0,1,15);D=slerp(S0,E,t);P=scalp(D,.016+.010*np.sin(t*pi*5));side=unit(np.cross(unit(P-CORE),unit(np.gradient(P,axis=0))));m.lock(P+side*(np.sin(t*pi*5)*.014)[:,None],[.012,.024,.026,.024,.010],.5,n=15,clear=False)
 return m.comb(.3,10,.02,length=-.06,r=.020,turn_in=.03,first=1.45,tip=.5)
if __name__=='__main__':
 import time;args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [];t0=time.time()
 # "part 0 4" makes every fourth, so several programs can share the work.
 part=(int(args[1]),int(args[2])) if args and args[0]=='part' else None
 over=[]
 for i,(key,nb,pl,en,f,tris) in enumerate(STY):
  if part and i%part[1]!=part[0] or args and not part and key not in args:continue
  if f().build('h_'+key,tris):over.append(key)
 # These lie over the ears.
 print('ALL ears',' '.join(over))
 print('ALL',len(STY),round(time.time()-t0))
