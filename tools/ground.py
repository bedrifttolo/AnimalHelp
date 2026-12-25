"""One source for the shelter grounds: coast, areas, roads, building plots, decoration catalog and the
items each area opens with. Writes content, server and client data. One cell is one metre.

An item at (x, z) with footprint w x d covers cells from x - w//2 and z - d//2. Quarter turns swap w and d."""
import json,sys
sys.path.insert(0,'tools')
from goods import FIXED,build as goods_build
from pathlib import Path
COAST=[[-13,8],[0,8],[13,8],[20,9.4],[28,8.8],[34,5],[36,-4],[34.6,-13],[36,-22],[33.8,-31],[35.4,-40],[33,-50],[27,-58],[15,-61.6],[2,-60.4],[-11,-62],[-23,-58.8],[-32,-51],[-34.6,-41],[-32.4,-32],[-35.6,-22],[-34.4,-12],[-36,-3],[-33.4,5],[-27,8.8],[-19,9.4]]
# level, name nb/en, purpose nb/en, sign (x, z), bounds (x, z, w, d)
ZONES=[
 [1,'Tunet','The yard','Velkomst','Welcome',[0,-20],[-13,-20,26,28]],
 [10,'Havna øst','East harbor','Stell og ro','Care and calm',[18,4.5],[13,-20,24,30]],
 [20,'Sørenga','South meadow','Aktivitetspark','Activity park',[-15,.5],[-37,-20,24,30]],
 [30,'Fjordlia','Fjord hill','Rolig skog','Quiet woods',[4,-20.5],[-37,-38,74,18]],
 [40,'Nordstranda','North beach','Møteplassen','Meeting place',[4,-39.5],[-37,-63,74,25]]]
# cells: x, z, w, d, level that shows it
ROADS=[[-33,1,66,2,1],[-1,3,2,5,1],[-1,-58,2,51,1],[-12,-7,24,2,1],[-12,-5,2,6,1],[10,-5,2,6,1],[-11,-14,22,2,1],
 [15,-9,18,2,10],[26,-7,2,8,10],[26,-16,2,7,10],[-33,-9,18,2,20],[-28,-7,2,8,20],[-28,-16,2,7,20],[-25,3,2,6,1],
 [-31,-23,65,2,30],[-31,-32,44,2,30],[-31,-42,62,2,40],[-26,-52,52,2,40],[-9,-59,19,2,40]]
# The kitchen garden west of the yard is open from the start.
GARDEN=[-34,3,21,6]
BLOCK=[[12,-19,3,27],[11,-23,5,4],[16,4,4,1],[-17,0,4,1],[2,-21,4,1],[2,-40,4,1],[13,-39,18,2]]
# id: x, z, quarter turns. Docks keep their place on the shoreline and are not part of the grid.
PLOTS={2:[-9,-10,0],3:[-4,-10,0],5:[4,-10,0],6:[9,-10,0],7:[-9,-17,0],8:[-4,-17,0],9:[4,-17,0],
 10:[18,-2,0],11:[24,-2,0],13:[30,-2,0],14:[18,-12,0],15:[24,-12,0],16:[30,-12,0],12:[23,6,0],18:[29,5,0],19:[24,-18,0],
 20:[-18,-2,0],21:[-24,-2,0],23:[-30,-2,0],24:[-18,-12,0],26:[-24,-12,0],27:[-30,-12,0],22:[30,-18,0],28:[-24,-18,0],29:[-30,-18,0],25:[-24,10.2,0],
 30:[-26,-26,0],31:[-17,-26,0],32:[-8,-26,0],33:[8,-26,0],34:[17,-26,0],36:[-26,-35,0],37:[-17,-35,0],38:[-8,-35,0],39:[8,-35,0],35:[36.4,-22,1],
 41:[-26,-45,0],42:[-17,-45,0],43:[-8,-45,0],44:[8,-45,0],45:[17,-45,0],46:[-18,-55,0],48:[-9,-55,0],49:[8,-55,0],50:[22,-55,0],40:[-5,-62.2,2],47:[8,-61.8,2]}
