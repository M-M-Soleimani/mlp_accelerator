"""
Model training pipeline.
"""

import time

from tensorflow import keras
from tensorflow.keras import layers

from config import (
    HIDDEN_SIZE,
    INPUT_SIZE,
    NUM_CLASSES,
    EPOCHS,
    BATCH_SIZE,
    LEARNING_RATE,
    VALIDATION_SPLIT,
    MODEL_PATH,
)
from dataset import load_and_preprocess
from utils import (
    create_directories,
    set_seed,
    plot_history,
    count_parameters,
    save_training_log,
)


def build_model() -> keras.Model:
    """
    Build the MLP model.

    Returns:
        keras.Model: Compiled model.
    """

    model = keras.Sequential(
        [
            layers.Input(shape=(INPUT_SIZE,)),
            layers.Dense(
                HIDDEN_SIZE,
                activation="relu",
                name="hidden_layer",
            ),
            layers.Dense(
                NUM_CLASSES,
                activation="softmax",
                name="output_layer",
            ),
        ]
    )

    model.compile(
        optimizer=keras.optimizers.Adam(
            learning_rate=LEARNING_RATE
        ),
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"],
    )

    return model


def main() -> None:
    """
    Run the training pipeline.
    """

    create_directories()
    set_seed()

    print("Loading dataset...")

    (x_train, y_train), (x_test, y_test) = load_and_preprocess()

    print("Building model...")

    model = build_model()

    model.summary()

    print("\nTraining started...\n")

    start_time = time.time()

    history = model.fit(
        x_train,
        y_train,
        epochs=EPOCHS,
        batch_size=BATCH_SIZE,
        validation_split=VALIDATION_SPLIT,
        verbose=1,
    )

    training_time = time.time() - start_time

    print("\nEvaluating model...\n")

    loss, accuracy = model.evaluate(
        x_test,
        y_test,
        verbose=1,
    )

    parameters = count_parameters(model)

    print(f"\nTest accuracy : {accuracy * 100:.2f}%")
    print(f"Test loss     : {loss:.6f}")
    print(f"Parameters    : {parameters}")
    print(f"Training time : {training_time:.2f} seconds")

    print("\nSaving model...")

    model.save(MODEL_PATH)

    plot_history(history)

    save_training_log(
        accuracy=accuracy,
        loss=loss,
        training_time=training_time,
        parameters=parameters,
    )

    print("\nTraining completed successfully.")


if __name__ == "__main__":
    main()