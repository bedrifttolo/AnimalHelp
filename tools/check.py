from pathlib import Path
import json,struct,re
rows=json.loads(Path('content/levels.json').read_text())
assert len(rows)==50 and len(set(r['id'] for r in rows))==50
for i,r in enumerate(rows):
 assert r['nb'] and r['en'] and r['time']>=0 and r['cost']>=0 and r['id']==i+1
 assert r['xp']==sum(100+20*n+2*n*n for n in range(i))
for file in ('server/data.ts','client/domain/levels.gd'):
 assert json.loads(Path(file).read_text().split('=',1)[1])==rows
cases=json.loads(Path('client/domain/stories.gd').read_text().split('=',1)[1])
assert len(cases)>=10 and len({r[0] for r in cases})==len(cases)
assert all(len(r)==9 and all(x for x in r if isinstance(x,str)) for r in cases)
for name in ['Birk','Tiril']:
 data=Path(f'client/art/{name}.glb').read_bytes()
 assert data[:4]==b'glTF'
 glb=json.loads(data[20:20+struct.unpack_from('<I',data,12)[0]])
 assert glb['animations'] and len(glb['materials'])>=4
 assert any(n.get('name')=='Head' for n in glb['nodes'])
 assert Path(f'art/source/{name}.blend').exists()
 print(name,len(glb['materials']),'materials',len(glb['animations'][0]['channels']),'animation channels')
assert Path('docs/BRIEF.md').read_bytes()==Path('Hjertehavn-masterprompt.md').read_bytes()
print('PASS levels, stories, models, brief')
families=json.loads(Path('client/domain/families.gd').read_text().split('=',1)[1])
assert len(families)>=60 and len(set(row[2] for row in families))==len(families)
assert len(cases)>=40 and len(set(r[8] for r in cases))==len(cases)
print('PASS 40 bilingual cases and letters, 60 household descriptions')
clues=json.loads(Path("client/domain/clues.gd").read_text().split("=",1)[1])
assert len(set(c[0] for c in clues))==len(set(c[1] for c in clues))==50
print('PASS 50 bilingual clue texts')
breeds=json.loads(Path('content/breeds.json').read_text())['breeds']
look=Path('client/domain/appearance.gd').read_text()
data=dict(re.findall(r'const (DOGS|CATS) = \[\n(.*?)\n\]',Path('client/domain/breeds.gd').read_text(),re.S))
for species,const,n,more in (('dog','DOGS',40,'MORE_DOGS'),('cat','CATS',28,'MORE_CATS')):
 made=json.loads('['+data[const].rstrip().rstrip(',')+']')
 listed=[b for b in breeds if b['species']==species]
 row=lambda c:json.loads('['+re.search(r'const '+c+r' = \[\n(.*?)\n\]',look,re.S).group(1)+']')
 assert [(b['model'],b['nb'],b['en']) for b in listed]==[(m['id'],m['nb'],m['en']) for m in made]
 assert len(row(const))==n and sorted(row(const)+row(more))==sorted(m['id'] for m in made),'every animal is met, once per round'
 for m in made:
  assert Path('client/art/pets/%s.glb'%m['id']).read_bytes()[:4]==b'glTF',m['id']
  # The colours of the breed: each one its own, with coat, marks, light areas, eyes and nose.
  assert len(set(c[0] for c in m['coats']))==len(m['coats'])<=8 and all(len(c)==7 and all(re.fullmatch('[0-9a-f]{6}',v) for v in c[1:5]+[c[6]]) for c in m['coats']),m['id']
assert len(set(b['id'] for b in breeds))==len(breeds)==120 and all(b['visual_status']=='CANDIDATE' and b['register'] is None for b in breeds)
print('PASS 76 dog and 44 cat profiles with own models and colours, none claimed as approved')
source=Path('client/domain/breeds.gd').read_text()
mixes=json.loads('['+re.search(r'const MIXES = \[\n(.*?)\n\]',source,re.S).group(1).rstrip().rstrip(',')+']')
recipes=json.loads(re.search(r'const RECIPES = (\{.*?\})',source,re.S).group(1))
own=set(b['model'] for b in breeds)
assert len(mixes)==27 and len(set(m['id'] for m in mixes))==27 and not own&set(m['id'] for m in mixes)
assert len(recipes)==28 and all(set(k.split('+'))<=own and v in own|set(m['id'] for m in mixes) for k,v in recipes.items())
for m in mixes:
 assert m['nb'] and m['en'] and recipes['+'.join(sorted(m['of']))]==m['id']
 assert Path('client/art/pets/%s.glb'%m['id']).read_bytes()[:4]==b'glTF'
