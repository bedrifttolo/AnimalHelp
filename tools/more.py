"""The big collection from session 14: things for a home for animals, spread so every level from 10 to 120 brings
something new. One list for decorations, toys and clothes; ground.py, life.py and robe.py read it, and the Polish
names are here too. The shapes are in tools/blender/more.py."""
import json,sys
from math import exp,log
from pathlib import Path
# An app sends the number of the newest round it has drawings of (KNOWS in client/services/session.gd), and the server
# leaves out later things when it is shown somebody else's shelter. A new collection gets the next number.
SINCE=14
# What a big, fine piece costs at a level. Small things cost a share of it.
CURVE=[(10,150),(20,520),(30,1050),(40,2500),(50,5300),(55,8500),(70,15500),(85,23500),(100,38000),(120,65000)]
def cost(l,share):
 for (a,p),(b,q) in zip(CURVE,CURVE[1:]):
  if l<=b:break
 v=share*exp(log(p)+(log(q)-log(p))*(l-a)/(b-a));k=5 if v<200 else 10 if v<1000 else 50 if v<10000 else 500
 return int(round(v/k)*k)
# key, level, nb, en, pl, group, w, d, share of the price, use, walk, layer
DECOR=[
('rampkennel',13,'Hundehus med takterrasse','Rooftop kennel','Buda z tarasem','dog',3,2,1,'dog:rest'),
('logden',17,'Tømmerhiet','Log den','Domek z bali','dog',2,2,.9,'dog:rest'),
('bonebed',19,'Kjøttbeinseng','Bone bed','Łóżko w kształcie kości','dog',2,1,.5,'dog:sleep'),
('railkennel',28,'Togvognhuset','Railway kennel','Buda w wagonie','dog',3,2,1.1,'dog:rest'),
('dogjetty',34,'Badebrygge for hunder','Splash jetty','Psi pomost kąpielowy','dog',3,2,.9,'dog:play'),
('igloo',41,'Iglohiet','Igloo den','Budka igloo','dog',2,2,.8,'dog:rest'),
('dogvilla',62,'Hundevillaen','Veranda villa','Psia willa z werandą','dog',4,3,1.1,'dog:rest'),
('dogspa',74,'Hundespa','Dog hot tub','Psie spa','dog',2,2,.7,'dog:rest'),
('shepherdwagon',90,'Gjetervogna','Shepherd\'s wagon','Wóz pasterza','dog',3,2,.9,'dog:rest'),
('hillden',108,'Jordhiet','Hillside den','Domek w pagórku','dog',3,3,1,'dog:rest'),
('laundrynest',12,'Vaskekurven','Laundry basket nest','Gniazdko w koszu na pranie','cat',1,1,.45,'cat:sleep'),
('teapothouse',16,'Tekannehuset','Teapot house','Domek z czajnika','cat',2,2,.9,'cat:rest'),
('eggchair',20,'Hengekurv','Hanging basket chair','Wiszący kosz','cat',1,1,.6,'cat:sleep'),
('catshelf',26,'Bokhylle for katter','Bookshelf perch','Koci regał z książkami','cat',2,1,.7,'cat:rest'),
('fishboat',32,'Den lille fiskebåten','Little fishing boat','Mała łódka rybacka','cat',2,2,.8,'cat:rest'),
('climbwall',44,'Klatreveggen','Climbing wall','Kocia ścianka wspinaczkowa','cat',3,1,.6,'cat:play'),
('catcafe',52,'Værhårkafeen','Whisker café','Kawiarnia „Wąsik”','cat',3,2,.9,'cat:rest'),
('moonswing',66,'Månehusken','Moon swing','Huśtawka księżycowa','cat',2,1,.6,'cat:rest'),
('cattower',80,'Kattetårnet','Sky-high cat tower','Wysoka kocia wieża','cat',2,2,.9,'cat:rest'),
('catpagoda',112,'Kattepagoden','Cat pagoda','Kocia pagoda','cat',3,3,1.05,'cat:rest'),
('hopscotch',11,'Potehopp','Paw hopscotch','Gra w klasy z łapkami','play',3,1,.35,'any:play',1,0),
('bonehunt',18,'Skattesand','Treasure sandpit','Piaskownica ze skarbami','play',2,2,.6,'dog:play'),
('logbridge',21,'Stokkebrua','Log bridge','Mostek z bali','play',3,1,.5,'dog:play'),
('frisbeegoal',25,'Frisbeekurv','Frisbee basket','Kosz do frisbee','play',1,1,.45,'dog:play'),
('watersteps',36,'Vanntrappa','Water steps','Wodne schodki','play',3,2,.7,'any:play'),
('bouncycastle',47,'Hoppeslottet','Bouncy castle','Dmuchany zamek','play',3,3,1,'any:play'),
('hedgemaze',57,'Labyrinten','Hedge maze','Labirynt z żywopłotu','play',4,4,1.05,'any:play'),
('splashtower',65,'Plasketårnet','Splash tower','Wieża z wiadrem wody','play',2,2,.7,'any:play'),
('racetrack',76,'Poteløpet','Paw racetrack','Tor wyścigowy dla łapek','play',4,3,.8,'any:play'),
('zipline',88,'Taubanen','Ball cableway','Kolejka linowa z piłkami','play',4,1,.7,'any:play'),
('adventurefort',104,'Eventyrborgen','Adventure fort','Twierdza przygód','play',4,3,1.05,'any:play'),
('album',15,'Adopsjonsalbumet','Adoption scrapbook','Album adopcji','people',1,1,.5,''),
('coffeecart',22,'Kaffevogna','Coffee cart','Wózek z kawą','people',2,1,.8,''),
('rockers',24,'Gyngestolene','Rocking chairs','Fotele bujane','people',2,1,.6,'any:sit'),
('photobooth',27,'Fotoboksen','Photo booth','Budka fotograficzna','people',2,1,.8,''),
('pawwall',33,'Veggen med poteavtrykk','Paw print wall','Ściana z odciskami łapek','people',3,1,.7,''),
('readingnook',39,'Historiekroken','Story corner','Kącik opowieści','people',3,2,.9,'any:sit'),
('foodtruck',46,'Matvogna','Food truck','Food truck','people',3,2,.95,''),
('pawfountain',60,'Potefontenen','Grand paw fountain','Wielka fontanna z łapką','people',3,3,1.05,'any:sit'),
('cinema',64,'Utekinoen','Outdoor cinema','Kino pod chmurką','people',4,3,.95,'any:sit'),
('clocktower',72,'Klokketårnet','Clock tower','Wieża zegarowa','people',2,2,.9,''),
('oldtram',82,'Den gamle trikken','The old tram','Stary tramwaj','people',4,2,1,'any:rest'),
('observatory',94,'Observatoriet','Observatory','Obserwatorium','people',3,3,1,''),
('familystatue',99,'Statuen «Endelig hjemme»','Forever Home statue','Pomnik „Nareszcie w domu”','people',2,2,.7,''),
('swanbench',105,'Svanebenken','Swan bench','Ławka łabędzia','people',2,1,.5,'any:sit'),
('carpkites',107,'Vindfiskene','Carp streamers','Latające karpie','people',2,1,.45,''),
('ferriswheel',115,'Pariserhjulet','Ferris wheel','Diabelski młyn','people',4,2,1.1,'any:sit'),
('goldenpaw',118,'Den store gullpoten','The great golden paw','Wielka złota łapa','people',2,2,.9,''),
('dreamgate',119,'Drømmeporten','Dream gate','Brama marzeń','people',4,1,.95,''),
('flowerbarrow',10,'Trillebår med blomster','Flower wheelbarrow','Taczka z kwiatami','green',2,1,.6,''),
('bootplant',11,'Støvler med blomster','Rain-boot planters','Kalosze z kwiatami','green',1,1,.35,''),
('flowerball',13,'Blomsterkuler','Flower ball stand','Kwiatowe kule','green',1,1,.4,''),
('birdhouse',14,'Fuglehuset','Birdhouse','Domek dla ptaków','green',1,1,.4,''),
('teacup',17,'Tekopp med roser','Teacup of roses','Filiżanka z różami','green',1,1,.45,''),
('giantsun',29,'Kjempesolsikker','Giant sunflowers','Olbrzymie słoneczniki','green',2,1,.55,''),
('bunnybush',31,'Kaninbusk','Bunny topiary','Króliczek z bukszpanu','green',1,1,.5,''),
('frogpond',35,'Froskedammen','Frog pond','Żabi staw','green',2,2,.65,'cat:sit'),
('zengarden',40,'Steinhagen','Quiet stone garden','Ogród ciszy','green',3,2,.7,'any:sit'),
('bonsai',43,'Bonsaitre','Bonsai','Bonsai','green',1,1,.45,''),
('heartgarden',49,'Hjertebedet','Heart flower bed','Kwiatowe serce','green',2,2,.6,''),
('butterflyhouse',53,'Sommerfuglhuset','Butterfly house','Motylarnia','green',3,3,.95,'any:sit'),
('flowerstairs',58,'Blomstertrappa','Flower staircase','Kwiatowe schody','green',3,2,.7,'cat:sit'),
('orangery',78,'Orangeriet','Orangery','Oranżeria','green',4,3,1.05,''),
('peacockbush',84,'Påfuglbusken','Peacock topiary','Paw z bukszpanu','green',2,1,.55,''),
('secretgarden',96,'Den hemmelige hagen','Secret garden','Tajemniczy ogród','green',4,4,1.05,'any:rest'),
('flamingos',97,'Flamingoer','Flamingos','Flamingi','green',2,1,.35,''),
('glasstree',102,'Glasstreet','Glass tree','Szklane drzewo','green',2,2,.6,'any:rest'),
('grandtree',110,'Bestemortreet','Grandmother tree','Drzewo babci','green',4,4,1.05,'any:rest'),
('moonbridge',114,'Buebrua','Moon bridge','Mostek księżycowy','green',3,2,.8,'any:sit'),
('elephantbush',116,'Elefantbusken','Elephant topiary','Słoń z bukszpanu','green',2,2,.6,''),
('pawpath',16,'Potesti','Paw print path','Ścieżka z łapkami','path',2,2,.1,'',1,0),
('mosaic',30,'Mosaikksti','Mosaic path','Ścieżka z mozaiki','path',2,2,.1,'',1,0),
('lanternfence',37,'Lyktegjerde','Lantern fence','Płotek z latarenkami','path',2,1,.07,''),
('rosefence',50,'Rosegjerde','Rose fence','Płotek z różami','path',2,1,.05,''),
('shellpath',54,'Skjellsti','Seashell path','Ścieżka z muszelek','path',2,2,.04,'',1,0),
('marble',68,'Marmorsti','Marble path','Marmurowa ścieżka','path',2,2,.04,'',1,0),
('balustrade',74,'Hvit balustrade','White balustrade','Biała balustrada','path',2,1,.04,''),
('grandgate',86,'Slottsporten','Grand gate','Brama pałacowa','path',2,1,.3,'',1),
]
# Rare: key, level, diamonds, nb, en, pl, w, d, use
RARE=[
('cloudbed',15,16,'Skysenga','Cloud bed','Łóżko z chmurki',2,1,'any:sleep'),
('rockinghorse',22,18,'Gyngehesten','Starlight rocking horse','Gwiezdny konik na biegunach',1,1,''),
('crystaltree',36,32,'Krystalltreet','Crystal tree','Kryształowe drzewo',2,2,'any:rest'),
('auroraarch',56,38,'Nordlysbuen','Aurora arch','Łuk zorzy polarnej',3,1,''),
('dragonslide',71,45,'Dragesklia','Dragon slide','Zjeżdżalnia smok',3,2,'any:play'),
('starfountain',92,52,'Stjernefontenen','Star fountain','Gwiezdna fontanna',3,3,'any:sit'),
('moonpavilion',113,60,'Månepaviljongen','Moon pavilion','Pawilon księżycowy',3,3,'any:rest'),
]
HOMES=dict(rampkennel=['dog',1],logden=['dog',1],railkennel=['dog',2],igloo=['dog',1],dogvilla=['dog',3],shepherdwagon=['dog',2],hillden=['dog',3],
 teapothouse=['cat',1],cattower=['cat',2],catpagoda=['cat',3])
