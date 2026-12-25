"""Puts the portraits of the animals in round frames and lays them on shared sheets: client/art/kin. The order is the one in
client/domain/kin_sheet.gd: grown, little and grey, breed by breed, colour by colour."""
import json,re
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageFilter,ImageDraw
CELL=132;WIDE=8;RAW=Path('.local/kin');OUT=Path('client/art/kin')
source=Path('client/domain/breeds.gd').read_text()
rows=[(b,b.get('cat',c=='CATS')) for c in('DOGS','CATS','MIXES') for b in json.loads('['+re.search(r'const '+c+r' = \[\n(.*?)\n\]',source,re.S).group(1)+']')]
names=[(age+b['id']+'.%d'%v,cat) for age in('pet_','pup_','old_') for b,cat in rows for v in range(len(b['coats']))]
k=6;mask=Image.new('L',(800,800));ImageDraw.Draw(mask).ellipse((k*4,k*4,800-k*4,800-k*4),fill=255);mask=mask.resize((200,200),Image.LANCZOS)
def frame(x):
 name,cat=x;i=Image.open(RAW/(name+'.png')).convert('RGBA');assert i.getchannel('A').getbbox(),name
 o=Image.new('RGBA',i.size,(247,205,160,255) if cat else (168,219,226,255));o.alpha_composite(i);o.putalpha(mask);o=o.crop(mask.point(lambda v:255 if v>30 else 0).getbbox()).resize((118,118),Image.LANCZOS)
 p=Image.new('RGBA',(CELL,CELL));p.paste(o,(7,7));wide=p.getchannel('A').filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(1.1));back=Image.new('RGBA',p.size,(62,38,24,0));back.putalpha(wide.point(lambda v:min(255,int(v*1.15))));back.alpha_composite(p);return back
OUT.mkdir(parents=True,exist_ok=True)
with ThreadPoolExecutor(4) as run:cells=list(run.map(frame,names))
import hashlib
same={}
for (n,_),c in zip(names,cells):same.setdefault(hashlib.md5(c.tobytes()).hexdigest(),[]).append(n)
assert not[v for v in same.values() if len(v)>1],[v for v in same.values() if len(v)>1][:4]
for s in range(0,len(cells),64):
 part=cells[s:s+64];page=Image.new('RGBA',(CELL*WIDE,CELL*((len(part)+WIDE-1)//WIDE)))
 for i,c in enumerate(part):page.paste(c,(i%WIDE*CELL,i//WIDE*CELL))
 f=OUT/('kin_%02d.webp'%(s//64));page.save(f,quality=88,method=6)
 g=Path(str(f)+'.import')
 if not g.exists():g.write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://art/kin/%s"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.88\nmipmaps/generate=false\ndetect_3d/compress_to=0\n'%f.name)
print('PASS kin',len(cells),'portraits on',(len(cells)+63)//64,'sheets',sum(f.stat().st_size for f in OUT.glob('*.webp'))//1024,'kB')
