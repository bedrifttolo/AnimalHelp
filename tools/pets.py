"""Breed list: one row per breed with measurements and coat. Writes content/pets.json and client/domain/breeds.gd.
Looks are our own drawings from general descriptions. No breed has been approved by a breed expert yet."""
import json
from pathlib import Path
def d(id,nb,en,size,coat,marks='',**k):return dict(id=id,nb=nb,en=en,size=size,coat=coat.split(),marks=marks.split(),cat=False,**k)
def c(id,nb,en,size,coat,marks='',**k):
 base=dict(leg=.27,long=.47,chest=(.125,.155),waist=.112,neck=.075,head=.185,muzzle=.052,snout=.062,ear='cat',tail='cat',tails=1.15,thick=.80,eye=1.12,wide=1.04);base.update(k);return dict(id=id,nb=nb,en=en,size=size,coat=coat.split(),marks=marks.split(),cat=True,**base)
DOGS=[
 d('mixed','Blanding','Mixed breed',.92,'cf7a3c 7a3d22 fff0d8','white ears'),
 d('labrador','Labrador','Labrador',1.06,'e6b26a c98a45 f8dfae','ears',thick=1.12,tail='up'),
 d('dachshund','Dachshund','Dachshund',.80,'5a2f22 3f2019 c8783c','tan',leg=.15,long=.72,chest=(.135,.165),waist=.115,head=.19,muzzle=.21,snout=.074,ear='long',ears=.86,tail='whip'),
 d('golden','Golden retriever','Golden Retriever',1.08,'e8ad55 c98336 fbe3b0','',fluff=.8,ruff=.8,tail='plume',tails=1.1,thick=1.08),
 d('beagle','Beagle','Beagle',.86,'c4783a 3b2a26 fffaf0','white saddle socks tip',ear='flop',ears=1.12),
 d('shepherd','Schäferhund','German Shepherd',1.12,'c98f4e 33292a dcae74','saddle darkmuzzle',ear='prick',ears=1.08,muzzle=.19,fluff=.35,tail='down',tails=1.25,neck=.16),
 d('husky','Sibirsk husky','Siberian Husky',1.06,'fdfbf5 6f7b88 ffffff','coat mask',ear='prick',ears=.9,fluff=.55,ruff=.55,tail='curl',tails=1.25,eyes='7cc4ee',pale=0),
 d('collie','Border collie','Border Collie',.98,'2f2d33 232127 fffaf2','white collar tip',fluff=.65,ruff=.6,ear='button',ears=1.05,tail='plume',muzzle=.165),
 d('poodle','Puddel','Poodle',.96,'f3e3cc e0c6a4 fffaf0','ears',curly=1,ear='long',ears=.95,leg=.38,muzzle=.18,snout=.066,tail='up',waist=.12),
 d('corgi','Welsh corgi','Welsh Corgi',.82,'e0923f c0702a fffaf0','white collar',leg=.16,long=.62,ear='prick',ears=1.2,fluff=.35,ruff=.45,tail='stub',thick=1.05),
 d('buhund','Norsk buhund','Norwegian Buhund',.96,'ecc88e c99a5a fdf0d2','chest',ear='prick',fluff=.45,ruff=.4,tail='curl'),
 d('frenchie','Fransk bulldog','French Bulldog',.78,'938680 5f5552 efe6dc','chest darkmuzzle',leg=.21,long=.46,chest=(.185,.19),waist=.15,head=.22,wide=1.1,muzzle=.055,snout=.098,jowl=.5,ear='bat',ears=1.0,tail='stub',thick=1.22,neck=.08),
 d('dalmatian','Dalmatiner','Dalmatian',1.08,'fdfaf3 2a2627 ffffff','spots ears',leg=.39,tail='whip',pale=0),
 d('rottweiler','Rottweiler','Rottweiler',1.12,'29262a 1c1a1d b9682f','tan',thick=1.25,chest=(.20,.225),waist=.165,head=.225,wide=1.06,tail='stub',jowl=.4,ears=.9),
 d('bernese','Berner sennenhund','Bernese Mountain Dog',1.16,'2a262a 1d1a1e fffaf0','berner',fluff=.85,ruff=.8,tail='plume',thick=1.25,chest=(.195,.22),waist=.16),
 d('stbernard','Sankt bernhard','Saint Bernard',1.24,'fffaf0 b8602c ffffff','patches',fluff=.6,ruff=.5,thick=1.35,chest=(.21,.235),waist=.175,head=.24,jowl=.9,tail='down',tails=1.3,snout=.10,pale=0),
 d('pug','Mops','Pug',.70,'e8c795 2e2626 f6e0b6','ears darkmuzzle',leg=.20,long=.44,chest=(.17,.18),waist=.145,head=.22,wide=1.1,muzzle=.045,snout=.095,ear='button',ears=.75,tail='curl',tails=.75,thick=1.08,neck=.07,eye=1.15),
 d('chihuahua','Chihuahua','Chihuahua',.60,'dfa566 b8783c fbeed2','muzzle chest',leg=.27,long=.42,chest=(.13,.15),waist=.105,head=.215,muzzle=.085,snout=.062,ear='bat',ears=1.12,tail='up',thick=.78,eye=1.2,neck=.11),
 d('yorkie','Yorkshireterrier','Yorkshire Terrier',.62,'c98d4c 4b4e5a e8b878','coat',leg=.2,long=.46,skirt=.8,fluff=.6,ruff=.5,beard=.9,ear='prick',ears=.8,muzzle=.09,snout=.066,tail='up'),
 d('maltese','Malteser','Maltese',.62,'fffdf7 f3ead8 ffffff','',leg=.2,long=.46,skirt=.9,fluff=.7,ruff=.6,beard=.6,ear='long',ears=.85,muzzle=.08,snout=.066,tail='curl',pale=0),
 d('pomeranian','Pomeranian','Pomeranian',.62,'f0953c d3742a fde0ae','chest',leg=.19,long=.38,chest=(.18,.2),waist=.17,fluff=1.0,ruff=1.0,ear='prick',ears=.6,muzzle=.075,snout=.058,tail='curl',tails=1.1,thick=.85),
 d('shiba','Shiba inu','Shiba Inu',.84,'e08f43 bb6a28 fff6e6','muzzle chest socks tip',ear='prick',ears=.85,fluff=.4,ruff=.35,tail='curl',tails=1.05),
 d('akita','Akita','Akita',1.12,'e3a262 7a4a30 fffaf0','muzzle chest socks tip back',ear='prick',ears=.75,fluff=.5,ruff=.5,tail='curl',tails=1.35,thick=1.2,wide=1.08,head=.225),
 d('samoyed','Samojed','Samoyed',1.02,'fffefa f4ecdc ffffff','',ear='prick',ears=.72,fluff=1.0,ruff=.95,tail='curl',tails=1.4,thick=1.1,pale=0),
 d('elkhound','Norsk elghund','Norwegian Elkhound',.98,'a9a7a2 4b494c dcd8cc','back darkmuzzle ears',ear='prick',fluff=.55,ruff=.55,tail='curl',tails=1.15),
 d('lundehund','Norsk lundehund','Norwegian Lundehund',.82,'d08c4a 8f5226 fff4de','chest socks collar',ear='prick',ears=1.0,tail='up',leg=.32,thick=.88),
 d('boxer','Bokser','Boxer',1.08,'c9803f 2b2222 fffaf0','darkmuzzle chest socks',muzzle=.075,snout=.105,jowl=.75,ear='button',ears=.95,leg=.38,thick=1.12,chest=(.185,.215),tail='stub',wide=1.04),
 d('doberman','Dobermann','Doberman',1.14,'272327 1b181b b5642e','tan',leg=.42,ear='prick',ears=1.0,muzzle=.21,snout=.076,tail='whip',waist=.12,neck=.19),
 d('greyhound','Greyhound','Greyhound',1.12,'a4a6ad 7c7f88 f1f0ec','chest socks',leg=.44,long=.6,chest=(.145,.215),waist=.095,head=.175,muzzle=.21,snout=.062,ear='rose',tail='whip',tails=1.2,neck=.21,thick=.82),
 d('spaniel','Cocker spaniel','Cocker Spaniel',.84,'b9692f 95491e e6b47c','',ear='long',ears=1.15,fluff=.7,ruff=.45,leg=.27,tail='up',tails=.7),
 d('cavalier','Cavalier','Cavalier King Charles',.74,'fffaf0 a5542a ffffff','patches',ear='long',ears=1.08,fluff=.65,ruff=.35,leg=.25,muzzle=.09,tail='plume',eye=1.12,pale=0,seed=3),
 d('setter','Irsk setter','Irish Setter',1.1,'a8481f 87330f c96b38','',ear='long',ears=.95,fluff=.75,ruff=.5,leg=.40,muzzle=.19,tail='plume',tails=1.15),
 d('schnauzer','Schnauzer','Schnauzer',.80,'6d6e74 3f4046 dcdad2','muzzle socks chest',beard=1.1,ear='button',ears=1.05,tail='stub',muzzle=.13),
 d('westie','West highland terrier','West Highland Terrier',.72,'fffdf6 efe6d4 ffffff','',leg=.2,long=.5,fluff=.6,ruff=.65,beard=.7,ear='prick',ears=.68,muzzle=.10,snout=.07,tail='up',pale=0),
 d('aussie','Australsk gjeterhund','Australian Shepherd',.98,'9fa9b8 34353d fffaf0','merle white',fluff=.7,ruff=.65,ear='button',ears=1.0,tail='stub',eyes='8fcbee'),
 d('newfoundland','Newfoundland','Newfoundland',1.22,'33292a 241c1e 4b3a38','',fluff=.95,ruff=.7,thick=1.4,chest=(.21,.235),waist=.18,head=.24,wide=1.05,jowl=.5,tail='plume',tails=1.2)]
