"""Editable articulated character maquettes. Blender Z up, facing -Y."""
import bpy as b, math, os
from math import sin,cos,pi
root=os.getcwd()
b.ops.wm.read_factory_settings(use_empty=True)
mats={}
def paint(code):
 if code not in mats:
  m=b.data.materials.new(code)
  m.diffuse_color=[(int(code[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
  m.roughness=.82
  m.use_nodes=True
  shader=m.node_tree.nodes.get("Principled BSDF")
  shader.inputs["Base Color"].default_value=m.diffuse_color
  shader.inputs["Roughness"].default_value=.84
  mats[code]=m
 return mats[code]
def joint(name,p=(0,0,0),parent=None):
 o=b.data.objects.new(name,None);b.context.collection.objects.link(o)
 o.parent=parent;o.location=p
 return o
def oval(name,p,r,color,parent,angle=0):
 fine=name in ['Skull','Coat','Iris','Floppy ear','Bib','Muzzle','Rim','Paw']
 b.ops.mesh.primitive_uv_sphere_add(segments=18 if fine else 10,ring_count=12 if fine else 6)
 o=b.context.object;o.name=name;o.parent=parent;o.location=p;o.scale=r
 o.rotation_euler.y=angle
 o.data.materials.append(paint(color))
 for f in o.data.polygons:f.use_smooth=True
 return o
cream='ffedce';ink='302031';brown='723624'
def loft(name,sections,color,parent):
 # Rounded cross sections in editable UV rings. Align normal winding.
 verts=[];faces=[];uvs=[];count=12
 for i,(x,y,z,w,d) in enumerate(sections):
  for j in range(count):
   a=2*pi*j/count
   verts.append((x+w*cos(a),y+d*sin(a),z))
   if i:
    last=(i-1)*count
    k=(j+1)%count
    faces.append((last+j,last+k,last+count+k,last+count+j))
    uvs.extend([(j/count,(i-1)/(len(sections)-1)),((j+1)/count,(i-1)/(len(sections)-1)),((j+1)/count,i/(len(sections)-1)),(j/count,i/(len(sections)-1))])
 mesh=b.data.meshes.new(name)
 mesh.from_pydata(verts,[],faces)
 uv=mesh.uv_layers.new(name="UVMap")
 for idx,v in enumerate(uvs):uv.data[idx].uv=v
 obj=b.data.objects.new(name,mesh);b.context.collection.objects.link(obj)
 obj.parent=parent;mesh.materials.append(paint(color))
 for face in mesh.polygons:face.use_smooth=True
 return obj

def save(name):
 b.context.scene.frame_set(1)
 b.ops.wm.save_as_mainfile(filepath=f'{root}/art/source/{name}.blend')
 b.ops.export_scene.gltf(filepath=f'{root}/client/art/{name}.glb',export_format='GLB',export_animation_mode='SCENE',export_anim_scene_split_object=False,export_anim_single_armature=True)
 b.ops.object.select_all(action='SELECT');b.ops.object.delete()
def pet(cat):
 body='778293' if cat else 'cc6f36';ear='404458' if cat else brown
 pet=joint('Ground')
 torso=joint('Breath',(0,0,.255),pet)
 oval('Coat',(0,.03,0),(.151,.285,.161),body,torso)
 oval('Bib',(0,-.145,-.019),(.142,.142,.162),cream,torso)
 head=joint('Head',(0,-.212,.185),torso)
 oval('Skull',(0,0,.02),(.207,.175,.18),body,head)
 oval('Blaze',(0,-.142,.05),(.048,.039,.126),cream,head)
 tail=joint('Tail',(0,.26,.026),torso)
 loft('Plume',[(0,.011*i,.014*i+.00042*i*i,.023+.018*sin(i*pi/13),.030+.026*sin(i*pi/13)) for i in range(14)],body if not cat else ear,tail)
 oval('Tail tip',(0,.147,.269),(.027,.031,.045),cream,tail)
 for s in [-1,1]:
  for j in [-1,1]:
   leg=joint('Hip'+('L' if s<0 else 'R')+('Front' if j<0 else 'Rear'),(.091*s,.168*j,.225),pet)
   oval('Leg',(0,0,-.058),(.052,.067,.131),body,leg)
   oval('Sock',(0,-.018,-.165),(.051,.059,.059),cream,leg)
   oval('Paw',(0,-.04,-.188),(.057,.075,.038),cream,leg)
   for k in [-1,1]: oval('Toe',(.021*k,-.098,-.194),(.021,.017,.021),'f6d6af',leg)
  if cat:
   loft('Ear',[(s*(.123+.054*t),.005,.11+.183*t,.095*(1-t**1.5)+.001,.07*(1-t)+.001) for t in [0,.12,.24,.45,.65,.84,.95,1]],ear,head)
   loft('Velvet',[(s*(.138+.035*t),-.049+.039*t,.142+.127*t,.056*(1-t**1.5)+.001,.017*(1-t)+.001) for t in [0,.12,.24,.45,.65,.84,.95,1]],'ec9884',head)
   for k in range(3):
    whisker=oval('Whisker',(s*.137,-.181,-.04+k*.016),(.085,.002,.002),cream,head,s*(k-1)*.16)
   for i in range(3):oval('Tabby',(s*.173,-.081,.06-.031*i),(.024,.042,.011),ear,head)
  else:
   oval('Floppy ear',(.197*s,.005,-.009),(.085,.114,.177),ear,head,-s*.24)
   for k in range(3):
    oval('Tuft',(s*(.21+k*.019),-.045,-.098+k*.009),(.026,.061,.084),ear,head,-s*.27)
  eye=joint('Blink',(s*.092,-.147,.028),head)
  oval('Rim',(0,0,0),(.052,.036,.061),ear,eye)
  oval('Iris',(0,-.01,0),(.046,.038,.055),ink,eye)
  oval('Catchlight',(-.012,-.044,.02),(.013,.009,.014),'ffffff',eye)
  oval('Glint',(.014,-.045,-.012),(.006,.005,.006),cream,eye)
  oval('Brow',(s*.099,-.134,.106),(.034,.016,.014),'fbd39b',head,s*.28)
  oval('Muzzle',(.037*s,-.164,-.046),(.072,.065,.055),cream,head)
  for k in range(3):oval('Freckle',(s*(.052+.012*k),-.227+.003*k,-.051+.012*(k%2)),(.004,)*3,brown,head)
  for f,v in [(1,1),(53,1),(56,.09),(59,1),(96,1)]:
   eye.scale.z=v;eye.keyframe_insert('scale',frame=f)
 oval('Nose',(0,-.227,-.018),(.044,.032,.028),'a45354' if cat else ink,head)
 oval('Smile',(0,-.183,-.088),(.051,.036,.023),ink,head)
 if not cat:oval('Tongue',(0,-.205,-.101),(.027,.024,.028),'f27c78',head)
 oval('Scarf',(0,-.175,-.001),(.153,.136,.053),'c44832' if cat else '187779',torso)
 oval('Bell',(0,-.309,-.026),(.034,.022,.035),'ffb433',torso)
 for f in range(1,98,4):
  t=(f-1)*pi/48
  torso.location.z=.255+.005*sin(t*2);torso.keyframe_insert('location',frame=f)
  tail.rotation_euler.z=(.36 if cat else .72)*sin(t*(1 if cat else 4));tail.rotation_euler.x=-.24+.15*sin(t*2-.7);tail.keyframe_insert('rotation_euler',frame=f)
  head.rotation_euler.y=.13*sin(t);head.rotation_euler.z=.18*sin(t)
  head.keyframe_insert('rotation_euler',frame=f)
 b.context.scene.frame_end=96
 save('Birk' if cat else 'Tiril')
pet(False);pet(True)
