from pathlib import Path

# =============================================================================
# Project paths
# =============================================================================

ROOT_DIR = Path(__file__).resolve().parent.parent


# =============================================================================
# Dataset
# =============================================================================

IMAGE_HEIGHT = 28
IMAGE_WIDTH = 28

INPUT_SIZE = IMAGE_HEIGHT * IMAGE_WIDTH
NUM_CLASSES = 10


# =============================================================================
# Network architecture
# =============================================================================

HIDDEN_SIZE = 16


# =============================================================================
# Training parameters
# =============================================================================

EPOCHS = 10
BATCH_SIZE = 32

LEARNING_RATE = 1e-3
VALIDATION_SPLIT = 0.1

SEED = 42


# =============================================================================
# Fixed-point representation
# =============================================================================

TOTAL_BITS = 16
FRACTIONAL_BITS = 8
INTEGER_BITS = TOTAL_BITS - FRACTIONAL_BITS


# =============================================================================
# Quantization parameters
# =============================================================================

INT8_BITS = 8
INT8_FRACTIONAL_BITS = 4

INT16_BITS = 16
INT16_FRACTIONAL_BITS = 8

QUANTIZATION_INPUT_DIR = ROOT_DIR / "data" / "quantized"
INT8_INPUT_DIR = QUANTIZATION_INPUT_DIR / "int8"
INT16_INPUT_DIR = QUANTIZATION_INPUT_DIR / "int16"


# =============================================================================
# Directories
# =============================================================================

DATA_DIR = ROOT_DIR / "data"
MODELS_DIR = ROOT_DIR / "models"
WEIGHTS_DIR = ROOT_DIR / "weights"
QUANTIZED_WEIGHTS_DIR = ROOT_DIR / "weights_quantized"
INT8_DIR = QUANTIZED_WEIGHTS_DIR / "int8"
INT16_DIR = QUANTIZED_WEIGHTS_DIR / "int16"
FIGURES_DIR = ROOT_DIR / "figures"
LOGS_DIR = ROOT_DIR / "logs"
EVALUATION_DIR = ROOT_DIR / "evaluation"
QUANTIZATION_RESULTS_DIR = ROOT_DIR / "quantization_results"
VHDL_DIR = ROOT_DIR / "vhdl"
REPORT_DIR = ROOT_DIR / "report"


# =============================================================================
# Model files
# =============================================================================

MODEL_PATH = MODELS_DIR / "model.keras"


# =============================================================================
# Evaluation outputs
# =============================================================================

CONFUSION_MATRIX_PATH = EVALUATION_DIR / "confusion_matrix.png"
METRICS_PATH = EVALUATION_DIR / "metrics.txt"
CLASSIFICATION_REPORT_PATH = EVALUATION_DIR / "classification_report.txt"


# =============================================================================
# Quantization outputs
# =============================================================================

QUANTIZATION_METRICS_PATH = QUANTIZATION_RESULTS_DIR / "metrics.txt"
SATURATION_REPORT_PATH = QUANTIZATION_RESULTS_DIR / "saturation_report.txt"
ACCURACY_FIGURE_PATH = QUANTIZATION_RESULTS_DIR / "accuracy_comparison.png"
MEMORY_FIGURE_PATH = QUANTIZATION_RESULTS_DIR / "memory_comparison.png"
VERIFICATION_RESULTS_PATH = QUANTIZATION_RESULTS_DIR / "verification_results.txt"
