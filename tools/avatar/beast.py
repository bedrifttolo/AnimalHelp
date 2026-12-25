"""Dogs and cats, made the same way as the people: one closed form from soft volumes, sculpted locks, and a mouth that opens.
The measures, the joints and the places come from tools/blender/pets.py, so that every pose, hat and collar fits as before.
The coat is not painted in colours. It is stored as areas, and the game fills them with the colours of each animal:
 red = the dark marks, green = the light areas, blue = dark lines round the eyes, along the mouth and between the toes.
Blender Z up, nose towards -Y. Run: blender -b -P tools/avatar/beast.py -- [part n of m | names]"""
import os,sys,json,math
import numpy as np
HERE=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[HERE,os.path.join(HERE,'..','blender')]
from form import *
import form
import bpy
import pets as old
OUT=os.path.join(HERE,'..','..','client/art/pets');SIZE=512
SMOOTH=dict(body=.050,neck=.050,bib=.030,head=.030,cheek=.030,muzzle=.018,chin=.016,bridge=.024,brow=.012,ear=.014,leg=.022,paw=.007,tail=.024)
HEAD=('head','cheek','muzzle','bridge','brow')
def part(P,q):
 if q[0]=='egg':return ell(P,q[1],q[2],q[3])
 return rod(P,q[1],q[2],q[3],q[4],q[7])
def joined(P,parts,k):
 d=None
 for q in parts:e=part(P,q);d=e if d is None else smin(d,e,k)
 return d if d is not None else np.full(len(P),9.)
def mouth(k,B,g):
 """The snout is one closed form. It is cut along the lips, so a shut mouth cannot be seen, and the part below can open."""
 mz,tip,sn=g['mz'],g['tip'],g['sn'];cat=k['cat'];lip=mz[2]-sn*(.40 if not cat else .56);corner=mz[1]+(.024 if not cat else .006);end=min(tip[1],mz[1])-sn*(.90 if not cat else .60);rise,cupid=(.40,.09) if not cat else (.34,.17)
 pivot=V(0,corner,lip+rise*sn);B.joints['jaw']=(pivot,'head');B.joints['lips']=(V(sn,end,lip),'head')
 # Lower on the sides than under the nose, and up again in the corners: a mild smile. The game draws its line by the same rule.
 def line(P):return lip+sn*(rise*np.clip((P[:,1]-end)/(corner-end),0,1.2)**2.2+cupid*np.exp(-(P[:,0]/(.15*sn))**2))
 return dict(pivot=pivot,lip=lip,sn=sn,end=end,line=line,corner=corner-max(sn*(.26 if not cat else .12),(corner-end)*(.20 if not cat else 0)))
