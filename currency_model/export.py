"""Exports the trained model to ONNX, full size and with INT8 weights."""

import argparse
import hashlib
import json
import random
import tempfile
from pathlib import Path

import numpy as np
import onnx
import onnxruntime as ort
import torch
from onnxruntime.quantization import (
    CalibrationDataReader,
    CalibrationMethod,
    QuantFormat,
    QuantType,
    quantize_static,
)
from onnxruntime.quantization.shape_inference import quant_pre_process

from common import BACKGROUND, CONFIDENCE_THRESHOLD, Photo, model_input, read_manifest
from train import load_checkpoint

FULL_NAME = "currency_mobilenet_v3.onnx"
SMALL_NAME = "currency_mobilenet_v3_int8.onnx"
# The INT8 model is rejected if it loses more validation accuracy than this.
LARGEST_DROP = 0.005


class CalibrationPhotos(CalibrationDataReader):
    def __init__(self, photos: list[Photo], size: int):
        self.inputs = ({"image": model_input(photo.path, size)[None]} for photo in photos)

    def get_next(self) -> dict | None:
        return next(self.inputs, None)


def predict(model: Path, photos: list[Photo], size: int) -> np.ndarray:
    session = ort.InferenceSession(model, providers=["CPUExecutionProvider"])
    return np.concatenate(
        [session.run(None, {"image": model_input(p.path, size)[None]})[0] for p in photos]
    )


def describe_class(name: str) -> dict:
    if name == BACKGROUND:
        return {"name": name}
    currency, denomination = name.split("_")
    return {"name": name, "currency": currency.upper(), "denomination": int(denomination)}


def export(checkpoint: Path, dataset: Path, calibration_photos: int = 1200) -> Path:
    """Returns the model that should go into the app."""
    model, classes, size = load_checkpoint(checkpoint)
    output = checkpoint.parent
    full, small = output / FULL_NAME, output / SMALL_NAME
    torch.onnx.export(
        model,
        (torch.zeros(1, 3, size, size),),
        full,
        input_names=["image"],
        output_names=["probabilities"],
        opset_version=18,
        dynamo=True,
        external_data=False,
    )

    photos = read_manifest(dataset)
    training = [photo for photo in photos if photo.split == "train"]
    checking = [photo for photo in photos if photo.split == "val"]
    random.Random(7).shuffle(training)
    with tempfile.TemporaryDirectory() as folder:
        ready = Path(folder) / "ready.onnx"
        quant_pre_process(full, ready, skip_symbolic_shape=True)
        softmax = [node.name for node in onnx.load(ready).graph.node if node.op_type == "Softmax"]
        quantize_static(
            ready,
            small,
            CalibrationPhotos(training[:calibration_photos], size),
            quant_format=QuantFormat.QDQ,
            per_channel=True,
            # Eight bits between layers ruins MobileNetV3: accuracy fell from 100% to
            # 34% in tests. Sixteen bits keep it, with the same file size.
            activation_type=QuantType.QUInt16,
            weight_type=QuantType.QInt8,
            calibrate_method=CalibrationMethod.MinMax,
            nodes_to_exclude=softmax,
        )

    truth = np.array([classes.index(photo.label) for photo in checking])
    with torch.no_grad():
        original = np.concatenate(
            [model(torch.from_numpy(model_input(p.path, size)[None])).numpy() for p in checking]
        )
    full_result = predict(full, checking, size)
    if not np.allclose(original, full_result, atol=1e-3):
        raise SystemExit("The exported model does not match the trained model.")
    small_result = predict(small, checking, size)
    full_accuracy = float((full_result.argmax(1) == truth).mean())
    small_accuracy = float((small_result.argmax(1) == truth).mean())
    for name, path, accuracy in (
        ("Full size", full, full_accuracy),
        ("INT8", small, small_accuracy),
    ):
        print(f"{name:<10} {path.stat().st_size / 1e6:>5.1f} MB  validation {accuracy:.1%}")
    chosen = small if full_accuracy - small_accuracy <= LARGEST_DROP else full
    if chosen is full:
        print("The INT8 model loses too much accuracy. Use the full-size model.")

    details = {
        "model": chosen.name,
        "sha256": hashlib.sha256(chosen.read_bytes()).hexdigest(),
        "input": {
            "name": "image",
            "shape": [1, 3, size, size],
            "type": "float32",
            "channels": "RGB",
            "range": [0, 255],
            "crop": "center square of the upright frame",
        },
        "output": "probabilities",
        "minimum_confidence": CONFIDENCE_THRESHOLD,
        "classes": [describe_class(name) for name in classes],
    }
    (output / "currency_model.json").write_text(json.dumps(details, indent=2) + "\n")
    return chosen


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--checkpoint", type=Path, default=Path("runs/latest/model.pt"))
    parser.add_argument("--dataset", type=Path, default=Path("dataset"))
    parser.add_argument("--calibration-photos", type=int, default=1200)
    args = parser.parse_args()
    print(f"\nFor the app: {export(args.checkpoint, args.dataset, args.calibration_photos)}")
