"""The player's own wardrobe: every hairstyle, shirt, shoe and hat as a piece of its own on the same bones, made with
the same hands as the other people (folk.py). Most pieces are saved as a mask, red for the first colour, green for
the second and blue for what never changes, so the game can dye them. The list comes from tools/robe.py."""
import os,sys
HERE=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[HERE,os.path.join(HERE,'..')]
from folk import *
import folk,robe
OUT=os.path.join(ROOT,'client/art/robe');A0='cccccc';NONE='000000'
def near_(d,r,c,on,col):on(step(r,r*.86,d),col)
def grid(ang,z0,b,s,odd=.5):
 q=np.stack([ang*.16,z0],1)/(s*b);i=np.floor(q[:,1]);u=q[:,0]+odd*(i%2);return u-np.floor(u)-.5,q[:,1]-i-.5,np.floor(u)+i*7
def paw_(u,v,k=1.):
 d=np.hypot(u,(v+.10*k)*1.15)/(.20*k)
 for x,y in((-.24,.10),(-.09,.24),(.09,.24),(.24,.10)):d=np.minimum(d,np.hypot((u-x*k)*1.15,v-y*k)/(.085*k))
 return step(1.08,.94,d)
def star_(u,v,r=.42):
 a=np.arctan2(u,v);R=np.hypot(u,v);w=np.abs(((a/(2*pi/5))%1)-.5)*2;return step(1.06,.94,R/(r*(.45+.55*w**1.3)+1e-6))
def heart_(u,v):return step(.12,-.12,(u*u+v*v-1)**3-u*u*v**3*1.4)
def flower_(u,v,r=.36):
 a=np.arctan2(u,v);R=np.hypot(u,v);return step(1.06,.92,R/(r*(.72+.28*np.abs(np.cos(a*2.5))))),step(.13,.10,R)
def m(f):MORE[f.__name__[2:]]=f;return f
@m
def p_paw(on,ang,z0,x,y,b,s,rgb):on(paw_(x/(.16*b),(z0-.915*b)/(.16*b))*step(-.05,-.08,y),s)
@m
def p_star(on,ang,z0,x,y,b,s,rgb):on(star_(x/(.17*b),(z0-.915*b)/(.17*b))*step(-.05,-.08,y),s)
@m
def p_flower(on,ang,z0,x,y,b,s,rgb):
 u,v,i=grid(ang,z0,b,.075);f,c=flower_(u,v);on(f,s);on(c,rgb('ffffff')*s.max())
@m
def p_flowers(on,ang,z0,x,y,b,s,rgb):
 u,v,i=grid(ang,z0,b,.085);f,c=flower_(u,v,.34);on(f,s);on((np.abs(z0-.385*b)<.009*b)*1.,s)
@m
def p_jeans(on,ang,z0,x,y,b,s,rgb):
 for px,pz,r in((.085,.36,.046),(-.075,.30,.036),(-.10,.50,.030)):
  d=np.maximum(np.abs(x-px*b),np.abs(z0-pz*b))/(r*b);on(step(1.02,.96,d)*(y<0)*1.,s);on(step(.80,.84,d)*step(.93,.89,d)*(y<0)*.5,s*.45)
@m
def p_rainbow(on,ang,z0,x,y,b,s,rgb):
 for i,c in enumerate(('e8505b','ff9a3d','ffd84a','7cc242','4fb0e8','7a6ad0','e06ab8')):on(step(.004*b,.001*b,np.abs(((1.06*b-z0)/(.034*b)-i)%7-.5)*.034*b-.017*b)*1.,rgb(c))
@m
def p_galaxy(on,ang,z0,x,y,b,s,rgb):
 q=np.stack([ang*.16,z0,0*z0],1);on(step(.45,.75,noise(q,9/b,31))*.65,rgb('7a5ad0'));on(step(.55,.80,noise(q,13/b,32))*.5,rgb('e070c0'))
 u,v,i=grid(ang,z0,b,.058,.37);k=(np.sin(i*12.9898)*43758.5453)%1;on(star_(u-(k-.5)*.4,v,.12+.22*k)*(k>.25),rgb('fff3c0'))