told=json.loads(Path('content/life.json').read_text())['events']
assert all(len(e['picks'])==2 and all(p[k] for p in e['picks'] for k in ('nb','en','then_nb','then_en')) for e in told if e['how']=='pick')
print('PASS 27 crosses with own models, 28 pairs in the book, %d events, %d with a choice'%(len(told),sum(e['how']=='pick' for e in told)))
raw=json.loads(Path('content/buildings.json').read_text())
assert [r['id'] for r in raw]==list(range(1,51)) and len({r['en'] for r in raw})>=38
for file in ('server/buildings.ts','client/domain/buildings.gd'):
 assert json.loads(Path(file).read_text().split('=',1)[1])==raw
for r in raw:
 assert (r['shape']=='none')==(rows[r['id']-1]['cost']==0 and r['id']>1)
 assert r['nb'] and r['en'] and (r['effects'] or r['id']==1)
print('PASS 50 building purposes, shapes and effects match in all three files')
# Shelter grounds: one source, three files, valid opening plans and a model and icon for every item.
import subprocess,sys
sys.path.insert(0,'tools')
import ground
assert len(ground.WILD) >= 60
raw=json.loads(Path('content/ground.json').read_text())
assert max(c.get('since',0) for f in(raw['catalog'],json.loads(Path('content/robe.json').read_text())) for c in f.values())<=int(__import__('re').search(r'KNOWS := (\d+)',Path('client/services/session.gd').read_text()).group(1)),'KNOWS in session.gd'
assert raw['map']==ground.MAP and raw['catalog']==json.loads(json.dumps(ground.CATALOG))
side=json.loads(Path('server/ground_data.ts').read_text().split('=',1)[1])
assert all(raw[k]==v for k,v in side.items())
for line in Path('client/domain/ground_data.gd').read_text().splitlines()[1:]:
 k,v=re.fullmatch(r'const (\w+) = (.*)',line).groups();assert json.loads(v)==raw[k.lower()],k
for k,c in raw['catalog'].items():
 if c['group']=='flag':
  assert c['nb'] and c['en'] and c['price']==40 and c['level']==1;continue
 assert c['nb'] and c['en'] and (c['price']>0)!=(c.get('gems',0)>0) and 1<=c['level']<=120 and Path(f'client/art/icons/{k}.png').exists(),k
 assert k=='gravel' or Path(f'client/art/village/d_{k}.glb').exists() or Path(f'client/art/village/{k}.glb').exists(),k
flags=[c['flag'] for c in raw['catalog'].values() if c['group']=='flag'];assert flags==list(range(245)) and Path('client/art/flags.webp').exists() and Path('client/art/village/d_flagpole.glb').exists()
for i in range(2,51):assert i in(4,17) or Path(f'client/art/village/b{i:02d}.glb').exists(),i
print('PASS',len(raw['catalog']),'shelter items with model, icon and both languages, ten areas with valid opening plans')

# Daily work: one source, three files, every item with a picture.
import goods
kinds,posts=goods.build();goods.verify(kinds,posts)
raw=json.loads(Path('content/goods.json').read_text())
assert json.loads(Path('server/goods.ts').read_text().split('=',1)[1])==raw
for line in Path('client/domain/goods.gd').read_text().splitlines()[1:]:
 k,v=re.fullmatch(r'const (\w+) = (.*)',line).groups();assert json.loads(v)==raw[k.lower()],k
for k in raw['goods']:assert Path(f'client/art/icons/g_{k}.png').exists(),k
for k,p in raw['posts'].items():
 k=p.get('of',k);assert Path(f'client/art/icons/w_{k}.png').exists() and all(Path(f'client/art/village/w_{k}{g}.glb').exists() for g in('','_2','_3')),k
for i in range(2,51):assert i in(4,17) or all(Path(f'client/art/village/b{i:02d}{g}.glb').exists() for g in('','_2','_3')),i
assert all(Path(f'client/art/village/k{s}_{n}.glb').exists() for s in range(3) for n in range(2,7)),'styles'
print('PASS',len(raw['goods']),'goods,',len(raw['posts']),'workshops and stations,',len(raw['goals']),'goals and',len(raw['badges']),'badges match in all three files')
islands=json.loads(Path('content/ground.json').read_text())['islands']
nature=Path('client/domain/nature.gd').read_text()
for k,v in islands.items():assert f'"{k}": {{' in nature and Path(f'client/art/islands/{k}.png').exists() and v[0] and v[1] and (v[3]>0)!=(v[4]>0) or k=='fjord',k
print('PASS',len(islands),'islands with a look, a picture and one price each')
# Every text in the game has Polish, and the file for the game is written from the same source.
import polish
texts=polish.check()
assert Path('client/domain/polish.gd').read_text()==polish.build(texts),'run python3 tools/polish.py'
print('PASS',len(texts),'texts in Polish')
partner=json.loads(Path('content/partner.json').read_text())
assert json.loads(Path('server/partner_data.ts').read_text().split('=',1)[1].strip().rstrip(';'))==partner,'run python3 tools/partner.py'
assert not partner['active'] or partner['signed'],'no shelter is shown before an agreement is signed'
print('PASS shelter share: %d per cent, %s'%(partner['percent'],partner['name'] if partner['active'] else 'no partner, nothing shown'))
