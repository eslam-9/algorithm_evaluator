
import ast
from collections.abc import Sequence

from analysis import (
    _expected_growth_exponent,
    _fit_single_parameter_model,
    _fitted_times_for_complexity,
    _observed_growth_exponent,
)
from models import FUNCTIONS


MIN_POINTS_TO_COMPARE = 2
NOISY_FIRST_POINT_LIMIT = 4
EXPONENT_ERROR_WEIGHT = 0.03
HIGH_R2_THRESHOLD = 0.92
LOW_R2_THRESHOLD = 0.80
SMALL_SCORE_GAP = 0.05
VERY_SMALL_SCORE_GAP = 0.03
LINEAR_NLOGN_CLOSE_GAP = 0.08
NLOGN_GROWTH_TOLERANCE = 0.03
NLOGN_UPGRADE_R2_TOLERANCE = 0.002
LINEAR_TO_NLOGN_EXPONENT = 1.12
KEEP_NLOGN_EXPONENT = 1.04
LINEAR_EXPONENT_LIMIT = 1.04


def _unknown_result() -> dict[str, object]:
    
    return {
        "complexity": "Unknown",
        "confidence": "Low",
        "scores": [],
        "fitted_times_ms": [],
    }


def uses_builtin_sort(code: str) -> bool:
    
    try:
        tree = ast.parse(code)
    except SyntaxError:
        return False

    for node in ast.walk(tree):
        if not isinstance(node, ast.Call):
            continue
        if isinstance(node.func, ast.Name) and node.func.id == "sorted":
            return True
        if isinstance(node.func, ast.Attribute) and node.func.attr == "sort":
            return True

    return False


def _clean_points(
    input_sizes: Sequence[float],
    time_values: Sequence[float],
) -> list[tuple[float, float]]:
    return [
        (float(size), float(time_value))
        for size, time_value in zip(input_sizes, time_values)
        if size is not None and time_value is not None and size > 0 and time_value > 0
    ]


def _add_percentages(
    scores: list[tuple[str, float, float, float]],
) -> list[dict[str, object]]:
 
    if not scores:
        return []

    best_combined_score = max(score[3] for score in scores)
    if best_combined_score <= 0:
        best_combined_score = 1.0

    return [
        {
            "name": name,
            "r2": r2,
            "percentage": round(max(0.0, combined_score) / best_combined_score * 100),
        }
        for name, r2, _, combined_score in sorted(
            scores,
            key=lambda item: item[3],
            reverse=True,
        )
    ]


def estimate_complexity(
    input_sizes: Sequence[float],
    time_values: Sequence[float],
    code: str = "",
) -> dict[str, object]:
  
    cleaned = _clean_points(input_sizes, time_values)
    if len(cleaned) < MIN_POINTS_TO_COMPARE:
        return _unknown_result()

    original_sizes = [size for size, _ in cleaned]
    fit_sizes = original_sizes[:]
    fit_times = [time_value for _, time_value in cleaned]

    # Remove the first noisy point when enough data exists.
    if len(fit_sizes) > NOISY_FIRST_POINT_LIMIT:
        fit_sizes = fit_sizes[1:]
        fit_times = fit_times[1:]

    max_time = max(fit_times)
    if max_time <= 0:
        return _unknown_result()

    # Normalize times so fitting compares curve shape, not raw milliseconds.
    normalized_times = [time_value / max_time for time_value in fit_times]
    observed_exponent = _observed_growth_exponent(fit_sizes, normalized_times)

    scores: list[tuple[str, float, float, float]] = []
    params_by_name: dict[str, float] = {}

    for name, func in FUNCTIONS.items():
        fitted = _fit_single_parameter_model(func, fit_sizes, normalized_times)
        if fitted is None:
            continue

        c, r2 = fitted
        expected_exponent = _expected_growth_exponent(func, fit_sizes)
        exponent_error = (
            abs(observed_exponent - expected_exponent)
            if observed_exponent is not None
            else 0
        )

        # Combined score rewards curve fit and penalizes wrong growth speed.
        combined_score = r2 - EXPONENT_ERROR_WEIGHT * exponent_error
        scores.append((name, r2, exponent_error, combined_score))
        params_by_name[name] = c

    if not scores:
        return _unknown_result()

    scores.sort(key=lambda item: item[3], reverse=True)
    best_name, best_r2, _, _ = scores[0]
    second_r2 = scores[1][1] if len(scores) >= 2 else None
    score_gap = best_r2 - second_r2 if second_r2 is not None else 1.0

    confidence = "High"
    if best_r2 < LOW_R2_THRESHOLD:
        confidence = "Low"
    elif best_r2 < HIGH_R2_THRESHOLD or score_gap < SMALL_SCORE_GAP:
        confidence = "Medium"

    r2_by_name = {name: r2 for name, r2, _, _ in scores}
    exponent_error_by_name = {name: error for name, _, error, _ in scores}

    # O(n) and O(n log n) are intentionally close, so measured growth breaks ties.
    if observed_exponent is not None:
        linear_r2 = r2_by_name.get("O(n)")
        nlogn_r2 = r2_by_name.get("O(n log n)")
        if linear_r2 is not None and nlogn_r2 is not None:
            best_is_linear_family = best_name in ("O(n)", "O(n log n)")
            close_scores = abs(linear_r2 - nlogn_r2) < LINEAR_NLOGN_CLOSE_GAP
            nlogn_fits_growth = (
                exponent_error_by_name["O(n log n)"]
                <= exponent_error_by_name["O(n)"] + NLOGN_GROWTH_TOLERANCE
            )
            can_upgrade_linear = (
                best_name == "O(n)"
                and nlogn_r2 >= linear_r2 - NLOGN_UPGRADE_R2_TOLERANCE
                and observed_exponent > LINEAR_TO_NLOGN_EXPONENT
            )
            can_keep_nlogn = (
                best_name == "O(n log n)"
                and observed_exponent > KEEP_NLOGN_EXPONENT
            )

            if (
                best_is_linear_family
                and close_scores
                and (can_upgrade_linear or can_keep_nlogn)
                and nlogn_fits_growth
            ):
                best_name = "O(n log n)"
                best_r2 = nlogn_r2
                if score_gap < LINEAR_NLOGN_CLOSE_GAP:
                    confidence = "Medium"
            elif (
                best_is_linear_family
                and close_scores
                and observed_exponent <= LINEAR_EXPONENT_LIMIT
            ):
                best_name = "O(n)"
                best_r2 = linear_r2
                if score_gap < LINEAR_NLOGN_CLOSE_GAP:
                    confidence = "Medium"

    if len(scores) >= 2 and scores[0][1] - scores[1][1] < VERY_SMALL_SCORE_GAP:
        if confidence == "High":
            confidence = "Medium"

    fitted_times_ms: list[float] = []
    if best_name in params_by_name:
        fitted_times_ms = [
            time_value * max_time
            for time_value in FUNCTIONS[best_name](
                original_sizes,
                params_by_name[best_name],
            )
        ]

    # Built-in sorting is a special case because Python hides the algorithm.
    if uses_builtin_sort(code) and best_name in ("O(1)", "O(n)", "O(n log n)"):
        best_name = "O(n log n)"
        fitted_times_ms = _fitted_times_for_complexity(
            "O(n log n)",
            input_sizes,
            time_values,
        )
        if confidence == "Low":
            confidence = "Medium"

    return {
        "complexity": best_name,
        "confidence": confidence,
        "scores": _add_percentages(scores),
        "fitted_times_ms": fitted_times_ms,
    }