@m
def p_gold(on,ang,z0,x,y,b,s,rgb):on(step(.45,.9,np.sin(z0*46/b+ang*2.2))*.55,rgb('fff0a8'));u,v,i=grid(ang,z0,b,.05);on(step(.09,.06,np.hypot(u,v)),rgb('fffbe0'))
@m
def p_nordic(on,ang,z0,x,y,b,s,rgb):
 w=rgb('fff6e6');g=rgb('2f6a4a');t=1.0*b-z0;u=(ang*.16/(.030*b))%1-.5
 on(np.abs(t-.0*b)<.0045*b,w);on(step(.5,.42,np.abs(u)*1.0+np.abs(t-.030*b)/(.030*b))*(np.abs(t-.030*b)<.016*b),w);on(np.abs(t-.060*b)<.0045*b,w)
 a=((ang*.16/(.098*b)+.5)%1-.5)*.098;v=(z0/b-.875);tree=(np.abs(a)<(.034-(v+.028)*.55))*(v>-.028)*(v<.034);on(tree*1.,g);on((np.abs(a)<.005)*(v>-.040)*(v<=-.028),rgb('7a5238'));on(star_(a*24,(v-.040)*24,.36),rgb('ffd84a'))
 on(np.abs(z0-.805*b)<.0045*b,w);on(step(.5,.42,np.abs(u)+np.abs(z0-.775*b)/(.030*b))*(np.abs(z0-.775*b)<.016*b),w);on(np.abs(z0-.745*b)<.0045*b,w)
 q,r,i=grid(ang,z0,b,.030);on(step(.13,.08,np.hypot(q,r))*(z0<.735*b),w)
@m
def p_santa(on,ang,z0,x,y,b,s,rgb):
 w=rgb('fffaf2');fz=.02*noise(np.stack([x,y,z0],1),90/b,3);on(step(.036,.030,np.abs(x)+fz)*step(-.03,-.06,y)*(z0<1.03*b),w);on(step(.700,.692,z0/b+fz)*(np.abs(x)<.25*b)*(z0<.72*b),w)
 on((np.abs(z0-.775*b)<.020*b)*(np.abs(x)<.24*b),rgb('2a2522'));d=np.maximum(np.abs(x)/.034,np.abs(z0/b-.775)/.028);on(step(1.05,.97,d)*step(.55,.62,d)*(y<0),rgb('ffcf55'))
@m
def p_sequin(on,ang,z0,x,y,b,s,rgb):
 u,v,i=grid(ang,z0,b,.021);k=(np.sin(i*12.9898+np.floor(z0*61/b)*3.1)*43758.5453)%1;on(step(.50,.40,np.hypot(u,v))*.8,rgb('6a78d8'));on(step(.42,.30,np.hypot(u,v))*(k>.66),rgb('c9d6ff'));on(step(.42,.30,np.hypot(u,v))*(k<.10),rgb('ffe9a0'))
@m
def p_hearts(on,ang,z0,x,y,b,s,rgb):u,v,i=grid(ang,z0,b,.070);on(heart_(u*3.3,v*3.3),np.where(((i%2)==0)[:,None],s,rgb('fffaf0')))
@m
def p_cloud(on,ang,z0,x,y,b,s,rgb):
 u,v,i=grid(ang,z0,b,.094)
 for a,c,r in((-.16,-.03,.13),(.02,.05,.17),(.18,-.03,.12)):d=np.hypot(u-a,v-c);on(step(.030,.012,np.abs(d-r))*(v>-.13),s)
 on(step(.030,.012,np.abs(v+.13))*(np.abs(u)<.29),s);on(step(.012*b,.008*b,np.abs(np.abs(x)-.010*b))*step(-.03,-.06,y),s)
 for h in(.98,.90,.82,.74):on(step(.012*b,.008*b,np.abs(z0-h*b))*(np.abs(x)<.045*b)*step(-.03,-.06,y),s)
