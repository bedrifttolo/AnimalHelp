"""The player's own character: one list for looks and wardrobe. Writes content/robe.json, server/robe_data.ts and
client/domain/robe_data.gd. The models are made from the same list by tools/blender/wardrobe.py.
Skin, eyes, hair and beard are free for everybody. Clothes cost coins, a few are only for diamonds, and some are
only sold while a feast lasts."""
import json
from pathlib import Path
SKIN=['f9dfc8','f6d3b4','f2c7a0','e6b088','d6a077','c98b62','b97a52','8d5a3c','6e452e','4a2c1e']
EYES=['5b3a22','33211a','8a5a2c','4a7a56','6f8f4a','4d7fa6','5b7f9a','7a6a9a','5b6b78']
HAIRS=['1f1a1c','3a2a22','5a3a26','8a4b2a','a34e24','c9652e','d9a441','efd9a0','e9e4da','8d8d8a','e8748a','9b7cc0','4c9fc0','5fae7a']
CLOTH=['fff6e6','d9c39a','a9672f','5b4a3a','2f3a4a','5c6470','c7513b','e8505b','f29ab8','f0963c','ffcf55','7cae5a','3f7f56','57a9a6','4c8fc0','3f5fa8','7a5fb0','b06aa8']
P={}
def add(slot,key,nb,en,level,price,gems=0,feast='',mode='two',**look):
 assert key not in P,key
 P[key]=dict(slot=slot,nb=nb,en=en,level=level,price=price,gems=gems,feast=feast,mode=mode,look=look)
# Hair. "under" is what is left of it below a hat.
UNDER=dict(crop='crop',short='short',spiky='short',bob='bob',long='long',wavy='wavy',bun='bun',tail='tail',pigtails='braids',braids='braids',curly='bob',afro='crop')
for k,nb,en in [('crop','Kort','Short crop'),('short','Sidelugg','Side fringe'),('spiky','Piggete','Spiky'),('bob','Bob','Bob'),('long','Langt','Long'),('wavy','Bølger','Waves'),('bun','Knute','Bun'),('tail','Hestehale','Ponytail'),
 ('pigtails','To haler','Pigtails'),('braids','Fletter','Braids'),('curly','Krøller','Curls'),('afro','Afro','Afro')]:add('hair','r_'+k,nb,en,1,0,style=k)
