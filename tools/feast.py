"""The feasts of the year and everything that is only sold while they last. Read by ground.py, goods.py and life.py."""
# key: nb, en, greeting nb, greeting en, colours for signs and lights
FEASTS={
 'newyear':('Nyttår','New Year','Godt nytt år!','Happy New Year!',['4a5fd0','ffd84a','c9d4ff','f59ab5']),
 'valentine':('Vennedagene','Friendship days','Hvem er du glad i?','Who do you love?',['f0567a','ffd3de','ff9ab5','ffffff']),
 'lunar':('Månenyttår','Lunar New Year','Lykke og god helse!','Luck and good health!',['e0342c','ffcf3f','ff7a4a','ffe9a8']),
 'easter':('Påske','Easter','God påske!','Happy Easter!',['ffd84a','b9a0e8','8fd6a0','ffb7d8']),
 'may':('17. mai-uka','Spring parade','Hurra for våren!','Hooray for spring!',['d8303c','ffffff','2f5fb0','ffd84a']),
 'midsummer':('Midtsommer','Midsummer','God midtsommer!','Happy midsummer!',['7cc242','ffd84a','ff9a4a','8fd4f5']),
 'animals':('Dyrenes uke','World Animal Week','Alle dyr fortjener et hjem','Every animal deserves a home',['ff8a3d','3d8c93','ffd84a','e8505b']),
 'halloween':('Halloween','Halloween','Bø!','Boo!',['f5862c','5a3f8a','8fd04a','ffd84a']),
 'harvest':('Høsttakk','Harvest feast','Takk for maten!','Thank you for the harvest!',['d8742c','f2b13a','a83a3a','8f9a3a']),
 'christmas':('Jul','Christmas','God jul!','Merry Christmas!',['d8303c','2f8a4a','ffd84a','ffffff']),
}
# Lunar New Year moves with the moon. Day of the year's first new moon, as month and day.
LUNAR={2026:(2,17),2027:(2,6),2028:(1,26),2029:(2,13),2030:(2,3),2031:(1,23),2032:(2,11),2033:(1,31),2034:(2,19),2035:(2,8),2036:(1,28),2037:(2,15),2038:(2,4),2039:(1,24),2040:(2,12)}
# Things to place. feast: key, nb, en, w, d, coins, diamonds, level, use, walk
DECOR=dict(
 christmas=[('xmastree','Stort juletre','Big Christmas tree',2,2,320,0,2,'',0),('xmasgifts','Gavehaug','Pile of presents',1,1,60,0,1,'any:play',0),('candycane','Sukkerstang','Candy cane',1,1,40,0,1,'',0),('xmasarch','Juleport','Christmas arch',3,1,190,0,4,'',1),
  ('xmaskennel','Julehundehus','Christmas doghouse',2,2,210,0,3,'dog:rest',0),('gingerhouse','Pepperkakehus','Gingerbread house',2,2,260,0,8,'cat:rest',0),('nutcracker','Nøtteknekker','Nutcracker',1,1,95,0,5,'',0),('reindeer','Halmrein','Straw reindeer',1,1,120,0,6,'',0),
  ('silverfir','Sølvgran','Silver fir',2,2,150,0,7,'any:rest',0),('poinsettia','Julestjerner','Poinsettias',2,1,50,0,2,'',0),('sleigh','Julenissens slede','Santa\'s sleigh',3,2,0,28,5,'any:sit',0)],
 newyear=[('fireworks','Fyrverkeri','Fireworks',2,1,130,0,3,'',0),('midnight','Midnattsuret','Midnight clock',1,1,240,0,8,'',0),('partytable','Festbord','Party table',2,1,140,0,5,'any:eat',0),('confettitree','Konfettitre','Confetti tree',2,2,160,0,6,'any:rest',0),('icedogart','Ishund','Ice sculpture dog',1,1,0,16,4,'',0)],
 valentine=[('heartarch','Hjerteport','Heart arch',3,1,180,0,4,'',1),('lovebench','Vennebenk','Friendship bench',2,1,110,0,3,'any:sit',0),('hearttree','Hjertetre','Heart tree',2,2,160,0,7,'any:rest',0),('heartbed','Rosehjerte','Rose heart',2,1,60,0,2,'',0),('lovefount','Hjertefontene','Heart fountain',2,2,0,22,8,'any:sit',0)],
 lunar=[('redlanterns','Røde lykter','Red lanterns',3,1,150,0,3,'',1),('moongate','Måneport','Moon gate',3,1,270,0,9,'',1),('plumtree','Plommetre','Plum blossom tree',2,2,140,0,5,'any:rest',0),('mandarins','Mandarintre','Mandarin tree',1,1,70,0,2,'',0),('luckdragon','Lykkedragen','Lucky dragon',3,1,0,26,6,'any:play',0)],
 easter=[('eggbasket','Eggekurv','Egg basket',1,1,60,0,1,'',0),('eggtree','Påsketre','Easter egg tree',2,2,150,0,5,'any:rest',0),('bunnystatue','Påskehare','Easter bunny',1,1,120,0,4,'',0),('bunnyhouse','Kaninhus','Bunny house',2,2,210,0,7,'any:rest',0),('daffodils','Påskeliljer','Daffodils',2,1,45,0,1,'',0),('chickcart','Kyllingvogn','Chick cart',2,1,0,18,3,'any:play',0)],
 may=[('ribbonpole','Båndstang','Ribbon pole',2,2,160,0,4,'any:play',0),('brassstage','Korpsscene','Marching band stage',2,2,240,0,9,'',0),('ribbonarch','Sløyfeport','Rosette arch',3,1,150,0,3,'',1),('waffles','Vaffelbod','Waffle stand',2,1,180,0,6,'any:eat',0),('springbed','Nasjonalbedet','Parade flowers',2,1,45,0,1,'',0)],
 midsummer=[('bonfire','Sankthansbål','Midsummer bonfire',2,2,170,0,5,'any:sit',0),('flowerpole','Midtsommerstang','Midsummer pole',2,2,190,0,7,'',0),('strawtable','Jordbærbord','Strawberry table',2,1,130,0,4,'any:eat',0),('meadowbed','Markblomster','Meadow flowers',2,1,45,0,1,'',0),('saunaraft','Badstue','Little sauna',3,2,0,28,8,'any:rest',0)],
 animals=[('petarch','Potepallongport','Paw balloon arch',3,1,170,0,3,'',1),('petcake','Kjempekake','Giant pet cake',2,2,190,0,6,'any:eat',0),('petflag','Dyrevennflagg','Animal friend flag',1,1,60,0,1,'',0),('petkennel','Regnbuehytta','Rainbow kennel',2,2,220,0,8,'any:rest',0),('petstatue','Bestevenner','Best friends statue',1,1,0,24,5,'',0)],
 halloween=[('jack','Gresskarlykt','Jack-o\'-lantern',1,1,50,0,1,'',0),('spookhouse','Spøkelseshuset','Haunted doghouse',2,2,230,0,7,'dog:rest',0),('ghostlamp','Lite spøkelse','Little ghost',1,1,90,0,3,'',0),('cauldron','Heksegryte','Bubbling cauldron',1,1,110,0,4,'',0),('batarch','Flaggermusport','Bat arch',3,1,175,0,5,'',1),
  ('spidertree','Skrekktre','Spooky tree',2,2,150,0,6,'cat:rest',0),('mooncat','Månekatten','Moonlight cat',1,1,0,18,4,'',0)],
 harvest=[('haystack','Høystakk','Haystack',2,2,95,0,2,'cat:rest',0),('scarecrow','Fugleskremsel','Scarecrow',1,1,80,0,3,'',0),('harvestcart','Høstvogn','Harvest cart',2,1,165,0,5,'',0),('cornarch','Maisport','Corn arch',3,1,145,0,4,'',1),('asters','Høstasters','Autumn asters',2,1,45,0,1,'',0),('cornucopia','Overflødighetshorn','Horn of plenty',2,1,0,20,6,'any:eat',0)])
