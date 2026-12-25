"""Polish: collects every bilingual text in the game, checks content/polish.json against it and writes client/domain/polish.gd.
python3 tools/polish.py          write the file for the game
python3 tools/polish.py missing  list texts without Polish
A row is [English, Norwegian, Polish]. The Norwegian text tells two equal English texts apart (Play: Spill or Lek)."""
import json,re,sys
from pathlib import Path
SOURCE=Path('content/polish.json')
TARGET=Path('client/domain/polish.gd')
LIT=r'"((?:[^"\\]|\\.)*)"'
def call(extra=''):return (re.compile(r'(?<![\w.])(?:words|tr2|Lang\.say%s)\(\s*'%extra+LIT+r'\s*,\s*'+LIT+r'\s*\)'),
 re.compile(r'(?<![\w.])(?:words|tr2|Lang\.say%s)\(\s*"'%extra))
# Lists in the code: file, where the list starts, length of a row, places of the Norwegian text (English is the next one).
LISTS=[('domain/life.gd','const ASKS',4,[2]),('domain/reminders.gd','static func plan',2,[0]),('domain/training.gd','const CARDS',6,[0,2,4]),
 ('views/guide.gd','const ',5,[1,3]),('views/harbor.gd','const HOME_LETTERS',2,[0]),('views/hud.gd','var words := {',2,[0]),
 ('views/mirror.gd','const PAGES',4,[2]),('views/mirror.gd','const CLOTHES',4,[2]),('views/mirror.gd','const BODY',4,[2]),('views/mirror.gd','const GROUPS',4,[1]),('views/salon.gd','const TABS',4,[2]),('views/clinic.gd','const STEPS',6,[4]),('views/gym.gd','const USE',5,[1]),
 ('views/heart.gd','const TITLES',2,[0]),('views/heart.gd','const NEWS',2,[0]),('views/heart.gd','const BOARDS',4,[2]),('views/social.gd','const BOOK',6,[2,4]),('views/start.gd','const TIPS',2,[0]),('views/trays.gd','const NAMES',2,[0]),
 ('views/grownup.gd','const REASONS',4,[1]),('views/arrivals.gd','const TRIPS',4,[2]),('views/windows.gd','const TABS',4,[2]),('views/windows.gd','var names := [["Sjø"',2,[0])]
DATA=['ground_data','life_data','robe_data','goods','levels','buildings','breeds','stories','families','clues','homes_data']
# Rows without names: data list, places of the Norwegian text.
ROWS={'stories.CASES':[0,3,5,7],'families.ALL':[0,2],'clues.ALL':[0],'goods.GUESTS':[0],'ground_data.ZONES':[1,3],'ground_data.ISLANDS':[0]}

def lit(s):return json.loads('"'+s.replace('\n','\\n').replace('\t','\\t').replace("\\'","'")+'"')

def consts(name):
 t=Path(f'client/domain/{name}.gd').read_text()
 for m in re.finditer(r'^const (\w+)\s*=\s*',t,re.M):
  body=re.sub(r',(\s*[\]}])',r'\1',t[m.end():].split('\nconst ')[0])
  yield m[1],json.JSONDecoder().raw_decode(body)[0]

