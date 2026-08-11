"""
Fixed-point quantization utilities for model parameters and input data.
"""

from pathlib import Path

import numpy as np

from config import (
    WEIGHTS_DIR,
    INT8_DIR,
    INT16_DIR,
    INT8_BITS,
    INT8_FRACTIONAL_BITS,
    INT16_BITS,
    INT16_FRACTIONAL_BITS,
    QUANTIZATION_RESULTS_DIR,
    SATURATION_REPORT_PATH,
    INT8_INPUT_DIR,
    INT16_INPUT_DIR,
)
from dataset import load_and_preprocess

WEIGHT_FILES = (
    "w1.npy",
    "b1.npy",
    "w2.npy",
    "b2.npy",
)


def get_integer_range(num_bits: int) -> tuple[int, int]:
    """
    Return the signed integer range for the given bit width.
    """

    min_value = -(2 ** (num_bits - 1))
    max_value = (2 ** (num_bits - 1)) - 1

    return min_value, max_value


def get_integer_dtype(num_bits: int) -> np.dtype:
    """
    Return the NumPy integer dtype corresponding to the bit width.
    """

    if num_bits == 8:
        return np.dtype(np.int8)

    if num_bits == 16:
        return np.dtype(np.int16)

    raise ValueError("Supported bit widths are 8 and 16.")


def get_q_format(
    num_bits: int,
    fractional_bits: int,
) -> str:
    """
    Return the fixed-point Q-format.
    """

    integer_bits = num_bits - fractional_bits

    return f"Q({fractional_bits},{integer_bits})"


def quantize_array(
    values: np.ndarray,
    num_bits: int,
    fractional_bits: int,
) -> tuple[np.ndarray, dict]:
    """
    Quantize a floating-point array using signed fixed-point representation.
    """

    if num_bits not in (8, 16):
        raise ValueError("num_bits must be either 8 or 16.")

    if fractional_bits < 0:
        raise ValueError("fractional_bits cannot be negative.")

    if fractional_bits >= num_bits:
        raise ValueError("fractional_bits must be smaller than num_bits.")

    if values.size == 0:
        raise ValueError("Cannot quantize an empty array.")

    values_float = values.astype(
        np.float64,
        copy=False,
    )

    if not np.all(np.isfinite(values_float)):
        raise ValueError("Input contains NaN or Inf values.")

    dtype = get_integer_dtype(num_bits)

    scale = 2**fractional_bits

    min_value, max_value = get_integer_range(num_bits)

    q_format = get_q_format(
        num_bits,
        fractional_bits,
    )

    scaled = values_float * scale

    rounded = np.round(scaled)

    saturated_low_mask = rounded < min_value

    saturated_high_mask = rounded > max_value

    saturated_mask = saturated_low_mask | saturated_high_mask

    saturated_low_count = int(np.count_nonzero(saturated_low_mask))

    saturated_high_count = int(np.count_nonzero(saturated_high_mask))

    saturation_count = int(np.count_nonzero(saturated_mask))

    total_values = values_float.size

    saturation_ratio = saturation_count / total_values

    clipped = np.clip(
        rounded,
        min_value,
        max_value,
    )

    quantized = clipped.astype(dtype)

    dequantized = quantized.astype(np.float64) / scale

    rounded_dequantized = rounded / scale

    total_error = values_float - dequantized

    quantization_error = values_float - rounded_dequantized

    saturation_error = rounded_dequantized - dequantized

    statistics = {
        "dtype": str(dtype),
        "bits": num_bits,
        "fractional_bits": fractional_bits,
        "q_format": q_format,
        "scale": scale,
        "total_values": total_values,
        "memory_bytes": int(quantized.nbytes),
        "float_min": float(values_float.min()),
        "float_max": float(values_float.max()),
        "scaled_min": float(scaled.min()),
        "scaled_max": float(scaled.max()),
        "quantized_min": int(quantized.min()),
        "quantized_max": int(quantized.max()),
        "dequantized_min": float(dequantized.min()),
        "dequantized_max": float(dequantized.max()),
        "mae": float(np.mean(np.abs(total_error))),
        "mse": float(np.mean(total_error**2)),
        "quantization_mae": float(np.mean(np.abs(quantization_error))),
        "quantization_mse": float(np.mean(quantization_error**2)),
        "saturation_mae": float(np.mean(np.abs(saturation_error))),
        "saturation_mse": float(np.mean(saturation_error**2)),
        "saturated_low_count": (saturated_low_count),
        "saturated_high_count": (saturated_high_count),
        "saturation_count": (saturation_count),
        "saturation_ratio": (saturation_ratio),
        "saturation_detected": (saturation_count > 0),
        "min_integer": min_value,
        "max_integer": max_value,
    }

    return quantized, statistics


