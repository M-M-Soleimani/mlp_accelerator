"""
Fixed-point reference model for MLP hardware verification.
"""

from dataclasses import dataclass

import numpy as np
import tensorflow as tf
from sklearn.metrics import (
    accuracy_score,
    f1_score,
    precision_score,
    recall_score,
)

from config import (
    DATA_DIR,
    INT8_BITS,
    INT8_FRACTIONAL_BITS,
    INT16_BITS,
    INT16_FRACTIONAL_BITS,
    MODEL_PATH,
    QUANTIZATION_RESULTS_DIR,
    QUANTIZED_WEIGHTS_DIR,
    WEIGHTS_DIR,
    VERIFICATION_RESULTS_PATH,
)

# =============================================================================
# Precision configuration
# =============================================================================


@dataclass(frozen=True)
class PrecisionConfig:
    """Fixed-point configuration for one inference experiment."""

    name: str
    data_bits: int
    fractional_bits: int
    accumulator_bits: int


CONFIGURATIONS = (
    PrecisionConfig(
        name="INT8_ACC16",
        data_bits=INT8_BITS,
        fractional_bits=INT8_FRACTIONAL_BITS,
        accumulator_bits=16,
    ),
    PrecisionConfig(
        name="INT8_ACC32",
        data_bits=INT8_BITS,
        fractional_bits=INT8_FRACTIONAL_BITS,
        accumulator_bits=32,
    ),
    PrecisionConfig(
        name="INT16_ACC16",
        data_bits=INT16_BITS,
        fractional_bits=INT16_FRACTIONAL_BITS,
        accumulator_bits=16,
    ),
    PrecisionConfig(
        name="INT16_ACC32",
        data_bits=INT16_BITS,
        fractional_bits=INT16_FRACTIONAL_BITS,
        accumulator_bits=32,
    ),
)


# =============================================================================
# Integer range utilities
# =============================================================================


def get_integer_range(bits: int) -> tuple[int, int]:
    """Return the signed integer range for a given bit width."""

    if bits <= 0:
        raise ValueError("Bit width must be positive.")

    minimum = -(2 ** (bits - 1))
    maximum = (2 ** (bits - 1)) - 1

    return minimum, maximum


def saturate(
    values: np.ndarray,
    bits: int,
) -> tuple[np.ndarray, int, int]:
    """
    Saturate integer values to a signed fixed-width range.

    Returns:
        Saturated values, lower saturation count, upper saturation count.
    """

    minimum, maximum = get_integer_range(bits)

    values = np.asarray(
        values,
        dtype=np.int64,
    )

    lower_mask = values < minimum
    upper_mask = values > maximum

    saturated = np.clip(
        values,
        minimum,
        maximum,
    )

    return (
        saturated,
        int(np.count_nonzero(lower_mask)),
        int(np.count_nonzero(upper_mask)),
    )


# =============================================================================
# Fixed-point scaling
# =============================================================================


def rescale(
    values: np.ndarray,
    source_fractional_bits: int,
    target_fractional_bits: int,
) -> np.ndarray:
    """Convert fixed-point integers between fractional precisions."""

    values = np.asarray(
        values,
        dtype=np.int64,
    )

    shift = source_fractional_bits - target_fractional_bits

    if shift > 0:
        return values >> shift

    if shift < 0:
        return values << (-shift)

    return values.copy()


# =============================================================================
# Dataset loading
# =============================================================================


def load_test_labels() -> np.ndarray:
    """Load MNIST test labels."""

    (_, _), (_, y_test) = tf.keras.datasets.mnist.load_data()

    return y_test


def load_fp32_test_data() -> np.ndarray:
    """Load and preprocess floating-point MNIST test images."""

    (_, _), (x_test, _) = tf.keras.datasets.mnist.load_data()

    return x_test.reshape(-1, 784).astype(np.float32) / 255.0


def load_quantized_test_data(
    config: PrecisionConfig,
) -> np.ndarray:
    """Load quantized MNIST test inputs."""

    data_dir = DATA_DIR / "quantized" / f"int{config.data_bits}"

    return np.load(data_dir / "x_test.npy")


# =============================================================================
# Weight loading
# =============================================================================


