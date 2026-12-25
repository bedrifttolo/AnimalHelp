# Makes the baked animals light enough to stand on things: .local/figurines.json -> art/source/figurines.json. Run by tools/figurines.sh.
import bpy,json,os
from mathutils import Vector
from mathutils.kdtree import KDTree
D=json.load(open('.local/figurines.json'));out={}
for name,a in D.items():
 P=[Vector(p) for p in a['points']];ends=a['parts'][1:]+[len(a['tri'])]
 tall=max(p.z for p in P);low=min(p.z for p in P);k=.90/(tall-low);V=[];F=[];C=[]
 for (start,end),want in zip(zip(a['parts'],ends),(760,84,26)):
  tri=a['tri'][start:end];used=sorted({i for t in tri for i in t});ix={v:i for i,v in enumerate(used)}
  me=bpy.data.meshes.new(name);me.from_pydata([P[i] for i in used],[],[tuple(ix[i] for i in t) for t in tri]);o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o)
  w=o.modifiers.new('w','WELD');w.merge_threshold=.0006;d=o.modifiers.new('d','DECIMATE');d.ratio=min(1,want/len(tri))
  e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();kd=KDTree(len(used))
  for i,v in enumerate(used):kd.insert(P[v],i)
  kd.balance();base=len(V);V+=[[round(v.co.x*k,4),round(v.co.y*k,4),round((v.co.z-low)*k,4)] for v in e.vertices]
  for f in e.polygons:
   F.append([base+i for i in f.vertices]);near=[a['colours'][used[i]] for _,i,_ in kd.find_n(f.center,5)];C.append(max(set(near),key=near.count))
 pal=sorted(set(C));out[name]={'v':V,'f':F,'pal':pal,'c':[pal.index(c) for c in C]};print(name,len(V),'points',len(F),'triangles',pal)
json.dump(out,open('art/source/figurines.json','w'),separators=(',',':'))
