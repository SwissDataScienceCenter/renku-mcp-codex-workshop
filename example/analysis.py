"""Small example analysis used in exercise 5 of EXERCISES.md.

Reads a CSV of daily temperatures, computes the monthly mean per station
and writes the result to results/monthly_means.csv. Standard library only.
"""

import csv
from collections import defaultdict
from pathlib import Path

DATA = Path("data/temperatures.csv")  # columns: date (YYYY-MM-DD), station, temp_c
OUT = Path("results/monthly_means.csv")


def main() -> None:
    sums: dict[tuple[str, str], list[float]] = defaultdict(list)
    with DATA.open(newline="") as f:
        for row in csv.DictReader(f):
            month = row["date"][:7]
            sums[(row["station"], month)].append(float(row["temp_c"]))

    OUT.parent.mkdir(parents=True, exist_ok=True)
    with OUT.open("w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["station", "month", "mean_temp_c"])
        for (station, month), values in sorted(sums.items()):
            writer.writerow([station, month, round(sum(values) / len(values), 2)])
    print(f"Wrote {OUT}")


if __name__ == "__main__":
    main()
