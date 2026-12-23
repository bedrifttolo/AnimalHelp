"""Sends builds/play/PawRescue.aab to Google Play's internal testing. Never touches production.

The key is ~/.paw-rescue/paw-publisher.json, outside the project. That account may
only handle drafts and test tracks for this one app.
"""
import base64, json, os, pathlib, subprocess, sys, tempfile, time, urllib.error, urllib.parse, urllib.request

PACKAGE = "no.potehavn.harbor"
TRACK = "internal"
API = "https://androidpublisher.googleapis.com"
APP = f"{API}/androidpublisher/v3/applications/{PACKAGE}"
KEY = pathlib.Path.home() / ".paw-rescue/paw-publisher.json"


def token():
    key = json.loads(KEY.read_text())
    part = lambda raw: base64.urlsafe_b64encode(raw).rstrip(b"=").decode()
    now = int(time.time())
    claims = {"iss": key["client_email"], "scope": "https://www.googleapis.com/auth/androidpublisher",
              "aud": "https://oauth2.googleapis.com/token", "iat": now, "exp": now + 3600}
    text = part(b'{"alg":"RS256","typ":"JWT"}') + "." + part(json.dumps(claims).encode())
    handle, path = tempfile.mkstemp()  # Readable by this user only.
    try:
        os.write(handle, key["private_key"].encode())
        os.close(handle)
        signed = subprocess.run(["openssl", "dgst", "-sha256", "-sign", path], input=text.encode(), capture_output=True, check=True).stdout
    finally:
        os.unlink(path)
    form = urllib.parse.urlencode({"grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer", "assertion": text + "." + part(signed)})
    return json.load(urllib.request.urlopen("https://oauth2.googleapis.com/token", form.encode(), timeout=30))["access_token"]


def call(method, url, body=None, headers=None, timeout=120):
    data = body if isinstance(body, bytes) or body is None else json.dumps(body).encode()
    request = urllib.request.Request(url, data=data, method=method, headers={"Authorization": "Bearer " + TOKEN, "Content-Type": "application/json", **(headers or {})})
    try:
        with urllib.request.urlopen(request, timeout=timeout) as answer:
            text = answer.read()
            return answer.headers, json.loads(text) if text else {}
    except urllib.error.HTTPError as error:
        if error.code == 308:
            return error.headers, None
        try:
            reason = json.loads(error.read())["error"]["message"]
        except Exception:
            reason = "no reason given"
        sys.exit(f"Google Play said no ({error.code}): {reason}")


def send(edit, bundle):
    size = bundle.stat().st_size
    headers, _ = call("POST", f"{API}/upload/androidpublisher/v3/applications/{PACKAGE}/edits/{edit}/bundles?uploadType=resumable", b"",
                      {"X-Upload-Content-Type": "application/octet-stream", "X-Upload-Content-Length": str(size)})
    place, step, sent, result = headers["Location"], 16 * 1024 * 1024, 0, None
    with bundle.open("rb") as file:
        while sent < size:
            piece = file.read(step)
            _, result = call("PUT", place, piece, {"Content-Type": "application/octet-stream", "Content-Range": f"bytes {sent}-{sent + len(piece) - 1}/{size}"}, 600)
            sent += len(piece)
            print(f"{sent * 100 // size} %", flush=True)
    return result["versionCode"]


bundle = pathlib.Path(__file__).resolve().parent.parent / "builds/play/PawRescue.aab"
if not bundle.exists():
    sys.exit("Run: tools/play.sh build")
TOKEN = token()
_, edit = call("POST", f"{APP}/edits", {})
code = send(edit["id"], bundle)
# "draft" until the app's first release has been sent from Play Console; afterwards "completed" reaches the testers.
status = os.environ.get("PLAY_STATUS", "draft")
call("PUT", f"{APP}/edits/{edit['id']}/tracks/{TRACK}", {"track": TRACK, "releases": [{"versionCodes": [str(code)], "status": status, "releaseNotes": [
    {"language": "en-US", "text": os.environ.get("PLAY_NOTES", "First Android test version.")}]}]})
call("POST", f"{APP}/edits/{edit['id']}:commit")
print(f"PASS version {code} is in {TRACK} testing as {status}")