def load_fp32_parameters() -> dict[str, np.ndarray]:
    """Load floating-point model parameters."""

    return {
        "w1": np.load(WEIGHTS_DIR / "w1.npy"),
        "b1": np.load(WEIGHTS_DIR / "b1.npy"),
        "w2": np.load(WEIGHTS_DIR / "w2.npy"),
        "b2": np.load(WEIGHTS_DIR / "b2.npy"),
    }


def load_quantized_parameters(
    config: PrecisionConfig,
) -> dict[str, np.ndarray]:
    """Load quantized model parameters."""

    parameter_dir = QUANTIZED_WEIGHTS_DIR / f"int{config.data_bits}"

    return {
        "w1": np.load(parameter_dir / "w1.npy"),
        "b1": np.load(parameter_dir / "b1.npy"),
        "w2": np.load(parameter_dir / "w2.npy"),
        "b2": np.load(parameter_dir / "b2.npy"),
    }


# =============================================================================
# Fixed-point dense layer
# =============================================================================


def fixed_point_dense(
    inputs: np.ndarray,
    weights: np.ndarray,
    bias: np.ndarray,
    fractional_bits: int,
    accumulator_bits: int,
) -> tuple[np.ndarray, dict[str, int]]:
    """
    Perform a fixed-point dense layer using integer arithmetic.

    The multiplication result has twice the input fractional precision.
    Bias is aligned before accumulation.
    """

    inputs = np.asarray(
        inputs,
        dtype=np.int64,
    )

    weights = np.asarray(
        weights,
        dtype=np.int64,
    )

    bias = np.asarray(
        bias,
        dtype=np.int64,
    )

    product_fractional_bits = 2 * fractional_bits

    accumulated = inputs @ weights

    bias_aligned = bias << fractional_bits

    accumulated = accumulated + bias_aligned

    accumulated, lower_count, upper_count = saturate(
        accumulated,
        accumulator_bits,
    )

    saturation = {
        "low": lower_count,
        "high": upper_count,
        "total": lower_count + upper_count,
    }

    return (
        accumulated,
        {
            "fractional_bits": product_fractional_bits,
            "saturation": saturation,
        },
    )


# =============================================================================
# Fixed-point MLP
# =============================================================================


def fixed_point_mlp(
    x_test: np.ndarray,
    parameters: dict[str, np.ndarray],
    config: PrecisionConfig,
) -> tuple[np.ndarray, dict]:
    """Run MLP inference using fixed-point integer arithmetic."""

    # -------------------------------------------------------------------------
    # Hidden layer
    # -------------------------------------------------------------------------

    hidden_accumulator, hidden_info = fixed_point_dense(
        inputs=x_test,
        weights=parameters["w1"],
        bias=parameters["b1"],
        fractional_bits=config.fractional_bits,
        accumulator_bits=config.accumulator_bits,
    )

    hidden = rescale(
        hidden_accumulator,
        source_fractional_bits=hidden_info["fractional_bits"],
        target_fractional_bits=config.fractional_bits,
    )

    # ReLU activation.
    hidden = np.maximum(
        hidden,
        0,
    )

    # -------------------------------------------------------------------------
    # Output layer
    # -------------------------------------------------------------------------

    output_accumulator, output_info = fixed_point_dense(
        inputs=hidden,
        weights=parameters["w2"],
        bias=parameters["b2"],
        fractional_bits=config.fractional_bits,
        accumulator_bits=config.accumulator_bits,
    )

    predictions = np.argmax(
        output_accumulator,
        axis=1,
    )

    saturation = {
        "hidden_low": hidden_info["saturation"]["low"],
        "hidden_high": hidden_info["saturation"]["high"],
        "hidden_total": hidden_info["saturation"]["total"],
        "output_low": output_info["saturation"]["low"],
        "output_high": output_info["saturation"]["high"],
        "output_total": output_info["saturation"]["total"],
    }

    saturation["total"] = saturation["hidden_total"] + saturation["output_total"]

    return predictions, saturation


# =============================================================================
# Evaluation metrics
# =============================================================================


def calculate_metrics(
    y_true: np.ndarray,
    y_pred: np.ndarray,
) -> dict[str, float]:
    """Calculate classification metrics."""

    return {
        "accuracy": accuracy_score(
            y_true,
            y_pred,
        ),
        "precision": precision_score(
            y_true,
            y_pred,
            average="weighted",
            zero_division=0,
        ),
        "recall": recall_score(
            y_true,
            y_pred,
            average="weighted",
            zero_division=0,
        ),
        "f1": f1_score(
            y_true,
            y_pred,
            average="weighted",
            zero_division=0,
        ),
    }


