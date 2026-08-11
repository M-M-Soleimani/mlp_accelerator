"""
MNIST dataset utilities.
"""

from tensorflow import keras

from config import INPUT_SIZE


def load_mnist():
    """
    Load the MNIST dataset.

    Returns:
        tuple: Training and test sets.
    """

    return keras.datasets.mnist.load_data()


def normalize(images):
    """
    Normalize pixel values to the range [0, 1].

    Args:
        images: Input images.

    Returns:
        numpy.ndarray: Normalized images.
    """

    return images.astype("float32") / 255.0


def flatten(images):
    """
    Reshape images into one-dimensional vectors.

    Args:
        images: Input images.

    Returns:
        numpy.ndarray: Flattened images.
    """

    return images.reshape(-1, INPUT_SIZE)


def preprocess(images):
    """
    Apply preprocessing operations.

    Args:
        images: Input images.

    Returns:
        numpy.ndarray: Processed images.
    """

    images = normalize(images)
    images = flatten(images)

    return images


def load_and_preprocess():
    """
    Load and preprocess the MNIST dataset.

    Returns:
        tuple: Preprocessed training and test sets.
    """

    (x_train, y_train), (x_test, y_test) = load_mnist()

    x_train = preprocess(x_train)
    x_test = preprocess(x_test)

    return (x_train, y_train), (x_test, y_test)