CATS=[
 c('housecat','Huskatt','House cat',.84,'98a0ab 4d5463 f6ead8','tabby muzzle chest socks'),
 c('mainecoon','Maine coon','Maine Coon',1.02,'a87a55 4a3128 f0d9b5','tabby muzzle',fluff=.85,ruff=.9,ear='tuft',ears=1.1,tail='plume',tails=1.35,muzzle=.07,snout=.07),
 c('siamese','Siameser','Siamese',.84,'f3e2c6 4e342d fbf2e0','points',ears=1.25,eyes='5db4f0',head=.17,leg=.30,thick=.7,tail='whip',tails=1.25,muzzle=.062),
 c('forestcat','Norsk skogkatt','Norwegian Forest Cat',1.0,'9c8c74 463c33 fffaf0','tabby white',fluff=.9,ruff=.95,ear='tuft',tail='plume',tails=1.35,eyes='9ccf5a'),
 c('british','Britisk korthår','British Shorthair',.90,'8694a6 6d7b8e a5b1c0','',wide=1.16,head=.2,ears=.76,thick=1.02,chest=(.15,.165),waist=.135,eyes='f0a030',leg=.24,pale=.4),
 c('ragdoll','Ragdoll','Ragdoll',.98,'f7eee0 8b7468 fffdf8','points muzzle chest socks',fluff=.75,ruff=.8,eyes='6ab8f2',tail='plume',tails=1.2),
 c('bengal','Bengal','Bengal',.90,'dc9d50 5a321c fbe6bf','rosette',eyes='a8d060',thick=.85,leg=.29,ears=.92),
 c('persian','Perser','Persian',.86,'f5e2c4 e4c094 fffaf0','',fluff=1.0,ruff=1.0,wide=1.18,muzzle=.022,snout=.062,ears=.6,leg=.20,tail='plume',tails=1.0,eyes='f0a840',chest=(.15,.17),waist=.14),
 c('tuxedo','Smokingkatt','Tuxedo cat',.84,'2b2a31 1f1e24 ffffff','white tip',eyes='b7dc5a'),
 c('orange','Rød huskatt','Orange tabby',.88,'f0a04a c86a22 fff0d6','tabby muzzle chest',eyes='d8b040'),
 c('calico','Trefarget huskatt','Calico',.82,'fffaf2 e8873a ffffff 35302f','calico',eyes='c8c84e',pale=0),
 c('tortie','Skilpaddekatt','Tortoiseshell',.82,'3a2c29 c9702f f0bf7c','tortie',eyes='e0b040',pale=0),
 c('russian','Russian blue','Russian Blue',.84,'8a97a8 717f92 9fabba','',eyes='7ed06a',ears=1.1,leg=.29,thick=.76,pale=.3),
 c('sphynx','Sphynx','Sphynx',.82,'eebfa6 d69a82 f7d6c2','',ears=1.45,head=.175,thick=.7,leg=.29,tail='whip',tails=1.15,waist=.1,eyes='76c4ea',bare=1),
 c('abyssinian','Abessinier','Abyssinian',.84,'c98045 7d4522 e9b57e','back darktip',ears=1.25,leg=.30,thick=.74,eyes='b8cc4c'),
 c('birman','Hellig birma','Birman',.92,'f4e6cf 6a4c40 fffdf8','points socks',fluff=.75,ruff=.75,eyes='58a8ee',tail='plume',tails=1.15),
 c('scottish','Scottish fold','Scottish Fold',.84,'b9b2a8 7f766c ebe4d8','tabby muzzle',wide=1.16,head=.2,ear='button',ears=.72,eyes='e8a838',leg=.23,thick=.92),
 c('somali','Somali','Somali',.90,'cf7f42 7e3f1f f3c798','back darktip chest',fluff=.8,ruff=.7,ears=1.25,tail='plume',tails=1.3,eyes='c2c850'),
 c('turkish','Tyrkisk angora','Turkish Angora',.86,'fffefa f3ecdf ffffff','',fluff=.65,ruff=.6,ears=1.15,tail='plume',tails=1.25,eyes='7cc8f0',leg=.29,pale=0),
 c('black','Svart huskatt','Black cat',.84,'2d2a33 201e26 3d3946','',eyes='f2cf3a',pale=.3),
 c('munchkin','Munchkin','Munchkin',.80,'d8b48a 8a5c3c fff3de','tabby muzzle chest socks',leg=.15,long=.5,eyes='9acb5c'),
 c('manx','Manx','Manx',.88,'8f7f73 453a34 efe2cf','tabby muzzle',tail='stub',tails=.7,wide=1.1,thick=.95,eyes='d6b23c'),
 c('burmese','Burmeser','Burmese',.84,'7a4a35 54301f 9a6448','points',wide=1.1,eyes='f0c23c',ears=.9,pale=.3),
 c('devon','Devon rex','Devon Rex',.80,'c9b8c4 9b8595 f0e4ea','',curly=.42,ears=1.5,head=.17,wide=1.08,leg=.29,thick=.72,eyes='88cf8e',tail='whip')]
