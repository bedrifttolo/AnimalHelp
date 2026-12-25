"""One source for how animals live: food, drink, toys, clothes, hair, vaccines, events, visitors who adopt,
workers and the main house. Writes content, server and client data. Times are seconds, prices whole coins."""
import json,sys,datetime
from pathlib import Path
sys.path.insert(0,'tools')
import feast as F
import days as N
import health as H
A='any';D='dog';C='cat'
# Bought ready made: key, nb, en, level, coins, who, stage (0 young,1 grown,3 senior,-1 all), kind, fill, look (shape, colour, emblem)
BOUGHT=[
('dryfood','Tørrfôr basis','Everyday dry food',1,6,A,-1,'food',50,('bag','d9a04a','bowl')),
('puppyfood','Valpefôr','Puppy food',2,9,D,0,'food',70,('bag','7fb8d8','paw')),
('kittenfood','Kattungefôr','Kitten food',2,9,C,0,'food',70,('bag','f0a6b8','paw')),
('wetdog','Våtfôr med okse','Wet food with beef',3,14,D,-1,'food',75,('can','b8503c','bone')),
('wetcat','Våtfôr med tunfisk','Wet food with tuna',3,14,C,-1,'food',75,('can','3f86a8','fish')),
('kittenmilk','Kattungemelk','Kitten milk',4,10,C,0,'drink',60,('carton','f6f0e4','heart')),
('puppymilk','Valpemelk','Puppy milk',4,10,D,0,'drink',60,('carton','e6f0f6','heart')),
('wetchick','Våtfôr med kylling','Wet food with chicken',6,16,A,-1,'food',78,('can','e0a63c','bowl')),
('broth','Beinbuljong','Bone broth',7,12,D,-1,'drink',55,('bottle','b8703c','bone')),
('catsoup','Fiskesuppe til katt','Creamy fish soup',7,12,C,-1,'drink',55,('pouch','8fc4d8','fish')),
('dental','Tannpinne','Dental stick',8,10,D,-1,'treat',12,('stick','7cb06a','bone')),
('crunch','Katteknas','Cat crunchies',8,10,C,-1,'treat',12,('pouch','e88a5a','fish')),
('seniordog','Seniorfôr hund','Senior dog food',9,18,D,3,'food',80,('bag','8d9a6a','heart')),
('seniorcat','Seniorfôr katt','Senior cat food',9,18,C,3,'food',80,('bag','a98ab8','heart')),
('wetlamb','Våtfôr med lam','Wet food with lamb',12,20,D,-1,'food',82,('can','7a9a5a','bone')),
('jelly','Laks i gelé','Salmon in jelly',12,20,C,-1,'food',82,('pouch','f08a70','fish')),
('liver','Frysetørket lever','Freeze-dried liver',14,16,D,-1,'treat',14,('jar','8a4a3a','bone')),
('shrimp','Tørkede reker','Dried shrimp',14,16,C,-1,'treat',14,('jar','f4a888','fish')),
('gentle','Skånefôr','Gentle stomach food',16,24,A,-1,'food',85,('bag','a8d0c0','heart')),
('icedog','Hundeis','Dog ice cream',18,22,D,-1,'treat',16,('cup','f6d8e0','paw')),
('icecat','Katteis','Cat ice cream',18,22,C,-1,'treat',16,('cup','d8e8f6','paw')),
('rawmix','Fersk kjøttmiks','Fresh meat mix',22,30,D,-1,'food',92,('tray','c85a50','bone')),
('sushi','Fjordtallerken','Fjord platter',22,30,C,-1,'food',92,('tray','f0a08a','fish')),
('hairball','Hårballpasta','Hairball paste',24,20,C,-1,'treat',12,('tube','9cc4a0','paw')),
('joint','Leddstyrker','Joint chews',26,26,A,3,'treat',18,('jar','6a9ab0','heart')),
('coconut','Kokosvann','Coconut water',28,24,A,-1,'drink',70,('carton','bfe0a0','paw')),
('basicsoap','Mild sjampo','Mild shampoo',1,5,A,-1,'wash',0,('bottle','9ad0e0','paw')),
]
BOUGHT+=[b[:10] for b in F.FOOD]
FEASTFOOD={b[0]:b[10] for b in F.FOOD}
# Home made goods that animals eat: who, stage, kind, fill
MEALS={'mash':(D,-1,'food',45),'kibble':(D,-1,'food',62),'catfood':(C,-1,'food',68),'stew':(A,3,'food',85),'pumpkinpot':(A,-1,'food',80),
'greens':(D,-1,'food',85),'biscuit':(D,-1,'treat',12),'fishbite':(C,-1,'treat',12),'cookie':(D,-1,'treat',14),'muffin':(D,-1,'treat',15),'cake':(A,-1,'treat',25),
'seedbar':(D,-1,'treat',16),'smoothie':(A,-1,'drink',60),'milk':(A,0,'drink',45),'soap':(A,-1,'wash',0),'shampoo':(A,-1,'wash',0),
'pate':(C,-1,'food',88),'terrine':(D,-1,'food',88),'gravy':(A,-1,'food',90),'salmonpot':(C,-1,'food',95),'feast':(A,-1,'food',100),
'icecube':(A,-1,'treat',14),'berryice':(D,-1,'treat',18),'fishice':(C,-1,'treat',18),'puppybrew':(D,-1,'drink',75),'catnipbrew':(C,-1,'drink',75),
'pizza':(D,-1,'treat',22),'sushiroll':(C,-1,'treat',22),'pancake':(A,-1,'treat',20),'bento':(A,-1,'food',100),'bubble':(A,-1,'wash',0)}
# Toys last. key, nb, en, who, level, coins, gems, how they play (chase, tug, chew, bat, hunt, climb, roll, splash)
TOYS=[('tennis','Tennisball','Tennis ball',D,1,0,0,'chase'),('feather','Fjærstang','Feather wand',C,1,0,0,'bat'),
('squeak','Pipebein','Squeaky bone',D,2,40,0,'chew'),('bellball','Bjelleball','Bell ball',C,2,40,0,'chase'),('tugknot','Knutetau','Knotted rope',D,3,60,0,'tug'),
('plushmouse','Plysjmus','Plush mouse',C,3,60,0,'hunt'),('frisbee','Frisbee','Frisbee',D,5,110,0,'chase'),('laser','Lyspekeren','Light dot',C,5,120,0,'hunt'),
('duck','Badeand','Rubber duck',A,6,130,0,'splash'),('springy','Fjærspiral','Bouncy spring',C,7,150,0,'bat'),('foxplush','Tøyrev','Plush fox',D,8,190,0,'chew'),
('tunneltoy','Knitretunnel','Crinkle tunnel',C,9,220,0,'hunt'),('snufflemat','Snuseteppe','Snuffle mat',D,10,260,0,'hunt'),('fishflop','Sprellefisk','Flopping fish',C,11,290,0,'bat'),
('ring','Gummiring','Rubber ring',D,12,320,0,'tug'),('yarnball','Garnnøste','Ball of yarn',C,13,350,0,'roll'),('treatball','Godbitball','Treat ball',A,15,420,0,'roll'),
('octopus','Tau-blekksprut','Rope octopus',D,17,500,0,'tug'),('butterflytoy','Flagrende sommerfugl','Fluttering butterfly',C,18,560,0,'bat'),('bubbles','Såpeboblemaskin','Bubble machine',A,20,700,0,'chase'),
('dino','Gummidino','Rubber dinosaur',D,22,820,0,'chew'),('robotmouse','Robotmus','Robot mouse',C,24,980,0,'hunt'),('football','Fotball','Football',D,26,1100,0,'chase'),
('puzzlebox','Skattekiste','Treasure puzzle',A,28,1300,0,'hunt'),('sprinklertoy','Vannsirkel','Splash ring',D,30,1500,0,'splash'),('trackball','Ballbane','Ball track tower',C,32,1700,0,'bat'),
('kong','Bikubeleke','Beehive toy',D,35,2100,0,'chew'),('kicker','Sparkepute','Kicker pillow',C,38,2500,0,'tug'),('moonball','Måneball','Glowing moon ball',A,12,0,18,'chase'),
('dragon','Glitterdrage','Glitter dragon',A,20,0,30,'bat'),('ufo','Svevende ufo','Hovering saucer',A,30,0,45,'chase')]
# Clothes: key, nb, en, slot, level, coins, gems, warm, theme
WEAR=[('scarfred','Rødt skjerf','Red scarf','neck',2,40,0,1,''),('bandana','Prikkete skaut','Spotted bandana','neck',2,35,0,0,''),('bowblue','Blå sløyfe','Blue bow','neck',3,50,0,0,''),
('knitgreen','Grønn strikkegenser','Green knitted sweater','body',4,120,0,1,''),('rainyellow','Gul regnjakke','Yellow raincoat','body',5,150,0,0,''),('beanie','Topplue','Pompom hat','head',5,90,0,1,''),
('sunhat','Stråhatt','Straw hat','head',6,100,0,0,'summer'),('flowercrown','Blomsterkrans','Flower crown','head',7,120,0,0,'spring'),('puffer','Blå boblejakke','Blue puffer jacket','body',8,240,0,1,'winter'),
('sailor','Matroskrage','Sailor collar','neck',9,180,0,0,''),('hoodie','Hettegenser','Hoodie','body',10,260,0,1,''),('beret','Alpelue','Beret','head',11,170,0,0,''),
('denim','Dongerivest','Denim vest','body',12,320,0,0,''),('tartan','Skotskrutet dekken','Tartan coat','body',14,380,0,1,''),('explorer','Oppdagerhatt','Explorer hat','head',15,260,0,0,''),
('leafcape','Løvkappe','Leaf cape','body',16,420,0,0,'autumn'),('bowtie','Tversoversløyfe','Bow tie','neck',17,280,0,0,''),('bee','Humlekostyme','Bumblebee suit','body',19,560,0,1,''),
('pearls','Perlekjede','Pearl necklace','neck',21,600,0,0,''),('fisher','Fiskergenser','Fisherman sweater','body',23,700,0,1,''),('captain','Kapteinslue','Captain hat','head',25,640,0,0,''),
('lifevest','Redningsvest','Life vest','body',27,820,0,0,'summer'),('bunad','Festdrakt','Festive folk vest','body',30,1200,0,1,'may'),('tux','Finstas','Dinner jacket','body',33,1500,0,0,''),
('santahat','Nisselue','Santa hat','head',2,80,0,1,'christmas'),('santasuit','Nissedrakt','Santa suit','body',5,260,0,1,'christmas'),('antlers','Reinsdyrgevir','Reindeer antlers','head',4,140,0,0,'christmas'),
('jinglecollar','Bjellehalsbånd','Jingle collar','neck',3,90,0,0,'christmas'),('elfvest','Alvevest','Elf vest','body',9,320,0,1,'christmas'),
('bunnyears','Kaninører','Bunny ears','head',3,120,0,0,'easter'),('chickhood','Kyllinghette','Chick hood','head',6,200,0,1,'easter'),('eggvest','Påskevest','Easter vest','body',8,300,0,0,'easter'),
('witchhat','Heksehatt','Witch hat','head',5,180,0,0,'halloween'),('pumpkinsuit','Gresskardrakt','Pumpkin suit','body',9,340,0,1,'halloween'),('batwings','Flaggermusvinger','Bat wings','body',12,420,0,0,'halloween'),
('partyhat','Festhatt','Party hat','head',4,110,0,0,''),('crown','Kongekrone','Royal crown','head',10,0,25,0,''),('angelwings','Skyvinger','Cloud wings','body',14,0,35,0,''),
('starcape','Stjernekappe','Starry cape','body',18,0,45,1,''),('diamondcollar','Glitterhalsbånd','Sparkle collar','neck',8,0,15,0,''),('aviator','Flygerjakke','Aviator jacket','body',26,0,55,1,'')]
WEAR+=F.WEAR
import more as MORE
TOYS+=[(k,nb,en,dict(dog=D,cat=C,any=A)[who],lv,0 if g else MORE.cost(lv,q),g,how) for k,lv,nb,en,pl,who,how,q,g in MORE.TOYS]
WEAR+=[(k,nb,en,slot,lv,0 if g else MORE.cost(lv,q),g,warm,'') for k,lv,nb,en,pl,slot,q,g,warm,c in MORE.WEAR]
# Hair: free choices at the groomer. key, nb, en, level, coins, coat tone shift
STYLES=[('natural','Naturlig','Natural',1,0),('neat','Pen og kort','Neat and short',4,30),('teddy','Bamseklipp','Teddy cut',7,60),('fluffy','Luftig føn','Fluffy blow-dry',10,90),
('lion','Løveklipp','Lion cut',14,140),('curls','Krøller','Curls',18,180),('mohawk','Hanekam','Mohawk',22,240),('braids','Fletter','Braids',26,300),('topknot','Toppknute','Topknot',30,360)]
# Now and then something happens. key, nb, en, text nb, text en, level, seasons (w s u a), how, reward coins, xp, bonus good
# how: tap:n (find or fix n things on the map), good:<key>:n, coins:n, pet (help one animal)
EVENTS=[
('box','Pappeske på trappa','Box on the doorstep','Noen har satt fra seg en eske. Den piper!','Someone left a box. It is squeaking!',3,'wsua','intake',0,30,''),
('storm','Knekt gjerde','Broken fence','Vinden tok tre gjerdestolper i natt. Reis dem før noen smetter ut.','The wind took three fence posts last night. Put them up before anyone slips out.',3,'wsua','tap:3',30,14,'nail'),
('mud','Gjørmebad','Mud party','Hundene fant sølepytten først. Nå trenger flere et bad.','The dogs found the puddle first. Now several need a bath.',4,'sua','muddy',35,16,'basicsoap'),
('crows','Kråker i åkeren','Crows in the field','Fire kråker forsyner seg i kjøkkenhagen. Klapp i hendene!','Four crows are helping themselves in the garden. Clap your hands!',3,'sua','tap:4',25,12,''),
('hedgehog','Pinnsvin på besøk','Hedgehog visitor','Et pinnsvin leter etter et trygt sted. Følg det til hekken.','A hedgehog is looking for a safe spot. Guide it to the hedge.',4,'sua','tap:3',30,14,'berrymix'),
('wallet','Mistet lommebok','Lost wallet','En gjest har mistet lommeboka. Den må ligge her et sted.','A guest lost a wallet. It must be here somewhere.',4,'wsua','tap:1',60,12,''),
('birthday','Bursdag!','Birthday!','En av vennene fyller år i dag. Kanskje noe godt fra ovnen?','One of our friends has a birthday today. Something nice from the oven?',5,'wsua','good:biscuit:3',90,30,''),
('leak','Lekkasje','Leaky pipe','Vannet spruter fra pumpa. Skru til to koblinger.','Water sprays from the pump. Tighten two joints.',5,'wsua','tap:2',40,16,'nail'),
('snowroof','Snø på taket','Snow on the roofs','Det har lavet ned. Måk fire tak før det blir tungt.','It snowed all night. Clear four roofs before it gets heavy.',3,'w','tap:4',45,18,''),
('icepath','Glatt på brygga','Icy pier','Strø sand på tre glatte steder.','Spread sand on three slippery spots.',3,'w','tap:3',35,14,''),
('heat','Hetebølge','Heat wave','Sola steker. Fyll ekstra vann og la dyrene kjøle seg.','The sun is strong. Put out extra water and let the animals cool down.',4,'u','hot',40,18,'icedog'),
('leaves','Løv overalt','Leaves everywhere','Rak sammen fire løvhauger. Noen kommer til å hoppe i dem.','Rake four piles of leaves. Someone will jump in them.',3,'a','tap:4',35,16,''),
('blossom','Alt blomstrer','Everything blooms','Plukk tre buketter til mottaket.','Pick three bouquets for the reception.',3,'s','tap:3',35,16,''),
('donation','Gavebilen','Donation van','Butikken i bygda har samlet inn mat til oss.','The village shop has collected food for us.',4,'wsua','tap:2',20,14,'dryfood'),
('school','Skoleklassen','School class','Tolv barn vil lære hvordan man hilser på en hund.','Twelve children want to learn how to greet a dog.',6,'sua','tap:4',110,34,''),
('reporter','Avisa er her','The newspaper is here','De trenger et bilde av en velstelt venn.','They need a picture of a well groomed friend.',7,'wsua','groomed',140,40,''),
('escape','Noen utforsker','Someone went exploring','En liten rømling er bak et tre. Blås i fløyta og finn den.','A little runaway is behind a tree. Blow the whistle and find it.',5,'wsua','tap:1',45,18,''),
('power','Strømmen gikk','Power cut','Bytt to sikringer så varmelampene virker igjen.','Change two fuses so the heat lamps work again.',8,'wa','tap:2',60,22,'plank'),
('bees','Bisverm','Bee swarm','En sverm har satt seg i epletreet. Birøkteren trenger lavendel.','A swarm has settled in the apple tree. The beekeeper needs lavender.',19,'su','good:lavender:3',160,50,'honey'),
('sheep','Sauer på avveie','Lost sheep','Tre sauer har gått seg bort hit. Vis dem hjem.','Three sheep wandered in. Show them home.',9,'sua','tap:3',70,24,'wool'),
('vetday','Åpen klinikk','Open clinic','Daria tar imot dyr fra hele bygda. Hun trenger såpe.','Daria is seeing animals from the whole village. She needs soap.',10,'wsua','good:soap:3',220,60,''),
('film','Filmteam','Film crew','De vil spille inn en scene på brygga og betaler for det.','They want to film a scene on the pier and will pay for it.',14,'wsua','tap:5',260,60,''),
('sick','Slapp i dag','Under the weather','En av vennene vil helst ligge. Litt te og ro hjelper.','One of our friends would rather lie down. Some tea and quiet will help.',14,'wsua','good:tea:1',90,40,''),
('carol','Julesangere','Carol singers','De synger for dyrene og håper på noe varmt.','They sing for the animals and hope for something warm.',6,'christmas','tap:3',90,30,''),
('eggs','Eggejakt','Egg hunt','Seks malte egg er gjemt på øya.','Six painted eggs are hidden on the island.',3,'easter','tap:6',90,30,''),
('twins','To i kurven','Two in the basket','Et søskenpar trenger plass sammen i natt.','A pair of siblings needs a place together tonight.',8,'wsua','intake',0,45,''),
('music','Spontan konsert','Surprise concert','Korpset øver hos oss. Hundene synger med.','The brass band rehearses here. The dogs sing along.',11,'sua','tap:3',120,34,''),
('seal','Selen på stranda','Seal on the beach','En selunge hviler. Hold tre nysgjerrige på avstand.','A seal pup is resting. Keep three curious ones away.',12,'wsu','tap:3',110,34,'fish'),
('comet','Stjerneskudd','Shooting stars','Tre stjerner falt i natt. Finn dem på tunet.','Three stars fell last night. Find them in the yard.',10,'wsua','tap:3',80,30,'gem'),
('santa','Nissen har vært her','Santa was here','Fire pakker falt av sleden. Samle dem før hundene åpner alt.','Four presents fell off the sleigh. Gather them before the dogs open everything.',2,'christmas','tap:4',80,28,'gingerbone'),
('rockets','Rolige raketter','Quiet fireworks','Tenn tre stille stjerneskudd, så ingen dyr blir redde.','Light three silent sparklers, so no animal gets scared.',2,'newyear','tap:3',80,28,'sparkles'),
('letters','Hemmelige kort','Secret cards','Noen har gjemt fem kort på øya. Hvem er de til?','Someone hid five cards on the island. Who are they for?',2,'valentine','tap:5',80,28,'heartcookie'),
('lanterns','Lykter på vandring','Lanterns adrift','Fire lykter har blåst av sted. Finn dem før det blir mørkt.','Four lanterns blew away. Find them before dark.',2,'lunar','tap:4',88,28,'luckydump'),
('parade','Toget kommer','Here comes the parade','Tre musikanter har gått feil. Vis dem veien til brygga.','Three musicians took a wrong turn. Show them to the pier.',2,'may','tap:3',80,28,'paradehot'),
('sevenflowers','Sju slags blomster','Seven kinds of flowers','Plukk dem på vei hjem, så drømmer du fint i natt.','Pick them on the way home and you will dream sweetly tonight.',2,'midsummer','tap:7',90,30,'berrycream'),
('petday','Dyrenes dag','Animal day','Barna i bygda har tegnet dyrene. Heng opp fire tegninger.','The village children drew the animals. Hang up four drawings.',2,'animals','tap:4',90,30,'petdaycake'),
('tricks','Knask eller knep','Trick or treat','Seks små gresskar er gjemt på tunet.','Six little pumpkins are hidden in the yard.',2,'halloween','tap:6',90,30,'pumpkinbite'),
('gleaning','Siste rest av høsten','Last of the harvest','Fem epler ligger igjen under trærne.','Five apples are left under the trees.',2,'harvest','tap:5',80,28,'applecrisp'),
]
# Helpers who build. One is always here. nb, en, level, coins, gems. The last three cost more diamonds than play gives.
# Each helper has one job of their own, a number of small things a day, and a wage per level. Two are volunteers: no price, no wage.
WORKERS=[
('Leif snekker','Leo the carpenter',1,0,0,'build',0,0,'Bygger sammen med deg.','Builds together with you.'),
('Tuva','Tessa',2,0,0,'water',3,0,'Fyller vannskåler som er halvtomme.','Fills water bowls that are half empty.'),
('Olav','Oliver',10,9000,0,'garden',6,3,'Høster det som er modent. Du sår.','Picks what is ripe. You do the planting.'),
('Minh','Minh',22,75000,0,'food',3,4,'Fyller tomme matskåler fra lageret ditt.','Fills empty food bowls from your storage.'),
('Selma','Selma',12,0,900,'brush',5,4,'Børster dem med mest floker. Du bader og klipper.','Brushes the most tangled coats. You do baths and trims.'),
('Magne','Magnus',20,0,1800,'barn',5,5,'Henter egg, ull og melk. Du lager maten.','Collects eggs, wool and milk. You do the cooking.'),
('Aisha','Aisha',30,0,3500,'families',3,5,'Ringer familier, så neste besøk kommer før. Du velger hjemmet.','Calls families, so the next visit comes sooner. You choose the home.')]
# Main house: level needed, coins, seconds, nb, en
# How many animals the shelter may hold from each level. Rooms, the main house and the houses a player buys fill it.
ROOM=[[1,3],[5,5],[8,7],[10,10],[14,12],[20,16],[30,20],[39,24],[48,28],[64,32],[85,36],[110,40]]
# Dog and cat houses somebody can really live in: who, and how many. Those that stand there from the start are counted already.
HOMES=dict(doghouse=['dog',1],doghouse2=['dog',1],doghouse3=['dog',1],doghouse4=['dog',1],doghouse5=['dog',1],kennels=['dog',3],puppypen=['dog',2],cloverden=['dog',2],dogcastle=['dog',3],xmaskennel=['dog',1],spookhouse=['dog',1],
 cathouse=['cat',1],catio=['cat',2],catgarden=['cat',2],catcastle=['cat',3],gingerhouse=['cat',1],treehouse=['any',2],bunnyhouse=['any',1],petkennel=['any',1])
