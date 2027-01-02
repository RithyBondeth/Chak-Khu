"""Trains MobileNetV3-Small on the prepared dataset."""

import argparse
import math
import random
from pathlib import Path

import numpy as np
import torch
from PIL import Image
from torch import nn
from torch.utils.data import DataLoader, Dataset, WeightedRandomSampler
from torchvision.models import MobileNet_V3_Small_Weights, mobilenet_v3_small
from torchvision.transforms import v2

from common import IMAGE_SIZE, Photo, center_square, classes_in, model_input, read_manifest


class BanknoteModel(nn.Module):
    """Takes RGB values from 0 to 255 and returns one probability per class."""

    def __init__(self, class_count: int, pretrained: bool = False):
        super().__init__()
        weights = MobileNet_V3_Small_Weights.IMAGENET1K_V1 if pretrained else None
        self.network = mobilenet_v3_small(weights=weights)
        last = self.network.classifier[-1]
        self.network.classifier[-1] = nn.Linear(last.in_features, class_count)
        self.register_buffer("mean", torch.tensor([0.485, 0.456, 0.406]).view(1, 3, 1, 1))
        self.register_buffer("std", torch.tensor([0.229, 0.224, 0.225]).view(1, 3, 1, 1))
        self.register_buffer("temperature", torch.tensor(1.0))

    def logits(self, images: torch.Tensor) -> torch.Tensor:
        return self.network((images / 255 - self.mean) / self.std)

    def forward(self, images: torch.Tensor) -> torch.Tensor:
        return torch.softmax(self.logits(images) / self.temperature, dim=1)


def cover_with_fingers(image: torch.Tensor) -> torch.Tensor:
    """Hides parts of the edges behind rounded, skin-coloured shapes."""
    size = image.shape[-1]
    ys, xs = torch.meshgrid(torch.arange(size), torch.arange(size), indexing="ij")
    image = image.clone()
    for _ in range(random.randint(1, 3)):
        angle = random.uniform(0, 2 * math.pi)
        reach = random.uniform(0.35, 0.55) * size
        x = size / 2 + reach * math.cos(angle)
        y = size / 2 + reach * math.sin(angle)
        along = (xs - x) * math.cos(angle) + (ys - y) * math.sin(angle)
        across = (ys - y) * math.cos(angle) - (xs - x) * math.sin(angle)
        length, width = random.uniform(0.12, 0.25) * size, random.uniform(0.04, 0.08) * size
        finger = (along / length) ** 2 + (across / width) ** 2 < 1
        shade = random.uniform(0.35, 1.0)
        skin = torch.tensor([224.0, 172.0, 135.0]) * shade
        image[:, finger] = skin[:, None]
    return image


