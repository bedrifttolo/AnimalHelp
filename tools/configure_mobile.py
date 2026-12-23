"""Create the public Godot configuration without copying server credentials."""
import json
import os
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parent.parent
FIELDS = {
    "GAME_SERVER_URL": "server_url",
    "GAME_SERVER_KEY": "server_key",
    "APPLE_SIGN_IN": "accounts/apple",
    "GOOGLE_WEB_CLIENT_ID": "accounts/google_web_client_id",
    "GOOGLE_IOS_CLIENT_ID": "accounts/google_ios_client_id",
    "APPLE_TEAM_ID": None,
    "ADMOB_ANDROID_APP_ID": None,
    "ADMOB_IOS_APP_ID": None,
    "ADMOB_ANDROID_UNIT": "ads/android_unit",
    "ADMOB_IOS_UNIT": "ads/ios_unit",
}


def read_env(path):
    values = {}
    if not path.exists():
        return values
    for number, raw in enumerate(path.read_text().splitlines(), 1):
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        key, sep, value = line.partition("=")
        key, value = key.strip(), value.strip()
        if not sep or key not in FIELDS:
            raise ValueError(f"Unsupported mobile configuration key on line {number}")
        if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
            value = value[1:-1]
        values[key] = value
    return values


def render(values):
    url = values.get("GAME_SERVER_URL", "http://127.0.0.1:7350/v2/")
    parsed = urlsplit(url)
    if parsed.scheme not in ("https", "http") or not parsed.hostname or parsed.username or parsed.password or parsed.query or parsed.fragment:
        raise ValueError("GAME_SERVER_URL must be an HTTP(S) API URL without credentials or query")
    if parsed.scheme == "http" and parsed.hostname not in ("127.0.0.1", "localhost", "10.0.2.2"):
        raise ValueError("Phone servers require HTTPS")
    if not parsed.path.endswith("/v2/"):
        raise ValueError("GAME_SERVER_URL must end in /v2/")
    apple = values.get("APPLE_SIGN_IN", "false").lower()
    if apple not in ("true", "false"):
        raise ValueError("APPLE_SIGN_IN must be true or false")
    lines = ["; Generated public settings. No server secrets.", "[potehavn]"]
    for key, setting in FIELDS.items():
        if setting and values.get(key, "") != "":
            value = apple if key == "APPLE_SIGN_IN" else json.dumps(values[key], ensure_ascii=False)
            lines.append(f"{setting}={value}")
    return "\n".join(lines) + "\n"


def main():
    # The TestFlight build has its own file, so the local game keeps talking to the local server.
    path = ROOT / os.environ.get("MOBILE_ENV", ".env.mobile")
    if not path.exists():
        print("Mobile configuration: project defaults (local development)")
        return
    content = render(read_env(path))
    target = ROOT / "client/mobile.cfg"
    target.write_text(content)
    os.chmod(target, 0o600)
    print("Mobile configuration: public settings written; no secrets printed")


if __name__ == "__main__":
    try:
        main()
    except ValueError as error:
        raise SystemExit(str(error)) from None
