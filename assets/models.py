

import math
from collections.abc import Callable, Sequence



ComplexityFunction = Callable[[Sequence[float], float], list[float]]


def constant(input_sizes: Sequence[float], c: float) -> list[float]:
    return [c for _ in input_sizes]


def linear(input_sizes: Sequence[float], c: float) -> list[float]:
    return [c * size for size in input_sizes]


def linearithmic(input_sizes: Sequence[float], c: float) -> list[float]:

    return [c * size * math.log2(max(size, 2.0)) for size in input_sizes]


def quadratic(input_sizes: Sequence[float], c: float) -> list[float]:
    return [c * size**2 for size in input_sizes]


def cubic(input_sizes: Sequence[float], c: float) -> list[float]:
    return [c * size**3 for size in input_sizes]


def exponential(input_sizes: Sequence[float], c: float) -> list[float]:
  
    return [c * (2.0 ** min(size, 100.0)) for size in input_sizes]


# FUNCTIONS is the shared registry used by analysis and comparison.
# The key is the display name returned to Flutter, and the value is the model.
FUNCTIONS: dict[str, ComplexityFunction] = {
    "O(1)": constant,
    "O(n)": linear,
    "O(n log n)": linearithmic,
    "O(n^2)": quadratic,
    "O(n^3)": cubic,
    "O(2^n)": exponential,
}
