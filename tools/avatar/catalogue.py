"""The whole wardrobe: which shapes there are, what is printed on them, what they are called and what they cost.
Read by tools/robe.py. A piece is a shape with a print, a kind of cloth and two colours the player may change.
In the lists: 'paw' a picture on the chest, '*paw' scattered all over, '=plaid' a pattern, '_plaid' only at the lower edge,
'^paw' large on the back, 'w:woof' words, '#galaxy' a picture in its own colours, '~velvet' another cloth, '-' plain,
'@silver' another metal. '!' after it: only for diamonds. '+xmas' after it: only while that feast lasts."""
import json,re,struct
from functools import lru_cache
from pathlib import Path
from random import Random
from shapes import S,cover
COLOURS=dict(cream='f7eedd',sand='d2bc96',brown='92603a',umber='584536',ink='303a4a',grey='69707b',brick='b8503d',red='cf4249',pink='eeaabd',orange='e08c45',yellow='f2c65a',green='76a15c',pine='3f7355',teal='4f9896',blue='4a83b4',royal='3c5a9e',purple='7862a6',orchid='a866a0',
 white='fbfbfa',black='1f1d22',coal='3a3b42',silver='c9ccd1',navy='1f2c4d',sky='a9cde6',mint='bfe0cc',sage='9db592',olive='6f7440',forest='24523f',petrol='26646b',aqua='45aca8',lime='b2cc5c',lemon='f8e59a',peach='f7c4a2',coral='ee8070',crimson='b32a34',wine='762c3c',rose='d56f8a',blush='f1d3d6',fuchsia='d9528c',lilac='cfc1e4',lavender='a598cc',violet='5c468c',plum='4b2a52',rust='ab5732',caramel='bd8950',cocoa='4a2f22',beige='e2d0b0',gold='cfa54a',denim='5c7fa8',indigo='34496b',ice='9dbbd6')
AT={k:i for i,k in enumerate(COLOURS)};DARK='black coal ink navy cocoa umber wine plum forest petrol indigo'.split()
FABRIC=dict(cotton=0,knit=1,rib=2,denim=3,corduroy=4,leather=5,nylon=6,fleece=7,satin=8,sequins=9,velvet=10,tulle=11,rubber=12)
FEAST=dict(xmas='christmas',new='newyear',love='valentine',lunar='lunar',easter='easter',may='may',mid='midsummer',day='animals',spook='halloween',fall='harvest')
METAL=dict(gold='dcb25c',silver='d6dade',rose='e0a088',black='3a3a40')
# ------------------------------------------------------------------ prints: nb, en, pl, its colour, grounds it looks good on
PR={}
def prints(text):
 for l in text.strip().split('\n'):k,nb,en,pl,b,a=[x.strip() for x in l.split('|')];PR[k]=(nb,en,pl,b,a.split())
prints('''paw|Pote|Paw|Łapka|cream|teal coral navy pink olive
heart|Hjerte|Heart|Serce|red|cream blush navy ice
star|Stjerne|Star|Gwiazda|yellow|navy crimson violet petrol
bone|Kjøttbein|Bone|Kość|yellow|blue red pine coal
cat|Katt|Cat|Kot|orange|mint navy cream lilac
dog|Hund|Dog|Pies|brown|sky yellow teal peach
bunny|Kanin|Bunny|Królik|pink|lilac sage sky
fox|Rev|Fox|Lis|orange|forest cream teal
bear|Bjørn|Bear|Miś|caramel|mint red cream
panda|Panda|Panda|Panda|green|pink mint yellow
frog|Frosk|Frog|Żaba|green|yellow lilac cream
owl|Ugle|Owl|Sowa|caramel|plum petrol peach
penguin|Pingvin|Penguin|Pingwin|orange|sky aqua ice
hedgehog|Pinnsvin|Hedgehog|Jeż|brown|sage peach lemon
turtle|Skilpadde|Turtle|Żółw|green|peach aqua sand
fish|Fisk|Fish|Rybka|orange|aqua navy sky
bird|Fugl|Bird|Ptaszek|blue|lemon blush cream
mouse|Mus|Mouse|Myszka|silver|rose mint lavender
horse|Hest|Horse|Koń|brown|sage cream denim
unicorn|Enhjørning|Unicorn|Jednorożec|lilac|pink aqua violet
dino|Dinosaur|Dinosaur|Dinozaur|green|orange lemon navy
snake|Slange|Snake|Wąż|lime|plum black coral
butterfly|Sommerfugl|Butterfly|Motyl|orange|lilac sage navy
bee|Bie|Bee|Pszczoła|yellow|sky sage coral
ladybird|Marihøne|Ladybird|Biedronka|red|mint lemon sky
flower|Blomst|Flower|Kwiat|pink|forest cream denim
daisy|Prestekrage|Daisy|Stokrotka|yellow|denim pink sage
tulip|Tulipan|Tulip|Tulipan|red|cream lemon sky
sunflower|Solsikke|Sunflower|Słonecznik|yellow|denim forest cream
leaf|Blad|Leaf|Liść|green|cream sand petrol
palm|Palme|Palm|Palma|green|peach coral cream
mushroom|Fluesopp|Mushroom|Muchomor|red|sage forest sand
cactus|Kaktus|Cactus|Kaktus|green|peach blush sand
tree|Grantre|Fir tree|Choinka|pine|crimson cream sky
strawberry|Jordbær|Strawberry|Truskawka|red|blush mint cream
cherry|Kirsebær|Cherry|Wisienka|crimson|cream pink mint
lemon|Sitron|Lemon|Cytryna|yellow|sky mint white
melon|Vannmelon|Watermelon|Arbuz|coral|mint pink lemon
avocado|Avokado|Avocado|Awokado|brown|peach sage cream
donut|Smultring|Doughnut|Pączek|pink|sky lemon mint
icecream|Is|Ice cream|Lody|pink|mint sky lemon
pizza|Pizza|Pizza|Pizza|red|navy yellow mint
cupcake|Cupcake|Cupcake|Babeczka|pink|aqua lilac lemon
snowflake|Snøfnugg|Snowflake|Płatek śniegu|cream|blue crimson navy
moon|Måne|Moon|Księżyc|yellow|navy violet plum
sun|Sol|Sun|Słońce|yellow|sky coral petrol
cloud|Sky|Cloud|Chmurka|white|sky lavender blush
bolt|Lyn|Lightning|Błyskawica|yellow|black royal crimson
drop|Dråpe|Drop|Kropla|blue|cream lemon mint
planet|Planet|Planet|Planeta|orange|navy violet black
rocket|Rakett|Rocket|Rakieta|red|navy sky yellow
crown|Krone|Crown|Korona|yellow|violet crimson black
anchor|Anker|Anchor|Kotwica|navy|cream red sky
mountain|Fjell|Mountain|Góra|petrol|peach sage cream
wave|Bølge|Wave|Fala|blue|cream peach lemon
house|Hus|House|Domek|red|sage sky cream
camper|Bobil|Camper van|Kamper|teal|peach lemon cream
note|Note|Music note|Nuta|black|yellow pink aqua
guitar|Gitar|Guitar|Gitara|orange|petrol cream black
camera|Kamera|Camera|Aparat|coal|yellow mint peach
ball|Fotball|Football|Piłka|white|green royal red
tennis|Tennisball|Tennis ball|Piłka tenisowa|lime|navy white coral
smile|Smil|Smiley|Uśmiech|yellow|black blue pink
peace|Fred|Peace|Pokój|coral|lemon mint cream
rainbow|Regnbue|Rainbow|Tęcza|coral|sky white lilac
pumpkin|Gresskar|Pumpkin|Dynia|orange|black plum forest
ghost|Spøkelse|Ghost|Duszek|lilac|black violet orange
snowman|Snømann|Snowman|Bałwan|orange|blue crimson pine
gift|Gave|Present|Prezent|crimson|pine cream navy
egg|Påskeegg|Easter egg|Pisanka|purple|lemon mint lilac
candy|Drops|Sweet|Cukierek|red|mint pink white
clover|Firkløver|Clover|Koniczyna|green|cream lemon pine
cross|Førstehjelp|First aid|Pierwsza pomoc|red|white mint sky
feather|Fjær|Feather|Piórko|aqua|cream peach plum
kite|Drage|Kite|Latawiec|coral|sky mint lemon
bowtie|Sløyfe|Bow|Kokarda|red|blush cream sky
whale|Hval|Whale|Wieloryb|royal|sky peach mint
llama|Lama|Llama|Lama|coral|teal lemon rose
stripes|Striper|Stripes|Paski|cream|navy red green teal pink
thinstripes|Tynne striper|Fine stripes|Cienkie paski|navy|cream white sky blush
widestripes|Brede striper|Wide stripes|Szerokie pasy|cream|orange petrol crimson royal
pinstripes|Nålestriper|Pinstripes|Prążki|silver|navy coal wine
vstripes|Loddrette striper|Upright stripes|Pionowe paski|white|sky pink mint
sailor|Matros|Sailor|Marynarski|navy|white cream
trio|Tre striper|Triple stripes|Potrójne paski|cream|petrol wine olive
gingham|Smårutet|Gingham|Krateczka|white|red blue pink green
plaid|Rutete|Plaid|Krata|cream|brick pine royal
tartan|Skotskrutet|Tartan|Szkocka krata|crimson|forest navy wine
windowpane|Vindusruter|Window check|Okienna krata|cream|umber grey petrol
checker|Sjakkrutet|Checkerboard|Szachownica|white|black lilac mint
argyle|Harlekin|Argyle|Romby|cream|wine petrol olive
zigzag|Sikksakk|Zigzag|Zygzak|white|coral teal purple
chevron|Pilstriper|Chevron|Jodełka|cream|rust navy sage
waves|Bølger|Waves|Fale|sky|navy petrol peach
scales|Skjell|Scales|Łuski|mint|petrol purple aqua
houndstooth|Hanefot|Houndstooth|Pepitka|white|black wine umber
diamonds|Ruter|Diamonds|Karo|cream|red royal plum
triangles|Trekanter|Triangles|Trójkąty|yellow|petrol violet coral
honeycomb|Bikake|Honeycomb|Plaster miodu|brown|yellow gold
bricks|Murstein|Bricks|Cegiełki|cream|brick grey
grid|Rutenett|Grid|Siatka|sky|white blush lemon
camo|Kamuflasje|Camouflage|Moro|sage|olive forest sand
cow|Ku|Cow|Krowa|black|white cream blush
cowtwo|Flekker|Patches|Łaty|brown|cream beige
zebra|Sebra|Zebra|Zebra|black|white pink lime
tiger|Tiger|Tiger|Tygrys|black|orange gold white
leopard|Leopard|Leopard|Panterka|caramel|beige sand pink
dots|Prikker|Dots|Kropeczki|white|red navy pink pine
bigdots|Store prikker|Big dots|Grochy|cream|coral teal violet
confetti|Konfetti|Confetti|Konfetti|yellow|pink aqua violet
starry|Stjernedryss|Starlight|Gwiezdny pył|yellow|navy plum petrol
splash|Malingsprut|Paint splash|Plamy farby|coral|white denim lemon
nordic|Nordisk strikk|Nordic knit|Wzór norweski|cream|crimson navy pine
fairisle|Mønsterstrikk|Fair Isle|Wzór z Fair Isle|cream|petrol wine umber
x_rainbow|Regnbuestriper|Rainbow stripes|Tęczowe pasy|cream|cream
x_pastel|Pastellregnbue|Pastel rainbow|Pastelowa tęcza|white|white
x_galaxy|Galakse|Galaxy|Galaktyka|violet|navy
x_aurora|Nordlys|Northern lights|Zorza polarna|mint|navy
x_tiedye|Batikk|Tie-dye|Tie-dye|yellow|pink
x_sunset|Solnedgang|Sunset|Zachód słońca|peach|coral
x_ocean|Hav|Ocean|Ocean|sky|petrol
x_marble|Marmor|Marble|Marmur|silver|white
x_meadow|Blomstereng|Wild flowers|Łąka|cream|cream
x_spooky|Skummel natt|Spooky night|Straszna noc|orange|violet''')
WORD={'woof':('Woof','orange','navy cream'),'meow':('Meow','pink','black mint'),'rescue':('Rescue','white','crimson petrol'),'paw_club':('Paw Club','yellow','royal forest'),'hello':('Hello','coral','cream sky'),'adopt_love':('Adopt Love','rose','cream plum'),'be_kind':('Be Kind','aqua','white navy'),'good_dog':('Good Dog','brown','lemon sage'),'cat_nap':('Cat Nap','lavender','plum cream'),'vet_team':('Vet Team','teal','white navy'),'happy':('Happy','yellow','pink blue'),'07':('07','white','royal'),'23':('23','yellow','crimson'),'99':('99','white','violet'),'10':('10','cream','pine')}
CLOTHS=dict(denim=('Denim','Denim','Dżins','denim cream'),corduroy=('Kordfløyel','Corduroy','Sztruks','caramel beige'),leather=('Skinn','Leather','Skóra','black coal'),satin=('Sateng','Satin','Satyna','rose blush'),sequins=('Paljetter','Sequins','Cekiny','silver white'),velvet=('Fløyel','Velvet','Aksamit','wine plum'),tulle=('Tyll','Tulle','Tiul','blush white'),fleece=('Fleece','Fleece','Polar','sage cream'),knit=('Strikk','Knitted','Dzianina','petrol cream'),rib=('Ribbestrikk','Ribbed','Prążkowana dzianina','coral cream'),rubber=('Lakk','Glossy','Lakier','red white'),nylon=('Vindtett','Windproof','Wiatroszczelna','lime black'),cotton=('Bomull','Cotton','Bawełna','white cream'))
METALS=dict(gold=('Gull','Gold','Złoto'),silver=('Sølv','Silver','Srebro'),rose=('Rosegull','Rose gold','Różowe złoto'),black=('Svart','Black','Czerń'))
# ------------------------------------------------------------------ shapes: slot, rank 0-100, share of the price, cloth, names, variants
SH={}
def shapes(slot,share,text):
 for l in text.strip().split('\n'):
  k,rank,fab,nb,en,pl,v=[x.strip() for x in l.split('|')];SH[k]=dict(slot=slot,share=share,rank=int(rank),fabric=fab,names=(nb,en,pl),variants=v.split())