@m
def p_eggs(on,ang,z0,x,y,b,s,rgb):
 u,v,i=grid(ang,z0,b,.078);d=np.hypot(u/.27,(v)/(.36-.09*v));k=np.floor(i)%4
 for n,c in enumerate(('9a7ad8','7cc8b0','f58ab0','6fb4e8')):on(step(1.05,.95,d)*(k==n),rgb(c))
 on(step(1.0,.92,d)*(np.abs(v+.03*np.sign(np.sin(u*42)))<.055),rgb('fffaf0'))
@m
def p_bunad(on,ang,z0,x,y,b,s,rgb):
 vest=(np.abs(ang)<1.62)|(np.abs(x)<.15*b);arm=np.abs(x)>.172*b;v=(~arm)*(z0<1.025*b)*(z0>.60*b);neck=(np.abs(x)<(z0/b-.93)*.55)*(y<0)*(z0>.93*b);v=v*(~neck);on(v*1.,rgb('b32f35'))
 edge=step(.012,.007,np.abs(np.abs(x)/b-(z0/b-.93)*.55))*(z0>.93*b)*(y<0)*(~arm);on(edge,rgb('ffcf55'))
 for q,h in((-1,.88),(1,.88),(-1,.77),(1,.77)):
  f,c=flower_((x/b-q*.078)/.085,(z0/b-h)/.085,.42);g=(y<0)*(~arm);on(f*g,rgb('fff3dc'));on(c*g,rgb('ffcf55'));on(step(.024,.018,np.hypot(x/b-q*.078-.038,z0/b-h+.034))*g,rgb('5fa05a'));on(step(.024,.018,np.hypot(x/b-q*.078+.038,z0/b-h+.034))*g,rgb('5fa05a'))
 for h in(.90,.84,.78,.72):on(step(.0125*b,.0095*b,np.hypot(x,z0-h*b))*(y<0),rgb('e6e9ee'))
@m
def p_meadow(on,ang,z0,x,y,b,s,rgb):
 u,v,i=grid(ang,z0,b,.066,.41);k=np.floor(i)%5
 for n,c in enumerate(('4f7fd8','f0567a','ffd84a','8a6ad8','ff8a3d')):f,e=flower_(u,v,.27);on(f*(k==n),rgb(c));on(e*(k==n)*.9,rgb('fff6d0'))
 on(step(.045,.02,np.abs(v+.38+.05*np.sin(u*9)))*(np.abs(u)<.34),rgb('7cb35a'))
@m
def p_paws(on,ang,z0,x,y,b,s,rgb):u,v,i=grid(ang,z0,b,.080);on(paw_(u,v,1.15),s)
@m
def p_ribs(on,ang,z0,x,y,b,s,rgb):
 w=rgb('f3f0e6');front=(y<-.02)*(np.abs(x)<.165*b);on(step(.016*b,.011*b,np.abs(x))*front*(z0<1.0*b)*(z0>.70*b),w)
 for h in(.985,.935,.885,.835):on(step(.0135*b,.0095*b,np.abs(z0-(h*b-.38*np.abs(x)**1.5/b**.5)))*front*(np.abs(x)<(.135 if h>.86 else .110)*b),w)
 arm=np.abs(x)>.18*b;on(arm*step(.014,.009,np.abs(np.abs(ang)-.05)*.16)*(y<.03)*step(-.1,.3,np.sin(z0*28/b)+.6),w)
@m
def p_stars(on,ang,z0,x,y,b,s,rgb):u,v,i=grid(ang,z0,b,.075,.43);k=(np.sin(i*12.9898)*43758.5453)%1;on(star_(u,v,.16+.24*k),s);on((np.abs(z0-.225*b)<.010*b)*1.,s)
@m
def p_border(on,ang,z0,x,y,b,s,rgb):
 on((np.abs(z0-.30*b)<.066*b)*1.,rgb('b32f35'));[on((np.abs(z0-h*b)<.0055*b)*1.,rgb('ffcf55')) for h in(.234,.366)];u=(ang*.16/(.058*b))%1-.5;v=(z0/b-.30)/.095;f,c=flower_(u,v,.40);on(f*(np.abs(v)<.6),rgb('fff3dc'));on(c*(np.abs(v)<.6),rgb('ffcf55'))
