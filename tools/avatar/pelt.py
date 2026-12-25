"""Hair to lay on the animals: smooth, long, curly. Each picture repeats and covers 24 x 24 cm. The hair lies along the picture,
downwards. red, green: how steeply the surface rises across and along. blue: light and shade between the hairs. alpha: height."""
import numpy as np
from pathlib import Path
from PIL import Image
S=512;WIDE=.24;OUT=Path(__file__).resolve().parents[2]/'client/art/pets/hair'
def smooth(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def noise(nx,ny,seed):
 """Soft noise that repeats, nx by ny lumps."""
 r=np.random.RandomState(seed);g=r.rand(ny,nx);y,x=np.mgrid[0:S,0:S]/S;u,v=x*nx,y*ny;i,j=np.floor(u).astype(int),np.floor(v).astype(int);a,b=u-i,v-j;a,b=a*a*(3-2*a),b*b*(3-2*b)
 return (g[j%ny,i%nx]*(1-a)+g[j%ny,(i+1)%nx]*a)*(1-b)+(g[(j+1)%ny,i%nx]*(1-a)+g[(j+1)%ny,(i+1)%nx]*a)*b
y,x=np.mgrid[0:S,0:S]/S*WIDE
def lumps(nx,ny,seed,u,v):
 """The same soft noise, read anywhere: u and v run from 0 to 1 across the picture."""
 r=np.random.RandomState(seed);g=r.rand(ny,nx);u,v=u*nx,v*ny;i,j=np.floor(u).astype(int),np.floor(v).astype(int);a,b=u-i,v-j;a,b=a*a*(3-2*a),b*b*(3-2*b)
 return (g[j%ny,i%nx]*(1-a)+g[j%ny,(i+1)%nx]*a)*(1-b)+(g[(j+1)%ny,i%nx]*(1-a)+g[(j+1)%ny,(i+1)%nx]*a)*b
def blur(a,n):
 for _ in range(n):a=(a*2+np.roll(a,1,0)+np.roll(a,-1,0)+np.roll(a,1,1)+np.roll(a,-1,1))/6
 return a
def save(name,H,shade,steep):
 d=WIDE/S;gx=(np.roll(H,-1,1)-np.roll(H,1,1))/(2*d);gy=(np.roll(H,-1,0)-np.roll(H,1,0))/(2*d);top=np.percentile(H,99.7);im=np.stack([.5+gx*steep,.5+gy*steep,shade,H/top],-1);OUT.mkdir(parents=True,exist_ok=True);f=OUT/(name+'.png');Image.fromarray((np.clip(im,0,1)*255).round().astype(np.uint8),'RGBA').save(f);print(name,'slope',round(float(np.abs(gx).max()),2),'height',round(float(top),4),f.stat().st_size//1024,'kB')
 f.with_suffix('.png.import').write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://art/pets/hair/%s.png"\n\n[params]\n\ncompress/mode=2\ncompress/high_quality=true\nmipmaps/generate=true\nmipmaps/limit=-1\nroughness/mode=0\nprocess/fix_alpha_border=false\ndetect_3d/compress_to=0\n'%name)
fine=noise(150,14,1)*.42+noise(84,9,2)*.33+noise(44,6,8)*.25
# Smooth coat: fine hairs that lie flat, gathered in strokes, and a few soft partings.
stroke=noise(26,5,3);h=(fine-.5)*.0011+(stroke-.5)*.0020;save('smooth',h-h.min(),np.clip(.5+(fine-.5)*1.15+(stroke-.5)*.55,0,1),1.1)
# Long coat: soft pointed tufts that lie over each other, each made of fine strands that follow it to the tip.
def tufts(nx,ny,long_,wide,seed):
 r=np.random.RandomState(seed);H=np.zeros((S,S));L=np.zeros((S,S));Q=np.zeros((S,S));I=np.zeros((S,S));best=np.full((S,S),-1.)
 for j in range(ny):
  for i in range(nx):
   cx=(i+.5*(j%2)+r.uniform(-.3,.3))*WIDE/nx;cy=(j+r.uniform(-.35,.35))*WIDE/ny;l=long_*r.uniform(.8,1.25);w=wide*r.uniform(.8,1.25);lean=r.uniform(-.22,.22);f=r.uniform(-.5,.5);n=r.rand()
   dx=(x-cx+WIDE/2)%WIDE-WIDE/2;dy=(y-cy+WIDE*.5)%WIDE-WIDE*.5;t=dy/l;T=np.clip(t,0,1);c=dx-lean*dy*T-f*w*np.sin(T*3.4);W=w*np.clip(np.minimum(1.,.55+T*1.3),0,1)*np.sqrt(np.clip(1-T**2.2,1e-6,1));e=c/np.maximum(W,1e-5);on=(t>0)&(t<1)&(np.abs(e)<1)
   # What starts higher up lies on top, and thins out towards its edges.
   h=np.where(on,smooth(0,.55,T)*np.clip(1-e*e,0,1)**.75,0);top=np.where(on,h*(1-.25*T)+.12*T,-1);win=top>best;best=np.where(win,top,best);H=np.where(win,h,H);L=np.where(win,T,L);Q=np.where(win,e,Q);I=np.where(win,n,I)
 return H,L,Q,I
H,L,Q,I=tufts(11,8,.082,.0165,5);fan=lumps(9,3,31,x/WIDE,y/WIDE);strand=.5+.5*np.sin(Q*7.5+I*40+fan*3)*.6+.4*(lumps(110,6,7,x/WIDE,y/WIDE)-.5);H=blur(H,5);strand=blur(strand,1);low=blur(H,20)
h=H*.0062+(strand-.5)*.0011;save('long',h,np.clip(.50+(H-low)*.62+(strand-.5)*.40+(I-.5)*.10+(L-.4)*.16,0,1),.62)
# Curls: soft rings of many sizes, thrown close together so that no pattern shows.
r=np.random.RandomState(9);H=np.zeros((S,S));R=np.zeros((S,S));spots=[]
for n in range(4000):
 p=r.rand(2)*WIDE;w=r.uniform(.0125,.0225)
 if all(np.hypot(*((p-q[:2]+WIDE/2)%WIDE-WIDE/2))>(w+q[2])*.52 for q in spots):spots.append((p[0],p[1],w))
for cx,cy,w in spots:
 f=r.uniform(0,6.28);turn_=r.choice([-1,1]);k=r.uniform(.80,1.);q=r.uniform(.72,1.);an=r.uniform(0,3.14);dx=(x-cx+WIDE/2)%WIDE-WIDE/2;dy=(y-cy+WIDE/2)%WIDE-WIDE/2;ex=dx*np.cos(an)+dy*np.sin(an);ey=(-dx*np.sin(an)+dy*np.cos(an))/q;d=np.hypot(ex,ey)/w;h=np.clip(1-d*d,0,1)**.62*.0088*k;a=np.arctan2(ey,ex);win=h>H;H=np.where(win,h,H);R=np.where(win,np.sin(d*7.5+turn_*a+f)*np.clip(1.15-d,0,1),R)
H=blur(H,5);R=blur(R,2);low=blur(H,18);h=H+R*.0010;save('curl',h,np.clip(.54+(H-low)*60+R*.20,0,1),.62)