shapes('top',.55,'''tee|0|cotton|T-skjorte|T-shirt|Koszulka|- cat dog bunny fox bear panda frog owl penguin hedgehog turtle dino unicorn mouse llama whale bee butterfly mushroom cactus strawberry melon donut icecream pizza sun moon planet rocket smile peace rainbow wave mountain guitar camera w:woof w:meow w:rescue w:adopt_love w:be_kind w:good_dog w:hello =stripes =widestripes =dots #tiedye! #galaxy! pumpkin+spook tree+xmas egg+easter heart+love bone+day
loosetee|8|cotton|Oversize T-skjorte|Oversized T-shirt|Koszulka oversize|- w:cat_nap w:paw_club w:happy bolt snake anchor camper crown *lemon *palm #sunset! ghost+spook
longsleeve|5|cotton|Langermet trøye|Long-sleeved top|Bluzka z długim rękawem|- =sailor =thinstripes =trio =leopard flower ladybird *cherry *heart
raglan|14|cotton|Baseballtrøye|Raglan top|Bluzka raglanowa|- ball tennis bolt w:23 cat
vneck|10|cotton|T-skjorte med V-hals|V-neck T-shirt|Koszulka w serek|- =pinstripes ~satin *daisy
polo|18|cotton|Pikéskjorte|Polo shirt|Koszulka polo|- =widestripes =argyle *whale
shirt|16|cotton|Skjorte|Shirt|Koszula|- =gingham =tartan =pinstripes =windowpane ~denim ~corduroy ~satin *bee *leaf =houndstooth
camp|22|cotton|Feriesjorte|Holiday shirt|Koszula wakacyjna|*palm *flower *melon *cactus *sunflower *turtle *avocado #sunset!
blouse|20|cotton|Bluse|Blouse|Bluzka|- *cherry *tulip =dots ~satin ~velvet #meadow!
puff|26|cotton|Bluse med puffermer|Puff-sleeve blouse|Bluzka z bufkami|- =gingham *strawberry *bowtie ~satin
tank|6|cotton|Singlet|Tank top|Top|- wave sun palm w:10 =rib
vest|12|rib|Ribbet topp|Ribbed vest top|Prążkowany top|- =widestripes ~sequins!
sweater|24|knit|Strikkegenser|Knitted jumper|Sweter|- =fairisle =zigzag =checker *star bear cat fox heart =cow #pastel! snowman+xmas snowflake+xmas gift+xmas heart+love
vsweater|34|knit|V-genser|V-neck jumper|Sweter w serek|- =argyle =trio ~velvet
turtle|30|rib|Høyhalser|Polo neck|Golf|- =stripes ~sequins! ~velvet
hoodie|28|cotton|Hettegenser|Hoodie|Bluza z kapturem|- cat dog panda frog w:woof w:meow w:rescue =camo =tiger ~fleece #tiedye! #aurora! pumpkin+spook
sweatshirt|20|cotton|Collegegenser|Sweatshirt|Bluza|- fox bunny owl horse w:paw_club w:be_kind w:vet_team =checker =splash #marble!
jersey|32|nylon|Fotballdrakt|Football shirt|Koszulka piłkarska|w:07 w:10 w:23 =vstripes =diamonds w:99
basket|36|nylon|Basketdrakt|Basketball shirt|Koszulka do kosza|w:23 w:99 w:07 bolt
scrubs|15|cotton|Klinikkskjorte|Clinic top|Bluza kliniczna|- *paw *bone *cat *cross
wrap|38|cotton|Omslagsbluse|Wrap top|Bluzka kopertowa|- =leopard *butterfly ~satin
peplum|42|cotton|Bluse med skjørtekant|Peplum top|Bluzka z baskinką|- =dots ~velvet ~satin
tunic|40|cotton|Tunika|Tunic|Tunika|- _nordic *feather #meadow!
ruffle|44|satin|Volangbluse|Ruffled blouse|Bluzka z falbankami|- =pinstripes ~tulle!
kimono|54|satin|Kimonobluse|Kimono top|Kimono|- *cherry *flower =waves #sunset! *cloud+lunar
knitvest|33|knit|Strikkevest|Knitted vest|Kamizelka z dzianiny|- =argyle =fairisle =checker
henley|13|rib|Knappetrøye|Henley top|Koszulka henley|- =stripes ~fleece
cowl|46|satin|Topp med fall|Draped top|Top z lejącym dekoltem|- ~velvet ~sequins!''')
shapes('top',.95,'''teedress|11|cotton|T-skjortekjole|T-shirt dress|Sukienka T-shirt|- =stripes cat w:happy #tiedye!
sundress|17|cotton|Sommerkjole|Sundress|Sukienka letnia|*daisy *lemon =gingham *sunflower *melon #meadow!
skater|25|cotton|Svingkjole|Skater dress|Rozkloszowana sukienka|- =bigdots =tartan ~velvet *star
gown|70|satin|Ballkjole|Ball gown|Suknia balowa|- ~velvet ~sequins! #galaxy! #aurora!
shirtdress|29|cotton|Skjortekjole|Shirt dress|Sukienka koszulowa|- =gingham =pinstripes ~denim
princess|78|satin|Prinsessekjole|Princess dress|Suknia księżniczki|- ~tulle ~velvet #pastel! *star!
pinafore|23|corduroy|Selekjole|Pinafore dress|Sukienka na szelkach|- ~denim =plaid mushroom
sweaterdress|37|knit|Strikkekjole|Jumper dress|Dzianinowa sukienka|- =nordic =stripes =zigzag
maxi|45|cotton|Fotsid kjole|Maxi dress|Sukienka maxi|*palm *flower =waves #ocean! #sunset!
tutudress|58|tulle|Ballettkjole|Ballet dress|Sukienka baletowa|- star! ~sequins! *heart+love
bunad|50|cotton|Festdrakt med forkle|Folk costume|Strój ludowy|- _nordic _fairisle -+may
robe|35|fleece|Badekåpe|Bathrobe|Szlafrok|- *cloud *duck =stripes
partydress|62|sequins|Festkjole|Party dress|Sukienka na przyjęcie|-! ~velvet ~satin -+new
jumpsuit|48|cotton|Buksedrakt|Jumpsuit|Kombinezon|- =dots ~satin ~velvet
boiler|31|cotton|Kjeledress|Boiler suit|Kombinezon roboczy|- ~denim paw =camo
playsuit|21|cotton|Kort buksedrakt|Playsuit|Krótki kombinezon|- *lemon =gingham *cactus
onesie|41|fleece|Kosedrakt|Onesie|Kombinezon piżamowy|- =cow =leopard =tiger *moon #pastel! *tree+xmas
skisuit|56|nylon|Skidress|Ski suit|Kombinezon narciarski|- =bigdots #aurora! =chevron''')
shapes('over',.80,'''denim|12|denim|Olajakke|Denim jacket|Kurtka dżinsowa|- ^paw ^flower ^sun ^cat
bomber|27|satin|Bomberjakke|Bomber jacket|Kurtka bomberka|- ^fox ^planet ~velvet #galaxy!
puffer|22|nylon|Dunjakke|Puffer jacket|Kurtka puchowa|- =widestripes =camo ~satin #sunset!
rain|8|rubber|Regnjakke|Raincoat|Płaszcz przeciwdeszczowy|- =dots *drop *cloud *duck
blazer|33|cotton|Blazer|Blazer|Marynarka|- =pinstripes =houndstooth ~velvet ~sequins!
coat|38|cotton|Ullfrakk|Wool coat|Wełniany płaszcz|- =windowpane =houndstooth =plaid
parka|26|cotton|Parkas|Parka|Parka|- =camo ~corduroy ^bear
biker|36|leather|Skinnjakke|Biker jacket|Skórzana kurtka|- ^bolt ^snake ^dino ~velvet
fleece|14|fleece|Fleecejakke|Fleece jacket|Kurtka polarowa|- =nordic =checker =cow
cardigan|10|knit|Strikkejakke|Cardigan|Kardigan|- =fairisle *heart =diamonds *daisy
openhoodie|16|cotton|Hettejakke|Zip hoodie|Rozpinana bluza|- ^cat ^dog =tiger =splash
puffvest|20|nylon|Dunvest|Puffer vest|Kamizelka puchowa|- =chevron ~corduroy
varsity|29|cotton|Collegejakke|Varsity jacket|Kurtka uniwersytecka|- ^paw ^star ^unicorn
labcoat|24|cotton|Legefrakk|Doctor's coat|Fartuch lekarski|- *paw =thinstripes
poncho|31|knit|Poncho|Poncho|Ponczo|- =zigzag _nordic *llama =fairisle
track|18|nylon|Treningsjakke|Track jacket|Bluza dresowa|- ^wave =zigzag ~velvet
denimvest|17|denim|Olavest|Denim vest|Kamizelka dżinsowa|- ^peace ^butterfly
waistcoat|34|cotton|Vest|Waistcoat|Kamizelka|- =pinstripes =tartan ~satin -+may
longcardigan|28|knit|Lang strikkejakke|Long cardigan|Długi kardigan|- =checker =plaid *leaf
tail|72|satin|Snippkjole|Tailcoat|Frak|- ~velvet ~sequins! *star!''')
shapes('low',.50,'''slim|4|denim|Smale bukser|Slim trousers|Wąskie spodnie|- ~leather ~cotton =pinstripes
straight|2|denim|Rette bukser|Straight trousers|Proste spodnie|- ~corduroy =plaid ~velvet =cow
wide|14|cotton|Vide bukser|Wide trousers|Szerokie spodnie|- ~denim =pinstripes ~satin *flower #tiedye!
flared|24|denim|Slengbukser|Flared trousers|Dzwony|- ~velvet =zigzag *daisy ~sequins!
joggers|6|cotton|Joggebukser|Joggers|Joggery|- =camo *paw ~velvet #galaxy!
cargo|20|cotton|Lommebukser|Cargo trousers|Bojówki|- =camo ~denim
rolled|12|denim|Oppbrettede jeans|Rolled jeans|Podwinięte dżinsy|- =gingham ~corduroy
shorts|3|cotton|Kortbukser|Shorts|Szorty|- ~denim =gingham *palm *turtle *lemon
longshorts|9|cotton|Knebukser|Long shorts|Długie szorty|- ~denim =plaid *wave
bike|16|nylon|Sykkelbukser|Cycling shorts|Spodenki kolarskie|- =leopard #sunset!
leggings|8|cotton|Tights|Leggings|Legginsy|- =zebra *cat *star =scales #galaxy! #aurora!
balloon|32|satin|Ballongbukser|Harem trousers|Szarawary|- *feather ~velvet
culottes|28|cotton|Skjørtebukser|Culottes|Spodnie kuloty|- =dots ~satin
sweats|7|fleece|Kosebukser|Lounge trousers|Spodnie dresowe|- *moon *bone =plaid
dungaree|18|denim|Snekkerbukser|Dungarees|Ogrodniczki|- ~corduroy =cow *strawberry
dungshorts|22|denim|Kort snekkerbukse|Dungaree shorts|Krótkie ogrodniczki|- ~corduroy *flower
ripped|15|denim|Slitte jeans|Ripped jeans|Dżinsy z dziurami|- =splash
sidestripe|11|nylon|Bukser med sidestripe|Side-stripe trousers|Spodnie z lampasem|- ~velvet
sportshorts|5|nylon|Sportsshorts|Sports shorts|Spodenki sportowe|- =vstripes *bolt
chaps|40|leather|Cowboybukser|Cowboy trousers|Spodnie kowbojskie|- =cow''')
shapes('low',.48,'''aline|5|cotton|Klokkeskjørt|A-line skirt|Rozkloszowana spódnica|- =gingham *cherry ~corduroy =tartan
pleated|13|cotton|Foldeskjørt|Pleated skirt|Plisowana spódnica|- =tartan =houndstooth ~satin =sailor
mini|10|denim|Kort skjørt|Short skirt|Krótka spódnica|- ~corduroy =plaid ~leather
midi|21|satin|Midiskjørt|Midi skirt|Spódnica midi|- *flower =leopard ~velvet
longskirt|19|cotton|Langskjørt|Maxi skirt|Długa spódnica|- *sunflower =waves #meadow!
tutu|46|tulle|Tyllskjørt|Tutu|Tiulowa spódnica|- *star! ~sequins! *snowflake+xmas
pencil|30|cotton|Blyantskjørt|Pencil skirt|Ołówkowa spódnica|- =pinstripes ~leather
tiered|26|cotton|Volangskjørt|Tiered skirt|Spódnica z falbanami|- =bigdots *tulip #tiedye!
wrapskirt|23|cotton|Omslagsskjørt|Wrap skirt|Spódnica kopertowa|- *palm =chevron
dungdress|17|denim|Selesskjørt|Dungaree skirt|Spódnica ogrodniczka|- ~corduroy *mushroom
denimskirt|9|denim|Olaskjørt|Denim skirt|Dżinsowa spódnica|- *heart *star
bubble|52|satin|Ballongskjørt|Bubble skirt|Spódnica bombka|- =dots ~velvet
highlow|60|satin|Skjørt med slep|High-low skirt|Spódnica asymetryczna|- ~velvet #sunset! ~tulle''')
shapes('shoe',.38,'''sneaker|2|cotton|Joggesko|Trainers|Trampki|- ~leather =checker ~denim =leopard #rainbow! ~sequins!
hightop|10|cotton|Høye joggesko|High-tops|Wysokie trampki|- ~leather *star =plaid #galaxy!
runner|6|nylon|Løpesko|Running shoes|Buty do biegania|- =zigzag =camo #sunset!
slipon|4|cotton|Slip-on|Slip-ons|Wsuwane tenisówki|- =checker *cat =stripes
ankleboot|16|leather|Støvletter|Ankle boots|Botki|- ~velvet =leopard
rubber|3|rubber|Gummistøvler|Wellies|Kalosze|- *duck *frog =dots *flower
hiking|12|leather|Turstøvler|Hiking boots|Buty trekkingowe|- =plaid ~velvet
combat|20|leather|Snørestøvler|Lace-up boots|Glany|- *flower ~rubber
loafer|18|leather|Loafers|Loafers|Mokasyny|- ~velvet =houndstooth
ballet|8|satin|Ballerinasko|Ballet flats|Balerinki|- =dots ~velvet ~sequins!
maryjane|14|rubber|Spensko|Mary Janes|Buty z paskiem|- ~velvet *cherry
sandal|5|leather|Sandaler|Sandals|Sandały|- ~satin =zebra
slipper|1|fleece|Tøfler|Slippers|Kapcie|- =plaid *heart
bunnyslipper|24|fleece|Kanintøfler|Bunny slippers|Kapcie króliczki|- ~velvet
pawslipper|26|fleece|Potetøfler|Paw slippers|Kapcie łapki|- =leopard =cow
cowboy|34|leather|Cowboystøvler|Cowboy boots|Buty kowbojskie|- *star =cow ~sequins!
furboot|22|velvet|Fôrede støvler|Furry boots|Futrzane buty|- =nordic ~leather
skate|28|cotton|Skatesko|Skate shoes|Buty do deskorolki|- =checker *bolt
football|30|nylon|Fotballsko|Football boots|Korki|- =tiger
clog|32|leather|Tresko|Clogs|Drewniaki|- *flower
flipflop|7|rubber|Klipp-klapper|Flip-flops|Japonki|- =waves
rollers|48|leather|Rulleskøyter|Roller skates|Wrotki|- #pastel! *star
snowboot|25|nylon|Vinterstøvler|Snow boots|Śniegowce|- =plaid *snowflake+xmas
kneeboot|42|leather|Høye støvler|Knee boots|Kozaki|- ~velvet ~rubber
platform|38|cotton|Platåsko|Platform shoes|Buty na platformie|- ~sequins! ~rubber
barefoot|15|cotton|Barbeint med ankelkjede|Barefoot with anklet|Boso z łańcuszkiem|-
lightup|56|nylon|Lysende sko|Light-up shoes|Świecące buty|-! #rainbow!''')
shapes('sock',.16,'''anklesock|2|cotton|Ankelsokker|Ankle socks|Stopki|- =stripes *paw *heart =dots
sock|6|cotton|Sokker|Socks|Skarpetki|- =stripes *cat *avocado *pizza *donut =checker #rainbow! *tree+xmas
kneesock|16|rib|Knestrømper|Knee socks|Podkolanówki|- =trio =argyle *bone =widestripes *candy+xmas
overknee|30|rib|Lange strømper|Long socks|Zakolanówki|- =stripes =nordic #rainbow!
tights|10|cotton|Strømpebukse|Tights|Rajstopy|- =dots *star =stripes *flower ~tulle *pumpkin+spook
legwarmer|24|knit|Leggvarmere|Leg warmers|Getry|- =stripes =fairisle ~fleece''')
shapes('hat',.36,'''cap|2|cotton|Caps|Cap|Czapka z daszkiem|- *paw ~denim =camo ~velvet w:woof
capback|8|cotton|Bakvendt caps|Backwards cap|Czapka tyłem|- ~corduroy =tiger
trucker|12|cotton|Truckercaps|Trucker cap|Czapka trucker|- =plaid
beanie|4|knit|Strikkelue|Beanie|Czapka beanie|- =stripes =nordic ~velvet
bobble|6|knit|Dusklue|Pom-pom hat|Czapka z pomponem|- =zigzag *heart =fairisle
slouch|14|knit|Slapp lue|Slouchy beanie|Luźna czapka|- ~sequins!
catbeanie|18|knit|Kattelue|Cat beanie|Czapka z uszami kota|- =leopard =tiger
paws_beanie|20|fleece|Bjørnelue|Bear beanie|Czapka miś|- =cow
bucket|10|cotton|Bøttehatt|Bucket hat|Czapka rybacka|- *daisy =cow ~denim *frog
sunhat|16|knit|Solhatt|Sun hat|Kapelusz słoneczny|- =gingham *sunflower
fedora|34|cotton|Filthatt|Fedora|Fedora|- =houndstooth
cowboyhat|36|leather|Cowboyhatt|Cowboy hat|Kapelusz kowbojski|- =cow ~sequins!
panama|26|knit|Panamahatt|Panama hat|Kapelusz panama|- =waves
boater|22|knit|Båthatt|Boater|Kanotier|- =stripes
bowler|44|cotton|Skalk|Bowler hat|Melonik|- ~velvet
tophat2|58|satin|Flosshatt med bånd|Silk top hat|Cylinder ze wstążką|- ~velvet *star!
fisher|13|cotton|Fiskehatt|Fishing hat|Kapelusz wędkarski|- *fish
detective|52|cotton|Detektivhatt|Detective hat|Czapka detektywa|- =plaid
safari|30|cotton|Safarihjelm|Safari helmet|Kask korkowy|- =zebra
headscarf|1|cotton|Hodeplagg|Headscarf|Chusta na głowę|*flower ~satin =dots
turban|15|cotton|Turban|Turban|Turban|- ~satin ~velvet
durag|19|satin|Durag|Durag|Durag|- ~velvet =camo
headband|3|cotton|Hårbøyle|Headband|Opaska|- ~velvet =gingham
sweatband|5|fleece|Svettebånd|Sweatband|Opaska sportowa|- =stripes
bandana|9|cotton|Hodebandana|Bandana headband|Bandana na głowę|- *paw =dots
bowband|11|satin|Bøyle med sløyfe|Bow headband|Opaska z kokardą|- ~velvet =dots
knotband|13|cotton|Knutebånd|Knotted headband|Opaska z węzłem|- *flower ~velvet
pearlband|40|satin|Perlebøyle|Pearl headband|Opaska z perłami|- ~velvet
catears|17|fleece|Katteører|Cat ears|Kocie uszy|- =leopard ~sequins!
bunnyears2|21|fleece|Lange kaninører|Long bunny ears|Długie uszy królika|- ~velvet
bearears|23|fleece|Bjørneører|Bear ears|Uszy misia|- =cow
foxears|27|fleece|Reveører|Fox ears|Uszy lisa|- ~velvet
mouseears|25|velvet|Museører|Mouse ears|Uszy myszki|- =dots ~sequins!
devilhorns|46|rubber|Små horn|Little horns|Rogi|- ~velvet
sheephorns|62|leather|Værhorn|Ram horns|Rogi barana|- ~velvet
unicorn|64|satin|Enhjørningshorn|Unicorn horn|Róg jednorożca|-! #pastel!
antennae|28|fleece|Bieantenner|Bee antennae|Czułki|- ~sequins
halo|74|cotton|Glorie|Halo|Aureola|-! @silver!
flowercrown2|24|satin|Stor blomsterkrans|Big flower crown|Duży wianek|- ~velvet -+mid
leafcrown|32|satin|Løvkrans|Leaf crown|Wianek z liści|- -+fall
berrywreath|38|rubber|Bærkrans|Berry wreath|Wianek z jagód|- -+xmas
tiara|66|rubber|Tiara|Tiara|Diadem|@silver! @rose!
princesscrown|80|rubber|Prinsessekrone|Princess crown|Korona księżniczki|- @silver! @rose!
starcrown|70|cotton|Stjernekrone|Star crown|Korona z gwiazd|- @silver!
headphones|18|leather|Hodetelefoner|Headphones|Słuchawki|- ~rubber
earmuffs|12|fleece|Øreklokker|Earmuffs|Nauszniki|- ~velvet =leopard
bikehelmet|7|rubber|Sykkelhjelm|Bike helmet|Kask rowerowy|- =zigzag *ladybird
hardhat|29|rubber|Byggehjelm|Hard hat|Kask budowlany|-
swimcap|11|rubber|Badehette|Swimming cap|Czepek|- *flower *fish
nursecap|33|cotton|Førstehjelpslue|First-aid cap|Czepek pielęgniarski|-
gradcap|50|cotton|Eksamenshatt|Graduation cap|Biret|- ~velvet
pirate|42|cotton|Sjørøverhatt|Pirate hat|Kapelusz pirata|- ~velvet
jester|60|velvet|Narrelue|Jester hat|Czapka błazna|- =diamonds
sleepcap|9|fleece|Nattlue|Nightcap|Szlafmyca|- *star =stripes
ushanka|35|fleece|Bjørneskinnslue|Trapper hat|Uszanka|- ~leather
spacehelmet|90|rubber|Romhjelm|Space helmet|Hełm kosmiczny|- #galaxy!
froghat|31|fleece|Froskelue|Frog hat|Czapka żabka|- ~velvet
duckhat|29|fleece|Andelue|Duck hat|Czapka kaczuszka|- ~velvet
strawberryhat|37|knit|Jordbærlue|Strawberry hat|Czapka truskawka|- ~velvet
feather|48|satin|Hårbånd med fjær|Feather headband|Opaska z piórami|- ~sequins!
hairbow|8|satin|Hårsløyfe|Hair bow|Kokarda|- ~velvet =gingham
visor|6|nylon|Solskjerm|Visor|Daszek|- ~leather
veil|76|tulle|Slør|Veil|Welon|- ~sequins!''')
shapes('face',.26,'''g_round|2|rubber|Runde briller|Round glasses|Okrągłe okulary|clear dark @black
g_square|4|rubber|Firkantede briller|Square glasses|Kwadratowe okulary|clear dark
g_cateye|14|rubber|Katteøyebriller|Cat-eye glasses|Okulary kocie oczy|clear dark =leopard
g_aviator|10|rubber|Pilotbriller|Aviators|Okulary pilotki|dark tint
g_heart|22|rubber|Hjertebriller|Heart glasses|Okulary serduszka|tint clear
g_star|26|rubber|Stjernebriller|Star glasses|Okulary gwiazdki|tint dark
g_way|8|rubber|Tykke briller|Thick-rimmed glasses|Okulary w grubych oprawkach|clear dark =camo
g_oval|12|rubber|Ovale briller|Oval glasses|Owalne okulary|clear dark
g_hexagon|18|rubber|Sekskantede briller|Hexagon glasses|Okulary sześciokątne|clear tint
g_big|20|rubber|Store briller|Big glasses|Duże okulary|clear dark
g_flower|34|rubber|Blomsterbriller|Flower glasses|Okulary kwiatki|tint clear
g_butterfly|42|rubber|Sommerfuglbriller|Butterfly glasses|Okulary motylki|tint! dark
g_tiny|30|rubber|Bitte små briller|Tiny glasses|Malutkie okulary|dark clear
g_half|38|rubber|Lesebriller|Reading glasses|Okulary do czytania|clear
g_goggles|46|rubber|Skibriller|Ski goggles|Gogle narciarskie|tint dark
g_swim|24|rubber|Svømmebriller|Swimming goggles|Okularki pływackie|tint clear
g_sport|28|rubber|Sportsbriller|Sports glasses|Okulary sportowe|dark tint
g_shutter|50|rubber|Lamellbriller|Shutter shades|Okulary żaluzje|clear
g_monocle|70|rubber|Monokkel|Monocle|Monokl|clear
g_eyepatch|44|leather|Øyelapp|Eye patch|Opaska na oko|clear
g_threed|54|rubber|3D-briller|3D glasses|Okulary 3D|tint
g_vr|84|rubber|VR-briller|VR headset|Gogle VR|dark!''')
shapes('drop',.24,'''e_stud|1|rubber|Ørepynt|Ear studs|Kolczyki sztyfty|- @silver
e_smallhoop|3|rubber|Små ringer|Small hoops|Małe koła|- @silver @black
e_hoop|8|rubber|Øreringer|Hoops|Koła|- @silver @rose
e_bighoop|14|rubber|Store ringer|Big hoops|Duże koła|- @silver
e_pearl|12|satin|Perler|Pearls|Perły|- @silver
e_gem|30|rubber|Edelstener|Gemstones|Kamyki|- @silver @rose!
e_drop|18|rubber|Dråper|Drops|Krople|- @silver
e_tassel|22|satin|Dusker|Tassels|Frędzle|- @silver
e_feather|26|satin|Fjærøredobber|Feather earrings|Kolczyki piórka|- @silver
e_cuff|34|rubber|Øremansjett|Ear cuff|Nausznica|- @silver @black
e_cherry|16|rubber|Kirsebærøredobber|Cherry earrings|Kolczyki wisienki|-
e_icecream|20|rubber|Isøredobber|Ice cream earrings|Kolczyki lody|-
e_chain|40|rubber|Lenker|Chains|Łańcuszki|- @silver @black
e_bow|24|satin|Sløyfer|Bows|Kokardki|- ~velvet
e_star|10|rubber|Stjerner|Stars|Gwiazdki|- @silver
e_heart|11|rubber|Hjerter|Hearts|Serduszka|- @rose
e_paw|6|rubber|Poteavtrykk|Paw prints|Łapki|- @silver
e_bone|13|rubber|Kjøttbeinøredobber|Bone earrings|Kolczyki kostki|- @silver
e_flower|15|rubber|Blomsterøredobber|Flower earrings|Kolczyki kwiatki|- @silver
e_moon|28|rubber|Måner|Moons|Księżyce|- @silver
e_bolt|32|rubber|Lyn|Lightning bolts|Błyskawice|- @black
e_butterfly|36|satin|Sommerfugløredobber|Butterfly earrings|Kolczyki motylki|- @rose!
e_cat|9|rubber|Kattehoder|Cat faces|Kotki|- @silver
e_disc|38|rubber|Skiver|Discs|Krążki|- @silver''')
shapes('neck',.26,'''n_scarf|2|knit|Strikkeskjerf|Knitted scarf|Szalik|- =stripes =plaid =nordic ~velvet
n_snood|10|knit|Hals|Snood|Komin|- =fairisle ~fleece
n_bandana|4|cotton|Halstørkle|Neck bandana|Apaszka|- *paw =dots
n_tie|18|satin|Slips|Tie|Krawat|- =widestripes =dots *duck
n_bowtie|14|satin|Tversoversløyfe|Bow tie|Muszka|- =dots ~velvet =plaid
n_choker|12|velvet|Halsbånd|Choker|Choker|- ~leather
n_chain|22|rubber|Halskjede|Chain|Łańcuch|- @silver @black
n_pearls|34|satin|Perlekjede|Pearl necklace|Naszyjnik z pereł|- @silver
n_longpearls|44|satin|Langt perlekjede|Long pearls|Długie perły|-
n_beads|8|rubber|Trekuler|Wooden beads|Drewniane koraliki|- #rainbow!
n_medal|36|satin|Medalje|Medal|Medal|- @silver
n_lei|24|satin|Blomsterkjede|Flower garland|Girlanda z kwiatów|-
n_whistle|16|rubber|Dommerfløyte|Whistle|Gwizdek|-
n_lanyard|6|cotton|Navneskilt|Name badge|Identyfikator|- =stripes
n_locket|40|rubber|Medaljong|Locket|Medalion|- @silver @rose!
n_layered|46|rubber|Lag på lag|Layered chains|Łańcuszki warstwowe|- @silver
n_ruffle|50|satin|Volangkrage|Ruffled collar|Kreza|- ~tulle
n_stethoscope|20|rubber|Stetoskop|Stethoscope|Stetoskop|-
n_collarbell|26|leather|Halsbånd med bjelle|Bell collar|Obróżka z dzwoneczkiem|- ~velvet
n_cowbell|30|leather|Kubjelle|Cowbell|Dzwonek pasterski|-
n_star|28|rubber|Stjernekjede|Star necklace|Naszyjnik z gwiazdką|- @silver
n_heart|21|rubber|Hjertekjede|Heart necklace|Naszyjnik z serduszkiem|- @rose
n_paw|9|rubber|Potekjede|Paw necklace|Naszyjnik z łapką|- @silver
n_bone|11|rubber|Kjøttbeinkjede|Bone necklace|Naszyjnik z kostką|- @silver
n_flower|17|rubber|Blomsterhalskjede|Flower necklace|Naszyjnik z kwiatkiem|-
n_moon|38|rubber|Månekjede|Moon necklace|Naszyjnik z księżycem|- @silver
n_bolt|42|rubber|Lynkjede|Lightning necklace|Naszyjnik z błyskawicą|- @black
n_butterfly|48|satin|Sommerfuglkjede|Butterfly necklace|Naszyjnik z motylem|- @rose!
n_cat|13|rubber|Kattekjede|Cat necklace|Naszyjnik z kotkiem|- @silver
n_disc|32|rubber|Myntkjede|Coin necklace|Naszyjnik z monetą|- @silver''')
shapes('wrist',.22,'''w_watch|10|leather|Klokke|Watch|Zegarek|- @silver
w_smart|34|rubber|Smartklokke|Smartwatch|Smartwatch|- *paw
w_bangle|16|rubber|Armring|Bangle|Bransoleta|- @silver @rose
w_stack|28|rubber|Mange armringer|Stacked bangles|Zestaw bransoletek|- @silver
w_beads|4|rubber|Perlearmbånd|Bead bracelet|Bransoletka z koralików|- #rainbow!
w_friend|2|cotton|Vennskapsbånd|Friendship bracelet|Bransoletka przyjaźni|- =zigzag
w_charm|40|rubber|Sjarmarmbånd|Charm bracelet|Bransoletka z zawieszkami|- @silver @rose!
w_cuff|46|rubber|Bred armring|Wide cuff|Szeroka bransoleta|- @silver
w_sweat|6|fleece|Svettebånd til håndledd|Wristbands|Frotki|- =stripes
w_gloves|14|leather|Hansker|Gloves|Rękawiczki|- ~velvet
w_mittens|8|knit|Votter|Mittens|Rękawiczki z jednym palcem|- =nordic *heart
w_fingerless|22|knit|Fingerløse vanter|Fingerless gloves|Rękawiczki bez palców|- =stripes ~leather
w_rubbergloves|12|rubber|Vaskehansker|Rubber gloves|Rękawice gumowe|-
w_bowcuff|30|satin|Sløyfe til håndleddet|Wrist bow|Kokardka na nadgarstek|- ~velvet''')
shapes('back',.55,'''b_backpack|3|nylon|Ryggsekk|Backpack|Plecak|- *paw =camo ~denim
b_schoolbag|10|cotton|Skolesekk|School bag|Tornister|- *rocket =tartan
b_minipack|8|leather|Minisekk|Mini backpack|Mini plecak|- ~velvet =leopard
b_catpack|30|nylon|Kattesekk med vindu|Cat window backpack|Plecak na kota|- *fish
b_jetpack|96|rubber|Jetpakke|Jetpack|Plecak odrzutowy|- #galaxy!
b_shell|50|leather|Skilpaddeskall|Turtle shell|Skorupa żółwia|- ~velvet
b_quiver|44|leather|Pilkogger|Quiver|Kołczan|-
b_guitar|36|leather|Gitar på ryggen|Guitar on the back|Gitara na plecach|- *star
b_balloons|40|rubber|Ballonger|Balloons|Balony|- -+day
b_cape|26|satin|Kappe|Cape|Peleryna|- ~velvet *star
b_cloak|58|velvet|Lang kappe med hette|Hooded cloak|Płaszcz z kapturem|- ~satin -+spook
b_fairy|60|tulle|Feevinger|Pixie wings|Skrzydła wróżki|-! ~sequins!
b_butterfly|66|satin|Sommerfuglvinger|Butterfly wings|Skrzydła motyla|- ~velvet #aurora!
b_angel|78|fleece|Englevinger|Feathered wings|Skrzydła z piór|-! ~velvet!
b_dragon|88|leather|Dragevinger|Dragon wings|Skrzydła smoka|- #aurora!
b_bat|56|leather|Flaggermusvinger|Bat wings|Skrzydła nietoperza|- -+spook
b_bee|38|tulle|Bievinger|Bee wings|Skrzydła pszczoły|-
b_bigbow|34|satin|Stor sløyfe på ryggen|Big back bow|Duża kokarda na plecach|- ~velvet
b_picnic|20|knit|Piknikkurv|Picnic basket|Kosz piknikowy|-
b_foxtail|42|fleece|Revehale|Fox tail|Lisi ogon|- ~velvet
b_cattail|32|fleece|Kattehale|Cat tail|Koci ogon|- =tiger
b_dinotail|48|fleece|Dinohale|Dino tail|Ogon dinozaura|- =leopard
b_yogamat|14|rubber|Yogamatte|Yoga mat|Mata do jogi|- =waves
b_surfboard|54|rubber|Surfebrett|Surfboard|Deska surfingowa|- =stripes #sunset!''')
shapes('extra',.30,'''x_apron|8|cotton|Stellforkle|Care apron|Fartuch opiekuna|- *paw =stripes =gingham
x_bag|6|leather|Skulderveske med rem|Satchel|Torba na ramię|- ~denim =leopard
x_crossbody|12|leather|Liten skulderveske|Crossbody bag|Torebka przez ramię|- ~velvet =dots
x_tote|4|cotton|Handlenett|Tote bag|Torba płócienna|- *paw *flower
x_purse|28|satin|Håndveske|Handbag|Torebka|- ~velvet ~sequins!
x_bumbag|10|nylon|Magebelte|Bum bag|Nerka|- =camo *pizza
x_toolbelt|18|leather|Verktøybelte|Tool belt|Pas z narzędziami|-
x_camera|24|leather|Stort kamera|Big camera|Duży aparat|-
x_binoculars|22|leather|Kikkert|Binoculars|Lornetka|-
x_sash|46|satin|Skråbånd|Sash|Szarfa|- ~velvet ~sequins!
x_suspenders|16|cotton|Bukseseler|Braces|Szelki|- =stripes *duck
x_harness|32|nylon|Klatresele|Climbing harness|Uprząż|-
x_leash|2|nylon|Hundelenke|Dog lead|Smycz|- *bone
x_treatbag|14|cotton|Godbitpose|Treat pouch|Saszetka na smakołyki|- *bone
x_babysling|20|cotton|Bæresele til valp|Puppy sling|Nosidełko dla szczeniaka|- =dots *cloud
x_lifevest|26|nylon|Redningsvest|Life jacket|Kamizelka ratunkowa|- =stripes
x_reflex|9|nylon|Refleksvest|Safety vest|Kamizelka odblaskowa|-''')
# ------------------------------------------------------------------ ready pairs of colours for plain things
GROUND='teal coral navy cream pink pine yellow lavender red sky olive petrol rose caramel mint royal wine sage peach black lilac forest orange denim blush umber aqua violet white rust'.split()
PARTNER=dict(teal='cream',coral='cream',navy='cream',cream='caramel',pink='white',pine='cream',yellow='white',lavender='white',red='white',sky='white',olive='sand',petrol='peach',rose='blush',caramel='cream',mint='white',royal='yellow',wine='blush',sage='cream',peach='white',black='silver',lilac='violet',forest='gold',orange='cream',denim='caramel',blush='rose',umber='sand',aqua='white',violet='lilac',white='sky',rust='cream',crimson='white',plum='lilac',brown='cream',coal='silver',beige='umber',silver='white',sand='brown',lemon='white',ice='white',purple='lilac',blue='white',green='cream',gold='cream',grey='silver',ink='sand',indigo='caramel',fuchsia='white',lime='black',brick='cream',orchid='white',cocoa='caramel')
# Things that have a colour of their own by nature.
OWN=dict(labcoat='white silver',scrubs='teal white',tail='black black',biker='black silver',rain='yellow white',chefhat='white silver',nursecap='white crimson',gradcap='black gold',pirate='black white',froghat='green white',duckhat='yellow orange',strawberryhat='red green',spacehelmet='white orange',hardhat='yellow white',safari='sand umber',sunhat='beige coral',panama='cream black',boater='beige navy',cowboyhat='caramel umber',cowboy='brown cream',chaps='caramel umber',foxears='orange white',b_foxtail='orange white',b_cattail='coal white',b_dinotail='green orange',b_shell='pine sand',b_quiver='brown cream',b_guitar='orange umber',b_angel='white cream',b_bat='black plum',b_dragon='crimson orange',b_bee='sky white',b_fairy='mint white',b_picnic='caramel red',b_jetpack='silver red',n_stethoscope='navy silver',n_pearls='cream gold',n_longpearls='cream gold',e_pearl='cream gold',n_lei='pink yellow',n_beads='caramel red',n_cowbell='brown gold',e_cherry='crimson green',e_icecream='pink sand',x_reflex='lime silver',x_lifevest='orange silver',x_toolbelt='brown silver',x_binoculars='coal silver',x_camera='coal silver',w_rubbergloves='yellow pink',halo='gold white',cap='royal navy',capback='orange umber',veil='white white',tiara='sky white',princesscrown='rose white',starcrown='yellow white',unicorn='pink white',leafcrown='sage pine',berrywreath='crimson pine',pearlband='black cream',bunnyslipper='pink white',pawslipper='caramel pink',barefoot='gold gold',sandal='brown sand',hiking='brown red',combat='black black',ushanka='umber caramel',bearears='caramel blush',paws_beanie='caramel cream',mouseears='black red',devilhorns='crimson black',sheephorns='sand umber',antennae='yellow black',g_threed='white red',g_eyepatch='black black',g_vr='white coal',headphones='white coal',football='lime black',denim='denim cream',denimvest='indigo cream',ripped='denim cream',rolled='indigo cream',denimskirt='denim cream',dungaree='denim caramel',coat='caramel umber',parka='olive caramel',robe='white sky',princess='pink white',gown='royal silver',tutu='pink white',tutudress='lilac white',bunad='navy crimson',captain='navy white',santahat='crimson white',antlers='brown caramel',wizard='violet orchid',witchhat='black purple',viking='grey sand',mushhat='red white')
def layers(shape):
 """Which colours a model uses: 0 cloth, 1 trim, 2 metal, 4 the third."""
 f=Path('client/art/avatar/c_%s.glb'%shape)
 if not f.exists():return {0,1}
 return _layers(shape,f.stat().st_mtime)
