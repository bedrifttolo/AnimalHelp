"""The player's own character: one list for looks and wardrobe. Writes content/robe.json, server/robe_data.ts and
client/domain/robe_data.gd. The models are made by tools/avatar, the pieces come from tools/avatar/catalogue.py.
Body, face and a wide choice of hair are free for everybody. Clothes, fancy hair and hair dye cost coins, a few are only
for diamonds, and some are only sold while a feast lasts."""
import json,sys
from pathlib import Path
sys.path[:0]=['tools','tools/avatar']
import more as MORE
import catalogue as CAT
# New colours are always put last: players' looks hold the number of the colour. OLD is how many the apps before round 15 know.
SKIN=['f9dfc8','f6d3b4','f2c7a0','e6b088','d6a077','c98b62','b97a52','8d5a3c','6e452e','4a2c1e','fdebdc','f9d5c0','eec09a','dfae84','c79468','b0714a','a0653f','7a4a30','5a3625','38211a','f0b697','f7c6aa','d59470','9b5c42']
EYES=['5b3a22','33211a','8a5a2c','4a7a56','6f8f4a','4d7fa6','5b7f9a','7a6a9a','5b6b78','2b1b12','6e4526','a8763e','c9a13f','5a7d3a','3f8f6a','8fb89a','2f5f8f','6fb0d8','a9d0e6','39507a','8f86b8','b05a8a','e0e4ea','d0743c','3b74c6','2f9a8a']
HAIRS=['1f1a1c','3a2a22','5a3a26','8a4b2a','a34e24','c9652e','d6ad62','ead3a0','e9e4da','8d8d8a','e8748a','9b7cc0','4c9fc0','5fae7a','0f0d10','2b2a33','4a2f24','6e4a33','96603a','b87b4a','c79a62','e6c48a','f6ecd2','bfb8ad','6b6a6c','7a2f1c','b5432c','d9703a','d92c3c','ff6f91','f7b6cc','b33a86','6a3f9c','c9a6ee','3450a8','66b8ee','1f7a80','6fd6c0','2f7d4a','b6dc5a','ffe04a','ff9440','ebe8d3']
CLOTH=list(CAT.COLOURS.values())
LIPS=['c9635f','e88a86','d8344c','a3223a','e0559a','f29ab8','b5562c','7c2438','8a4fa0','d98a6a','6b3a34','ff7f6a','3a2a30','4c8fc0','de5b88']
SHADES=['b98a78','8a5a4a','d9a0a0','e8b04a','7a5fb0','4c8fc0','57a9a6','7cae5a','e06a8c','c9ccd1','3a3b42','f0963c','b06aa8','d9a93c']
OLD=dict(skin=10,eyes=9,tint=14,cloth=18)
P={}
def add(slot,key,nb,en,level,price,gems=0,feast='',**k):
 assert key not in P,key
 P[key]=dict(slot=slot,nb=nb,en=en,level=level,price=price,gems=gems,feast=feast,**k)
# What there was before round 15, with the names, levels and prices it has always had.
OLDEST=[tuple(r) for r in json.loads(Path('content/robe_first.json').read_text())]
for k,slot,nb,en,lv,pr,g,f in OLDEST:add(slot,k,nb,en,lv,pr,g,f)
for k,l,nb,en,pl,s,q,g,m,x in MORE.ROBE:add(s,k,nb,en,l,0 if g else MORE.cost(l,q),g,since=14)
# The big wardrobe.
NEW=15;NAMES={}
def name(q):return q['nb'],q['en'],q['pl']
for k,d in CAT.extras(MORE.cost).items():
 NAMES[d['en']]=(d['nb'],d['pl'])
 if k not in P:add(d['slot'],k,d['nb'],d['en'],d['level'],d['price'],d['gems'],d['feast'],since=NEW)
 P[k]['look']=d['look']
