import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day10 import solve as solve_day


def solve(source):
    return solve_day(source, 1)


assert solve("(\n[\n{\n(]\n") == 57
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