# Plots that stand in another area than their level says.
AREA_OF={22:1}
DOCKS=[25,35,40,47]
HOMES=[[0,-2,0],[-6,-2,0],[6,-2,0],[-6,5,0]]
WIDE=[10,14,20,30,39,48]
# id: nb, en, group, w, d, coins, level, layer (0 on the ground, 1 standing), walk, use
I=lambda nb,en,g,w,d,p,l,use='',walk=0,layer=1:dict(nb=nb,en=en,group=g,w=w,d=d,price=p,level=l,use=use,walk=walk,layer=layer)
CATALOG={
 'cloverden':I('Kløverhiet','Clover Cottage','dog',3,2,8500,55,'dog:rest'),
 'honeyhaven':I('Bikuber i blomsterenga','Wildflower Hives','green',2,2,15500,70),
 'catloft':I('Katteloftet','Treetop Loft','cat',3,2,23500,85,'cat:play'),
 'sunseat':I('Solkroken','Sunset Seat','people',3,2,38000,100,'any:sit'),
 'westlight':I('Fyret på Vestpynten','West Point Light','people',3,3,65000,120),

 'doghouse':I('Hundehus med blått tak','Blue-roof kennel','dog',2,2,60,1,'dog:rest'),
 'doghouse2':I('Gult hundehus','Yellow doghouse','dog',2,2,60,2,'dog:rest'),
 'doghouse3':I('Blått hundehus','Blue doghouse','dog',2,2,60,3,'dog:rest'),
 'kennels':I('Hunderekke','Kennel row','dog',6,3,240,5,'dog:rest'),
 'dogbed':I('Hundeseng','Dog bed','dog',1,1,20,1,'dog:sleep',1),
 'bowls':I('Mat og vann','Food and water','dog',1,1,15,1,'any:eat'),
 'digbox':I('Gravekasse','Digging box','dog',2,2,70,4,'dog:play',1),
 'dogpool':I('Plaskebasseng','Splash pool','dog',2,2,90,6,'dog:play'),
 'cattree':I('Klatretre','Cat tree','cat',1,1,50,1,'cat:rest'),
 'cathouse':I('Kattekasser','Cat cubbies','cat',2,1,60,2,'cat:rest'),
 'catio':I('Kattegård','Catio','cat',4,3,260,5,'cat:rest'),
 'catbridge':I('Kattebro','Cat bridge','cat',3,1,90,7,'cat:play'),
 'cushion':I('Solpute','Sun cushion','cat',1,1,20,1,'cat:sleep',1),
 'scratcher':I('Klorestolpe','Scratching post','cat',1,1,25,1,'cat:play'),
 'catnip':I('Kattemyntebed','Catnip bed','cat',2,1,40,3,'cat:play'),
 'balls':I('Ballkasse','Ball box','play',1,1,25,1,'dog:play'),
 'hurdle':I('Hinder','Hurdle','play',2,1,35,4,'dog:play'),
 'weave':I('Slalåm','Weave poles','play',3,1,45,8,'dog:play'),
 'seesaw':I('Vippe','Seesaw','play',3,1,60,10,'dog:play'),
 'aframe':I('Mønebro','A-frame','play',3,2,80,12,'dog:play'),
 'tube':I('Leketunnel','Play tunnel','play',3,1,55,6,'any:play'),
 'tires':I('Dekkløype','Tire steps','play',3,1,50,14,'dog:play'),
 'bench':I('Benk','Bench','people',2,1,30,1,'any:sit'),
 'picnic':I('Rasteplass','Picnic table','people',2,2,60,3),
 'cafe':I('Bord med parasoll','Parasol table','people',2,2,70,5),
 'board':I('Hjem søkes-tavle','Homes wanted board','people',2,1,60,1),
 'arch':I('Adopsjonsportal','Adoption arch','people',3,1,120,6),
 'bags':I('Posestativ','Bag station','people',1,1,20,1),
 'pawsign':I('Poteskilt','Paw sign','people',1,1,30,1),
 'lamp':I('Lykt','Lantern','people',1,1,25,1),
 'blankets':I('Teppesnor','Blanket line','people',3,1,40,6),
 'pump':I('Vannpost','Water pump','people',1,1,45,3,'any:eat'),
 'oak':I('Skyggetre','Shade tree','green',2,2,45,1,'any:rest'),
 'birch':I('Bjørk','Birch','green',1,1,30,1),
 'pine1':I('Furu','Pine','green',1,1,25,1),
 'apple':I('Epletre','Apple tree','green',2,2,50,3),
 'bush':I('Busk','Bush','green',1,1,12,1),
 'berry':I('Bærbusk','Berry bush','green',1,1,15,2),
 'flowerbed':I('Blomsterbed','Flower bed','green',2,1,20,1),
 'lupin':I('Lupiner','Lupins','green',1,1,12,1,'',1),
 'hedge':I('Hekk','Hedge','green',2,1,18,2),
 'pond':I('Dam','Pond','green',4,4,180,8,'any:sit'),
 'fountain':I('Fontene','Fountain','green',2,2,150,15,'any:sit'),
 'rock2':I('Mosestein','Mossy rock','green',2,2,25,1,'cat:sit'),
 'mesh':I('Luftegårdsgjerde','Dog yard fence','path',2,1,12,1),
 'meshgate':I('Port','Run gate','path',2,1,20,1,'',1),
 'fence':I('Hvitt stakitt','White fence','path',2,1,10,1),
 'rail':I('Tregjerde','Wooden fence','path',2,1,10,1),
 'stonewall':I('Steingjerde','Stone wall','path',2,1,16,4),
 'gravel':I('Grussti','Gravel path','path',2,2,6,1,'',1,0),
 'slabs':I('Hellesti','Stone path','path',2,2,9,2,'',1,0),
 'doghouse4':I('Grønt hundehus','Green doghouse','dog',2,2,70,7,'dog:rest'),
 'doghouse5':I('Rosa hundehus','Pink doghouse','dog',2,2,80,11,'dog:rest'),
 'snuffle':I('Snusematte','Snuffle mat','dog',1,1,30,3,'dog:play',1),
 'sticks':I('Pinnehaug','Stick pile','dog',1,1,15,2,'dog:play'),
 'hydrant':I('Rød brannpost','Red hydrant','dog',1,1,45,8,'dog:play'),
 'dogsofa':I('Hundesofa','Dog sofa','dog',2,1,110,13,'dog:rest'),
 'treatbar':I('Godbitautomat','Treat machine','dog',1,1,120,16,'dog:eat'),
 'dogshower':I('Hundedusj','Dog shower','dog',2,2,160,18,'dog:play'),
 'hammock':I('Hengekøye','Dog hammock','dog',3,1,150,22,'dog:rest'),
 'dogbunk':I('Køyeseng for hunder','Dog bunk bed','dog',3,1,190,27,'dog:rest'),
 'puppypen':I('Valpegård','Puppy pen','dog',3,3,320,33,'dog:rest'),
 'yarn':I('Garnnøster','Yarn balls','cat',1,1,25,2,'cat:play'),
 'mushtree':I('Soppkrakk','Mushroom perch','cat',1,1,70,6,'cat:rest'),
 'cattunnel':I('Kattetunnel','Cat tunnel','cat',3,1,85,9,'cat:play'),
 'boxfort':I('Pappslott','Box fort','cat',2,1,75,11,'cat:rest'),
 'cathammock':I('Kattekøye','Cat hammock','cat',1,1,80,14,'cat:rest'),
 'perch':I('Vindusplass','Window perch','cat',2,1,130,17,'cat:rest'),
 'fishfount':I('Fiskefontene','Fish fountain','cat',1,1,140,21,'cat:eat'),
 'cattree2':I('Stort klatretre','Tall cat tree','cat',2,1,180,24,'cat:rest'),
 'catwheel':I('Kattehjul','Cat wheel','cat',2,1,210,29,'cat:play'),
 'catgarden':I('Kattehage','Cat garden','cat',3,2,280,36,'cat:rest'),
 'tugrope':I('Drakamptau','Tug ropes','play',2,1,40,5,'dog:play'),
 'beam':I('Balansebom','Balance beam','play',3,1,55,9,'dog:play'),
 'ringjump':I('Hoppering','Jump ring','play',2,1,65,11,'dog:play'),
 'sprinkler':I('Froskespreder','Frog sprinkler','play',2,2,120,15,'dog:play'),
 'launcher':I('Ballkaster','Ball launcher','play',1,1,130,19,'dog:play'),
 'trampoline':I('Trampoline','Trampoline','play',2,2,170,23,'dog:play'),
 'ballpit':I('Ballbasseng','Ball pit','play',2,2,190,26,'any:play'),
 'slide':I('Sklie med tårn','Tower slide','play',3,1,230,31,'dog:play'),
 'podium':I('Seierspall','Winners podium','play',3,1,240,37,'any:sit'),
 'agilitystart':I('Startbue','Start gate','play',3,1,200,43),
 'mailbox':I('Rød postkasse','Red mailbox','people',1,1,40,4),
 'bookbox':I('Byttebibliotek','Little library','people',1,1,85,7),
 'firepit':I('Bålplass','Fire pit','people',2,2,110,10,'any:sit'),
 'flag':I('Poteflagg','Paw flag','people',1,1,75,12),
 'bikes':I('Sykkelstativ','Bike rack','people',2,1,95,13),
 'lemonade':I('Saftbod','Lemonade stand','people',2,1,140,16),
 'swing':I('Hagehuske','Garden swing','people',2,1,160,19,'any:sit'),
 'photowall':I('Fotovegg','Photo wall','people',2,1,150,21),
 'telescope':I('Stjernekikkert','Telescope','people',1,1,170,24),
 'clock':I('Parkklokke','Park clock','people',1,1,160,26),
 'fairylights':I('Lyslenker','Fairy lights','people',3,1,145,28),
 'icecart':I('Isvogn','Ice cream cart','people',2,1,220,30),
 'wishwell':I('Ønskebrønn','Wishing well','people',2,2,260,32),
 'dogstatue':I('Hundestatue','Dog statue','people',1,1,280,34),
 'catstatue':I('Kattestatue','Cat statue','people',1,1,280,35),
 'gazebo':I('Lysthus','Gazebo','people',4,4,520,38,'any:sit'),
 'stage':I('Friluftsscene','Open-air stage','people',4,3,640,44),
 'tulips':I('Tulipanbed','Tulip bed','green',2,1,28,4),
 'lavbed':I('Lavendelbed','Lavender bed','green',2,1,32,6),
 'cherry':I('Kirsebærtre','Cherry tree','green',2,2,80,8,'any:rest'),
 'sunbed':I('Solsikkebed','Sunflower bed','green',2,1,38,9),
 'mushring':I('Soppring','Mushroom ring','green',2,2,45,10,'',1),
 'maple':I('Lønnetre','Maple tree','green',2,2,90,12,'any:rest'),
 'pumpkins':I('Gresskar','Pumpkin patch','green',2,1,55,14),
 'bamboo':I('Bambus','Bamboo','green',1,1,60,15),
 'cactus':I('Kaktus i krukke','Potted cactus','green',1,1,50,17),
 'beehives':I('Halmkuber','Straw beehives','green',2,1,120,18),
 'willow':I('Hengepil','Weeping willow','green',2,2,150,20,'any:rest'),
 'herbspiral':I('Urtespiral','Herb spiral','green',2,2,140,23),
 'topiarydog':I('Hundebusk','Dog topiary','green',1,1,170,25),
 'topiarycat':I('Kattebusk','Cat topiary','green',1,1,260,42),
 'palm':I('Palme','Palm tree','green',2,2,180,28,'any:rest'),
 'rosearch':I('Rosebue','Rose arch','green',2,1,190,30),
 'koipond':I('Karpedam','Koi pond','green',3,3,360,39,'cat:sit'),
 'greenhouse':I('Drivhus','Greenhouse','green',3,2,480,40),
 'hotspring':I('Varm kilde','Hot spring','people',3,3,700,47,'any:rest'),
 'pawgarden':I('Potehagen','Paw garden','green',3,3,750,48),
 'lookout':I('Utsiktstårn','Lookout tower','people',2,2,800,49),
 'hallfame':I('Æresport','Hall of fame','people',4,1,1000,50),
 'ropefence':I('Taugjerde','Rope fence','path',2,1,14,3),
 'logfence':I('Laftegjerde','Log fence','path',2,1,18,5),
 'brick':I('Teglsti','Brick path','path',2,2,14,6,'',1,0),
 'steplight':I('Stilampe','Path light','path',1,1,30,8),
 'deck':I('Plankesti','Boardwalk','path',2,2,16,12,'',1,0),
 'flowerfence':I('Blomstergjerde','Flower fence','path',2,1,26,14),
 'bamboofence':I('Bambusgjerde','Bamboo fence','path',2,1,24,18),
 'ironfence':I('Smijernsgjerde','Iron fence','path',2,1,34,22),
 'petals':I('Kronbladsti','Petal path','path',2,2,24,45,'',1,0),
 'hedgearch':I('Hekkbue','Hedge arch','path',2,1,140,33,'',1),
}
# Rare pieces. Paid with diamonds earned in play, never with real money, and never better for care than ordinary ones.
for _k,_nb,_en,_w,_d,_g,_l,_u in (
 ('starlamp','Stjernelampe','Star lamp',1,1,8,3,''),('moonbed','Månelenke','Moon bed',1,1,12,5,'cat:rest'),('butterfly','Sommerfugleng','Butterfly meadow',2,2,14,7,''),
 ('northlantern','Nordlyslykt','Northern lantern',1,1,14,9,''),('rainbow','Regnbueport','Rainbow gate',3,1,18,12,''),('minilight','Lite fyr','Little lighthouse',2,2,20,14,''),
 ('waterfall','Fossefall','Waterfall',3,2,22,16,'any:sit'),('goldcat','Gullkatt','Golden cat',1,1,25,18,''),('golddog','Gullhund','Golden dog',1,1,25,18,''),
 ('windmill','Vindmølle','Windmill',2,2,26,20,''),('musicbox','Spilledåse','Music box',2,1,26,22,''),('snowglobe','Snøkule','Snow globe',2,2,28,24,''),
 ('dogcastle','Hundeslott','Dog castle',3,2,30,25,'dog:rest'),('catcastle','Katteslott','Cat castle',3,2,30,25,'cat:rest'),('aquarium','Akvarium','Aquarium',3,1,30,28,'cat:sit'),
 ('crystalfount','Krystallfontene','Crystal fountain',2,2,34,30,'any:sit'),('rocket','Lekerakett','Play rocket',2,2,35,32,'any:play'),('balloon','Luftballong','Hot-air balloon',2,2,38,35,''),
 ('treehouse','Trehytte','Treehouse',3,2,40,38,'any:rest'),('pirate','Sjørøverskute','Pirate ship',3,2,42,41,'any:play'),('carousel','Karusell','Carousel',4,4,50,46,'any:sit')):
 CATALOG[_k]=dict(I(_nb,_en,'rare',_w,_d,0,_l,_u),gems=_g)
