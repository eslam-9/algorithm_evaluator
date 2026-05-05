
import math
from collections.abc import Sequence

from models import ComplexityFunction, FUNCTIONS


MIN_POINTS_TO_FIT = 2
NOISY_FIRST_POINT_LIMIT = 4
RECENT_GROWTH_POINTS = 4


def _median(values: Sequence[float]) -> float:
   
    ordered = sorted(values)
    middle = len(ordered) // 2
    if len(ordered) % 2:
        return ordered[middle]
    return (ordered[middle - 1] + ordered[middle]) / 2


def _clean_points(
    input_sizes: Sequence[float],
    time_values: Sequence[float],
) -> list[tuple[float, float]]:
    return [
        (float(size), float(time_value))
        for size, time_value in zip(input_sizes, time_values)
        if size is not None and time_value is not None and size > 0 and time_value > 0
    ]


def _fit_single_parameter_model(
    func: ComplexityFunction,
    input_sizes: Sequence[float],
    time_values: Sequence[float],
) -> tuple[float, float] | None:
   
    basis = func(input_sizes, 1.0)
    denominator = sum(value * value for value in basis)
    if denominator <= 0:
        return None

    c = sum(
        basis_value * measured_time
        for basis_value, measured_time in zip(basis, time_values)
    ) / denominator
    if c < 0:
        return None

    predicted_times = func(input_sizes, c)
    mean_time = sum(time_values) / len(time_values)
    residual_sum = sum(
        (actual - fitted) ** 2
        for actual, fitted in zip(time_values, predicted_times)
    )
    total_sum = sum((actual - mean_time) ** 2 for actual in time_values)
    r2 = 1 - (residual_sum / total_sum) if total_sum > 0 else 0

    return c, r2


def _observed_growth_exponent(
    input_sizes: Sequence[float],
    time_values: Sequence[float],
) -> float | None:
   
    exponents: list[float] = []
    for left_n, right_n, left_t, right_t in zip(
        input_sizes,
        input_sizes[1:],
        time_values,
        time_values[1:],
    ):
        if left_n <= 0 or right_n <= left_n or left_t <= 0 or right_t <= 0:
            continue

        ratio = right_t / left_t
        if ratio <= 0:
            continue

        exponents.append(math.log(ratio) / math.log(right_n / left_n))

    if not exponents:
        return None

    # Recent points usually describe large-n behavior better than tiny inputs.
    return _median(exponents[-RECENT_GROWTH_POINTS:])


def _expected_growth_exponent(
    func: ComplexityFunction,
    input_sizes: Sequence[float],
) -> float:
   
    basis = func(input_sizes, 1.0)
    exponents: list[float] = []
    for left_n, right_n, left_y, right_y in zip(
        input_sizes,
        input_sizes[1:],
        basis,
        basis[1:],
    ):
        if left_n <= 0 or right_n <= left_n or left_y <= 0 or right_y <= 0:
            continue
        exponents.append(math.log(right_y / left_y) / math.log(right_n / left_n))

    if not exponents:
        return 0

    return _median(exponents[-RECENT_GROWTH_POINTS:])


def _fitted_times_for_complexity(
    name: str,
    input_sizes: Sequence[float],
    time_values: Sequence[float],
) -> list[float]:
 
    if name not in FUNCTIONS:
        return []

    cleaned = _clean_points(input_sizes, time_values)
    if len(cleaned) < MIN_POINTS_TO_FIT:
        return []

    original_sizes = [size for size, _ in cleaned]
    fit_sizes = original_sizes[:]
    fit_times = [time_value for _, time_value in cleaned]

    # The first measured point is often dominated by startup and timer noise.
    if len(fit_sizes) > NOISY_FIRST_POINT_LIMIT:
        fit_sizes = fit_sizes[1:]
        fit_times = fit_times[1:]

    max_time = max(fit_times)
    if max_time <= 0:
        return []

    normalized_times = [time_value / max_time for time_value in fit_times]
    fitted = _fit_single_parameter_model(
        FUNCTIONS[name],
        fit_sizes,
        normalized_times,
    )
    if fitted is None:
        return []

    c, _ = fitted
    return [time_value * max_time for time_value in FUNCTIONS[name](original_sizes, c)]
