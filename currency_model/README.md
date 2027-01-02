# Currency model

Turns photos of banknotes into the recognition model for the Chak-Khu app. **No model has been trained on real banknotes yet.** The scripts have only been tested on drawn, made-up notes.

Start with the [photo guide](PHOTO_GUIDE.md).

## Set up

Install [uv](https://docs.astral.sh/uv/), then:

```bash
cd currency_model
uv sync
```

This downloads PyTorch, so it needs several hundred megabytes or more, depending on the computer. Training works on an Apple silicon Mac, on an NVIDIA graphics card, or slowly on a normal processor.

## Steps

Put the photos in `currency_model/photos/`, then run these in order:

| Command | What it does |
| --- | --- |
| `uv run python prepare.py` | Checks the photos, removes location and other metadata from the copies, and splits them by physical note |
| `uv run python train.py` | Trains MobileNetV3-Small for 30 rounds and keeps the best one |
| `uv run python export.py` | Makes the ONNX files for the app and checks that shrinking did not harm accuracy |
| `uv run python evaluate.py` | Tests the model on notes it has never seen and says whether it is ready |

The first training run downloads starting weights trained on ImageNet. Use `--from-scratch` to train without them. Results go to `runs/latest/`; pass `--output runs/<name>` to `train.py` to keep more than one.

`photos/`, `dataset/`, and `runs/` are not stored in git. Back up `photos/` and `dataset/manifest.csv`. The manifest remembers which notes are kept for testing, so that new results can be compared with old ones.

## When is a model ready?

`evaluate.py` says READY only when all 20 values and the background are trained and every target is met on at least 200 test photos:

| Target | Required |
| --- | --- |
| Correct on normal photos | 98.5% or more |
| Correct on hard photos | 95% or more |
| Announces a value when there is no note | Below 0.5% |
| Announces the wrong value | Below 0.5% |

The first three come from the specification. The last one was added here, because telling someone the wrong amount is the worst mistake the app can make. These are results for single photos; the app also waits for 4 matching frames out of 5.

Passing is necessary but not enough. Speed and accuracy must still be measured on budget phones with the live camera, and with blind and low-vision users.

## What the app needs

Use the files that `export.py` names, together with `currency_model.json`. To get the same results as in testing, the app must:

1. Turn the frame upright and convert it to RGB.
2. Crop the center square and resize it smoothly to 224 × 224.
3. Pass the values from 0 to 255 as float32, channels first. The model scales them itself.
4. Take the highest probability. Stay silent if it is below 0.85 or the class is `background`.

The app has no ONNX runtime yet. That is the next step once a real model passes.

## Differences from the specification

- **Number of values:** the specification says 15 riel classes but lists 14. These scripts use the 14 listed.
- **INT8:** weights are INT8, but values between layers use 16 bits. With 8 bits, accuracy on the drawn notes fell from 100% to 34%. The file is 1.8 MB either way. If shrinking still costs more than 0.5 points, `export.py` picks the 6.5 MB full-size model.
- **ONNX opset 18** is used in place of 17, because the current PyTorch exporter targets 18 and later. The model takes one image at a time.
- **Image variations** use torchvision in place of Albumentations, which needs one package less.

## Test the scripts

```bash
uv run pytest
```

This takes about half a minute and needs no photos.