def quantize_parameter_file(
    file_name: str,
    output_dir: Path,
    num_bits: int,
    fractional_bits: int,
) -> dict:
    """
    Quantize and save a single model parameter file.
    """

    output_dir.mkdir(
        parents=True,
        exist_ok=True,
    )

    values = np.load(WEIGHTS_DIR / file_name)

    quantized, statistics = quantize_array(
        values,
        num_bits,
        fractional_bits,
    )

    np.save(
        output_dir / file_name,
        quantized,
    )

    return statistics


def quantize_parameters(
    output_dir: Path,
    num_bits: int,
    fractional_bits: int,
) -> dict[str, dict]:
    """
    Quantize all exported model parameters.
    """

    results = {}

    for file_name in WEIGHT_FILES:
        results[file_name] = quantize_parameter_file(
            file_name,
            output_dir,
            num_bits,
            fractional_bits,
        )

    return results


def quantize_inputs(
    output_dir: Path,
    num_bits: int,
    fractional_bits: int,
) -> dict[str, dict]:
    """
    Quantize the preprocessed MNIST training and test inputs.
    """

    output_dir.mkdir(
        parents=True,
        exist_ok=True,
    )

    (
        x_train,
        _,
    ), (
        x_test,
        _,
    ) = load_and_preprocess()

    train_quantized, train_statistics = quantize_array(
        x_train,
        num_bits,
        fractional_bits,
    )

    test_quantized, test_statistics = quantize_array(
        x_test,
        num_bits,
        fractional_bits,
    )

    np.save(
        output_dir / "x_train.npy",
        train_quantized,
    )

    np.save(
        output_dir / "x_test.npy",
        test_quantized,
    )

    return {
        "x_train": train_statistics,
        "x_test": test_statistics,
    }


def format_statistics(
    name: str,
    statistics: dict,
) -> str:
    """
    Format quantization statistics for the report.
    """

    status = (
        "SATURATION DETECTED" if statistics["saturation_detected"] else "NO SATURATION"
    )

    return (
        f"Parameter: {name}\n"
        f"Dtype: {statistics['dtype']}\n"
        f"Q-format: {statistics['q_format']}\n"
        f"Bits: {statistics['bits']}\n"
        f"Fractional bits: "
        f"{statistics['fractional_bits']}\n"
        f"Scale: {statistics['scale']}\n"
        f"Values: {statistics['total_values']}\n"
        f"Memory: "
        f"{statistics['memory_bytes']} bytes\n"
        f"Float range: "
        f"[{statistics['float_min']:.8f}, "
        f"{statistics['float_max']:.8f}]\n"
        f"Scaled range: "
        f"[{statistics['scaled_min']:.8f}, "
        f"{statistics['scaled_max']:.8f}]\n"
        f"Integer range: "
        f"[{statistics['min_integer']}, "
        f"{statistics['max_integer']}]\n"
        f"Quantized range: "
        f"[{statistics['quantized_min']}, "
        f"{statistics['quantized_max']}]\n"
        f"Dequantized range: "
        f"[{statistics['dequantized_min']:.8f}, "
        f"{statistics['dequantized_max']:.8f}]\n"
        f"Total MAE: "
        f"{statistics['mae']:.10f}\n"
        f"Total MSE: "
        f"{statistics['mse']:.10f}\n"
        f"Quantization MAE: "
        f"{statistics['quantization_mae']:.10f}\n"
        f"Quantization MSE: "
        f"{statistics['quantization_mse']:.10f}\n"
        f"Saturation MAE: "
        f"{statistics['saturation_mae']:.10f}\n"
        f"Saturation MSE: "
        f"{statistics['saturation_mse']:.10f}\n"
        f"Saturated low: "
        f"{statistics['saturated_low_count']}\n"
        f"Saturated high: "
        f"{statistics['saturated_high_count']}\n"
        f"Total saturated: "
        f"{statistics['saturation_count']}\n"
        f"Saturation ratio: "
        f"{statistics['saturation_ratio'] * 100:.6f}%\n"
        f"Status: {status}\n"
    )


