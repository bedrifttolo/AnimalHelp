from pathlib import Path
import json
p=Path('client/domain/stories.gd')
cases=json.loads(p.read_text().split("=",1)[1])[:10]
for line in Path("content/additional.psv").read_text().splitlines():
 row=line.split('|')
 assert len(row)==8
 row.insert(2,cases[len(cases)%10][2])
 cases.append(row)
assert len(cases)==40
p.write_text('extends RefCounted\nconst CASES=[\n'+',\n'.join(' '+json.dumps(row,ensure_ascii=False) for row in cases)+'\n]\n')
names="Liv og Per|Familien Solvik|Kari|Tora og Eilif|Anders|Lise|Ane og Olav|Signe|Edvin|Guri og Tom|Pål|Mari|Erik og Emil|Vilde|Åse|Jo og Frida|Kaja|Erle og Trygve|Berit|Knut|Lars og Eli|Terje|Lisa og Kim|Håkon|Anita|Ylva|Nina og Sverre|Johanne|Trond|Fredrik og Geir|Astrid|Grete|Einar|Idun|Åsmund og Ida|Nora|Mats|Ellen og Ulf|Dagny|Tove|Henrik og Maja|Alma|Familien Dahl|Oskar|Brit og Stig|Thea|Even|Hanna|Tine og Tor|Ingrid|Leif|Oda og Rune|Ivar|Mia|Vera og Jens|Familien Lund|Heidi|Familien Fjell|Solveig|Ragnhild og Roar".split('|')
eng="May & Ben|The Brooks family|Carrie|Tara & Eli|Andrew|Liz|Ann & Oliver|Sydney|Ed|Grace & Tom|Paul|Mary|Eric & Em|Violet|Amy|Joe & Freda|Kate|Erin & Ty|Beth|Ken|Lee & Ellie|Terry|Lisa & Kim|Henry|Anita|Yvonne|Nina & Sam|Joanne|Trent|Fred & Guy|Ashley|Greta|Ian|June|Owen & Ida|Nora|Matt|Helen & Will|Dawn|Tina|Harry & Maya|Alma|The Day family|Oscar|Britt & Steve|Tia|Evan|Hannah|Tess & Tim|Indy|Levi|Olivia & Ryan|Ivor|Mia|Vera & James|The Lane family|Heidi|The Hill family|Sally|Rachel & Roy".split('|')
routines=[
("Rolige morgener","Slow mornings"),("Korte turer før jobb","Short walks before work"),("Leser høyt om kvelden","Evening stories"),("Jobber hjemme","Works from home"),("Deler på dagvaktene","Shared daytime care"),("Tidlig frokost","Early breakfast"),("Faste hvilestunder","Scheduled quiet time"),("Vant til eldre dyr","Senior pet experience"),("Legger opp snusespor","Sets scent trails"),("Leker etter lunsj","Play after lunch"),("Tar imot fosterfamilier","Foster experience"),("Hagearbeid ved soloppgang","Gardening at dawn")]
homes=[("vindusbenk","window seat"),("skjermet hage","sheltered garden"),("trinnfri gang","step-free hall"),("stille lesekrok","quiet reading nook"),("eget hvilerom","dedicated rest space")]
families=[]
assert len(names)==len(eng)==60
for i,(n,e) in enumerate(zip(names,eng)):
 a=routines[i%12];b=homes[i//12 if i not in [1,13] else int(i==1)]
 families.append([n,e,a[0]+', '+b[0],a[1]+', '+b[1]])
assert len(set(f[2] for f in families))==60
Path('client/domain/families.gd').write_text('extends RefCounted\nconst ALL=[\n'+',\n'.join(' '+json.dumps(row,ensure_ascii=False) for row in families)+'\n]\n')
clues=[r.split('|') for r in Path('content/clues.psv').read_text().splitlines()]
assert len(clues)==50 and len(set(c[1] for c in clues))==50
Path('client/domain/clues.gd').write_text('extends RefCounted\nconst ALL=[\n'+',\n'.join(' '+json.dumps(row,ensure_ascii=False) for row in clues)+'\n]\n')