for k,nb,en,n in [('stubble','Kort skjegg','Short beard',.6),('beard','Helskjegg','Full beard',1.3)]:add('beard','r_'+k,nb,en,1,0,beard=n)
T=lambda *a,**k:add('top',*a,**k);L=lambda *a,**k:add('low',*a,**k);S=lambda *a,**k:add('shoe',*a,**k);H=lambda *a,**k:add('hat',*a,**k);F=lambda *a,**k:add('face',*a,**k);X=lambda *a,**k:add('extra',*a,**k)
T('r_tee','T-skjorte','T-shirt',1,0,shirt='tee',pattern='')
T('r_teepaw','Potetrøye','Paw T-shirt',1,0,shirt='tee',pattern='paw')
T('r_knit','Strikkegenser','Knitted sweater',1,0,shirt='sweater',pattern='knit')
T('r_teestripe','Stripete trøye','Striped T-shirt',2,60,shirt='tee',pattern='stripes')
T('r_teeheart','Hjertetrøye','Heart T-shirt',3,80,shirt='tee',pattern='heart')
T('r_plaid','Rutete skjorte','Plaid shirt',4,120,shirt='shirt',pattern='plaid')
T('r_dots','Prikkete skjorte','Dotted shirt',5,140,shirt='shirt',pattern='dots')
T('r_hoodie','Hettegenser','Hoodie',6,180,shirt='hoodie',pattern='paw')
T('r_turtle','Høyhalset genser','Turtleneck',8,220,shirt='turtle',pattern='block')
T('r_jacket','Turjakke','Outdoor jacket',10,300,shirt='jacket',pattern='')
T('r_teestar','Stjernetrøye','Star T-shirt',12,340,shirt='tee',pattern='star')
T('r_flower','Blomsterskjorte','Flower shirt',15,420,shirt='shirt',pattern='flower')
T('r_scrubs','Klinikktøy','Clinic scrubs',18,520,shirt='scrubs',pattern='')
T('r_vet','Dyrlegefrakk','Vet coat',25,1200,shirt='scrubs',pattern='',extra=['coat'],layers=['top','coat','sleeve','metal'],a='57a9a6',mode='own')
T('r_rainbow','Regnbuegenser','Rainbow sweater',6,0,20,mode='own',shirt='sweater',pattern='rainbow')
T('r_galaxy','Stjernehimmel','Starry night hoodie',12,0,35,mode='own',shirt='hoodie',pattern='galaxy',a='2c2f66')
T('r_gold','Gulljakke','Golden jacket',20,0,60,mode='own',shirt='jacket',pattern='gold',a='f0b43c')
T('r_nordic','Julegenser','Christmas sweater',2,160,0,'christmas','own',shirt='sweater',pattern='nordic',a='c23b3b')
T('r_santa','Nissejakke','Santa jacket',5,320,0,'christmas','own',shirt='jacket',pattern='santa',a='d0342c')
T('r_sequin','Paljettrøye','Sequin top',3,220,0,'newyear','own',shirt='turtle',pattern='sequin',a='4a4f9a')
T('r_hearts','Hjertegenser','Sweater full of hearts',2,180,0,'valentine','own',shirt='sweater',pattern='hearts',a='f7a8c0',b='d8344c')
T('r_silk','Silkejakke','Silk jacket',3,260,0,'lunar','own',shirt='jacket',pattern='cloud',a='c8302c',b='ffcf55')
T('r_eggs','Påskegenser','Easter sweater',2,180,0,'easter','own',shirt='sweater',pattern='eggs',a='ffe07a')
T('r_bunad','Festdrakt','Embroidered vest',2,280,0,'may','own',shirt='shirt',pattern='bunad',a='fffaf0')
T('r_meadow','Sommerbluse','Midsummer blouse',2,180,0,'midsummer','own',shirt='shirt',pattern='meadow',a='fffaf0')
T('r_animals','Dyrenes dag-trøye','Animal Day T-shirt',2,160,0,'animals','own',shirt='tee',pattern='paws',a='ff9a3d',b='fff6e6')
T('r_bones','Skjelettrøye','Skeleton top',2,200,0,'halloween','own',shirt='turtle',pattern='ribs',a='2a2833')
T('r_harvest','Høstskjorte','Harvest shirt',2,180,0,'harvest','own',shirt='shirt',pattern='plaid',a='c7663b',b='f3dfb4')
L('r_trousers','Bukse','Trousers',1,0,legs='trousers')
L('r_shorts','Shorts','Shorts',1,0,legs='shorts')
L('r_skirt','Skjørt','Skirt',1,0,legs='skirt')
L('r_wide','Vid bukse','Wide trousers',4,120,legs='wide')
L('r_jeans','Lappede jeans','Patched jeans',6,180,legs='trousers',lowpat='jeans')
L('r_longskirt','Langt skjørt','Long skirt',7,200,legs='dress')
L('r_dungaree','Snekkerbukse','Dungarees',9,280,legs='trousers',extra=['dungaree'])
L('r_flowerskirt','Blomsterskjørt','Flower skirt',11,320,legs='skirt',lowpat='flowers')
L('r_starskirt','Stjerneskjørt','Starlight skirt',10,0,25,mode='own',legs='dress',lowpat='stars',a='3b3f8a',b='ffe07a')
L('r_goldpants','Gullbukse','Golden trousers',20,0,45,mode='own',legs='trousers',lowpat='gold',a='f0b43c')
L('r_santapants','Nissebukse','Santa trousers',3,180,0,'christmas','own',legs='trousers',lowpat='santa',a='d0342c')
L('r_bunadskirt','Festskjørt','Embroidered skirt',2,260,0,'may','own',legs='dress',lowpat='border',a='2f3f6a')
S('r_sneakers','Joggesko','Sneakers',1,0,shoe='')
S('r_boots','Tursko','Hiking boots',4,120,shoe='+')
S('r_goldshoes','Gullsko','Golden shoes',15,0,25,mode='own',shoe='',a='f5b83c')
H('r_headscarf','Hodeplagg','Headscarf',1,0,style='scarf',layers=['cloth'])
H('r_cap','Caps','Cap',2,60,hat=['cap','x'])
H('r_beanie','Lue med dusk','Bobble hat',3,80,hat=['beanie','x'])
H('r_helmet','Hjelm','Helmet',12,260,hat=['helmet','x'])
# These borrow the animals' hats, so player and dog can match.
for k,m,nb,en,lv,pr,g,f in [('r_straw','strawhat','Stråhatt','Straw hat',5,110,0,''),('r_beret','beret','Alpelue','Beret',8,170,0,''),('r_wreath','flowercrown','Blomsterkrans','Flower crown',9,190,0,''),('r_explorer','explorer','Oppdagerhatt','Explorer hat',14,300,0,''),
 ('r_captain','captain','Kapteinslue','Captain hat',22,640,0,''),('r_crown','crown','Kongekrone','Crown',10,0,50,''),('r_santahat','santahat','Nisselue','Santa hat',1,60,0,'christmas'),('r_antlers','antlers','Reinsdyrgevir','Reindeer antlers',2,120,0,'christmas'),
 ('r_starhat','starhat','Stjernehatt','Star hat',1,100,0,'newyear'),('r_bunnyears','bunnyears','Kaninører','Bunny ears',1,100,0,'easter'),('r_studenthat','paradehat','Studenterlue','Parade cap',1,120,0,'may'),('r_sunwreath','sunwreath','Midtsommerkrans','Midsummer wreath',1,100,0,'midsummer'),
 ('r_partyhat','partyhat','Festhatt','Party hat',1,80,0,'animals'),('r_witchhat','witchhat','Heksehatt','Witch hat',1,120,0,'halloween')]:H(k,nb,en,lv,pr,g,f,'pet',model='e_'+m)
