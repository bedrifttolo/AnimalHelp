"""What makes one day different from the next: more events, some with a choice, daily tasks, a theme for each weekday, and litters.
Read by tools/life.py."""
import re
from pathlib import Path
# key, nb, en, line nb, line en, level, seasons, how, coins, xp, bonus [, two choices]
# do:<stat>:<n> is finished by looking after the animals. pick has two answers and none of them is wrong.
pick=lambda nb,en,then_nb,then_en,coins=0,xp=20,bonus='',mood='':dict(nb=nb,en=en,then_nb=then_nb,then_en=then_en,coins=coins,xp=xp,bonus=bonus,mood=mood)
EVENTS=[
('picky','Skålen står urørt','Not touching dinner','Noen snur seg bort fra maten. Mat to dyr for hånd, så kommer matlysten.','Someone turns away from dinner. Feed two animals by hand and the appetite comes back.',4,'wsua','do:groom:feed:2',35,18,''),
('indoors','Innedag','Indoor day','Regnet høljer ned, og alle klatrer på veggene. Lek med tre dyr.','It is pouring down and everyone is climbing the walls. Play with three animals.',4,'sua','do:groom:play:3',40,20,''),
('blizzard','Snøstorm','Blizzard','Ingen tur i dag. Finn fram lekene og hold tre dyr i godt humør.','No walks today. Get the toys out and cheer up three animals.',4,'w','do:groom:play:3',45,20,''),
('photoday','Fotodag','Photo day','Fotografen kommer straks. Gre tre dyr, så er alle fine på bildet.','The photographer is on the way. Brush three animals so everyone looks their best.',5,'wsua','do:groom:comb:3',60,24,''),
('bigorder','Travelt på postkontoret','Busy day at the post office','Tre fosterhjem har ringt samtidig. Send tre pakker.','Three foster homes called at once. Send three parcels.',5,'wsua','do:ticket:3',80,28,''),
('market','Bondens marked','Farmers’ market','Markedet kommer hit i dag. Høst tolv råvarer til boden vår.','The market is coming to us today. Harvest twelve crops for our stall.',5,'sua','do:reap:12',70,26,''),
('openday','Folk i alle kroker','Visitors everywhere','Det ryktes at vi har så fine dyr. Hjelp to besøkende.','Word is out about our lovely animals. Help two visitors.',4,'wsua','do:guest:2',60,24,''),
('stickyburrs','Borrer i pelsen','Burrs everywhere','De fant borrebusken. Tre dyr må ha et bad.','They found the burdock bush. Three animals need a bath.',5,'ua','muddy',40,20,'shampoo'),
('magpie','Tyv i tunet','Thief in the yard','Skjæra stakk av med tre leker. Finn dem igjen.','A magpie ran off with three toys. Find them again.',4,'wsua','tap:3',35,16,''),
('bottle','Flaskepost','Message in a bottle','To flasker har drevet i land. Hva står det?','Two bottles have washed ashore. What do they say?',6,'sua','tap:2',70,22,'gem'),
('wishday','Litt ekstra oppmerksomhet','A little extra attention','Det blåser rundt hushjørnene, og alle vil ha selskap. Gi tre dyr det de ber om.','The wind howls around the corners and everyone wants company. Give three animals what they ask for.',4,'wsua','do:care:3',45,22,''),
('bark','Naboen banker på','The neighbor knocks','«Hundene deres synger halve natta!» Hva gjør vi?','“Your dogs sing half the night!” What do we do?',5,'wsua','pick',0,0,'',
 pick('Gå en lang kveldstur','Take a long evening walk','Alle sovnet før hodet traff puta. Naboen også.','Everyone was asleep in minutes. So was the neighbor.',0,28,'','rest'),
 pick('Be naboen på kaffe','Invite the neighbor for coffee','Naboen dro hjem med hundehår på buksa og et stort smil.','The neighbor left with dog hair on their trousers and a big smile.',60,18,'','trust')),
('bignight','Lyn og torden','Thunder tonight','Det tordner over fjorden, og noen gjemmer seg under senga.','Thunder rolls over the fjord and someone hides under the bed.',4,'sua','pick',0,0,'',
 pick('Samle alle i hovedhuset','Bring everyone to the main house','Tolv poter i én sofa. Det gikk visst fint.','Twelve paws on one sofa. It worked out just fine.',0,26,'','trust'),
 pick('Les høyt til det gir seg','Read aloud until it passes','Etter tre kapitler sov alle.','Three chapters later, everyone was asleep.',0,26,'','rest')),
('bones','Kokken har rester','Leftovers from the chef','Restauranten har kokt kraft. Hva vil dere ha?','The restaurant has been making stock. What would you like?',5,'wsua','pick',0,0,'',
 pick('Kraften','The broth','Kjøkkenet lukter himmelsk. Alle står i døra.','The kitchen smells heavenly. Everyone is at the door.',0,20,'broth'),
 pick('Grønnsakene','The vegetables','En hel kasse. Fôrkjøkkenet jubler.','A whole crate. The feed kitchen cheers.',0,20,'carrot')),
('influencer','Kjendis på døra','Famous visitor','En med mange følgere vil filme dyrene hele dagen.','Someone with a lot of followers wants to film the animals all day.',9,'wsua','pick',0,0,'',
 pick('Ja, én time','Yes, for one hour','Filmen gikk viralt. Gavekassen er full.','The video took off. The donation box is full.',180,24),
 pick('Nei, dyrene hviler','No, the animals are resting','«Det respekterer jeg», sa gjesten og gikk på tærne ut.','“I respect that,” said the guest and tiptoed out.',0,40,'','rest')),
('dusk','En skygge i skumringen','A shadow at dusk','Et skremt dyr følger etter bilen vår, men tør ikke komme nær.','A frightened animal follows our van but keeps its distance.',6,'wsua','pick',0,0,'',
 pick('Sett ut mat og vent','Leave food and wait','Klokka elleve kom det en snute. Eieren er alt på vei.','At eleven o’clock a nose appeared. The owner is on the way.',90,30),
 pick('Sett deg stille på bakken','Sit quietly on the ground','Etter en halvtime la den hodet i fanget ditt. Brikken viste veien hjem.','Half an hour later its head was in your lap. The microchip showed the way home.',40,42)),
('toysgift','En kasse med leker','A box of toys','Barnehagen har samlet inn leker til oss.','The kindergarten has collected toys for us.',6,'wsua','pick',0,0,'',
 pick('Del med nabosenteret','Share with the shelter next door','De sendte et kort med poteavtrykk som takk.','They sent a thank-you card with paw prints.',70,34),
 pick('La alle leke nå','Let everyone play now','Full fest på tunet. En ball mangler fortsatt.','A party in the yard. One ball is still missing.',0,24,'','play')),
('vetstudent','Daria har fått en lærling','Daria has an apprentice','En student vil lære. Hvor skal vi begynne?','A student wants to learn. Where do we begin?',7,'wsua','pick',0,0,'',
 pick('Å roe et nervøst dyr','Calming a nervous animal','Rolig stemme, god tid. Det klarte de fint sammen.','A soft voice and plenty of time. They did beautifully together.',0,36,'','trust'),
 pick('Å legge en myk bandasje','Wrapping a soft bandage','Den første ble litt stor. Den andre satt perfekt.','The first one was a little big. The second was perfect.',50,28)),
('ducklings','Andunger på vei','Ducklings crossing','Åtte dunballer vil over veien akkurat når varebilen skal ut.','Eight balls of fluff want to cross just as the van is leaving.',5,'su','pick',0,0,'',
 pick('Stopp varebilen','Stop the van','Åtte telt, åtte framme. Andemor nikket.','Counted eight, delivered eight. Mother duck nodded.',60,26),
 pick('Led dem til dammen','Lead them to the pond','Du gikk først. Alle fulgte etter på rekke.','You went first. Everyone followed in a line.',30,34)),
('radio','Direkte på radio','Live on the radio','Nærradioen har to minutter til oss. Hvem skal vi snakke om?','Local radio has two minutes for us. Who should we talk about?',8,'wsua','pick',0,0,'',
 pick('De eldre dyrene','The older animals','Tre ringte og spurte etter en rolig venn.','Three people called to ask about a quiet friend.',80,34),
 pick('Alle som hjelper til','Everyone who helps out','Leif spiller opptaket for alle som vil høre på.','Leo plays the recording to anyone who will listen.',140,20)),
('fog','Tåke over fjorden','Fog on the fjord','Ferja finner ikke kaia.','The ferry cannot find the quay.',9,'wa','pick',0,0,'',
 pick('Ring med klokka','Ring the bell','Kapteinen fulgte lyden helt inn. Du får kaffe og spiker.','The captain followed the sound all the way in. You get coffee and nails.',60,24,'nail'),
 pick('Tenn alle lyktene','Light every lantern','Hele brygga glødet. Kapteinen hadde planker til overs.','The whole pier glowed. The captain had planks to spare.',60,24,'plank')),
('moose','Elg i kjøkkenhagen','Moose in the garden','Den spiser salat som om den eier stedet.','It is eating salad as if it owns the place.',10,'sua','pick',0,0,'',
 pick('Vent til den er mett','Wait until it is full','Den gikk, men først poserte den for bilder.','It left, but posed for pictures first.',110,24),
 pick('Lokk den med gulrøtter','Lure it away with carrots','Den fulgte gulroten rett til skogs.','It followed the carrot straight into the forest.',60,34)),
('storage','Loftet skal ryddes','Clearing the attic','Naboen flytter og gir bort materialer.','The neighbor is moving and giving things away.',7,'wsua','pick',0,0,'',
 pick('Ta malingen','Take the paint','Solgul! Den blir fin på lageret.','Sunny yellow! It will look great on the storehouse.',20,20,'paint'),
 pick('Ta plankene','Take the planks','Solide saker. Leif kjenner alt på dem.','Good solid wood. Leo is already admiring it.',20,20,'plank')),
('snowman','Snømannkonkurranse','Snowman contest','Barna i bygda trenger en dommer.','The village children need a judge.',4,'w','pick',0,0,'',
 pick('Den største vinner','The biggest one wins','Tre meter høy, med hundeskål til hatt.','Three meters tall, with a dog bowl for a hat.',60,26),
 pick('Den rareste vinner','The funniest one wins','Den hadde seks bein og bjeffet nesten.','It had six legs and very nearly barked.',30,36)),
('firstwarm','Første varme dag','First warm day','Sola er tilbake. Hva finner vi på?','The sun is back. What shall we do?',4,'s','pick',0,0,'',
 pick('Tur på stranda','A trip to the beach','Sand i pelsen og glade ører hele veien hjem.','Sand in every coat and happy ears all the way home.',0,28,'','play'),
 pick('Piknik på tunet','Picnic in the yard','Pleddet varte i fire minutter. Så satt alle på det.','The blanket lasted four minutes. Then everyone sat on it.',0,28,'','trust')),
('secret','Noen har en hemmelighet','Someone has a secret','To av vennene våre har holdt tett sammen i det siste. Daria tror det kommer små!','Two of our friends have been very close lately. Daria thinks little ones are on the way!',8,'wsua','litter',0,40,''),
('mother','En rund mage på trappa','A round belly at the door','Noen snart-mor trenger et trygt sted, og det haster litt.','A mother-to-be needs a safe place, and rather soon.',8,'wsua','stray',0,45,''),
]
# Tasks of the day. stat, nb, en (with %d), level, how many at that level, one more for every so many levels, most, where to look, picture
TODAY=[('groom:comb','Gre %d dyr','Brush %d animals',2,2,14,6,'pet','u_comb'),('groom:bath','Vask %d dyr','Bathe %d animals',4,1,24,4,'pet','u_soap'),
('groom:play','Lek med %d dyr','Play with %d animals',2,2,12,7,'pet','u_play'),('groom:feed','Mat %d dyr for hånd','Feed %d animals by hand',2,2,14,6,'pet','u_hungry'),
('care','Oppfyll %d ønsker','Grant %d wishes',2,3,6,14,'pet','u_heart'),('ticket','Send %d pakker','Send %d parcels',2,2,9,10,'w_orders','w_orders'),
('guest','Hjelp %d besøkende','Help %d visitors',3,2,14,7,'guest','u_friends'),('reap','Høst %d råvarer','Harvest %d crops',2,10,2,60,'f0','u_basket'),
('sow','Så i %d bed','Plant %d beds',2,6,3,34,'f0','soil'),('make','Lag %d varer','Make %d goods',2,3,6,16,'w_pot','w_pot'),
('fill','Fyll %d fellesskåler','Refill %d shared bowls',2,2,40,4,'w_dish0','w_dish'),('crate','Fyll %d fergekasser','Fill %d ferry crates',10,2,20,6,'ferry','u_ferry'),
('take','Hent %d ting fra garn, kasser og kuber','Collect %d things from nets, boxes and hives',4,3,6,20,'w_net','w_net'),('dress','Kle på %d dyr','Dress %d animals',10,1,30,3,'shop:wear','u_hanger'),
('event','Ordne opp i %d hendelse','Sort out %d surprise',3,1,200,1,'event','u_event'),('groom:tuck','Bre pledd over %d som sover','Tuck in %d sleeping animals',5,1,20,4,'sleeper','g_blanket'),
('groom:nails','Klipp klørne på %d dyr','Trim the nails of %d animals',8,1,40,3,'pet','u_nails'),
('groom:teeth','Børst tennene på %d dyr','Brush the teeth of %d animals',9,1,40,3,'teeth','t_toothbrush'),('groom:exam','Ta helsesjekk av %d dyr','Give %d animals a check-up',12,1,50,2,'exam','t_stetho'),
('groom:pals','La %d dyr leke sammen','Let %d animals play together',4,2,30,8,'pals','u_paw')]
# One theme for each weekday, Monday first. The bonus itself is in the rules.
THEMES=[('Pakkemandag','Parcel Monday','Pakker gir 25 % flere mynter','Parcels pay 25% more coins','w_orders'),
('Spatirsdag','Spa Tuesday','Dobbel erfaring for bad, børsting og klipp','Double experience for baths, brushing and trims','u_soap'),
('Lekeonsdag','Playful Wednesday','Dobbel erfaring for lek','Double experience for playing','y_tennis'),
('Fergetorsdag','Ferry Thursday','Fergekasser gir 25 % flere mynter','Ferry crates pay 25% more coins','u_ferry'),
('Familiefredag','Family Friday','Familier legger igjen 25 % mer','Families leave 25% more','u_family'),
('Kjøkkenlørdag','Kitchen Saturday','Dobbel erfaring for det du henter i verkstedene','Double experience for what you collect in the workshops','w_oven'),
('Skattesøndag','Treasure Sunday','Dobbel sjanse for planker, spiker og maling','Twice the chance of planks, nails and paint','g_plank')]
# Litters. Needs, seconds until birth, seconds with the mother, rest before the next, ages in months.
NEST=dict(level=8,needs=dict(wool=2,oats=4),carry=172800,nurse=172800,rest=1209600,youngest=12,oldest=dict(f=96,m=144),built=16,house=8)
# f, m or - for the two who came together, by story.
SEX='fm-fmfmfmf'+'mf-mffmfmf'+'fm-mmfffmf'+'mf-mffmfmf'
# An app from before round 15 has no drawing of the newest breeds and shows the one that is most like it.
LIKE={'bulldog':'frenchie','boston':'frenchie','greatdane':'doberman','malinois':'shepherd','weimaraner':'labrador','vizsla':'labrador','springer':'spaniel','basset':'beagle','bloodhound':'beagle','jackrussell':'beagle','bullterrier':'boxer','staffie':'boxer','malamute':'husky','shihtzu':'maltese','havanese':'maltese','bichon':'poodle','cairn':'westie','scottie':'schnauzer','airedale':'schnauzer','sheltie':'collie','roughcollie':'collie','bobtail':'newfoundland','afghan':'setter','chowchow':'samoyed','sharpei':'pug','ridgeback':'labrador','leonberger':'golden','pointer':'dalmatian','pekingese':'pomeranian','basenji':'shiba','wolfhound':'greyhound','lagotto':'poodle','lapphund':'buhund','icelandic':'buhund','dunker':'elkhound','tatra':'samoyed','singapura':'abyssinian','bombay':'black','cornish':'devon','selkirk':'british','laperm':'somali','american':'housecat','exotic':'british','mau':'bengal','savannah':'bengal','korat':'russian','van':'turkish','bobtail_cat':'calico','curl':'housecat','lykoi':'black','pixiebob':'housecat','cymric':'manx'}
def roster():
 '''Who the pier brings, in order, and the crosses. The lists live with the pictures; the rules only read them.'''
 look=Path('client/domain/appearance.gd').read_text();made=Path('client/domain/breeds.gd').read_text()
 import json
 names=lambda c:re.findall(r'"(\w+)"',re.search(r'const '+c+r' = \[\n(.*?)\n\]',look,re.S).group(1))
 return dict(dogs=names('DOGS'),cats=names('CATS'),more=dict(dogs=names('MORE_DOGS'),cats=names('MORE_CATS')),like=LIKE,recipes=json.loads(re.search(r'const RECIPES = (.*)',made).group(1)))
def data():
 assert len(SEX)==40 and len(THEMES)==7
 for t in TODAY:assert '%d' in t[1] and '%d' in t[2]
 return dict(today=[dict(stat=t[0],nb=t[1],en=t[2],level=t[3],n=t[4],per=t[5],most=t[6],go=t[7],icon=t[8]) for t in TODAY],
  themes=[dict(nb=t[0],en=t[1],line_nb=t[2],line_en=t[3],icon=t[4]) for t in THEMES],nest=NEST,sex=SEX,roster=roster())