class Beast:
 def __init__(s,k):
  s.k=k={**old.D,**k};k.setdefault('marks',[]);s.B,s.g=old.sculpt(k);s.m=mouth(k,s.B,s.g);B,g,m=s.B,s.g,s.m
  s.groups={}
  # Tufts on the cheeks only show beside upright ears.
  if k['ear'] in('flop','long','button','rose'):B.parts=[q for q in B.parts if not(q[6]=='cheek' and q[0]=='rod')] if not k.get('veil') else B.parts
  for q in B.parts:
   # Locks are laid on last, so their tips stand free of the outline.
   lock=q[0]=='rod' and abs(q[4]/q[3]-.4)<1e-6
   s.groups.setdefault('lock'+q[6] if lock else q[6]+(q[5][-1] if q[6] in('leg','paw','ear') else ''),[]).append(q)
  F=k['fluff']
  s.eyes=[(n,g['ey']+V(q*g['ex'],-g['er']*.10,0),q) for q,n in((-1,'R'),(1,'L'))]
 def snout(s,P):
  """Only the snout and what is under it: that is what the jaw takes along."""
  G=s.groups;d=smin(joined(P,G['muzzle'],.026 if not s.k['cat'] else .016),joined(P,G['chin'],.012),.016)
  return smin(d,joined(P,G['lockmuzzle'],.046),.034) if 'lockmuzzle' in G else d
 def eyelid(s,P,c,q):
  er=s.g['er'];T=turn(0,0,q*(.42 if not s.k['cat'] else .36));L=(P-c)@T;return L,er
 def upper(s,P):
  """The whole animal."""
  G=s.groups;J=lambda n,k=None:joined(P,G.get(n,[]),k or SMOOTH[n.rstrip('LR')]);d=smin(J('body'),J('neck'),.055)
  if 'lockbib' in G:d=smin(d,J('lockbib',.040),.045)
  if 'lockbody' in G:d=smin(d,J('lockbody',.050),.050)
  h=J('head')
  if 'lockcheek' in G:h=smin(h,J('lockcheek',.045),.045)
  for n,k in(('cheek',.040),('bridge',.022),('muzzle',.026 if not s.k['cat'] else .016),('chin',.016),('brow',.012)):
   if n in G:h=smin(h,J(n),k)
  if 'lockbrow' in G:h=smin(h,J('lockbrow',.026),.030)
  # Sockets with a soft lid around, so that the eyes sit in the face and not on it.
  for n,c,q in s.eyes:
   L,er=s.eyelid(P,c,q);r=np.hypot(L[:,0],L[:,2]/1.06);lid=np.hypot(r-er*1.05,(L[:,1]+er*.02)*.9)-er*.17;h=smin(h,lid,er*.42);h=smax(h,-ell(P,c+V(0,-er*.02,0),V(er*1.01,er*.62,er*1.07),turn(0,0,q*(.42 if not s.k['cat'] else .36))),.004)
  d=smin(d,h,.045)
  for n in 'LR':
   e=J('ear'+n);d=smin(d,e,.016);l=smin(J('leg'+n),J('paw'+n),.014);d=smin(d,l,.030)
  d=smin(d,J('tail'),.020)
  if 'locktail' in G:d=smin(d,J('locktail',.034),.036)
  if 'lockleg' in G:d=smin(d,J('lockleg',.022),.032)
  if 'lockmuzzle' in G:d=smin(d,J('lockmuzzle',.046),.034)
  return d
 def whole(s,P):
  return s.upper(np.asarray(P))
 # ---------------------------------------------------------------- what a place belongs to
 def tags(s,P):
  D=np.stack([part(P,q) for q in s.B.parts],1);s.D=D;W=np.exp(-np.clip(D-D.min(1,keepdims=True),0,1)/.012);W/=W.sum(1,keepdims=True);t={k:np.zeros(len(P)) for k in old.TAGS}
  for i,q in enumerate(s.B.parts):t[q[6]]+=W[:,i]
  return t
 def weights(s,P,low):
  """low: what lies under the lips, in front of the corner of the mouth."""
  B=s.B;names=list(B.joints);t=s.tags(P);D=s.D;W=np.zeros((len(P),len(names)));near=D-D.min(1,keepdims=True);e=np.exp(-np.clip(near,0,1)/.020)
  for i,q in enumerate(B.parts):
   if q[8]:ab=q[2]-q[1];u=np.clip(((P-q[1])@ab)/(ab@ab),0,1);W[:,names.index(q[5])]+=e[:,i]*(1-u);W[:,names.index(q[8])]+=e[:,i]*u
   else:W[:,names.index(q[5])]+=e[:,i]
  W/=W.sum(1,keepdims=True)
  # The jaw goes along from the corner of the mouth forwards, and most well below the lips. In the corner itself the lips
  # hold together, so the mouth opens like a wedge and never like a slit.
  m=s.m;sn=m['sn'];y=P[:,1]-m['pivot'][1];u=step(sn*.45,-sn*.30,y);below=step(0,-sn*.32,P[:,2]-m['line'](P));on=step(sn*.50,sn*.08,s.snout(P));ramp=step(m['corner'],m['corner']-sn*.60,P[:,1])
  j=np.where(low,u*np.maximum(on,ramp)*np.maximum(below,ramp),u*below*on);W*=1-j[:,None];W[:,names.index('jaw')]+=j
  tr=t['body']+t['bib'];y=P[:,1];yc,ym,yh=[B.joints[b][0][1] for b in('chest','spine','pelvis')];u=np.interp(y,[yc,ym,yh],[0,1,2]);bw=np.stack([np.clip(1-u,0,1),1-np.abs(u-1),np.clip(u-1,0,1)],1)
  keep=1-np.clip(tr*1.2,0,1);W/=W.sum(1,keepdims=True)+1e-12;tot=W[:,[names.index(b) for b in('chest','spine','pelvis')]].sum(1)
  for i,b in enumerate(('chest','spine','pelvis')):j=names.index(b);W[:,j]=W[:,j]*keep+tot*bw[:,i]*(1-keep)
  top=np.sort(W,1)[:,-4][:,None];W[W<np.maximum(top,.02)]=0;return W/W.sum(1,keepdims=True)
 # ---------------------------------------------------------------- how the hair lies: across and along, in metres
 def flow(s,P,kind):
  B,g=s.B,s.g
  if kind==0:
   c=B.joints['spine'][0][2];a=np.arctan2(P[:,0],P[:,2]-c);r=g['cz']*.95;return a*r,P[:,1]+.42*np.abs(a)*r,2*np.pi*r
  if kind==5:return P[:,0],-P[:,2],9.
  if kind==1:
   # Legs: down.
   fore=P[:,1]<(g['y0']+g['y1'])/2;q=np.where(P[:,0]<0,-1,1);x=np.where(fore,g['cx']*.62,abs(B.joints['huL'][0][0]))*q;y=np.where(fore,g['y0']+.06,g['y1']-.03);r=.055;a=np.arctan2(P[:,0]-x,-(P[:,1]-y));return a*r,-P[:,2],2*np.pi*r
  if kind==2:
   # The head: outwards from the nose.
   o=g['nose']+V(0,-.01,0);d=P-o;a=np.arctan2(d[:,0],d[:,2]);r=g['hr']*.62;return a*r,norm(d),2*np.pi*r
  if kind==3:
   q=np.where(P[:,0]<0,-1,1)[:,None];b=np.where(q<0,B.joints['earR'][0],B.joints['earL'][0]);d=P-b;far=s.ear_end;w=unit(far)[None]*np.concatenate([q,np.ones_like(q),np.ones_like(q)],1);v=(d*w).sum(1);side=np.cross(w,V(0,1,0));side=unit(side);return (d*side).sum(1)+d[:,1]*.5,v,9.
  T=[B.joints['tail%d'%i][0] for i in(1,2,3)]+[B.tailend];best=np.full(len(P),9.);v=np.zeros(len(P));u=np.zeros(len(P));l=0.
  for a,b in zip(T,T[1:]):
   ab=b-a;L=max(norm(ab),1e-6);w=ab/L;k=np.clip((P-a)@w,-.05,L+.05);R=P-a-k[:,None]*w;d=norm(P-a-np.clip(k,0,L)[:,None]*w);x=unit(np.cross(w,V(1,0,0)));y=np.cross(w,x);h=d<best;best=np.minimum(best,d);u=np.where(h,np.arctan2(R@y,R@x),u);v=np.where(h,l+k,v);l+=L
  r=.045;return u*r,v,2*np.pi*r
 def kinds(s,P):
  t=s.tags(P);A=np.stack([t['body']+t['neck']+t['bib'],t['leg']+t['paw'],t['head']+t['cheek']+t['muzzle']+t['chin']+t['bridge']+t['brow'],t['ear'],t['tail']],1);z=A.argmax(1);front=(t['bib']>.35)|((P[:,1]<s.g['che'][1]-.075)&(np.abs(P[:,0])<s.g['cx']*.95));return np.where((z==0)&front,5,z)
 # ---------------------------------------------------------------- how long the hair can grow at each place
 def length(s,P):
  """0 on the snout, the paws and round the eyes. 1 on the chest, the back and the tail."""
  g=s.g;hr=g['hr'];t=s.tags(P);face=step(hr*1.02,hr*1.80,norm(P-(g['hc']+V(0,-hr*.75,-hr*.15))));low=step(g['leg']*.10,g['leg']*.62,P[:,2]);L=face*mix(.18,1.,low);return np.clip(L*(1-t['paw'])*(1-t['chin'])*(1-.55*t['ear']),0,1)
