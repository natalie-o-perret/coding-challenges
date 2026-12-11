from pathlib import Path
import re


def solve(source, part):
    rows = [list(map(int, row.split())) for row in source.strip().splitlines()]
    if any(len(row) != 3 or min(row) <= 0 for row in rows):
        raise ValueError("invalid triangle row")
    if part == 2:
        if len(rows) % 3:
            raise ValueError("incomplete column group")
        rows = [
            list(col) for i in range(0, len(rows), 3) for col in zip(*rows[i : i + 3])
        ]
    return str(sum(a + b > c for a, b, c in map(sorted, rows)))


assert (
    solve(
        "101 301 501\n102 302 502\n103 303 503\n201 401 601\n202 402 602\n203 403 603",
        1,
    )
    == "3"
)
print("Python: " + solve(Path("../input.txt").read_text(), 1))
