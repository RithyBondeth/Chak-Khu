import json
import random

import numpy as np
import pytest
from PIL import Image, ImageDraw

from common import ALL_CLASSES, Photo, read_manifest, score
from evaluate import check_targets, evaluate
from export import export
from prepare import assign_splits, prepare
from train import train

COLOURS = {"khr_1000": (190, 90, 60), "khr_20000": (70, 110, 190), "usd_20": (90, 160, 90)}


def draw_photo(path, label, rng, size=(480, 640)):
    image = Image.effect_noise(size, 40).convert("RGB")
    if label != "background":
        draw = ImageDraw.Draw(image)
        x, y = rng.randint(30, 60), rng.randint(200, 260)
        colour = tuple(c + rng.randint(-15, 15) for c in COLOURS[label])
        draw.rectangle((x, y, x + 370, y + 165), fill=colour)
        draw.text((x + 20, y + 40), label.split("_")[1], fill="white", font_size=80)
    path.parent.mkdir(parents=True, exist_ok=True)
    exif = Image.Exif()
    exif[0x010E] = "private"
    image.save(path, exif=exif)


@pytest.fixture
def photos(tmp_path):
    rng = random.Random(1)
    for label in ("background", *COLOURS):
        for note in range(5):
            for shot in range(4):
                condition = "hard" if shot == 3 else "normal"
                draw_photo(
                    tmp_path / "photos" / label / f"note-{note}" / condition / f"{shot}.jpg",
                    label,
                    rng,
                )
    return tmp_path / "photos"


def test_a_note_is_never_in_two_splits(photos, tmp_path):
    rows = prepare(photos, tmp_path / "dataset")
    assert len(rows) == 80
    splits = {}
    for row in rows:
        splits.setdefault((row.label, row.note), set()).add(row.split)
    assert all(len(found) == 1 for found in splits.values())
    for label in ("background", *COLOURS):
        assert {row.split for row in rows if row.label == label} == {"train", "val", "test"}


def test_adding_notes_keeps_earlier_splits(photos, tmp_path):
    before = {(r.label, r.note): r.split for r in prepare(photos, tmp_path / "dataset")}
    rng = random.Random(2)
    for note in range(5, 15):
        draw_photo(photos / "usd_20" / f"note-{note}" / "normal" / "0.jpg", "usd_20", rng)
    after = {(r.label, r.note): r.split for r in prepare(photos, tmp_path / "dataset")}
    assert all(after[key] == split for key, split in before.items())
    assert list(after.values()).count("test") > list(before.values()).count("test")


def test_copies_have_no_metadata_and_originals_are_unchanged(photos, tmp_path):
    original = photos / "usd_20" / "note-0" / "normal" / "0.jpg"
    before = original.read_bytes()
    rows = prepare(photos, tmp_path / "dataset")
    assert original.read_bytes() == before
    with Image.open(rows[0].path) as image:
        assert not image.getexif()


def test_sideways_photos_are_turned_upright(photos, tmp_path):
    path = photos / "background" / "note-0" / "normal" / "sideways.jpg"
    exif = Image.Exif()
    exif[0x0112] = 6
    Image.new("RGB", (800, 600), "red").save(path, exif=exif)
    rows = prepare(photos, tmp_path / "dataset")
    sizes = [Image.open(row.path).size for row in rows]
    assert all(height > width for width, height in sizes)


@pytest.mark.parametrize(
    ("place", "message"),
    [
        ("khr_999/note-1/normal/a.jpg", "unknown class"),
        ("usd_20/note-1/dark/a.jpg", "must be 'normal' or 'hard'"),
        ("usd_20/a.jpg", "must be inside"),
        ("usd_50/only-one/normal/a.jpg", "needs at least 3"),
    ],
)
def test_reports_problems_and_writes_nothing(photos, tmp_path, capsys, place, message):
    path = photos / place
    path.parent.mkdir(parents=True, exist_ok=True)
    Image.effect_noise((600, 800), 20).save(path)
    with pytest.raises(SystemExit):
        prepare(photos, tmp_path / "dataset")
    assert message in capsys.readouterr().err
    assert not (tmp_path / "dataset" / "manifest.csv").exists()