# key, level, nb, en, pl, who, how, share (0 with diamonds), diamonds
TOYS=[
('boomerang',41,'Bumerang','Boomerang','Bumerang','dog','chase',.45,0),
('starmobile',44,'Stjerneuro','Star mobile','Gwiezdna karuzela','cat','bat',.45,0),
('corncob',48,'Tyggemais','Chewy corn cob','Kukurydza do gryzienia','dog','chew',.45,0),
('flutterbird',51,'Flaksefuglen','Flutter bird','Trzepoczący ptaszek','cat','hunt',.4,0),
('whalespout',56,'Sprutehvalen','Spouting whale','Wieloryb z fontanną','any','splash',.4,0),
('giantball',59,'Kjempeballen','Giant ball','Olbrzymia piłka','dog','roll',.35,0),
('fishrod',63,'Lekefiskestang','Toy fishing rod','Wędka z rybką','cat','bat',.35,0),
('tugsnake',67,'Trekkeslangen','Tug-along snake','Wąż do przeciągania','dog','tug',.35,0),
('crabtoy',75,'Dansekrabben','Dancing crab','Tańczący krab','cat','chase',.35,0),
('skateboard',79,'Rullebrettet','Skateboard','Deskorolka','dog','chase',.4,0),
('pinata',83,'Godbitpinjata','Treat piñata','Piniata ze smakołykami','any','bat',.35,0),
('rainbowrings',89,'Regnbueringene','Rainbow rings','Tęczowe kółka','any','tug',.3,0),
('kite',93,'Papirdragen','Paper kite','Latawiec','any','chase',.3,0),
('robotdog',98,'Robotvalpen','Robot puppy','Robot szczeniak','dog','chase',.35,0),
('aquaball',103,'Akvarieballen','Aquarium ball','Kula akwarium','cat','roll',.3,0),
('starlauncher',109,'Stjernekasteren','Star launcher','Wyrzutnia gwiazdek','any','chase',.3,0),
('phoenix',36,'Føniksfjæra','Phoenix feather','Pióro feniksa','cat','bat',0,40),
('compass',54,'Skattekompasset','Treasure compass','Kompas skarbów','any','hunt',0,50),
]
# key, level, nb, en, pl, slot, share, diamonds, warm, colours and pattern for body pieces
WEAR=[
('marine',31,'Stripete matrosgenser','Striped sailor sweater','Marynarski sweterek','body',.7,0,1,('f7f3ea','2f5a90','stripe')),
('lei',35,'Blomsterkjede','Flower garland','Girlanda z kwiatów','neck',.35,0,0,None),
('chefhat',36,'Kokkelue','Chef hat','Czapka kucharska','head',.35,0,0,None),
('lumber',37,'Skogsjakke','Lumberjack jacket','Kurtka drwala','body',.6,0,1,('c8452f','2a2a30','tartan')),
('necktie',38,'Stripete slips','Striped tie','Krawat w paski','neck',.3,0,0,None),
('medal',42,'Gullmedalje','Gold medal','Złoty medal','neck',.35,0,0,None),
('mushhat',45,'Sopphatt','Mushroom hat','Kapelusz grzybek','head',.3,0,0,None),
('piratecoat',47,'Kapteinfrakk','Captain\'s coat','Płaszcz kapitana','body',.45,0,1,('27406a','f0b43c','front')),
('rainbowscarf',52,'Regnbueskjerf','Rainbow scarf','Tęczowy szalik','neck',.25,0,1,None),
('ladybird',55,'Marihønedrakt','Ladybird suit','Strój biedronki','body',.35,0,1,('e23b34','2a2430','dots')),
('shellneck',58,'Skjellkjede','Seashell necklace','Naszyjnik z muszelek','neck',.2,0,0,None),
('wizardhat',61,'Trollmannshatt','Wizard hat','Kapelusz czarodzieja','head',.25,0,0,None),
('spacesuit',66,'Romdrakt','Space suit','Skafander kosmiczny','body',.35,0,1,('eef2f7','4fa8d8','band')),
('pilothat',69,'Flygerhette','Pilot cap','Pilotka','head',.25,0,1,None),
('rainbowknit',72,'Regnbuestrikk','Rainbow knit','Tęczowy sweterek','body',.3,0,1,('f27aa8','ffd84a','stripe')),
('tophat',77,'Flosshatt','Top hat','Cylinder','head',.2,0,0,None),
('locket',85,'Hjertemedaljong','Heart locket','Medalion z sercem','neck',.2,0,0,None),
('parade',87,'Gallauniform','Parade uniform','Mundur galowy','body',.3,0,1,('b8283c','ffcf55','front')),
('vikinghat',91,'Vikinghjelm','Viking helmet','Hełm wikinga','head',.2,0,1,None),
('brocade',106,'Gullbrokade','Golden brocade','Złoty brokat','body',.3,0,1,('d99a2a','fff0b8','quilt')),
('laurel',111,'Laurbærkrans','Laurel wreath','Wieniec laurowy','head',.2,0,0,None),
('auroracape',117,'Nordlyskappe','Aurora cape','Peleryna zorzy','body',.3,0,1,('2f6f8f','8ff0c0','stripe')),
]
PATTERN=dict(plain=0,stripe=1,tartan=2,dots=3,knit=4,band=5,front=5,quilt=6)
# The player's own. Hats are the animals' hats, so both can match. key, level, nb, en, pl, slot, share, diamonds, mode, look
ROBE=[
('r_plaidskirt',14,'Rutete skjørt','Plaid skirt','Spódnica w kratę','low',.7,0,'two',dict(legs='skirt',lowpat='plaid')),
('r_marine',17,'Matrosgenser','Sailor sweater','Marynarski sweter','top',.8,0,'two',dict(shirt='sweater',pattern='stripes')),
('r_pawknit',21,'Potegenser','Paw print sweater','Sweter w łapki','top',.7,0,'two',dict(shirt='sweater',pattern='paws')),
('r_pawpants',23,'Potebukse','Paw print trousers','Spodnie w łapki','low',.6,0,'two',dict(legs='trousers',lowpat='paws')),
('r_starhoodie',27,'Hettegenser med stjerne','Star hoodie','Bluza z gwiazdą','top',.6,0,'two',dict(shirt='hoodie',pattern='star')),
('r_keeper',29,'Dyrepasserjakke','Keeper\'s jacket','Kurtka opiekuna zwierząt','top',.7,0,'two',dict(shirt='jacket',pattern='paw')),
('r_chef',32,'Kokkelue','Chef hat','Czapka kucharska','hat',.4,0,'pet',dict(model='e_chefhat')),
('r_starpants',34,'Stjernebukse','Star trousers','Spodnie w gwiazdki','low',.5,0,'two',dict(legs='wide',lowpat='stars')),
('r_cloudhoodie',40,'Skygenser','Cloud hoodie','Bluza w chmurki','top',.4,0,'two',dict(shirt='hoodie',pattern='cloud')),
('r_mushhat',43,'Sopphatt','Mushroom hat','Kapelusz grzybek','hat',.35,0,'pet',dict(model='e_mushhat')),
('r_heartskirt',46,'Hjerteskjørt','Heart skirt','Spódnica w serca','low',.35,0,'two',dict(legs='dress',lowpat='hearts')),
('r_plaidjacket',50,'Rutete jakke','Plaid jacket','Kurtka w kratę','top',.35,0,'two',dict(shirt='jacket',pattern='plaid')),
('r_wizard',61,'Trollmannshatt','Wizard hat','Kapelusz czarodzieja','hat',.25,0,'pet',dict(model='e_wizardhat')),
('r_pilot',69,'Flygerhette','Pilot cap','Pilotka','hat',.25,0,'pet',dict(model='e_pilothat')),
('r_paradeknit',73,'Paljettgenser','Sequin sweater','Cekinowy sweter','top',.3,0,'own',dict(shirt='sweater',pattern='sequin',a='8a2f5a')),
('r_tophat',77,'Flosshatt','Top hat','Cylinder','hat',.2,0,'pet',dict(model='e_tophat')),
('r_gala',81,'Gallajakke','Gala jacket','Marynarka galowa','top',.35,0,'own',dict(shirt='jacket',pattern='gold',a='2f3f7a')),
('r_viking',91,'Vikinghjelm','Viking helmet','Hełm wikinga','hat',.2,0,'pet',dict(model='e_vikinghat')),
('r_aurora',95,'Nordlysgenser','Aurora sweater','Sweter zorza','top',.3,0,'own',dict(shirt='sweater',pattern='galaxy',a='1f6a6e')),
('r_auroraskirt',101,'Nordlysskjørt','Aurora skirt','Spódnica zorza','low',.25,0,'own',dict(legs='dress',lowpat='galaxy',a='23507a')),
('r_laurel',111,'Laurbærkrans','Laurel wreath','Wieniec laurowy','hat',.2,0,'pet',dict(model='e_laurel')),
]
def rows():
 """Every English name with its Polish one."""
 return {**{r[3]:r[4] for r in DECOR+TOYS+WEAR+ROBE},**{r[4]:r[5] for r in RARE}}
if __name__=='__main__':
 at={}
 for r in DECOR+RARE+TOYS+WEAR+ROBE:at.setdefault(r[1],[]).append(r[0])
 print(len(DECOR)+len(RARE),'decorations',len(TOYS),'toys',len(WEAR),'clothes',len(ROBE),'for the player; levels without:',[l for l in range(10,121) if l not in at])
 if 'polish' in sys.argv:
  p=Path('content/polish.json');d=json.loads(p.read_text());have={r[0] for r in d};nb={**{r[3]:r[2] for r in DECOR+TOYS+WEAR+ROBE},**{r[4]:r[3] for r in RARE}};new=[[en,nb[en],pl] for en,pl in rows().items() if en not in have]
  p.write_text('[\n'+',\n'.join(json.dumps(r,ensure_ascii=False) for r in d+new)+'\n]\n');print(len(new),'Polish names added')
