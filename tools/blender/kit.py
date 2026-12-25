"""Mesh kit for the harbor village. Blender Z up, fronts face -Y. One mesh and one vertex-colour
layer per model, with ambient occlusion baked by ray casts so shapes sit together."""
import bpy, math, random, os
from math import sin,cos,pi
from mathutils import Vector,Matrix,Euler
from mathutils.bvhtree import BVHTree
R=random.Random(7)
def lin(h):
 return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 if int(h[i:i+2],16)>10 else int(h[i:i+2],16)/3294.6 for i in (0,2,4))
GREENERY={'5f9440','4f8a3c','4d8a3a','6fae4e','8eb246','789a39','a2bf55','3f7a34','e8505b','f5c242','fff3dd','b583c9','f08a4b','f3c4d0','f7d154'}
class M:
 def __init__(s,seed=1):
  s.fine=False;s.v=[];s.f=[];s.c=[];s.s=[];s.part=1;s.leafy=False;s.vents=[];s.stack=[Matrix.Identity(4)];R.seed(seed)
 def push(s,p=(0,0,0),rot=(0,0,0),k=1):
  s.stack.append(s.stack[-1]@Matrix.LocRotScale(Vector(p),Euler(rot),Vector((k,k,k)) if not isinstance(k,tuple) else Vector(k)))
 def pop(s):s.stack.pop()
 def add(s,vs,fs,color,p,rot=(0,0,0),smooth=False,jit=.05,convex=True):
  m=s.stack[-1]@Matrix.LocRotScale(Vector(p),Euler(rot),None)
  base=len(s.v);w=[m@Vector(v) for v in vs]
  mid=sum(w,Vector())/len(w)
  k=1+R.uniform(-jit,jit);warm=R.uniform(-jit,jit)*.4
  # Leaves and flowers get a mark of their own, so they can move in the wind while the walls stand still.
  part=.99 if s.leafy and s.part==1 and (smooth or not convex) and color in GREENERY else s.part
  c=lin(color);c=(min(1,c[0]*(k+warm)),min(1,c[1]*k),min(1,c[2]*(k-warm)),part)
  s.v+=w
  for f in fs:
   pts=[w[i] for i in f];n=(pts[1]-pts[0]).cross(pts[2]-pts[0])
   if len(f)>3:n+=(pts[2]-pts[0]).cross(pts[3]-pts[0])
   if convex and n.dot(sum(pts,Vector())/len(pts)-mid)<0:f=tuple(reversed(f))
   s.f.append(tuple(base+i for i in f));s.c.append(c);s.s.append(smooth)
 def box(s,c,p,d,rot=(0,0,0),b=0,jit=.05):
  x,y,z=[i/2 for i in d]
  if not b:
   v=[(x*i,y*j,z*k) for i in(-1,1) for j in(-1,1) for k in(-1,1)]
   return s.add(v,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],c,p,rot,False,jit)
  b=min(b,x*.8,y*.8,z*.8);v=[];ix={}
  if s.fine and b>.011:
   # Seen up close: edges are round, like something held and used.
   k=2 if b<.03 else 3;rows=[];q=[pi/2*i/k for i in range(k+1)];lon=[(j*pi/2+a,j) for j in range(4) for a in q];X=[1,-1,-1,1];Y=[1,1,-1,-1]
   for half in(-1,1):
    for a in(reversed(q) if half<0 else q):rows.append([(X[j]*(x-b)+b*cos(a)*cos(t),Y[j]*(y-b)+b*cos(a)*sin(t),half*(z-b)+b*half*sin(a)) for t,j in lon])
   n=len(lon);v=[p_ for r_ in rows for p_ in r_];f=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(rows)-1) for j in range(n)]+[tuple(range(n)),tuple((len(rows)-1)*n+j for j in range(n))]
   return s.add(v,f,c,p,rot,True,jit)
  for i in(-1,1):
   for j in(-1,1):
    for k in(-1,1):
     for a,q in enumerate([(x,y-b,z-b),(x-b,y,z-b),(x-b,y-b,z)]):
      ix[(i,j,k,a)]=len(v);v.append((i*q[0],j*q[1],k*q[2]))
  f=[]
  S=(-1,1)
  for q in S:
   f+= [[ix[(q,i,j,0)] for i,j in((-1,-1),(1,-1),(1,1),(-1,1))],[ix[(i,q,j,1)] for i,j in((-1,-1),(1,-1),(1,1),(-1,1))],[ix[(i,j,q,2)] for i,j in((-1,-1),(1,-1),(1,1),(-1,1))]]
   for r in S:
    f+= [[ix[(q,r,-1,0)],ix[(q,r,1,0)],ix[(q,r,1,1)],ix[(q,r,-1,1)]],[ix[(q,-1,r,0)],ix[(q,1,r,0)],ix[(q,1,r,2)],ix[(q,-1,r,2)]],[ix[(-1,q,r,1)],ix[(1,q,r,1)],ix[(1,q,r,2)],ix[(-1,q,r,2)]]]
    for t in S:f.append([ix[(q,r,t,a)] for a in range(3)])
  s.add(v,f,c,p,rot,False,jit)
 def cyl(s,c,p,r,h,r2=None,rot=(0,0,0),n=10,jit=.05,smooth=True):
  r2=r if r2 is None else r2;v=[]
  if s.fine and smooth and max(r,r2)>.03:n=max(n,round((28 if max(r,r2)>.15 else 16)*s.fine))
  for z,q in((-h/2,r),(h/2,r2)):v+=[(q*cos(2*pi*i/n),q*sin(2*pi*i/n),z) for i in range(n)]
  s.add(v,[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],c,p,rot,smooth,jit)
  # Separate caps keep a crisp rim.
  R2=R.getstate();s.add(v,[tuple(range(n)),tuple(range(n,2*n))],c,p,rot,False,jit);R.setstate(R2)
 def ball(s,c,p,r,rot=(0,0,0),n=10,m=6,rough=0,jit=.05,smooth=True):
  if not isinstance(r,tuple):r=(r,r,r)
  if s.fine and smooth and max(r)>.035:q=s.fine;n,m=(max(n,round(24*q)),max(m,round(14*q))) if max(r)>.12 else (max(n,round(14*q)),max(m,round(9*q)))
  v=[(0,0,-r[2])];
  for i in range(1,m):
   a=-pi/2+pi*i/m
   for j in range(n):
    q=1+R.uniform(-rough,rough);v.append((r[0]*q*cos(a)*cos(2*pi*j/n),r[1]*q*cos(a)*sin(2*pi*j/n),r[2]*q*sin(a)))
  v.append((0,0,r[2]));f=[]
  for j in range(n):
   k=(j+1)%n;f.append((0,1+k,1+j));f.append((len(v)-1,1+(m-2)*n+j,1+(m-2)*n+k))
   for i in range(m-2):f.append((1+i*n+j,1+i*n+k,1+(i+1)*n+k,1+(i+1)*n+j))
  s.add(v,f,c,p,rot,smooth,jit)
 def prism(s,c,pts,y0,y1,jit=.04):
  n=len(pts);v=[(x,y0,z) for x,z in pts]+[(x,y1,z) for x,z in pts]
  s.add(v,[tuple(range(n)),tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],c,(0,0,0),(0,0,0),False,jit)
 def rope(s,c,a,b,sag,r=.02,n=8):
  a=Vector(a);b=Vector(b);q=[a.lerp(b,i/n)-Vector((0,0,sag*sin(pi*i/n))) for i in range(n+1)]
  for i in range(n):
   d=q[i+1]-q[i];s.cyl(c,(q[i]+q[i+1])/2,r,d.length,rot=d.to_track_quat('Z','Y').to_euler(),n=8 if s.fine else 5)
  return q
 def blade(s,c,p,h,w,lean,a):
  d=(cos(a),sin(a));t=(p[0]+d[0]*lean,p[1]+d[1]*lean,p[2]+h)
  l=(p[0]-d[1]*w,p[1]+d[0]*w,p[2]);r=(p[0]+d[1]*w,p[1]-d[0]*w,p[2])
  s.add([l,r,t],[(0,1,2),(2,1,0)],c,(0,0,0),convex=False,jit=.12)
 def save(s,name,ground=True,dark=.42,reach=1.1,fixed=False,soft=False):
  """The game camera never turns and always looks down: faces it cannot see are left out.
  fixed also drops back faces for models that never rotate."""
  sight=Vector((11,-18,14)).normalized();keep=[]
  polys=list(s.f);verts=list(s.v)
  if ground:
   g=len(verts);verts+= [Vector((-30,-30,-.02)),Vector((30,-30,-.02)),Vector((30,30,-.02)),Vector((-30,30,-.02))];polys.append((g,g+1,g+2,g+3))
  tree=BVHTree.FromPolygons(verts,polys)
  rays=[]
  for i in range(14):
   z=1-(i+.5)/14*.92;a=i*2.39996;r=math.sqrt(1-z*z);rays.append(Vector((r*cos(a),r*sin(a),z)))
  cols=[];near={};nor={}
  if soft:
   # Close-up models: one shade per point on round shapes, so no facets show.
   for f,sm in zip(s.f,s.s):
    if sm:
     p=[s.v[i] for i in f];n=Vector((0,0,0))
     for i in range(1,len(p)-1):n+=(p[i]-p[0]).cross(p[i+1]-p[0])
     for i in f:nor[i]=nor.get(i,Vector((0,0,0)))+n
  for f,c,sm in zip(s.f,s.c,s.s):
   p=[s.v[i] for i in f];mid=sum(p,Vector())/len(p);n=Vector((0,0,0))
   for i in range(1,len(p)-1):n+=(p[i]-p[0]).cross(p[i+1]-p[0])
   big=n.length>.03;n=n.normalized() if n.length>1e-9 else Vector((0,0,1));q=n.to_track_quat('Z','Y')
   def ao(o):
    t=0
    for d in rays:
     h=tree.ray_cast(o+n*.012,q@d,reach)
     if h[0] is not None:t+=1-h[3]/reach
    return max(dark,1-t/len(rays)*1.25)
   if n.z<-.72 or fixed and n.dot(sight)<-.06:keep.append(False);continue
   # Hidden only if every sampled spot on the face is boxed in.
   spots=[mid]+[v.lerp(mid,.12) for v in p]
   if max((v-mid).length for v in p)>.45:
    # A long board or a wide border under the edge of a mat is still seen beside it.
    spots+=[a.lerp(b_,u).lerp(mid,w) for a,b_ in zip(p,p[1:]+p[:1]) for u in(0,.12,.25,.4,.5,.6,.75,.88) for w in(.012,.04,.3,.6)]
   if all(tree.ray_cast(o+n*.006,q@d,.14)[0] is not None for o in spots for d in rays):keep.append(False);continue
   keep.append(True)
   if soft and sm:
    k=[]
    for i,v in zip(f,p):
     if i not in near:
      n=nor[i].normalized() if nor[i].length>1e-9 else Vector((0,0,1));q=n.to_track_quat('Z','Y');near[i]=ao(v)
     k.append(near[i])
   elif big:k=[ao(v.lerp(mid,.15)) for v in p]
   else:k=[ao(mid)]*len(p)
   for a in k:cols.append((c[0]*a,c[1]*(a*.96+.04*a*a),c[2]*(a*.9+.1),c[3]))
  s.f=[f for f,k in zip(s.f,keep) if k];s.s=[f for f,k in zip(s.s,keep) if k]
  used=sorted({i for f in s.f for i in f});ix={v:i for i,v in enumerate(used)};s.v=[s.v[i] for i in used];s.f=[tuple(ix[i] for i in f) for f in s.f]
  me=bpy.data.meshes.new(name);me.from_pydata([tuple(v) for v in s.v],[],s.f)
  at=me.color_attributes.new('Color','FLOAT_COLOR','CORNER')
  at.data.foreach_set('color',[x for c in cols for x in c])
  me.polygons.foreach_set('use_smooth',s.s)
  o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o)
  mt=bpy.data.materials.get('Painted') or bpy.data.materials.new('Painted')
  mt.use_nodes=True;nt=mt.node_tree
  if not nt.nodes.get('Paint'):
   a=nt.nodes.new('ShaderNodeVertexColor');a.name='Paint';a.layer_name='Color'
   nt.links.new(a.outputs[0],nt.nodes['Principled BSDF'].inputs['Base Color'])
  me.materials.append(mt)
  bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
  bpy.ops.export_scene.gltf(filepath=f'{os.getcwd()}/client/art/village/{name}.glb',export_format='GLB',use_selection=True,export_animations=False,export_vertex_color='ACTIVE',export_texcoords=False)
  print(name,sum(len(f)-2 for f in s.f),'triangles')
OAK='8a5636';PALE='c49a68';CREAM='fbeed2';STONE='a39c8c';DARK='5b3b2a';GOLD='f0b23c';RED='bf4433';NAVY='2f5a70';SEA='3d8c93';GLASS='ffd36b';MOSS='7c9c3e';LEAF='5f9440';INK='2d3b42'