def test_reports_broken_small_and_misfiled_photos(photos, tmp_path, capsys):
    folder = photos / "usd_20" / "note-1" / "normal"
    (folder / "broken.jpg").write_bytes(b"not a photo")
    Image.new("RGB", (100, 100)).save(folder / "small.jpg")
    source = photos / "khr_1000" / "note-1" / "normal" / "0.jpg"
    (folder / "misfiled.jpg").write_bytes(source.read_bytes())
    with pytest.raises(SystemExit):
        prepare(photos, tmp_path / "dataset")
    errors = capsys.readouterr().err
    assert "broken.jpg" in errors
    assert "smaller than 480" in errors
    assert "same photo as" in errors


def test_every_class_keeps_training_notes():
    splits = assign_splits({"usd_1": {"a", "b", "c"}}, {})
    assert sorted(splits.values()) == ["test", "train", "val"]


def test_scores_what_the_app_would_announce():
    classes = ["background", "khr_1000", "usd_20"]
    photos = [
        Photo(None, "khr_1000", "a", "normal", "test"),
        Photo(None, "khr_1000", "a", "hard", "test"),
        Photo(None, "usd_20", "a", "normal", "test"),
        Photo(None, "background", "a", "normal", "test"),
        Photo(None, "background", "a", "normal", "test"),
    ]
    probabilities = np.array([
        [0.02, 0.95, 0.03],  # right
        [0.05, 0.05, 0.90],  # wrong and announced
        [0.10, 0.60, 0.30],  # wrong, but too unsure to announce
        [0.05, 0.90, 0.05],  # false alarm
        [0.20, 0.80, 0.00],  # too unsure to announce
    ])
    found = score(probabilities, photos, classes)
    assert found["normal_accuracy"]["rate"] == 0.5
    assert found["hard_accuracy"]["rate"] == 0
    assert found["background_false_alarms"]["rate"] == 0.5
    assert found["wrong_notes_announced"]["count"] == 1
    assert found["notes_announced_correctly"]["count"] == 1
    assert "khr_1000 announced as usd_20" in found["announced_mistakes"]


def test_a_perfect_score_on_few_photos_is_not_enough():
    def results(total):
        good = {"rate": 1.0, "count": total, "total": total}
        none = {"rate": 0.0, "count": 0, "total": total}
        return {
            "normal_accuracy": good,
            "hard_accuracy": good,
            "background_false_alarms": none,
            "wrong_notes_announced": none,
        }

    assert {row[-1] for row in check_targets(results(50))} == {"TOO FEW PHOTOS"}
    assert {row[-1] for row in check_targets(results(200))} == {"met"}
    assert {row[-1] for row in check_targets(results(0) | {})} == {"UNKNOWN"}


def test_trains_exports_and_evaluates(photos, tmp_path):
    dataset = tmp_path / "dataset"
    prepare(photos, dataset)
    checkpoint = train(
        dataset,
        tmp_path / "run",
        epochs=1,
        batch_size=8,
        workers=0,
        device_name="cpu",
        pretrained=False,
    )
    model = export(checkpoint, dataset, calibration_photos=8)
    details = json.loads((tmp_path / "run" / "currency_model.json").read_text())
    assert model.exists() and details["model"] == model.name
    assert details["classes"][1] == {
        "name": "khr_1000",
        "currency": "KHR",
        "denomination": 1000,
    }
    # Far too little training, and most classes are missing.
    assert evaluate(tmp_path / "run" / "currency_model.json", dataset) is False
    report = json.loads((tmp_path / "run" / "test_report.json").read_text())
    assert len(report["missing_classes"]) == len(ALL_CLASSES) - 4
    assert len([p for p in read_manifest(dataset) if p.split == "test"]) == 16
