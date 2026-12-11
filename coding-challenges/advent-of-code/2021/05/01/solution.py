import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day05 import solve as solve_day


def solve(source):
    return solve_day(source, 1)


assert solve("0,0 -> 2,0\n1,0 -> 1,2\n0,0 -> 2,2\n") == 1
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
