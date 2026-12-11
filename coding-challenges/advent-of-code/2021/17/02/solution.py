import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day17 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert solve("target area: x=-30..-20, y=-10..-5") == 112
assert solve("target area: x=2..2, y=0..0") == 1
try:
    solve("target area: x=1..1, y=0..0")
    assert False, "unbounded trajectories must be rejected"
except ValueError:
    pass
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