# Added in the west coast update. Append to the source lists to keep the original rows stable.
DOGS += [
 d('papillon','Papillon','Papillon',.69,'fff6e9 9c4623 ffffff','patches ears white',leg=.275,long=.43,chest=(.13,.15),waist=.09,head=.17,ear='prick',ears=1.46,tail='plume',tails=1.18,ruff=.72,fluff=.54,muzzle=.108,eye=1.08,seed=8),
 d('toller','Toller','Duck Tolling Retriever',.96,'bb5324 963f21 fff7e8','white socks tip',ear='flop',ears=.88,tail='plume',tails=1.1,fluff=.52,ruff=.52,eyes='945429'),
 d('whippet','Whippet','Whippet',.89,'b7a797 635a54 fffcf2','white collar socks',ear='button',ears=.68,leg=.43,long=.66,chest=(.123,.20),waist=.09,neck=.17,head=.165,snout=.061,muzzle=.215,tail='whip',tails=1.36,thick=.67),
 d('keeshond','Keeshond','Keeshond',.95,'bfb7a6 383238 e7dbbc','saddle darkmuzzle ears',ruff=1,fluff=.94,ear='prick',ears=.80,tail='curl',tails=1.35,thick=1.23,muzzle=.13)]
CATS += [
 c('snowshoe','Snowshoe','Snowshoe',.86,'debe94 58392f fffbf5','points muzzle socks chest',eyes='62b8e1',leg=.28,ears=1.08,thick=.83),
 c('chartreux','Kartuser','Chartreux',.95,'68788c 414e61 b9c3ca','',wide=1.12,thick=1.09,ear='cat',ears=.85,eyes='f29d36',fluff=.38,head=.195),
 c('siberian','Sibirkatt','Siberian',1.02,'bf8253 573722 fff4df','tabby muzzle socks chest',fluff=.91,ruff=.98,tail='plume',tails=1.35,thick=1.12,ear='tuft',eyes='84ae5c'),
 c('oriental','Orientalsk korthår','Oriental Shorthair',.87,'613f36 412925 865442','',leg=.315,long=.52,head=.163,ears=1.55,neck=.095,tail='whip',tails=1.39,thick=.65,eyes='76cc88',muzzle=.069)]