@m
def p_santa2(on,ang,z0,x,y,b,s,rgb):on(step(.165*b,.155*b,z0+.02*noise(np.stack([x,y,z0],1),90/b,3)),rgb('fffaf2'))
MORE['santa_low']=p_santa2
def cape(p):
 b=p.b;C=p.L('cape')
 for r in range(9):
  for i in range(17):
   u=i/16-.5;t=r/8;wide=.15+.16*t;f=lambda t_,i_:V((i_/16-.5)*2*(.13+.15*t_),(.118+.10*t_+.026*sin(i_*1.7)*t_-.05*(2*(i_/16-.5))**2),1.045-.62*t_)*b
   if r<8:C.rod(f(t,i),f((r+1)/8,i),.0185*b,.0185*b,'chest' if t<.5 else 'hips','cape',bone2='hips' if t<.5 else 'hips')
 for q in(-1,1):lock(C,[V(q*.13,.085,1.055)*b,V(q*.105,.0,1.10)*b,V(q*.055,-.088,1.045)*b],.020*b,.020*b,'chest','cape')
 C.egg(V(0,-.105,1.035)*b,V(.062,.020,.022)*b,'chest','clasp')
def wings(p):
 b=p.b;W=p.L('wings')
 for q in(-1,1):
  for cx,cz,rx,rz,rot in((.215,1.10,.205,.115,-.62),(.175,.86,.150,.085,.50)):W.egg(V(q*cx,.165,cz)*b,V(rx,.013,rz)*b,'chest','wing',(0,q*rot,0))
  W.rod(V(0,.13,.97)*b,V(q*.09,.160,1.02)*b,.016,.012,'chest','wing')
def lens(p,kind):
 h=p.h;c=p.hc;H=lambda x,y,z:c+V(x,y,z)*h;G=p.L('metal')
 for q in(-1,1):
  if kind==1:G.egg(H(q*.076,-.206,.036),V(.056,.010,.054)*h,'head','lens',(0,0,q*.28))
  else:
   for x,z,r in((-.026,.052,.040),(.026,.052,.040),(0,.030,.044),(0,.006,.026),(0,-.012,.014)):G.egg(H(q*.080+x*1.25,-.208+.016*(abs(q*.08+x)/.13)**2,z),V(r*1.15,.013,r)*h,'head','lens')
def look_of(k,a=None,b=None):
 """What folk.py needs to know. a and b replace the two colours."""
 l=k['look'];d={**D,'id':k['id'],'style':l.get('style','none'),'pattern':l.get('pattern','none'),'second':b or l.get('b','fff6e6')}
 A=a or l.get('a','57a9a6')
 for q in('shirt','legs','extra','beard','lowpat'):
  if q in l:d[q]=l[q]
 if 'glasses' in l:d['glasses']=A
 if 'hat' in l:d['hat']=[l['hat'][0],A]
 if k['slot']=='hair' and k.get('under'):d['hat']=['none',A]
 if d.get('lowpat')=='santa':d['lowpat']='santa_low'
 d.update(top=A,low=A,hair=A,tint=A,shoe=l.get('shoe','')+A);return d
def make(p,k):
 slot=k['slot'];l=k['look']
 if slot=='body':body(p)
 elif slot=='beard':p.k['style']='only';hair(p)
 elif slot=='hair':hair(p)
 elif slot in('top','low','shoe'):clothes(p);things(p)
 elif slot=='hat' and l.get('style')=='scarf':
  hair(p);c=p.hc;h=p.h;C=p.L('cloth')
  # This body has its ears; the cloth lies over them.
  for q in(-1,1):C.egg(c+V(q*.200,.010,-.020)*h,V(.050,.072,.088)*h,'head','cloth')
 else:
  things(p)
  if l.get('lens'):lens(p,l['lens'])
  if l.get('cape'):cape(p)
  if l.get('wings'):wings(p)
