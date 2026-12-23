set -eu
ff=$(uv run --no-project --with imageio-ffmpeg==0.6.0 python -c 'import imageio_ffmpeg;print(imageio_ffmpeg.get_ffmpeg_exe())')
"$ff" -v error -i art/previews/PawHarbor.mp4 -vf 'fps=1/5,scale=360:-1,tile=3x5' -frames:v 1 -y .local/review.jpg