# Bought food, same shape as life.BOUGHT with the feast last.
FOOD=[
 ('gingerbone','Pepperkakebein','Gingerbread bones',2,10,'dog',-1,'treat',15,('stick','b5703a','bone'),'christmas'),('salmonstar','Laksestjerner','Salmon stars',2,10,'cat',-1,'treat',15,('jar','f08a70','fish'),'christmas'),('yuledinner','Julemiddag','Christmas dinner',4,18,'any',-1,'food',90,('tray','c8743a','heart'),'christmas'),('yulemilk','Julemelk','Warm Christmas milk',3,10,'any',-1,'drink',60,('carton','d8303c','heart'),'christmas'),
 ('sparkles','Boblevann','Party sparkle water',2,10,'any',-1,'drink',60,('bottle','8f9ff0','paw'),'newyear'),('midnightbite','Midnattsbiter','Midnight bites',3,12,'any',-1,'treat',16,('pouch','3f4fa0','bone'),'newyear'),
 ('heartcookie','Hjertekjeks','Heart cookies',2,10,'dog',-1,'treat',15,('jar','f0708f','heart'),'valentine'),('rosemousse','Rosa mousse','Pink salmon mousse',2,12,'cat',-1,'treat',16,('cup','f7a8c0','heart'),'valentine'),
 ('luckydump','Lykkeboller','Lucky dumplings',3,16,'any',-1,'food',85,('tray','f2dcb0','heart'),'lunar'),('goldtea','Gyllen buljong','Golden broth',2,10,'any',-1,'drink',60,('bottle','e8b03a','paw'),'lunar'),
 ('easterlamb','Påskelam','Easter lamb stew',4,18,'any',-1,'food',88,('can','8fc47a','bone'),'easter'),('eggdrops','Eggedrops','Egg drops',2,10,'any',-1,'treat',15,('pouch','ffd84a','heart'),'easter'),
 ('paradehot','Hundepølse','Parade sausage',2,12,'dog',-1,'treat',16,('stick','d8604a','bone'),'may'),('paradeice','Fiskeis','Parade fish ice',2,12,'cat',-1,'treat',16,('cup','bfe0f5','fish'),'may'),
 ('berrycream','Jordbær og fløte','Strawberries and cream',3,14,'any',-1,'treat',18,('cup','f06a78','heart'),'midsummer'),('grillmix','Grillmiks','Barbecue mix',4,18,'any',-1,'food',88,('tray','b5603a','bone'),'midsummer'),
 ('petdaycake','Dyredagskake','Animal day cake',2,12,'any',-1,'treat',18,('cup','ffb04a','paw'),'animals'),('petdaymix','Festblanding','Celebration mix',3,16,'any',-1,'food',88,('bag','3d8c93','heart'),'animals'),
 ('pumpkinbite','Gresskarbiter','Pumpkin bites',2,10,'any',-1,'treat',15,('pouch','f5862c','paw'),'halloween'),('witchbrew','Heksebrygg','Friendly witch brew',3,10,'any',-1,'drink',60,('bottle','7ac24a','paw'),'halloween'),
 ('turkeyplate','Kalkunfat','Turkey platter',3,18,'any',-1,'food',90,('tray','b5703a','bone'),'harvest'),('applecrisp','Eplechips','Apple crisps',2,10,'dog',-1,'treat',15,('pouch','c8403a','heart'),'harvest')]
