"""content/people.json -> client/domain/people.gd: everybody who lives in or visits the game, as a look over the same
wardrobe the player has. Colours become the nearest in the lists, and what the description leaves open (nose, brows,
mouth, what else they wear) is drawn from the name, so a person is always the same."""
import json,sys,zlib
from random import Random
sys.path[:0]=['tools','tools/avatar']
import robe
A=robe.CAT.AT;people=json.load(open('content/people.json'))
rgb=lambda c:[int(c[i:i+2],16) for i in(0,2,4)]
near=lambda c,all_:min(range(len(all_)),key=lambda i:sum(w*(x-y)**2 for w,x,y in zip((3,4,2),rgb(c),rgb(all_[i]))))
HERS=dict(short=['pixie','bobfringe','aline','curlybob'],wavy=['wavy','curtain','mermaid','sidewave','halfup'],curly=['curly','curlybob','ringlets','curlytail'],crop=['pixie','shortafro'],bob=['bob','wavybob','bobfringe','aline','chinfringe','flip'],tail=['tail','hightail','lowtail','sidetail','bubbletail'],long=['long','longfringe','layered','sleek','hime'],braids=['braids','frenchbraids','braid','sidebraid','boxbraids'],spiky=['pixie','wolf'],bun=['bun','messybun','lowbun','halfbun','spacebuns','crownbraid'],bald=['buzz'],pigtails=['pigtails','highpigs','frenchbraids'],scarf=['long'],afro=['afro','afropuffs','bigafro','afropuff'])
HIS=dict(short=['short','sidepart','quiff','fringeup','slick','undercut','caesar'],wavy=['fringeup','wolf','shag'],curly=['curlytop','shortafro','curly'],crop=['crop','french','fade','buzz'],bob=['bowl','emo'],tail=['topknot','lowtail'],long=['mullet','long'],braids=['cornrows','locs','shortlocs'],spiky=['spiky','anime','fauxhawk','mohawk','fringeup'],bun=['topknot'],bald=['balding','buzz'],pigtails=['short'],scarf=['short'],afro=['afro','hightop','shortafro'])
WOMAN=set('long wavy bob bun tail pigtails braids scarf afro curly'.split())
TOPS=dict(tee=['r_tee','r_vneck','r_loosetee','r_raglan','r_longsleeve','r_henley','r_polo'],shirt=['r_shirt','r_shirt_denim','r_shirt_tartan','r_shirt_gingham','r_shirt_corduroy'],sweater=['r_sweater','r_sweater_fairisle','r_sweater_zigzag','r_vsweater','r_knitvest_argyle','r_sweatshirt'],hoodie=['r_nhoodie','r_nhoodie_dog','r_nhoodie_wwoof','r_sweatshirt'],turtle=['r_nturtle','r_nturtle_stripes','r_cowl'],jacket=['r_tee','r_longsleeve','r_shirt'],scrubs=['r_scrubs'])
PRINT=dict(stripes=['r_teestripe','r_longsleeve_sailor','r_longsleeve_trio'],plaid=['r_plaid','r_shirt_tartan','r_shirt_gingham'],dots=['r_dots','r_tee_dots'],heart=['r_teeheart','r_sweater_heart'],knit=['r_sweater','r_sweater_fairisle','r_sweater_star'],block=['r_raglan','r_tee_widestripes','r_nturtle_stripes'])
OVER=['r_denim','r_bomber','r_puffer','r_fleece','r_openhoodie','r_cardigan','r_parka','r_track','r_varsity','r_blazer','r_biker','r_puffvest']
LOW=dict(her=['r_slim','r_straight','r_rolled','r_joggers','r_leggings','r_flared','r_nwide'],his=['r_straight','r_slim','r_cargo','r_joggers','r_rolled'],shorts=['r_shorts','r_longshorts','r_shorts_denim'],skirt=['r_aline','r_pleated','r_denimskirt','r_midi','r_aline_gingham','r_tiered'],dress=['r_teedress_stripes','r_skater','r_sundress_daisy','r_shirtdress','r_skater_bigdots','r_shirtdress_gingham'])
SHOES=['r_sneaker','r_sneaker','r_nhightop','r_runner','r_slipon','r_boots','r_ankleboot','r_hiking','r_combat','r_rubber','r_maryjane','r_loafer']
P=robe.P;ok=lambda k:k if k in P else P[k]
def pick(r,l):
 l=[k for k in l if k in P];assert l;return l[r.randrange(len(l))]
