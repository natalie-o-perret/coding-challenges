import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day02 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert solve("down 2\nforward 3\nup 1\nforward 2\n") == 40
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
