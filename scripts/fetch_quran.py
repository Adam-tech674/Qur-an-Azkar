#!/usr/bin/env python3
"""
Fetches the full Quran (Arabic + English Saheeh Int'l) from alquran.cloud
and writes assets/data/ayahs_en.json in the format expected by AyahModel.

Run from the project root:
    python3 scripts/fetch_quran.py
"""

import json
import time
import urllib.request
from pathlib import Path

BASE = "https://api.alquran.cloud/v1/quran/"

# Sajda ayahs (surah, ayah) - the 15 obligatory ones
SAJDA = {
    (7, 206), (13, 15), (16, 50), (17, 109), (19, 58),
    (22, 18), (22, 77), (25, 60), (27, 26), (32, 15),
    (38, 24), (41, 38), (53, 62), (84, 21), (96, 19),
}


def fetch(edition: str) -> dict:
    url = BASE + edition
    print(f"  Fetching {url} …", flush=True)
    req = urllib.request.Request(url, headers={"User-Agent": "QuranFlow/1.0"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.loads(r.read())


def main() -> None:
    out_path = Path(__file__).parent.parent / "assets" / "data" / "ayahs_en.json"

    print("Fetching Arabic (quran-uthmani) …")
    ar_data = fetch("quran-uthmani")
    time.sleep(1)  # be polite

    print("Fetching English (en.sahih) …")
    en_data = fetch("en.sahih")
    time.sleep(1)

    ar_surahs = ar_data["data"]["surahs"]
    en_surahs = en_data["data"]["surahs"]

    records = []
    global_idx = 1

    for ar_surah, en_surah in zip(ar_surahs, en_surahs):
        s_num = ar_surah["number"]
        for ar_ayah, en_ayah in zip(ar_surah["ayahs"], en_surah["ayahs"]):
            a_num = ar_ayah["numberInSurah"]
            record = {
                "surah":   s_num,
                "ayah":    a_num,
                "global":  global_idx,
                "juz":     ar_ayah["juz"],
                "hizb":    ar_ayah["hizbQuarter"],
                "page":    ar_ayah["page"],
                "arabic":  ar_ayah["text"],
                "english": en_ayah["text"],
                "sajda":   (s_num, a_num) in SAJDA,
            }
            records.append(record)
            global_idx += 1

    print(f"Writing {len(records)} ayahs to {out_path} …")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(records, f, ensure_ascii=False, indent=2)

    print(f"Done! {out_path.stat().st_size / 1024:.1f} KB written.")


if __name__ == "__main__":
    main()
