"""Every shape a piece of clothing can have, and what it hides of the body. Plain Python: read by the tailor (Blender),
by the catalogue (tools/robe.py) and through it by the game.
arm: how far down the arm it reaches, 0 at the shoulder, 1 the elbow, 2 the wrist. leg: from and to, 0 the hip, 1 the
knee, 2 the ankle. trunk: from and to, in metres above the ground."""
ARM_L=(.215,.196);LEG_L=(.265,.26)
def along(to,L):return round((to*L[0] if to<=1 else L[0]+(to-1)*L[1])/sum(L),3)
S={}
def shape(key,slot,arm=0,leg=(0,0),trunk=(.68,.99),**k):S[key]=dict(slot=slot,arm=arm,leg=leg,trunk=trunk,**k)
# ------------------------------------------------ tops
for k,a in dict(tee=.62,loosetee=.80,longsleeve=1.95,raglan=1.95,vneck=.60,polo=.62,shirt=1.95,camp=.66,blouse=.70,puff=.60,tank=0,vest=0,sweater=1.96,vsweater=1.96,turtle=1.95,hoodie=1.96,sweatshirt=1.96,jersey=.86,basket=0,scrubs=.72,wrap=1.55,peplum=.55,tunic=1.5,ruffle=.45,kimono=1.6,knitvest=1.95,henley=1.95,cowl=1.95).items():shape(k,'top',a,trunk=(.68,.90 if k in('tank','basket','vest') else .95 if k in('vneck','wrap','kimono','jersey','scrubs','vsweater','camp') else 1.02))
# How far down a top hangs. Trousers are hidden above it; a skirt is worn over it instead.
for k,z in dict(loosetee=.565,basket=.56,jersey=.565,scrubs=.56,hoodie=.59,shirt=.585,camp=.585,wrap=.59,kimono=.56,tunic=.50,peplum=.575,ruffle=.575).items():S[k]['hem']=z
# Dresses and suits take the place of trousers too.
for k,a,l in [('teedress',.62,.62),('sundress',0,.70),('skater',.55,.62),('gown',.0,1.86),('shirtdress',1.2,.74),('princess',.45,1.80),('pinafore',1.95,.66),('sweaterdress',1.95,.60),('maxi',0,1.80),('tutudress',0,.60),('bunad',1.95,1.72),('robe',1.7,1.80),('partydress',.40,.72)]:shape(k,'top',a,(0,l),(.45,1.0 if a and k not in('robe',) else .90),dress=True,skirt=l)
for k,a,l in [('jumpsuit',.62,1.93),('boiler',1.95,1.93),('playsuit',.55,.62),('onesie',1.96,1.94),('skisuit',1.96,1.94)]:shape(k,'top',a,(0,l),(.45,.95),dress=True)
# ------------------------------------------------ over them
for k,a in dict(denim=1.95,bomber=1.96,puffer=1.96,rain=1.96,blazer=1.96,coat=1.96,parka=1.96,biker=1.95,fleece=1.96,cardigan=1.96,openhoodie=1.96,puffvest=0,varsity=1.96,labcoat=1.94,poncho=1.2,track=1.96,denimvest=0,waistcoat=0,longcardigan=1.96,tail=1.96).items():shape(k,'over',a,trunk=(0,0))
# ------------------------------------------------ below the waist
for k,l in dict(slim=1.93,straight=1.95,wide=1.96,flared=1.96,joggers=1.88,cargo=1.93,rolled=1.72,shorts=.70,longshorts=.98,bike=.74,leggings=1.95,balloon=1.86,culottes=1.42,sweats=1.92,dungaree=1.90,dungshorts=.72,ripped=1.93,sidestripe=1.93,sportshorts=.62,chaps=1.94).items():shape(k,'low',0,(0,l),(.45,.70),bib=k.startswith('dung'))
for k,l in dict(aline=.62,pleated=.62,mini=.50,midi=1.25,longskirt=1.78,tutu=.62,pencil=.86,tiered=1.30,wrapskirt=.88,dungdress=.62,denimskirt=.55,bubble=.55,highlow=1.1).items():shape(k,'low',0,(0,l),(.45,.70),skirt=l,bib=k=='dungdress')
S['highlow']['leg']=(0,.70)
BARE=('sandal','flipflop','barefoot','ballet','maryjane','loafer','clog','slipper','slipon','bunnyslipper','pawslipper')
# ------------------------------------------------ feet: up to where on the leg they reach, and whether toes show
for k,l in dict(sneaker=1.99,hightop=1.84,runner=1.99,slipon=2.0,ankleboot=1.80,rubber=1.42,hiking=1.78,combat=1.62,loafer=2.0,ballet=2.0,maryjane=2.0,sandal=2.0,slipper=2.0,bunnyslipper=2.0,cowboy=1.45,furboot=1.62,skate=1.98,football=1.98,clog=2.0,flipflop=2.0,rollers=1.80,snowboot=1.55,kneeboot=1.18,platform=1.98,barefoot=2.0,pawslipper=2.0,lightup=1.97).items():shape(k,'shoe',leg=(l,2.3 if k not in BARE else 0),trunk=(0,0),bare=k in BARE)
for k,l in dict(anklesock=1.84,sock=1.58,kneesock=1.08,overknee=.72,tights=.0,legwarmer=1.2).items():shape(k,'sock',leg=(l,2.3 if k!='legwarmer' else 1.85),trunk=(0,0))
def cover(key):
 d=S[key];return dict(arm=along(d['arm'],ARM_L),leg=[along(d['leg'][0],LEG_L),along(d['leg'][1],LEG_L)] if d['leg'][1] else [0,0],trunk=list(d['trunk']))
if __name__=='__main__':
 import json;print(json.dumps({k:{**d,**cover(k)} for k,d in S.items()}))
