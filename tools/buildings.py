"""One source for purpose, shape and effect of every level. Writes content, server and client data."""
import json
from pathlib import Path
care=lambda who,need,gain:dict(type='care',who=who,need=need,gain=gain)
place=lambda who,n:dict(type='place',who=who,n=n)
act=lambda game,nb,en:dict(type='activity',game=game,nb=nb,en=en)
one=lambda t,n=1:dict(type=t,n=n)
# Needs 0 health, 1 food, 2 hygiene, 3 trust, 4 rest, 5 activity. Games 0 scent, 1 feather, 2 photo, 3 trail.
R=[
(1,'home','Mottaket. Her får alle nye dyr ro, mat og en lekekrok.','The first stop for every new animal: calm, food and a corner to play in.',[]),
(2,'cabin','Kattene klatrer og leker her. Lek gir dem mer.','Cats climb and play here, and get more out of every game.',[care('cat',5,6)]),
(3,'cabin','Et lunt rom med plass til én hund til.','A snug room with a place for one more dog.',[place('dog',1)]),
(4,'none','Venner kommer innom og hilser på dyrene dine.','Friends drop by here to meet your animals.',[one('social')]),
(5,'cabin','Et rolig rom med plass til én katt til.','A quiet room with a place for one more cat.',[place('cat',1)]),
(6,'cabin','Dyrene bades og børstes her. Pelsstell hjelper mer.','Animals are bathed and brushed here. Grooming helps more.',[care('any',2,8)]),
(7,'cabin','Daria undersøker dyrene her. De blir friskere av hvert besøk.','Daria examines the animals here. Every visit does them more good.',[care('any',0,6)]),
(8,'garden','Hundene snuser i urtene. De får mer ut av leken, og nye oppdrag åpnes.','Dogs sniff their way through the herbs, play better, and open new tasks.',[care('dog',5,6),act(0,'Snus i hagen','Garden sniff')]),
(9,'cabin','Kattene sover høyt oppe her og hviler bedre.','Cats sleep up high here and rest better.',[care('cat',4,6)]),
(10,'cabin','To lune rom til hunder eller katter ved vannet.','Two cozy rooms by the water, for dogs or cats.',[place('any',2)]),
(11,'cabin','Maten til dyrene lages her og metter bedre.','The animals’ meals are cooked here and keep them full longer.',[care('any',1,8)]),
(12,'stage','Dyr som søker hjem, blir fotografert her. Gir nye oppdrag.','Animals looking for a home have their picture taken here. Brings new tasks.',[act(2,'Fine portretter','Pet portraits')]),
(13,'van','Henter dyr som trenger oss. Turene går 15 minutter raskere.','Picks up animals who need us. Rescue trips take 15 minutes less.',[act(3,'Kjør skogsruta','Forest route'),one('trip',15)]),
(14,'cabin','To skjermede plasser til dyr som trenger ro.','Two sheltered places for animals who need peace.',[place('any',2)]),
(15,'cabin','Hjelperne bor her og pakker esker til fosterhjem.','The helpers live here and pack boxes for foster homes.',[act(0,'Pakk en fostereske','Pack a foster box')]),
(16,'cabin','Mødre med små og bestevenner bor trygt sammen her.','Mothers, little ones and best friends stay safely together here.',[care('pair',3,8)]),
(17,'none','Holder øye med dyrene som bor i fosterhjem.','Keeps an eye on the animals staying in foster homes.',[one('foster')]),
(18,'yard','Hundene løper fritt her og får mer mosjon.','Dogs run free here and get more exercise.',[care('dog',5,6)]),
(19,'shelter','Leker lages og prøves av dem som kan det best: dyrene.','Toys are made here and tested by the experts: the animals.',[act(0,'Finn gjemte leker','Find hidden toys')]),
(20,'yard','Tre plasser i små hus på enga.','Three places in little houses on the meadow.',[place('any',3)]),
(21,'cabin','Gamle dyr har ramper og myke senger her og hviler bedre.','Older animals have ramps and soft beds here, and rest better.',[care('senior',4,10)]),
(22,'tunnel','Kattene lister seg over tunet i sin egen tunnel.','Cats sneak across the yard in a tunnel of their own.',[act(1,'Lek i tunnelen','Tunnel play')]),
(23,'cabin','Hundene lærer med lek og godbiter og blir tryggere.','Dogs learn with games and treats, and grow braver.',[care('dog',3,6)]),
(24,'cabin','Dyr som har vært skadet, trener seg friske her.','Animals who have been hurt get their strength back here.',[care('recovery',0,10)]),
(25,'dock','Hundene bader her om sommeren, og familier kommer for å se.','Dogs swim here in summer, and families come to watch.',[act(3,'Vis vei på åpen dag','Guide the open day')]),
(26,'cabin','Klipp og føn for alle pelser. Stell hjelper enda mer.','A trim and blow-dry for every coat. Grooming helps even more.',[care('any',2,6)]),
(27,'cabin','Familier overnatter her og blir kjent med dyret sitt. De kommer oftere.','Families stay the night here to get to know their animal. They come more often.',[one('visit',300)]),
(28,'trail','Hundene følger spor mellom trærne. Gir nye oppdrag.','Dogs follow a trail between the trees. Brings new tasks.',[act(0,'Følg søksløypa','Search trail')]),
(29,'glass','Varme senger under glass når det er kaldt. Alle hviler bedre.','Warm beds under glass when it’s cold. Everyone rests better.',[care('any',4,6)]),
(30,'garden','Tre plasser i små hytter mot skogen.','Three places in little cabins by the woods.',[place('any',3)]),
(31,'garden','Dufter, lyder og myke stier for dyr som ser dårlig.','Scents, sounds and soft paths for animals who can’t see well.',[act(0,'Finn duftsporet','Find the scent')]),
(32,'van','Daria kjører ut til dyr som ikke kan komme hit.','Daria drives out to animals who can’t come to us.',[care('any',0,4)]),
(33,'trail','Turen går hit når hundene vil se langt.','This is where the walk goes when dogs want a view.',[act(3,'Gå til utsikten','Lookout walk')]),
(34,'shelter','Tørt og godt å leke her når det regner.','A dry spot to play in when it rains.',[act(1,'Lek i regnet','Rainy play')]),
(35,'dock','Båter fra andre dyresentre legger til her. Gir én partnerplass til.','Boats from other shelters dock here. Gives one more partner place.',[one('partner')]),
(36,'cabin','Vi leser høyt for dyrene. Rolige stemmer gjør dem trygge.','We read aloud to the animals. Calm voices help them feel safe.',[care('any',3,5)]),
(37,'cabin','Alle får et halsbånd i sin farge her.','Everyone gets a collar in their own color here.',[one('collar')]),
(38,'cabin','Kattene velger selv hvem de vil sitte hos. De som får hjem, gir mer omdømme.','Cats pick whose lap to sit on. Those who find a home earn more reputation.',[one('catrep')]),
(39,'yard','To skjermede plasser for dyr som bor sammen.','Two sheltered places for animals who live together.',[place('any',2)]),
(40,'dock','Lange turer i sanda for hunder med mye energi.','Long walks in the sand for dogs with energy to spare.',[act(3,'Gå kyststien','Coastal path')]),
(41,'cabin','Tepper og senger til nye dyr. Velkomstpakken koster 10 mindre.','Blankets and beds for new arrivals. Welcome packs cost 10 coins less.',[one('pack',10)]),
(42,'yard','Lave hinder og ramper, så alle dyr kan leke.','Low jumps and ramps, so every animal can play.',[care('senior',5,10)]),
(43,'cabin','Barn lærer å møte dyr på en god måte her.','Children learn how to meet animals kindly here.',[act(2,'Ta klassebildet','Class photo')]),
(44,'trail','Rolige kveldsturer for dyr som er redde om dagen.','Quiet evening walks for animals who are shy by day.',[act(0,'Snus i skumringen','Twilight sniff')]),
(45,'stage','Dyrene viser hva de kan, og nye familier ser på.','The animals show off their tricks to families looking for a friend.',[act(2,'Fang festivalen','Festival photo')]),
(46,'shelter','Hjelperne spiser her og rekker to oppdrag til for dyrene.','The helpers eat here and have time for two more animal tasks.',[one('pool',2)]),
(47,'dock','Redningsbåten. Turene etter dyr går 10 minutter raskere.','Home of the rescue boat. Rescue trips take 10 minutes less.',[act(3,'Seil øyruta','Island route'),one('trip',10)]),
(48,'garden','Tre plasser med hage og utsikt.','Three places with a garden and a view.',[place('any',3)]),
(49,'wall','Bilder av alle som har fått et hjem. Brev gir mer omdømme.','Pictures of everyone who found a home. Letters earn more reputation.',[one('mail')]),
(50,'tower','Lyset viser dyr på bortveier hit. Flere kommer til brygga.','The light guides lost animals here. They reach the pier more often.',[one('mastery'),one('arrive',20)]),
]
rows=[dict(id=i,shape=s,nb=nb,en=en,effects=e) for i,s,nb,en,e in R]
text=json.dumps(rows,ensure_ascii=False)
Path('content/buildings.json').write_text('[\n'+',\n'.join(json.dumps(r,ensure_ascii=False) for r in rows)+'\n]\n')
Path('server/buildings.ts').write_text('const buildings: any[] = '+text+'\n')
Path('client/domain/buildings.gd').write_text('extends RefCounted\nconst ALL=[\n'+',\n'.join(' '+json.dumps(r,ensure_ascii=False) for r in rows)+'\n]\n')