@lru_cache(None)
def _layers(shape,_):
 import numpy as np
 b=Path('client/art/avatar/c_%s.glb'%shape).read_bytes();n=struct.unpack('<I',b[12:16])[0];d=json.loads(b[20:20+n]);bin_=b[28+n:];out=set()
 for m in d['meshes']:
  for p in m['primitives']:a=d['accessors'][p['attributes']['COLOR_0']];v=d['bufferViews'][a['bufferView']];c=np.frombuffer(bin_,np.uint8,a['count']*4,v['byteOffset']).reshape(-1,4);out|=set(np.unique(np.round(c[:,0]/255*8)).astype(int).tolist())
 return out
def look(shape,code,r):
 """What a variant looks like, its names, and whether it is fancy."""
 d=SH[shape];o=dict(s=shape,f=FABRIC[d['fabric']]);own=OWN.get(shape,'').split();fancy=0;name=None
 a=own[0] if own else GROUND[r%len(GROUND)];b=own[1] if own else PARTNER.get(a,'cream');t=code[0]
 def ground(k,i):
  pr=PR[k];g=pr[4];return g[(r+i)%len(g)],pr[3]
 if code in('clear','dark','tint'):o['glass']=dict(clear=1,dark=2,tint=3)[code];name=None if code==d['variants'][0] else dict(clear=('Klare glass','Clear lenses','Przezroczyste szkła'),dark=('Solbriller','Sunglasses','Przeciwsłoneczne'),tint=('Fargede glass','Tinted lenses','Kolorowe szkła'))[code];a=own[0] if own else ('black','brown','crimson','teal','umber','navy')[r%6];b=dict(clear='white',dark='coal',tint=('rose','sky','yellow','aqua','lavender')[r%5])[code]
 elif code=='-':pass
 elif t=='@':m=code[1:];o['m']=m;name=METALS[m];fancy=m in('rose',)
 elif t=='~':m=code[1:];o['f']=FABRIC[m];nb,en,pl,c=CLOTHS[m];name=(nb,en,pl);q=c.split();(a,b)=(own or q) if m not in('leather','denim','sequins') else q;a=a if m in('leather','denim') else (GROUND[(r*7+3)%len(GROUND)] if not own else a);fancy=2 if m=='velvet' and r%2 else m in('sequins','velvet','satin')
 elif t=='#':o['p']='x_'+code[1:];o['q']=1;name=PR['x_'+code[1:]][:3];a,b=PR['x_'+code[1:]][4][0],PR['x_'+code[1:]][3];fancy=1
 elif code[:2]=='w:':n,b,g=WORD[code[2:]];o['p']='w_'+code[2:];o['q']=2;name=(n,)*3;a=g.split()[r%2] if ' ' in g else g
 else:
  k=code.lstrip('*=_^');mode={'*':1,'=':1,'_':3,'^':4}.get(t,2);k={'duck':'bird','rib':'thinstripes'}.get(k,k);o['p']=('f_' if mode in(2,4) else 't_')+k;o['q']=mode;name=PR[k][:3];a,b=ground(k,0)
  if own and mode!=1:a=own[0]
 # Plain trousers have a hem in their own colour.
 if d['slot']=='low' and 'skirt' not in S[shape] and shape not in('rolled','sidestripe','dungaree','dungshorts','ripped','cargo','sportshorts') and t in'-~':o['mono']=1;b=a
 # The second colour of a plain thing: soles are pale or dark, and most hems and brims are like the rest of it.
 if not own and t in '-~*_^':
  if d['slot']=='shoe':b=('umber' if a in DARK else 'cocoa' if d['fabric']=='leather' else 'white') if r%3 or a=='white' else ('cream' if a!='cream' else 'white')
  elif d['slot'] in('hat','over','neck','wrist','back','extra') and t!='*' or d['slot']=='top' and r%3:b=a if t in '-~' else b
 o['a'],o['b']=AT[a],AT[b];o['c']=AT['gold' if a not in('yellow','gold','beige') else 'umber']
 if 'glass' in o:o['c']=o['b']
 return o,name,fancy
