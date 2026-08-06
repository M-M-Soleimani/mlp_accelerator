"""
Weight export utility.
"""

import numpy as np
from tensorflow import keras

from config import MODEL_PATH, WEIGHTS_DIR


def main() -> None:
    """
    Export model weights.
    """

    print("Loading model...")

    model = keras.models.load_model(MODEL_PATH)

    weights = model.get_weights()

    w1, b1, w2, b2 = weights

    np.save(WEIGHTS_DIR / "w1.npy", w1)
    np.save(WEIGHTS_DIR / "b1.npy", b1)

    np.save(WEIGHTS_DIR / "w2.npy", w2)
    np.save(WEIGHTS_DIR / "b2.npy", b2)

    print("\nExport completed.\n")

    print(f"w1: {w1.shape}")
    print(f"b1: {b1.shape}")
    print(f"w2: {w2.shape}")
    print(f"b2: {b2.shape}")


if __name__ == "__main__":
    main()