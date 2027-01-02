"""Classes, image preparation, and scoring shared by every script."""

import csv
from dataclasses import dataclass
from pathlib import Path

import numpy as np
from PIL import Image

BACKGROUND = "background"
RIEL = (50, 100, 200, 500, 1000, 2000, 5000, 10000, 15000, 20000, 30000, 50000, 100000, 200000)
US_DOLLARS = (1, 5, 10, 20, 50, 100)
ALL_CLASSES = (
    BACKGROUND,
    *(f"khr_{value}" for value in RIEL),
    *(f"usd_{value}" for value in US_DOLLARS),
)

CONDITIONS = ("normal", "hard")
IMAGE_SIZE = 224
# Must match minimumConfidence in the app.
CONFIDENCE_THRESHOLD = 0.85


@dataclass(frozen=True)
class Photo:
    path: Path
    label: str
    note: str
    condition: str
    split: str


def read_manifest(dataset: Path) -> list[Photo]:
    with open(dataset / "manifest.csv", newline="", encoding="utf-8") as file:
        return [
            Photo(dataset / row["path"], row["label"], row["note"], row["condition"], row["split"])
            for row in csv.DictReader(file)
        ]


def classes_in(photos: list[Photo]) -> list[str]:
    present = {photo.label for photo in photos}
    return [name for name in ALL_CLASSES if name in present]


def center_square(image: Image.Image) -> Image.Image:
    side = min(image.size)
    left = (image.width - side) // 2
    top = (image.height - side) // 2
    return image.crop((left, top, left + side, top + side))


def model_input(path: Path, size: int = IMAGE_SIZE) -> np.ndarray:
    """What the app must feed the model: RGB, 0-255, channels first."""
    with Image.open(path) as image:
        square = center_square(image.convert("RGB")).resize((size, size), Image.Resampling.BILINEAR)
    return np.asarray(square, dtype=np.float32).transpose(2, 0, 1)


def score(
    probabilities: np.ndarray,
    photos: list[Photo],
    classes: list[str],
    threshold: float = CONFIDENCE_THRESHOLD,
) -> dict:
    """Scores single frames. The app adds its 4-of-5 vote on top of this."""
    truth = np.array([classes.index(photo.label) for photo in photos])
    hard = np.array([photo.condition == "hard" for photo in photos])
    background = classes.index(BACKGROUND)
    guess = probabilities.argmax(1)
    is_note = truth != background
    announced = (guess != background) & (probabilities.max(1) >= threshold)
    wrong = announced & is_note & (guess != truth)

    def share(hits: np.ndarray, among: np.ndarray) -> dict:
        total = int(among.sum())
        count = int((hits & among).sum())
        return {"count": count, "total": total, "rate": count / total if total else None}

    mistakes: dict[str, int] = {}
    for index in np.flatnonzero(announced & (guess != truth)):
        key = f"{classes[truth[index]]} announced as {classes[guess[index]]}"
        mistakes[key] = mistakes.get(key, 0) + 1

    return {
        "normal_accuracy": share(guess == truth, is_note & ~hard),
        "hard_accuracy": share(guess == truth, is_note & hard),
        "background_false_alarms": share(announced, ~is_note),
        "wrong_notes_announced": share(wrong, is_note),
        "notes_announced_correctly": share(announced & (guess == truth), is_note),
        "accuracy_by_class": {
            name: share(guess == truth, truth == index) for index, name in enumerate(classes)
        },
        "announced_mistakes": dict(sorted(mistakes.items(), key=lambda item: -item[1])),
    }
