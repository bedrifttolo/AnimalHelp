"""Fail if a picture of the turned device has black bars, so the game does not fill the screen."""
import sys
from PIL import Image

bad = 0
for path in sys.argv[1:]:
    grey = Image.open(path).convert("L")
    wide, high = grey.size
    box = grey.point(lambda v: 255 if v > 12 else 0).getbbox() or (0, 0, 0, 0)
    filled = (box[2] - box[0]) * (box[3] - box[1]) / (wide * high)
    print(f"{'ok  ' if filled > .97 else 'FAIL'} {path} • fills {filled:.0%}")
    bad |= filled <= .97
sys.exit(bad)