def write_report(
    int8_parameters: dict[str, dict],
    int16_parameters: dict[str, dict],
    int8_inputs: dict[str, dict],
    int16_inputs: dict[str, dict],
) -> None:
    """
    Write a complete quantization report.
    """

    SATURATION_REPORT_PATH.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    with open(
        SATURATION_REPORT_PATH,
        "w",
        encoding="utf-8",
    ) as file:

        file.write("Fixed-Point Quantization Report\n")
        file.write("=" * 70 + "\n\n")

        file.write("INT8 Model Parameters\n")
        file.write("-" * 70 + "\n\n")

        for name, statistics in int8_parameters.items():
            file.write(
                format_statistics(
                    name,
                    statistics,
                )
            )
            file.write("\n")

        file.write("\nINT8 Input Data\n")
        file.write("-" * 70 + "\n\n")

        for name, statistics in int8_inputs.items():
            file.write(
                format_statistics(
                    name,
                    statistics,
                )
            )
            file.write("\n")

        file.write("\nINT16 Model Parameters\n")
        file.write("-" * 70 + "\n\n")

        for name, statistics in int16_parameters.items():
            file.write(
                format_statistics(
                    name,
                    statistics,
                )
            )
            file.write("\n")

        file.write("\nINT16 Input Data\n")
        file.write("-" * 70 + "\n\n")

        for name, statistics in int16_inputs.items():
            file.write(
                format_statistics(
                    name,
                    statistics,
                )
            )
            file.write("\n")


def print_summary(
    int8_parameters: dict[str, dict],
    int16_parameters: dict[str, dict],
    int8_inputs: dict[str, dict],
    int16_inputs: dict[str, dict],
) -> None:
    """
    Print a concise quantization summary.
    """

    print("\nQuantization Summary")
    print("=" * 70)

    print("\nModel Parameters")

    for name in WEIGHT_FILES:

        int8 = int8_parameters[name]
        int16 = int16_parameters[name]

        print(f"\n{name}")

        print(
            f"  INT8  | "
            f"{int8['q_format']} | "
            f"{int8['dtype']} | "
            f"MAE={int8['mae']:.8f} | "
            f"Saturation="
            f"{int8['saturation_ratio'] * 100:.4f}%"
        )

        print(
            f"  INT16 | "
            f"{int16['q_format']} | "
            f"{int16['dtype']} | "
            f"MAE={int16['mae']:.8f} | "
            f"Saturation="
            f"{int16['saturation_ratio'] * 100:.4f}%"
        )

    print("\nInput Data")

    for name in ("x_train", "x_test"):

        int8 = int8_inputs[name]
        int16 = int16_inputs[name]

        print(f"\n{name}")

        print(
            f"  INT8  | "
            f"{int8['q_format']} | "
            f"{int8['dtype']} | "
            f"MAE={int8['mae']:.8f} | "
            f"Saturation="
            f"{int8['saturation_ratio'] * 100:.4f}%"
        )

        print(
            f"  INT16 | "
            f"{int16['q_format']} | "
            f"{int16['dtype']} | "
            f"MAE={int16['mae']:.8f} | "
            f"Saturation="
            f"{int16['saturation_ratio'] * 100:.4f}%"
        )


def main() -> None:
    """
    Execute the complete quantization pipeline.
    """

    print("Starting quantization pipeline...")

    print("\nQuantizing INT8 model parameters...")

    int8_parameters = quantize_parameters(
        INT8_DIR,
        INT8_BITS,
        INT8_FRACTIONAL_BITS,
    )

    print("Quantizing INT8 input data...")

    int8_inputs = quantize_inputs(
        INT8_INPUT_DIR,
        INT8_BITS,
        INT8_FRACTIONAL_BITS,
    )

    print("\nQuantizing INT16 model parameters...")

    int16_parameters = quantize_parameters(
        INT16_DIR,
        INT16_BITS,
        INT16_FRACTIONAL_BITS,
    )

    print("Quantizing INT16 input data...")

    int16_inputs = quantize_inputs(
        INT16_INPUT_DIR,
        INT16_BITS,
        INT16_FRACTIONAL_BITS,
    )

    write_report(
        int8_parameters,
        int16_parameters,
        int8_inputs,
        int16_inputs,
    )

    print_summary(
        int8_parameters,
        int16_parameters,
        int8_inputs,
        int16_inputs,
    )

    print("\nQuantization completed successfully.")


if __name__ == "__main__":
    main()
