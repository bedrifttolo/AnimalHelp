"""All sound in the game. Music and effects are computed here from plucked strings, wooden bars, a small whistle and
filtered noise, in a room of their own. Animals are free recordings kept in art/sound (see THIRD_PARTY_NOTICES).
Needs numpy. Optional: names to make. Writes client/art/sound/*.wav, 44.1 kHz."""
import wave,os,sys
import numpy as np
R=44100;OUT='client/art/sound';rng=np.random.RandomState(11);tau=2*np.pi
def T(s):return np.arange(int(s*R))/R
def hz(n):
 """'F#5' to frequency."""
 k={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}[n[0]]+(n[1:2]=='#')-(n[1:2]=='b');return 440*2**((k+12*(int(n[-1])+1)-69)/12)
def band(x,lo,hi):
 """Soft-edged filter over the whole sound."""
 X=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/R)+1e-6;return np.fft.irfft(X/(np.sqrt(1+(lo/f)**4)*np.sqrt(1+(f/hi)**6)),len(x))
def ease(x,a=.003,b=.02):
 n=len(x);i=min(n,int(a*R));j=min(n,int(b*R));x=x.copy();x[:i]*=np.sin(np.linspace(0,np.pi/2,i))**2;x[n-j:]*=np.cos(np.linspace(0,np.pi/2,j))**2;return x
def noise(s):return rng.randn(int(s*R))
def pluck(f,s=1.6,bright=1.,where=.18):
 """A nylon string: every overtone dies at its own speed, high ones first."""
 t=T(s);x=np.zeros(len(t))
 for k in range(1,int(min(22,9000/f))+1):
  a=np.sin(k*np.pi*where)/k**(1.35/bright**.5);x+=a*np.sin(tau*f*k*np.sqrt(1+.00011*k*k)*t+k*.7)*np.exp(-t*(1.6+.0021*f+.16*k**1.55))
 return ease(x+band(noise(s),700,4200)*np.exp(-t*190)*.10,.002,.08)
def bar(f,s=1.1,hard=1.):
 """Marimba: a wooden bar over a pipe."""
 t=T(s);return ease(sum(a*np.sin(tau*f*m*t)*np.exp(-t*d) for m,a,d in((1,1,5.2),(3.93,.30*hard,17),(9.5,.10*hard,42)))+band(noise(s),300,2600)*np.exp(-t*260)*.16*hard,.001,.05)
def bell(f,s=1.5):
 """Celesta: small steel bars, soft hammer."""
 t=T(s);return ease(sum(a*np.sin(tau*f*m*t+p)*np.exp(-t*d) for m,a,d,p in((1,1,3.4,0),(2.0,.16,5,1),(2.76,.20,8.5,2),(5.4,.08,17,0),(1.003,.4,3.6,.5))),.002,.1)
def blow(f,s,breath=.05,vib=5.2):
 """A wooden whistle with a little air in it."""
 t=T(s);v=np.clip((t-.18)/.3,0,1)*.0052*np.sin(tau*vib*t);ph=tau*f*np.cumsum(1+v-.018*np.exp(-t*34))/R;x=np.sin(ph)+.17*np.sin(2*ph+.4)+.05*np.sin(3*ph);x+=band(noise(s),f*.8,f*2.6)*breath*3
 return ease(x*(1-.25*np.exp(-t*22))*(.93+.07*np.sin(tau*vib*t+1)),.028,min(.09,s*.3))
def pad(fs,s):
 t=T(s);x=np.zeros(len(t))
 for f in fs:
  for d in(-.0021,.0,.0024):
   for k in range(1,6):x+=np.sin(tau*f*(1+d)*k*t+rng.rand()*6)/k**2.1
 return ease(x/len(fs),min(.5,s*.3),min(.6,s*.35))
def low(f,s=1.):
 t=T(s);return ease(sum(a*np.sin(tau*f*k*t)*np.exp(-t*(2.6+k*1.5)) for k,a in((1,1),(2,.42),(3,.16),(4,.06))),.006,.08)
