"""Summarize JMeter CSV JTL files without changing raw results."""
import csv
import math
import sys
from pathlib import Path


def summarize(path: Path):
    with path.open(newline="", encoding="utf-8-sig") as handle:
        rows = list(csv.DictReader(handle))
    if not rows:
        raise ValueError(f"{path}: no samples")
    required = {"timeStamp", "elapsed", "success"}
    if not required.issubset(rows[0]):
        raise ValueError(f"{path}: missing JTL columns {sorted(required - set(rows[0]))}")
    elapsed = sorted(float(row["elapsed"]) for row in rows)
    starts = [float(row["timeStamp"]) for row in rows]
    ends = [float(row["timeStamp"]) + float(row["elapsed"]) for row in rows]
    errors = sum(row["success"].strip().lower() != "true" for row in rows)
    span_seconds = (max(ends) - min(starts)) / 1000
    return {
        "samples": len(rows),
        "avg_ms": sum(elapsed) / len(elapsed),
        "min_ms": elapsed[0],
        "max_ms": elapsed[-1],
        "p95_ms": elapsed[math.ceil(0.95 * len(elapsed)) - 1],
        "throughput_per_sec": len(rows) / span_seconds if span_seconds > 0 else float("nan"),
        "errors": errors,
        "error_pct": 100 * errors / len(rows),
    }


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("Usage: python summarize_jtl.py results_5_users.jtl results_20_users.jtl")
    for name in sys.argv[1:]:
        print(f"{name}:")
        for key, value in summarize(Path(name)).items():
            print(f"  {key}: {value:.2f}" if isinstance(value, float) else f"  {key}: {value}")