WANT=dict(hair=['hair','band'],beard=['hair'],top=['top','small'],low=['low'],shoe=['shoe'],hat=['hat'],body=['skin'])
base_paint=folk.paint
def colour(d,p,nme,P,N,ao,k):
 l=k['look']
 if nme=='cape':
  C=np.ones((len(P),3))*rgb(d['tint'])*(1+.10*np.sin(P[:,0]*70))[:,None];inside=step(.0,-.3,N[:,1])[:,None]*(P[:,1]>.05)[:,None];C=C*(1-inside)+rgb(d['second'])*inside;clasp=(P[:,1]<-.095)[:,None];C=np.where(clasp,rgb('ffcf55')*(rgb(d['tint']).max()+rgb(d['second']).max()<.01),C);return np.clip(C*(.55+.45*ao[:,None]),0,1)
 if nme=='wings':
  x=np.abs(P[:,0]);z=P[:,2];t=np.clip((x-.05)/.36,0,1)[:,None];C=rgb('bff0ff')*(1-t)+rgb('f3b8f0')*t;v=np.sin(np.arctan2(z-1.0,x)*17+x*8);C=C*(1-.0)+(rgb('ffffff')-C)*step(.86,.97,v)[:,None]*.9;q=step(.82,.88,noise(P,38,4))[:,None];C=C*(1-q)+rgb('fffbe0')*q;return np.clip(C*(.80+.2*ao[:,None]),0,1)
 C=base_paint(d,p,nme,P,N,ao)
 if nme=='metal' and l.get('lens'):
  c=p.hc;h=p.h;X=(P-c)/h;glass=np.zeros(len(P))
  for q in(-1,1):glass=np.maximum(glass,step(.053,.049,np.hypot(X[:,0]-q*.076,X[:,2]-.036)) if l['lens']==1 else np.where(np.abs(X[:,0]-q*.08)<.09,1.,0.)*(X[:,1]<-.17))
  if l['lens']==1:
   sh=step(.02,.045,X[:,2]-.036+.4*(np.abs(X[:,0])-.076))[:,None];col=rgb('242a33')*(1-sh)+rgb('5d7488')*sh;keep=1. if rgb(d['tint']).max()+rgb(d['second']).max()<.01 or k['mode']=='own' else 0.;C=C*(1-glass[:,None])+col*glass[:,None]*keep
  else:
   sh=step(.045,.065,X[:,2]+.35*(X[:,0]%.16-.08))[:,None];C=np.where(glass[:,None]>.5,rgb(d['tint'])*(1+.35*sh),C)
 return C
def person(k,a=None,b=None):
 d=look_of(k,a,b);p=Person({**D,**d});return p,p.k
