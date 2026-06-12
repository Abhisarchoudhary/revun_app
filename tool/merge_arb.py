#!/usr/bin/env python3
"""Merge workflow-produced i18n keys into the 11 ARB files.

Usage: python3 tool/merge_arb.py <new_keys.json>
where new_keys.json is a JSON array of objects:
  { "key","en","es","fr","de","zh","zhHant","ja","pa","ar","fil","it" }

Keys already present in app_en.arb are skipped (idempotent). Duplicate keys
within the input keep the first occurrence; conflicting English is reported.
"""
import json
import sys
from collections import OrderedDict
from pathlib import Path

ARB_DIR = Path(__file__).resolve().parent.parent / "lib" / "l10n" / "arb"

# locale field in the input  ->  arb filename
FIELD_TO_FILE = {
    "en": "app_en.arb",
    "es": "app_es.arb",
    "fr": "app_fr.arb",
    "de": "app_de.arb",
    "zh": "app_zh.arb",
    "zhHant": "app_zh_Hant.arb",
    "ja": "app_ja.arb",
    "pa": "app_pa.arb",
    "ar": "app_ar.arb",
    "fil": "app_fil.arb",
    "it": "app_it.arb",
}


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f, object_pairs_hook=OrderedDict)


def dump(path, data):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")


def main():
    argv = sys.argv[1:]
    overwrite = "--overwrite" in argv
    argv = [a for a in argv if a != "--overwrite"]
    new_keys = json.load(open(argv[0], encoding="utf-8"))

    # de-dup within input
    seen = {}
    conflicts = []
    deduped = []
    for k in new_keys:
        key = k["key"]
        if key in seen:
            if seen[key] != k["en"]:
                conflicts.append((key, seen[key], k["en"]))
            continue
        seen[key] = k["en"]
        deduped.append(k)

    arbs = {fld: load(ARB_DIR / fn) for fld, fn in FIELD_TO_FILE.items()}
    existing = set(arbs["en"].keys())

    added = 0
    overwritten = 0
    skipped_existing = 0
    for k in deduped:
        if k["key"] in existing:
            if overwrite:
                for fld, fn in FIELD_TO_FILE.items():
                    arbs[fld][k["key"]] = k.get(fld, k["en"])
                overwritten += 1
            else:
                skipped_existing += 1
            continue
        for fld, fn in FIELD_TO_FILE.items():
            arbs[fld][k["key"]] = k.get(fld, k["en"])
        added += 1

    for fld, fn in FIELD_TO_FILE.items():
        dump(ARB_DIR / fn, arbs[fld])

    print(f"added={added} overwritten={overwritten} skipped_existing={skipped_existing} "
          f"input={len(new_keys)} deduped={len(deduped)} conflicts={len(conflicts)}")
    for key, a, b in conflicts[:20]:
        print(f"  CONFLICT {key}: '{a}' vs '{b}'")


if __name__ == "__main__":
    main()
