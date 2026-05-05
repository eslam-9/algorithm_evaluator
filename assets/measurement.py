"""
measurement.py

What this file does:
    Runs the user's algorithm on generated inputs and measures execution time.

Team owner:
    Python Developer 1 - Measurement Layer.

Input:
    A callable user function and a list of input sizes.

Output:
    sizes: List[int]
    times_ms: List[float]
"""

import random
import sys
import time
from collections.abc import Callable, Sequence
from typing import Any


TIMEOUT_SECONDS = 0.5
TARGET_SAMPLE_SECONDS = 0.04
MAX_REPEATS_PER_SAMPLE = 250
SAMPLES_PER_SIZE = 7
SLOW_ALGORITHM_STOP_SECONDS = 0.3
RANDOM_SEED = 12345
MIN_RANDOM_VALUE_RANGE = 100


class TimeoutException(Exception):
    """Raised when user code runs longer than the allowed timeout."""


def _median(values: Sequence[float]) -> float:
   
    ordered = sorted(values)
    middle = len(ordered) // 2
    if len(ordered) % 2:
        return ordered[middle]
    return (ordered[middle - 1] + ordered[middle]) / 2


def generate_sizes(min_n: int, max_n: int) -> list[int]:
   
    min_n = max(1, int(min_n))
    max_n = max(min_n, int(max_n))

    sizes: list[int] = []
    current_size = min_n
    while current_size < max_n:
        sizes.append(current_size)
        current_size *= 2

    # Always include the requested max_n so Flutter can show the real tested end.
    if not sizes or sizes[-1] != max_n:
        sizes.append(max_n)

    return sizes


def run_with_timeout(
    func: Callable[..., Any],
    args: tuple[Any, ...],
    timeout_seconds: float,
) -> Any:
   
    start_time = time.perf_counter()

    def trace(frame: Any, event: str, arg: Any) -> Callable[..., Any]:
        if time.perf_counter() - start_time > timeout_seconds:
            raise TimeoutException("Execution timed out")
        return trace

    sys.settrace(trace)
    try:
        return func(*args)
    finally:
        sys.settrace(None)


def measure_algorithm(
    func: Callable[[list[int]], Any],
    sizes: Sequence[int],
) -> tuple[list[int], list[float]]:
   
    times_ms: list[float] = []
    actual_sizes: list[int] = []
    rng = random.Random(RANDOM_SEED)

    for size in sizes:
        # The same seeded random generator keeps measurements repeatable.
        array = [
            rng.randint(0, max(MIN_RANDOM_VALUE_RANGE, size * 10))
            for _ in range(size)
        ]

        # Warm-up run catches timeouts early and reduces first-run noise.
        try:
            run_with_timeout(func, (list(array),), TIMEOUT_SECONDS)
        except Exception:
            return actual_sizes, times_ms

        sample_times: list[float] = []

        # Take several samples per size so one noisy measurement does not decide.
        for _ in range(SAMPLES_PER_SIZE):
            elapsed_total = 0.0
            repeats = 0

            # Very fast functions are repeated until we collect enough CPU time.
            while (
                repeats < MAX_REPEATS_PER_SAMPLE
                and elapsed_total < TARGET_SAMPLE_SECONDS
            ):
                array_copy = list(array)
                start = time.process_time()
                try:
                    run_with_timeout(func, (array_copy,), TIMEOUT_SECONDS)
                except Exception:
                    return actual_sizes, times_ms
                end = time.process_time()

                elapsed_total += end - start
                repeats += 1

            if repeats > 0:
                sample_times.append(elapsed_total / repeats)

        if not sample_times:
            break

        median_time = _median(sample_times)
        times_ms.append(median_time * 1000)
        actual_sizes.append(size)

        # Stop early when the algorithm is already slow enough to classify.
        if median_time > SLOW_ALGORITHM_STOP_SECONDS:
            break

    return actual_sizes, times_ms
