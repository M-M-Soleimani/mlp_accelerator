"""
Model evaluation utilities.

Evaluates the trained FP32 MLP model on the MNIST test set
and generates standard classification metrics.
"""

from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import tensorflow as tf
from matplotlib.colors import PowerNorm
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix,
    f1_score,
    precision_score,
    recall_score,
)

from config import (
    CLASSIFICATION_REPORT_PATH,
    CONFUSION_MATRIX_PATH,
    METRICS_PATH,
    MODEL_PATH,
)
from dataset import load_and_preprocess
from utils import create_directories


def evaluate_model(
    model: tf.keras.Model,
    x_test: np.ndarray,
    y_test: np.ndarray,
) -> dict[str, float]:
    """
    Evaluate the model and compute classification metrics.

    Args:
        model: Trained Keras model.
        x_test: Preprocessed test samples.
        y_test: Ground-truth labels.

    Returns:
        Dictionary containing evaluation metrics.
    """

    probabilities = model.predict(
        x_test,
        verbose=0,
    )

    y_pred = np.argmax(
        probabilities,
        axis=1,
    )

    accuracy = accuracy_score(
        y_test,
        y_pred,
    )

    precision = precision_score(
        y_test,
        y_pred,
        average="weighted",
        zero_division=0,
    )

    recall = recall_score(
        y_test,
        y_pred,
        average="weighted",
        zero_division=0,
    )

    f1 = f1_score(
        y_test,
        y_pred,
        average="weighted",
        zero_division=0,
    )

    return {
        "accuracy": accuracy,
        "precision": precision,
        "recall": recall,
        "f1_score": f1,
    }


def save_metrics(
    metrics: dict[str, float],
    output_path: Path,
) -> None:
    """
    Save evaluation metrics to a text file.

    Args:
        metrics: Evaluation metrics.
        output_path: Output file path.
    """

    output_path.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    with open(
        output_path,
        "w",
        encoding="utf-8",
    ) as file:

        file.write("Model Evaluation Results\n")
        file.write("=" * 40 + "\n\n")

        file.write(f"Accuracy  : " f"{metrics['accuracy'] * 100:.4f}%\n")

        file.write(f"Precision : " f"{metrics['precision'] * 100:.4f}%\n")

        file.write(f"Recall    : " f"{metrics['recall'] * 100:.4f}%\n")

        file.write(f"F1 Score  : " f"{metrics['f1_score'] * 100:.4f}%\n")


def save_classification_report(
    y_test: np.ndarray,
    y_pred: np.ndarray,
    output_path: Path,
) -> None:
    """
    Save the detailed classification report.

    Args:
        y_test: Ground-truth labels.
        y_pred: Predicted labels.
        output_path: Output file path.
    """

    output_path.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    report = classification_report(
        y_test,
        y_pred,
        digits=4,
        zero_division=0,
    )

    with open(
        output_path,
        "w",
        encoding="utf-8",
    ) as file:

        file.write("Classification Report\n")
        file.write("=" * 40 + "\n\n")
        file.write(report)

def save_confusion_matrix(
    y_test: np.ndarray,
    y_pred: np.ndarray,
    output_path: Path,
) -> None:
    """
    Generate and save a normalized confusion matrix.

    Args:
        y_test: Ground-truth labels.
        y_pred: Predicted labels.
        output_path: Output image path.
    """

    output_path.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    matrix = confusion_matrix(
        y_test,
        y_pred,
    )

    normalized_matrix = (
        matrix.astype(np.float64)
        / matrix.sum(axis=1, keepdims=True)
    )

    figure, axis = plt.subplots(
        figsize=(9, 8),
    )

    image = axis.imshow(
        normalized_matrix,
        interpolation="nearest",
        cmap="Blues",
        norm=PowerNorm(
            gamma=0.45,
            vmin=0.0,
            vmax=1.0,
        ),
    )

    colorbar = figure.colorbar(
        image,
        ax=axis,
        fraction=0.046,
        pad=0.04,
    )

    colorbar.ax.set_ylabel(
        "Classification Rate",
        rotation=-90,
        va="bottom",
    )

    axis.set(
        title="MNIST Confusion Matrix",
        xlabel="Predicted Label",
        ylabel="True Label",
        xticks=np.arange(10),
        yticks=np.arange(10),
    )

    threshold = 0.35

    for row in range(normalized_matrix.shape[0]):
        for column in range(normalized_matrix.shape[1]):

            percentage = normalized_matrix[
                row,
                column,
            ]

            axis.text(
                column,
                row,
                f"{percentage:.1%}",
                ha="center",
                va="center",
                fontsize=9,
                fontweight="bold"
                if row == column
                else "normal",
                color="white"
                if percentage > threshold
                else "black",
            )

    axis.tick_params(
        axis="both",
        which="both",
        length=0,
    )

    figure.tight_layout()

    figure.savefig(
        output_path,
        dpi=300,
        bbox_inches="tight",
    )

    plt.close(figure)


def main() -> None:
    """Run the complete FP32 evaluation pipeline."""

    print("Starting model evaluation...")

    create_directories()

    print("Loading test dataset...")

    (
        _,
        _,
    ), (
        x_test,
        y_test,
    ) = load_and_preprocess()

    print("Loading trained model...")

    model = tf.keras.models.load_model(
        MODEL_PATH,
    )

    print("Generating predictions...")

    probabilities = model.predict(
        x_test,
        verbose=0,
    )

    y_pred = np.argmax(
        probabilities,
        axis=1,
    )

    metrics = evaluate_model(
        model,
        x_test,
        y_test,
    )

    print("\nEvaluation Results")
    print("-" * 40)

    print(f"Accuracy  : " f"{metrics['accuracy'] * 100:.4f}%")

    print(f"Precision : " f"{metrics['precision'] * 100:.4f}%")

    print(f"Recall    : " f"{metrics['recall'] * 100:.4f}%")

    print(f"F1 Score  : " f"{metrics['f1_score'] * 100:.4f}%")

    print("\nSaving evaluation results...")

    save_metrics(
        metrics,
        METRICS_PATH,
    )

    save_classification_report(
        y_test,
        y_pred,
        CLASSIFICATION_REPORT_PATH,
    )

    save_confusion_matrix(
        y_test,
        y_pred,
        CONFUSION_MATRIX_PATH,
    )

    print("Evaluation completed successfully.")


if __name__ == "__main__":
    main()
