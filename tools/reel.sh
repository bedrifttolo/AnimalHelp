set -eu
.local/Godot.app/Contents/MacOS/Godot --path client --resolution 1152x648 --write-movie "$PWD/.local/reel.avi" --fixed-fps 24 -s tests/reel.gd -- profile=video-$(uuidgen)
uv run --no-project --with imageio-ffmpeg==0.6.0 python tools/compress.py
