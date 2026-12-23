# The west coast collection. Built with the same joinery and flowers as the starter yard.
@item('cloverden',seed=655)
def cloverden(m):
 kennel(m,(-.38,.13,0),0,'49857b','bd513a',1.5)
 plate(m,(-.38,-.63,1.02),.5)
 pawbed(m,(.77,-.32,0),'448e87',1.24)
 bone(m,(.23,-.72,.08),.7,(0,0,.3))
 for i in range(6):flower(m,(.52+i*.13,.4,0),'fff5cc',1.25)

@item('honeyhaven',seed=670)
def honeyhaven(m):
 for x,y,h in [(-.49,.22,.96),(.5,.38,.69)]:
  for j in range(4):
   m.box(['be6d35','f2a52e','ffcc58','ffe593'][j],(x,y,h*(j+.5)/4),(.72,.66,h/4),b=.034)
  for side in (-1,1):m.box('3d9892',(x+side*.21,y,h+.13),(.54,.84,.10),rot=(0,side*.53,0),b=.02)
  m.box('4c3229',(x,y-.34,.26),(.31,.05,.08),b=.02)
  m.box(PALE,(x,y-.43,.2),(.47,.24,.055))
 for i in range(15):
  flower(m,(R.uniform(-.85,.85),R.uniform(-.84,-.48),0),['9662b5','ffcc38','fff4eb'][i%3],1.3)

@item('catloft',seed=685)
def catloft(m):
 for x,h in [(-.92,1.12),(.92,1.88)]:cattree(m,(x,.18),h)
 for i in range(9):
  u=i/8
  m.box('e2af65' if i%2 else 'ffda92',(-.79+1.58*u,.18,1.12+.76*u-.31*sin(pi*u)),(.18,.44,.07),rot=(0,-.44+.49*cos(pi*u),0),b=.02)
 pawbed(m,(0,-.3,0),'af5281',1.45)
 pot(m,(-1,-.53,0))

@item('sunseat',seed=700)
def sunseat(m):
 bench(m,(0,0,0),0,'369186')
 for side in (-1,1):
  lantern(m,(side*.94,.35),1.65)
  pot(m,(side*.95,-.35,0))
  m.box('bc8050',(side*.92,.63,1.1),(.12,.12,2.2),b=.02)
 for i in range(13):
  x=(i-6)*.19
  m.box(['ffdb91','e86b4f'][i%2],(x,.18,2.18),(.19,1.52,.11),rot=(.14,0,0),b=.02)
  m.ball(['ffdb91','e86b4f'][i%2],(x,-.57,2.05),(.098,.06,.13),n=8)

@item('westlight',seed=720)
def westlight(m):
 m.cyl(STONE,(0,0,.14),1.04,.28,.9,n=16)
 for i in range(5):m.cyl('ca4637' if i%2==0 else 'fff1cb',(0,0,.54+i*.52),.79-i*.07,.52,.72-i*.07,n=16)
 m.cyl(NAVY,(0,0,2.93),.69,.14,n=20)
 m.cyl('ffdd73',(0,0,3.28),.42,.61,n=12)
 for i in range(8):
  a=i*pi/4
  m.cyl(NAVY,(.42*cos(a),.42*sin(a),3.28),.035,.61,n=6)
 m.cyl('c04634',(0,0,3.8),.64,.46,.07,n=16)
 m.ball(GOLD,(0,0,4.08),.105)
 m.box(NAVY,(0,-.74,.69),(.47,.13,.89),b=.055)
 plate(m,(0,-.66,1.6),.54)
 for i in range(24):
  a=.5+i*.23
  flower(m,(1.14*sin(a),-1.14*cos(a),0),['fff9db','f4c134','dd5360'][i%3],1.25)
