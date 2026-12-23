"""Makes server/partner_data.ts from content/partner.json: the real shelter that gets a share of what is paid.

Nothing about it is shown in the game until "active" is true, and that needs the date an agreement was signed.
percent: of what is left of a payment after tax (vat) and the shop's own cut (shop_cut).
handed_over_nok: what has really been paid out so far. Only this number is ever shown to players.
animals: [{"name": "Luna", "kind": "dog", "age": "3", "nb": "...", "en": "...", "pl": "...", "url": "https://..."}]
"""
import datetime, json, pathlib

root = pathlib.Path(__file__).resolve().parent.parent
p = json.loads((root / "content/partner.json").read_text())
assert set(p) == {"active", "signed", "name", "url", "percent", "vat", "shop_cut", "handed_over_nok", "animals"}, "unknown or missing field"
assert 0 < p["percent"] <= 100 and 0 <= p["vat"] < 100 and 0 <= p["shop_cut"] < 100 and p["handed_over_nok"] >= 0
if p["active"]:
    assert datetime.date.fromisoformat(p["signed"]) <= datetime.date.today(), "an agreement must be signed first"
    assert p["name"] and p["url"].startswith("https://"), "name and https address of the shelter"
for a in p["animals"]:
    assert set(a) == {"name", "kind", "age", "nb", "en", "pl", "url"} and all(a.values()), a
    assert a["kind"] in ("dog", "cat") and a["url"].startswith("https://"), a
(root / "server/partner_data.ts").write_text("const partnerData: any = " + json.dumps(p, ensure_ascii=False) + ";\n")
print("PASS partner:", p["name"] if p["active"] else "none yet, players see nothing")