# ------------------------------------------------------------------ the coat as areas
def areas(b,P,N):
 """Dark marks, light areas and lines, from the same rules as before."""
 k,B,g=b.k,b.B,b.g;t=b.tags(P);T=[B.joints['tail%d'%i][0] for i in(1,2,3)]+[B.tailend];best=np.full(len(P),9.);tt=np.zeros(len(P))
 for i in range(3):ab=T[i+1]-T[i];u=np.clip(((P-T[i])@ab)/(ab@ab),0,1);d=norm(P-T[i]-u[:,None]*ab);h=d<best;tt[h]=(i+u[h])/3;best=np.minimum(best,d)
 # The painter of the old coats works with colours: pure red, green and blue tell the areas apart.
 K=dict(k);third='00ff00' if 'calico' in k['marks'] else '000000';K['coat']=['000000','ff0000','00ff00' if 'calico' not in k['marks'] else '000000',third];K['pale']=k.get('pale',1) if 'calico' not in k['marks'] else 0
 C=old.coat(K,g,P,N,t,tt);W=np.clip(C[:,:2],0,1);line=np.zeros(len(P));X,Z=P[:,0],P[:,2];er=g['er']
 pw=.062*k['thick']*(1.1 if not k['cat'] else .92)
 for n in('fpL','fpR','hpL','hpR'):
  p=B.joints[n][0];d=np.abs(np.abs(X-p[0])-pw*.29);line=np.maximum(line,step(.0050,.0018,d)*(P[:,1]<p[1]-.052)*(Z<.052)*(np.abs(X-p[0])<pw)*t['paw']*.55)
 # Every coat has more than one shade: deeper along the back, on the ears and the crown, lighter on the cheeks, the chest, the
 # belly and behind the thighs. Half is the colour itself.
 up=np.clip((Z-(g['z']-g['cz']))/(2*g['cz']),0,1);Bd=np.clip(t['body']+t['neck']+t['bib'],0,1);H=np.clip(t['head']+t['cheek']+t['muzzle']+t['chin']+t['bridge']+t['brow'],0,1);hz=(Z-g['hc'][2])/g['hr'];hy=-(P[:,1]-g['hc'][1])/g['hr'];hx=np.abs(X)/g['hr'];cloud=blotch(P,6,1)*.6+blotch(P,15,2)*.4-.5
 v=Bd*(mix(.30,-.62,step(.25,.98,up)))+t['bib']*.35+Bd*step(-.05,-.14,P[:,1]-g['che'][1])*.25*step(.95,.6,up)
 v+=H*(-.42*step(.35,.95,hz)*step(1.0,.1,hy)+.34*step(.05,-.45,hz)*step(.25,.60,hx)+.22*t['muzzle']-.30*t['bridge']*step(.22,.05,hx))-.60*t['ear']*step(.1,-.4,-N[:,1])-.35*t['ear']
 rear=step(g['y1']-.02,g['y1']+.05,P[:,1])*t['leg'];v+=rear*.45+t['leg']*(.05-.18*step(g['leg']*.55,g['leg']*1.0,Z)*(1-rear))+t['paw']*.18+t['tail']*(-.30*step(-.1,.8,N[:,2])+.36*step(.2,-.7,N[:,2]))
 v+=cloud*.75
 return np.stack([W[:,0],W[:,1],np.clip(line,0,1),np.clip(.5+.5*v,.02,1)],1)