for _k,_nb,_en,_l,_p in [
 ('bubblegum','Bobletyggetre','Bubblegum tree',3,60),('peachtree','Ferskentre','Peach tree',5,75),('snowcherry','Snøkirsebær','Snow cherry',7,85),('lilactree','Syrintre','Lilac tree',9,95),('lemontree','Sitrontre','Lemon tree',11,110),
 ('sunsetmaple','Solnedgangslønn','Sunset maple',14,130),('mintmaple','Myntelønn','Mint maple',16,150),('rubymaple','Rubinlønn','Ruby maple',19,170),('pinkwillow','Rosa hengepil','Pink willow',24,220),('bluejacaranda','Blå jakaranda','Blue jacaranda',29,280),
 ('wisteria','Blåregntre','Wisteria tree',34,340),('goldenrain','Gullregn','Golden rain tree',44,460)]:CATALOG[_k]=I(_nb,_en,'green',2,2,_p,_l,'any:rest')
for _k,_nb,_en,_l,_p in [
 ('daisies','Prestekrager','Daisies',2,24),('bubbletulips','Bobletulipaner','Bubblegum tulips',3,30),('poppies','Valmuer','Poppies',5,34),('sunsettulips','Solnedgangstulipaner','Sunset tulips',7,38),('bluebells','Blåklokker','Bluebells',8,42),
 ('peonies','Peoner','Peonies',10,48),('cosmos','Pyntekorg','Cosmos',13,56),('redroses','Røde roser','Red roses',15,64),('icetulips','Istulipaner','Ice tulips',18,74),('foxgloves','Revebjeller','Foxgloves',21,84),
 ('whiteroses','Hvite roser','White roses',25,98),('bluehydrangea','Blå hortensia','Blue hydrangea',31,125),('pinkhydrangea','Rosa hortensia','Pink hydrangea',37,150),('goldroses','Gullroser','Golden roses',55,260)]:CATALOG[_k]=I(_nb,_en,'green',2,1,_p,_l)
