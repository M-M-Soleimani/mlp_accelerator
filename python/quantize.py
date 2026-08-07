"""
Weight quantization utilities.
"""

import numpy as np

from config import (
    WEIGHTS_DIR,
    INT8_DIR,
    INT16_DIR,
)


def quantize(weights, fractional_bits):
    """
    Quantize floating-point weights.
    """

    scale = 2 ** fractional_bits

    return np.round(
        weights * scale
    ).astype(np.int32)


def main():

    files = [
        "w1.npy",
        "b1.npy",
        "w2.npy",
        "b2.npy",
    ]

    for file_name in files:

        weights = np.load(
            WEIGHTS_DIR / file_name
        )

        int8_weights = quantize(
            weights,
            fractional_bits=4,
        )

        int16_weights = quantize(
            weights,
            fractional_bits=8,
        )

        np.save(
            INT8_DIR / file_name,
            int8_weights,
        )

        np.save(
            INT16_DIR / file_name,
            int16_weights,
        )

        print(
            f"{file_name} quantized."
        )


if __name__ == "__main__":
    main()