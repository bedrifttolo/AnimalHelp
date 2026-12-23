"""Collects where every chimney ends, as the model builder found it. Writes client/domain/vents.gd."""
from pathlib import Path
rows=sorted((f.name,f.read_text()) for f in Path('.local/vents').iterdir())
Path('client/domain/vents.gd').write_text('extends RefCounted\n# Made by tools/vents.py. The mouth of the chimney on each model.\nconst AT = {'+', '.join(f'"{n}": Vector3({v.replace(",",", ")})' for n,v in rows)+'}\n')
print(len(rows),'chimneys')