def shake(s=.09,g=1.):t=T(s);return ease(band(noise(s),4800,11000)*np.minimum(1,t*110)*np.exp(-t*44),.002,.02)*g
def jingle():
 """Sleigh bells: many tiny bells that do not agree."""
 t=T(.34);x=np.zeros(len(t))
 for i in range(16):f=rng.uniform(3300,8200);o=int(rng.uniform(0,.018)*R);y=np.sin(tau*f*t+rng.rand()*6)*np.exp(-t*rng.uniform(13,30));x[o:]+=y[:len(t)-o]
 return ease(x/9,.002,.06)
def room(x,wet=.2,s=1.3,loop=False):
 """Stereo space. With loop the tail of the end is heard under the beginning."""
 x=x if x.ndim==2 else np.stack([x,x],1);n=len(x);t=T(s);m=n if loop else n+len(t);out=np.zeros((m,2))
 for c in(0,1):
  h=band(rng.randn(len(t))*np.exp(-t*5.2/s)*np.minimum(1,t*70),190,5200);h/=np.sqrt((h**2).sum());N=n+len(t);y=np.fft.irfft(np.fft.rfft(x[:,c],N)*np.fft.rfft(h,N),N)
  if loop:y[:len(t)]+=y[n:];y=y[:n]
  out[:n,c]=x[:,c];out[:,c]+=y[:m]*wet
 return out
class Tape:
 def __init__(s,sec,loop=False):s.x=np.zeros((int(sec*R),2));s.loop=loop
 def put(s,y,at,g=1.,pan=0.):
  i=int(at*R);l=g*np.cos((pan+1)*np.pi/4);r=g*np.sin((pan+1)*np.pi/4);n=len(s.x)
  if s.loop:
   ix=(i+np.arange(len(y)))%n;np.add.at(s.x,(ix,0),y*l);np.add.at(s.x,(ix,1),y*r)
  else:e=min(n,i+len(y));s.x[i:e,0]+=y[:e-i]*l;s.x[i:e,1]+=y[:e-i]*r
def save(name,x,peak=.7,mono=True):
 x=np.asarray(x);x=x.mean(1) if mono and x.ndim==2 else x;x=x-x.mean(0)
 # Rounds the highest tops instead of cutting them.
 x=x/np.abs(x).max()*1.25;x=np.tanh(x)/np.tanh(1.25)*peak
 os.makedirs(OUT,exist_ok=True)
 with wave.open('%s/%s.wav'%(OUT,name),'wb') as w:w.setparams((1 if x.ndim==1 else 2,2,R,0,'NONE','NONE'));w.writeframes((x*32767).astype('<i2').tobytes())
def rec(name,a=0.,b=99.,pitch=1.,lo=90,hi=9000):
 with wave.open('art/sound/%s.wav'%name) as w:r=w.getframerate();d=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float).reshape(-1,w.getnchannels()).mean(1)/32768
 d=d[int(a*r):int(b*r)];n=int(len(d)/pitch*R/r);return ease(band(np.interp(np.arange(n)*pitch*r/R,np.arange(len(d)),d),lo,hi),.006,.05)
def quiet_off(x,f=.03):
 """Cuts silence at both ends."""
 e=np.convolve(np.abs(x),np.ones(400)/400,'same');i=np.nonzero(e>e.max()*f)[0];return ease(x[max(0,i[0]-300):i[-1]+900],.004,.05)

