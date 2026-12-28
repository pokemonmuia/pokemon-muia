#!/usr/bin/env python3
"""Prepara le News del sito: legge le ultime 5 versioni da "# AGGIORNAMENTI" nel
README e scrive un file JSON (lo lancia .github/workflows/pages.yml).

    python3 Strumenti/novita.py docs/_site/novita.json

Il README è in dialetto. Le traduzioni sono facoltative e stanno in
Strumenti/novita_tradotte.json; chi non ce l'ha si vede in dialetto.
"""
import json
import re
import sys
from pathlib import Path

QUANTE = 5
RADICE = Path(__file__).resolve().parent.parent
RIGA = re.compile(r"^- \*\*(\d\d)(\d\d)(\d{4})\*\* \*\*(.+?)\*\*\s*:?\s*(.*?)\s*Versione (\d+\.\d\d)\.?\s*$")


def pulito(testo):
    testo = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", testo)
    return re.sub(r"\*\*|\*|`", "", testo).strip()


def maiuscola(testo):
    return testo[:1].upper() + testo[1:]


def main(uscita):
    readme = (RADICE / "README.md").read_text(encoding="utf-8")
    righe = readme.split("# AGGIORNAMENTI", 1)[1].split("\n# ", 1)[0].splitlines()
    tradotte = json.loads((RADICE / "Strumenti/novita_tradotte.json").read_text(encoding="utf-8"))
    versioni = {}
    for riga in righe:
        m = RIGA.match(riga)
        if m:
            g, mese, anno, titolo, testo, v = m.groups()
            versioni[v] = {"v": v, "data": f"{anno}-{mese}-{g}", "vec": [pulito(titolo), maiuscola(pulito(testo))], **tradotte.get(v, {})}
    ultime = sorted(versioni.values(), key=lambda n: [int(x) for x in n["v"].split(".")], reverse=True)[:QUANTE]
    if not ultime:
        sys.exit("Nessuna versione trovata nel README")
    Path(uscita).write_text(json.dumps(ultime, ensure_ascii=False), encoding="utf-8")
    print("News:", ", ".join(n["v"] for n in ultime))


main(sys.argv[1])
