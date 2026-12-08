#!/usr/bin/env python3
"""Construit la liste « Chaînes du monde » de Kastideo à partir de la base libre iptv-org.

Sources : https://iptv-org.github.io/api/ (channels, streams, feeds, logos, countries, categories,
languages, blocklist). Sortie : un seul fichier JSON compact (une entrée par chaîne, meilleur flux),
lu par l'application. Avec --check, chaque flux est testé (réponse HTTP + début de playlist) et la
chaîne reçoit k=1 (en ligne) ou k=0 (hors ligne).

Usage : python3 scripts/world_build.py --out world.json [--check] [--workers 48]
Exécuté chaque nuit par .github/workflows/world-data.yml (branche world-data).
"""
import argparse
import concurrent.futures as cf
import datetime as dt
import json
import ssl
import sys
import urllib.request

API = "https://iptv-org.github.io/api/"
UA = "Mozilla/5.0 (Kastideo world-check)"
QUALITY = {"2160p": 6, "1440p": 5, "1080p": 4, "1080i": 4, "720p": 3, "576p": 2, "576i": 2, "480p": 1, "360p": 0}


def fetch(name):
    with urllib.request.urlopen(urllib.request.Request(API + name + ".json", headers={"User-Agent": UA}), timeout=120) as r:
        return json.load(r)


def score(stream):
    """Préférence : HTTPS, flux 24/7, qualité la plus haute."""
    s = 0
    if stream["url"].startswith("https://"):
        s += 100
    labels = stream.get("labels") or []
    if "Not 24/7" in labels:
        s -= 30
    if "Geo-blocked" in labels:
        s -= 10
    s += QUALITY.get(stream.get("quality") or "", 1) * 5
    return s


def check(entry, timeout=8):
    """True si le flux répond (HTTP < 400) et ressemble à une playlist ou à de la vidéo."""
    headers = {"User-Agent": entry.get("a") or UA}
    if entry.get("r"):
        headers["Referer"] = entry["r"]
    ctx = ssl.create_default_context()
    try:
        req = urllib.request.Request(entry["u"], headers=headers)
        with urllib.request.urlopen(req, timeout=timeout, context=ctx) as r:
            if r.status >= 400:
                return False
            head = r.read(2048)
            kind = (r.headers.get("Content-Type") or "").lower()
            if b"#EXTM3U" in head[:64] or "mpegurl" in kind or "video" in kind or "octet-stream" in kind or "mp2t" in kind:
                return True
            return head[:1] == b"G"  # paquet MPEG-TS
    except Exception:
        return False


def build(do_check, workers):
    channels = {c["id"]: c for c in fetch("channels")}
    streams = fetch("streams")
    feeds = fetch("feeds")
    logos = fetch("logos")
    countries = fetch("countries")
    categories = fetch("categories")
    languages = {l["code"]: l["name"] for l in fetch("languages")}
    blocked = {b["channel"] for b in fetch("blocklist")}

    langs_of = {}
    for f in feeds:
        langs_of.setdefault(f["channel"], set()).update(f.get("languages") or [])
    logo_of = {}
    for l in logos:
        if l.get("feed") is None and l["channel"] not in logo_of:
            logo_of[l["channel"]] = l["url"]
    for l in logos:
        logo_of.setdefault(l["channel"], l["url"])

    best = {}
    for s in streams:
        cid = s.get("channel")
        if not cid or cid not in channels or cid in blocked:
            continue
        if channels[cid].get("closed"):
            continue
        if cid not in best or score(s) > score(best[cid]):
            best[cid] = s

    out = []
    used_langs = set()
    for cid, s in best.items():
        c = channels[cid]
        e = {"i": cid, "n": c["name"], "c": c.get("country") or "", "g": c.get("categories") or []}
        ls = sorted(langs_of.get(cid, ()))
        if ls:
            e["l"] = ls
            used_langs.update(ls)
        if cid in logo_of:
            e["o"] = logo_of[cid]
        e["u"] = s["url"]
        if s.get("referrer"):
            e["r"] = s["referrer"]
        if s.get("user_agent"):
            e["a"] = s["user_agent"]
        if s.get("quality"):
            e["q"] = s["quality"]
        if c.get("is_nsfw"):
            e["x"] = 1
        out.append(e)
    out.sort(key=lambda e: (e["c"], e["n"].lower()))

    if do_check:
        with cf.ThreadPoolExecutor(max_workers=workers) as pool:
            for e, ok in zip(out, pool.map(check, out)):
                e["k"] = 1 if ok else 0

    present = {e["c"] for e in out}
    return {
        "v": 1,
        "generated": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "checked": do_check,
        "countries": [[c["code"], c["name"], c.get("flag") or ""] for c in countries if c["code"] in present],
        "categories": [[c["id"], c["name"]] for c in categories],
        "languages": {k: languages.get(k, k) for k in sorted(used_langs)},
        "channels": out,
    }


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--out", default="world.json")
    p.add_argument("--check", action="store_true")
    p.add_argument("--workers", type=int, default=48)
    a = p.parse_args()
    data = build(a.check, a.workers)
    with open(a.out, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, separators=(",", ":"))
    n = len(data["channels"])
    live = sum(1 for e in data["channels"] if e.get("k") == 1)
    print(f"{n} chaînes, {len(data['countries'])} pays" + (f", {live} en ligne" if a.check else ""), file=sys.stderr)


if __name__ == "__main__":
    main()