_table=np.random.RandomState(5).rand(4,32,32,32)
def blotch(P,f,seed):
 """Soft uneven patches, 0 to 1, without any pattern in them."""
 q=P*f+500;i=np.floor(q).astype(int);a=q-i;a=a*a*(3-2*a);r=0;T=_table[seed%4]
 for x in(0,1):
  for y in(0,1):
   for z in(0,1):r=r+T[(i[:,0]+x)%32,(i[:,1]+y)%32,(i[:,2]+z)%32]*(a[:,0] if x else 1-a[:,0])*(a[:,1] if y else 1-a[:,1])*(a[:,2] if z else 1-a[:,2])
 return r
def pink(b,P,N):
 """Bare skin: inside upright ears, in the mouth, and everywhere on a cat without hair."""
 k,B,g=b.k,b.B,b.g;t=b.tags(P);o=np.zeros(len(P))
 if k['ear'] in('prick','cat','round','bat','tuft','curl'):
  for n,q in(('L',1),('R',-1)):
   e=B.joints['ear'+n][0];h=k['ears']*g['hr'];d=P-e;o=np.maximum(o,step(.25,.60,-N[:,1])*t['ear']*step(.30*h,.18*h,np.abs(d[:,0]-q*d[:,2]*.28))*step(.76*h,.52*h,d[:,2])*step(-.02,.05,d[:,2])*(np.sign(P[:,0])==q))
 return o
# ------------------------------------------------------------------ the coat laid out flat
def spread_out(P,T):
 """A layout where every place has a spot of its own."""
 me=bpy.data.meshes.new('u');me.from_pydata(P.tolist(),[],T.tolist());o=bpy.data.objects.new('u',me);bpy.context.collection.objects.link(o);bpy.context.view_layer.objects.active=o;o.select_set(True)
 bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=.006,margin_method='FRACTION');bpy.ops.object.mode_set(mode='OBJECT')
 uv=np.empty(len(me.loops)*2);me.uv_layers[0].data.foreach_get('uv',uv);v=np.empty(len(me.loops),int);me.loops.foreach_get('vertex_index',v);uv=uv.reshape(-1,3,2);T=v.reshape(-1,3);bpy.data.objects.remove(o,do_unlink=True);bpy.data.meshes.remove(me);return T,uv
