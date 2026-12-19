#!/usr/bin/env python3
"""Libreria MALF sintetica per misurare Kagami con molte serie (voce B4, S1).

Nessun dato vero: titoli, autori e immagini sono generati. Scrive la forma di
docs/malf.md (library.json, per serie index.json, pages.json, copertina 800x1200
JPEG, miniatura 360x540 WebP, capitoli con chapter.json e tavole).

    python3 tool/libreria_prova.py /tmp/KagamiProva --serie 320

Parte delle serie (--senza-miniatura, frazione) non ha la miniatura, come le
librerie scritte prima che esistesse: la griglia allora legge la copertina intera.
Sull'emulatore: `adb push` in /sdcard/KagamiProva, permesso «tutti i file» e
cartella scelta nelle Impostazioni. I frame si contano con tool/misura_frame.dart.
"""
import argparse
import hashlib
import json
import random
from datetime import datetime, timedelta, timezone
from pathlib import Path

from PIL import Image, ImageDraw

WORDS = ("Lama Cielo Ombra Drago Fiume Notte Corona Vento Sole Spada Torre Lupo Mare "
         "Fuoco Neve Eco Pietra Stella Volpe Giardino Ponte Re Luna Ferro").split()
GENRES = ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Romance", "Sci-Fi",
          "Slice of Life", "Mystery", "Horror", "Sports", "Shounen", "Seinen"]
TYPES = ["manga", "manhwa", "manhua"]


def image(width, height, seed, quality, path, fmt):
    rnd = random.Random(seed)
    base = Image.effect_noise((width // 4, height // 4), 60).resize((width, height))
    tint = Image.new("RGB", (width, height),
                     tuple(rnd.randrange(40, 220) for _ in range(3)))
    img = Image.blend(base.convert("RGB"), tint, 0.55)
    draw = ImageDraw.Draw(img)
    for _ in range(14):
        x, y = rnd.randrange(width), rnd.randrange(height)
        r = rnd.randrange(width // 12, width // 3)
        draw.ellipse((x - r, y - r, x + r, y + r),
                     fill=tuple(rnd.randrange(256) for _ in range(3)))
    img.save(path, fmt, quality=quality)
    return path.stat().st_size


def series(root, n, rnd, now, no_thumb, chapters_per_series):
    title = f"{rnd.choice(WORDS)} {rnd.choice(WORDS)} {n}"
    key = f"prova:s{n:04d}"
    folder = f"{title} [prova-s{n:04d}]"
    base = root / folder
    (base / "chapters").mkdir(parents=True, exist_ok=True)
    cover_bytes = image(800, 1200, n, 85, base / "cover.jpg", "JPEG")
    thumb = None
    if not no_thumb:
        image(360, 540, n, 80, base / "cover.thumb.webp", "WEBP")
        thumb = "cover.thumb.webp"

    chapters, pages = [], {}
    total_pages = total_bytes = 0
    archived_at = now - timedelta(days=rnd.randrange(0, 400), minutes=n)
    for c in range(1, chapters_per_series + 1):
        cid = f"c{n:04d}x{c:03d}"
        cpath = f"chapters/{c:04d} - Chapter {c} [{cid}]"
        cdir = base / cpath
        cdir.mkdir(parents=True, exist_ok=True)
        rows = []
        for page in range(1, 3):
            name = f"{page:04d}.jpg"
            size = image(720, 1040, n * 1000 + c * 10 + page, 70, cdir / name, "JPEG")
            rows.append({"file": name, "width": 720, "height": 1040, "bytes": size})
        when = (archived_at - timedelta(days=chapters_per_series - c)).isoformat()
        (cdir / "chapter.json").write_text(json.dumps(
            {"id": cid, "number": str(c), "complete": True, "pages": rows}))
        nbytes = sum(r["bytes"] for r in rows)
        total_pages += len(rows)
        total_bytes += nbytes
        pages[cid] = rows
        chapters.append({"id": cid, "number": str(c), "title": f"Chapter {c}", "order": c,
                         "sortKey": float(c), "path": cpath, "archived": True,
                         "complete": True, "pageCount": len(rows), "bytes": nbytes,
                         "publishedAt": when, "archivedAt": when})

    signature = hashlib.sha256(json.dumps(chapters).encode()).hexdigest()[:16]
    status = rnd.choice(["ongoing", "completed", "hiatus"])
    head = {"key": key, "provider": "prova", "title": title, "source": None,
            "releaseStatus": status, "signature": signature}
    (base / "index.json").write_text(json.dumps(
        {"format": "malf", "formatVersion": 1, **head, "cover": "cover.jpg",
         "chapterCount": chapters_per_series,
         "archivedChapterCount": chapters_per_series, "chapters": chapters}))
    (base / "pages.json").write_text(json.dumps(
        {"format": "malf", "formatVersion": 1, "key": key, "signature": signature,
         "pages": pages}))
    (base / "series.json").write_text(json.dumps(
        {"schemaVersion": 3, **head, "description": "Serie sintetica di prova."}))
    genres = rnd.sample(GENRES, 3)
    return {**head, "path": folder, "type": rnd.choice(TYPES),
            "cover": "cover.jpg", "coverThumbnail": thumb,
            "coverWidth": 800, "coverHeight": 1200,
            "authors": [f"Autore {n % 40}"], "artists": [f"Artista {n % 55}"],
            "genres": genres, "tags": [f"Tag {n % 17}"], "language": "en",
            "chapterCount": chapters_per_series,
            "archivedChapterCount": chapters_per_series,
            "pageCount": total_pages, "bytes": total_bytes + cover_bytes,
            "latestChapterNumber": str(chapters_per_series),
            "latestChapterTitle": f"Chapter {chapters_per_series}",
            "latestChapterArchivedAt": archived_at.isoformat(),
            "archivedAt": archived_at.isoformat()}


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("root", type=Path)
    parser.add_argument("--serie", type=int, default=320)
    parser.add_argument("--capitoli", type=int, default=3)
    parser.add_argument("--senza-miniatura", type=float, default=0.25)
    args = parser.parse_args()
    rnd = random.Random(42)
    now = datetime(2026, 12, 1, tzinfo=timezone.utc)
    args.root.mkdir(parents=True, exist_ok=True)
    (args.root / ".nomedia").touch()
    rows = [series(args.root, n, rnd, now, rnd.random() < args.senza_miniatura, args.capitoli)
            for n in range(1, args.serie + 1)]
    (args.root / "library.json").write_text(json.dumps(
        {"format": "malf", "formatVersion": 1, "generatedAt": now.isoformat(),
         "series": rows,
         "chapterCount": sum(r["archivedChapterCount"] for r in rows),
         "pageCount": sum(r["pageCount"] for r in rows),
         "bytes": sum(r["bytes"] for r in rows)}, indent=1))
    print(f"{len(rows)} serie in {args.root}")


if __name__ == "__main__":
    main()
