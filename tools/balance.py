#!/usr/bin/env python3
"""Fills the tables in docs/BALANCE.md from docs/economy.csv and docs/economy-years.csv. The words around them are written by hand."""
import csv, pathlib, re
G = ["short", "normal", "active", "weekends", "return", "control"]
NAME = ["Kort, 3 min om dagen", "Tre økter à 7 min", "Åtte økter à 7 min", "Helg", "Langt fravær", "Kjøpende kontroll"]


def read(f):
    t = {}
    for r in csv.DictReader(open(f)):
        t[r["scenario"], r["metric"], r["group"]] = [int(float(r[k])) for k in ("p10", "p50", "p90")]
    return t


def n(v):
    return "–" if v is None else f"{v:,}".replace(",", " ")


a, y = read("docs/economy.csv"), read("docs/economy-years.csv")
m = lambda t, s, k, g, i=1: (t.get((s, k, g)) or [None] * 3)[i]
base = ["| Grunnscenario | Hjem p10 | p50 | p90 | Dag for nivå 10 | Nivå dag 90 | Hovedhus | Bygd og oppgradert | Mål nådd | Mynter igjen | Diamanter |", "|---|" + "---:|" * 10]
for g, name in zip(G, NAME):
    base.append(f"| {name} | " + " | ".join(n(x) for x in [m(a, 'base', 'placements', g, 0), m(a, 'base', 'placements', g), m(a, 'base', 'placements', g, 2), m(a, 'base', 'days_level_10', g), m(a, 'base', 'level_last_day', g), m(a, 'base', 'house', g), m(a, 'base', 'rooms_built', g), m(a, 'base', 'goal', g), m(a, 'base', 'coins', g), m(a, 'base', 'gems', g)]) + " |")
years = ["| Nivå etter | 1 dag | 7 | 30 | 90 | 180 | 1 år | 1,5 år | 2 år | Hovedhus | Mål nådd | Familier | Stjerner | Ekstra stasjoner | Bygg oppgradert |", "|---|" + "---:|" * 14]
for g, name in zip(G, NAME):
    years.append(f"| {name} | " + " | ".join(n(m(y, 'base', 'level_day_%d' % d, g)) for d in (1, 7, 30, 90, 180, 365, 540, 730)) + f" | {n(m(y, 'base', 'house', g))} | {n(m(y, 'base', 'goal', g))} | {n(m(y, 'base', 'adopted_by_families', g))} | {n(m(y, 'base', 'stars', g))} | {n(m(y, 'base', 'extra_stations', g))} | {n(m(y, 'base', 'upgrades', g))} |")
vary = ["| Nivå dag 90 | Grunn | Billigere | Dyrere | Mindre inntekt | Mer inntekt | Kortere økter | Lengre økter |", "|---|" + "---:|" * 7]
for g, name in zip(G, NAME):
    vary.append(f"| {name} | " + " | ".join(n(m(a, s, 'level_last_day', g)) for s in ("base", "cheap", "costly", "low", "high", "brief", "long")) + " |")
bad = [k for t in (a, y) for k, v in t.items() if k[1] in ("stuck_visits", "poor_days") and v[2] > 0]
safe = "`stuck_visits` og `poor_days` er 0 i p90 for alle grupper, varianter og begge lengder." if not bad else "Ikke null: " + ", ".join(map(str, bad))
p = pathlib.Path("docs/BALANCE.md")
s = p.read_text()
income = ["| Mynter om dagen på nivå | 10–19 | 20–29 | 30–39 | 50–59 | 70–79 | 90–99 |", "|---|" + "---:|" * 6]
for g, name in zip(G, NAME):
    income.append(f"| {name} | " + " | ".join(n(m(y, 'base', 'income_level_%d' % l, g)) for l in (10, 20, 30, 50, 70, 90)) + " |")
for tag, rows in (("income", income), ("base", base), ("years", years), ("vary", vary), ("safe", [safe])):
    s, k = re.subn(rf"(<!-- {tag} -->\n).*?(\n<!-- /{tag} -->)", lambda x: x[1] + "\n".join(rows) + x[2], s, flags=re.S)
    assert k == 1, tag
p.write_text(s)
print("PASS balance tables" if not bad else "LOOK " + safe)
