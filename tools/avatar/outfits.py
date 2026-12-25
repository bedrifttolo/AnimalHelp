"""Whole outfits for the first page of the dressing room. Every line: key, Norwegian, English, Polish, for whom it is drawn
(w or m, anybody may wear it), and the pieces with their two colours: slot=piece:colour:colour."""
TEXT='''
casual|Hverdag|Everyday|Na co dzień|w|top=r_loosetee:white low=r_wide_denim:denim shoe=r_sneaker:white:sky
street|Gatestil|Street style|Styl uliczny|m|top=r_loosetee:black low=r_wide_denim:grey shoe=r_skate:white:black hat=r_nbeanie:coal neck=r_nchain_silver
puffer|Vintertur|Winter walk|Zimowy spacer|m|top=r_nhoodie:cream low=r_wide_denim:sky over=r_puffer:black shoe=r_hiking:caramel:cream hat=r_nbeanie:black
track|Treningsjakke|Track jacket|Bluza sportowa|w|top=r_tee:white low=r_wide_denim:sky over=r_track:blue:white shoe=r_sneaker:white:blue sock=r_sock:white hat=r_headband:white
cosy|Kosekveld|Cosy evening|Przytulny wieczór|w|top=r_longsleeve:blush low=r_sweats:silver shoe=r_bunnyslipper:grey:blush
knit|Strikk og jeans|Knit and jeans|Sweter i dżinsy|w|top=r_knit:cream:cream low=r_straight:denim shoe=r_ankleboot:caramel:cocoa drop=r_esmallhoop
vet|Dyrlege|Vet|Weterynarz|w|top=r_scrubs:teal:cream low=r_joggers:teal over=r_labcoat:white shoe=r_clog:white:teal neck=r_nstethoscope
keeper|Dyrepasser|Animal keeper|Opiekun zwierząt|m|top=r_tee:sage low=r_cargo:olive shoe=r_hiking:caramel:cocoa extra=r_xtreatbag:brown hat=r_cap:olive
walker|Hundelufter|Dog walker|Spacer z psem|w|top=r_nhoodie:sage low=r_leggings:coal shoe=r_runner:white:coral extra=r_xleash:red hat=r_cap:cream
groomer|Hundefrisør|Dog groomer|Psi fryzjer|w|top=r_tee:blush low=r_slim:indigo extra=r_xapron:teal shoe=r_slipon:white
rescue|Redningsteam|Rescue team|Ratownicy|m|top=r_polo:navy low=r_cargo:navy extra=r_xreflex shoe=r_combat:black hat=r_cap:navy
beach|Stranddag|Beach day|Dzień na plaży|m|top=r_camp_palm:sky:white low=r_shorts:cream shoe=r_flipflop:teal:white face=r_gway_dark:black
sun|Sommerkjole|Summer dress|Letnia sukienka|w|top=r_sundress_daisy:sky:white shoe=r_sandal:caramel hat=r_sunhat:beige:cream
lemon|Sitronsommer|Lemon summer|Cytrynowe lato|w|top=r_sundress_lemon:cream:yellow shoe=r_ballet:yellow:white drop=r_eflower
picnic|Piknik|Picnic|Piknik|w|top=r_puff:white low=r_aline_gingham:red:white shoe=r_maryjane:red:white sock=r_anklesock:white
school|Skoledag|School day|Dzień w szkole|m|top=r_sweatshirt:navy:navy low=r_straight:denim shoe=r_hightop:red:white back=r_bbackpack:red:navy
varsity|Collegejakke|College jacket|Kurtka uczelniana|m|top=r_nhoodie:silver low=r_straight:indigo over=r_varsity:wine:cream shoe=r_hightop:white:wine
sailor|Seiler|Sailor|Żeglarz|w|top=r_longsleeve_sailor:white:navy low=r_wide:navy shoe=r_slipon:white hat=r_beret:navy
rain|Regnvær|Rainy day|Deszczowy dzień|w|top=r_sweaterdress_stripes:cream:navy sock=r_tights:navy over=r_rain:yellow shoe=r_rubber:yellow:white
forest|Skogstur|Forest walk|Leśny spacer|m|top=r_plaid:brick:cream low=r_cargo:umber shoe=r_hiking:brown:cream back=r_bbackpack:forest:caramel
garden|Hagearbeid|Gardening|W ogrodzie|w|top=r_tee:cream low=r_ndungaree:denim shoe=r_rubber:sage:cream hat=r_straw:beige:sage
farm|Gårdsdag|Farm day|Dzień na farmie|m|top=r_henley:cream:cream low=r_ndungaree:indigo shoe=r_combat:brown hat=r_cowboyhat:caramel
sport|Joggetur|Morning run|Poranny bieg|w|top=r_tank:coral low=r_bike:black shoe=r_runner:white:coral sock=r_anklesock:white hat=r_sweatband:coral
football|Fotball|Football|Piłka nożna|m|top=r_jersey_w10:royal:white low=r_sportshorts:royal:white shoe=r_football:black:white sock=r_kneesock:royal
basket|Basket|Basketball|Koszykówka|m|top=r_basket_w23:red:white low=r_sportshorts:red:white shoe=r_hightop:white:red sock=r_sock:white
yoga|Yoga|Yoga|Joga|w|top=r_tank:lavender low=r_leggings:plum shoe=r_barefoot back=r_byogamat:lilac
skate|Skater|Skater|Skejt|m|top=r_loosetee:cream low=r_cargo:sand shoe=r_skate:black:white hat=r_capback:brick
denim|Denim på denim|Denim on denim|Dżins na dżinsie|w|top=r_tee:white low=r_wide_denim:denim over=r_denim:denim shoe=r_sneaker:white:white
biker|Skinnjakke|Leather jacket|Skórzana kurtka|w|top=r_tee:white low=r_slim:black over=r_biker:black shoe=r_combat:black face=r_gaviator_dark:black
office|Kontordag|Office day|Dzień w biurze|w|top=r_blouse:white low=r_wide:beige over=r_blazer:beige shoe=r_loafer:cocoa
suit|Pent antrekk|Dressed up|Elegancko|m|top=r_shirt:white:white low=r_straight_velvet:navy over=r_blazer:navy shoe=r_loafer:cocoa neck=r_ntie:wine
date|Middag ute|Dinner out|Kolacja|w|top=r_partydress:wine shoe=r_maryjane:black drop=r_edrop neck=r_npearls
ball|Ballkjole|Ball gown|Suknia balowa|w|top=r_princess:lavender:white shoe=r_ballet:silver drop=r_egem hat=r_tiara_silver
gala|Galla|Gala|Gala|m|top=r_shirt:white:white low=r_straight_velvet:black over=r_ntail:black shoe=r_loafer:black neck=r_nbowtie:black
autumn|Høstdag|Autumn day|Jesienny dzień|w|top=r_nturtle:beige:beige low=r_aline_corduroy:rust over=r_coat:caramel shoe=r_kneeboot:cocoa sock=r_tights:umber
scarf|Skjerf og kåpe|Scarf and coat|Szalik i płaszcz|m|top=r_nturtle:coal:coal low=r_straight:indigo over=r_coat:grey shoe=r_ankleboot:black neck=r_nscarf:wine:cream
snow|Snødag|Snow day|Śnieżny dzień|w|top=r_knit:white:white low=r_leggings:grey over=r_parka:sage shoe=r_snowboot:beige:cream hat=r_bobble:cream:cream wrist=r_wmittens:cream
preppy|Tennisklubb|Tennis club|Klub tenisowy|w|top=r_vsweater:cream:navy low=r_pleated:white shoe=r_sneaker:white:white sock=r_sock:white
retro|Sekstitallet|Sixties|Lata sześćdziesiąte|w|top=r_nturtle:orange:orange low=r_flared_daisy:brown:cream shoe=r_platform:cream face=r_ground_dark:brown
disco|Disko|Disco|Dyskoteka|w|top=r_vest_sequins:silver low=r_flared_sequins:fuchsia shoe=r_platform_sequins:silver drop=r_ebighoop_silver
artist|Kunstner|Artist|Artysta|w|top=r_longsleeve:black low=r_dungshorts:denim shoe=r_combat:cream hat=r_beret:brick sock=r_tights:coal
baker|Baker|Baker|Piekarz|m|top=r_henley:white:white low=r_straight:navy extra=r_xapron_stripes:navy:white shoe=r_slipon:black hat=r_chef:white
photo|Fotograf|Photographer|Fotograf|m|top=r_tee:white low=r_cargo:sand over=r_denimvest:denim shoe=r_sneaker:brown:cream extra=r_xcamera hat=r_bucket:sand
explorer|Oppdager|Explorer|Odkrywca|w|top=r_polo:beige low=r_longshorts:sand shoe=r_hiking:brown hat=r_safari:beige extra=r_xbinoculars sock=r_sock:cream
kawaii|Kattevenn|Cat lover|Miłośnik kotów|w|top=r_tee:white over=r_openhoodie_cat:blush:white low=r_pleated:grey shoe=r_pawslipper:blush hat=r_catears:white
dino|Dinosaur|Dinosaur|Dinozaur|m|top=r_onesie:green:lemon shoe=r_pawslipper:green back=r_bdinotail:green
fairy|Fe|Fairy|Wróżka|w|top=r_tutudress:lilac:white shoe=r_ballet:lilac back=r_bfairy:sky hat=r_flowercrown2:pink:white
pyjama|Pysjamas|Pyjamas|Piżama|m|top=r_onesie:sky:white shoe=r_slipper:navy
galaxy|Stjernekikker|Stargazer|Obserwator gwiazd|w|top=r_galaxy low=r_leggings:black shoe=r_hightop_star:black:white face=r_ground_clear:gold
cowboy|Villa vest|Wild West|Dziki Zachód|m|top=r_shirt_denim:denim low=r_chaps:brown shoe=r_cowboy:caramel:cream hat=r_cowboyhat:brown neck=r_nbandana:red:white
folk|Folkedrakt|Folk costume|Strój ludowy|w|top=r_nbunad:navy:red shoe=r_maryjane:black:silver sock=r_kneesock:white
kimono|Kimono|Kimono|Kimono|w|top=r_kimono:crimson:white low=r_nlongskirt:crimson shoe=r_sandal:black
christmas|Julegenser|Christmas jumper|Świąteczny sweter|m|top=r_nordic:crimson:white low=r_straight:indigo shoe=r_boots:brown:cream hat=r_santahat
newyear|Nyttårsaften|New Year’s Eve|Sylwester|w|top=r_partydress_satin:gold shoe=r_ballet_sequins:gold hat=r_starhat drop=r_estar
halloween|Heksekveld|Witch’s night|Noc czarownic|w|top=r_skater_velvet:black:violet shoe=r_combat:black hat=r_witchhat sock=r_tights_stripes:black:violet
easter|Påskeharen|Easter bunny|Zajączek wielkanocny|w|top=r_nhoodie:lemon low=r_aline:mint shoe=r_bunnyslipper:white:blush hat=r_bunnyears
'''
SLOTS=('top','low','over','shoe','sock','hat','face','drop','neck','wrist','extra','back')
def outfits(P,AT):
 """P: every piece. Unknown pieces and colours are mistakes here and stop the run."""
 out={};names=[]
 for line in TEXT.strip().split('\n'):
  key,nb,en,pl,who,spec=line.split('|');look={};names.append((nb,en,pl))
  for w in spec.split():
   slot,v=w.split('=');k,*c=v.split(':');assert k in P and P[k]['slot']==slot,(key,k);look[slot]=k;own=P[k]['look']
   # One colour given: the hem is the same, soles are pale or dark, and what a print is drawn with stays its own.
   if slot in('drop','face') and not c:continue
   first=AT[c[0]] if c else own.get('a',0);look[slot+'1']=first
   if slot=='drop':continue
   look[slot+'2']=AT[c[1]] if len(c)>1 else own.get('b',0) if slot=='face' or not c or own.get('p') else (AT['cocoa'] if c[0] in('brown','caramel','cocoa','beige') else AT['black'] if c[0]=='black' else AT['white']) if slot=='shoe' else first
  assert 'dress' in P[look['top']] or 'low' in look or P[look['top']]['look']['s'] in DRESS,key
  out[key]=dict(nb=nb,en=en,man=int(who=='m'),look=look)
 return out,names
from shapes import S
DRESS={k for k,d in S.items() if d.get('dress')}