# ---------------------------------------------------------------- the tune: G major, three-part, eighty seconds
CH={'G':'G3 B3 D4 G4','D':'A3 D4 F#4 A4','Em':'G3 B3 E4 G4','C':'G3 C4 E4 G4','Am':'A3 C4 E4 A4','Bm':'F#3 B3 D4 F#4','G/B':'G3 B3 D4 G4','D/F#':'A3 D4 F#4 A4','A7':'G3 C#4 E4 A4','E7':'G#3 D4 E4 B4'}
BASS={'G':'G2','D':'D2','Em':'E2','C':'C2','Am':'A2','Bm':'B2','G/B':'B2','D/F#':'F#2','A7':'A2','E7':'E2'}
A1='B4 1 D5 1 G5 1.5 F#5 .5|F#5 1 E5 .5 D5 1.5 A4 1|B4 1 E5 1 G5 1.5 F#5 .5|E5 3 - 1|D5 1 B4 .5 D5 .5 G5 2|A5 .5 G5 .5 E5 1 C5 1 E5 1|D5 1.5 E5 .5 F#5 1 A5 1|F#5 2 - 2'
A2='B4 1 D5 1 G5 1.5 F#5 .5|F#5 1 E5 .5 D5 1.5 A4 1|B4 1 E5 1 G5 1.5 F#5 .5|E5 3 - 1|E5 1 C5 .5 E5 .5 A5 2|G5 .5 F#5 .5 E5 1 D5 1 F#5 1|G5 3 D5 1|G5 2 - 2'
B1='E5 1 G5 1 C6 1.5 B5 .5|A5 1 F#5 1 D5 2|D5 1 F#5 1 B5 1.5 A5 .5|G5 3 - 1|E5 .5 G5 .5 A5 1 G5 1 E5 1|D5 1.5 G5 .5 B5 2|C6 1 B5 .5 A5 .5 E5 1 G5 1|A5 3 - 1'
CA='G D/F# Em C G/B C D D'.split();CB='G D/F# Em C Am D G G'.split();CC='C D Bm Em C G/B Am D'.split()
JB='B4 1 B4 1 B4 2|B4 1 B4 1 B4 2|B4 1 D5 1 G4 1.5 A4 .5|B4 4|C5 1 C5 1 C5 1.5 C5 .5|C5 1 B4 1 B4 1 B4 .5 B4 .5|B4 1 A4 1 A4 1 B4 1|A4 2 D5 2|B4 1 B4 1 B4 2|B4 1 B4 1 B4 2|B4 1 D5 1 G4 1.5 A4 .5|B4 4|C5 1 C5 1 C5 1 C5 1|C5 1 B4 1 B4 1 B4 .5 B4 .5|D5 1 D5 1 C5 1 A4 1|G4 4'
JC='G G G G C G A7 D G G G G C G D G'.split()
DH='D5 1.5 C5 .5 B4 1 A4 1|G4 1 A4 1 B4 1 G4 1|A4 .5 B4 .5 C5 .5 A4 .5 B4 1.5 A4 .5|G4 1 F#4 1 G4 2|D5 1.5 C5 .5 B4 1 A4 1|G4 1 A4 1 B4 1 G4 1|A4 .5 B4 .5 C5 .5 A4 .5 B4 1.5 A4 .5|G4 1 F#4 1 G4 2|A4 1.5 B4 .5 C5 1 A4 1|B4 1.5 C5 .5 D5 1 A4 1|B4 .5 C#5 .5 D5 1 E5 .5 F#5 .5 G5 1|F#5 1 E5 1 D5 2|D5 1.5 C5 .5 B4 1 A4 1|G4 1 A4 1 B4 1 G4 1|E5 .5 E5 .5 E5 .5 E5 .5 D5 1.5 C5 .5|B4 1 A4 1 G4 2'
DC='G G D G G G D G D G A7 D G G C G'.split()
def tune(x,line,chords,b,at,lead,gain=.5,oct_=1.,soft=False,bells=False,drive=1.):
 """One part: melody, broken chords, bass and a little rhythm."""
 beat=60/b;p=at
 for m,cell in enumerate(line.split('|')):
  q=cell.split()
  for n,d in zip(q[::2],q[1::2]):
   d=float(d)*beat
   if n!='-':
    f=hz(n)*oct_;j=rng.uniform(-.006,.006);g=gain*rng.uniform(.9,1.05)
    if 'w' in lead:x.put(blow(f,d*.94),p+j+.01,g*.30,.12)
    if 'm' in lead:x.put(bar(f),p+j+.004,g*.62,-.15)
    if 'c' in lead:x.put(bell(f*(2 if f<700 else 1)),p+j+.004,g*.34,.25)
    if 'p' in lead:x.put(pluck(f,min(2.2,d+.9),1.3),p+j+.004,g*.85,-.05)
   p+=d
 for m,c in enumerate(chords):
  t0=at+m*4*beat;ns=[hz(n) for n in CH[c].split()];root=hz(BASS[c])
  x.put(low(root*2 if root<62 else root,1.5*beat+.5),t0+.004,.50*drive);x.put(low((root*2 if root<62 else root)*(1.5 if m%2 else 1),1.2*beat+.4),t0+2*beat+.004,.34*drive)
  for i,(k,o,v) in enumerate(((0,0,.9),(2,.5,.55),(3,1,.7),(1,1.5,.5),(2,2,.8),(3,2.5,.5),(1,3,.65),(2,3.5,.5))):
   if soft and i%2:continue
   x.put(pluck(ns[k],1.5,.8),t0+o*beat+(.028 if o%1 else 0)+rng.uniform(.002,.010),.23*v,-.38 if k%2 else .34)
  if soft:x.put(pad([n for n in ns[:3]],4.4*beat),t0,.085)
  for i in range(8):
   if bells:
    if i%2==0:x.put(jingle(),t0+i*.5*beat+.004,.20 if i%4==0 else .13,.3)
   elif not soft:x.put(shake(g=.9 if i%2 else .5),t0+i*.5*beat+(.02 if i%2 else 0),.10,.45)