# =============================================================================
# FP32 baseline
# =============================================================================


def evaluate_fp32(
    x_test: np.ndarray,
    y_test: np.ndarray,
) -> tuple[np.ndarray, dict[str, float]]:
    """Evaluate the original floating-point model."""

    model = tf.keras.models.load_model(MODEL_PATH)

    probabilities = model.predict(
        x_test,
        verbose=0,
    )

    predictions = np.argmax(
        probabilities,
        axis=1,
    )

    metrics = calculate_metrics(
        y_test,
        predictions,
    )

    return predictions, metrics


# =============================================================================
# Result reporting
# =============================================================================


def print_result(
    name: str,
    metrics: dict[str, float],
    saturation: dict | None = None,
    agreement: float | None = None,
    accuracy_drop: float | None = None,
) -> None:
    """Print evaluation results."""

    print()
    print(f"## {name}")
    print()
    print(f"Accuracy  : {metrics['accuracy'] * 100:.4f}%")
    print(f"Precision : {metrics['precision'] * 100:.4f}%")
    print(f"Recall    : {metrics['recall'] * 100:.4f}%")
    print(f"F1 Score  : {metrics['f1'] * 100:.4f}%")

    if agreement is not None:
        print(f"FP32 Agreement : " f"{agreement * 100:.4f}%")

    if accuracy_drop is not None:
        print(f"Accuracy Drop  : " f"{accuracy_drop * 100:.4f} percentage points")

    if saturation is not None:
        print()
        print("Saturation")
        print(f"  Hidden Low    : " f"{saturation['hidden_low']}")
        print(f"  Hidden High   : " f"{saturation['hidden_high']}")
        print(f"  Hidden Total  : " f"{saturation['hidden_total']}")
        print(f"  Output Low    : " f"{saturation['output_low']}")
        print(f"  Output High   : " f"{saturation['output_high']}")
        print(f"  Output Total  : " f"{saturation['output_total']}")
        print(f"  Total         : " f"{saturation['total']}")


# =============================================================================
# Result saving
# =============================================================================


def save_results(
    results: list[dict],
) -> None:
    """Save detailed hardware verification results."""

    QUANTIZATION_RESULTS_DIR.mkdir(
        parents=True,
        exist_ok=True,
    )

    output_path = VERIFICATION_RESULTS_PATH

    with open(
        output_path,
        "w",
        encoding="utf-8",
    ) as file:

        file.write("# Hardware Verification Results\n\n")

        # ---------------------------------------------------------------------
        # Detailed results
        # ---------------------------------------------------------------------

        for result in results:

            file.write(f"## {result['name']}\n\n")

            file.write(
                f"Accuracy  : "
                f"{result['accuracy'] * 100:.4f}%\n"
            )

            file.write(
                f"Precision : "
                f"{result['precision'] * 100:.4f}%\n"
            )

            file.write(
                f"Recall    : "
                f"{result['recall'] * 100:.4f}%\n"
            )

            file.write(
                f"F1 Score  : "
                f"{result['f1'] * 100:.4f}%\n"
            )

            if "agreement" in result:
                file.write(
                    f"FP32 Agreement : "
                    f"{result['agreement'] * 100:.4f}%\n"
                )

            if "accuracy_drop" in result:
                file.write(
                    f"Accuracy Drop  : "
                    f"{result['accuracy_drop'] * 100:.4f} "
                    f"percentage points\n"
                )

            if "saturation" in result:

                saturation = result["saturation"]

                file.write("\n")
                file.write("Saturation\n")

                file.write(
                    f"Hidden Low    : "
                    f"{saturation['hidden_low']}\n"
                )

                file.write(
                    f"Hidden High   : "
                    f"{saturation['hidden_high']}\n"
                )

                file.write(
                    f"Hidden Total  : "
                    f"{saturation['hidden_total']}\n"
                )

                file.write(
                    f"Output Low    : "
                    f"{saturation['output_low']}\n"
                )

                file.write(
                    f"Output High   : "
                    f"{saturation['output_high']}\n"
                )

                file.write(
                    f"Output Total  : "
                    f"{saturation['output_total']}\n"
                )

                file.write(
                    f"Total         : "
                    f"{saturation['total']}\n"
                )

            file.write("\n")

        # ---------------------------------------------------------------------
        # Configuration comparison
        # ---------------------------------------------------------------------

        file.write("## Configuration Comparison\n\n")

        file.write(
            f"{'Configuration':<18}"
            f"{'Accuracy':>12}"
            f"{'Agreement':>14}"
            f"{'Acc. Drop':>14}"
            f"{'Saturation':>14}\n"
        )

        file.write("-" * 72 + "\n")

        for result in results:

            agreement = result.get(
                "agreement",
                1.0,
            )

            accuracy_drop = result.get(
                "accuracy_drop",
                0.0,
            )

            saturation = result.get(
                "saturation",
                {},
            ).get(
                "total",
                0,
            )

            file.write(
                f"{result['name']:<18}"
                f"{result['accuracy'] * 100:>11.4f}%"
                f"{agreement * 100:>13.4f}%"
                f"{accuracy_drop * 100:>13.4f}"
                f"{saturation:>14}\n"
            )