def picture(b,P,N,T,uv,name):
 S=SIZE;pos=np.zeros((S,S,3));nor=np.zeros((S,S,3));fill=np.zeros((S,S),bool);seen=np.zeros((S,S),bool)
 for a in range(len(T)):
  q=uv[a]*S-.5;lo=np.maximum(0,np.floor(q.min(0)-1.2)).astype(int);hi=np.minimum(S-1,np.ceil(q.max(0)+1.2)).astype(int);X,Y=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1));d=(q[1][1]-q[2][1])*(q[0][0]-q[2][0])+(q[2][0]-q[1][0])*(q[0][1]-q[2][1])
  if abs(d)<1e-9:continue
  u=((q[1][1]-q[2][1])*(X-q[2][0])+(q[2][0]-q[1][0])*(Y-q[2][1]))/d;v=((q[2][1]-q[0][1])*(X-q[2][0])+(q[0][0]-q[2][0])*(Y-q[2][1]))/d;w=1-u-v;e=1.2/max(1,math.sqrt(abs(d)));ins=(u>=-e)&(v>=-e)&(w>=-e);core=(u>=0)&(v>=0)&(w>=0);yy,xx=Y[ins],X[ins];put=core[ins]|~fill[yy,xx];yy,xx=yy[put],xx[put];U=np.stack([u[ins][put],v[ins][put],w[ins][put]],1)
  pos[yy,xx]=U@P[T[a]];nor[yy,xx]=U@N[T[a]];fill[yy,xx]|=core[ins][put];seen[yy,xx]=True
 Q,M=pos[seen],unit(nor[seen]);C=np.concatenate([areas(b,Q[i:i+40000],M[i:i+40000]) for i in range(0,len(Q),40000)]);im=np.zeros((S,S,4));im[...]=C.mean(0);im[seen]=C;full=seen.copy()
 for _ in range(6):
  acc=np.zeros((S,S,4));cnt=np.zeros((S,S))
  for dy,dx in((0,1),(1,0),(0,-1),(-1,0)):acc+=np.roll(im*full[...,None],(dy,dx),(0,1));cnt+=np.roll(full,(dy,dx),(0,1))
  new=~full&(cnt>0);im[new]=acc[new]/cnt[new][:,None];full|=new
 # The four numbers are kept as they are, so the file is written here and not by a program that thinks they are colours.
 import zlib,struct
 raw=np.clip(np.round(im[::-1]*255),0,255).astype(np.uint8);data=zlib.compress(b''.join(b'\0'+r.tobytes() for r in raw),9);chunk=lambda k,d:struct.pack('>I',len(d))+k+d+struct.pack('>I',zlib.crc32(k+d));file=os.path.join(OUT,name+'.png');open(file,'wb').write(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',S,S,8,6,0,0,0))+chunk(b'IDAT',data)+chunk(b'IEND',b''))
 if not os.path.exists(file+'.import') or 'high_quality=true' not in open(file+'.import').read():open(file+'.import','w').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://art/pets/%s.png"\n\n[params]\n\ncompress/mode=2\ncompress/high_quality=true\nmipmaps/generate=true\nmipmaps/limit=-1\nroughness/mode=0\nprocess/fix_alpha_border=false\ndetect_3d/compress_to=0\n'%name)
# ------------------------------------------------------------------ the file
def write(name,joints,meshes):
 """meshes: name -> (points, normals, flow, uv, uv2, colour, weights, triangles)."""
 import struct
 names=list(joints);blob=bytearray();views=[];acc=[];G=lambda P:np.stack([P[:,0],P[:,2],-P[:,1]],1);f32=lambda a:np.ascontiguousarray(a,np.float32)
 def put(a,comp,kind,target=None,bounds=False,normal=False):
  while len(blob)%4:blob.append(0)
  views.append({'buffer':0,'byteOffset':len(blob),'byteLength':a.nbytes,**({'target':target} if target else {})});blob.extend(a.tobytes());d={'bufferView':len(views)-1,'componentType':comp,'count':len(a),'type':kind}
  if bounds:d['min'],d['max']=[float(x) for x in a.min(0)],[float(x) for x in a.max(0)]
  if normal:d['normalized']=True
  acc.append(d);return len(acc)-1
 nodes=[];out=[];total=0
 for k in names:p,par=joints[k];d=p-(joints[par][0] if par else V(0,0,0));nodes.append({'name':k,'translation':[float(d[0]),float(d[2]),float(-d[1])]})
 for i,k in enumerate(names):
  if joints[k][1]:nodes[names.index(joints[k][1])].setdefault('children',[]).append(i)
 bind=np.tile(np.eye(4,dtype=np.float32),(len(names),1,1))
 for i,k in enumerate(names):p=joints[k][0];bind[i,3,:3]=[-p[0],-p[2],p[1]]
 skin=put(bind.reshape(-1,16),5126,'MAT4');roots=[names.index('pelvis')]
 for n,(P,N,F,A,B,C,W,T) in meshes.items():
  top=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,top,1);w[w<.012]=0;w/=w.sum(1,keepdims=True);top=np.where(w>0,top,0);w8=np.round(w*255).astype(int);w8[:,0]+=255-w8.sum(1)
  out.append({'name':n,'primitives':[{'attributes':{'POSITION':put(f32(G(P)),5126,'VEC3',34962,True),'NORMAL':put(f32(G(unit(N))),5126,'VEC3',34962),'TEXCOORD_0':put(f32(A),5126,'VEC2',34962),'TEXCOORD_1':put(f32(B),5126,'VEC2',34962),'COLOR_0':put(np.ascontiguousarray(np.clip(np.round(C*255),0,255),np.uint8),5121,'VEC4',34962,normal=True),'JOINTS_0':put(np.ascontiguousarray(top,np.uint8),5121,'VEC4',34962),'WEIGHTS_0':put(np.ascontiguousarray(w8,np.uint8),5121,'VEC4',34962,normal=True)},'indices':put(np.ascontiguousarray(T.ravel(),np.uint16),5123,'SCALAR',34963)}]})
  nodes.append({'name':n,'mesh':len(out)-1,'skin':0});roots.append(len(nodes)-1);total+=len(T)
 nodes.append({'name':'rig','children':roots});doc={'asset':{'version':'2.0','generator':'Paw Rescue'},'scene':0,'scenes':[{'nodes':[len(nodes)-1]}],'nodes':nodes,'meshes':out,'skins':[{'joints':list(range(len(names))),'inverseBindMatrices':skin,'skeleton':names.index('pelvis')}],'accessors':acc,'bufferViews':views,'buffers':[{'byteLength':len(blob)}]}
 while len(blob)%4:blob.append(0)
 j=json.dumps(doc,separators=(',',':')).encode();j+=b' '*(-len(j)%4);data=struct.pack('<4sII',b'glTF',2,28+len(j)+len(blob))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(blob),b'BIN\0')+bytes(blob);open(os.path.join(OUT,name+'.glb'),'wb').write(data);return total,len(data)