# Some of the first pieces are already the plain one of their kind.
SAME={'r_tee','r_shorts','r_wide','r_headscarf','r_cap'}
for k,d in CAT.build(MORE.cost).items():
 if k in SAME:continue
 if k in P:k='r_n'+k[2:]
 n=[d[q]+(' • '+d['name'][i] if d['name'] else '') for i,q in enumerate(('nb','en'))];NAMES[d['en']]=(d['nb'],d['pl'])
 if d['name']:NAMES.setdefault(d['name'][1],(d['name'][0],d['name'][2]))
 add(d['slot'],k,*n,d['level'],d['price'],d['gems'],d['feast'],since=NEW,look=d['look'])
for k,l in CAT.OLD.items():P[k]['look']=l
for k,d in P.items():
 assert 'look' in d,k
 l=d['look']
 if 'a' in l:
  # Which of its two colours a player can see, and so choose.
  on=CAT.layers(l['s']);full=l.get('p','')[:2]=='x_' and l['q']==1;l['n']=(0 not in on or full)*0+(1 if 0 in on and not full else 0)+(2 if 1 in on or l.get('p') and not full else 0)
  if 'mono' in l:l['n']&=1
  if 'own' in l:l['n']=0
# A look in its fixed order. The first 21 are what every app knows; the rest came with round 15.
START=dict(skin=2,eyes=0,hair='r_bob',tint=3,beard='',freckles=0,lash=0,top='r_teepaw',top1=13,top2=0,low='r_trousers',low1=4,low2=0,shoe='r_sneakers',shoe1=7,hat='',hat1=7,face='',face1=4,extra='',extra1=10)
FIRST=len(START)
a=CAT.AT
START|=dict(shoe2=a['white'],hat2=0,face2=a['coal'],extra2=0,over='',over1=a['denim'],over2=0,sock='',sock1=a['white'],sock2=a['red'],drop='',drop1=a['red'],neck='',neck1=a['yellow'],neck2=0,wrist='',wrist1=a['brown'],wrist2=0,back='',back1=a['teal'],back2=0,paint='',dye='',dye1=10,
 man=0,shape=0,nose=0,ear=0,eye=0,eyesize=2,eyegap=2,eyetilt=2,eyes2=0,pupil=0,brow=0,brow1=0,browup=2,mouth=0,lips=0,blush=1,shade=0,liner=0,mole=0,age=0,build=0,tall=2,beard1=0)
# How many there are to choose from; brow1, beard1 and eyes2 have "as the hair" or "the same" first, lips and shade "none".
MOST=dict(freckles=2,lash=4,skin=len(SKIN),eyes=len(EYES),tint=len(HAIRS),dye1=len(HAIRS),brow1=len(HAIRS)+1,beard1=len(HAIRS)+1,eyes2=len(EYES)+1,lips=len(LIPS)+1,shade=len(SHADES)+1,man=2,shape=12,nose=12,ear=6,eye=12,eyesize=5,eyegap=5,eyetilt=5,pupil=3,brow=12,browup=5,mouth=12,blush=5,liner=3,mole=4,age=4,build=6,tall=5)
for k,v in START.items():
 if not isinstance(v,str):MOST.setdefault(k,len(CLOTH));assert v<MOST[k],k
def near(all_,n):
 """The colour an older app knows that lies closest."""
 rgb=lambda c:[int(c[i:i+2],16) for i in(0,2,4)];return [min(range(n),key=lambda j:sum((x-y)**2 for x,y in zip(rgb(c),rgb(all_[j])))) for c in all_]
FORMER=dict(skin=near(SKIN,OLD['skin']),eyes=near(EYES,OLD['eyes']),tint=near(HAIRS,OLD['tint']),cloth=near(CLOTH,OLD['cloth']))
def polish():
 """Every English name with its Norwegian and Polish one."""
 sys.path[:0]=['tools/avatar'];import outfits
 for nb,en,pl in outfits.outfits(P,CAT.AT)[1]:NAMES.setdefault(en,(nb,pl))
 return NAMES
