"""The creases of cloth, drawn once for the torso, the arms and the legs. Each picture holds how steeply the cloth
rises to the side and upwards, and how deep the crease is. The charts are the ones in form.py, in metres."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from math import pi
OUT=Path(__file__).resolve().parents[2]/'client/art/avatar/print';N=512
rnd=np.random.default_rng(7)
class Cloth:
 """wide: how many metres the picture is across (it meets itself again there), high: from the bottom to the top."""
 def __init__(s,wide,low,high):s.w=wide;s.lo=low;s.hi=high;s.u,s.v=np.meshgrid((np.arange(N)+.5)/N*wide-wide/2,high-(np.arange(N)+.5)/N*(high-low));s.h=np.zeros((N,N))
 def crease(s,pts,deep=.004,wide=.012,lean=.0,both=False):
  """A valley along a bent line with a soft roll of cloth on one side of it. It fades out at both ends."""
  p=np.asarray(pts,float);t=np.linspace(0,len(p)-1,26);i=np.minimum(t.astype(int),len(p)-2);f=(t-i)[:,None]
  q=np.concatenate([[2*p[0]-p[1]],p,[2*p[-1]-p[-2]]]);a,b,c,d=q[i],q[i+1],q[i+2],q[i+3];L=.5*(2*b+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3)
  best=np.full((N,N),9.);side=np.zeros((N,N));at=np.zeros((N,N));l=np.concatenate([[0],np.cumsum(np.hypot(*np.diff(L,axis=0).T))])
  for k in range(len(L)-1):
   e=L[k+1]-L[k];n2=e@e+1e-12;du=(s.u-L[k,0]+s.w/2)%s.w-s.w/2;dv=s.v-L[k,1];w=np.clip((du*e[0]+dv*e[1])/n2,0,1);x=du-w*e[0];y=dv-w*e[1];r=np.hypot(x,y);hit=r<best;best=np.where(hit,r,best);side=np.where(hit,np.sign(e[0]*y-e[1]*x),side);at=np.where(hit,(l[k]+w*(l[k+1]-l[k]))/l[-1],at)
  fade=np.clip(np.sin(np.clip(at,0,1)*pi),0,1)**.7*np.exp(-np.maximum(0,best-wide*3.2)/wide);W=wide*(.55+.45*fade);g=best*side/W
  s.h+=deep*fade*(-np.exp(-(g*2.1)**2)+.62*np.exp(-((g-1.25)/.85)**2)+(.62 if both else .16+lean)*np.exp(-((g+1.25)/.85)**2));return s
 def swell(s,scale,a,stretch=(1,1)):
  """Slow unevenness everywhere, so nothing is flat like a board."""
  for k in range(5):
   m=max(1,round(s.w/scale*(1+k*.4)*stretch[0]));q=rnd.random(4)*2*pi;s.h+=a/(1+k)*np.sin(s.u/s.w*2*pi*m+q[0]+1.3*np.sin(s.v/scale*2.1*stretch[1]+q[1]))*np.sin(s.v/scale*(1.7+k*.6)*stretch[1]+q[2]+.8*np.sin(s.u/s.w*2*pi*m+q[3]))
  return s
 def save(s,name):
  h=s.h;px=s.w/N;py=(s.hi-s.lo)/N;gx=(np.roll(h,-1,1)-np.roll(h,1,1))/(2*px);gy=-np.gradient(h,axis=0)/py;B=h.copy()
  for k in(2,4,8,16):
   for ax in(0,1):B=.25*np.roll(B,k,ax)+.5*B+.25*np.roll(B,-k,ax)
  deep=np.clip(.5+(h-B)/.0056*.5,0,1);im=np.stack([np.clip(.5+gx*.5/1.2,0,1),np.clip(.5+gy*.5/1.2,0,1),deep],-1);Image.fromarray((im*255+.5).astype(np.uint8)).save(OUT/(name+'.png'),optimize=True);print(name,'steepest %.2f'%max(abs(gx).max(),abs(gy).max()))
def torso():
 c=Cloth(1.,0.,1.15).swell(.11,.0009,(1,.8))
 for q in(-1,1):
  f=lambda u,v:(q*u,v)
  # From the armpit in over the chest and down the side.
  c.crease([f(.185,1.005),f(.140,.985),f(.085,.975)],.0050,.0110).crease([f(.195,.985),f(.155,.945),f(.110,.920)],.0046,.0120).crease([f(.215,.965),f(.200,.900),f(.165,.845)],.0040,.0130)
  c.crease([f(.315,1.0),f(.360,.975),f(.415,.965)],.0048,.0120).crease([f(.300,.970),f(.335,.915),f(.390,.880)],.0044,.0130).crease([f(.275,.95),f(.285,.88),f(.33,.82)],.0036,.0130)
  # Bunched at the waist and over the hip.
  for v,l,d in((.795,.11,.0042),(.768,.15,.0050),(.735,.12,.0046),(.700,.16,.0050),(.668,.10,.0036)):
   a=.235+rnd.uniform(-.02,.02);c.crease([f(a-l*.62,v-.012+rnd.uniform(-.008,.008)),f(a-l*.15,v+.004),f(a+l*.55,v-.014+rnd.uniform(-.01,.01))],d,rnd.uniform(.0095,.0130))
  c.crease([f(.045,.700),f(.095,.690),f(.140,.712)],.0030,.0110).crease([f(.400,.760),f(.450,.748),f(.490,.755)],.0036,.0120)
  # Long falls below the waist, for coats and dresses.
  for u,d in((.055,.0036),(.120,.0050),(.190,.0050),(.265,.0054),(.335,.0046),(.410,.0050),(.470,.0040)):c.crease([f(u*.96,.600),f(u,.43),f(u*1.02,.25),f(u*1.03,.04)],d,.0150,both=True)
 c.crease([(-.05,.985),(0,.978),(.05,.985)],.0016,.0120);c.save('fold_torso')
def arm():
 """u: 0 in front, positive outwards. v: 0 at the shoulder and 1 at the wrist, times the length .41."""
 L=.41;c=Cloth(.4,0.,L).swell(.06,.0007);at=lambda x:L-x*L
 for u0,x,l,s,d in((-.13,.10,.10,.10,.0040),(-.10,.17,.13,.12,.0044),(.06,.12,.10,-.10,.0036),(.12,.22,.12,-.12,.0036),(.02,.30,.10,.05,.0026)):c.crease([(u0-l/2,at(x-s/2)),(u0,at(x)+.004),(u0+l/2,at(x+s/2))],d,.0105)
 # The elbow: pressed together on the inside, stretched outside.
 for i,(x,d) in enumerate(((.42,.0040),(.475,.0058),(.525,.0062),(.575,.0052),(.625,.0036))):w=.085+.02*(i%2);c.crease([(-.02-w,at(x+(i-2)*.022)),(-.02,at(x)),(-.02+w,at(x+(i-2)*.030))],d,.0098)
 for x,u0,l,d in((.72,.05,.12,.0032),(.78,-.08,.14,.0040),(.835,.06,.16,.0046),(.880,-.03,.18,.0050),(.920,.09,.15,.0044),(.950,-.10,.14,.0036)):c.crease([(u0-l/2,at(x)+.006),(u0,at(x)-.003),(u0+l/2,at(x)+.005)],d,.0088)
 c.save('fold_arm')
def leg():
 """u: 0 in front, -.3 to .3 round the leg. v: 0 at the hip and 1 at the ankle, times the length .526."""
 L=.526;c=Cloth(.6,0.,L).swell(.09,.0008);at=lambda x:L-x*L
 for u0,x,l,s,d in((-.06,.05,.16,.05,.0050),(-.05,.10,.17,.09,.0050),(-.03,.17,.15,.12,.0042),(.09,.06,.14,-.06,.0044),(.10,.13,.14,-.10,.0038),(.24,.08,.16,.07,.0050),(.25,.15,.14,.09,.0040)):c.crease([(u0-l/2,at(x-s/2)),(u0,at(x)),(u0+l/2,at(x+s/2))],d,.0125)
 for x,u0,l,d in((.40,.28,.16,.0038),(.45,.30,.20,.0052),(.50,.29,.22,.0056),(.545,.30,.18,.0048),(.44,-.02,.13,.0026),(.555,.03,.15,.0034),(.60,-.05,.12,.0026)):c.crease([(u0-l/2,at(x-.02)),(u0,at(x)),(u0+l/2,at(x-.02))],d,.0115)
 for x,u0,l,d in((.70,.10,.16,.0030),(.76,-.09,.18,.0036),(.81,.06,.22,.0044),(.855,-.05,.26,.0054),(.895,.10,.26,.0058),(.930,-.10,.26,.0056),(.960,.05,.24,.0046),(.88,.29,.20,.0050),(.935,.27,.20,.0050)):c.crease([(u0-l/2,at(x)+.010),(u0,at(x)-.006),(u0+l/2,at(x)+.009)],d,.0110)
 c.save('fold_leg')
if __name__=='__main__':torso();arm();leg()
