import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day15 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert solve("1\n") == 44
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