def print_comparison_table(
    results: list[dict],
) -> None:
    """Print a compact comparison table."""

    print()
    print("=" * 88)
    print("Configuration Comparison")
    print("=" * 88)

    print(
        f"{'Configuration':<18}"
        f"{'Accuracy':>12}"
        f"{'Agreement':>14}"
        f"{'Acc. Drop':>14}"
        f"{'Saturation':>14}"
    )

    print("-" * 88)

    for result in results:

        agreement = result.get(
            "agreement",
            1.0,
        )

        accuracy_drop = result.get(
            "accuracy_drop",
            0.0,
        )

        saturation = result.get(
            "saturation",
            {},
        ).get(
            "total",
            0,
        )

        print(
            f"{result['name']:<18}"
            f"{result['accuracy'] * 100:>11.4f}%"
            f"{agreement * 100:>13.4f}%"
            f"{accuracy_drop * 100:>13.4f}"
            f"{saturation:>14}"
        )

    print("=" * 88)


# =============================================================================
# Main pipeline
# =============================================================================


def main() -> None:
    """Run the complete hardware verification pipeline."""

    print("Starting fixed-point hardware verification...")

    print()
    print("Loading test labels...")

    y_test = load_test_labels()

    # -------------------------------------------------------------------------
    # FP32 baseline
    # -------------------------------------------------------------------------

    print("Evaluating FP32 baseline...")

    x_test_fp32 = load_fp32_test_data()

    fp32_predictions, fp32_metrics = evaluate_fp32(
        x_test_fp32,
        y_test,
    )

    print_result(
        "FP32 Baseline",
        fp32_metrics,
    )

    results = [
        {
            "name": "FP32",
            **fp32_metrics,
            "agreement": 1.0,
            "accuracy_drop": 0.0,
        }
    ]

    # -------------------------------------------------------------------------
    # Fixed-point configurations
    # -------------------------------------------------------------------------

    for config in CONFIGURATIONS:

        print()
        print(f"Evaluating {config.name}...")

        x_test = load_quantized_test_data(config)

        parameters = load_quantized_parameters(config)

        predictions, saturation = fixed_point_mlp(
            x_test=x_test,
            parameters=parameters,
            config=config,
        )

        metrics = calculate_metrics(
            y_test,
            predictions,
        )

        # Agreement with FP32 predictions.
        agreement = float(np.mean(predictions == fp32_predictions))

        # Accuracy difference from FP32.
        accuracy_drop = fp32_metrics["accuracy"] - metrics["accuracy"]

        print_result(
            config.name,
            metrics,
            saturation,
            agreement,
            accuracy_drop,
        )

        results.append(
            {
                "name": config.name,
                **metrics,
                "agreement": agreement,
                "accuracy_drop": accuracy_drop,
                "saturation": saturation,
            }
        )

    # -------------------------------------------------------------------------
    # Comparison
    # -------------------------------------------------------------------------

    print_comparison_table(results)

    # -------------------------------------------------------------------------
    # Save results
    # -------------------------------------------------------------------------

    print()
    print("Saving verification results...")

    save_results(results)

    print()
    print("Hardware verification completed successfully.")


if __name__ == "__main__":
    main()