def broad(shape):
 """How far out it stands where the hands hang, so that no hand sinks into a skirt or a coat."""
 import numpy as np,struct
 f=Path('client/art/avatar/c_%s.glb'%shape)
 if not f.exists():return {}
 b=f.read_bytes();n=struct.unpack('<I',b[12:16])[0];d=json.loads(b[20:20+n]);b=b[28+n:];w=0.
 def points(i,k):a=d['accessors'][i];return np.frombuffer(b,np.float32,a['count']*k,d['bufferViews'][a['bufferView']]['byteOffset']).reshape(-1,k)
 for m in d['meshes']:
  for p in m['primitives']:
   P=points(p['attributes']['POSITION'],3);part=np.floor(points(p['attributes']['TEXCOORD_1'],2)[:,0]+.01);q=(P[:,1]>.46)&(P[:,1]<.66)&((part==0)|(part==2))
   # Hands hang about 7 cm in front of the seam at the side: what matters is how far out it is there.
   if q.any():w=max(w,float(np.percentile(np.abs(P[q][:,0]),96)))
 return {'broad':round(w,3)} if w>.180 else {}
def reach(shape):
 """Where a jacket or coat ends, and how wide and deep it is there and at the hip, so that a skirt stays inside it."""
 import numpy as np,struct
 b=Path('client/art/avatar/c_%s.glb'%shape).read_bytes();n=struct.unpack('<I',b[12:16])[0];d=json.loads(b[20:20+n]);b=b[28+n:];Q=[]
 def points(i,k):a=d['accessors'][i];return np.frombuffer(b,np.float32,a['count']*k,d['bufferViews'][a['bufferView']]['byteOffset']).reshape(-1,k)
 for m in d['meshes']:
  for p in m['primitives']:P=points(p['attributes']['POSITION'],3);Q.append(P[np.floor(points(p['attributes']['TEXCOORD_1'],2)[:,0]+.01)==0])
 Q=np.concatenate(Q);end=float(np.percentile(Q[:,1],.3));out=[round(end,3)]
 for z in(end+.02,max(.64,end+.02)):R=Q[np.abs(Q[:,1]-z)<.04];out+=[round(float(np.percentile(np.abs(R[:,0]),88)),3),round(float(np.percentile(np.abs(R[:,2]),88)),3)]
 return {'reach':out}
if __name__=='__main__':
 sys.path[:0]=['tools/avatar']
 import shapes
 WORN={k:{**{q:v for q,v in d.items() if q in('dress','bib')},**({'skirt':1} if d.get('skirt') else {}),'hem':d.get('hem',.60),'slot':d['slot'],**shapes.cover(k),**broad(k),**(reach(k) if d['slot']=='over' else {})} for k,d in shapes.S.items()}
 import outfits;OUTFITS,called=outfits.outfits(P,CAT.AT)
 body={k:{q:v for q,v in d.items()} for k,d in P.items()}
 dump=lambda v:json.dumps(v,ensure_ascii=False)
 Path('content/robe.json').write_text('{\n'+',\n'.join(dump(k)+': '+dump(v) for k,v in body.items())+'\n}\n')
 Path('server/robe_data.ts').write_text('const robeData: any = '+dump(dict(pieces={k:{q:d[q] for q in('slot','level','price','gems','feast','since') if q in d} for k,d in P.items()},start=START,first=FIRST,most=MOST,former=FORMER))+';\n')
 Path('client/domain/robe_data.gd').write_text('extends RefCounted\n# Made by tools/robe.py\n'+''.join('const %s = %s\n'%(n,dump(v)) for n,v in dict(SKIN=SKIN,EYES=EYES,HAIRS=HAIRS,CLOTH=CLOTH,LIPS=LIPS,SHADES=SHADES,START=START,MOST=MOST,SHAPES=WORN,OUTFITS=OUTFITS).items())+'const ALL = {\n'+',\n'.join(dump(k)+': '+dump(v) for k,v in body.items())+'\n}\n')
 import collections;c=collections.Counter(d['slot'] for d in P.values());print(len(P),'pieces',dict(c),sum(d['gems']>0 for d in P.values()),'for diamonds',sum(d['price']+d['gems']==0 for d in P.values()),'free')