for _k,_nb,_en,_g,_l,_w in [('rainbowtree','Regnbuetre','Rainbow tree',28,16,2),('moontree','Månetre','Moonlight tree',34,26,2),('moonflowers','Måneblomster','Moonflowers',14,12,2),('rainbowbed','Regnbuebed','Rainbow bed',16,18,2)]:CATALOG[_k]=dict(I(_nb,_en,'rare',_w,2 if 'tree' in _k else 1,0,_l,'any:rest' if 'tree' in _k else ''),gems=_g)
# Only sold while the feast lasts. Whoever has one keeps it.
import feast as F
for _f,_list in F.DECOR.items():
 for _k,_nb,_en,_w,_d,_p,_g,_l,_u,_walk in _list:
  CATALOG[_k]=dict(I(_nb,_en,'feast',_w,_d,_p,_l,_u,_walk),feast=_f)
  if _g:CATALOG[_k]['gems']=_g
# Every nation's flag, all on the same pole. "flag" is its place in client/art/flags.webp.
for _i,_x in enumerate(json.loads(Path('content/flags.json').read_text())):
 CATALOG[_x['key']]=dict(I(_x['nb'],_x['en'],'flag',1,1,40,1),flag=_i)
# Islands: the same ground and rules in another nature. Coins, or diamonds for the two rare ones. id: nb, en, level, price, gems
ISLANDS={
 'fjord':['Fjordøya','Fjord island',1,0,0],'cherry':['Kirsebærøya','Cherry island',5,900,0],'autumn':['Høstøya','Autumn island',8,1500,0],
 'winter':['Snøøya','Snow island',12,2500,0],'palm':['Palmeøya','Palm island',17,4000,0],'lavender':['Lavendeløya','Lavender island',22,6000,0],
 'canyon':['Kaktusøya','Cactus island',28,8000,0],'aurora':['Nordlysøya','Northern lights island',10,0,45],'crystal':['Krystalløya','Crystal island',20,0,70]}