# Toys: key, nb, en, who, level, coins, diamonds, how, feast
TOYS=[('baubleball','Julekule','Bauble ball','cat',2,90,0,'bat','christmas'),('gingerman','Pepperkakemann','Gingerbread man','dog',3,120,0,'chew','christmas'),('rocketwand','Rakettstang','Rocket wand','cat',3,120,0,'bat','newyear'),('confettiball','Konfettiball','Confetti ball','dog',3,130,0,'chase','newyear'),
 ('heartplush','Kosehjerte','Cuddle heart','any',2,110,0,'tug','valentine'),('luckfish','Lykkefisk','Lucky carp','any',3,140,0,'bat','lunar'),('eggroller','Trilleegg','Rolling egg','any',2,90,0,'roll','easter'),('plushbunny','Tøykanin','Plush bunny','dog',3,130,0,'chew','easter'),
 ('drumtoy','Paradetromme','Parade drum','any',3,120,0,'bat','may'),('flowerring','Blomsterring','Flower ring','dog',2,110,0,'tug','midsummer'),('globetoy','Jordkloden','World ball','any',2,120,0,'chase','animals'),('bonerattle','Rasleskjelett','Rattling bones','dog',3,130,0,'chew','halloween'),('batwand','Flaggermusstang','Bat wand','cat',2,110,0,'bat','halloween'),
 ('pumpkinball','Gresskarball','Pumpkin ball','any',2,100,0,'roll','harvest')]
# Clothes for dogs and cats: key, nb, en, slot, level, coins, diamonds, warm, theme
WEAR=[('yulesweater','Julegenser','Christmas sweater','body',4,220,0,1,'christmas'),('starhat','Stjernehatt','Starry top hat','head',3,140,0,0,'newyear'),('glittervest','Glittervest','Glitter vest','body',6,0,18,0,'newyear'),('heartbow','Hjertesløyfe','Heart bow','neck',2,90,0,0,'valentine'),('lovesweater','Hjertegenser','Heart sweater','body',5,240,0,1,'valentine'),
 ('silkjacket','Silkejakke','Silk jacket','body',5,260,0,1,'lunar'),('luckcollar','Lykkebjelle','Lucky bell collar','neck',2,90,0,0,'lunar'),('rosette','17. mai-sløyfe','Parade rosette','neck',1,60,0,0,'may'),('paradehat','Studenterlue','Parade cap','head',4,150,0,0,'may'),('sunwreath','Midtsommerkrans','Midsummer wreath','head',2,110,0,0,'midsummer'),('summershirt','Sommerskjorte','Summer shirt','body',5,220,0,0,'midsummer'),
 ('herocape','Heltedrakt','Hero suit','body',4,220,0,0,'animals'),('pawscarf','Poteskjerf','Paw scarf','neck',1,60,0,1,'animals'),('ghostsuit','Spøkelsesdrakt','Ghost suit','body',4,200,0,0,'halloween'),('strawhat','Bondehatt','Farmer hat','head',3,120,0,0,'harvest'),('harvestknit','Høststrikk','Harvest sweater','body',5,230,0,1,'harvest')]
def verify():
 seen=set()
 for f,items in DECOR.items():
  assert f in FEASTS,f
  for i in items:assert i[0] not in seen and bool(i[5])!=bool(i[6]) and i[7]<=9,i;seen.add(i[0])
 assert all(any(i[-1]==f for i in FOOD) and any(i[-1]==f for i in TOYS) and any(i[-1]==f for i in WEAR if f not in('easter','halloween')) or f in('easter','halloween') for f in FEASTS)
 for row in FOOD+TOYS+WEAR:assert row[-1] in FEASTS,row
verify()
