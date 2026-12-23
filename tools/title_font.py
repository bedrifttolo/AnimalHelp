"""The title letters with Polish in them. Lilita One lacks seven letters, small and capital, so they are put together from its own shapes.
The licence asks for another name on a changed font: Paw Title. python3 tools/title_font.py (needs fonttools)"""
from fontTools.ttLib import TTFont
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.reverseContourPen import ReverseContourPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
FROM='client/art/fonts/LilitaOne.ttf'
TO='client/art/fonts/PawTitle.ttf'
font=TTFont(FROM);shapes=font.getGlyphSet();glyf=font['glyf'];wide=font['hmtx']

def ogonek(pen,x):
 # A hook that starts inside the letter and is as heavy as the rest.
 p=lambda a,b:(x+a,b)
 pen.moveTo(p(66,34));pen.qCurveTo(p(0,-30),p(0,-94));pen.qCurveTo(p(0,-186),p(104,-186));pen.qCurveTo(p(150,-186),p(186,-168))
 pen.qCurveTo(p(196,-162),p(194,-150));pen.lineTo(p(188,-112));pen.qCurveTo(p(186,-100),p(172,-103));pen.qCurveTo(p(112,-114),p(112,-70));pen.qCurveTo(p(112,-24),p(176,34));pen.closePath()

def dot(pen,x,y,w,h):
 # The dot of the letter i, a little smaller.
 i=DecomposingRecordingPen(shapes);shapes['i'].draw(i)
 cut=[n for n,v in enumerate(i.value) if v[0]=='moveTo'][1]
 sx,sy=w/183,h/160;move=TransformPen(pen,(sx,0,0,sy,x-45*sx,y-549*sy))
 for name,args in i.value[cut:]:getattr(move,name)(*args)

def make(name,base,code,extra):
 pen=TTGlyphPen(None);whole=DecomposingRecordingPen(shapes);shapes[base].draw(whole);whole.replay(pen);extra(pen)
 g=pen.glyph();g.recalcBounds(glyf)
 font.setGlyphOrder(font.getGlyphOrder()+[name]) if name not in font.getGlyphOrder() else None
 glyf.glyphs[name]=g;glyf.glyphOrder=font.getGlyphOrder();wide[name]=(wide[base][0],g.xMin)
 for t in font['cmap'].tables:
  if t.isUnicode():t.cmap[code]=name

def acute(base,up):
 g=glyf[base];mid=(g.xMin+g.xMax)/2+22
 return lambda pen:shapes['acute'].draw(TransformPen(pen,(1,0,0,1,mid-181,up)))

new=[]
for low,name in (('c','cacute'),('n','nacute'),('s','sacute'),('z','zacute')):
 for base,up in ((low,0),(low.upper(),200)):
  n=name if up==0 else name.capitalize();new.append(n)
  make(n,base,ord({'c':'ć','n':'ń','s':'ś','z':'ź'}[low]) if up==0 else ord({'c':'Ć','n':'Ń','s':'Ś','z':'Ź'}[low]),acute(base,up))
for base,code,y in (('z','ż',545),('Z','Ż',742)):
 g=glyf[base];n=base+'dotaccent';new.append(n)
 make(n,base,ord(code),lambda pen:dot(pen,(g.xMin+g.xMax)/2-80,y,160,142))
for base,code,x in (('a','ą',326),('A','Ą',452),('e','ę',200),('E','Ę',258)):
 n=base+'ogonek';new.append(n);make(n,base,ord(code),lambda pen:ogonek(ReverseContourPen(pen),x))
font['maxp'].numGlyphs=len(font.getGlyphOrder())
if 'GDEF' in font and font['GDEF'].table.GlyphClassDef:
 for n in new:font['GDEF'].table.GlyphClassDef.classDefs[n]=1
for r in font['name'].names:
 text=r.toUnicode()
 if r.nameID in(1,4,16):r.string='Paw Title'
 if r.nameID==3:r.string='Paw Title 1.0, changed from an OFL font by Juan Montoreano'
 if r.nameID==6:r.string='PawTitle'
 if r.nameID==7:r.string=''
if 'DSIG' in font:del font['DSIG']
if 'FFTM' in font:del font['FFTM']
font.save(TO)
have=TTFont(TO).getBestCmap()
assert all(ord(c) in have for c in 'ąćęłńóśźżĄĆĘŁŃÓŚŹŻ„”–…')
print('PASS',len(new),'letters added to',TO)
