"""Checks the collected photos and builds the dataset.

Expects photos/<class>/<note>/<normal or hard>/<any name>.jpg, as described in
PHOTO_GUIDE.md. Originals are never changed. Copies are turned upright, made
smaller, and stripped of metadata such as the GPS location.
"""

import argparse
import csv
import hashlib
import os
import sys
from collections import Counter, defaultdict
from pathlib import Path

from PIL import Image, ImageOps
from pillow_heif import register_heif_opener

from common import ALL_CLASSES, BACKGROUND, CONDITIONS, Photo, read_manifest

register_heif_opener()

IMAGE_TYPES = {".jpg", ".jpeg", ".png", ".heic", ".heif", ".webp"}
SHORTEST_SIDE = 480
SAVED_SHORTEST_SIDE = 512
MINIMUM_NOTES = 3
HELD_OUT_SHARE = 0.15


def find_photos(source: Path, problems: list[str]) -> list[tuple[Path, str, str, str]]:
    found = []
    for path in sorted(source.rglob("*")):
        relative = path.relative_to(source)
        if path.is_dir() or any(part.startswith(".") for part in relative.parts):
            continue
        if path.name == "Thumbs.db":
            continue
        if len(relative.parts) != 4:
            problems.append(f"{relative}: must be inside <class>/<note>/<normal or hard>/")
            continue
        label, note, condition, _ = relative.parts
        if label not in ALL_CLASSES:
            problems.append(f"{relative}: unknown class folder '{label}'")
        elif condition not in CONDITIONS:
            problems.append(f"{relative}: '{condition}' must be 'normal' or 'hard'")
        elif path.suffix.lower() not in IMAGE_TYPES:
            problems.append(f"{relative}: not a supported photo type")
        else:
            found.append((path, label, note, condition))
    return found


def assign_splits(notes: dict[str, set[str]], previous: dict[tuple[str, str], str]) -> dict:
    """Splits by physical note, so a tested note was never seen in training.

    Notes keep the split they already have, which keeps results comparable as
    more photos are added.
    """
    splits = {}
    for label, names in notes.items():
        for name in names:
            if (label, name) in previous:
                splits[label, name] = previous[label, name]
        fresh = sorted(
            (name for name in names if (label, name) not in splits),
            key=lambda name: hashlib.sha256(f"{label}/{name}".encode()).hexdigest(),
        )
        wanted = max(1, round(len(names) * HELD_OUT_SHARE))
        used = Counter(splits[label, name] for name in names if (label, name) in splits)
        for name in fresh:
            split = next(s for s in ("test", "val", "train") if s == "train" or used[s] < wanted)
            splits[label, name] = split
            used[split] += 1
        if not used["train"]:
            raise SystemExit(f"{label}: no notes left for training. Add more notes.")
    return splits


def save_copy(original: Path, target: Path) -> None:
    with Image.open(original) as image:
        upright = ImageOps.exif_transpose(image).convert("RGB")
    if min(upright.size) < SHORTEST_SIDE:
        raise ValueError(f"smaller than {SHORTEST_SIDE} pixels")
    scale = SAVED_SHORTEST_SIDE / min(upright.size)
    if scale < 1:
        upright = upright.resize(
            (round(upright.width * scale), round(upright.height * scale)),
            Image.Resampling.LANCZOS,
        )
    target.parent.mkdir(parents=True, exist_ok=True)
    partial = target.with_suffix(".part")
    # A fresh image carries no metadata from the original.
    clean = Image.new("RGB", upright.size)
    clean.paste(upright)
    clean.save(partial, "JPEG", quality=92)
    os.replace(partial, target)


def prepare(source: Path, dataset: Path) -> list[Photo]:
    if not source.is_dir():
        raise SystemExit(f"There is no folder named {source}.")
    problems: list[str] = []
    found = find_photos(source, problems)

    notes: dict[str, set[str]] = defaultdict(set)
    seen: dict[str, tuple[str, str, Path]] = {}
    unique = []
    for path, label, note, condition in found:
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        if digest in seen:
            first_label, first_note, first_path = seen[digest]
            if (first_label, first_note) != (label, note):
                problems.append(
                    f"{path.relative_to(source)}: same photo as {first_path.relative_to(source)}"
                )
            continue
        seen[digest] = (label, note, path)
        notes[label].add(note)
        unique.append((path, label, note, condition, digest))

    if BACKGROUND not in notes:
        problems.append("There are no background photos.")
    if len(notes) < 2:
        problems.append("There must be at least one banknote class and background photos.")
    for label, names in notes.items():
        if len(names) < MINIMUM_NOTES:
            kind = "places" if label == BACKGROUND else "different notes"
            problems.append(f"{label}: has {len(names)}, needs at least {MINIMUM_NOTES} {kind}")

    rows = []
    for path, label, note, condition, digest in unique:
        target = Path("images") / label / f"{digest[:20]}.jpg"
        try:
            if not (dataset / target).exists():
                save_copy(path, dataset / target)
        except (OSError, ValueError, Image.DecompressionBombError) as error:
            problems.append(f"{path.relative_to(source)}: {error}")
            continue
        rows.append((target, label, note, condition))

    if problems:
        print(f"Found {len(problems)} problems. Nothing was updated:\n", file=sys.stderr)
        for problem in problems[:50]:
            print(f"  {problem}", file=sys.stderr)
        if len(problems) > 50:
            print(f"  and {len(problems) - 50} more", file=sys.stderr)
        raise SystemExit(1)

    previous = {}
    if (dataset / "manifest.csv").exists():
        previous = {(p.label, p.note): p.split for p in read_manifest(dataset)}
    splits = assign_splits(notes, previous)
    partial = dataset / "manifest.part"
    with open(partial, "w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(["path", "label", "note", "condition", "split"])
        for target, label, note, condition in rows:
            writer.writerow([target.as_posix(), label, note, condition, splits[label, note]])
    os.replace(partial, dataset / "manifest.csv")
    return read_manifest(dataset)


def describe(photos: list[Photo]) -> None:
    print(f"{'class':<12}{'notes':>7}{'photos':>8}{'hard':>7}{'train':>8}{'val':>6}{'test':>6}")
    for label in ALL_CLASSES:
        mine = [photo for photo in photos if photo.label == label]
        if not mine:
            continue
        splits = Counter(photo.split for photo in mine)
        hard = sum(photo.condition == "hard" for photo in mine)
        print(
            f"{label:<12}{len({p.note for p in mine}):>7}{len(mine):>8}{hard:>7}"
            f"{splits['train']:>8}{splits['val']:>6}{splits['test']:>6}"
        )
    missing = [label for label in ALL_CLASSES if not any(p.label == label for p in photos)]
    if missing:
        print(f"\nMissing: {', '.join(missing)}.")
        print("A model trained without them may call those notes something else.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--photos", type=Path, default=Path("photos"))
    parser.add_argument("--dataset", type=Path, default=Path("dataset"))
    args = parser.parse_args()
    describe(prepare(args.photos, args.dataset))
