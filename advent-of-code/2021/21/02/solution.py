import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day21 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert (
    solve("Player 1 starting position: 4\nPlayer 2 starting position: 8\n")
    == 444356092776315
)
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