def motion_blur(image: torch.Tensor) -> torch.Tensor:
    length = random.choice([3, 5, 7, 9])
    kernel = torch.zeros(length, length)
    if random.random() < 0.5:
        kernel[length // 2] = 1 / length
    else:
        kernel[:, length // 2] = 1 / length
    kernel = kernel.expand(3, 1, length, length)
    return nn.functional.conv2d(image[None], kernel, padding=length // 2, groups=3)[0]


class TrainingPhotos(Dataset):
    """Varies each photo the way a blind user's camera would.

    Photos are never mirrored, because a mirrored banknote does not exist.
    Colours change only slightly, because colour helps tell notes apart.
    """

    def __init__(self, photos: list[Photo], classes: list[str], size: int):
        self.photos, self.classes, self.size = photos, classes, size
        self.colour = v2.ColorJitter(brightness=0.45, contrast=0.35, saturation=0.25, hue=0.02)

    def __len__(self) -> int:
        return len(self.photos)

    def __getitem__(self, index: int) -> tuple[torch.Tensor, int]:
        photo = self.photos[index]
        fill = [random.randint(0, 255) for _ in range(3)]
        vary = v2.Compose([
            v2.RandomPerspective(distortion_scale=0.35, p=0.6, fill=fill),
            v2.RandomAffine(degrees=180, translate=(0.12, 0.12), scale=(0.65, 1.3), fill=fill),
            v2.Resize((self.size, self.size), antialias=True),
            self.colour,
        ])
        with Image.open(photo.path) as image:
            picture = vary(center_square(image.convert("RGB")))
        pixels = torch.from_numpy(np.array(picture, dtype=np.float32)).permute(2, 0, 1)
        if random.random() < 0.3:
            pixels = cover_with_fingers(pixels)
        if random.random() < 0.3:
            pixels = motion_blur(pixels)
        if random.random() < 0.3:
            pixels = pixels + torch.randn_like(pixels) * random.uniform(2, 14)
        return pixels.clamp(0, 255), self.classes.index(photo.label)


class PlainPhotos(Dataset):
    def __init__(self, photos: list[Photo], classes: list[str], size: int):
        self.photos, self.classes, self.size = photos, classes, size

    def __len__(self) -> int:
        return len(self.photos)

    def __getitem__(self, index: int) -> tuple[torch.Tensor, int]:
        photo = self.photos[index]
        return torch.from_numpy(model_input(photo.path, self.size)), self.classes.index(photo.label)


def seed_worker(_: int) -> None:
    random.seed(torch.initial_seed() % 2**32)


def pick_device(name: str) -> torch.device:
    if name != "auto":
        return torch.device(name)
    if torch.cuda.is_available():
        return torch.device("cuda")
    return torch.device("mps" if torch.backends.mps.is_available() else "cpu")


@torch.no_grad()
def all_logits(model: BanknoteModel, loader: DataLoader, device) -> tuple[torch.Tensor, torch.Tensor]:
    model.eval()
    results = [(model.logits(images.to(device)).cpu(), labels) for images, labels in loader]
    return torch.cat([r[0] for r in results]), torch.cat([r[1] for r in results])


def best_temperature(logits: torch.Tensor, labels: torch.Tensor) -> float:
    """Makes confidence more honest. Only ever lowers it, never raises it."""
    options = torch.linspace(1, 5, 81)
    losses = [nn.functional.cross_entropy(logits / t, labels).item() for t in options]
    return options[int(np.argmin(losses))].item()


def train(
    dataset: Path,
    output: Path,
    epochs: int = 30,
    batch_size: int = 32,
    learning_rate: float = 1e-3,
    size: int = IMAGE_SIZE,
    workers: int = 4,
    device_name: str = "auto",
    pretrained: bool = True,
    seed: int = 7,
) -> Path:
    random.seed(seed)
    np.random.seed(seed)
    torch.manual_seed(seed)
    device = pick_device(device_name)

    photos = read_manifest(dataset)
    classes = classes_in(photos)
    training = [photo for photo in photos if photo.split == "train"]
    checking = [photo for photo in photos if photo.split == "val"]
    batch_size = min(batch_size, len(training))

    # Draw every class equally often, however many photos it has.
    amounts = {name: sum(photo.label == name for photo in training) for name in classes}
    sampler = WeightedRandomSampler([1 / amounts[p.label] for p in training], len(training))
    options = {"num_workers": workers, "persistent_workers": workers > 0}
    train_loader = DataLoader(
        TrainingPhotos(training, classes, size),
        batch_size,
        sampler=sampler,
        drop_last=True,
        worker_init_fn=seed_worker,
        **options,
    )
    check_loader = DataLoader(PlainPhotos(checking, classes, size), batch_size, **options)

    model = BanknoteModel(len(classes), pretrained).to(device)
    head = list(model.network.classifier[-1].parameters())
    head_ids = {id(parameter) for parameter in head}
    body = [p for p in model.network.parameters() if id(p) not in head_ids]
    body_rate = learning_rate * 0.3 if pretrained else learning_rate
    optimizer = torch.optim.AdamW(
        [{"params": body, "lr": body_rate}, {"params": head, "lr": learning_rate}],
        weight_decay=0.02,
    )
    steps = epochs * len(train_loader)
    warmup = max(1, steps // 20)
    schedule = torch.optim.lr_scheduler.LambdaLR(
        optimizer,
        lambda step: min((step + 1) / warmup, 0.5 * (1 + math.cos(math.pi * step / steps)) + 0.01),
    )

    output.mkdir(parents=True, exist_ok=True)
    checkpoint = output / "model.pt"
    print(f"Training {len(classes)} classes on {len(training)} photos using {device}.")
    best = (-1.0, -math.inf)
    for epoch in range(1, epochs + 1):
        model.train()
        total = 0.0
        for images, labels in train_loader:
            loss = nn.functional.cross_entropy(model.logits(images.to(device)), labels.to(device))
            optimizer.zero_grad()
            loss.backward()
            optimizer.step()
            schedule.step()
            total += loss.item()
        logits, labels = all_logits(model, check_loader, device)
        accuracy = (logits.argmax(1) == labels).float().mean().item()
        check_loss = nn.functional.cross_entropy(logits, labels).item()
        marker = ""
        if (accuracy, -check_loss) > best:
            best = (accuracy, -check_loss)
            marker = "  saved"
            state = {k: v.detach().cpu().clone() for k, v in model.state_dict().items()}
            state["temperature"] = torch.tensor(best_temperature(logits, labels))
            torch.save({"state": state, "classes": classes, "size": size}, checkpoint)
        print(
            f"epoch {epoch:>3}  training loss {total / len(train_loader):.3f}  "
            f"validation loss {check_loss:.3f}  accuracy {accuracy:.1%}{marker}",
            flush=True,
        )
    return checkpoint


def load_checkpoint(path: Path) -> tuple[BanknoteModel, list[str], int]:
    saved = torch.load(path, map_location="cpu", weights_only=True)
    model = BanknoteModel(len(saved["classes"]))
    model.load_state_dict(saved["state"])
    return model.eval(), saved["classes"], saved["size"]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dataset", type=Path, default=Path("dataset"))
    parser.add_argument("--output", type=Path, default=Path("runs/latest"))
    parser.add_argument("--epochs", type=int, default=30)
    parser.add_argument("--batch-size", type=int, default=32)
    parser.add_argument("--learning-rate", type=float, default=1e-3)
    parser.add_argument("--workers", type=int, default=4)
    parser.add_argument("--device", default="auto", help="auto, cuda, mps, or cpu")
    parser.add_argument("--from-scratch", action="store_true", help="skip the ImageNet weights")
    parser.add_argument("--seed", type=int, default=7)
    args = parser.parse_args()
    saved = train(
        args.dataset,
        args.output,
        epochs=args.epochs,
        batch_size=args.batch_size,
        learning_rate=args.learning_rate,
        workers=args.workers,
        device_name=args.device,
        pretrained=not args.from_scratch,
        seed=args.seed,
    )
    print(f"\nBest model: {saved}")
