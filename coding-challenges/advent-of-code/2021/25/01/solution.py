import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day25 import solve as solve_day


def solve(source):
    return solve_day(source, 1)


assert solve(".\n") == 1
try:
    solve(">.\n")
    assert False, "moving cycles must be rejected"
except ValueError:
    pass
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
