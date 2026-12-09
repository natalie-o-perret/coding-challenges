import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day13 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert solve("0,0\n2,0\n\nfold along x=1\n") == "#"
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