def whole_coat(P,N,grow):
 """One direction for every place with hair, so that the coat stays closed when it rises."""
 _,inv=np.unique(np.round(P*1e5).astype(np.int64),axis=0,return_inverse=True);inv=inv.ravel();s=np.zeros((inv.max()+1,3));np.add.at(s,inv,N);return np.where(grow[:,None]>.01,unit(s[inv]),N)
def part_lips(b,P,T,N):
 """Cuts the skin along the lips, from one corner of the mouth to the other. Gives which points belong to the jaw."""
 m=b.m;py,sn=m['corner'],m['sn'];P=P.copy();here=lambda Q:(Q[:,1]<py)&(np.abs(Q[:,0])<sn*1.9)&(b.snout(Q)<sn*.45);f=P[:,2]-m['line'](P);snap=(np.abs(f)<.0026)&here(P);P[snap,2]-=f[snap];f=np.where(snap,0,f)
 reg=here(P[T].mean(1));s=f[T];cross=reg&(s.max(1)>0)&(s.min(1)<0);new=[];made={};E=[]
 def mid(a,c):
  k=(min(a,c),max(a,c))
  if k not in made:made[k]=len(P)+len(E);w=f[a]/(f[a]-f[c]);E.append((a,c,w))
  return made[k]
 for tri in T[cross]:
  g=np.sign(f[tri])
  if (g==0).any():
   i=int(np.argmax(g==0));a,c,d=np.roll(tri,-i);x=mid(c,d);new+=[(a,c,x),(a,x,d)]
  else:
   i=int(np.argmax(g==(1 if (g>0).sum()==1 else -1)));a,c,d=np.roll(tri,-i);x,y=mid(a,c),mid(a,d);new+=[(a,x,y),(x,c,d),(x,d,y)]
 # The neighbours of the cut get the same points on their edges, or thin cracks would open between them.
 rest=T[~cross];g=np.sign(f[rest]);near=np.nonzero((g.max(1)>0)&(g.min(1)<0))[0];gone=[]
 for r in near:
  tri=rest[r];has=[(i,made.get((min(tri[i],tri[(i+1)%3]),max(tri[i],tri[(i+1)%3])))) for i in range(3)];has=[h for h in has if h[1] is not None]
  if not has:continue
  gone.append(r)
  if len(has)==1:i,x=has[0];a,c,d=np.roll(tri,-i);new+=[(a,x,d),(x,c,d)]
  else:
   (i,x),(j,y)=has if (has[0][0]+1)%3==has[1][0] else has[::-1];a,c,d=np.roll(tri,-i);new+=[(x,c,y),(a,x,y),(a,y,d)]
 if E:
  ia,ic,w=np.array([e[0] for e in E]),np.array([e[1] for e in E]),np.array([e[2] for e in E])[:,None];X=P[ia]*(1-w)+P[ic]*w;P=np.concatenate([P,X]);N=np.concatenate([N,unit(N[ia]*(1-w)+N[ic]*w)]);f=np.concatenate([f,np.zeros(len(X))])
 T=np.concatenate([np.delete(rest,gone,0),np.array(new,int).reshape(-1,3)]);under=here(P[T].mean(1))&(f[T].max(1)<=1e-9)&(f[T].min(1)<0)
 # The points on the cut are there twice: once for each lip.
 seam=np.unique(T[under][f[T[under]]==0]);seam=seam[P[seam,1]<py-.001];twin=np.arange(len(P));twin[seam]=len(P)+np.arange(len(seam));T[under]=twin[T[under]];P=np.concatenate([P,P[seam]]);N=np.concatenate([N,N[seam]]);low=np.zeros(len(P),bool);low[np.unique(T[under])]=True;low[seam]=False;b.seam=(seam,twin[seam]);return P,T,N,low