def piece(k):
 for coll in(bpy.data.objects,bpy.data.meshes,bpy.data.armatures,bpy.data.materials,bpy.data.images):
  for o in list(coll):coll.remove(o)
 skin=k['slot']=='body';p,d=person(k);
 if skin:d.update(shirt='tee',legs='shorts',style='none',grin=1)
 make(p,k);want=k['look'].get('layers') or WANT[k['slot']];joints=list(p.joints);parts=[];wts=[];names=[]
 for nme in want:
  B=p.layers.get(nme)
  if not B or not B.parts:continue
  bpy.ops.object.select_all(action='DESELECT');o=B.mesh(dict(VOXEL,cape=.0105,wings=.0065).get(nme,.0105 if nme in('skin','hair') else .0115),{'skin':5,'hair':3,'brow':2,'metal':2,'small':2,'wings':2}.get(nme,5))
  n=len(o.data.polygons)*2;m_=o.modifiers.new('d','DECIMATE');m_.ratio=min(1,dict(BUDGET,cape=1500,wings=1300).get(nme,800)/max(1,n));bpy.ops.object.modifier_apply(modifier='d');bpy.ops.object.shade_smooth()
  co=np.array([v.co[:] for v in o.data.vertices]);wts.append(weights(B,co,joints));o.data.materials.clear();o.data.materials.append(bpy.data.materials.new(nme));parts.append(o);names.append(nme)
 bpy.ops.object.select_all(action='DESELECT');[o.select_set(True) for o in parts];bpy.context.view_layer.objects.active=parts[0]
 if len(parts)>1:bpy.ops.object.join()
 o=bpy.context.view_layer.objects.active;W=np.concatenate(wts);names=[m_.name.split('.')[0] for m_ in o.data.materials];S=1024 if skin else 512;pos,nor,aos,lay=chart(o,d,p,names,S);any_=lay>=0
 def picture(a=None,b=None,who=None):
  dd=dict(who or look_of(k,a,b));dd={**D,**dd};
  if k['slot']=='beard':dd['style']='only'
  im=np.zeros((S,S,3))
  for i,nme in enumerate(names):
   s=lay==i
   if s.any():N=nor[s];N=N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-9);im[s]=colour(dd,p,nme,pos[s],N,np.clip(aos[s],0,1),k)
  return im
 path=lambda n:os.path.join(OUT,n+'.png');im=np.ones((S,S,4));third=None
 if skin:
  for i,tone in enumerate(robe.SKIN):
   plain=picture(who={**d,'skin':tone,'freckles':0});dots=picture(who={**d,'skin':tone,'freckles':1});im[...,:3]=plain;im[...,3]=1-np.clip(np.abs(plain-dots).sum(2)/np.maximum(plain.sum(2)*.45,.05),0,1);spread(im,any_,path('skin%d'%i))
 elif k['mode']=='own':im[...,:3]=picture();spread(im,any_,path(k['id']))
 else:
  z=picture(NONE,NONE);A=np.clip(picture(A0,NONE)-z,0,1).mean(2);B_=np.clip(picture(NONE,A0)-z,0,1).mean(2);lum=z.max(2);hot=lum>.12;third=[round(float(v),3) for v in (z[hot].mean(0)/z[hot].mean(0).max() if hot.sum()>12 else (1,1,1))]
  im[...,0]=A;im[...,1]=B_;im[...,2]=np.where(hot,lum,0);spread(im,any_,path(k['id']))
 ix=np.zeros(len(o.data.polygons),int);o.data.polygons.foreach_set('material_index',ix);o.data.materials.clear();o.data.materials.append(bpy.data.materials.new('body'));o.name=k['id'];o.data.name=k['id']
 bind=skeleton(p,joints);bind(o,W)
 if skin:eyeballs(p,joints,bind)
 bpy.ops.object.select_all(action='SELECT');bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,k['id']+'.glb'),export_format='GLB',use_selection=True,export_animations=False,export_yup=True,export_apply=False,export_image_format='NONE',export_skins=True,export_def_bones=False,export_all_influences=False)
 print('PIECE',k['id'],len(o.data.polygons),'triangles',json.dumps(third))
if __name__=='__main__':
 args=sys.argv[sys.argv.index('--')+1:];part,parts=int(args[0]),int(args[1]);only=args[2].split(',') if len(args)>2 and args[2] else None
 os.makedirs(OUT,exist_ok=True)
 jobs=[dict(id='body',slot='body',mode='own',look={})]+[dict(id='brow',slot='brow',mode='two',look=dict(layers=['brow']))]+[{**d,'id':k} for k,d in robe.P.items() if d['mode']!='pet']+[dict(id='r_%s_h'%s,slot='hair',mode='two',under=1,look=dict(style=s)) for s in sorted(set(robe.UNDER.values()))]
 for k in [q for q in jobs if not only or q['id'] in only][part::parts]:
  if k['slot']=='brow':
   k['slot']='body_';make_=make;globals()['make']=lambda p,k:body(p);piece(k);globals()['make']=make_
  else:piece(k)
