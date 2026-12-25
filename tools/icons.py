"""Crops each picture, adds a warm dark rim and a thin light line, and saves it at an even size."""
from pathlib import Path
import os
from PIL import Image,ImageFilter,ImageChops,ImageDraw
from concurrent.futures import ThreadPoolExecutor
TREES='bubblegum peachtree lilactree snowcherry wisteria pinkwillow mintmaple sunsetmaple rubymaple bluejacaranda goldenrain rainbowtree moontree'.split()
CATS=[l.split('"id": "')[1].split('"')[0] for l in Path('client/domain/breeds.gd').read_text().split('const CATS')[1].splitlines() if '"id"' in l]
def rim(p):
 i=Image.open(p).convert('RGBA')
 if p.stem in TREES or p.stem.startswith('cut_'):
  # Fallen petals are lovely on the ground, but in a small picture each one would get its own rim.
  a=i.getchannel('A');keep=a.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(13));i.putalpha(ImageChops.multiply(a,keep.point(lambda v:255 if v>30 else 0)))
 if p.stem.startswith(('pet_','pup_','old_','who_')):
  # Portraits sit in a round frame.
  k=6;m=Image.new('L',(i.width*4,i.height*4));ImageDraw.Draw(m).ellipse((k*4,k*4,m.width-k*4,m.height-k*4),fill=255);m=m.resize(i.size,Image.LANCZOS)
  cat=p.stem[4:] in CATS;o=Image.new('RGBA',i.size,(247,205,160,255) if cat else (168,219,226,255));o.alpha_composite(i);o.putalpha(m);i=o
 box=i.getchannel('A').point(lambda v:255 if v>30 else 0).getbbox()
 if not box:return p.name
 i=i.crop(box);n=118;k=n/max(i.size);i=i.resize((max(1,round(i.width*k)),max(1,round(i.height*k))),Image.LANCZOS)
 o=Image.new('RGBA',(132,132));at=((132-i.width)//2,(132-i.height)//2);o.paste(i,at)
 a=o.getchannel('A');wide=a.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(1.1))
 back=Image.new('RGBA',o.size,(62,38,24,0));back.putalpha(wide.point(lambda v:min(255,int(v*1.15))))
 back.alpha_composite(o);back.save(Path('client/art/icons')/p.name,optimize=True)
def main():
 files=[p for p in Path(os.getenv('PAW_PORTRAITS') or '.local/icons').glob('*.png')]
 seen={}
 for p in files:seen.setdefault(p.read_bytes(),[]).append(p.stem)
 same=[v for v in seen.values() if len(v)>2]
 assert not same,f'the same picture was drawn for {same}'
 with ThreadPoolExecutor(6) as run:empty=[x for x in run.map(rim,files) if x]
 assert not empty,empty
 print(len(files),'pictures')
main()
