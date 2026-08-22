"""
Export quantized weights/biases to VHDL-readable hex memory files.

Layout
------

Weight matrices are stored NEURON-MAJOR (transposed relative to the
Keras/numpy layout of (inputs, neurons)) so that, in hardware, all the
weights belonging to a single neuron are contiguous:

    address = neuron_index * INPUT_COUNT + input_index

This matches the streaming access pattern used by neuron_unit, where
one neuron's dot product is computed by walking a counter from
0 to INPUT_COUNT - 1.

Each line of the .mem file is one zero-padded hex word (two's
complement), readable in VHDL with std_logic_textio.hread.
"""

from pathlib import Path

import numpy as np

from config import INT8_BITS, INT16_BITS, QUANTIZED_WEIGHTS_DIR, VHDL_DIR

MEM_DIR = VHDL_DIR / "mem"

PRECISIONS = {
    "int8": INT8_BITS,
    "int16": INT16_BITS,
}


def to_hex_lines(values: np.ndarray, bits: int) -> list:
    """
    Convert an array of signed integers to zero-padded two's
    complement hex strings, one per element, in row-major
    (flatten) order.
    """

    hex_digits = bits // 4
    mask = (1 << bits) - 1

    lines = []

    for value in values.flatten():
        unsigned_value = int(value) & mask
        lines.append(f"{unsigned_value:0{hex_digits}x}")

    return lines


def write_mem_file(path: Path, values: np.ndarray, bits: int) -> None:
    """
    Write one hex word per line to a .mem file.
    """

    lines = to_hex_lines(values, bits)

    with open(path, "w", encoding="utf-8") as file:
        file.write("\n".join(lines) + "\n")


def export_precision(precision: str, bits: int) -> None:
    """
    Export w1/b1/w2/b2 for a single quantization precision.
    """

    src_dir = QUANTIZED_WEIGHTS_DIR / precision

    w1 = np.load(src_dir / "w1.npy")  # (784, 16) input-major
    b1 = np.load(src_dir / "b1.npy")  # (16,)
    w2 = np.load(src_dir / "w2.npy")  # (16, 10) input-major
    b2 = np.load(src_dir / "b2.npy")  # (10,)

    # Transpose to neuron-major so each neuron's weights are contiguous.

    w1_t = w1.T  # (16, 784)
    w2_t = w2.T  # (10, 16)

    MEM_DIR.mkdir(parents=True, exist_ok=True)

    write_mem_file(MEM_DIR / f"w1_{precision}.mem", w1_t, bits)
    write_mem_file(MEM_DIR / f"b1_{precision}.mem", b1, bits)
    write_mem_file(MEM_DIR / f"w2_{precision}.mem", w2_t, bits)
    write_mem_file(MEM_DIR / f"b2_{precision}.mem", b2, bits)

    print(f"[{precision}] w1 -> {w1_t.shape} ({w1_t.size} words, {bits}-bit)")
    print(f"[{precision}] b1 -> {b1.shape} ({b1.size} words, {bits}-bit)")
    print(f"[{precision}] w2 -> {w2_t.shape} ({w2_t.size} words, {bits}-bit)")
    print(f"[{precision}] b2 -> {b2.shape} ({b2.size} words, {bits}-bit)")


def main() -> None:
    """
    Export all configured precisions.
    """

    for precision, bits in PRECISIONS.items():
        print(f"\nExporting {precision}...")
        export_precision(precision, bits)

    print(f"\nExport completed. Files written to: {MEM_DIR}")


if __name__ == "__main__":
    main()