def build(cost):
 """All new pieces, in the order they open up: key -> everything about it."""
 out={};by={}
 for shape,d in SH.items():
  n=len(d['variants'])
  for i,v in enumerate(d['variants']):
   feast='';gem=False
   if '+' in v:v,f=v.split('+');feast=FEAST[f]
   if v.endswith('!'):v=v[:-1];gem=True
   r=Random(shape+v+feast).randrange(1000);lk,name,fancy=look(shape,v,(d['rank']*5+i*3)%97 if v!='-' else d['rank']+len(shape))
   key='r_'+re.sub('[^a-z0-9]','',shape)+('' if v=='-' else '_'+re.sub('[^a-z0-9]','',v))+('_'+feast[:3] if feast else '');nb,en,pl=d['names']
   if feast and v=='-':
    F=dict(may='Festdag',christmas='Jul',newyear='Nyttår',halloween='Halloween',midsummer='Midtsommer',harvest='Høst',animals='Dyrenes dag');E=dict(may='Festive',christmas='Christmas',newyear='New Year',halloween='Halloween',midsummer='Midsummer',harvest='Autumn',animals='Animal Day');L=dict(may='Świąteczne',christmas='Boże Narodzenie',newyear='Nowy Rok',halloween='Halloween',midsummer='Noc świętojańska',harvest='Jesień',animals='Dzień Zwierząt');name=(F[feast],E[feast],L[feast]);q=dict(may='crimson white',christmas='crimson pine',newyear='gold white',halloween='black orange',midsummer='sky yellow',harvest='orange umber',animals='coral yellow')[feast].split();lk['a'],lk['b']=AT[q[0]],AT[q[1]]
   gem=gem or fancy==2
   out[key]=dict(slot=d['slot'],nb=nb,en=en,pl=pl,name=name,look=lk,gem=gem,feast=feast,fancy=fancy,share=d['share']*(1.25 if fancy else 1),score=d['rank']*.62+42*i/max(1,n-1)*(n>1)+r/90,shape=shape);by.setdefault(d['slot'],[]).append(key)
 for slot,keys in by.items():
  norm=[k for k in keys if not out[k]['feast']];norm.sort(key=lambda k:(out[k]['score'],k))
  for i,k in enumerate(norm):
   q=i/max(1,len(norm)-1);o=out[k];o['level']=max(1,min(120,round(1+119*q**1.35)))
   if o['gem']:o['level']=max(1,round(o['level']*.55));o['gems']=int(5*round((6+34*q)*(.62+o['share']*.7)/5)) or 5;o['price']=0
   else:o['gems']=0;o['price']=cost(o['level'],o['share'])
  for k in keys:
   o=out[k]
   if o['feast']:o['level']=1+int(o['score'])%7;o['gems']=0;o['price']=max(40,cost(8+int(o['score'])%14,o['share']))
 return out