def lining(b,P,T,uv,W,low):
 """The inside of the mouth: a roof under the upper lip and a floor in the jaw. They cannot be seen when it is shut."""
 m=b.m;sn=m['sn'];up,dn=b.seam;Q=P[up];c=V(0,Q[:,1].min()*.45+m['pivot'][1]*.55,m['lip']+sn*.05);a=np.arctan2(Q[:,0],-(Q[:,1]-c[1]));o=np.argsort(a);up,dn,Q=up[o],dn[o],Q[o];n=len(Q)
 # One place in the picture for each point of the lip.
 spot=np.zeros((len(P),2));spot[T.ravel()]=uv.reshape(-1,2);out=[[] for _ in range(7)];tri=[];count=0;sides=[]
 for ids,way,depth in((up,1,(.0,.05,.17,.24,.25)),(dn,-1,(.0,.04,.13,.18,.18))):
  R=[1.,.86,.66,.34,.02];ring=[]
  for r,d,wet,ao in zip(R,depth,(.70,1.,1.,1.,1.),(.70,.55,.45,.35,.30)):
   p=c+(Q-c)*V(r,r,r**.5);p[:,2]+=way*d*sn
   # Never outside the skin, however the cheek turns.
   for _ in range(4 if r<1 else 0):e=b.whole(p)+min(.16,(1-r)*.6)*sn;p=p-unit(grad(b.whole,p,.004))*np.clip(e,0,.05)[:,None]
   nn=unit(np.stack([-(Q-c)[:,0]*.6*(r>.3),-(Q-c)[:,1]*.6*(r>.3),np.full(n,-way*sn*.8)],1));ring.append(count+np.arange(n));count+=n
   for l,v in zip(out,(p,nn,nn,spot[ids]*V(1,-1)+V(0,1),np.zeros((n,2)),np.stack([np.full(n,ao),np.zeros(n),np.full(n,wet),np.zeros(n)],1),W[ids])):l.append(v)
  sides.append(ring)
  for r0,r1 in zip(ring,ring[1:]):
   for i in range(n-1):
    q=[(r0[i],r0[i+1],r1[i+1]),(r0[i],r1[i+1],r1[i])];tri+=q if way<0 else [x[::-1] for x in q]
 # The inside of the cheeks: skin between the roof and the floor, or one would see right through the corners of the mouth.
 O=[np.concatenate(l) for l in out];wall=[]
 for i,q in((0,-1),(n-1,1)):
  for a0,a1,b0,b1 in zip(sides[0],sides[0][1:],sides[1],sides[1][1:]):wall+=[(a0[i],a1[i],b1[i]),(a0[i],b1[i],b0[i])]
 wall=np.array(wall,int);F=np.array(tri,int);A=np.cross(O[0][F[:,1]]-O[0][F[:,0]],O[0][F[:,2]]-O[0][F[:,0]]);bad=(A*O[1][F].mean(1)).sum(1)<0;F[bad]=F[bad][:,::-1];return tuple(O)+(np.concatenate([F,wall,wall[:,::-1]]),)
def lids(b):
 """The lids have the colour of the coat round the eye: how much of the dark marks and of the light areas there is."""
 er=b.g['er'];P=np.array([c+V(x*er,-er*.25,z*er) for _,c,q in b.eyes for x,z in((-.7,1.15),(0,1.3),(.7,1.15),(q*1.3,0))]);C=areas(b,P,np.tile(V(0,-1,.2),(len(P),1))).mean(0);return (1,float(np.clip(C[0],0,1)),float(np.clip(C[1],0,1)),0)
def small(P,N,T,W,colour=(1,0,0,0),uv=None):
 n=len(P);z=np.zeros((n,2));F=unit(np.cross(N,V(.3,.8,.5)));return P,N,F,z if uv is None else uv,z,np.tile(np.array(colour,float),(n,1)),W,T
