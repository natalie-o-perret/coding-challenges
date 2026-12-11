from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from solver import check, solve as solve_day


def solve(source):
    return solve_day(22, 2, source)


if __name__ == "__main__":
    check(22, 2)
    print(f"Python: {solve(Path('../input.txt').read_text())}")
