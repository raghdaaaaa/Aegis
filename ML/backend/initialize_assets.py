from __future__ import annotations

import gzip
import os
from pathlib import Path
from urllib.request import Request, urlopen


ML_DIR = Path(os.environ.get("AEGIS_ML_DIR", "/app/assets"))
DATASET_DIR = ML_DIR / "dataset"
MODELS_DIR = ML_DIR / "models"

DATASETS = {
    "fraudTrain.csv.gz": (
        "https://media.githubusercontent.com/media/raghdaaaaa/Aegis/main/ML/dataset/fraudTrain.csv"
    ),
    "fraudTest.csv.gz": (
        "https://media.githubusercontent.com/media/raghdaaaaa/Aegis/main/ML/dataset/fraudTest.csv"
    ),
}

MODELS = {
    "best_model.pkl": "https://raw.githubusercontent.com/raghdaaaaa/Aegis/main/ML/models/best_model.pkl",
    "best_threshold.pkl": "https://raw.githubusercontent.com/raghdaaaaa/Aegis/main/ML/models/best_threshold.pkl",
    "isolation_forest.pkl": "https://raw.githubusercontent.com/raghdaaaaa/Aegis/main/ML/models/isolation_forest.pkl",
    "decision_layer.pkl": "https://raw.githubusercontent.com/raghdaaaaa/Aegis/main/ML/models/decision_layer.pkl",
    "evaluation_metrics.json": "https://raw.githubusercontent.com/raghdaaaaa/Aegis/main/ML/models/evaluation_metrics.json",
}


def download(url: str, destination: Path, compress: bool = False) -> None:
    if destination.is_file() and destination.stat().st_size > 0:
        print(f"Already exists: {destination.name}")
        return

    destination.parent.mkdir(parents=True, exist_ok=True)
    temporary = destination.with_name(destination.name + ".part")
    request = Request(url, headers={"User-Agent": "Aegis-assets-setup"})

    try:
        with urlopen(request, timeout=180) as response:
            if compress:
                with gzip.open(temporary, "wb", compresslevel=6) as output:
                    while chunk := response.read(1024 * 1024):
                        output.write(chunk)
            else:
                with temporary.open("wb") as output:
                    while chunk := response.read(1024 * 1024):
                        output.write(chunk)

        if temporary.stat().st_size == 0:
            raise RuntimeError(f"Downloaded file is empty: {destination.name}")

        os.replace(temporary, destination)
        print(f"Downloaded {destination.name}: {destination.stat().st_size:,} bytes")
    except Exception:
        temporary.unlink(missing_ok=True)
        raise


def main() -> None:
    print(f"Preparing persistent assets in {ML_DIR}")
    for filename, url in DATASETS.items():
        download(url, DATASET_DIR / filename, compress=True)

    for filename, url in MODELS.items():
        download(url, MODELS_DIR / filename)

    print("Asset setup completed.")


if __name__ == "__main__":
    main()