# ------------------------------------------------------------------ what players already own, in the new cloth
C=lambda k:AT[k]
def L(s,p='',q=0,f='cotton',a='',b='',c='gold',**k):o=dict(s=s,f=FABRIC[f],a=AT[a or 'teal'],b=AT[b or 'cream'],c=AT[c],**k);o.update(dict(p=p,q=q) if p else {});return o
OLD=dict(
 r_tee=L('tee'),r_teepaw=L('tee','f_paw',2),r_knit=L('sweater','',0,'knit','petrol'),r_teestripe=L('tee','t_stripes',1,a='red'),r_teeheart=L('tee','f_heart',2,a='cream',b='red'),r_plaid=L('shirt','t_plaid',1,a='brick'),r_dots=L('shirt','t_dots',1,a='navy'),r_hoodie=L('hoodie','f_paw',2,a='coral'),r_turtle=L('turtle','t_widestripes',1,'rib','petrol'),r_jacket=L('fleece','',0,'nylon','pine'),r_teestar=L('tee','f_star',2,a='navy',b='yellow'),r_flower=L('shirt','t_flower',1,a='cream',b='pink'),r_scrubs=L('scrubs'),
 r_vet=L('scrubs',a='teal',coat='labcoat'),r_rainbow=L('sweater','x_rainbow',1,'knit'),r_galaxy=L('hoodie','x_galaxy',1,a='navy',b='violet'),r_gold=L('fleece','',0,'sequins','gold','yellow'),r_nordic=L('sweater','t_nordic',1,'knit','crimson'),r_santa=L('fleece','',0,'fleece','crimson','white'),r_sequin=L('turtle','',0,'sequins','violet'),r_hearts=L('sweater','t_heart',1,'knit','pink','crimson'),r_silk=L('kimono','t_cloud',1,'satin','crimson','yellow'),r_eggs=L('sweater','t_egg',1,'knit','lemon','purple'),r_bunad=L('shirt','t_nordic',3,a='cream',b='crimson',coat='waistcoat'),
 r_meadow=L('blouse','x_meadow',1,a='cream'),r_animals=L('tee','t_paw',1,a='orange'),r_bones=L('turtle','t_bone',1,'rib','black','white'),r_harvest=L('shirt','t_plaid',1,'corduroy','rust','beige'),r_marine=L('sweater','t_sailor',1,'knit','white','navy'),r_pawknit=L('sweater','t_paw',1,'knit','teal'),r_starhoodie=L('hoodie','f_star',2,a='navy',b='yellow'),r_keeper=L('fleece','f_paw',4,'cotton','olive','cream'),r_cloudhoodie=L('hoodie','t_cloud',1,a='sky'),r_plaidjacket=L('fleece','t_plaid',1,'fleece','brick'),r_paradeknit=L('sweater','',0,'sequins','wine'),r_gala=L('fleece','',0,'velvet','royal','gold'),r_aurora=L('sweater','x_aurora',1,'knit','petrol','mint'),
 r_trousers=L('straight',f='cotton',a='ink',mono=1),r_shorts=L('shorts',a='ink',mono=1),r_skirt=L('aline',a='ink'),r_wide=L('wide',a='ink',mono=1),r_jeans=L('ripped',f='denim',a='denim'),r_longskirt=L('longskirt',a='wine'),r_dungaree=L('dungaree',f='denim',a='denim',b='caramel'),r_flowerskirt=L('aline','t_flower',1,a='cream',b='pink'),r_starskirt=L('longskirt','t_star',1,'satin','navy','yellow'),r_goldpants=L('straight','',0,'sequins','gold'),r_santapants=L('sweats','',0,'fleece','crimson','white'),r_bunadskirt=L('longskirt','t_nordic',3,a='navy',b='crimson'),r_plaidskirt=L('pleated','t_tartan',1,a='forest',b='crimson'),r_pawpants=L('joggers','t_paw',1,a='teal'),r_starpants=L('wide','t_star',1,a='navy',b='yellow'),r_heartskirt=L('midi','t_heart',1,a='blush',b='red'),r_auroraskirt=L('longskirt','x_aurora',1,'satin','petrol','mint'),
 r_sneakers=L('sneaker',a='red',b='white'),r_boots=L('hiking',f='leather',a='brown',b='red'),r_goldshoes=L('sneaker','',0,'sequins','gold','white'),
 r_headscarf=L('headscarf',a='red'),r_cap=L('cap',a='red',b='crimson'),r_beanie=L('bobble',f='knit',a='red'),r_helmet=L('helmet2',f='rubber',a='red'),r_straw=L('sunhat',f='knit',a='beige',b='red'),r_beret=L('beret',f='cotton',a='crimson',b='black'),r_wreath=L('flowercrown2',f='satin',a='pink',b='pine'),r_explorer=L('safari',a='sand',b='umber'),r_captain=L('captain',a='navy',b='black',c='black'),r_crown=L('crown2',f='rubber',a='crimson',b='royal'),r_santahat=L('santahat',f='fleece',a='crimson',b='white'),r_antlers=L('antlers',f='velvet',a='brown',b='umber',c='crimson'),r_starhat=L('starhat',f='satin',a='navy',b='gold'),r_bunnyears=L('bunnyears2',f='fleece',a='white',b='pink'),r_studenthat=L('studenthat',a='white',b='black',c='black'),r_sunwreath=L('flowercrown2',f='satin',a='yellow',b='green'),r_partyhat=L('partycone','t_bigdots',1,'cotton','aqua','yellow'),r_witchhat=L('witchhat',a='black',b='purple'),r_chef=L('chefhat',a='white',b='white'),r_mushhat=L('mushhat',f='velvet',a='red',b='white'),r_wizard=L('wizard',f='velvet',a='violet',b='plum'),r_pilot=L('aviatorcap',f='leather',a='brown',b='umber'),r_tophat=L('tophat2',f='satin',a='black',b='crimson'),r_viking=L('viking',f='rubber',a='grey',b='sand',c='brown',m='silver'),r_laurel=L('laurel2',a='gold'),
 r_glasses=L('g_round',f='rubber',a='ink',glass=1),r_sunglasses=L('g_way',f='rubber',a='ink',b='coal',glass=2),r_heartglasses=L('g_heart',f='rubber',a='crimson',b='pink',glass=3),
 r_scarf=L('n_scarf',f='knit',a='yellow'),r_apron=L('x_apron','t_paw',1,a='yellow'),r_bag=L('x_bag',f='leather',a='brown'),r_camera=L('x_camera',f='leather',a='coal',b='silver'),r_cape=L('b_cape',f='satin',a='crimson',b='yellow'),r_wings=L('b_fairy',f='tulle',a='mint',b='white'))
