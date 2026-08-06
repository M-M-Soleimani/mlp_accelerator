"""
Utility functions.
"""

import os
import random
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import tensorflow as tf

from config import (
    FIGURES_DIR,
    LOGS_DIR,
    MODEL_PATH,
    SEED,
    VHDL_DIR,
    WEIGHTS_DIR,
)


def set_seed(seed: int = SEED) -> None:
    """
    Set random seeds for reproducibility.
    """

    random.seed(seed)
    np.random.seed(seed)
    tf.random.set_seed(seed)


def create_directories() -> None:
    """
    Create project directories if they do not exist.
    """

    directories = [
        Path(MODEL_PATH).parent,
        Path(WEIGHTS_DIR),
        Path(FIGURES_DIR),
        Path(LOGS_DIR),
        Path(VHDL_DIR),
    ]

    for directory in directories:
        directory.mkdir(parents=True, exist_ok=True)


def plot_history(history) -> None:
    """
    Save training accuracy and loss plots.
    """

    # Accuracy

    plt.figure(figsize=(8, 5))

    plt.plot(history.history["accuracy"])
    plt.plot(history.history["val_accuracy"])

    plt.title("Model Accuracy")

    plt.xlabel("Epoch")
    plt.ylabel("Accuracy")

    plt.legend(["Train", "Validation"])

    plt.tight_layout()

    plt.savefig(
        os.path.join(FIGURES_DIR, "accuracy.png"),
        dpi=300,
    )

    plt.close()

    # Loss

    plt.figure(figsize=(8, 5))

    plt.plot(history.history["loss"])
    plt.plot(history.history["val_loss"])

    plt.title("Model Loss")

    plt.xlabel("Epoch")
    plt.ylabel("Loss")

    plt.legend(["Train", "Validation"])

    plt.tight_layout()

    plt.savefig(
        os.path.join(FIGURES_DIR, "loss.png"),
        dpi=300,
    )

    plt.close()


def count_parameters(model) -> int:
    """
    Return the number of trainable parameters.
    """

    return model.count_params()


def save_training_log(
    accuracy: float,
    loss: float,
    training_time: float,
    parameters: int,
) -> None:
    """
    Save training statistics.
    """

    log_path = os.path.join(LOGS_DIR, "training_log.txt")

    with open(log_path, "w", encoding="utf-8") as file:
        file.write(f"Accuracy      : {accuracy:.6f}\n")
        file.write(f"Loss          : {loss:.6f}\n")
        file.write(f"Training Time : {training_time:.2f} seconds\n")
        file.write(f"Parameters    : {parameters}\n")