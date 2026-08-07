from pathlib import Path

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
# Paths
# =============================================================================

MODEL_PATH = ROOT_DIR / "models" / "model.keras"

WEIGHTS_DIR = ROOT_DIR / "weights"
FIGURES_DIR = ROOT_DIR / "figures"
LOGS_DIR = ROOT_DIR / "logs"
DATA_DIR = ROOT_DIR / "data"
VHDL_DIR = ROOT_DIR / "vhdl"
EVALUATION_DIR = ROOT_DIR / "evaluation"
CONFUSION_MATRIX_PATH = EVALUATION_DIR / "confusion_matrix.png"
METRICS_PATH = EVALUATION_DIR / "metrics.txt"
CLASSIFICATION_REPORT_PATH = EVALUATION_DIR / "classification_report.txt"
QUANTIZED_WEIGHTS_DIR = ROOT_DIR / "weights_quantized"
INT8_DIR = QUANTIZED_WEIGHTS_DIR / "int8"
INT16_DIR = QUANTIZED_WEIGHTS_DIR / "int16"