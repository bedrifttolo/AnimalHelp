"""One source for the daily work of the shelter: what grows, what is made, who asks for it, goals and
badges. Writes content, server and client data. Times are seconds, prices whole coins."""
import json
from pathlib import Path
# Kitchen garden: key, nb, en, level, seconds
CROPS=[('carrot','Gulrot','Carrot',1,120),('oats','Havre','Oats',2,300),('peas','Erter','Peas',4,600),('catnip','Kattemynte','Catnip',5,900),
('potato','Søtpotet','Sweet potato',7,1200),('chamomile','Kamille','Chamomile',9,1800),('pumpkin','Gresskar','Pumpkin',12,3600),
('blueberry','Blåbær','Blueberry',15,5400),('lavender','Lavendel','Lavender',18,7200),('flax','Lin','Flax',21,10800),('rosehip','Nype','Rosehip',25,14400),
('kale','Grønnkål','Kale',29,18000),('cloudberry','Multe','Cloudberry',33,28800),('sunflower','Solsikke','Sunflower',39,36000),('seaberry','Tindved','Sea buckthorn',43,43200),
('ricefield','Ris','Rice',52,5400),('strawberry','Jordbær','Strawberry',55,7200),('mint','Mynte','Mint',58,3600),('beet','Rødbet','Beetroot',62,10800),('coco','Kokos','Coconut',66,21600),
('ginger','Ingefær','Ginger',71,14400),('melon','Melon','Melon',76,28800),('rose','Rose','Rose',82,18000),('mushroom','Sopp','Mushroom',88,36000),('goldwheat','Gullhvete','Golden wheat',96,43200)]
# Places that fill up by themselves: spot, good, nb/en of the good, nb/en of the place, level, seconds, amount, w, d, coins
SOURCES=[('net','fish','Fisk','Fish','Fiskegarnet','Fishing net',3,1200,3,2,2,60),('drift','wood','Drivved','Driftwood','Drivvedbua','Driftwood rack',6,2400,3,2,2,180),
('box','wool','Ull','Wool','Gavekassen','Donation box',8,3600,3,2,1,260),('hens','egg','Egg','Egg','Reddede høner','Rescued hens',13,5400,4,3,2,900),
('hive','honey','Honning','Honey','Bikubene','Beehives',19,7200,3,2,1,1500),('goat','milk','Geitemelk','Goat milk','Reddede geiter','Rescued goats',23,10800,3,3,3,2400),
('clay','clay','Leire','Clay','Leirtaket','Clay bank',36,10800,4,2,2,4200),
('shell','shell','Skjell','Shells','Skjellbukta','Shell cove',54,7200,4,2,2,9000),('alpaca','fleece','Alpakkaull','Alpaca fleece','Reddede alpakkaer','Rescued alpacas',61,14400,3,3,3,16000),
('spring','mineral','Kildevann','Spring water','Fjellkilden','Mountain spring',69,10800,4,2,2,24000),('silk','silk','Silke','Silk','Silkehagen','Silk garden',79,21600,3,2,2,38000)]
# Workshops: spot, nb, en, level, coins, build seconds, [good, nb, en, level, seconds, needs]
WORKS=[
('pot','Fôrkjøkkenet','Feed kitchen',1,0,0,[('mash','Gulrotmos','Carrot mash',1,120,{'carrot':2}),('kibble','Tørrfôr','Kibble',2,300,{'carrot':1,'oats':2}),
 ('catfood','Kattemat','Cat dinner',4,600,{'fish':2,'peas':1}),('stew','Seniorgryte','Senior stew',8,1800,{'potato':2,'fish':1,'peas':1}),('pumpkinpot','Gresskargryte','Pumpkin pot',14,3600,{'pumpkin':1,'oats':2,'egg':1})]),
('oven','Godbitovnen','Treat oven',3,120,120,[('biscuit','Hundekjeks','Dog biscuits',3,600,{'oats':2,'carrot':1}),('fishbite','Fiskebiter','Fish bites',4,900,{'fish':2,'oats':1}),
 ('cookie','Gresskarkake','Pumpkin cookies',13,1800,{'pumpkin':1,'oats':2,'egg':1}),('muffin','Blåbærmuffins','Berry muffins',16,2700,{'blueberry':2,'oats':2,'egg':1}),('cake','Bursdagskake','Birthday cake',24,7200,{'honey':1,'egg':2,'blueberry':2,'milk':1})]),
('toys','Lekebenken','Toy bench',5,300,600,[('catnipbag','Kattemyntepute','Catnip pillow',5,900,{'catnip':3}),('chew','Tyggepinne','Chew stick',6,1200,{'wood':2}),
 ('mouse','Ullmus','Woolly mouse',9,1800,{'wool':1,'catnip':2}),('ball','Ullball','Wool ball',10,1800,{'wool':2}),('puzzle','Snusebrett','Scent puzzle',17,3600,{'wood':3,'biscuit':1}),('rope','Tauleke','Rope toy',21,3600,{'flax':3})]),
('soap','Såpekokeriet','Soap kitchen',9,600,1200,[('soap','Havresåpe','Oat soap',9,1800,{'oats':2,'chamomile':2}),('shampoo','Pelssjampo','Fur shampoo',18,2700,{'lavender':1,'chamomile':2}),
 ('balm','Potekrem','Paw balm',20,3600,{'lavender':2,'honey':1}),('oil','Pelsolje','Coat oil',40,5400,{'sunflower':3}),('salve','Tindvedsalve','Sea salve',44,5400,{'seaberry':2,'honey':1})]),
('loom','Vevstua','Weaving room',11,900,2400,[('blanket','Pledd','Blanket',11,3600,{'wool':3}),('scarf','Skjerf','Scarf',12,2700,{'wool':2}),('linen','Lintøy','Linen',22,3600,{'flax':3}),('bed','Dyreseng','Pet bed',23,7200,{'blanket':1,'wool':2})]),
('tea','Urtestua','Herb room',14,1300,3600,[('tea','Kamillete','Chamomile tea',14,1800,{'chamomile':3}),('calm','Ropose','Calming sachet',19,2700,{'lavender':2,'chamomile':1}),('rosetea','Nypete','Rosehip tea',25,3600,{'rosehip':2,'honey':1}),('basket','Fjordkurv','Fjord basket',50,14400,{'tea':1,'cake':1,'salve':1})]),
('bench','Snekkerboden','Carpentry shed',16,1900,5400,[('sign','Navneskilt','Name sign',16,1800,{'wood':2}),('bowl','Treskål','Wooden bowl',17,2700,{'wood':3}),('post','Klorestolpe','Scratching post',22,5400,{'wood':2,'rope':1}),('house','Hundehus','Dog house kit',27,10800,{'wood':4,'linen':1})]),
('aid','Førstehjelpen','First aid room',20,2600,7200,[('bandage','Myk bandasje','Soft bandage',20,1800,{'wool':1,'chamomile':2}),('cone','Myk krage','Soft collar',24,3600,{'linen':1,'wool':1}),('kit','Førstehjelpsskrin','First aid kit',26,5400,{'bandage':1,'balm':1,'soap':1})]),
('sew','Systua','Sewing room',28,3600,10800,[('bow','Sløyfe','Bow',28,2700,{'linen':1}),('coat','Regndekken','Raincoat',30,5400,{'linen':2}),('harness','Sele','Harness',32,7200,{'linen':1,'rope':1}),('sweater','Strikkegenser','Knitted sweater',35,7200,{'wool':4})]),
('press','Safteriet','Juice press',31,4400,14400,[('smoothie','Bærsmoothie','Berry smoothie',31,5400,{'milk':1,'blueberry':2,'honey':1}),('greens','Grønn mos','Green mash',32,3600,{'kale':2,'peas':2}),('juice','Multesaft','Cloudberry juice',34,5400,{'cloudberry':2,'blueberry':2}),('seedbar','Frøbar','Seed bar',39,7200,{'sunflower':2,'honey':1,'oats':2})]),
('print','Trykkeriet','Print shop',34,5400,18000,[('card','Postkort','Postcards',34,3600,{'flax':2}),('poster','Hjem søkes-plakat','Homes wanted poster',38,5400,{'flax':3,'blueberry':2}),('album','Minnealbum','Memory album',42,7200,{'card':2,'sign':1})]),
('clayshop','Keramikkverkstedet','Pottery',37,6800,21600,[('dish','Keramikkskål','Ceramic bowl',37,5400,{'clay':2}),('mug','Krus','Mug',41,5400,{'clay':2,'sunflower':1}),('figure','Dyrefigur','Pet figurine',46,10800,{'clay':3,'card':1}),('lamp','Fyrlykt','Lighthouse lamp',48,14400,{'clay':2,'honey':2,'oil':1})]),
]
WORKS+=[
('cannery','Hermetikkjøkkenet','Cannery',27,3400,10800,[('pate','Fiskepaté','Fish pâté',27,3600,{'fish':3,'egg':1}),('terrine','Grønnsaksterrine','Garden terrine',29,4500,{'potato':3,'egg':2}),('gravy','Gryte med saus','Stew in gravy',33,5400,{'stew':1,'kale':1}),
 ('salmonpot','Laksegryte','Salmon pot',39,7200,{'fish':4,'milk':1,'peas':2}),('feast','Festmåltid','Holiday feast',47,10800,{'pumpkinpot':1,'pate':1,'cloudberry':1})]),
('freezer','Isbaren','Ice bar',18,2200,5400,[('icecube','Fjordisbiter','Fjord ice cubes',18,900,{'fish':1,'peas':1}),('berryice','Bæris','Berry ice',21,2700,{'blueberry':2,'honey':1}),('fishice','Fiskeis','Fish ice',24,2700,{'fish':3,'milk':1}),
 ('puppybrew','Hundebrygg','Puppy brew',30,5400,{'oats':3,'chamomile':1,'honey':1}),('catnipbrew','Mynteskum','Catnip foam',34,5400,{'catnip':3,'milk':1})]),
('party','Festkjøkkenet','Party kitchen',51,12000,28800,[('pizza','Hundepizza','Dog pizza',51,5400,{'oats':3,'egg':1,'kale':1}),('sushiroll','Kattesushi','Cat sushi',53,5400,{'ricefield':2,'fish':2}),('pancake','Jordbærpannekaker','Strawberry pancakes',56,4500,{'strawberry':2,'egg':2,'milk':1}),
 ('bento','Turboks','Hiking bento',63,9000,{'ricefield':2,'beet':1,'pate':1}),('towercake','Tårnkake','Tower cake',74,14400,{'cake':1,'strawberry':3,'coco':1})]),
('spa','Spaet','Pet spa',57,18000,43200,[('bubble','Boblebad','Bubble bath',58,3600,{'mint':2,'soap':1}),('mask','Pelsmaske','Coat mask',67,5400,{'coco':1,'honey':2,'lavender':1}),
 ('perfume','Rosenduft','Rose mist',82,7200,{'rose':3,'mineral':1}),('scrub','Ingefærskrubb','Ginger scrub',72,5400,{'ginger':2,'shell':1}),('spaset','Spakurv','Spa basket',86,10800,{'bubble':1,'mask':1,'perfume':1})]),
('atelier','Motehuset','Fashion house',61,24000,57600,[('fleecehat','Alpakkalue','Alpaca hat',61,5400,{'fleece':2}),('poncho','Poncho','Poncho',65,7200,{'fleece':3,'linen':1}),('silkbow','Silkesløyfe','Silk bow',79,5400,{'silk':2}),
 ('gown','Festkappe','Gala cape',85,14400,{'silk':3,'rose':2}),('boots','Potesokker','Paw boots',68,7200,{'fleece':2,'rope':1})]),
('juicebar','Vannbaren','Water bar',69,32000,72000,[('mintwater','Myntevann','Mint water',69,2700,{'mineral':1,'mint':1}),('melonwater','Melonvann','Melon water',76,3600,{'mineral':1,'melon':1}),('gingertea','Ingefærte','Ginger tea',73,3600,{'ginger':1,'honey':1,'mineral':1}),
 ('cocoshake','Kokosshake','Coconut shake',70,5400,{'coco':1,'milk':2}),('goldbroth','Gyllen buljong','Golden broth',97,10800,{'goldwheat':1,'mushroom':2,'mineral':1})]),
('jeweler','Skjellsmia','Shell jeweler',77,45000,86400,[('shelltag','Skjellskilt','Shell tag',77,5400,{'shell':3}),('charm','Lykkepote','Lucky paw charm',81,9000,{'shell':2,'clay':2}),('bellset','Bjellesett','Bell set',87,9000,{'shell':3,'silk':1}),
 ('tiara','Tiara','Tiara',92,14400,{'shell':4,'charm':1}),('trophy','Vandrepokal','Champion trophy',100,21600,{'tiara':1,'goldwheat':2})]),
('goldoven','Gullbakeriet','Golden bakery',96,70000,129600,[('goldbiscuit','Gullkjeks','Golden biscuits',96,7200,{'goldwheat':2,'honey':1}),('goldbread','Gullbrød','Golden loaf',98,9000,{'goldwheat':3,'egg':2}),('mushpie','Sopp-pai','Mushroom pie',99,10800,{'mushroom':2,'goldwheat':1,'milk':1}),
 ('goldfeast','Gullmiddag','Golden dinner',104,21600,{'goldbread':1,'salmonpot':1}),('dreamcake','Drømmekake','Dream cake',110,28800,{'towercake':1,'goldbiscuit':1,'rose':2})]),
]
SPECIAL=[('plank','Planker','Planks'),('nail','Spiker','Nails'),('paint','Maling','Paint')]
# What an animal may ask for. Goods by kind; free ones only take a moment. minutes until the next wish.
WISHES={
 'food':dict(nb='drømmer om hjemmelaget mat',en='dreams of home cooking',need=1,gain=22,wait=2400,dog=['mash','kibble','stew','pumpkinpot','greens'],cat=['mash','catfood','stew','pumpkinpot']),
 'treat':dict(nb='lukter en godbit',en='smells a treat',need=3,gain=10,wait=1800,dog=['biscuit','cookie','muffin','seedbar'],cat=['fishbite','smoothie']),
 'toy':dict(nb='vil leke med noe nytt',en='wants a new toy',need=5,gain=24,wait=3600,dog=['chew','ball','puzzle','rope'],cat=['catnipbag','mouse','ball']),
 'cozy':dict(nb='vil ha det lunt',en='wants something cozy',need=4,gain=20,wait=5400,dog=['blanket','bed','scarf'],cat=['blanket','bed']),
 'cuddle':dict(nb='vil kose',en='wants a cuddle',need=3,gain=12,wait=600,dog=[],cat=[]),
 'play':dict(nb='vil leke',en='wants to play',need=5,gain=14,wait=900,dog=[],cat=[])}