def look(p):
 r=Random(zlib.crc32(p['id'].encode()));L=dict(robe.START);L['shoe']='';child=p.get('age')=='child';old=p.get('age')=='senior';her=p['style'] in WOMAN if 'man' not in p else not p['man']
 def put(slot,k,a=None,b=None):
  l=P[k]['look'];L[slot]=k
  if slot+'1' in L and slot in robe_slots:L[slot+'1']=near(a,robe.CLOTH) if a else l.get('a',0)
  if slot+'2' in L:L[slot+'2']=near(b,robe.CLOTH) if b else l.get('b',0)
 L['man']=0 if her else 1;L['skin']=near(p['skin'],robe.SKIN);L['tint']=near(p['hair'],robe.HAIRS);L['eyes']=near(p.get('eyes','5b3a22'),robe.EYES)
 cut=(HERS if her else HIS)[p['style']];cut=cut[r.randrange(len(cut))];L['hair']='r_'+cut if 'r_'+cut in P and P['r_'+cut]['slot']=='hair' else 'r_h'+cut
 if old and cut in('mohawk','anime','fauxhawk'):L['hair']='r_hbalding'
 L['shape']=r.choice([1,6,11,0] if child else [0,0,1,2,2,5,6,8,10] if her else [0,3,4,5,6,7,9,10,11]);L['nose']=r.choice(range(12)) if not child else r.choice([1,2,7,2]);L['ear']=r.choice([0,0,0,1,2,3]);L['eye']=r.choice([0,1,2,3,4,5,6,8,9,10,11] if not child else [1,2,9,0]);L['eyesize']=r.choice([1,2,2,3]) if not child else 4;L['eyegap']=r.choice([1,2,2,3]);L['eyetilt']=r.choice([1,2,2,3])
 L['brow']=r.choice([0,2,4,5,9,8] if her else [0,1,3,6,5,10,3]) if not child else r.choice([0,4,8]);L['mouth']=r.choice([0,1,2,3,5,6,7,9] if her else [0,2,3,4,6,5,9,10,0]) if not child else r.choice([3,8,9,0]);L['lash']=(1 if r.random()<.75 else 2) if her else 0
 if her and not child:L['lips']=r.choice([0,0,0,1,2,4,5,6,10]);L['shade']=r.choice([0,0,0,0,1,2,3,9]);L['liner']=r.choice([0,0,1])
 L['blush']=r.choice([0,1,1,2]) if not child else 3;L['freckles']=int(bool(p.get('freckles')));L['mole']=r.choice([0]*8+[1,2,3]);L['age']=(r.choice([2,3]) if old else r.choice([0,0,1])) if not child else 0;b=p.get('build') or 1;L['build']=3 if b>=1.13 else 2 if b>=1.04 else 1 if b<.97 else r.choice([0,0,4 if not her else 0,5 if not her else 2]);L['tall']=r.choice([1,2,2,3]+([0] if her else [4]))
 if old:L['brow1']=L['tint']+1
 beard=p.get('beard')
 if beard and not her:L['beard']=r.choice(['r_stubble','r_xgoatee','r_xmustache'] if beard<.75 else ['r_beard','r_xboxed','r_xhandlebar'] if beard<1.2 else ['r_xlong','r_beard','r_xwalrus'])
 low=p.get('legs');sec=p.get('second');robe_top=TOPS[p['shirt']];pt=p.get('pattern')
 put('top',pick(r,PRINT[pt] if pt else robe_top),p['top'],sec)
 if p['shirt']=='jacket':put('over',pick(r,OVER),p['top'],sec);L['top1']=near(sec or 'fff3dc',robe.CLOTH)
 if low=='dress' or low=='skirt' and r.random()<.35:put('top',pick(r,LOW['dress']),p['top'],sec)
 put('low',pick(r,LOW['shorts' if low=='shorts' else 'skirt' if low in('skirt','dress') else 'her' if her else 'his']),p['low'],None)
 put('shoe',pick(r,SHOES if not her else SHOES+['r_ballet','r_maryjane','r_ankleboot']),p.get('shoe'),None)
 if low in('skirt','dress','shorts') and r.random()<.7:put('sock',pick(r,['r_sock','r_anklesock','r_kneesock','r_sock_stripes','r_tights']))
 for x in p.get('extra') or []:
  if x=='bag':put('extra',pick(r,['r_xbag','r_xcrossbody','r_xtote','r_xtote_paw']))
  if x=='scarf':put('neck',pick(r,['r_nscarf','r_nscarf_stripes','r_nbandana','r_nsnood']),sec)
  if x=='camera':put('extra','r_xcamera')
  if x=='apron':put('extra','r_xapron',sec)
  if x=='dungaree':put('low',pick(r,['r_ndungaree','r_dungaree','r_ndungaree_corduroy','r_dungshorts']),p['low'])
  if x=='vest':put('over','r_puffvest',sec)
  if x=='coat':put('over','r_labcoat')
 if p.get('glasses'):put('face',pick(r,['r_ground_clear','r_gsquare_clear','r_gway_clear','r_goval_clear','r_gcateye_clear' if her else 'r_gbig_clear']),p['glasses'],None)
 h=p.get('hat')
 if h:
  put('hat',dict(cap='r_cap',straw='r_straw',beanie='r_beanie',helmet='r_bikehelmet').get(h[0],'r_cap'),h[1],h[1])
 elif p['style']=='scarf':put('hat','r_headscarf',sec)
 elif not old and r.random()<.16:put('hat',pick(r,['r_headband','r_hairbow','r_bowband','r_bandana'] if her else ['r_cap','r_capback','r_nbeanie']))
 if her and not child and r.random()<.6:put('drop',pick(r,['r_estud','r_esmallhoop','r_ehoop','r_epearl','r_epaw','r_eheart','r_edrop']))
 if r.random()<.30 and 'neck' in L and not L['neck']:put('neck',pick(r,['r_npaw','r_nheart','r_nchain','r_nbeads'] if her else ['r_nchain','r_npaw','r_nlanyard']))
 if r.random()<.45 and robe.CAT.cover(P[L['top']]['look']['s'])['arm']<.8 and not L['over']:put('wrist',pick(r,['r_wwatch','r_wfriend','r_wbeads','r_wbangle' if her else 'r_wsweat']))
 if child and r.random()<.35:put('back',pick(r,['r_bbackpack','r_bschoolbag','r_bminipack']))
 # Hands on the colours: the same bright shirt and jacket would melt into one.
 if L['over'] and L['over1']==L['top1']:L['top1']=A['cream'] if L['over1']!=A['cream'] else A['navy']
 return {k:v for k,v in L.items() if v!=robe.START[k] or k in('top','low','shoe','hair','skin','tint','eyes','man')}
robe_slots={'top','low','shoe','hat','face','extra','over','sock','drop','neck','wrist','back'}
if __name__=='__main__':
 o='extends RefCounted\n# Everybody in the game and what they look like. Made by tools/people.py from content/people.json.\nconst ALL = {\n'
 o+=',\n'.join('\t"%s": {"child": %s, "senior": %s, "look": %s}'%(p['id'],str(p.get('age')=='child').lower(),str(p.get('age')=='senior').lower(),json.dumps(p.get('whole') or look(p)|p.get('look',{}))) for p in people)
 open('client/domain/people.gd','w').write(o+'\n}\n');print(len(people),'people')