F('r_glasses','Briller','Glasses',1,0,glasses=1,layers=['metal'])
F('r_sunglasses','Solbriller','Sunglasses',5,140,glasses=1,lens=1,layers=['metal'])
F('r_heartglasses','Hjertebriller','Heart sunglasses',8,0,15,glasses=1,lens=2,layers=['metal'])
X('r_scarf','Skjerf','Scarf',2,60,extra=['scarf'],layers=['cloth2'])
X('r_apron','Forkle','Apron',5,140,extra=['apron'],layers=['apron'])
X('r_bag','Skulderveske','Shoulder bag',7,180,extra=['bag'],layers=['bag'])
X('r_camera','Kamera','Camera',10,280,extra=['camera'],layers=['metal'],mode='own')
X('r_cape','Heltekappe','Hero cape',12,0,40,cape=1,layers=['cape'])
X('r_wings','Alvevinger','Fairy wings',15,0,55,mode='own',wings=1,layers=['wings'])
START=dict(skin=2,eyes=0,hair='r_bob',tint=3,beard='',freckles=0,lash=0,top='r_teepaw',top1=13,top2=0,low='r_trousers',low1=4,low2=0,shoe='r_sneakers',shoe1=7,hat='',hat1=7,face='',face1=4,extra='',extra1=10)
if __name__=='__main__':
 body={k:{q:v for q,v in d.items() if q!='look'}|({'model':d['look']['model']} if 'model' in d['look'] else {})|({'under':'r_'+UNDER[k[2:]]+'_h'} if d['slot']=='hair' else {}) for k,d in P.items()}
 old=Path('content/robe_const.json');const=json.loads(old.read_text()) if old.exists() else {}
 for k in body:
  if k in const:body[k]['third']=const[k]
 Path('content/robe.json').write_text(json.dumps(body,ensure_ascii=False,indent=0)+'\n')
 Path('server/robe_data.ts').write_text('const robeData: any = '+json.dumps(dict(pieces={k:{q:d[q] for q in('slot','level','price','gems','feast')} for k,d in P.items()},start=START,skin=len(SKIN),eyes=len(EYES),tint=len(HAIRS),cloth=len(CLOTH)))+'\n')
 Path('client/domain/robe_data.gd').write_text('extends RefCounted\n# Made by tools/robe.py\n'+''.join('const %s = %s\n'%(n,json.dumps(v,ensure_ascii=False)) for n,v in dict(SKIN=SKIN,EYES=EYES,HAIRS=HAIRS,CLOTH=CLOTH,START=START,THIRDS=const,ALL=body).items()))
 print(len(P),'pieces',{s:sum(d['slot']==s for d in P.values()) for s in('hair','beard','top','low','shoe','hat','face','extra')})