def music():
 b=96;L=32*4*60/b;x=Tape(L,True);q=8*4*60/b
 tune(x,A1,CA,b,0,'p',.52);tune(x,A2,CB,b,q,'wm',.50);tune(x,B1,CC,b,2*q,'c',.55,soft=True);tune(x,A2,CB,b,3*q,'wp',.50)
 save('music',room(x.x,.20,1.5,True),.55,False)
def carol():
 b=116;h=16*4*60/b;x=Tape(2*h,True);tune(x,JB,JC,b,0,'cm',.52,2.,bells=True);tune(x,DH,DC,b,h,'wc',.52,2.,bells=True)
 save('music_christmas',room(x.x,.24,1.8,True),.52,False)
# ---------------------------------------------------------------- where you are
def loop(x,f=1.5):
 """The end glides into the beginning."""
 n=int(f*R);r=np.sin(np.linspace(0,np.pi/2,n))[:,None];y=x[:-n].copy();y[:n]=y[:n]*r+x[-n:]*np.cos(np.linspace(0,np.pi/2,n))[:,None];return y
def sea(s,g=1.):
 t=T(s);out=np.zeros((len(t),2))
 for c in(0,1):
  slow=.5+.5*np.sin(tau*t/7.3+c*.6)*np.sin(tau*t/11.9+1);out[:,c]=g*(band(noise(s),120,700)*(.35+.65*slow**2)+band(noise(s),900,4200)*.22*slow**4)
 return out
def bird(kind):
 if kind==0:f=lambda u:3400+900*np.sin(u*9)*(1-u);n,l,g=5,.085,.055
 elif kind==1:f=lambda u:4300-1500*u;n,l,g=3,.16,.09
 else:f=lambda u:2700+500*u+260*np.sin(u*60);n,l,g=2,.24,.12
 x=[]
 for i in range(n):
  t=T(l*rng.uniform(.85,1.1));u=t/t[-1];ph=tau*np.cumsum(f(u)*rng.uniform(.96,1.05))/R;x+=[(np.sin(ph)+.12*np.sin(2*ph))*np.sin(np.pi*u)**1.4,np.zeros(int(g*R))]
 return np.concatenate(x)
def shore():
 s=42;x=Tape(s);x.x+=sea(s,.55)
 for i in range(17):x.put(bird(rng.randint(3)),rng.uniform(.5,s-3),rng.uniform(.03,.10),rng.uniform(-.9,.9))
 save('shore',loop(room(x.x,.30,1.6)[:len(x.x)]),.40,False)
def frost():
 s=40;t=T(s);x=sea(s,.45)
 for c in(0,1):
  w=.5+.5*np.sin(tau*t/9.1+c)*np.sin(tau*t/6.1);x[:,c]+=band(noise(s),260,820)*(.12+.5*w**3)+band(noise(s),1300,2100)*.10*w**4
 save('frost',loop(x),.34,False)
