import re,csv
from pathlib import Path
milestones=[0,0,2,2,6,2,2,9,4,4,7,3,3,0,8,10,11]
proof=['','docs/STATUS.md','client/views/harbor.gd','art/previews/step0.png','client/domain/stories.gd','server/game.ts','server/game.ts','docs/economy.csv','content/levels.json','client/views/village.gd','server/community.ts','art/source','client/views/harbor.gd','infra/compose.yaml','server/store.ts','docs/ACCEPTANCE.md','docs/DEPENDENCIES.md']
test=['','make test','A01','A01','A03 A04 A12','A04 A05','A02 A03 A07','A05 A06 A09','A16','A09 A16','A11 A16','A12 A13','A01 A08 A15','A07 A08 A14','A07 A10 A11','A01–A16','Kilderevisjon']
section=0
with open('docs/TASKS.tsv','w') as f:
 out=csv.writer(f,delimiter='\t')
 out.writerow(['ID','BRIEF linje','krav','fase','avhengig av','test','arbeidsfil','status for full kontroll'])
 for i,line in enumerate(Path('docs/BRIEF.md').read_text().splitlines(),1):
  h=re.match(r'## (\d+)',line)
  if h:section=int(h[1])
  if not section or not line or line.startswith(('#','|---','~~~')):continue
  phase=milestones[section]
  status='PLANLAGT'
  if section==8 and re.match(r'\| \d+ \|',line):status='IMPLEMENTERT (data)'
  if section==15 and '**A' in line:status='Se ACCEPTANCE.md'
  out.writerow([f'K{section:02}.{i:03}',i,line,'M'+str(phase),'M'+str(phase-1) if phase else '-',test[section],proof[section],status])
