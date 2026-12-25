"""Pictures for the phone's notifications, cut from the game's own logo and app icon.
Android's status bar only shows a white shape: the heart with the paw from client/art/logo.png. Tilly stands beside the text.
iPhone shows the app icon by itself. python3 tools/note_art.py"""
from pathlib import Path
from PIL import Image,ImageChops,ImageDraw,ImageFilter
RES=Path('mobile/android/res')

def heart():
 c=Image.open('client/art/logo.png').convert('RGB').crop((725,660,1000,897))
 r,g,b=c.split()
 red=ImageChops.multiply(r.point(lambda v:255 if v>95 else 0),ImageChops.multiply(g.point(lambda v:255 if v<95 else 0),b.point(lambda v:255 if v<95 else 0)))
 red=red.filter(ImageFilter.MedianFilter(5))
 # The red field is one piece. Everything it encloses belongs to the heart, and what is not red in there is the paw.
 field=red.copy();ImageDraw.floodfill(field,(137,68),128);field=field.point(lambda v:255 if v==128 else 0)
 around=ImageChops.invert(field);ImageDraw.floodfill(around,(0,0),128)
 paw=around.point(lambda v:255 if v==255 else 0).filter(ImageFilter.MedianFilter(5))
 # The shine at the top of the heart is not part of the paw.
 gloss=paw.copy();ImageDraw.Draw(gloss).rectangle((0,52,gloss.width,gloss.height),fill=0);paw=ImageChops.subtract(paw,gloss)
 field=ImageChops.lighter(field,gloss)
 whole=ImageChops.lighter(field,paw).filter(ImageFilter.MaxFilter(15))
 return ImageChops.subtract(whole,paw.filter(ImageFilter.MaxFilter(3)))

def tilly(n,round_):
 i=Image.open('client/art/icon.png').convert('RGBA').resize((n,n),Image.LANCZOS)
 m=Image.new('L',(n*4,n*4));ImageDraw.Draw(m).rounded_rectangle((0,0,n*4-1,n*4-1),round_*4,fill=255)
 i.putalpha(m.resize((n,n),Image.LANCZOS));return i

def main():
 shape=heart();shape=shape.crop(shape.getbbox())
 for name,n in (('mdpi',24),('hdpi',36),('xhdpi',48),('xxhdpi',72),('xxxhdpi',96)):
  k=n*11/12/max(shape.size);small=shape.resize((round(shape.width*k),round(shape.height*k)),Image.LANCZOS)
  a=Image.new('L',(n,n));a.paste(small,((n-small.width)//2,(n-small.height)//2))
  o=Image.new('RGBA',(n,n),(255,255,255,0));o.putalpha(a)
  to=RES/f'drawable-{name}';to.mkdir(parents=True,exist_ok=True);o.save(to/'paw_note.png',optimize=True)
 to=RES/'drawable-nodpi';to.mkdir(parents=True,exist_ok=True)
 tilly(256,0).convert('RGB').save(to/'paw_tilly.webp',quality=88)
 tilly(132,30).save('client/art/icons/u_tilly.png',optimize=True)
 print('PASS notification pictures')
main()