def indoor():
 """The care rooms: a clock far away and a warm hum."""
 s=16;x=Tape(s);x.x+=np.stack([band(noise(s),70,260)*.22 for _ in(0,1)],1)
 for i in range(16):x.put(band(noise(.05),1500,3600)*np.exp(-T(.05)*120),i+.2,.05 if i%2 else .035,.5)
 save('indoor',loop(room(x.x,.35,.7)[:len(x.x)],1.),.20,False)
# ---------------------------------------------------------------- effects
def mix(s,*parts):
 x=Tape(s)
 for y,at,g in parts:x.put(y,at,g)
 return x.x
def pop():
 t=T(.13);x=np.sin(tau*np.cumsum(430+330*np.minimum(1,t/.035))/R)*np.exp(-t*38)+band(noise(.13),600,3000)*np.exp(-t*300)*.25;save('pop',ease(x,.001,.03),.42)
def coin():save('coin',room(mix(.7,(bell(hz('E6'),.6),0,.7),(bell(hz('B6'),.65),.062,.9),(band(noise(.05),5000,12000)*np.exp(-T(.05)*90),0,.06)),.14,.6),.42)
def leaf():
 x=mix(.42,*[(band(noise(.05+.05*rng.rand()),1500,rng.uniform(4500,8000))*np.hanning(1)[0] if 0 else ease(band(noise(.07),1400,rng.uniform(4200,8200)),.012,.045),.004+i*.034+rng.uniform(0,.012),rng.uniform(.3,1)*(1-i*.075)) for i in range(9)]);save('leaf',x,.34)
def done():save('done',room(mix(1.5,*[(bar(hz(n)),i*.085,.8) for i,n in enumerate(('G5','B5','D6'))],(bell(hz('G6'),1.1),.255,.6)),.2,1.),.50)
def goal():save('goal',room(mix(2.2,*[(bell(hz(n),1.4),i*.10,.7) for i,n in enumerate(('D6','G6','B6','D7'))],*[(pluck(hz(n),1.8),.30+i*.02,.5) for i,n in enumerate(('G3','D4','B4','G5'))]),.26,1.3),.52)
def level():
 x=Tape(3.4)
 for i,n in enumerate(('G4','B4','D5','G5','B5','D6')):x.put(bar(hz(n)),i*.075,.7,-.4+i*.15);x.put(pluck(hz(n),1.4,1.4),i*.075,.5,.3-i*.1)
 for n in('C4','E4','G4','C5'):x.put(pluck(hz(n),1.2),.62,.45)
 for n in('G3','D4','G4','B4','D5','G5'):x.put(pluck(hz(n),2.4,1.2),.98+rng.uniform(0,.03),.5)
 x.put(blow(hz('E5'),.34),.62,.35);x.put(blow(hz('G5'),1.3),.98,.42);x.put(low(hz('C3')),.62,.6);x.put(low(hz('G2'),1.8),.98,.8)
 for i in range(9):x.put(bell(hz(('G6','B6','D7')[i%3]),.9),1.1+i*.085,.16,(-1)**i*.6)
 save('level',room(x.x,.26,1.5),.60,False)
def whistle():
 t=T(.85);u=t/.85;f=np.where(u<.30,1750+650*np.sin(u/.30*np.pi/2),np.where(u<.42,2050,2050+640*np.sin((u-.42)/.58*np.pi/2)));gate=np.where((u>.33)&(u<.41),0.,1.);gate=np.convolve(gate,np.ones(900)/900,'same');ph=tau*np.cumsum(f)/R
 x=(np.sin(ph)+.06*np.sin(2*ph))*gate+band(noise(.85),1600,4200)*.10*gate;save('whistle',room(ease(x,.02,.12),.30,1.4),.42)
def caw():
 def one(l,f0):
  t=T(l);u=t/l;f=f0*(1.06-.22*u)+22*np.sin(tau*31*t);ph=tau*np.cumsum(f)/R;s=sum(np.sin(k*ph)/k**.55 for k in range(1,16));s=s*(1+.6*band(rng.randn(len(t)),20,130)/.05*.05);return band(s,850,2300)*np.sin(np.pi*u**.6)**.8
 save('caw',room(mix(1.2,(one(.27,520),0,1),(one(.32,500),.42,.9)),.22,1.2),.42)
