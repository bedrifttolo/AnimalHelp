"""Health: what the vet's corner has, what is used up, and what can happen to an animal that lives an ordinary life.
Prices are whole coins, times are hours. An animal is never left without help because the money is gone: see server/health.ts."""
# Lasts for ever. key, nb, en, level, coins, what it does nb, en
GEAR=[('thermo','Termometer','Thermometer',4,90,'Viser om noen har feber.','Shows if somebody has a fever.'),
('tweezers','Pinsett','Tweezers',4,80,'Får ut torner og flått.','Gets thorns and ticks out.'),
('brush','Tannbørste','Toothbrush',6,120,'Børster bort tannstein.','Brushes tartar away.'),
('earlight','Ørelys','Ear light',8,260,'Ser inn i ørene før du renser dem.','Looks into the ears before you clean them.'),
('stetho','Stetoskop','Stethoscope',10,440,'Åpner den store helsesjekken.','Opens the full check-up.'),
('sonic','Elektrisk tannbørste','Sonic toothbrush',22,3900,'Børster dobbelt så fort, og tannsteinen kommer saktere tilbake.','Brushes twice as fast, and tartar comes back more slowly.'),
('microscope','Mikroskop','Microscope',30,9800,'En helsesjekk varer dobbelt så lenge.','A check-up lasts twice as long.'),
('healinglamp','Varmelampe','Healing lamp',38,18000,'Sår og vond pote blir bra på halve tiden.','Cuts and sore paws heal in half the time.'),
('xray','Røntgenapparat','X-ray machine',50,38000,'Finner ting tidlig, så det skjer sjeldnere noe.','Finds things early, so less goes wrong.')]
# Used up. key, nb, en, level, coins
STOCK=[('dose','Vaksinedose','Vaccine dose',1,28),('cream','Sårsalve','Healing cream',4,16),('bandage','Bandasje','Bandage',4,14),('medicine','Medisin','Medicine',4,26),('icepack','Kuldepose','Cold pack',4,12),
('paste','Tannkrem','Toothpaste',6,9),('drops','Øre- og øyedråper','Ear and eye drops',8,12),('wormtab','Ormekur','Worm and flea tablet',10,24)]
# What the vet leaves in the cupboard for free the first time.
FIRST=dict(gear=['thermo','tweezers'],stock=dict(dose=6,cream=2,bandage=2,medicine=1,icepack=1))
# Things that happen. key, nb, en, what is wrong nb, en, who, seasons, where on the body, hours of rest afterwards, weight, steps: tool and what it uses.
# Tools: tweezers, clean, cream, wrap, thermo, pill, ice, feel, drops, towel
HURTS=[('thorn','Torn i poten','Thorn in the paw','har tråkket på en torn og halter.','stepped on a thorn and is limping.','any','sua','paw',3,3,[('tweezers',''),('cream','cream'),('wrap','bandage')]),
('shell','Skar seg på et skjell','Cut on a sea shell','skar poten på et skarpt skjell i fjæra.','cut a paw on a sharp shell by the shore.','any','wsua','paw',4,2,[('clean',''),('cream','cream'),('wrap','bandage')]),
('tick','Flått bak øret','Tick behind the ear','har fått en flått bak øret.','has a tick behind the ear.','any','su','ear',0,2,[('tweezers',''),('cream','cream')]),
('sting','Bistikk på snuten','Bee sting on the nose','stakk snuten i en blomst med en bie i.','put its nose in a flower with a bee inside.','any','su','nose',1,2,[('tweezers',''),('ice','icepack')]),
('tummy','Vondt i magen','Upset tummy','har spist noe rart og vil helst ligge.','ate something odd and would rather lie down.','any','wsua','belly',4,3,[('thermo',''),('pill','medicine'),('feel','')]),
('fever','Feber','Fever','er varm og slapp. Ta temperaturen.','is warm and limp. Take its temperature.','any','wsua','head',6,2,[('thermo',''),('pill','medicine'),('ice','icepack'),('thermo','')]),
('sprain','Vridd pote','Sprained paw','landet skjevt i leken og løfter på poten.','landed badly while playing and holds up a paw.','any','wsua','paw',6,2,[('feel',''),('ice','icepack'),('wrap','bandage')]),
('eye','Sand i øyet','Sand in the eye','fikk sand i øyet og blunker hele tiden.','got sand in one eye and keeps blinking.','any','sua','eye',1,2,[('clean',''),('drops','drops')]),
('snowball','Snøklumper under potene','Snow clumps under the paws','har snøklumper mellom tærne.','has clumps of snow between its toes.','any','w','paw',1,3,[('towel',''),('cream','cream')]),
('claw','Knekt klo','Broken claw','har knekt en klo i løpingen.','broke a claw while running.','any','wsua','paw',3,2,[('clean',''),('wrap','bandage')])]
# Nobody has to own a thing to help: the vet lends out hers for a few coins each time.
BORROW=dict(brush=30,earlight=60)
def data():
 return dict(clinic=dict(borrow=BORROW,gear={g[0]:dict(nb=g[1],en=g[2],level=g[3],price=g[4],gems=0,line_nb=g[5],line_en=g[6]) for g in GEAR},
  stock={k[0]:dict(nb=k[1],en=k[2],level=k[3],price=k[4]) for k in STOCK},first=FIRST,
  hurts=[dict(id=h[0],nb=h[1],en=h[2],line_nb=h[3],line_en=h[4],who=h[5],when=h[6],spot=h[7],rest=h[8],weight=h[9],steps=[list(q) for q in h[10]]) for h in HURTS]))
def verify():
 gear={g[0] for g in GEAR};stock={k[0]:k for k in STOCK}
 for h in HURTS:
  assert 2<=len(h[10])<=4,h
  for tool,use in h[10]:assert tool in('tweezers','clean','cream','wrap','thermo','pill','ice','feel','drops','towel') and (not use or use in stock),h
 assert set(FIRST['gear'])<=gear and set(FIRST['stock'])<=set(stock)
 for s in 'wsua':assert sum(h[9] for h in HURTS if s in h[6])>=8,s