def build(k):
 b=Beast(k);k,B,g=b.k,b.B,b.g;names=list(B.joints);ear=[q for q in B.parts if q[6]=='ear' and q[5]=='earL'];pts=[q[1] if q[0]=='egg' else q[2] for q in ear];far=max(pts,key=lambda p:norm(p-B.joints['earL'][0]));b.ear_end=far-B.joints['earL'][0]
 A=np.concatenate([[q[1]-q[2].max()*1.1,q[1]+q[2].max()*1.1] if q[0]=='egg' else [np.minimum(q[1],q[2])-max(q[3],q[4])*1.1,np.maximum(q[1],q[2])+max(q[3],q[4])*1.1] for q in B.parts]);lo,hi=A.min(0)-.02,A.max(0)+.02;lo[2]=min(lo[2],-.01);lo[2]-=.01;
 floor=lambda P:smax(b.whole(P),.0012-P[:,2],.006)
 P,T,N=solid(floor,.0098 if k['size']>.7 else .0088,k.get('tris',7400),(lo,hi),-2);P,T,N,low=part_lips(b,P,T,N);T,uv=spread_out(P,T)
 W=b.weights(P,low);ao=shade(P,N,lambda q:np.minimum(b.whole(q),q[:,2]+.004));ao=calm(ao,P,T,3);skin=pink(b,P,N);wet=np.zeros(len(P));grow=b.length(P);N=whole_coat(P,N,grow);picture(b,P,N,T,uv,k['id']);D,M=P,N;kind=b.kinds(P[T].mean(1))
 rows=[];index=[];count=0
 for z in range(6):
  Q=T[kind==z];UV=uv[kind==z]
  if not len(Q):continue
  u,v,r=b.flow(P,z);U=u[Q];U=np.where(U.max(1,keepdims=True)-U>r/2,U+r,U);key=np.concatenate([Q.reshape(-1,1),np.round(U.reshape(-1,1)*1e4),np.round(UV.reshape(-1,2)*1e4)],1).astype(np.int64);qk,first,inv=np.unique(key,axis=0,return_index=True,return_inverse=True);inv=inv.ravel();vi=qk[:,0]
  rows.append((D[vi],M[vi],M[vi],UV.reshape(-1,2)[first]*V(1,-1)+V(0,1),np.stack([U.ravel()[first],v[vi]],1),np.stack([ao[vi],skin[vi],wet[vi],grow[vi]],1),W[vi]));index.append(inv.reshape(-1,3)+count);count+=len(vi)
 L=lining(b,P,T,uv,W,low);rows.append(L[:7]);index.append(L[7]+count)
 body=tuple(np.concatenate([r[i] for r in rows]) for i in range(7))+(np.concatenate(index),);meshes={'body':body};at=lambda n,bone:np.eye(len(names))[[names.index(bone)]*n]
 # Eyes: shallow bowls that look slightly outwards. The game draws iris, light and lids on them.
 EP,EN,ET,EU=[],[],[],[]
 for n,c,q in b.eyes:
  er=g['er'];Rz=turn(0,0,q*(.42 if not k['cat'] else .36));o=sum(len(x) for x in EP);p=[V(0,-er*.52,0)];uvs=[(.5,.5)]
  for i in range(1,7):
   a=i/6*pi/2*.96;p+=[V(sin(a)*cos(j*pi/12)*er,-cos(a)*er*.52,sin(a)*sin(j*pi/12)*er*1.06) for j in range(24)];uvs+=[(.5+.5*i/6*cos(j*pi/12),.5+.5*i/6*sin(j*pi/12)) for j in range(24)]
  p=np.array(p);nn=unit(p/V(er,er*.52,er*1.06)**2);t=[(0,1+j,1+(j+1)%24) for j in range(24)]
  for i in range(5):
   for j in range(24):a0,a1=1+i*24+j,1+i*24+(j+1)%24;t+=[(a0,a0+24,a1+24),(a0,a1+24,a1)]
  EP.append(p@Rz.T+c);EN.append(nn@Rz.T);ET.append(np.array(t)+o);EU.append(np.array(uvs)*V(1,-1)+V(0,1))
 meshes['eyes']=small(np.concatenate(EP),np.concatenate(EN),np.concatenate(ET),at(sum(map(len,EP)),'head'),colour=lids(b),uv=np.concatenate(EU))
 q=g['nose'];r=g['sn']*(.44 if not k['cat'] else .27);cat=k['cat']
 def nose(P):
  L=P-q;wide=1-.45*np.clip(-L[:,2]/(r*.84),0,1);d=ell(L/np.stack([wide,np.ones(len(P)),np.ones(len(P))],1),V(0,0,0),V(r*1.22,r*.72,r*.84))*.8;hole=ell(np.abs(L*V(1,0,0))+L*V(0,1,1),V(r*.50,-r*.62,-r*.10),V(r*.26,r*.36,r*.20),turn(0,-.5,0));d=smax(d,-hole,r*.10);return smax(d,-(np.hypot(L[:,0],(L[:,1]+r*.78))-r*.035),r*.05)
 NP,NT,NN=solid(nose,r*.11,620,(q-r*1.5,q+r*1.5));no=shade(NP,NN,nose);meshes['nose']=small(NP,NN,NT,at(len(NP),'head'));meshes['nose'][5][:,0]=no
 # The tongue lies in the lower jaw and hangs a little out when a dog pants.
 m=b.m;sn=m['sn'];w=sn*.50;back=V(0,m['pivot'][1]-.006,m['pivot'][2]-sn*.16);end=V(0,m['end']+sn*.52,m['lip']-sn*.03)
 tongue=lambda P:smax(rod(P,back,end,w*.86,w,(1,1,.24)),-(np.hypot(P[:,0],P[:,2]-end[2]-w*.30)-w*.07),.004)
 TP,TT,TN=solid(tongue,w*.13,420,(np.minimum(back,end)-w*1.2,np.maximum(back,end)+w*1.2));lipy=m['end']+sn*.07
 # Its own measures: how far behind the lip each place is, and how high above its middle. The game lets it slide out over the lip.
 tuv=np.stack([lipy-TP[:,1],TP[:,2]-end[2]-(TP[:,1]-end[1])*(back[2]-end[2])/(back[1]-end[1])],1);meshes['tongue']=small(TP,TN,TT,at(len(TP),'jaw'),uv=tuv);meshes['tongue'][5][:,0]=np.clip(1-(TP[:,1]-end[1])/(back[1]-end[1])*.7,.2,1)
 # Over a beard it cannot hang as steeply.
 meshes['tongue'][5][:,1]=min(1,k.get('beard',0))
 n,size=write(k['id'],B.joints,meshes);print('PET',k['id'],n,'triangles',size//1024,'kB',flush=True)
if __name__=='__main__':
 args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [];os.makedirs(OUT,exist_ok=True);jobs=json.load(open(os.path.join(HERE,'..','..','content/pets.json')));import traceback
 if args and args[0]=='part':jobs=jobs[int(args[1])::int(args[2])]
 elif args:jobs=[p for p in jobs if p['id'] in args]
 for p in jobs:
  try:build(p)
  except Exception as e:print('Error',p['id'],repr(e));traceback.print_exc()