# Daria's plan: one small thing at a time. stat, amount, nb, en, coins, xp, gems, where to look
# new=1: added later. Shelters from before keep their place in the list, see farm.ts.
q=lambda stat,n,nb,en,c,x,g=0,go='',new=0:dict(stat=stat,n=n,nb=nb,en=en,coins=c,xp=x,gems=g,go=go,**({'new':int(new)} if new else {}))
GOALS=[
q('reap:carrot',4,'Høst 4 gulrøtter','Pick 4 carrots',10,6,0,'f0'),
q('make:mash',1,'Lag gulrotmos på fôrkjøkkenet','Make carrot mash in the feed kitchen',15,8,0,'w_pot'),
q('ticket',1,'Send den første pakken til et fosterhjem','Send your first parcel to a foster home',25,10,1,'w_orders'),
q('intake',1,'Ta imot et nytt dyr','Welcome a new animal',20,10,0,'pier'),
q('care',2,'Gi to dyr det de ber om','Give two animals what they ask for',20,10,0,'pet'),
q('dig',1,'Se hva et av dyrene har gravd fram','See what one of the animals has dug up',15,8,0,'finder',1),
q('fill',1,'Fyll fellesskåla','Fill the shared food bowl',20,10,0,'w_dish0'),
q('sow',8,'Så i 8 bed','Plant 8 beds',20,10,0,'f0'),
q('make:kibble',3,'Lag 3 poser tørrfôr','Make 3 bags of kibble',30,12,0,'w_pot'),
q('built:2',1,'Bygg kattehylla','Build the cat shelf',40,15,1,'2'),
q('groom:bath',1,'Bad et skittent dyr','Bathe a dirty animal',30,12,0,'pet'),
q('own:net',1,'Sett ut fiskegarnet','Set out the fishing net',20,10,0,'shop:work'),
q('own:oven',1,'Bygg godbitovnen','Build the treat oven',30,12,0,'shop:work'),
q('make:biscuit',2,'Bak 2 porsjoner hundekjeks','Bake 2 batches of dog biscuits',35,14,0,'w_oven'),
q('guest',1,'Hjelp en besøkende','Help a visitor',30,12,0,'guest'),
q('home',2,'Finn hjem til 2 dyr','Find homes for 2 animals',60,25,1,'pet'),
q('house',1,'Oppgrader hovedhuset til nivå 2','Upgrade the main house to level 2',60,25,1,'h0'),
q('groom:vax',1,'Gi et dyr en vaksine','Give an animal a vaccine',30,12,0,'pet'),
q('beds',6,'Ha 6 bed i kjøkkenhagen','Own 6 garden beds',30,12,0,'shop:work'),
q('quick',3,'Gjør 3 hasteoppgaver','Finish 3 quick tasks',45,18,0,'tasks',1),
q('ticket',4,'Send 4 pakker','Send 4 parcels',50,20,0,'w_orders'),
q('built:3',1,'Bygg et hunderom til','Build another dog room',60,25,1,'3'),
q('make:catfood',3,'Lag 3 porsjoner kattemat','Make 3 cat dinners',50,20,0,'w_pot'),
q('care',8,'Gi dyrene det de ber om, 8 ganger','Give animals what they ask for, 8 times',50,20,0,'pet'),
q('decor',2,'Kjøp 2 pynteting','Buy 2 decorations',40,15,0,'shop:dog'),
q('clear',3,'Rydd 3 steder på øya','Clear 3 spots on the island',50,20,0,'wild'),
q('toys',4,'Ha 4 ulike leker','Own 4 different toys',50,20,0,'shop:toys'),
q('own:toys',1,'Bygg lekebenken','Build the toy bench',50,20,0,'shop:work'),
q('today',3,'Gjør 3 av dagens oppgaver','Finish 3 tasks of the day',50,20,0,'tasks',1),
q('make:catnipbag',2,'Sy 2 kattemynteputer','Sew 2 catnip pillows',55,22,0,'w_toys'),
q('built:5',1,'Bygg et katterom til','Build another cat room',80,30,1,'5'),
q('barn',1,'Gjør lageret større','Make the storage bigger',60,25,1,'w_barn'),
q('groom:tuck',2,'Bre et pledd over 2 som sover','Tuck in 2 sleeping animals',55,22,0,'sleeper',1),
q('reap',60,'Høst 60 råvarer','Harvest 60 crops',70,28,0,'f0'),
q('own:drift',1,'Sett opp drivvedbua','Put up the driftwood rack',50,20,0,'shop:work'),
q('built:6',1,'Bygg vaskerommet','Build the washroom',90,35,0,'6'),
q('make:chew',3,'Lag 3 tyggepinner','Make 3 chew sticks',70,28,0,'w_toys'),
q('built:7',1,'Bygg Darias veterinærstue','Build Daria’s clinic',110,45,2,'7'),
q('ticket',10,'Send 10 pakker','Send 10 parcels',110,45,0,'w_orders'),
q('home',4,'Finn hjem til 4 dyr','Find homes for 4 animals',140,60,1,'pet'),
q('groom:comb',6,'Børst 6 ganger','Brush 6 times',90,36,0,'pet'),
q('dress',1,'Kle på et dyr','Dress an animal',60,24,0,'shop:wear'),
q('event',3,'Ordne opp i 3 hendelser','Sort out 3 surprises',100,40,1,'event'),
q('built:8',1,'Plant snusehagen','Plant the scent garden',130,50,0,'8'),
q('own:box',1,'Sett ut gavekassen','Set out the donation box',70,28,0,'shop:work'),
q('own:soap',1,'Bygg såpekokeriet','Build the soap kitchen',110,45,0,'shop:work'),
q('make:soap',3,'Kok 3 havresåper','Make 3 oat soaps',110,45,0,'w_soap'),
q('make:mouse',2,'Lag 2 ullmus','Make 2 woolly mice',110,45,0,'w_toys'),
q('level',10,'Nå nivå 10 og åpne havna øst','Reach level 10 and open the east harbor',200,80,3,'10'),
q('litter',1,'La det komme et kull i barnestua','Welcome a litter in the nursery',220,90,1,'nest',1),
q('today',12,'Gjør 12 av dagens oppgaver','Finish 12 tasks of the day',220,90,0,'tasks',1),
q('house',2,'Oppgrader hovedhuset til nivå 3','Upgrade the main house to level 3',240,95,2,'h0'),
q('adopted',6,'La familier adoptere 6 dyr','Let families adopt 6 animals',260,105,1,'family'),
q('built:10',1,'Bygg i havna øst','Build in the east harbor',220,90,1,'10'),
q('painted',1,'Mal et bygg i dine egne farger','Paint a building in your own colors',200,80,1,'style',2),
q('own:loom',1,'Bygg vevstua','Build the weaving room',170,70,0,'shop:work'),
q('make:blanket',3,'Vev 3 pledd','Weave 3 blankets',180,75,0,'w_loom'),
q('ferry',1,'Last én hel ferge','Fill one whole ferry',250,100,2,'ferry'),
q('own:hens',1,'Gi de reddede hønene et hjem','Give the rescued hens a home',180,75,0,'shop:work'),
q('make:cookie',4,'Bak 4 gresskarkaker','Bake 4 pumpkin cookies',190,80,0,'w_oven'),
q('stars',1,'Gi en stasjon sin andre stjerne','Give a station its second star',240,95,1,'star',2),
q('care',40,'Gi dyrene det de ber om, 40 ganger','Give animals what they ask for, 40 times',220,90,1,'pet'),
q('own:tea',1,'Bygg urtestua','Build the herb room',220,90,0,'shop:work'),
q('beds',14,'Ha 14 bed i kjøkkenhagen','Own 14 garden beds',220,90,0,'shop:work'),
q('mix',1,'Oppdag en ny blandingsrase','Discover a new cross',300,120,1,'nest',1),
q('home',8,'Finn hjem til 8 dyr','Find homes for 8 animals',320,130,2,'pet'),
q('own:bench',1,'Bygg snekkerboden','Build the carpentry shed',260,105,0,'shop:work'),
q('make:sign',4,'Lag 4 navneskilt','Make 4 name signs',260,105,0,'w_bench'),
q('guest',25,'Hjelp 25 besøkende','Help 25 visitors',280,115,1,'guest'),
q('decor',15,'Kjøp 15 pynteting','Buy 15 decorations',280,115,1,'shop:green'),
q('own:aid',1,'Bygg førstehjelpen','Build the first aid room',320,130,0,'shop:work'),
q('dig',20,'Finn noe hver dag, 20 ganger','Find something each day, 20 times',340,130,0,'finder',1),
q('level',20,'Nå nivå 20 og åpne Sørenga','Reach level 20 and open the south meadow',400,160,4,'20'),
q('clear',15,'Rydd 15 steder på øya','Clear 15 spots on the island',360,145,1,'wild'),
q('twins',1,'Skaff nummer to av en stasjon','Get a second one of any station',400,160,2,'shop:work',2),
q('make:balm',5,'Lag 5 potekremer','Make 5 paw balms',340,140,0,'w_soap'),
q('own:goat',1,'Ta imot de reddede geitene','Welcome the rescued goats',360,145,0,'shop:work'),
q('mix',3,'Oppdag 3 blandingsraser','Discover 3 crosses',420,170,1,'nest',1),
q('ferry',6,'Last 6 hele ferger','Fill 6 whole ferries',420,170,2,'ferry'),
q('make:cake',2,'Bak 2 bursdagskaker','Bake 2 birthday cakes',400,160,1,'w_oven'),
q('tier3',1,'Oppgrader et bygg til trinn 3','Upgrade a building to stage 3',420,170,2,'2'),
q('ticket',60,'Send 60 pakker','Send 60 parcels',480,190,2,'w_orders'),
q('today',50,'Gjør 50 av dagens oppgaver','Finish 50 tasks of the day',500,200,1,'tasks',1),
q('own:sew',1,'Bygg systua','Build the sewing room',460,185,0,'shop:work'),
q('level',30,'Nå nivå 30 og åpne Fjordlia','Reach level 30 and open Fjord hill',600,240,5,'30'),
q('stars',8,'Samle 8 nye stjerner på stasjonene','Earn 8 new stars on your stations',700,280,2,'star',2),
q('make:harness',4,'Sy 4 seler','Sew 4 harnesses',560,220,0,'w_sew'),
q('quick',60,'Gjør 60 hasteoppgaver','Finish 60 quick tasks',560,220,0,'tasks',1),
q('home',20,'Finn hjem til 20 dyr','Find homes for 20 animals',800,320,4,'pet'),
q('own:print',1,'Bygg trykkeriet','Build the print shop',620,250,0,'shop:work'),
q('litter',8,'Ta imot 8 kull','Welcome 8 litters',760,300,1,'nest',1),
q('own:clayshop',1,'Bygg keramikkverkstedet','Build the pottery',680,270,0,'shop:work'),
q('level',40,'Nå nivå 40 og åpne Nordstranda','Reach level 40 and open North beach',900,360,6,'40'),
q('care',400,'Gi dyrene det de ber om, 400 ganger','Give animals what they ask for, 400 times',900,360,4,'pet'),
q('make:lamp',3,'Lag 3 fyrlykter','Make 3 lighthouse lamps',1000,400,2,'w_clayshop'),
q('mix',5,'Oppdag 5 blandingsraser','Discover 5 crosses',1400,560,2,'nest',1),
q('twins',6,'Skaff 6 ekstra stasjoner','Get 6 extra stations',1600,640,3,'shop:work',2),
q('built:50',1,'Bygg fyrtårnet','Build the lighthouse',2000,800,10,'50'),
q('house',5,'Oppgrader hovedhuset til nivå 6','Upgrade the main house to level 6',2000,800,6,'h0'),
q('own:cannery',1,'Bygg hermetikkjøkkenet','Build the cannery',1800,720,0,'shop:work'),
q('dress',40,'Kle på dyrene 40 ganger','Dress animals 40 times',1500,600,3,'shop:wear'),
q('make:pizza',5,'Lag 5 hundepizzaer','Make 5 dog pizzas',1700,680,0,'w_party',1),
q('home',60,'Finn hjem til 60 dyr','Find homes for 60 animals',2400,960,8,'pet'),
q('level',60,'Nå nivå 60','Reach level 60',3000,1200,10,'badges'),
q('stars',30,'Samle 30 nye stjerner på stasjonene','Earn 30 new stars on your stations',3200,1280,3,'star',2),
q('make:bento',6,'Lag 6 turbokser','Make 6 hiking bentos',2600,1040,0,'w_party',1),
q('today',200,'Gjør 200 av dagens oppgaver','Finish 200 tasks of the day',3000,1200,2,'tasks',1),
q('own:freezer',1,'Bygg frysehuset','Build the freezer house',2600,1040,0,'shop:work'),
q('house',7,'Oppgrader hovedhuset til nivå 8','Upgrade the main house to level 8',4000,1600,10,'h0'),
q('own:spa',1,'Bygg dyrespaet','Build the pet spa',3200,1280,0,'shop:work'),
q('event',40,'Ordne opp i 40 hendelser','Sort out 40 surprises',2000,800,3,'event'),
q('make:poncho',5,'Sy 5 ponchoer','Sew 5 ponchos',3800,1500,0,'w_atelier',1),
q('clear',50,'Rydd 50 steder på øya','Clear 50 spots on the island',4200,1680,8,'wild'),
q('ticket',400,'Send 400 pakker','Send 400 parcels',5000,2000,10,'w_orders'),
q('level',80,'Nå nivå 80','Reach level 80',8000,3200,20,'badges'),
q('stars',80,'Samle 80 nye stjerner på stasjonene','Earn 80 new stars on your stations',9000,3600,5,'star',2),
q('make:charm',6,'Lag 6 lykkepoter','Make 6 lucky paw charms',6000,2400,0,'w_jeweler',1),
q('make:perfume',6,'Lag 6 flasker rosenduft','Make 6 bottles of rose mist',7000,2800,0,'w_spa',1),
q('own:jeweler',1,'Bygg gullsmeden','Build the jeweler',6000,2400,0,'shop:work'),
q('house',9,'Oppgrader hovedhuset til nivå 10','Upgrade the main house to level 10',10000,4000,20,'h0'),
q('home',100,'Finn hjem til 100 dyr','Find homes for 100 animals',6000,2400,8,'pet'),
q('make:goldbread',4,'Bak 4 gullbrød','Bake 4 golden loaves',15000,6000,0,'w_goldoven',1),
q('level',100,'Nå nivå 100','Reach level 100',16000,6400,40,'badges'),
q('make:trophy',2,'Lag 2 vandrepokaler','Make 2 champion trophies',20000,8000,0,'w_jeweler',1),
q('house',11,'Bygg det fineste hovedhuset','Build the finest main house',25000,10000,50,'h0'),
q('make:dreamcake',1,'Bak drømmekaka','Bake the dream cake',30000,12000,0,'w_goldoven',1),
q('level',120,'Nå nivå 120','Reach level 120',50000,0,100,'badges'),
]
# Badges in three steps: stat, nb, en, line nb/en with %d, three amounts
b=lambda stat,nb,en,ln,le,*n:dict(stat=stat,nb=nb,en=en,line_nb=ln,line_en=le,n=list(n))
BADGES=[
b('home','Hjemfinner','Matchmaker','Finn hjem til %d dyr','Find homes for %d animals',5,40,150),
b('homecat','Kattevenn','Cat friend','Finn hjem til %d katter','Find homes for %d cats',3,20,75),
b('homedog','Hundevenn','Dog friend','Finn hjem til %d hunder','Find homes for %d dogs',3,20,75),
b('intake','Åpen dør','Open door','Ta imot %d dyr','Welcome %d animals',6,45,160),
b('care','Ser deg','I see you','Gi dyrene det de ber om %d ganger','Give animals what they ask for %d times',30,400,2500),
b('wish:cuddle','Kosekroken','Cuddle corner','Kos %d ganger','Cuddle %d times',15,150,900),
b('groom:comb','Blank pels','Shiny coat','Børst %d ganger','Brush %d times',12,120,700),
b('wish:play','Lekesjef','Head of play','Lek %d ganger','Play %d times',12,120,700),
b('wish:food','Full skål','Full bowl','Server %d måltider','Serve %d meals',10,120,800),
b('wish:toy','Leketøysdag','Toy day','Gi bort %d leker','Give %d toys',5,60,400),
b('wish:cozy','Lunt og godt','Snug','Gi bort %d pledd og senger','Give %d blankets and beds',4,50,300),
b('groom:bath','Badedag','Bath day','Vask %d dyr','Bathe %d animals',4,50,300),
b('wish:treat','Godbitsjef','Treat time','Gi %d godbiter','Give %d treats',6,80,500),
b('reap','Grønne fingre','Green fingers','Høst %d råvarer','Harvest %d crops',100,1500,9000),
b('reap:carrot','Gulrotkongen','Carrot royalty','Høst %d gulrøtter','Harvest %d carrots',50,400,2000),
b('reap:catnip','Mynteekspert','Catnip expert','Høst %d kattemynte','Harvest %d catnip',20,200,900),
b('reap:pumpkin','Gresskartid','Pumpkin time','Høst %d gresskar','Harvest %d pumpkins',10,120,600),
b('reap:lavender','Lilla åker','Purple field','Høst %d lavendel','Harvest %d lavender',10,100,500),
b('reap:cloudberry','Multemyra','Cloudberry bog','Høst %d multer','Harvest %d cloudberries',6,60,300),
b('make','Flittige poter','Busy paws','Lag %d varer','Make %d goods',30,500,3000),
b('make:biscuit','Bakemester','Master baker','Bak %d hundekjeks','Bake %d dog biscuits',10,100,500),
b('make:blanket','Vevmester','Master weaver','Vev %d pledd','Weave %d blankets',5,60,300),
b('make:cake','Hipp hurra','Hip hooray','Bak %d bursdagskaker','Bake %d birthday cakes',2,20,100),
b('make:kit','Trygge hender','Safe hands','Pakk %d førstehjelpsskrin','Pack %d first aid kits',2,20,100),
b('take','Fjordens gaver','Gifts of the fjord','Hent %d ting fra garn, kasser og kuber','Collect %d things from nets, boxes and hives',30,400,2500),
b('take:fish','Garnmester','Net master','Hent %d fisk','Collect %d fish',20,250,1200),
b('take:egg','Hønsevakt','Hen keeper','Hent %d egg','Collect %d eggs',12,150,800),
b('ticket','På veien','On the road','Send %d pakker','Send %d parcels',10,120,700),
b('ferry','Fergemann','Ferry crew','Last %d hele ferger','Fill %d whole ferries',2,20,100),
b('crate','Kassestabler','Crate stacker','Fyll %d kasser','Fill %d crates',12,150,800),
b('guest','God vert','Good host','Hjelp %d besøkende','Help %d visitors',10,120,600),
b('decor','Innredningsglad','Decorator','Kjøp %d pynteting','Buy %d decorations',5,40,150),
b('rare','Skattejeger','Treasure hunter','Skaff %d sjeldne ting','Own %d rare items',1,6,18),
b('beds','Storbonde','Big garden','Ha %d bed','Own %d garden beds',8,18,30),
b('built','Byggmester','Master builder','Reis %d bygg','Put up %d buildings',5,20,44),
b('tier3','Ferdig pusset','Polished','Ha %d bygg på trinn 3','Have %d buildings at stage 3',1,10,30),
b('works','Verkstedsgate','Workshop street','Ha %d verksteder','Own %d workshops',3,7,12),
b('barn','Plass til alt','Room for it all','Utvid lageret %d ganger','Extend the storage %d times',2,8,20),
b('level','Fjordhelt','Fjord hero','Nå nivå %d','Reach level %d',10,25,50),
b('letters','Brevvenn','Pen friend','Les %d brev','Read %d letters',3,25,100),
b('earned','Sparegris','Piggy bank','Tjen %d mynter','Earn %d coins',2000,30000,250000),
b('maps','Verdensvant','Traveler','Ha %d kart','Own %d maps',2,4,6),
b('groom:clip','Dyrefrisør','Pet stylist','Klipp %d pelser','Trim %d coats',4,60,350),
b('groom:nails','Kloklipper','Nail artist','Klipp klør %d ganger','Trim nails %d times',4,60,350),
b('groom:vax','Friske dyr','Healthy friends','Gi %d vaksiner','Give %d vaccines',6,90,450),
b('fill','Aldri tomt','Never empty','Fyll skålene %d ganger','Fill the bowls %d times',10,150,900),
b('event','Alltid klar','Always ready','Ordne opp i %d hendelser','Sort out %d surprises',5,80,500),
b('adopted','Familiekveld','Family matters','La familier adoptere %d dyr','Let families adopt %d animals',5,60,300),
b('dress','Garderobesjef','Head of style','Kle på dyr %d ganger','Dress animals %d times',5,60,300),
b('toys','Lekekassa','Toy box','Ha %d ulike leker','Own %d different toys',4,15,30),
b('clear','Ryddegjengen','Clearing crew','Rydd %d steder på øya','Clear %d spots on the island',8,30,60),
b('house','Drømmehuset','Dream house','Oppgrader hovedhuset %d ganger','Upgrade the main house %d times',2,6,11),
b('gift','Raus venn','Generous friend','Gi venner %d gaver','Give friends %d gifts',3,40,200),
b('named','Navnedag','Name day','Gi %d dyr et nytt navn','Give %d animals a new name',2,20,80),
b('litter','Barnestua','The nursery','Ta imot %d kull','Welcome %d litters',1,12,50),
b('mix','Raseboka','Book of crosses','Oppdag %d blandingsraser','Discover %d crosses',2,12,28),
b('grown','Hvor ble tiden av','They grow up so fast','Følg %d små til de er voksne','See %d little ones grow up',2,20,100),
b('groom:tuck','God natt','Sweet dreams','Bre pledd over %d som sover','Tuck in %d sleeping animals',5,80,500),
b('stars','Fem stjerner','Five-star shelter','Samle %d nye stjerner','Earn %d new stars',5,40,160),
b('twins','Dobbelt opp','Double up','Ha %d ekstra stasjoner','Own %d extra stations',2,12,35),
b('today','Hver dag teller','Every day counts','Gjør %d av dagens oppgaver','Finish %d tasks of the day',12,150,900),
b('quick','Rask i svingene','Quick on your paws','Gjør %d hasteoppgaver','Finish %d quick tasks',20,300,2000),
b('dig','Snusehelten','Super sniffer','Finn noe %d dager','Find something on %d days',7,60,300),
]
# Everyone who may drop by: nb, en, look (skin, hair, clothes)
GUESTS=[('Solveig','Sally'),('Olav','Oliver'),('Ingrid','Iris'),('Magne','Magnus'),('Aisha','Aisha'),('Leif','Leo'),('Tuva','Tessa'),('Minh','Minh'),('Ragnhild','Rose'),('Jonas','Jonah'),('Selma','Selma'),('Anders','Andy'),('Amina','Amina'),('Samuel','Samuel'),('Arne','Arnold'),('Mei','Mei'),('Kenji','Kenji'),('Sunniva','Summer'),('Priya','Priya'),('Bjørn','Ben'),
('Leila','Leila'),('Mateo','Mateo'),('Astrid','Astrid'),('Kwame','Kwame'),('Camila','Camila'),('Tomasz','Tomasz'),('Naomi','Naomi'),('Oskar','Oskar'),('Greta','Greta'),('Omar','Omar'),('Imani','Imani'),('Felix','Felix'),('Freya','Freya'),('Rafael','Rafael'),('Linh','Linh'),('Viktor','Viktor'),('Dalia','Dalia'),('Hugo','Hugo'),('Zofia','Zofia'),('Emre','Emre'),('Vilde','Vilde'),('Kofi','Kofi'),('Ximena','Ximena'),('Stefan','Stefan')]
BEDS=dict(start=4,most=30)
FIXED={'orders':[-3,4,0,3,2],'barn':[-15,5,0,3,3]}
def value(sec):return 1.3*(sec/60)**.62
# What a workshop adds grows with the time it takes and with the level, so new recipes are always worth learning.
def worth():
 v={}
 for k,_,_,_,t in CROPS:v[k]=round(2+value(t))
 for s in SOURCES:v[s[1]]=round(3+value(s[7])*2.2/s[8])
 todo=[r for w in WORKS for r in w[6]]
 while todo:
  r=todo.pop(0)
  if any(i not in v for i in r[5]):todo.append(r);continue
  v[r[0]]=round(sum(v[i]*n for i,n in r[5].items())*1.12+3*(r[4]/60)**.55*(1+r[3]/80))
 return v