def collect():
 """{(English, Norwegian): where it was first seen}"""
 found={}
 def add(nb,en,where):
  # A garment and its print are two names, each with its own Polish.
  if where.startswith('robe_data') and ' • ' in en:
   for e,n in zip(en.split(' • '),nb.split(' • ')):add(n,e,where)
   return
  if en or nb:found.setdefault((en,nb),where)
 for path in sorted(Path('client/views').glob('*.gd'))+sorted(Path('client/domain').glob('*.gd'))+sorted(Path('client/services').glob('*.gd')):
  if path.stem in DATA or path.stem in('polish','lang'):continue
  t=path.read_text()
  # The small games have a short name of their own for it.
  whole,start=call('|text' if path.stem=='activities' else '|say' if path.stem in ('play_overlay','toybox') else '')
  calls=list(whole.finditer(t))
  odd=[t[m.start():m.start()+70] for m in start.finditer(t) if m.start() not in {c.start() for c in calls}]
  assert not odd,(path.name,odd)
  for m in calls:add(lit(m[1]),lit(m[2]),path.stem)
 for file,start,size,at in LISTS:
  t=Path('client',file).read_text();t=t[t.index(start):]
  if start.startswith('const ') and start!='const ':t=t.split('\n]')[0] if '\n]' in t else t
  if start.startswith('for ') or start.startswith('var names'):t=t.split('\n')[0]
  if start=='var words := {':t=t.split('\n\t}')[0]
  if start in('const NAMES','const ASKS','const USE','const NEWS','const STEPS'):t=t.split('\n}')[0]
  n=0
  for m in re.finditer(r'\[\s*('+LIT+r'(?:\s*,\s*'+LIT+r')*)\s*\]',t):
   row=[lit(x) for x in re.findall(LIT,m[1])]
   if len(row)!=size:continue
   n+=1
   for i in at:add(row[i],row[i+1],file[6:-3]+' list')
  assert n,(file,start)
 def walk(x,where):
  if isinstance(x,dict):
   for k,v in x.items():
    if k=='en' or k.endswith('_en'):add(x[k[:-2]+'nb'],v,where)
    walk(v,where)
  elif isinstance(x,list):
   for v in x:walk(v,where)
 for name in DATA:
  for const,value in consts(name):
   where=f'{name}.{const}'
   if where=='goods.STYLE':
    for part in('walls','roofs','kits'):
     for row in value[part]:add(row[0],row[1],where)
   elif where in ROWS:
    for row in(value.values() if isinstance(value,dict) else value):
     for i in ROWS[where]:add(row[i],row[i+1],where)
   else:walk(value,where)
 return found

def forms(s):return re.findall(r'%[-+0-9.]*[dsf%]|\{\w+\}',s)

def check():
 found=collect();rows=json.loads(SOURCE.read_text())
 have={(r[0],r[1]):r[2] for r in rows}
 assert len(have)==len(rows),'the same text twice'
 missing=[k for k in found if not have.get(k)]
 assert not missing,f'{len(missing)} texts without Polish, for instance {missing[:3]}. See python3 tools/polish.py missing'
 stale=[k for k in have if k not in found]
 if stale:print('NOTE',len(stale),'rows in content/polish.json are not used any more, for instance',stale[0][0])
 have={k:pl for k,pl in have.items() if k in found}
 for(en,nb),pl in have.items():
  assert forms(en)==forms(pl),('placeholders',en,pl)
  assert pl==pl.strip() or en!=en.strip(),('spaces',en,pl)
  assert en[-1:]!=' ' or pl[-1:]==' ',('space at the end',en,pl)
  for m in re.findall(r'\{[^}]*\|[^}]*\}',pl):assert m.count('|')==2,('three forms',pl)
 return have

def build(have):
 """English -> Polish. Where one English text has several meanings, English|Norwegian -> Polish."""
 by={}
 for(en,nb),pl in have.items():by.setdefault(en,{})[nb]=pl
 out={}
 for en,m in by.items():
  if len(set(m.values()))==1:out[en]=next(iter(m.values()))
  else:out.update({f'{en}|{nb}':pl for nb,pl in m.items()})
 return 'extends RefCounted\n# Written by tools/polish.py from content/polish.json.\nconst ALL = '+json.dumps(out,ensure_ascii=False)+'\n'

if __name__=='__main__':
 if sys.argv[1:]==['missing']:
  have={(r[0],r[1]) for r in json.loads(SOURCE.read_text())} if SOURCE.exists() else set()
  for(en,nb),where in collect().items():
   if(en,nb) not in have:print(json.dumps([where,en,nb],ensure_ascii=False))
 else:
  have=check();TARGET.write_text(build(have));print('PASS',len(have),'texts in Polish')
