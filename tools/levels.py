import re,json,pathlib
rows=[]
for line in open("docs/BRIEF.md"):
 m=re.fullmatch(r'\| (\d+) \| (\d+) \| (.+?) \| (\d+) \| (.+?) \|\n',line)
 if not m:continue
 i,xp,nb,cost,t=m.groups()
 sec=sum(int(n)*{'s':1,'min':60,'t':3600}[u] for n,u in re.findall(r'(\d+) (min|t|s)',t))
 rows.append(dict(id=int(i),xp=int(xp),nb=nb,cost=int(cost),time=sec))
names="Play corner|Cat shelf|Extra dog room|Visiting trail|Extra cat room|Grooming station|Clinic|Scent garden|Climbing room|East harbor|Kitchen|Photo nook|Rescue van|Quiet wing|Volunteer house|Family room|Foster map|Exercise yard|Toy workshop|South meadow|Senior lounge|Cat tunnel|Training hall|Rehab room|Summer pier|Grooming studio|Guest room|Forest trail|Winter garden|Fjord hill|Sensory garden|Mobile clinic|Lookout trail|Rain shelter|Neighboring harbor|Library|Art studio|Cat café|Family courtyard|North beach|Attic|Accessible playground|Visitor center|Twilight trail|Fjord festival|Outdoor kitchen|Boathouse|View garden|Memory wall|Lighthouse".split('|')
assert len(rows)==len(names)==50
# Names that say what the animals do there. The brief keeps the first ones.
NAMES={10: ('Havnekennelen', 'Harbor kennels'), 20: ('Engkennelen', 'Meadow kennels'), 25: ('Badebrygga', 'Paddling pier'), 30: ('Skoghyttene til dyra', 'Hillside kennels'), 35: ('Redningskaia', 'Rescue dock'), 36: ('Lesestua', 'Reading nook'), 37: ('Halsbåndverkstedet', 'Collar studio'), 39: ('Vennetunet', 'Buddy courtyard'), 40: ('Strandstien', 'Beach run'), 41: ('Teppeloftet', 'Blanket loft'), 43: ('Dyreskolen', 'Meet-the-pets hall'), 45: ('Dyrescenen', 'Paws on stage'), 46: ('Hjelpernes utekjøkken', 'Helpers’ kitchen'), 47: ('Redningsbåthuset', 'Rescue boathouse'), 15: ('Hjelperhuset', 'Helpers’ house'), 48: ('Utsiktskennelen', 'Garden kennels'), 49: ('Minneveggen', 'Happy homes wall'), 27: ('Familiestua', 'Family guest room'), 16: ('Barnerommet', 'Mother and baby room'), 11: ('Dyrekjøkkenet', 'Pet kitchen'), 6: ('Badet', 'Bath house'), 7: ('Dyreklinikken', 'Pet clinic'), 50: ('Fyret som viser vei', 'Homecoming lighthouse')}
for r,n in zip(rows,names):
 r['en']=n
 if r['id'] in NAMES:r['nb'],r['en']=NAMES[r['id']]
 assert r['xp']==sum(100+20*i+2*i*i for i in range(r['id']-1))
pathlib.Path('content/levels.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2))
pathlib.Path('server/data.ts').write_text('const levels='+json.dumps(rows,ensure_ascii=False)+'\n')
pathlib.Path('client/domain/levels.gd').write_text('extends RefCounted\nconst ALL='+json.dumps(rows,ensure_ascii=False)+'\n')