def build():
 v=worth();goods={}
 for k,nb,en,l,t in CROPS:goods[k]=dict(nb=nb,en=en,level=l,time=t,value=v[k],kind='crop',cost=max(1,round(v[k]*.3)))
 for s in SOURCES:goods[s[1]]=dict(nb=s[2],en=s[3],level=s[6],time=s[7],value=v[s[1]],kind='raw',**{'from':s[0]})
 for w in WORKS:
  for g,nb,en,l,t,need in w[6]:goods[g]=dict(nb=nb,en=en,level=l,time=t,value=v[g],kind='made',**{'from':w[0]},needs=need)
 import life
 for b in life.BOUGHT:goods[b[0]]=dict(nb=b[1],en=b[2],level=b[3],time=0,value=b[4],kind='bought',cost=b[4],**({'feast':life.FEASTFOOD[b[0]]} if b[0] in life.FEASTFOOD else {}))
 for k,nb,en in SPECIAL:goods[k]=dict(nb=nb,en=en,level=1,time=0,value=20,kind='special')
 posts={}
 for s in SOURCES:posts[s[0]]=dict(nb=s[4],en=s[5],level=s[6],cost=s[11],time=0,gives=s[1],amount=s[8],every=s[7],w=s[9],d=s[10])
 for w in WORKS:posts[w[0]]=dict(nb=w[1],en=w[2],level=w[3],cost=w[4],time=w[5],makes=[r[0] for r in w[6]],w=2,d=2)
 # A second and a third of everything, each at its own level. Prices are days of a steady player's income there.
 for k in list(posts):
  b=posts[k];b['stars']=[star(b['level'],b['time'],i) for i in range(4)]
  for n in(2,3):
   l=b['level']+(COPIES_WORK if 'makes' in b else COPIES_SOURCE)[n-2]
   if l>116 or n==3 and b['level']>60:continue
   c=dict(b);c.update(level=l,of=k,n=n,cost=neat(max(b['cost']*[2.5,5][n-2],income(l)*[1.5,3.5][n-2])),time=int(max(b['time'],[3600,14400][n-2]*(1+l/30))//600*600))
   c['stars']=[star(l,c['time'],i) for i in range(4)];posts[k+str(n)]=c
 return goods,posts
COPIES_WORK=(17,38);COPIES_SOURCE=(11,22)
# Coins a player with three visits a day earns in a day, measured by tools/simulation (income_level_*).
def income(l):return min(9500,1200+130*l)
def neat(c):
 k=10**max(1,len(str(int(c)))-2);return int(round(c/k)*k)
# Two to five stars: [level, coins, seconds]. Each star works faster, the third and the fifth also hold or give more.
def star(l,t,i):
 at=min(118,l+(4,14,28,45)[i])
 return [at,neat(income(at)*(.5,1.4,3.5,8)[i]),int((1800,14400,64800,216000)[i]*(.4+min(1,l/40)*.8)//300*300)]
# Colours a player may paint with: nb, en, colour, the stage or star a house needs first. Number 0 keeps the first coat.
STYLE=dict(
 walls=[['Som ny','Original','',1],['Fløte','Cream','fbeed2',1],['Sjøgrønn','Seafoam','6fb3ad',1],['Rose','Rose','e79d9c',1],['Sol','Sunshine','f1c35c',1],['Salvie','Sage','a3bd84',1],['Himmel','Sky','93c1e2',1],['Lavendel','Lavender','b9a6dc',2],['Kalkhvit','Chalk white','f8f4ea',2],['Midnatt','Midnight','3a5179',3],['Perle','Pearl','efe6e4',4],['Champagne','Champagne','ecd3a0',5]],
 roofs=[['Som ny','Original','',1],['Teglrød','Brick red','c9573f',1],['Skifer','Slate','5a6670',1],['Fjord','Fjord','3d8c93',1],['Skog','Forest','4f7f49',1],['Plomme','Plum','80598a',1],['Honning','Honey','dc9c3b',1],['Rosa','Blush','dd8f98',2],['Natt','Night','31405c',2],['Snø','Snow','f1ede4',3],['Irr','Copper green','86bda9',4],['Gull','Gold','f0b63e',5]],
 kits=[['Hage','Garden'],['Kyst','Seaside'],['Hotell','Grand hotel']],price=[40,10])
# Buildings that help a station: every stage after the first makes it one per cent quicker.
HELP=dict(pot=[11,1],oven=[38,9],toys=[19,2],soap=[6,26],loom=[16,21],tea=[8,24],bench=[15,34],freezer=[46,44],aid=[7,32],cannery=[43,35],sew=[37,12],press=[29,31],print=[36,17],clayshop=[49,39],party=[45,41],spa=[14],atelier=[27],juicebar=[42],jeweler=[33],goldoven=[50],net=[25],drift=[47,10],box=[13,3],hens=[18],hive=[48],goat=[28],clay=[30],shell=[40],alpaca=[23],spring=[22],silk=[20,5])
STAR=dict(speed=[1,.95,.9,.85,.8],slots=[0,0,1,1,2],more=[0,0,1,1,2])
def verify(goods,posts):
 for k,g in goods.items():
  for i,n in g.get('needs',{}).items():assert goods[i]['level']<=g['level'],('needs a later good',k,i)
  if g['kind']=='made':assert posts[g['from']]['level']<=g['level'],k
  assert g['nb'] and g['en']
 for w in WISHES.values():
  for k in w['dog']+w['cat']:assert k in goods,k
 stats={'reap','make','take','ticket','intake','care','sow','home','homecat','homedog','guest','decor','ferry','crate','barn','level','beds','tier3','works','stars','twins','painted','built','rare','letters','earned','maps','event','adopted','fill','named','dress','toys','house','clear','gift','litter','mix','grown','today','dig','quick'}
 for g in GOALS+BADGES:
  a,_,z=g['stat'].partition(':')
  assert a in stats or a in('own','wish','groom','star'),g['stat']
  if a in('reap','make','take'):assert not z or z in goods,z
  if a=='own':assert z in posts,z
  if a=='wish':assert z in WISHES,z
 assert set(HELP)=={k for k,p in posts.items() if 'of' not in p}
 for x in BADGES:assert x['n']==sorted(x['n']) and len(x['n'])==3
if __name__=='__main__':
 goods,posts=build();verify(goods,posts)
 data=dict(goods=goods,posts=posts,wishes=WISHES,goals=GOALS,badges=BADGES,guests=GUESTS,beds=BEDS,fixed=FIXED,star=STAR,help=HELP,style=STYLE)
 dump=lambda v:json.dumps(v,ensure_ascii=False)
 Path('content/goods.json').write_text('{\n'+',\n'.join(dump(k)+': '+dump(v) for k,v in data.items())+'\n}\n')
 Path('server/goods.ts').write_text('const goodsData: any = '+dump(data)+'\n')
 Path('client/domain/goods.gd').write_text('extends RefCounted\n'+''.join('const %s = %s\n'%(k.upper(),dump(x)) for k,x in data.items()))
 made=[g for g in goods.values() if g['kind']=='made']
 print(len(goods),'goods,',len(made),'made in',len(WORKS),'workshops,',len(GOALS),'goals,',len(BADGES)*3,'badge steps')
 print('values',{k:g['value'] for k,g in goods.items()})
