

import argparse
import json
import traceback
import time
from collections.abc import Callable
from typing import Any

from comparison import estimate_complexity
from measurement import generate_sizes, measure_algorithm, run_with_timeout


MANUAL_TIMEOUT_SECONDS = 5.0
SMALL_MAX_N_THRESHOLD = 128
SMALL_MIN_N = 10
DEFAULT_MIN_N = 16
DEFAULT_MAX_N = 100000


def _load_user_function(code: str) -> Callable[[list[int]], Any] | None:
  
    environment: dict[str, Any] = {}
    exec(code, environment)
    functions = [
        value
        for key, value in environment.items()
        if callable(value) and key != "__builtins__"
    ]
    return functions[-1] if functions else None


def execute_manual(code: str, array_input: str) -> dict[str, object]:
   
    try:
        func = _load_user_function(code)
        if not func:
            return {"error": "No function defined in the code."}

        array = json.loads(array_input)

        start_time = time.perf_counter()
        try:
            result = run_with_timeout(func, (array,), MANUAL_TIMEOUT_SECONDS)
        except Exception as exc:
            if str(exc) == "Execution timed out":
                return {"error": "Execution timed out (exceeded 5 seconds)."}
            raise exc
        end_time = time.perf_counter()

        return {
            "time_ms": (end_time - start_time) * 1000,
            "output": str(result),
            "complexity": None,
        }
    except Exception:
        return {"error": traceback.format_exc()}


def execute_auto(code: str, max_n: int) -> dict[str, object]:
   
    try:
        func = _load_user_function(code)
        if not func:
            return {"error": "No function defined in the code."}

        min_n = SMALL_MIN_N if max_n <= SMALL_MAX_N_THRESHOLD else DEFAULT_MIN_N
        requested_sizes = generate_sizes(min_n, max_n)
        actual_sizes, times_ms = measure_algorithm(func, requested_sizes)

        if not actual_sizes or len(actual_sizes) < 2:
            if not actual_sizes:
                return {
                    "error": (
                        "Algorithm is too slow even for small N "
                        "(Execution timed out)."
                    )
                }
            complexity_result = {
                "complexity": "Unknown (Not enough data)",
                "confidence": "Low",
                "scores": [],
                "fitted_times_ms": [],
            }
        else:
            complexity_result = estimate_complexity(actual_sizes, times_ms, code)

        return {
            "sizes": actual_sizes,
            "times_ms": times_ms,
            "complexity": complexity_result["complexity"],
            "confidence": complexity_result["confidence"],
            "scores": complexity_result["scores"],
            "fitted_times_ms": complexity_result["fitted_times_ms"],
            "requested_max_n": max_n,
            "tested_max_n": actual_sizes[-1] if actual_sizes else None,
        }
    except Exception:
        return {"error": traceback.format_exc()}


def main() -> None:
   
    parser = argparse.ArgumentParser()
    parser.add_argument("--mode", choices=["manual", "auto"], required=True)
    parser.add_argument("--code_path", required=True)
    parser.add_argument("--array", default="[]")
    parser.add_argument("--max_n", type=int, default=DEFAULT_MAX_N)

    args = parser.parse_args()

    with open(args.code_path, "r", encoding="utf-8") as file:
        code = file.read()

    if args.mode == "manual":
        result = execute_manual(code, args.array)
    else:
        result = execute_auto(code, args.max_n)

    print(json.dumps(result))


if __name__ == "__main__":
    main()