# Special crosses. They only come from a litter with the right parents, never from the pier, and are worth no more than others.
# Crosses that are known to give health problems (folded ears, no tail, bare skin, very flat faces) are left out on purpose.
def x(of,row):return dict(row,of=of.split())
MIXES=[
 x('labrador poodle',d('labradoodle','Labradoodle','Labradoodle',1.02,'d9ad6a b98644 f3dfb4','',curly=.75,fluff=.55,beard=.55,ear='long',ears=.92,tail='plume',tails=.95,leg=.37,muzzle=.16)),
 x('golden poodle',d('goldendoodle','Goldendoodle','Goldendoodle',1.04,'eec07a d39a4e fff0cd','muzzle chest',curly=.65,fluff=.85,ruff=.6,beard=.6,ear='long',ears=.98,tail='plume',tails=1.05)),
 x('poodle spaniel',d('cockapoo','Cockapoo','Cockapoo',.78,'9a5a33 74401f d9a878','muzzle chest',curly=.7,fluff=.7,ruff=.4,beard=.5,ear='long',ears=1.12,leg=.26,tail='up',tails=.8,muzzle=.115,eye=1.08)),
 x('cavalier poodle',d('cavapoo','Cavapoo','Cavapoo',.70,'c9713a a5532a fff6ea','white chest',curly=.65,fluff=.75,ruff=.4,beard=.45,ear='long',ears=1.05,leg=.24,muzzle=.09,tail='plume',tails=.8,eye=1.14)),
 x('maltese poodle',d('maltipoo','Maltipoo','Maltipoo',.60,'fbe9cf e8cba2 fffaf0','',curly=.8,fluff=.7,ruff=.4,beard=.55,ear='long',ears=.82,leg=.22,long=.44,muzzle=.075,snout=.062,tail='up',tails=.8,eye=1.16)),
 x('beagle pug',d('puggle','Puggle','Puggle',.78,'d9a860 4a3228 f6e2bb','darkmuzzle chest',leg=.25,long=.52,chest=(.165,.185),waist=.135,head=.212,muzzle=.10,snout=.09,ear='flop',ears=.95,tail='curl',tails=.85,jowl=.3)),
 x('husky pomeranian',d('pomsky','Pomsky','Pomsky',.70,'fbf8f1 7a7f8e ffffff','coat mask',leg=.22,long=.44,fluff=.9,ruff=.9,ear='prick',ears=.72,muzzle=.09,snout=.064,tail='curl',tails=1.2,eyes='78c8ee',pale=0,eye=1.1)),
 x('chihuahua dachshund',d('chiweenie','Chiweenie','Chiweenie',.64,'b06a38 6d3a20 eec28c','muzzle chest',leg=.16,long=.6,chest=(.13,.155),waist=.11,head=.2,muzzle=.125,snout=.064,ear='bat',ears=.98,tail='whip',eye=1.1)),
 x('corgi husky',d('horgi','Horgi','Horgi',.84,'8b8f99 4c505b fffaf2','back mask white',leg=.17,long=.62,fluff=.5,ruff=.55,ear='prick',ears=1.12,tail='curl',tails=1.0,eyes='8accec',thick=1.05)),
 x('poodle schnauzer',d('schnoodle','Schnoodle','Schnoodle',.76,'8d8c90 5c5c63 e3e0d8','muzzle socks chest',curly=.7,fluff=.5,beard=1.0,ear='button',ears=1.05,tail='up',tails=.75,muzzle=.12,leg=.29)),
 x('bernese poodle',d('bernedoodle','Bernedoodle','Bernedoodle',1.10,'2a262a b5642e fffaf0','tan2 white',curly=.6,fluff=.85,ruff=.7,beard=.55,ear='long',ears=1.0,tail='plume',tails=1.1,thick=1.15)),
 x('maltese yorkie',d('morkie','Morkie','Morkie',.60,'e2c08e 6f665f fff3da','back',leg=.2,long=.44,skirt=.75,fluff=.65,ruff=.55,beard=.8,ear='button',ears=.85,muzzle=.082,snout=.064,tail='curl',tails=.85,eye=1.12)),
 x('husky shepherd',d('shepsky','Shepsky','Shepsky',1.12,'d8c3a4 3a3540 fbf3e4','saddle mask chest',ear='prick',ears=1.0,fluff=.5,ruff=.5,tail='down',tails=1.25,muzzle=.175,eyes='84c8ec')),
 x('corgi labrador',d('corgidor','Corgidor','Corgidor',.88,'e3ad62 bf8240 fbeccb','chest socks',leg=.18,long=.66,ear='button',ears=1.1,tail='up',tails=.95,thick=1.12,chest=(.17,.2))),
 x('collie labrador',d('borador','Borador','Borador',1.02,'2c2a2f 201e23 fffaf2','chest socks tip',ear='flop',ears=.95,fluff=.3,tail='plume',tails=1.05,thick=1.04)),
 x('dalmatian labrador',d('dalmador','Dalmador','Dalmador',1.06,'fff7e6 6d4a34 ffffff','spots ears',thick=1.06,leg=.36,tail='up',seed=5,pale=0)),
 x('aussie poodle',d('aussiedoodle','Aussiedoodle','Aussiedoodle',.92,'a7b0bd 3c3d46 fffaf0','merle white',curly=.65,fluff=.7,ruff=.5,beard=.5,ear='long',ears=.9,tail='plume',tails=.9,eyes='8fcbee',seed=4)),
 x('beagle cavalier',d('beaglier','Beaglier','Beaglier',.76,'c7763a 8a4a26 fffaf0','white saddle tip',ear='long',ears=1.05,fluff=.3,leg=.27,muzzle=.11,tail='up',tails=.95,eye=1.1)),
 x('persian siamese',c('himalayan','Himalaya','Himalayan',.88,'f8ecd9 5d443a fffaf0','points',fluff=1.0,ruff=1.0,wide=1.14,muzzle=.034,snout=.062,ears=.66,leg=.21,tail='plume',tails=1.05,eyes='5db4f0',chest=(.15,.17),waist=.14)),
 x('burmese siamese',c('tonkinese','Tonkineser','Tonkinese',.86,'c9a488 6b4636 ead2bd','points',ears=1.08,eyes='6fd0c8',head=.178,leg=.285,tail='whip',tails=1.2,muzzle=.058)),
 x('burmese persian',c('burmilla','Burmilla','Burmilla',.86,'e9e6e0 a9a7a8 ffffff','back darktip',wide=1.1,ears=.92,eyes='8fd080',fluff=.2,pale=.2)),
 x('abyssinian siamese',c('ocicat','Ocicat','Ocicat',.92,'e2b987 6d4428 fbe9cf','rosette tabby',eyes='c9b44c',ears=1.06,leg=.29,thick=.8,seed=6)),
 x('british persian',c('britishlong','Britisk langhår','British Longhair',.94,'9aa6b6 7b8798 c4cdd8','',wide=1.17,head=.2,ears=.7,fluff=.85,ruff=.9,leg=.23,thick=1.02,tail='plume',tails=1.1,eyes='f0a030',chest=(.15,.167),waist=.137,pale=.4)),
 x('black siamese',c('havana','Havana','Havana Brown',.86,'5c3324 42231a 7e4a34','',ears=1.2,eyes='7fcf5e',head=.176,leg=.29,thick=.76,tail='whip',tails=1.2,muzzle=.06,pale=.2)),
 x('siamese turkish',c('balinese','Balineser','Balinese',.88,'f6e8d2 7a5a48 fffaf0','points',fluff=.55,ruff=.5,ears=1.22,eyes='5db4f0',head=.172,leg=.29,tail='plume',tails=1.35,thick=.74)),
 x('bengal housecat',c('toyger','Toyger','Toyger',.88,'e79a45 4a2a1a fde9c8','tabby muzzle chest',ears=.86,eyes='c9b040',thick=.88,leg=.265,seed=9)),
 x('forestcat russian',c('nebelung','Nebelung','Nebelung',.94,'8492a5 66748a a9b6c6','',fluff=.85,ruff=.85,ears=1.05,eyes='8fd46a',leg=.28,tail='plume',tails=1.35,pale=.35))]
