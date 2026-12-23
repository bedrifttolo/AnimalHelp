"""Prepare a separate localhost Nakama instance backed by the owner's free Neon DB."""
import json
import os
from pathlib import Path
from urllib.parse import parse_qs, urlencode, urlsplit, urlunsplit

ROOT = Path(__file__).resolve().parent.parent


def prepare():
    values = {}
    for raw in (ROOT / ".env").read_text().splitlines():
        if raw.strip() and not raw.lstrip().startswith("#"):
            key, sep, value = raw.partition("=")
            if sep:
                values[key.strip()] = value.strip().strip('"').strip("'")
    parsed = urlsplit(values.get("DATABASE_URL", ""))
    if parsed.scheme not in ("postgres", "postgresql") or not parsed.hostname or not parsed.hostname.endswith(".neon.tech") or not parsed.password:
        raise ValueError("Add the Neon PostgreSQL connection string to DATABASE_URL in .env first")
    # Nakama adds postgres:// itself. Use the direct endpoint for schema migrations.
    host = parsed.netloc.replace("-pooler.", ".")
    query = parse_qs(parsed.query)
    query.pop("channel_binding", None)
    query["sslmode"] = ["verify-full"]
    address = urlunsplit(("", host, parsed.path, urlencode(query, doseq=True), "")).removeprefix("//")
    settings = {
        "name": "paw-neon-local",
        "database": {"address": [address], "max_open_conns": 4, "max_idle_conns": 1},
        "runtime": {"js_entrypoint": "main.js", "env": ["MODE=local"]},
        "social": {"apple": {"bundle_id": "no.potehavn.harbor"}},
    }
    for key in ("APPLE_IAP_SECRET", "GOOGLE_CLIENT_IDS", "GOOGLE_IAP_EMAIL", "GOOGLE_IAP_KEY"):
        if values.get(key):
            settings["runtime"]["env"].append(key + "=" + values[key])
    folder = ROOT / ".local/neon"
    folder.mkdir(parents=True, exist_ok=True)
    os.chmod(folder, 0o700)
    config = folder / "config.yml"
    config.write_text(json.dumps(settings))
    os.chmod(config, 0o600)
    print("Private Neon server config prepared; localhost port 7351; local test mode")


if __name__ == "__main__":
    try:
        prepare()
    except ValueError as error:
        raise SystemExit(str(error)) from None
