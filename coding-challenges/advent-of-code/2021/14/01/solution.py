import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day14 import solve as solve_day


def solve(source):
    return solve_day(source, 1)


assert solve("AB\n\nAB -> A\nAA -> A\n") == 1023
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