# These three are real seasons on the home island now. Whoever owns one keeps it; nobody buys it any more.
SEASONS=['cherry','autumn','winter']
# What each area opens with. All of it belongs to the player and can be moved or stored.
row=lambda k,x,z,n,step=2,r=0:[(k,x+i*step,z,r) for i in range(n)]
col=lambda k,x,z,n,step=2,r=1:[(k,x,z+i*step,r) for i in range(n)]
SETS=[
 # Yard: a small dog run by the pier, a cat corner by the west house, a board for homes wanted
 row('mesh',2,3,1)+[('meshgate',5,3,0)]+row('mesh',7,3,2)+row('mesh',3,6,4)+[('mesh',9,5,1),('mesh',1,5,1)]+
 [('doghouse',7,5,0),('balls',5,5,0),('bowls',4,5,0),('dogbed',3,5,0),('bench',9,0,0),]+
 [('cattree',-11,4,0),('cathouse',-10,6,0),('cushion',-9,4,0),('scratcher',-10,4,0),('bush',-4,6,0)]+
 [('board',3,-1,0),('bags',2,0,0),('pawsign',-3,0,0),('flowerbed',-3,-3,1),('flowerbed',3,-4,0),('lamp',-9,0,0),('birch',9,-4,0),('birch',-10,-3,0)]+
 [('birch',-7,-11,0),('berry',-2,-10,0),('birch',6,-11,0),('berry',1,-17,0),('catio',9,-17,0),('bush',-7,-17,0),('bench',-6,-15,0),('lamp',6,-15,0),('cushion',6,-17,0)],
 # East: runs beside the quiet ward, places to rest, drying blankets
 [('kennels',18,-17,0),('dogbed',16,-15,0),('bowls',20,-15,0),('fountain',24,-5,0),('bench',21,-5,0),('blankets',31,-15,0),('oak',33,-16,0),('birch',21,-14,0)]+
 [('flowerbed',17,-5,0),('flowerbed',19,-5,0),('cushion',29,-6,0),('cushion',31,-6,0),('cattree',30,-6,0),('scratcher',32,-6,0),('birch',33,-3,0),('birch',21,-1,0),('lamp',25,0,0),('lamp',22,-10,0),('pawsign',15,-10,0)]+
 row('hedge',17,6,2)+[('bench',26,4,1),('bush',32,4,0),('lupin',32,0,0)],
 # South: an agility field inside its own fence, a splash pool and a digging box
 row('rail',-20,-20,3)+[('aframe',-19,-18,0),('seesaw',-18,-16,0),('hurdle',-16,-17,1),('hurdle',-21,-17,1)]+
 [('weave',-18,-6,0),('hurdle',-22,-6,0),('tires',-31,-6,0),('dogpool',-33,-5,0),('digbox',-21,-14,0),('balls',-22,-5,0),('tube',-25,-6,0),('bench',-16,-5,0)]+
 [('birch',-22,-2,0),('birch',-33,-2,0),('birch',-21,-12,0),('pump',-16,-10,0),('pawsign',-26,0,0),('lamp',-29,0,0),('lamp',-16,-15,0),('bench',-31,-15,0),('berry',-33,-12,0)],
 # Fjord hill: water, shade and beds far from the busy yard
 [('pond',26,-27,0),('bench',23,-27,1),('oak',29,-26,0),('oak',30,-29,0),('doghouse3',22,-34,0),('doghouse2',25,-34,0),('doghouse',28,-34,0),('dogbed',23,-32,0),('dogbed',26,-32,0),('bowls',29,-32,0)]+
 row('hedge',21,-37,5)+[('cathouse',14,-34,0),('cushion',13,-32,0),('cushion',15,-32,0),('cattree',16,-34,0),('catnip',18,-34,0),('rock2',18,-31,0),('birch',12,-26,0),('oak',-12,-26,0),('birch',-21,-25,0),('birch',-22,-34,0),('oak',-12,-35,0),('berry',3,-26,0),('berry',3,-35,0),('bench',4,-29,0),('bench',-4,-29,0),('lamp',2,-24,0),('lamp',2,-33,0),('lupin',-30,-29,0),('rock2',-31,-26,0),('pine1',31,-35,0),('pine1',12,-30,0)],
 # North: where families, visitors and animals meet
 [('arch',3,-48,0),('board',4,-43,0),('board',-3,-43,0),('cafe',24,-44,0),('cafe',27,-46,0),('picnic',24,-47,0),('picnic',29,-43,0),('balls',21,-48,0),('doghouse',14,-55,0),('doghouse2',17,-55,0),('dogpool',12,-47,0),('catbridge',-13,-48,0),('cattree',-12,-46,0),('cushion',-13,-45,0)]+
 [('apple',29,-49,0),('apple',26,-49,0),('apple',-29,-48,0),('oak',-22,-46,0),('oak',12,-44,0),('birch',4,-46,0),('birch',-4,-46,0),('birch',-14,-55,0),('flowerbed',4,-53,0),('flowerbed',-3,-53,0),('lamp',2,-49,0),('lamp',-3,-49,0),('bench',4,-57,0),('bench',-4,-57,0),('blankets',-22,-55,0),('berry',27,-55,0),('lupin',11,-55,0),('fountain',21,-46,0)],
]
def smooth():
 out=[];n=len(COAST)
 for i in range(n):
  a,b,c,d=[COAST[(i+k)%n] for k in(-1,0,1,2)]
  for j in range(5):
   t=j/5
   if i<2:out.append([b[q]+(c[q]-b[q])*t for q in(0,1)])
   else:out.append([.5*(2*b[q]+(-a[q]+c[q])*t+(2*a[q]-5*b[q]+4*c[q]-d[q])*t*t+(-a[q]+3*b[q]-3*c[q]+d[q])*t**3) for q in(0,1)])
 return out
