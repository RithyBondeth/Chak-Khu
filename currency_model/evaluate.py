"""Tests the exported model on notes it has never seen and checks the targets.

Exits with an error when a target is missed or there are too few photos to tell.
"""

import argparse
import json
import sys
from pathlib import Path

from common import ALL_CLASSES, read_manifest, score
from export import predict

# From the technical specification, except the wrong-note target, which the
# specification leaves out. Saying the wrong amount is the most harmful mistake.
TARGETS = (
    ("normal_accuracy", "Correct, normal photos", "at least", 0.985),
    ("hard_accuracy", "Correct, hard photos", "at least", 0.95),
    ("background_false_alarms", "Announced with no note", "below", 0.005),
    ("wrong_notes_announced", "Announced the wrong note", "below", 0.005),
)
# Fewer photos than this cannot show a rate as small as 0.5%.
MINIMUM_PHOTOS = 200


def check_targets(results: dict) -> list[tuple[str, str, str, str]]:
    rows = []
    for key, title, direction, target in TARGETS:
        found = results[key]
        wanted = f"{direction} {target:.1%}"
        if found["total"] == 0:
            rows.append((title, "no photos", wanted, "UNKNOWN"))
            continue
        shown = f"{found['rate']:.2%} of {found['total']}"
        met = found["rate"] >= target if direction == "at least" else found["rate"] < target
        if not met:
            verdict = "MISSED"
        else:
            verdict = "met" if found["total"] >= MINIMUM_PHOTOS else "TOO FEW PHOTOS"
        rows.append((title, shown, wanted, verdict))
    return rows


def evaluate(details_path: Path, dataset: Path) -> bool:
    details = json.loads(details_path.read_text())
    classes = [item["name"] for item in details["classes"]]
    photos = [photo for photo in read_manifest(dataset) if photo.split == "test"]
    unknown = {photo.label for photo in photos} - set(classes)
    if unknown:
        raise SystemExit(f"The model was not trained on: {', '.join(sorted(unknown))}.")
    size = details["input"]["shape"][-1]
    probabilities = predict(details_path.parent / details["model"], photos, size)
    results = score(probabilities, photos, classes, details["minimum_confidence"])

    print(f"{details['model']} on {len(photos)} test photos\n")
    rows = check_targets(results)
    for title, shown, wanted, verdict in rows:
        print(f"{title:<26}{shown:<20}{wanted:<18}{verdict}")
    correct = results["notes_announced_correctly"]
    if correct["total"]:
        print(f"{'Announced correctly':<26}{correct['rate']:.2%} of {correct['total']} single photos")

    print("\nWeakest classes")
    by_class = results["accuracy_by_class"].items()
    for name, found in sorted(
        ((n, f) for n, f in by_class if f["total"]), key=lambda item: item[1]["rate"]
    )[:5]:
        print(f"  {name:<12}{found['rate']:.1%} of {found['total']}")
    if results["announced_mistakes"]:
        print("\nWrong announcements")
        for mistake, count in list(results["announced_mistakes"].items())[:10]:
            print(f"  {mistake}: {count}")

    missing = [name for name in ALL_CLASSES if name not in classes]
    if missing:
        print(f"\nNot trained: {', '.join(missing)}")
    ready = not missing and all(row[-1] == "met" for row in rows)
    print("\nREADY: every target is met." if ready else "\nNOT READY for the app.")
    report = {"ready": ready, "missing_classes": missing, **results}
    (details_path.parent / "test_report.json").write_text(json.dumps(report, indent=2) + "\n")
    return ready


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--model", type=Path, default=Path("runs/latest/currency_model.json"))
    parser.add_argument("--dataset", type=Path, default=Path("dataset"))
    args = parser.parse_args()
    sys.exit(0 if evaluate(args.model, args.dataset) else 1)
