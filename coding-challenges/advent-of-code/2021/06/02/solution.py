import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day06 import population
from day06 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert population("3,4,3,1,2", 18) == 26
assert solve("3,4,3,1,2") == 26984457539
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