HOMES.update(MORE.HOMES)
# Animals turn up on the pier when they turn up. A trip fetches one: the journey is paid for, never the animal, and it costs the same for every breed.
ARRIVALS=dict(most=3,soon=3600,late=14400,first=4,trip=dict(level=5,time=2700,base=40,each=12))
HOUSE=[(1,0,0,'Bryggehuset','Pier house'),(4,600,900,'Det lyse mottaket','Bright reception'),(9,2600,7200,'Hjemmekoselig dyresenter','Cozy shelter'),(16,9000,21600,'Stort dyresenter','Large shelter'),
(24,26000,57600,'Potegården','Paw manor'),(33,62000,129600,'Glassverandaen','Glass veranda'),(42,120000,216000,'Tårnhuset','Tower house'),(52,210000,345600,'Dyrehotellet','Pet hotel'),
(64,360000,518400,'Poteslottet','Palace of paws'),(78,600000,777600,'Gullpoteslottet','Golden palace of paws'),(94,950000,1036800,'Regnbuehotellet','Rainbow pet hotel'),(110,1500000,1209600,'Drømmesenteret','Dream shelter')]
HQFOR=[8,16,24,32,40,50]
GEMS=[('handful','En neve diamanter','Handful of diamonds',80,'no.potehavn.gems80',19),('bag','En pose diamanter','Bag of diamonds',250,'no.potehavn.gems250',55),('chest','En kiste diamanter','Chest of diamonds',700,'no.potehavn.gems700',139),
('barrel','En tønne diamanter','Barrel of diamonds',1600,'no.potehavn.gems1600',279),('boat','En båtlast diamanter','Boatload of diamonds',4500,'no.potehavn.gems4500',699),('vault','Fjordens skatt','Treasure of the fjord',10000,'no.potehavn.gems10000',1399)]
NAMES=['Benny','Luna','Percy','Molly','Tuff','Bella','Simba','Nala','Muffin','Nelly','Misty','Monty','Balto','Fia','Rufus','Kiwi','Mango','Pepper','Coco','Oscar','Leo','Ella','Max','Daisy','Milo','Willow','Ziggy','Olive','Biscuit','Maple','Hugo','Poppy','Theo','Hazel','Otto','Pippin','Juno','Ruby','Archie','Clover','Teddy','Ivy','Rocky','Honey','Finn','Smokey','Lily','Bruno']
def data():
 meals={b[0]:dict(who=b[5],stage=b[6],kind=b[7],fill=b[8]) for b in BOUGHT}
 meals.update({k:dict(who=v[0],stage=v[1],kind=v[2],fill=v[3]) for k,v in MEALS.items()})
 return dict(meals=meals,
  toys={t[0]:dict(nb=t[1],en=t[2],who=t[3],level=t[4],price=t[5],gems=t[6],how=t[7],feast=t[8] if len(t)>8 else '') for t in TOYS+F.TOYS},
  wear={w[0]:dict(nb=w[1],en=w[2],slot=w[3],level=w[4],price=w[5],gems=w[6],warm=w[7],theme=w[8],feast=w[8] if w[8] in F.FEASTS else '') for w in WEAR},
  styles={h[0]:dict(nb=h[1],en=h[2],level=h[3],price=h[4]) for h in STYLES},
  events=[dict(id=e[0],nb=e[1],en=e[2],line_nb=e[3],line_en=e[4],level=e[5],when=e[6],how=e[7],coins=e[8],xp=e[9],bonus='' if e[10]=='berrymix' else e[10],**({'picks':list(e[11:])} if len(e)>11 else {})) for e in EVENTS+N.EVENTS],**N.data(),**H.data(),
  workers=[dict(nb=w[0],en=w[1],level=w[2],price=w[3],gems=w[4],job=w[5],most=w[6],wage=w[7],line_nb=w[8],line_en=w[9]) for w in WORKERS],
  room=ROOM,homes=HOMES,arrivals=ARRIVALS,
  house=[dict(level=h[0],cost=h[1],time=h[2],nb=h[3],en=h[4]) for h in HOUSE],
  hqfor=HQFOR,packs=[dict(id=g[0],nb=g[1],en=g[2],gems=g[3],sku=g[4],nok=g[5]) for g in GEMS],names=NAMES,
  bowls=dict(food=dict(cap=12,most=8,price=60),water=dict(cap=20,most=6,price=40)),
  feasts={k:dict(nb=v[0],en=v[1],hi_nb=v[2],hi_en=v[3],colors=v[4]) for k,v in F.FEASTS.items()},
  # Lunar New Year as days since 1970, one for each year.
  lunar=[(datetime.date(y,*q)-datetime.date(1970,1,1)).days for y,q in F.LUNAR.items()],
  top=120)