LINE=smooth()
def inside(x,z):
 hit=False
 for (ax,az),(bx,bz) in zip(LINE,LINE[1:]+LINE[:1]):
  if (az>z)!=(bz>z) and x<ax+(z-az)/(bz-az)*(bx-ax):hit=not hit
 return hit
X0,Z0,W,D=-37,-63,74,73
def cell(x,z):
 for r in ROADS:
  if r[0]<=x<r[0]+r[2] and r[1]<=z<r[1]+r[3]:return '.'
 for r in BLOCK:
  if r[0]<=x<r[0]+r[2] and r[1]<=z<r[1]+r[3]:return '#'
 if not all(inside(x+.5+a,z+.5+b) for a in(-.49,.49) for b in(-.49,.49)):return ' '
 for i,zone in [(0,[GARDEN])]+[(i,[z[6]]) for i,z in enumerate(ZONES)]:
  b=zone[0]
  if b[0]<=x<b[0]+b[2] and b[1]<=z<b[1]+b[3]:return 'abcdefghij'[i]
 return ' '
MAP=[''.join(cell(X0+i,Z0+j) for i in range(W)) for j in range(D)]
at=lambda x,z:MAP[z-Z0][x-X0] if 0<=z-Z0<D and 0<=x-X0<W else ' '
def cells(x,z,w,d,r):
 if r%2:w,d=d,w
 return [(x-w//2+i,z-d//2+j) for i in range(w) for j in range(d)]
area=lambda i:AREA_OF.get(i,max(j for j,q in enumerate(ZONES) if q[0]<=i))
# Beds, workshops and the fixed stations. The server uses these first and looks for the nearest free cell otherwise.
STAND={'orders':[-3,4],'barn':[-15,5],'pot':[-18,4],'net':[11,7],'oven':[-18,6],'drift':[-12,7]}
BEDS=[[-22,4],[-20,4],[-22,6],[-20,6]]
def verify():
 used={}
 def lay(name,x,z,w,d,r,zone,layer=1):
  for c in cells(x,z,w,d,r):
   assert at(*c) in 'abcdefghij' and 'abcdefghij'.index(at(*c))<=zone,(name,x,z,'cell',c,repr(at(*c)))
   assert (c,layer) not in used,(name,x,z,'hits',used[(c,layer)])
   used[(c,layer)]=name
 for i,p in enumerate(HOMES):lay('home%d'%i,*p[:2],4,4,p[2],0)
 for i,p in PLOTS.items():
  if i not in DOCKS:lay('plot%d'%i,*p[:2],6 if i in WIDE else 4,4,p[2],area(i))
 lay('orders',-3,4,3,2,0,0);lay('barn',-15,5,3,3,0,0);lay('pot',-18,4,2,2,0,0);lay('net',11,7,2,2,0,0);lay('oven',-18,6,2,2,0,0);lay('drift',-12,7,2,2,0,0)
 for x,z in BEDS:lay('f',x,z,2,2,0,0)
 for i,items in enumerate(SETS):
  for k,x,z,r in items:c=CATALOG[k];lay(k,x,z,c['w'],c['d'],r,i,c['layer'])
 solid={c for (c,l),n in used.items() if l and not CATALOG.get(n,{}).get('walk')}
 seen=set();todo=[(0,7)]
 while todo:
  c=todo.pop()
  if c in seen or c in solid or at(*c) in ' #':continue
  seen.add(c);todo+=[(c[0]+a,c[1]+b) for a,b in((1,0),(-1,0),(0,1),(0,-1))]
 for i,p in [('h%d'%i,p) for i,p in enumerate(HOMES)]+[(i,p) for i,p in PLOTS.items() if i not in DOCKS]:
  assert (p[0],p[1]+2) in seen,('door',i,p)
 # Wild ground: stumps, rocks, brambles and old logs to clear, never on anything the plan needs.
 import random
 rnd=random.Random(41);taken={c for (c,l) in used};doors={(p[0]+a,p[1]+b) for p in HOMES+[q for i,q in PLOTS.items() if i not in DOCKS] for a in(-1,0,1) for b in(2,3)}
 out=[]
 for zone,many in enumerate((9,13,13,15,16)):
  room=[(x,z) for z in range(Z0,Z0+D) for x in range(X0,X0+W) if at(x,z)=='abcdefghij'[zone] and (x,z) not in taken and (x,z) not in doors and all(at(x+a,z+b)!='.' for a in(-1,0,1) for b in(-1,0,1))]
  room=[c for c in room if not(-26<=c[0]<=-10 and 2<=c[1]<=9)] # the garden stays ready for new beds
  rnd.shuffle(room);got=[]
  for x,z in room:
   if len(got)<many and all(abs(x-a)+abs(z-b)>3 for _,a,b,_ in got):got.append([(len(got)*5+zone)%6,x,z,zone])
  assert len(got)>=many-3,(zone,len(got));out+=got
 return out
# Generate the original five zones first. Saved clearing IDs depend on the shuffle.
WILD=verify()
original=MAP
COAST[15:25]=[[-11,-62.5],[-24,-60],[-35,-53],[-36,-47],[-45,-53],[-52,-49],[-54,-41],[-53,-30],[-55,-19],[-54,-9],[-50,-3],[-43,-2],[-37,0],[-37,5],[-33.8,6.7],[-27,9.5]]
LINE=smooth()
X0,W=-57,94
for i,(level,nb,en,role,title) in enumerate([
 (55,'Kløverenga','Clover Field','Valpetreff','Puppy playdates'),
 (70,'Humlebakken','Bumblebee Hill','Blomsterhage','Flower garden'),
 (85,'Kattekrattet','Catkin Grove','Klatrepark','Climbing park'),
 (100,'Solgløtt','Sunny Hollow','Hvileplass','Quiet corner'),
 (120,'Vestpynten','West Point','Utsikt over fjorden','Fjord lookout')]):
 z=-3-i*10
 ZONES.append([level,nb,en,role,title,[-39,z-5],[-57,z-10,20,10]])
 BLOCK.append([-41,z-5,4,1])
 SETS.append([])
# Keep the old road network and connect the new meadows on the west side.
MAP=[''.join(cell(X0+i,Z0+j) for i in range(W)) for j in range(D)]
for old,new in zip(original,MAP):
 assert all(a==' ' or a==b for a,b in zip(old,new[20:])),(old,new)
# Beautiful things cost a share of a day's income at the level where they come, so they stay worth saving for.
def dear(p,l):
 q=p*min(5.5,1+max(0,l-5)*.12);k=5 if q<200 else 10 if q<1000 else 50
 return int(round(q/k)*k)
for _i in CATALOG.values():
 if _i.get('price') and not _i.get('gems') and _i['group']!='flag' and _i['price']<2000 and _i['level']>5:_i['price']=dear(_i['price'],_i['level'])
# The big collection: prices are set there, from the same curve.
import more as MORE
for _k,_l,_nb,_en,_pl,_g,_w,_d,_s,_u,*_x in MORE.DECOR:
 assert _k not in CATALOG,_k
 CATALOG[_k]=dict(I(_nb,_en,_g,_w,_d,MORE.cost(_l,_s),_l,_u,*_x),since=MORE.SINCE)
for _k,_l,_gem,_nb,_en,_pl,_w,_d,_u in MORE.RARE:
 assert _k not in CATALOG,_k
 CATALOG[_k]=dict(I(_nb,_en,'rare',_w,_d,0,_l,_u),gems=_gem,since=MORE.SINCE)
# Late levels without a new recipe, station, toy or outfit get pieces for a complete yard.
GIFTS={59:'dogbed',60:'cushion',64:'snuffle',83:'catbridge',84:'cattree2',91:'dogpool',93:'ballpit',
 101:'agilitystart',102:'hurdle',103:'weave',105:'tube',106:'seesaw',107:'aframe',108:'tires',109:'podium',
 111:'rosearch',112:'whiteroses',114:'pinkhydrangea',115:'willow',116:'wishwell',117:'fairylights',118:'gazebo',119:'goldroses'}
assert all(CATALOG[k]['level']<=n and not CATALOG[k].get('gems') for n,k in GIFTS.items())
if __name__=="__main__":
 data=dict(gifts={str(k):v for k,v in GIFTS.items()},coast=COAST,zones=ZONES,roads=ROADS,plots={str(k):v for k,v in PLOTS.items()},docks=DOCKS,wide=WIDE,homes=HOMES,garden=GARDEN,areaof={str(i):area(i) for i in PLOTS},stand=STAND,beds=BEDS,islands=ISLANDS,seasons=SEASONS,wild=WILD,origin=[X0,Z0],map=MAP,catalog=CATALOG,sets=[[list(t) for t in s] for s in SETS])
 lines='{\n'+',\n'.join(json.dumps(k)+': '+json.dumps(v,ensure_ascii=False) for k,v in data.items())+'\n}'
 Path('content/ground.json').write_text(lines+'\n')
 Path('server/ground_data.ts').write_text('const groundData: any = '+json.dumps({k:v for k,v in data.items() if k not in('coast','roads')},ensure_ascii=False)+'\n')
 Path('client/domain/ground_data.gd').write_text('extends RefCounted\n'+''.join('const %s = %s\n'%(k.upper(),json.dumps(v,ensure_ascii=False)) for k,v in data.items()))
 print(len(CATALOG),'items,',sum(map(len,SETS)),'placed at start of areas, free cells',sum(r.count(c) for r in MAP for c in 'abcdefghij'))