# ------------------------------------------------------------------ hair, beards, paint and dye
FREE='buzz crop short sidepart fringeup spiky pixie undercut bob bobfringe long longfringe wavy bun tail pigtails braids curly afro shortafro cornrows locs balding layered'.split()
def cuts():return [(m[1],m[2],m[4],m[3]) for m in re.finditer(r"^@cut\('(\w+)','([^']*)','([^']*)','([^']*)'",Path('tools/avatar/cuts.py').read_text(),re.M)]
HAIRGEM='mermaid anime sidewave crownbraid bubbletail highpigs bigafro ringlets'.split()
BEARDS=[('stubble','Skjeggstubber','Stubble','Zarost'),('beard','Helskjegg','Full beard','Pełna broda'),('boxed','Trimmet skjegg','Trimmed beard','Przycięta broda'),('goatee','Fippskjegg','Goatee','Kozia bródka'),('chin','Hakeskjegg','Chin beard','Bródka'),('soul','Leppeskjegg','Soul patch','Plamka pod wargą'),('mustache','Bart','Moustache','Wąsy'),('pencil','Smal bart','Pencil moustache','Cienkie wąsy'),('handlebar','Snurrebart','Handlebar moustache','Podkręcone wąsy'),('walrus','Hvalrossbart','Walrus moustache','Sumiaste wąsy'),('horseshoe','Hesteskobart','Horseshoe moustache','Wąsy podkowa'),('strap','Kjevebånd','Chin strap','Broda pasek'),('sideburns','Kinnskjegg','Sideburns','Baczki'),('mutton','Bakkenbarter','Mutton chops','Bokobrody'),('long','Langt skjegg','Long beard','Długa broda'),('wizard','Trollmannsskjegg','Wizard beard','Broda czarodzieja'),('braid','Flettet skjegg','Braided beard','Pleciona broda')]
PAINT=[('cat','Kattefjes','Cat face','Kotek'),('dog','Hundefjes','Dog face','Piesek'),('bunny','Kaninfjes','Bunny face','Króliczek'),('hearts','Hjerter på kinnene','Heart cheeks','Serduszka na policzkach'),('stars','Stjerner på kinnet','Star cheeks','Gwiazdki na policzku'),('paws','Poter på kinnene','Paw cheeks','Łapki na policzkach'),('flowers','Blomster på kinnene','Flower cheeks','Kwiatki na policzkach'),('fanstripes','Supporterstriper','Fan stripes','Paski kibica'),('mud','Gjørmeflekker','Muddy cheeks','Błotko'),('team','Striper under øynene','Game-day stripes','Paski pod oczami'),('rainbow','Regnbuekinn','Rainbow cheeks','Tęcza na policzkach'),('fox','Revefjes','Fox face','Lisek'),('panda','Pandafjes','Panda face','Panda'),('bees','Bier på kinnene','Bee cheeks','Pszczółki'),('paintstache','Malt bart','Painted moustache','Malowane wąsy'),('tiger','Tigerfjes','Tiger face','Tygrys'),('hero','Heltemaske','Hero mask','Maska bohatera'),('bolt','Lyn over øyet','Lightning eye','Błyskawica'),('scales','Havfrueskjell','Mermaid scales','Łuski syreny'),('fairy','Skogsalv','Forest fairy','Leśna wróżka'),('butterfly','Sommerfuglmaske','Butterfly mask','Maska motyla'),('pearls','Perler rundt øynene','Pearl eyes','Perełki'),('glitter','Glitter','Glitter','Brokat'),('gems','Edelstener i pannen','Jewelled brow','Klejnoty'),('pumpkins','Gresskarkinn','Pumpkin cheeks','Dynie na policzkach'),('skeleton','Skjelettfjes','Skeleton face','Szkielet'),('snow','Snøfnugg i ansiktet','Snowflake face','Płatki śniegu'),('reindeer','Rød nese','Red nose','Czerwony nos'),('whitebeard','Malt nisseskjegg','Painted Santa beard','Malowana broda Mikołaja')]
PAINTGEM={'butterfly','pearls','glitter','gems'};PAINTFEAST=dict(pumpkins='halloween',skeleton='halloween',snow='christmas',reindeer='christmas',whitebeard='christmas')
DYES=[(1,'Dyppede tupper','Dip-dyed ends','Kolorowe końcówki'),(2,'Mørk hårbunn','Dark roots','Ciemne odrosty'),(3,'Striper i håret','Highlights','Pasemka'),(5,'Farget lugg','Coloured front','Kolorowa grzywka'),(6,'Farge under','Colour underneath','Kolor pod spodem'),(4,'To halvdeler','Two halves','Pół na pół'),(9,'Farget topp','Coloured crown','Kolorowy czubek'),(8,'Tigerstriper i håret','Tiger stripes','Tygrysie paski'),(7,'Regnbuehår','Rainbow hair','Tęczowe włosy')]
def extras(cost):
 o={};H=cuts();paid=[h for h in H if h[0] not in FREE]
 for k,nb,en,pl in H:
  key='r_'+k if 'r_'+k in OLDHAIR else 'r_h'+k;i=[p[0] for p in paid].index(k) if k not in FREE else 0;q=i/len(paid);lv=1 if k in FREE else max(2,round(2+88*q**1.2));gem=k in HAIRGEM
  o[key]=dict(slot='hair',nb=nb,en=en,pl=pl,look=dict(s=k),level=max(1,round(lv*.6)) if gem else lv,price=0 if k in FREE or gem else cost(lv,.55),gems=int(5*round((12+24*q)/5)) if gem else 0,feast='')
 for i,(k,nb,en,pl) in enumerate(BEARDS):
  lv=1 if i<7 else 3+(i-7)*7;o['r_'+k if k in('stubble','beard') else 'r_x'+k]=dict(slot='beard',nb=nb,en=en,pl=pl,look=dict(s=k),level=lv,price=0 if i<7 else cost(lv,.4),gems=0,feast='')
 for i,(k,nb,en,pl) in enumerate(PAINT):f=PAINTFEAST.get(k,'');g=k in PAINTGEM;lv=1+(i*4 if not f else 0);o['r_p'+k]=dict(slot='paint',nb=nb,en=en,pl=pl,look=dict(s=k),level=round(lv*.5)+1 if g else lv,price=0 if g else 90 if f else cost(max(2,lv),.24),gems=(10,15,15,20)[sorted(PAINTGEM).index(k)] if g else 0,feast=f)
 for i,(w,nb,en,pl) in enumerate(DYES):g=w in(7,8);lv=4+i*9;o['r_d%d'%w]=dict(slot='dye',nb=nb,en=en,pl=pl,look=dict(s=w),level=lv//2 if g else lv,price=0 if g else cost(lv,.4),gems=25 if g else 0,feast='')
 return o
OLDHAIR='r_crop r_short r_spiky r_bob r_long r_wavy r_bun r_tail r_pigtails r_braids r_curly r_afro'.split()
# These have always had their own colours, and people have them saved with any number beside them.
for _k in 'r_vet r_rainbow r_galaxy r_gold r_nordic r_santa r_sequin r_hearts r_silk r_eggs r_bunad r_meadow r_animals r_bones r_harvest r_starskirt r_goldpants r_santapants r_bunadskirt r_goldshoes r_camera r_wings r_paradeknit r_gala r_aurora r_auroraskirt r_straw r_beret r_wreath r_explorer r_captain r_crown r_santahat r_antlers r_starhat r_bunnyears r_studenthat r_sunwreath r_partyhat r_witchhat r_chef r_mushhat r_wizard r_pilot r_tophat r_viking r_laurel'.split():OLD[_k]['own']=1