# A breed from the pier can also come from a litter.
KNOWN={'snowshoe':('siamese','tuxedo')}
def fit(x):
 '''Where a collar and a hat sit, from the same measurements as the sculptor: neck z, y, radius, head z, y, radius.'''
 g=lambda k,v:x.get(k,v);cx,cz=g('chest',(.165,.20));F=g('fluff',0);L=g('long',.56);hr=g('head',.205);z=g('leg',.34)+cz*.62;y0=-L/2;n=g('neck',.13)
 hc=(y0-.075-n*.45,z+cz*.55+n+hr*.55);nb=(y0,z+.012+cz*.5);u=.46
 return [round(v,4) for v in(-(nb[0]*(1-u)+(hc[0]+.05)*u),nb[1]*(1-u)+(hc[1]-.05)*u,(cx*(1+F*.12)*.74*(1+F*.2))*(1-u)+hr*.62*u+.012,-hc[0],hc[1],hr)]
def recipes():
 out={'+'.join(x['of']):x['id'] for x in MIXES};out.update({'+'.join(v):k for k,v in KNOWN.items()})
 assert all(k.split('+')==sorted(k.split('+')) for k in out) and len(out)==len(MIXES)+len(KNOWN)
 return out
def main():
 for x in DOGS+CATS+MIXES:
  # Swiss colours: black coat, white blaze and chest, rust between.
  if 'berner' in x['marks']:x['marks']=['tan2','white'];x['coat']=['2a262a','b5642e','fffaf0']
 Path('content/pets.json').write_text(json.dumps(DOGS+CATS+MIXES,ensure_ascii=False,indent=1)+'\n')
 row=lambda x:json.dumps({'id':x['id'],'nb':x['nb'],'en':x['en'],'size':x['size'],'coat':x['coat'][0],'mark':x['coat'][1],'eyes':x.get('eyes','5a3320' if not x['cat'] else 'b9cf52'),'nose':'2b2226' if not x['cat'] or x['id'] in('black','tuxedo','burmese','siamese','ragdoll','birman') else 'd98a86','fit':fit(x),'leg':x.get('leg',.34),'belly':round(x.get('leg',.34)-.38*x.get('chest',(0,.2))[1]-.012,3),'fluff':x.get('fluff',0),'bare':x.get('bare',0),**({'of':x['of'],'cat':x['cat']} if 'of' in x else {})},ensure_ascii=False)
 Path('client/domain/breeds.gd').write_text('extends RefCounted\n# Made by tools/pets.py. Visual candidates only; no breed is expert approved.\nconst DOGS = [\n\t'+',\n\t'.join(map(row,DOGS))+'\n]\nconst CATS = [\n\t'+',\n\t'.join(map(row,CATS))+'\n]\nconst MIXES = [\n\t'+',\n\t'.join(map(row,MIXES))+'\n]\n# Parents in alphabetical order, and what their young may become.\nconst RECIPES = '+json.dumps(recipes())+'\n')
 print(len(DOGS),'dogs',len(CATS),'cats',len(MIXES),'crosses')
if __name__=='__main__':main()
