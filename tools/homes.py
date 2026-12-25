"""One source for the families: names, work, homes, households, days and small habits, in English, Norwegian and Polish.
A visitor is put together from these, so nobody turns up twice, and every line says something that matters for an animal.
Writes client/domain/homes_data.gd, server/homes_data.ts and the Polish rows in content/polish.json."""
import json
from pathlib import Path
# First names from many places. The same in every language.
SHE='Marta Ingrid Aisha Solveig Priya Zofia Mei Camila Leila Astrid Hanna Naomi Fatima Elsa Lucia Yuki Ewa Amara Greta Sofia Nadia Tuva Rosa Imani Freya Linh Olga Selma Beatriz Kaja Anya Dalia Signe Chiara Zara Maren Ida Hye-jin Paulina Noor Vilde Teresa Akua Lotte Ximena Agnes Ritu Birgit Salma Halina Eira Joana Kirsten Mina Adaeze Wanda Ines Runa Tamar Alma'.split()
HE='Jonas Tomasz Omar Bjorn Kenji Mateo Samuel Piotr Arjun Leif Daniel Kwame Emil Ravi Luca Minh Stefan Yusuf Oskar Diego Henrik Marek Idris Felix Hassan Anton Trygve Wei Rafael Jakub Tariq Sven Pablo Elias Kofi Viktor Arne Dmitri Hugo Tobias Bao Krzysztof Magnus Andre Farid Isak Jun-ho Nils Emre Carlos Ola Adil Ragnar Tiago Marcin Theo Simen Ibrahim Einar Kacper'.split()
FAMILY='Solberg Nowak Okafor Lindqvist Haddad Moreau Berg Tanaka Silva Kowalski Nguyen Rossi Larsen Mensah Kaya Holm Garcia Zielinska Ahmadi Dahl Petrov Kimura Lunde Costa Wojcik Sharma Haugen Diallo Fischer Moen Rahimi Virtanen Santos Aas Chowdhury Lewandowski Strand Abebe Marino Vik Chen Eide Popescu Brandt Karim Sorensen Mazur Oliveira Foss Yilmaz'.split()
# Which figures wear which kind of name. s: grey hair, for those who have stopped working.
LOOKS={'she':[0,2,4,6,8,10,12,15,17,18,20,22,24,26,28,30,32,34,36,38,40,42],'he':[1,3,7,9,11,13,14,16,19,21,23,25,27,29,31,33,35,37,39,41,43],'old':[]}
# English, Norwegian, Polish, hours at home (0 to 100), old enough to have stopped working
WORK=[
('Baking bread by the harbour, home by noon','Baker brød nede ved havna, hjemme til lunsj','Praca w piekarni w porcie, w domu od południa',62,0),
('Drawing picture books at the kitchen table','Tegner bildebøker ved kjøkkenbordet','Rysowanie książek dla dzieci przy kuchennym stole',88,0),
('Driving the night bus, asleep until lunch','Kjører nattbussen og sover til lunsj','Praca w nocnym autobusie, sen do południa',45,0),
('Teaching maths at the school on the hill','Underviser i matte på skolen oppe i bakken','Uczenie matematyki w szkole na wzgórzu',40,0),
('Running a law office in town, long days','Driver advokatkontor i byen, lange dager','Kancelaria prawna w mieście, długie dni',12,0),
('Retired from the fishing boat','Har gått i land etter et liv på fiskebåt','Emerytura po latach na kutrze',92,1),
('Repairing bicycles in the garage at home','Reparerer sykler i garasjen hjemme','Naprawa rowerów w garażu przy domu',84,0),
('Nursing at the hospital, days and nights in turn','Sykepleier med både dag- og nattvakter','Pielęgniarstwo w szpitalu, dyżury dzienne i nocne',35,0),
('Growing tomatoes in three greenhouses','Dyrker tomater i tre drivhus','Uprawa pomidorów w trzech szklarniach',74,0),
('Flying cargo planes, away half the week','Flyr fraktfly, borte halve uka','Latanie samolotami towarowymi, pół tygodnia poza domem',10,0),
('Writing crime novels, always at home','Skriver krim, alltid hjemme','Pisanie kryminałów, zawsze w domu',94,0),
('Looking after the lighthouse','Passer fyret','Opieka nad latarnią morską',90,0),
('Selling flats, evenings and weekends too','Selger leiligheter, også kvelder og helger','Sprzedaż mieszkań, także wieczorami i w weekendy',18,0),
('Building wooden boats in the shed','Bygger trebåter i naustet','Budowanie drewnianych łodzi w szopie',70,0),
('Playing the cello in the city orchestra','Spiller cello i byorkesteret','Gra na wiolonczeli w orkiestrze miejskiej',52,0),
('Delivering the post on foot, done by two','Går med posten, ferdig klokka to','Roznoszenie poczty pieszo, koniec o drugiej',58,0),
('Retired teacher with plenty of time','Pensjonert lærer med god tid','Emerytura po pracy w szkole i mnóstwo czasu',95,1),
('Cooking at a restaurant, late evenings','Kokk på restaurant, sene kvelder','Praca w kuchni restauracji, późne wieczory',38,0),
('Guiding hikers in the mountains','Guider folk i fjellet','Prowadzenie wycieczek w góry',42,0),
('Coding games from the spare room','Lager dataspill fra gjesterommet','Tworzenie gier w pokoju gościnnym',90,0),
('Studying to be a vet, exams in spring','Studerer til veterinær, eksamen til våren','Studia weterynaryjne, egzaminy wiosną',48,0),
('Shearing sheep and keeping bees','Klipper sauer og holder bier','Strzyżenie owiec i hodowla pszczół',72,0),
('Running a shoe chain with eleven shops','Eier en skokjede med elleve butikker','Sieć jedenastu sklepów z butami',14,0),
('Painting houses all summer, resting all winter','Maler hus hele sommeren og hviler om vinteren','Malowanie domów latem, odpoczynek zimą',50,0),
('Sewing costumes for the theatre at home','Syr teaterkostymer hjemme','Szycie kostiumów teatralnych w domu',86,0),
('Coaching the junior football team','Trener juniorlaget i fotball','Trenowanie młodych piłkarzy',46,0),
('Fixing wind turbines far out at sea','Reparerer vindmøller langt til havs','Naprawa wiatraków daleko na morzu',16,0),
('Serving coffee in a café where animals may come in','Serverer kaffe på en kafé der dyr får være med','Kawiarnia, do której wolno wchodzić ze zwierzętami',76,0),
('Retired gardener who still gets up at five','Pensjonert gartner som fortsatt står opp klokka fem','Emerytura po latach w ogrodach, pobudka o piątej',93,1),
('Mending clocks in a very quiet workshop','Reparerer klokker i et svært stille verksted','Naprawa zegarów w bardzo cichym warsztacie',80,0),
]
# garden or yard, how quiet it is
HOME=[
('A small flat on the third floor','En liten leilighet i tredje etasje','Małe mieszkanie na trzecim piętrze',0,55),
('A yellow house with a fenced garden','Et gult hus med inngjerdet hage','Żółty dom z ogrodzonym ogrodem',1,65),
('A farm with a stream and a barn','En gård med bekk og låve','Gospodarstwo ze strumieniem i stodołą',1,70),
('A flat above a busy square','En leilighet over et travelt torg','Mieszkanie nad ruchliwym placem',0,18),
('A cabin at the edge of the forest','En hytte i skogkanten','Domek na skraju lasu',1,92),
('A houseboat with a sunny deck','En husbåt med solrikt dekk','Barka mieszkalna ze słonecznym pokładem',0,60),
('A terraced house with a cat flap','Et rekkehus med katteluke','Szeregowiec z klapką dla kota',1,55),
('A penthouse with white carpets','En toppleilighet med hvite tepper','Apartament na ostatnim piętrze z białymi dywanami',0,60),
('A ground floor flat by the park','En leilighet på bakkeplan ved parken','Mieszkanie na parterze przy parku',0,45),
('An old villa with squeaky stairs','En gammel villa med knirkete trapp','Stara willa ze skrzypiącymi schodami',1,72),
('A red cottage by the sea','Et rødt hus ved sjøen','Czerwony domek nad morzem',1,82),
('A loft next to the railway','Et loft ved jernbanen','Poddasze przy torach kolejowych',0,12),
]
# children, other animals, how many people (1 alone, 2 a couple, 3 a family)
WITH=[
('Living alone','Bor alene','Mieszkanie w pojedynkę',0,0,1),
('Living alone, with friends round every Friday','Bor alene, med venner på besøk hver fredag','Mieszkanie w pojedynkę, przyjaciele co piątek',0,0,1),
('A calm old cat at home already','Har en rolig gammel katt hjemme','W domu jest już spokojny stary kot',0,1,1),
('Two of us, no children','Vi er to, uten barn','Nas dwoje, bez dzieci',0,0,2),
('Two of us and a friendly labrador','Vi er to og en snill labrador','Nas dwoje i przyjazny labrador',0,1,2),
('Two of us, grandchildren every weekend','Vi er to, med barnebarn hver helg','Nas dwoje, wnuki w każdy weekend',1,0,2),
('Twins of seven who have saved up for a bed','Tvillinger på sju som har spart til en seng','Siedmioletnie bliźnięta, które zebrały na posłanie',1,0,3),
('A teenager who has read every book about animals','En tenåring som har lest alle bøker om dyr','Nastolatek, który przeczytał wszystkie książki o zwierzętach',0,0,3),
('Three children and a rabbit','Tre barn og en kanin','Troje dzieci i królik',1,1,3),
('A baby and a grandmother in the same house','En baby og en bestemor i samme hus','Niemowlę i babcia w jednym domu',1,0,3),
]
# how active the day is, how much they know about animals, which kind they hope for
DAY=[
('Running ten kilometres every morning, looking for a partner','Løper en mil hver morgen og ønsker selskap','Dziesięć kilometrów biegu co rano, potrzebne towarzystwo',95,45,'dog'),
('Hoping for a warm friend on the sofa','Ønsker seg en varm venn i sofaen','Marzenie o ciepłym przyjacielu na kanapie',12,50,'any'),
('Out in the woods every weekend, tent and all','Ute i skogen hver helg, med telt og alt','Każdy weekend w lesie, z namiotem',88,62,'dog'),
('A window seat is ready, with a blanket','Vindusplassen er klar, med teppe på','Miejsce przy oknie już czeka, z kocykiem',22,58,'cat'),
('Short walks morning and evening, slowly','Korte turer morgen og kveld, i rolig tempo','Krótkie spacery rano i wieczorem, bez pośpiechu',38,66,'dog'),
('First animal ever, and full of questions','Aldri hatt dyr før og full av spørsmål','Pierwsze zwierzę w życiu i mnóstwo pytań',50,8,'any'),
('Grew up with animals and knows the signs','Vokste opp med dyr og kjenner tegnene','Dzieciństwo wśród zwierząt i dobra znajomość sygnałów',55,95,'any'),
('Building climbing shelves along every wall','Bygger klatrehyller langs alle vegger','Półki do wspinaczki na każdej ścianie',68,74,'cat'),
('Hiding treats around the house as a game','Gjemmer godbiter rundt i huset som en lek','Zabawa w szukanie smakołyków po całym domu',60,78,'any'),
('Looking for somebody to show off at parties','Ønsker seg noen å vise fram på fester','Ktoś, kim można się pochwalić na przyjęciach',58,10,'any'),
('Evenings with a book and the radio on low','Kvelder med bok og lav radio','Wieczory z książką i cichym radiem',15,64,'any'),
('Practising agility jumps in the yard','Trener hopp og hinder i gården','Skoki przez przeszkody na podwórku',90,86,'dog'),
('Wants an easy one who manages alone all day','Ønsker en enkel en som klarer seg alene hele dagen','Ktoś łatwy, kto cały dzień poradzi sobie bez nas',30,14,'cat'),
('Has cared for old animals before','Har tatt vare på gamle dyr før','Doświadczenie w opiece nad starszymi zwierzętami',26,96,'any'),
('Swimming in the lake from May to October','Bader i vannet fra mai til oktober','Kąpiele w jeziorze od maja do października',80,55,'dog'),
('A laser pointer and two feather wands are bought already','Har alt kjøpt lyspeker og to fjærstenger','Wskaźnik świetlny i dwie wędki z piórkami już kupione',66,52,'cat'),
]
HABIT=[
('Sings to the houseplants','Synger for stueplantene','Śpiewa roślinom doniczkowym'),
('Never without a biscuit in the pocket','Har alltid en kjeks i lomma','Zawsze z ciasteczkiem w kieszeni'),
('Laughs loudly at small jokes','Ler høyt av små vitser','Śmieje się głośno z drobnych żartów'),
('Has knitted a blanket for the visit','Har strikket et teppe til besøket','Na wizytę przygotowany własnoręczny kocyk'),
('Arrived on a tandem bicycle','Kom på tandemsykkel','Przyjazd na tandemie'),
('Writes everything down in a green notebook','Skriver alt ned i en grønn notatbok','Notuje wszystko w zielonym zeszycie'),
('Speaks very softly','Snakker svært lavt','Mówi bardzo cicho'),
('Checked the time twice while we talked','Så på klokka to ganger mens vi snakket','Podczas rozmowy dwa razy zerka na zegarek'),
('Asked about food before anything else','Spurte om maten før alt annet','Najpierw pyta o jedzenie'),
('Collects lost gloves','Samler på bortkomne votter','Zbiera zgubione rękawiczki'),
('Has already cleared a corner by the stove','Har alt ryddet en krok ved ovnen','Kącik przy piecu już uprzątnięty'),
('Tells the same story twice, and it is a good one','Forteller den samme historien to ganger, og den er god','Dwa razy opowiada tę samą historię, i to dobrą'),
('Brought homemade soup for the whole shelter','Hadde med hjemmelaget suppe til hele hjemmet','Domowa zupa dla całego schroniska'),
('Sat down on the floor at once','Satte seg rett ned på gulvet','Od razu siada na podłodze'),
('Wore white trousers and regretted it','Hadde hvite bukser og angret på det','Białe spodnie, wybór pożałowany'),
('Knows the name of every bird outside','Kan navnet på alle fuglene ute','Zna nazwę każdego ptaka za oknem'),
('Plays the accordion, but not before ten','Spiller trekkspill, men ikke før klokka ti','Gra na akordeonie, ale nigdy przed dziesiątą'),
('Has a car full of tennis balls','Har bilen full av tennisballer','Samochód pełen piłek tenisowych'),
('Cried a little at the pictures on the wall','Gråt en liten skvett av bildene på veggen','Mała łza na widok zdjęć na ścianie'),
('Showed us 41 photos of the garden','Viste oss 41 bilder av hagen','Pokazuje 41 zdjęć ogrodu'),
('Took the day off to come here','Tok fri fra jobben for å komme','Specjalnie dzień wolny na tę wizytę'),
('Talks about animals as if they were furniture','Snakker om dyr som om de var møbler','Mówi o zwierzętach jak o meblach'),
('Waited patiently until the nap was over','Ventet tålmodig til dyret hadde sovet ut','Cierpliwie czeka, aż skończy się drzemka'),
('Has practised brushing on a teddy bear','Har øvd på å børste en bamse','Ćwiczenia ze szczotką na pluszowym misiu'),
('Knows three card tricks','Kan tre korttriks','Zna trzy sztuczki karciane'),
('Always takes the stairs','Tar alltid trappa','Zawsze wybiera schody'),
('Bakes cinnamon buns on Sundays','Baker kanelboller på søndager','W niedziele piecze bułeczki cynamonowe'),
('Won a rowing race in 1987','Vant et roløp i 1987','Zwycięstwo w regatach w 1987 roku'),
('Has a very soft jacket','Har en veldig myk jakke','Ma bardzo miękką kurtkę'),
('Asked if the animal likes jazz','Spurte om dyret liker jazz','Pyta, czy zwierzę lubi jazz'),
]
# What speaks for and against a home. The server decides, the client shows these words.
WHY={
'pace+':('Same love of moving about','Like glad i å bevege seg','Taka sama chęć do ruchu'),
'pace-':('Very different energy','Svært ulikt tempo','Zupełnie inne tempo dnia'),
'home+':('Somebody is at home most of the day','Noen er hjemme det meste av dagen','Ktoś jest w domu przez większość dnia'),
'home-':('Alone for many hours a day','Mange timer alene hver dag','Wiele godzin dziennie w samotności'),
'kids+':('Loves children','Er glad i barn','Uwielbia dzieci'),
'kids-':('Finds lively children too much','Synes livlige barn blir for mye','Żywe dzieci bywają zbyt męczące'),
'pets+':('Enjoys other animals','Trives med andre dyr','Lubi inne zwierzęta'),
'pets-':('Would rather be the only animal','Vil helst være eneste dyr','Woli być jedynym zwierzęciem'),
'yard+':('A garden to explore','En hage å utforske','Ogród do odkrywania'),
'yard-':('Little room to explore','Lite plass å utforske','Mało miejsca do odkrywania'),
'calm+':('Peace and quiet','Ro og fred','Cisza i spokój'),
'calm-':('Too much noise around the house','For mye støy rundt huset','Zbyt głośna okolica'),
'skill+':('Knows a lot about animals','Kan mye om dyr','Duża wiedza o zwierzętach'),
'skill-':('A young one needs somebody with practice','En ung en trenger noen med erfaring','Młode zwierzę potrzebuje kogoś z doświadczeniem'),
'kind+':('Exactly the kind they dream of','Akkurat den typen de drømmer om','Dokładnie taki gatunek, o jakim marzą'),
'kind-':('Had really hoped for another kind','Hadde egentlig håpet på en annen type','W sumie nadzieja była na inny gatunek'),
}
def row(r,*keys):return dict(en=r[0],nb=r[1],**dict(zip(keys,r[3:])))
def build():
 people={p['id'] for p in json.loads(Path('content/people.json').read_text())}
 raw={p['id']:p for p in json.loads(Path('content/people.json').read_text())}
 looks={k:[n for n in v if 'p%02d'%n in people] for k,v in LOOKS.items()}
 looks['old']=[n for v in('she','he') for n in looks[v] if raw['p%02d'%n].get('age')=='senior']
 looks['oldshe']=[n for n in looks['old'] if n in looks['she']];looks['oldhe']=[n for n in looks['old'] if n in looks['he']];del looks['old']
 for k in('she','he'):looks[k]=[n for n in looks[k] if raw['p%02d'%n].get('age')!='senior']
 assert all(looks.values()),looks
 return dict(she=SHE,he=HE,family=FAMILY,looks=looks,work=[row(r,'home','old') for r in WORK],home=[row(r,'yard','calm') for r in HOME],
  **{'with':[row(r,'kids','pets','n') for r in WITH]},day=[row(r,'pace','skill','likes') for r in DAY],habit=[row(r) for r in HABIT],why={k:row(r) for k,r in WHY.items()})
