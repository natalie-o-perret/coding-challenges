import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day04 import solve as solve_day


def solve(source):
    return solve_day(source, 1)


assert (
    solve(
        "1,2,3,4,5\n\n1 2 3 4 5\n6 7 8 9 10\n11 12 13 14 15\n16 17 18 19 20\n21 22 23 24 25\n"
    )
    == 1550
)
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
