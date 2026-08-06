"""
Model evaluation pipeline.
"""

import numpy as np
import matplotlib.pyplot as plt

from tensorflow import keras

from sklearn.metrics import (
    accuracy_score,
    precision_score,
    recall_score,
    f1_score,
    confusion_matrix,
    classification_report,
    ConfusionMatrixDisplay,
)

from config import (
    MODEL_PATH,
    CONFUSION_MATRIX_PATH,
    METRICS_PATH,
    CLASSIFICATION_REPORT_PATH,
)

from dataset import load_and_preprocess


def main() -> None:
    """
    Evaluate the trained model on the test set.
    """

    print("Loading model...")

    model = keras.models.load_model(MODEL_PATH)

    print("Loading dataset...")

    (_, _), (x_test, y_test) = load_and_preprocess()

    print("Running inference...")

    predictions = model.predict(x_test, verbose=1)

    y_pred = np.argmax(predictions, axis=1)

    accuracy = accuracy_score(y_test, y_pred)

    precision = precision_score(
        y_test,
        y_pred,
        average="weighted",
    )

    recall = recall_score(
        y_test,
        y_pred,
        average="weighted",
    )

    f1 = f1_score(
        y_test,
        y_pred,
        average="weighted",
    )

    print(f"Accuracy : {accuracy:.4f}")
    print(f"Precision: {precision:.4f}")
    print(f"Recall   : {recall:.4f}")
    print(f"F1-score : {f1:.4f}")

    with open(METRICS_PATH, "w", encoding="utf-8") as file:
        file.write(f"Accuracy : {accuracy:.6f}\n")
        file.write(f"Precision: {precision:.6f}\n")
        file.write(f"Recall   : {recall:.6f}\n")
        file.write(f"F1-score : {f1:.6f}\n")

    report = classification_report(y_test, y_pred)

    with open(
        CLASSIFICATION_REPORT_PATH,
        "w",
        encoding="utf-8",
    ) as file:
        file.write(report)

    matrix = confusion_matrix(y_test, y_pred)

    display = ConfusionMatrixDisplay(
        confusion_matrix=matrix
    )

    plt.figure(figsize=(10, 10))

    display.plot()

    plt.tight_layout()

    plt.savefig(
        CONFUSION_MATRIX_PATH,
        dpi=300,
    )

    plt.close()

    print("\nEvaluation completed successfully.")


if __name__ == "__main__":
    main()