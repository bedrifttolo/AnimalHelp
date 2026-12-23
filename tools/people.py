"""content/people.json -> client/domain/people.gd (only what the game needs to know)."""
import json
a=json.load(open('content/people.json'))
o='extends RefCounted\n# Eye colour, skin, age and room for a hat for each person. Made by tools/people.py from content/people.json.\nconst ALL = {\n'
o+=',\n'.join('\t"%s": {"eyes": "%s", "skin": "%s", "child": %s, "lash": %s, "hat": %s}'%(p['id'],p.get('eyes','5b3a22'),p['skin'],str(p.get('age')=='child').lower(),'1.0' if p['style'] in('long','wavy','bob','bun','tail','pigtails','braids','scarf','afro','curly') else '0.0','true' if not p.get('hat') and p['style'] in('short','long','crop','wavy','bob','braids','pigtails','tail','bald') else 'false') for p in a)
open('client/domain/people.gd','w').write(o+'\n}\n');print(len(a),'people')