def chop():
 t=T(.35);x=sum(a*np.sin(tau*f*t)*np.exp(-t*d) for f,a,d in((176,1,24),(412,.6,34),(905,.35,52),(1670,.14,80)))+band(noise(.35),900,5200)*np.exp(-t*85)*.6;save('chop',room(ease(x,.001,.05),.12,.5),.60)
def lap():
 def drop(f):t=T(.075);return np.sin(tau*np.cumsum(f*(1+.9*(t/.075)**1.6))/R)*np.exp(-t*30)*np.minimum(1,t*240)
 save('lap',mix(1.15,*[(drop(rng.uniform(420,640)),i*.215+rng.uniform(0,.012),.9) for i in range(5)],*[(ease(band(noise(.05),1200,4200),.008,.03),i*.215+.02,.05) for i in range(5)]),.40)
def crunch():
 p=[]
 for b in range(4):
  for i in range(15):p.append((ease(band(noise(rng.uniform(.006,.020)),900,rng.uniform(3000,7000)),.001,.004),.01+b*.26+rng.exponential(.026),rng.uniform(.2,1)))
 save('crunch',mix(1.15,*p),.40)
def snip():
 def blade(g):t=T(.075);return ease(sum(np.sin(tau*f*t+i)*np.exp(-t*(60+i*16)) for i,f in enumerate((3140,4480,6210,7930)))*.25+band(noise(.075),3200,10500)*np.exp(-t*75)*.7,.001,.02)*g
 save('snip',mix(.34,(blade(.45),0,1),(blade(1.),.085,1)),.34)
def squeak():
 def one(l,a,b):t=T(l);u=t/l;ph=tau*np.cumsum(a+(b-a)*np.sin(u*np.pi)**.8+18*np.sin(tau*58*t))/R;return (np.sin(ph)+.45*np.sin(2*ph)+.24*np.sin(3*ph))*np.sin(np.pi*u)**.5
 save('squeak',mix(.5,(one(.13,880,1420),0,1),(one(.20,820,1240),.19,.8)),.34)
def splash():
 t=T(.8);x=band(noise(.8),500,5200)*np.exp(-t*6.5)*np.minimum(1,t*60);d=[]
 for i in range(16):u=T(.05);d.append((np.sin(tau*np.cumsum(rng.uniform(650,1700)*(1+u*9))/R)*np.exp(-u*60),rng.uniform(.06,.66),rng.uniform(.10,.32)))
 save('splash',room(mix(.85,(x,0,.8),*d),.16,.7),.42)
def brush():save('brush',mix(.62,*[(ease(band(noise(.2),1500,5600)*np.hanning(int(.2*R)),.01,.03),i*.29+.01,1-.2*i) for i in range(2)]),.26)
def hammer():
 t=T(.16);x=sum(a*np.sin(tau*f*t)*np.exp(-t*d) for f,a,d in((620,1,46),(1480,.5,60),(2650,.25,80)))+band(noise(.16),1200,6000)*np.exp(-t*170)*.5;save('hammer',room(mix(.8,(x,0,.9),(x,.30,.7),(x,.52,1.)),.16,.6),.32)
def saw():
 def one(l,lo,hi,g):t=T(l);u=t/l;x=band(noise(l),lo,hi)*(.55+.45*np.sign(np.sin(tau*np.cumsum(88+34*np.sin(np.pi*u))/R)));return ease(x*np.sin(np.pi*u)**.7,.01,.03)*g
 save('saw',room(mix(.5,(one(.19,700,4200,1.),0,1),(one(.17,900,5200,.8),.22,1)),.10,.4),.34)
def dig():
 t=T(.26);x=np.sin(tau*np.cumsum(150*np.exp(-t*9)+58)/R)*np.exp(-t*22);y=[(ease(band(noise(rng.uniform(.01,.03)),500,rng.uniform(1800,3600)),.002,.01),.03+rng.exponential(.045),rng.uniform(.15,.6)) for i in range(16)];save('dig',mix(.4,(x,0,.8),*y),.40)