if __name__=='__main__':
 d=build();text=json.dumps(d,ensure_ascii=False)
 assert len(set(SHE+HE))==len(SHE)+len(HE)
 # The server only needs the numbers.
 slim=json.loads(text)
 for k in('work','home','with','day'):
  for r in slim[k]:del r['en'],r['nb']
 for k in('she','he','family','habit'):slim[k]=len(slim[k])
 del slim['why']
 Path('server/homes_data.ts').write_text('const homesData: any = '+json.dumps(slim)+';\n')
 Path('client/domain/homes_data.gd').write_text('extends RefCounted\n# Written by tools/homes.py.\n'+''.join('const %s = %s\n'%(k.upper(),json.dumps(v,ensure_ascii=False)) for k,v in d.items()))
 p=Path('content/polish.json');rows=json.loads(p.read_text());have={(r[0],r[1]):r for r in rows}
 for r in WORK+HOME+WITH+DAY+HABIT+list(WHY.values()):
  if(r[0],r[1]) in have:have[(r[0],r[1])][2]=r[2]
  else:rows.append(list(r[:3]))
 p.write_text('[\n'+',\n'.join(json.dumps(r,ensure_ascii=False) for r in rows)+'\n]\n')
 print('homes',len(SHE)+len(HE),'names,',len(WORK)*len(HOME)*len(WITH)*len(DAY),'lives')
