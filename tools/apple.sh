set -eu
bash tools/export.sh iOS
python3 tools/apple_locale.py