def pour():
 d=[]
 for i in range(22):u=T(.045);d.append((np.sin(tau*np.cumsum(rng.uniform(750,1500)*(1+u*7))/R)*np.exp(-u*70),i*.022+rng.uniform(0,.02),rng.uniform(.12,.34)))
 save('pour',mix(.62,(ease(band(noise(.56),1200,5200),.06,.16),0,.32),*d),.28)
def fall():
 t=T(.5);x=np.sin(tau*np.cumsum(120*np.exp(-t*7)+44)/R)*np.exp(-t*12);y=[(ease(band(noise(.05),900,rng.uniform(3500,7000)),.004,.03),.02+i*.028,rng.uniform(.15,.5)*(1-i*.06)) for i in range(13)];save('fall',room(mix(.7,(x,.02,1.),*y),.14,.6),.46)
def gift():
 save('gift',room(mix(1.5,*[(ease(band(noise(.05),1800,7500),.004,.03),i*.045+rng.uniform(0,.02),rng.uniform(.10,.3)) for i in range(8)],*[(bell(hz(n),1.1),.36+i*.07,.6) for i,n in enumerate(('G5','C6','E6','G6'))]),.24,1.1),.46)
# High enough for a small phone speaker, and it dies out by itself.
# A heart through a stethoscope: two soft beats with skin around them, high enough for a small speaker.
def thump():
 def one(f,g):t=T(.16);return ease((np.sin(tau*np.cumsum(f*(1+.9*np.exp(-t*60)))/R)*np.exp(-t*30)+.35*np.sin(tau*2*f*t)*np.exp(-t*42)+band(noise(.16),160,900)*np.exp(-t*90)*.12),.004,.04)*g
 save('thump',room(mix(.5,(one(112,1.),0,1.),(one(138,.7),.17,1.)),.08,.3),.5)
def beep():save('beep',room(mix(.5,(ease(bell(hz('E6'),.3),.003,.1),0,.7),(ease(bell(hz('A6'),.4),.003,.15),.13,.8)),.12,.5),.28)
def nope():save('nope',mix(.55,(ease(bar(hz('E5'),.25),.003,.06),0,.8),(ease(bar(hz('C5'),.4),.003,.12),.10,.8)),.32)
# ---------------------------------------------------------------- animals
def bark():
 for i,(a,b,p) in enumerate(((0,.30,1.),(.49,.82,1.04),(1.66,2.03,.97))):save('bark%d'%(i+1),room(quiet_off(rec('bark',a,b,p)),.10,.5),.50)
def yap():
 for i,(a,b,p) in enumerate(((0,.30,1.42),(1.66,2.03,1.36))):save('yap%d'%(i+1),room(quiet_off(rec('bark',a,b,p,160,9000)),.10,.5),.42)
def whine():save('whine',room(quiet_off(rec('whine',.1,1.45,1.,250,6000)),.12,.5),.34)
def meow():save('meow1',room(quiet_off(rec('meow',0,2,1.)),.12,.5),.36);save('meow2',room(quiet_off(rec('meow',0,2,1.13)),.12,.5),.32);save('mew1',room(quiet_off(rec('meow',0,2,1.46,200,9000)),.12,.5),.28)
def purr():save('purr',quiet_off(rec('purr',.7,3.4,1.,40,2600),.05),.42)
ALL=dict(thump=thump,beep=beep,music=music,music_christmas=carol,shore=shore,frost=frost,indoor=indoor,pop=pop,coin=coin,leaf=leaf,done=done,goal=goal,level=level,whistle=whistle,caw=caw,chop=chop,lap=lap,crunch=crunch,snip=snip,squeak=squeak,splash=splash,brush=brush,hammer=hammer,saw=saw,dig=dig,pour=pour,fall=fall,gift=gift,nope=nope,bark=bark,yap=yap,whine=whine,meow=meow,purr=purr)
if __name__=='__main__':
 for n in sys.argv[1:] or ALL:rng.seed(sum(map(ord,n)));ALL[n]()
 print('sound:',len(sys.argv[1:] or ALL),'made')