def verify(goods):
 d=data();H.verify()
 assert len({e['id'] for e in d['events']})==len(d['events'])
 for k in d['meals']:assert k in goods,('meal without good',k)
 for e in d['events']:
  h=e['how'].split(':')
  assert h[0] in('tap','good','coins','intake','muddy','hot','groomed','do','pick','litter','stray'),e
  assert (h[0]=='pick')==(len(e.get('picks',[]))==2),e
  for c in e.get('picks',[]):assert c['mood'] in('','trust','rest','play') and (not c['bonus'] or c['bonus'] in goods),e
  if h[0]=='good':assert goods[h[1]]['level']<=e['level'],(e['id'],'asks for a later good')
  assert e['bonus'] in('','gem') or e['bonus'] in goods,e
 for part in('toys','wear','styles'):
  for k,v in d[part].items():assert v['nb'] and v['en'] and not(v.get('gems',0) and v['price']),k
 assert all(a['cost']<b['cost'] and a['level']<b['level'] and a['time']<b['time'] for a,b in zip(d['house'],d['house'][1:]))
if __name__=='__main__':
 import goods as G
 g,_=G.build();verify(g);d=data();dump=lambda v:json.dumps(v,ensure_ascii=False)
 Path('content/life.json').write_text('{\n'+',\n'.join(dump(k)+': '+dump(v) for k,v in d.items())+'\n}\n')
 Path('server/life_data.ts').write_text('const lifeData: any = '+dump(d)+'\n')
 Path('client/domain/life_data.gd').write_text('extends RefCounted\n'+''.join('const %s = %s\n'%(k.upper(),dump(v)) for k,v in d.items()))
 print(len(d['meals']),'meals and drinks,',len(d['toys']),'toys,',len(d['wear']),'clothes,',len(d['styles']),'styles,',len(d['events']),'events')
